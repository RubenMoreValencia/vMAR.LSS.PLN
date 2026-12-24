#include "vmar_lss_pln/coref.h"
#include <stdint.h>
#include <stdio.h>
#define CHECK(x) do {if(!(x)){fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);return 1;}}while(0)
#define M(s,e,k,g,n,p,r) {s,e,0,k,g,n,p,r}
int main(void) {
 lss_coref_config cfg={2,8,9,2};
 lss_coref_mention m[]={
 M(0,5,LSS_COREF_PROPER,LSS_CF_FEM,LSS_CF_SG,3,LSS_CF_SUBJECT),
 M(6,9,LSS_COREF_PRONOUN,LSS_CF_FEM,LSS_CF_SG,3,LSS_CF_SUBJECT),
 M(10,13,LSS_COREF_PRONOUN,LSS_CF_FEM,LSS_CF_SG,3,LSS_CF_OTHER),
 M(14,17,LSS_COREF_PRONOUN,LSS_CF_UNKNOWN,LSS_CF_SG,1,LSS_CF_SUBJECT)};
 lss_coref_decision d[8]; lss_coref_candidate c[32]; size_t need=0;
 CHECK(lss_coref_resolve(m,4,&cfg,NULL,0,NULL,0,&need)==LSS_CF_OK && need==3);
 d[0].root=123; c[0].score=123;
 CHECK(lss_coref_resolve(m,4,&cfg,d,3,c,32,&need)==LSS_CF_CAPACITY);
 CHECK(d[0].root==123 && c[0].score==123);
 CHECK(lss_coref_resolve(m,4,&cfg,d,8,c,32,&need)==LSS_CF_OK);
 CHECK(d[0].reason==LSS_CF_ROOT && d[1].root==0 && d[2].root==0);
 CHECK(d[3].reason==LSS_CF_DEICTIC && d[3].root==SIZE_MAX);
 CHECK(c[d[2].first].root==0);
 lss_coref_mention tie[]={
 M(0,1,LSS_COREF_NOMINAL,LSS_CF_FEM,LSS_CF_SG,3,LSS_CF_OTHER),
 M(2,3,LSS_COREF_NOMINAL,LSS_CF_FEM,LSS_CF_SG,3,LSS_CF_OTHER),
 M(4,5,LSS_COREF_PRONOUN,LSS_CF_FEM,LSS_CF_SG,3,LSS_CF_OTHER)};
 CHECK(lss_coref_resolve(tie,3,&cfg,d,8,c,32,&need)==LSS_CF_OK);
 CHECK(d[2].reason==LSS_CF_AMBIGUOUS && d[2].root==SIZE_MAX);
 tie[2].gender=LSS_CF_MASC;
 CHECK(lss_coref_resolve(tie,3,&cfg,d,8,c,32,&need)==LSS_CF_OK);
 CHECK(d[2].reason==LSS_CF_NO_CANDIDATE);
 tie[2].start=1;
 CHECK(lss_coref_resolve(tie,3,&cfg,d,8,c,32,&need)==LSS_CF_ARGUMENT);
 lss_coref_mention drift[]={
 M(0,1,LSS_COREF_PROPER,LSS_CF_FEM,LSS_CF_SG,3,LSS_CF_SUBJECT),
 M(2,3,LSS_COREF_PRONOUN,LSS_CF_UNKNOWN,LSS_CF_SG,3,LSS_CF_SUBJECT),
 M(4,5,LSS_COREF_PRONOUN,LSS_CF_MASC,LSS_CF_SG,3,LSS_CF_OTHER)};
 CHECK(lss_coref_resolve(drift,3,&cfg,d,8,c,32,&need)==LSS_CF_OK);
 CHECK(d[1].root==0 && d[2].reason==LSS_CF_NO_CANDIDATE);
 lss_coref_config strict={2,8,20,2};
 CHECK(lss_coref_resolve(drift,3,&strict,d,8,c,32,&need)==LSS_CF_OK);
 CHECK(d[1].reason==LSS_CF_LOW_SCORE);
 CHECK(lss_coref_resolve(NULL,0,&cfg,NULL,0,NULL,0,&need)==LSS_CF_OK && need==0);
 puts("H14 coreference contracts PASS"); return 0;
}

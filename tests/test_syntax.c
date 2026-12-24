#include "vmar_lss_pln/syntax.h"
#include <assert.h>
#include <stdio.h>
#define T(s,e,p,n,c) {s,e,p,n,c}
int main(void) {
 lss_syn_token t[]={T(0,2,LSS_SYN_DET,1,0),T(3,11,LSS_SYN_NOUN,1,0),
 T(12,20,LSS_SYN_VERB,1,0),T(21,23,LSS_SYN_DET,1,0),T(24,29,LSS_SYN_NOUN,1,0)};
 lss_syn_edge e[32]; size_t n=0;
 assert(lss_syn_candidates(t,5,4,NULL,0,&n)==LSS_SYN_OK && n==4);
 assert(lss_syn_candidates(t,5,4,e,3,&n)==LSS_SYN_CAPACITY && n==4);
 assert(lss_syn_candidates(t,5,4,e,32,&n)==LSS_SYN_OK);
 assert(e[0].relation==LSS_SYN_DET_REL && e[0].head==1);
 assert(e[1].relation==LSS_SYN_NSUBJ && e[1].dependent==1 && (e[1].flags&LSS_SYN_NUMBER_MATCH));
 assert(e[2].relation==LSS_SYN_OBJ && e[2].dependent==4);
 t[1].number=2;
 assert(lss_syn_candidates(t,5,4,e,32,&n)==LSS_SYN_OK && n==2);
 t[1].number=1; t[4].clause=1;
 assert(lss_syn_candidates(t,5,4,e,32,&n)==LSS_SYN_OK && n==2);
 t[4].clause=0; t[2].start=2;
 assert(lss_syn_candidates(t,5,4,e,32,&n)==LSS_SYN_ARGUMENT && n==0);
 assert(lss_syn_candidates(NULL,0,4,NULL,0,&n)==LSS_SYN_OK && n==0);
 assert(lss_syn_candidates(NULL,1,4,NULL,0,&n)==LSS_SYN_ARGUMENT);
 lss_syn_token multi[]={T(0,1,LSS_SYN_NOUN,1,0),T(2,3,LSS_SYN_NOUN,1,0),
 T(4,5,LSS_SYN_VERB,1,0),T(6,7,LSS_SYN_BOUNDARY,0,0),T(8,9,LSS_SYN_NOUN,1,0)};
 assert(lss_syn_candidates(multi,5,4,e,32,&n)==LSS_SYN_OK && n==2);
 assert((e[0].flags&LSS_SYN_MULTIPLE) && (e[1].flags&LSS_SYN_MULTIPLE));
 assert(lss_syn_candidates(multi,5,33,e,32,&n)==LSS_SYN_ARGUMENT);
 puts("H13 syntax contracts PASS"); return 0;
}

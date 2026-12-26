#include "vmar_lss_pln/evidence_h23.h"
#include <stdio.h>
#include <string.h>

#define CHECK(x) do { \
 if(!(x)) { \
  fprintf(stderr,"FAIL %d\n",__LINE__); \
  return 1; \
 } \
} while(0)

int main(void) {
 const char *text="La acción mejora procesos.";

 lss_syn_token t[]={
  {0,2,LSS_SYN_DET,LSS_SYN_SINGULAR,0},
  {3,10,LSS_SYN_NOUN,LSS_SYN_SINGULAR,0},
  {11,17,LSS_SYN_VERB,LSS_SYN_SINGULAR,0},
  {18,26,LSS_SYN_NOUN,LSS_SYN_PLURAL,0}
 };

 lss_syn_edge e={
  2,1,3,17,LSS_SYN_NSUBJ,LSS_SYN_LOCAL_RULE
 };

 lss_h23_evidence out;

 CHECK(lss_h23_validate_edge(
  text,"doc1",t,4,&e,&out)==LSS_H23_OK);

 CHECK(out.start==3 && out.end==17 &&
       !strcmp(out.document_id,"doc1"));

 e.end=16;

 CHECK(lss_h23_validate_edge(
  text,"doc1",t,4,&e,&out)==LSS_H23_SPAN);

 e=(lss_syn_edge){
  2,3,11,26,LSS_SYN_OBJ,LSS_SYN_LOCAL_RULE
 };

 CHECK(lss_h23_validate_edge(
  text,"doc1",t,4,&e,&out)==LSS_H23_OK);

 t[3].clause=1;

 CHECK(lss_h23_validate_edge(
  text,"doc1",t,4,&e,&out)==LSS_H23_CLAUSE);

 t[3].clause=0;
 t[1].start=8;

 CHECK(lss_h23_validate_edge(
  text,"doc1",t,4,&e,&out)==LSS_H23_SPAN);

 CHECK(lss_h23_validate_edge(
  "\xc0\xaf","doc1",t,4,&e,&out)==LSS_H23_UTF8);

 t[1].start=3;
 t[1].number=LSS_SYN_PLURAL;

 e=(lss_syn_edge){
  2,1,3,17,LSS_SYN_NSUBJ,LSS_SYN_LOCAL_RULE
 };

 CHECK(lss_h23_validate_edge(
  text,"doc1",t,4,&e,&out)==LSS_H23_RELATION);

 puts("H23 evidence contracts PASS");
 return 0;
}

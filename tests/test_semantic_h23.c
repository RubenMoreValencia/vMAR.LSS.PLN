#include "vmar_lss_pln/semantic_h23.h"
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

 lss_syn_edge s={
  2,1,3,17,LSS_SYN_NSUBJ,LSS_SYN_LOCAL_RULE
 };

 lss_syn_edge o={
  2,3,11,26,LSS_SYN_OBJ,LSS_SYN_LOCAL_RULE
 };

 lss_h23_relation r;

 CHECK(lss_h23_relation_candidate(
  text,"doc1",t,4,&s,&o,"mejorar",&r
 )==LSS_H23_REL_OK);

 CHECK(r.subject==1 && r.predicate==2 && r.object==3);

 CHECK(!strcmp(r.type,"mejora"));
 CHECK(r.evidence.start==3 && r.evidence.end==26);

 CHECK(lss_h23_relation_candidate(
  text,"doc1",t,4,&s,&o,"desconocido",&r
 )==LSS_H23_REL_UNMAPPED);

 s.flags|=LSS_SYN_MULTIPLE;

 CHECK(lss_h23_relation_candidate(
  text,"doc1",t,4,&s,&o,"mejorar",&r
 )==LSS_H23_REL_AMBIGUOUS);

 s.flags=LSS_SYN_LOCAL_RULE;
 t[3].clause=1;

 CHECK(lss_h23_relation_candidate(
  text,"doc1",t,4,&s,&o,"mejorar",&r
 )==LSS_H23_REL_EVIDENCE);

 t[3].clause=0;
 o.end=25;

 CHECK(lss_h23_relation_candidate(
  text,"doc1",t,4,&s,&o,"mejorar",&r
 )==LSS_H23_REL_EVIDENCE);

 CHECK(lss_h23_relation_candidate(
  text,"doc1",t,4,&o,&s,"mejorar",&r
 )==LSS_H23_REL_ARGUMENT);

 puts("H23 semantic roles PASS");
 return 0;
}

#include "vmar_lss_pln/qualification_h23.h"
#include <stdio.h>

#define CHECK(x) do { \
 if (!(x)) { \
  fprintf(stderr, "FAIL %d\n", __LINE__); \
  return 1; \
 } \
} while (0)

int main(void) {
 const char *text = "La evidencia no confirma la mejora.";

 lss_syn_token t[] = {
  {0,2,LSS_SYN_DET,1,0},
  {3,12,LSS_SYN_NOUN,1,0},
  {13,15,LSS_SYN_OTHER,0,0},
  {16,24,LSS_SYN_VERB,1,0},
  {25,27,LSS_SYN_DET,1,0},
  {28,34,LSS_SYN_NOUN,1,0}
 };

 lss_h15_token w[] = {
  {"la",0,2,0,0},
  {"evidencia",3,12,0,0},
  {"no",13,15,0,0},
  {"confirma",16,24,0,1},
  {"la",25,27,0,0},
  {"mejora",28,34,0,0}
 };

 lss_syn_edge sub = {
  3,1,3,24,LSS_SYN_NSUBJ,LSS_SYN_LOCAL_RULE
 };

 lss_syn_edge obj = {
  3,5,16,34,LSS_SYN_OBJ,LSS_SYN_LOCAL_RULE
 };

 lss_h23_relation r;
 lss_h15_result s;
 lss_h23_qualification q;

 CHECK(lss_h23_relation_candidate(
  text,"doc1",t,6,&sub,&obj,"sostener",&r)
  == LSS_H23_REL_OK);

 CHECK(lss_h15_analyze(
  text,"doc1",w,6,3,0,&s) == LSS_H15_OK);

 CHECK(lss_h23_qualify(
  text,"doc1",t,6,&r,&s,&q) == LSS_H23_QUAL_OK);

 CHECK(q.polarity == LSS_H15_NEGATIVE);
 CHECK(q.decision == LSS_H15_QUALIFIED);
 CHECK(q.evidence_start == 3 && q.evidence_end == 34);
 CHECK(q.scope_start == 13);

 CHECK(lss_h23_qualify(
  text,"otro",t,6,&r,&s,&q) == LSS_H23_QUAL_MISMATCH);

 s.predicate = 1;

 CHECK(lss_h23_qualify(
  text,"doc1",t,6,&r,&s,&q) == LSS_H23_QUAL_MISMATCH);

 CHECK(lss_h15_analyze(
  text,"doc1",w,6,3,LSS_H15_QUESTION,&s)
  == LSS_H15_OK);

 CHECK(lss_h23_qualify(
  text,"doc1",t,6,&r,&s,&q) == LSS_H23_QUAL_OK);

 CHECK(q.decision == LSS_H15_ABSTAIN);
 CHECK(q.issues & LSS_H15_CONTEXT);

 s.evidence[0].start++;

 CHECK(lss_h23_qualify(
  text,"doc1",t,6,&r,&s,&q) == LSS_H23_QUAL_MISMATCH);

 puts("H23 qualification contracts PASS");
 return 0;
}

#include "vmar_lss_pln/semantic_h23.h"
#include <string.h>

lss_h23_rel_status lss_h23_relation_candidate(
 const char *text,const char *id,
 const lss_syn_token *t,size_t n,
 const lss_syn_edge *sub,const lss_syn_edge *obj,
 const char *lemma,lss_h23_relation *out
) {
 if(!out) return LSS_H23_REL_ARGUMENT;
 *out=(lss_h23_relation){0};

 if(!sub || !obj || !lemma || !text ||
    !id || !t || !n)
  return LSS_H23_REL_ARGUMENT;

 if(sub->relation!=LSS_SYN_NSUBJ ||
    obj->relation!=LSS_SYN_OBJ ||
    sub->head!=obj->head ||
    sub->dependent==obj->dependent)
  return LSS_H23_REL_ARGUMENT;

 lss_h23_evidence a,b;

 if(lss_h23_validate_edge(text,id,t,n,sub,&a)!=LSS_H23_OK ||
    lss_h23_validate_edge(text,id,t,n,obj,&b)!=LSS_H23_OK)
  return LSS_H23_REL_EVIDENCE;

 if((sub->flags|obj->flags)&LSS_SYN_MULTIPLE)
  return LSS_H23_REL_AMBIGUOUS;

 static const struct {
  const char *lemma,*type;
 } rules[]={
  {"sostener","sostiene"},
  {"contradecir","contradice"},
  {"mejorar","mejora"},
  {"explicar","explica"},
  {"causar","causa"},
  {"condicionar","condiciona"},
  {"comparar","compara"},
  {"pertenecer","pertenece"},
  {"incluir","incluye"},
  {"relacionar","relaciona"}
 };

 const char *type=NULL;

 for(size_t i=0;i<sizeof(rules)/sizeof(rules[0]);i++) {
  if(!strcmp(lemma,rules[i].lemma)) {
   type=rules[i].type;
   break;
  }
 }

 if(!type) return LSS_H23_REL_UNMAPPED;

 out->subject=sub->dependent;
 out->predicate=sub->head;
 out->object=obj->dependent;
 out->type=type;
 out->rule="lss.h23.es.lemma.roles.v1";

 out->evidence=(lss_h23_evidence){
  id,"lss.h23.syntax.evidence.v1",
  a.start<b.start?a.start:b.start,
  a.end>b.end?a.end:b.end
 };

 return LSS_H23_REL_OK;
}

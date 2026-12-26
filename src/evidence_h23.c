#include "vmar_lss_pln/evidence_h23.h"
#include "vmar_lss/lss.h"
#include <string.h>

static int boundary(const char *s,size_t n,size_t p) {
 return p<=n &&
        (p==n || (((unsigned char)s[p]&0xc0)!=0x80));
}

static int nominal(lss_syn_pos p) {
 return p==LSS_SYN_NOUN || p==LSS_SYN_PRON;
}

lss_h23_status lss_h23_validate_edge(
 const char *text,const char *id,
 const lss_syn_token *t,size_t n,
 const lss_syn_edge *e,lss_h23_evidence *out
) {
 if(!out) return LSS_H23_ARGUMENT;

 *out=(lss_h23_evidence){0};

 if(!text || !id || !*id || !t || !e ||
    !n || n>4096 || e->head>=n ||
    e->dependent>=n || e->head==e->dependent)
  return LSS_H23_ARGUMENT;

 size_t len=strlen(text);

 if(vmar_lss_utf8_validate(text,len)!=VMAR_LSS_OK)
  return LSS_H23_UTF8;

 for(size_t i=0;i<n;i++) {
  if(t[i].start>=t[i].end ||
     !boundary(text,len,t[i].start) ||
     !boundary(text,len,t[i].end) ||
     (i && (t[i-1].end>t[i].start ||
            t[i-1].clause>t[i].clause)))
   return LSS_H23_SPAN;

  if(t[i].pos<LSS_SYN_OTHER ||
     t[i].pos>LSS_SYN_BOUNDARY ||
     t[i].number<LSS_SYN_UNKNOWN ||
     t[i].number>LSS_SYN_PLURAL)
   return LSS_H23_ARGUMENT;
 }

 size_t h=e->head,d=e->dependent;

 if(t[h].clause!=t[d].clause)
  return LSS_H23_CLAUSE;

 size_t lo=h<d?h:d;
 size_t hi=h>d?h:d;
 size_t start=t[lo].start;
 size_t end=t[hi].end;

 if(e->start!=start || e->end!=end)
  return LSS_H23_SPAN;

 for(size_t i=lo+1;i<hi;i++) {
  if(t[i].pos==LSS_SYN_BOUNDARY ||
     t[i].pos==LSS_SYN_VERB)
   return LSS_H23_RELATION;
 }

 int valid=0;

 switch(e->relation) {
 case LSS_SYN_NSUBJ:
  valid=t[h].pos==LSS_SYN_VERB &&
        nominal(t[d].pos) && d<h;
  break;

 case LSS_SYN_OBJ:
  valid=t[h].pos==LSS_SYN_VERB &&
        nominal(t[d].pos) && d>h;
  break;

 case LSS_SYN_DET_REL:
  valid=t[h].pos==LSS_SYN_NOUN &&
        t[d].pos==LSS_SYN_DET && d+1==h;
  break;

 case LSS_SYN_AMOD:
  valid=t[h].pos==LSS_SYN_NOUN &&
        t[d].pos==LSS_SYN_ADJ && d+1==h;
  break;

 default:
  return LSS_H23_RELATION;
 }

 if(!valid)
  return LSS_H23_RELATION;

 if(e->relation!=LSS_SYN_OBJ &&
    t[h].number && t[d].number &&
    t[h].number!=t[d].number)
  return LSS_H23_RELATION;

 *out=(lss_h23_evidence){
  id,"lss.h23.syntax.evidence.v1",start,end
 };

 return LSS_H23_OK;
}

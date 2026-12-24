#include "vmar_lss_pln/alcance.h"
#include <string.h>
#include <stdlib.h>
#include <stdint.h>
static int eq(const char *a,const char *b) { return a && !strcmp(a,b); }
static int one(const char *s,const char *const *v) {
 if(!s) return 0;
 for(size_t i=0;v[i];i++) if(!strcmp(s,v[i])) return 1;
 return 0;
}
static lss_h15_modality modal(const char *s) {
 static const char *const possibility[]={"puede","pueden","podria","podrian","posible","posiblemente","quizas","quiza",NULL};
 static const char *const obligation[]={"debe","deben","deberia","deberian",NULL};
 static const char *const appearance[]={"parece","parecen","aparentemente",NULL};
 if(one(s,possibility)) return LSS_H15_POSSIBLE;
 if(one(s,obligation)) return LSS_H15_OBLIGATION_OR_INFERENCE;
 if(one(s,appearance)) return LSS_H15_APPEARANCE;
 return LSS_H15_MODAL_NONE;
}
static int utf8(const unsigned char *s) {
 while(*s) {
  unsigned c=*s++,n=0,v=0,min=0;
  if(c<128) continue;
  if(c>=0xc2&&c<=0xdf) {n=1;v=c&31;min=0x80;}
  else if(c>=0xe0&&c<=0xef) {n=2;v=c&15;min=0x800;}
  else if(c>=0xf0&&c<=0xf4) {n=3;v=c&7;min=0x10000;}
  else return 0;
  for(unsigned k=0;k<n;k++) { if((*s&0xc0)!=0x80) return 0; v=(v<<6)|(*s++&63); }
  if(v<min || v>0x10ffff || (v>=0xd800&&v<=0xdfff)) return 0;
 }
 return 1;
}
static void evidence(lss_h15_result *r,const lss_h15_token *t,size_t i,lss_h15_evidence_kind k) {
 if(r->evidence_count>=LSS_H15_MAX_EVIDENCE) {r->issues|=LSS_H15_EVIDENCE_LIMIT;return;}
 r->evidence[r->evidence_count++]=(lss_h15_evidence){i,t[i].start,t[i].end,k};
}
lss_h15_status lss_h15_analyze(const char *text,const char *doc,const lss_h15_token *t,
 size_t n,size_t pred,unsigned ctx,lss_h15_result *out) {
 if(!out) return LSS_H15_ARGUMENT;
 memset(out,0,sizeof(*out));
 if(!text||!doc||!*doc||!t||!n||n>4096||pred>=n||!utf8((const unsigned char*)text)||
    (ctx&~15u)) return LSS_H15_ARGUMENT;
 size_t len=strlen(text);
 for(size_t i=0;i<n;i++) {
  if(!t[i].word||t[i].start>=t[i].end||t[i].end>len||
    ((unsigned char)text[t[i].start]&0xc0)==0x80 ||
    ((unsigned char)text[t[i].end]&0xc0)==0x80 ||
    (i&&(t[i-1].end>t[i].start || t[i-1].clause>t[i].clause))) return LSS_H15_ARGUMENT;
 }
 if(!t[pred].verb) return LSS_H15_ARGUMENT;
 lss_h15_result r={0}; r.document_id=doc;r.rule_id="lss.h15.es.scope.v1";r.predicate=pred;r.context=ctx;
 r.scope_start=t[pred].start;r.scope_end=t[pred].end;
 evidence(&r,t,pred,LSS_H15_E_PREDICATE);
 size_t begin=pred;
 while(begin>0 && pred-begin<5 && t[begin-1].clause==t[pred].clause) {
  size_t j=begin-1;
  if(t[j].verb && modal(t[j].word)==LSS_H15_MODAL_NONE) break;
  begin=j;
 }
 int neg=0,mod=0; size_t ni=SIZE_MAX,mi=SIZE_MAX;
 static const char *const negatives[]={"no","nunca","jamas","tampoco",NULL};
 for(size_t i=begin;i<pred;i++) {
  const char *w=t[i].word;
  if(one(w,negatives)) {
   ++neg;ni=i;evidence(&r,t,i,LSS_H15_E_NEGATION);
   if(i+1<pred && (eq(t[i+1].word,"solo")||eq(t[i+1].word,"solamente")||eq(t[i+1].word,"obstante")))
     r.issues|=LSS_H15_FOCUS;
  } else if(eq(w,"sin")||eq(w,"ni")) {
   r.issues|=LSS_H15_UNCERTAIN_CUE;evidence(&r,t,i,LSS_H15_E_UNCERTAIN);
  } else {
   lss_h15_modality m=modal(w);
   if(m!=LSS_H15_MODAL_NONE) {
    ++mod;mi=i;r.modality=m;evidence(&r,t,i,LSS_H15_E_MODAL);
   }
  }
 }
 if(ctx) r.issues|=LSS_H15_CONTEXT;
 if(neg>1||mod>1) r.issues|=LSS_H15_MULTIPLE;
 if(neg) {r.polarity=LSS_H15_NEGATIVE;r.scope=LSS_H15_PREDICATE;}
 if(mod&&neg) {
  if(ni<mi) {r.scope=LSS_H15_MODAL;r.issues|=LSS_H15_UNCERTAIN_CUE;}
  else r.scope=LSS_H15_PREDICATE;
 }
 if(neg||mod) {
  for(size_t i=1;i<r.evidence_count;i++)
   if(r.evidence[i].start<r.scope_start) r.scope_start=r.evidence[i].start;
 }
 if(r.issues & (LSS_H15_FOCUS|LSS_H15_MULTIPLE|LSS_H15_UNCERTAIN_CUE|LSS_H15_EVIDENCE_LIMIT)) {
  r.scope=LSS_H15_SCOPE_UNKNOWN;
  if(neg || (r.issues&LSS_H15_UNCERTAIN_CUE)) r.polarity=LSS_H15_POL_UNKNOWN;
  if(mod>1) r.modality=LSS_H15_MODAL_UNKNOWN;
 }
 r.certainty=r.issues?LSS_H15_CERT_INDETERMINATE:
  r.modality==LSS_H15_POSSIBLE?LSS_H15_CERT_POSSIBLE:
  r.modality==LSS_H15_MODAL_NONE?LSS_H15_CERT_UNMARKED:LSS_H15_CERT_UNASSESSED;
 r.decision=r.issues?LSS_H15_ABSTAIN:(neg||mod?LSS_H15_QUALIFIED:LSS_H15_PLAIN);
 *out=r;return LSS_H15_OK;
}
lss_h15_status lss_pln_h15_analyze(const lss_pln_analysis *a,const char *text,
 const char *doc,const size_t *clauses,size_t n,size_t pred,unsigned ctx,lss_h15_result *out) {
 if(!a||!a->lexical||n!=a->lexical->count||!n||n>4096||!clauses||!a->lexical->items)
  return LSS_H15_ARGUMENT;
 lss_h15_token *t=calloc(n,sizeof(*t));if(!t) return LSS_H15_MEMORY;
 for(size_t i=0;i<n;i++) {
  const lss_lex_result *v=&a->lexical->items[i];
  t[i]=(lss_h15_token){v->normalized,v->start,v->end,clauses[i],
    v->category && !strcmp(v->category,"verbo")};
 }
 lss_h15_status rc=lss_h15_analyze(text,doc,t,n,pred,ctx,out);
 free(t);return rc;
}

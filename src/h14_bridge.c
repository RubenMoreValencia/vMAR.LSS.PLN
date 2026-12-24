#include "vmar_lss_pln/coref.h"
#include <limits.h>
#include <stdint.h>
#include <stdlib.h>
/* R .C: inputs and outputs are caller-owned int arrays. Candidate capacity is
   at most n * mention_window. Indices exported to R are 1-based; 0 = absent. */
void lss_h14_resolve(int *n,int *start,int *end,int *sentence,int *kind,int *gender,
 int *number,int *person,int *role,int *sw,int *mw,int *minimum,int *margin,
 int *capacity,int *needed,int *status,int *root,int *ante,int *reason,
 int *first,int *count,int *ca,int *cr,int *score,int *agreement) {
 *status=LSS_CF_ARGUMENT; *needed=0;
 if(*n<0||*n>4096||*capacity<0||*sw<0||*mw<0) return;
 size_t len=(size_t)*n,need=0;
 lss_coref_mention *m=len?calloc(len,sizeof(*m)):NULL;
 lss_coref_decision *d=len?calloc(len,sizeof(*d)):NULL;
 lss_coref_candidate *c=NULL;
 if(len&&(!m||!d)) { *status=LSS_CF_MEMORY; goto done; }
 for(size_t i=0;i<len;i++) {
  if(start[i]<0||end[i]<0||sentence[i]<0||person[i]<0) goto done;
  m[i]=(lss_coref_mention){(size_t)start[i],(size_t)end[i],(size_t)sentence[i],
    (lss_coref_kind)kind[i],(lss_cf_gender)gender[i],(lss_cf_number)number[i],
    (unsigned)person[i],(lss_cf_role)role[i]};
 }
 lss_coref_config cfg={(unsigned)*sw,(unsigned)*mw,*minimum,*margin};
 lss_coref_status rc=lss_coref_resolve(m,len,&cfg,NULL,0,NULL,0,&need);
 if(rc!=LSS_CF_OK||need>INT_MAX) { *status=rc; goto done; }
 *needed=(int)need;
 if((size_t)*capacity<need) { *status=LSS_CF_CAPACITY; goto done; }
 c=need?calloc(need,sizeof(*c)):NULL;
 if(need&&!c) { *status=LSS_CF_MEMORY; goto done; }
 /* A non-null decision buffer distinguishes an execution from a size query. */
 lss_coref_decision empty;
 rc=lss_coref_resolve(m,len,&cfg,len?d:&empty,len,c,need,&need);
 *status=rc;
 if(rc!=LSS_CF_OK) goto done;
 for(size_t i=0;i<len;i++) {
  root[i]=d[i].root==SIZE_MAX?0:(int)d[i].root+1;
  ante[i]=d[i].antecedent==SIZE_MAX?0:(int)d[i].antecedent+1;
  reason[i]=(int)d[i].reason; first[i]=(int)d[i].first; count[i]=(int)d[i].count;
 }
 for(size_t i=0;i<need;i++) {
  ca[i]=(int)c[i].antecedent+1; cr[i]=(int)c[i].root+1;
  score[i]=c[i].score; agreement[i]=(int)c[i].agreement;
 }
done:
 free(c); free(d); free(m);
}
/* Extract provisional single-token mentions from a single-sentence PLN text.
   Caller supplies arrays of 4096 integers for output. */
void lss_h14_text(char **path,char **text,int *n,int *start,int *end,int *sentence,
 int *kind,int *gender,int *number,int *person,int *role,int *status) {
 *n=0; *status=10;
 lss_es_bundle *es=NULL; lss_lex_engine *lex=NULL; lss_pln_engine *p=NULL;
 lss_pln_analysis *a=NULL; lss_es_error err; size_t *sent=NULL;
 lss_coref_mention *m=NULL; size_t need=0;
 if(lss_es_load(*path,&es,&err)!=LSS_ES_OK ||
    lss_lex_create(es,LSS_LEX_LEGACY_ES,&lex)!=LSS_LEX_OK ||
    lss_pln_create(lex,es,&p)!=LSS_PLN_OK ||
    lss_pln_analyze(p,*text,"",&a)!=LSS_PLN_OK) goto done;
 size_t count=a->lexical->count;
 if(count>4096) goto done;
 sent=count?calloc(count,sizeof(*sent)):NULL;
 if(count&&!sent) goto done;
 if(lss_pln_coref_mentions(a,sent,count,NULL,0,&need)!=LSS_CF_OK) goto done;
 m=need?calloc(need,sizeof(*m)):NULL;
 if(need&&!m) goto done;
 if(lss_pln_coref_mentions(a,sent,count,m,need,&need)!=LSS_CF_OK) goto done;
 for(size_t i=0;i<need;i++) {
  if(m[i].end>INT_MAX) goto done;
  start[i]=(int)m[i].start; end[i]=(int)m[i].end; sentence[i]=(int)m[i].sentence;
  kind[i]=(int)m[i].kind; gender[i]=(int)m[i].gender; number[i]=(int)m[i].number;
  person[i]=(int)m[i].person; role[i]=(int)m[i].role;
 }
 *n=(int)need; *status=0;
done:
 free(m); free(sent); lss_pln_analysis_free(a); lss_pln_free(p); lss_lex_free(lex); lss_es_free(es);
}

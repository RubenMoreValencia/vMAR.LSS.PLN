#include "vmar_lss_pln/pln.h"
#include <limits.h>
#include <stdlib.h>
#include <string.h>
/* Stable .C boundary: all scalars passed by address, no ownership crosses R. */
static void export_edges(const lss_syn_edge *e,size_t n,int *h,int *d,int *s,
 int *end,int *rel,int *flags) {
 for(size_t i=0;i<n;i++) {
  h[i]=(int)e[i].head+1; d[i]=(int)e[i].dependent+1;
  s[i]=(int)e[i].start; end[i]=(int)e[i].end;
  rel[i]=(int)e[i].relation; flags[i]=(int)e[i].flags;
 }
}
void lss_h13_tagged(int *n,int *start,int *end,int *pos,int *num,int *clause,
 int *distance,int *cap,int *needed,int *status,int *h,int *d,int *s,int *z,
 int *rel,int *flags) {
 *status=LSS_SYN_ARGUMENT; *needed=0;
 if(*n<0||*n>4096||*cap<0||*distance<1||*distance>32) return;
 lss_syn_token *t=*n?calloc((size_t)*n,sizeof(*t)):NULL;
 if(*n&&!t) { *status=LSS_SYN_MEMORY; return; }
 for(int i=0;i<*n;i++) {
  if(start[i]<0||end[i]<0||clause[i]<0) { free(t); return; }
  t[i]=(lss_syn_token){(size_t)start[i],(size_t)end[i],
   (lss_syn_pos)pos[i],(lss_syn_number)num[i],(size_t)clause[i]};
 }
 size_t need=0;
 lss_syn_status rc=lss_syn_candidates(t,(size_t)*n,(size_t)*distance,NULL,0,&need);
 if(rc!=LSS_SYN_OK||need>INT_MAX) { free(t); return; }
 *needed=(int)need;
 if(!*cap) { *status=LSS_SYN_OK; free(t); return; }
 if(need>(size_t)*cap) { *status=LSS_SYN_CAPACITY; free(t); return; }
 lss_syn_edge *e=need?calloc(need,sizeof(*e)):NULL;
 if(need&&!e) { *status=LSS_SYN_MEMORY; free(t); return; }
 rc=lss_syn_candidates(t,(size_t)*n,(size_t)*distance,e,need,&need);
 if(rc==LSS_SYN_OK) export_edges(e,need,h,d,s,z,rel,flags);
 *status=rc; free(e); free(t);
}
/* One explicitly supplied clause, unknown number. Returns lexical tags so the
   R oracle can independently check syntax over the same tokenization. */
void lss_h13_text(char **path,char **text,int *distance,int *cap,int *nt,
 int *starts,int *ends,int *pos,int *needed,int *status,
 int *h,int *d,int *s,int *z,int *rel,int *flags) {
 *status=10; *nt=0; *needed=0;
 lss_es_bundle *es=NULL; lss_lex_engine *lex=NULL; lss_pln_engine *pln=NULL;
 lss_pln_analysis *a=NULL; lss_es_error err;
 size_t *clauses=NULL; lss_syn_edge *edges=NULL;
 if(*distance<1||*distance>32||*cap<0) goto done;
 if(lss_es_load(*path,&es,&err)!=LSS_ES_OK ||
    lss_lex_create(es,LSS_LEX_LEGACY_ES,&lex)!=LSS_LEX_OK ||
    lss_pln_create(lex,es,&pln)!=LSS_PLN_OK ||
    lss_pln_analyze(pln,*text,"",&a)!=LSS_PLN_OK) goto done;
 size_t n=a->lexical->count, need=0;
 if(n>4096) goto done;
 clauses=n?calloc(n,sizeof(*clauses)):NULL;
 if(n&&!clauses) goto done;
 *nt=(int)n;
 for(size_t i=0;i<n;i++) {
  lss_lex_result *v=&a->lexical->items[i];
  if(v->start>INT_MAX||v->end>INT_MAX) goto done;
  starts[i]=(int)v->start; ends[i]=(int)v->end; pos[i]=0;
  const char *c=v->category;
  if(c) {
   /* Match the documented PLN category mapping. */
   if(!strcmp(c,"sustantivo")) pos[i]=LSS_SYN_NOUN;
   else if(!strcmp(c,"pronombre")) pos[i]=LSS_SYN_PRON;
   else if(!strcmp(c,"verbo")) pos[i]=LSS_SYN_VERB;
   else if(!strcmp(c,"articulo")||!strcmp(c,"determinante")) pos[i]=LSS_SYN_DET;
   else if(!strcmp(c,"adjetivo")) pos[i]=LSS_SYN_ADJ;
  }
 }
 lss_syn_status rc=lss_pln_syntax_candidates(a,clauses,NULL,n,(size_t)*distance,NULL,0,&need);
 if(rc!=LSS_SYN_OK||need>INT_MAX) goto done;
 *needed=(int)need;
 if(!*cap) { *status=LSS_SYN_OK; goto done; }
 if(need>(size_t)*cap) { *status=LSS_SYN_CAPACITY; goto done; }
 edges=need?calloc(need,sizeof(*edges)):NULL;
 if(need&&!edges) goto done;
 rc=lss_pln_syntax_candidates(a,clauses,NULL,n,(size_t)*distance,edges,need,&need);
 if(rc==LSS_SYN_OK) export_edges(edges,need,h,d,s,z,rel,flags);
 *status=rc;
done:
 free(edges); free(clauses); lss_pln_analysis_free(a); lss_pln_free(pln);
 lss_lex_free(lex); lss_es_free(es);
}

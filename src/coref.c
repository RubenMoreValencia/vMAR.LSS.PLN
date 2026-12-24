#include "vmar_lss_pln/coref.h"
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
static int compatible(const lss_coref_mention *a,const lss_coref_mention *b,
 unsigned *agreement) {
 unsigned f=0;
 if(a->gender && b->gender) { if(a->gender!=b->gender) return 0; f|=1; }
 if(a->number && b->number) { if(a->number!=b->number) return 0; f|=2; }
 if(a->person && b->person) { if(a->person!=b->person) return 0; f|=4; }
 *agreement=f; return 1;
}
static int valid(const lss_coref_mention *m,size_t n,const lss_coref_config *c) {
 if(!c || (n&&!m) || n>4096 || c->sentence_window>8 ||
    c->mention_window<1 || c->mention_window>64 || c->min_score<0 ||
    c->min_score>20 || c->margin<1 || c->margin>20) return 0;
 for(size_t i=0;i<n;i++) {
  const lss_coref_mention *v=&m[i];
  if(v->start>=v->end || (i && (m[i-1].end>v->start || m[i-1].sentence>v->sentence)) ||
     v->kind<LSS_COREF_NOMINAL || v->kind>LSS_COREF_EXTERNAL ||
     v->gender<LSS_CF_UNKNOWN || v->gender>LSS_CF_NEUT ||
     v->number<LSS_CF_NUM_UNKNOWN || v->number>LSS_CF_PL ||
     v->person>3 || v->role<LSS_CF_ROLE_UNKNOWN || v->role>LSS_CF_OTHER) return 0;
 }
 return 1;
}
lss_coref_status lss_coref_resolve(const lss_coref_mention *m,size_t n,
 const lss_coref_config *cfg,lss_coref_decision *dec,size_t dc,
 lss_coref_candidate *cand,size_t cc,size_t *needed) {
 if(!needed) return LSS_CF_ARGUMENT;
 *needed=0;
 if(!valid(m,n,cfg) || (!dec&&dc) || (!cand&&cc) || (!dec&&cand)) return LSS_CF_ARGUMENT;
 /* Work privately so query and insufficient-capacity calls never alter outputs. */
 lss_coref_decision *tmp=n?calloc(n,sizeof(*tmp)):NULL;
 if(n&&!tmp) return LSS_CF_MEMORY;
 size_t total=0;
 for(size_t i=0;i<n;i++) {
  lss_coref_decision *v=&tmp[i];
  v->root=v->antecedent=SIZE_MAX; v->first=total;
  if(m[i].kind==LSS_COREF_EXTERNAL ||
     (m[i].kind==LSS_COREF_PRONOUN && (m[i].person==1 || m[i].person==2))) {
   v->reason=LSS_CF_DEICTIC; continue;
  }
  if(m[i].kind!=LSS_COREF_PRONOUN) { v->reason=LSS_CF_ROOT; v->root=i; continue; }
  int best=-100,second=-100; size_t best_j=SIZE_MAX,best_root=SIZE_MAX;
  for(size_t step=1;step<=cfg->mention_window && step<=i;step++) {
   size_t j=i-step, gap=m[i].sentence-m[j].sentence;
   if(gap>cfg->sentence_window) break;
   size_t root=tmp[j].root; unsigned ag=0,root_ag=0;
   if(root==SIZE_MAX || !compatible(&m[i],&m[j],&ag) ||
      !compatible(&m[i],&m[root],&root_ag)) continue;
   int score=4+(step<=4?5-(int)step:0)-2*(int)gap+
      (m[j].role==LSS_CF_SUBJECT?2:0)+(ag&1?2:0)+(ag&2?2:0)+(ag&4?1:0);
   ++total; ++v->count;
   /* Compare distinct roots. A repeated mention of the same root is not a rival. */
   if(score>best) {
    if(root!=best_root) second=best;
    best=score; best_j=j; best_root=root;
   } else if(root!=best_root && score>second) second=score;
  }
  if(best_j==SIZE_MAX) v->reason=LSS_CF_NO_CANDIDATE;
  else if(best<cfg->min_score) v->reason=LSS_CF_LOW_SCORE;
  else if(second!=-100 && best-second<cfg->margin) v->reason=LSS_CF_AMBIGUOUS;
  else { v->reason=LSS_CF_RESOLVED; v->root=best_root; v->antecedent=best_j; }
 }
 *needed=total;
 if(!dec && !cand) { free(tmp); return LSS_CF_OK; }
 /* Candidates must be emitted only after capacity is known. */
 if(dc<n || cc<total) { free(tmp); return LSS_CF_CAPACITY; }
 if(n) memcpy(dec,tmp,n*sizeof(*dec));
 for(size_t i=0;i<n;i++) if(m[i].kind==LSS_COREF_PRONOUN && tmp[i].count) {
  size_t at=tmp[i].first;
  for(size_t step=1;step<=cfg->mention_window && step<=i;step++) {
   size_t j=i-step,gap=m[i].sentence-m[j].sentence; unsigned ag=0;
   if(gap>cfg->sentence_window) break;
   unsigned root_ag=0;
   if(tmp[j].root==SIZE_MAX || !compatible(&m[i],&m[j],&ag) ||
      !compatible(&m[i],&m[tmp[j].root],&root_ag)) continue;
   int score=4+(step<=4?5-(int)step:0)-2*(int)gap+
      (m[j].role==LSS_CF_SUBJECT?2:0)+(ag&1?2:0)+(ag&2?2:0)+(ag&4?1:0);
   cand[at++]=(lss_coref_candidate){j,tmp[j].root,score,ag};
  }
 }
 free(tmp); return LSS_CF_OK;
}
lss_coref_status lss_pln_coref_mentions(const lss_pln_analysis *a,const size_t *sent,
 size_t count,lss_coref_mention *out,size_t cap,size_t *needed) {
 if(!needed) return LSS_CF_ARGUMENT;
 *needed=0;
 if(!a || !a->lexical || count!=a->lexical->count || count>4096 ||
   (count&&(!sent||!a->lexical->items)) || (!out&&cap)) return LSS_CF_ARGUMENT;
 for(size_t i=0;i<count;i++) {
  if(i && sent[i]<sent[i-1]) return LSS_CF_ARGUMENT;
  const char *c=a->lexical->items[i].category;
  if(c && (!strcmp(c,"sustantivo") || !strcmp(c,"pronombre") ||
     !strcmp(c,"nombre_propio"))) ++*needed;
 }
 if(!out) return LSS_CF_OK;
 if(cap<*needed) return LSS_CF_CAPACITY;
 size_t k=0;
 for(size_t i=0;i<count;i++) {
  const lss_lex_result *v=&a->lexical->items[i]; const char *c=v->category;
  if(!c) continue;
  int kind=!strcmp(c,"sustantivo")?LSS_COREF_NOMINAL:
   !strcmp(c,"pronombre")?LSS_COREF_PRONOUN:
   !strcmp(c,"nombre_propio")?LSS_COREF_PROPER:-1;
  if(kind>=0) out[k++]=(lss_coref_mention){v->start,v->end,sent[i],
    (lss_coref_kind)kind,LSS_CF_UNKNOWN,LSS_CF_NUM_UNKNOWN,0,LSS_CF_ROLE_UNKNOWN};
 }
 return LSS_CF_OK;
}

#include "vmar_lss_pln/pln.h"
#include <stdlib.h>
#include <string.h>
static lss_syn_pos category(const char *s) {
 if(!s) return LSS_SYN_OTHER;
 if(!strcmp(s,"sustantivo")) return LSS_SYN_NOUN;
 if(!strcmp(s,"pronombre")) return LSS_SYN_PRON;
 if(!strcmp(s,"verbo")) return LSS_SYN_VERB;
 if(!strcmp(s,"articulo")||!strcmp(s,"determinante")) return LSS_SYN_DET;
 if(!strcmp(s,"adjetivo")) return LSS_SYN_ADJ;
 return LSS_SYN_OTHER;
}
lss_syn_status lss_pln_syntax_candidates(const lss_pln_analysis *a,
 const size_t *clauses,const lss_syn_number *numbers,size_t count,
 size_t distance,lss_syn_edge *out,size_t cap,size_t *needed) {
 if(!needed) return LSS_SYN_ARGUMENT;
 *needed=0;
 if(!a || !a->lexical || count!=a->lexical->count || count>4096 ||
    (count && (!clauses || !a->lexical->items))) return LSS_SYN_ARGUMENT;
 lss_syn_token *tokens=count?calloc(count,sizeof(*tokens)):NULL;
 if(count && !tokens) return LSS_SYN_MEMORY;
 for(size_t i=0;i<count;i++) {
  const lss_lex_result *v=&a->lexical->items[i];
  tokens[i]=(lss_syn_token){v->start,v->end,category(v->category),
      numbers?numbers[i]:LSS_SYN_UNKNOWN,clauses[i]};
 }
 lss_syn_status status=lss_syn_candidates(tokens,count,distance,out,cap,needed);
 free(tokens); return status;
}

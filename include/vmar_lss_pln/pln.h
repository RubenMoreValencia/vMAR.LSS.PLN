#ifndef VMAR_LSS_PLN_H
#define VMAR_LSS_PLN_H
#include "vmar_lss_lexico/lexico.h"
#include "vmar_lss_pln/syntax.h"
#ifdef __cplusplus
extern "C" {
#endif
#define LSS_PLN_VERSION "0.1.0-h05"
typedef enum { LSS_PLN_OK=0,LSS_PLN_ARGUMENT=1,LSS_PLN_UTF8=2,LSS_PLN_MEMORY=3 } lss_pln_status;
typedef struct lss_pln_engine lss_pln_engine;
enum { LSS_PLN_INITIAL=1,LSS_PLN_TRANSITION=2,LSS_PLN_CONTEXT=4,
 LSS_PLN_EVIDENCE=8,LSS_PLN_CHANGE=16,LSS_PLN_SELECTED=32 };
typedef struct { unsigned flags; const char *selection_rule; } lss_pln_annotation;
typedef struct { size_t head,dependent,start,end; const char *type,*rule; } lss_pln_edge;
typedef struct {
 lss_lex_analysis *lexical;
 const char *intent,*module,*response_type,*requires_evidence,*difficulty,*intent_rule,*pattern_id;
 double base_score;
 size_t registered,unknown_unique,edge_count;
 lss_pln_annotation *annotations;
 lss_pln_edge *edges;
 char *response,*traced_response;
} lss_pln_analysis;
/* Engine borrows both dependencies. Analysis owns arrays and response; metadata
   strings borrow the ES bundle or static storage. Free analyses before bundle. */
lss_pln_status lss_pln_create(const lss_lex_engine *,const lss_es_bundle *,lss_pln_engine **);
void lss_pln_free(lss_pln_engine *);
lss_pln_status lss_pln_analyze(const lss_pln_engine *,const char *text,const char *question,lss_pln_analysis **);
void lss_pln_analysis_free(lss_pln_analysis *);
/* H13 adapter. clauses has one nondecreasing ID per lexical token. numbers may
   be NULL (unknown) or contain count elements. Output follows syntax.h. */
lss_syn_status lss_pln_syntax_candidates(const lss_pln_analysis *analysis,
 const size_t *clauses,const lss_syn_number *numbers,size_t count,
 size_t max_distance,lss_syn_edge *out,size_t capacity,size_t *needed);
#ifdef __cplusplus
}
#endif
#endif

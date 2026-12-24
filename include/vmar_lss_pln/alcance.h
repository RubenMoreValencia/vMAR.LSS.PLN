#ifndef VMAR_LSS_ALCANCE_H
#define VMAR_LSS_ALCANCE_H
#include "vmar_lss_pln/pln.h"
#ifdef __cplusplus
extern "C" {
#endif
typedef enum { LSS_H15_UNMARKED, LSS_H15_NEGATIVE, LSS_H15_POL_UNKNOWN } lss_h15_polarity;
typedef enum { LSS_H15_MODAL_NONE, LSS_H15_POSSIBLE, LSS_H15_OBLIGATION_OR_INFERENCE,
 LSS_H15_APPEARANCE, LSS_H15_MODAL_UNKNOWN } lss_h15_modality;
typedef enum { LSS_H15_SCOPE_NONE, LSS_H15_PREDICATE, LSS_H15_MODAL,
 LSS_H15_SCOPE_UNKNOWN } lss_h15_scope;
typedef enum { LSS_H15_CERT_UNASSESSED, LSS_H15_CERT_UNMARKED, LSS_H15_CERT_POSSIBLE,
 LSS_H15_CERT_INDETERMINATE } lss_h15_certainty;
typedef enum { LSS_H15_PLAIN, LSS_H15_QUALIFIED, LSS_H15_ABSTAIN } lss_h15_decision;
enum { LSS_H15_QUESTION=1, LSS_H15_CONDITIONAL=2, LSS_H15_QUOTED=4,
 LSS_H15_INCOMPLETE=8 };
enum { LSS_H15_CONTEXT=1, LSS_H15_MULTIPLE=2, LSS_H15_FOCUS=4,
 LSS_H15_UNCERTAIN_CUE=8, LSS_H15_EVIDENCE_LIMIT=16 };
typedef enum { LSS_H15_E_PREDICATE, LSS_H15_E_NEGATION, LSS_H15_E_MODAL,
 LSS_H15_E_UNCERTAIN } lss_h15_evidence_kind;
typedef struct { const char *word; size_t start,end,clause; int verb; } lss_h15_token;
typedef struct { size_t token,start,end; lss_h15_evidence_kind kind; } lss_h15_evidence;
enum { LSS_H15_MAX_EVIDENCE=8 };
typedef struct {
 const char *document_id; /* borrowed, caller retains ownership */
 const char *rule_id; /* static */
 size_t predicate,scope_start,scope_end,evidence_count;
 lss_h15_polarity polarity; lss_h15_modality modality; lss_h15_scope scope;
 lss_h15_decision decision; lss_h15_certainty certainty; unsigned issues,context;
 lss_h15_evidence evidence[LSS_H15_MAX_EVIDENCE];
} lss_h15_result;
typedef enum { LSS_H15_OK, LSS_H15_ARGUMENT, LSS_H15_MEMORY } lss_h15_status;
/* word is a lowercase, accent-folded Spanish form. Offsets are UTF-8 bytes
   in text. Clause IDs are supplied by the caller. This is a bounded heuristic. */
lss_h15_status lss_h15_analyze(const char *text,const char *document_id,
 const lss_h15_token *tokens,size_t count,size_t predicate,unsigned context,
 lss_h15_result *out);
lss_h15_status lss_pln_h15_analyze(const lss_pln_analysis *analysis,const char *text,
 const char *document_id,const size_t *clauses,size_t count,size_t predicate,
 unsigned context,lss_h15_result *out);
#ifdef __cplusplus
}
#endif
#endif

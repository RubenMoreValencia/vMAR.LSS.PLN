#ifndef VMAR_LSS_COREF_H
#define VMAR_LSS_COREF_H
#include "vmar_lss_pln/pln.h"
#ifdef __cplusplus
extern "C" {
#endif
typedef enum { LSS_COREF_NOMINAL, LSS_COREF_PROPER, LSS_COREF_PRONOUN,
 LSS_COREF_EXTERNAL } lss_coref_kind;
typedef enum { LSS_CF_UNKNOWN, LSS_CF_MASC, LSS_CF_FEM, LSS_CF_NEUT } lss_cf_gender;
typedef enum { LSS_CF_NUM_UNKNOWN, LSS_CF_SG, LSS_CF_PL } lss_cf_number;
typedef enum { LSS_CF_ROLE_UNKNOWN, LSS_CF_SUBJECT, LSS_CF_OBJECT, LSS_CF_OTHER } lss_cf_role;
typedef struct {
 size_t start,end,sentence; /* Original UTF-8 byte offsets, half-open. */
 lss_coref_kind kind; lss_cf_gender gender; lss_cf_number number;
 unsigned person; /* 0 unknown, 1..3 */
 lss_cf_role role;
} lss_coref_mention;
typedef enum { LSS_CF_ROOT, LSS_CF_RESOLVED, LSS_CF_NO_CANDIDATE,
 LSS_CF_LOW_SCORE, LSS_CF_AMBIGUOUS, LSS_CF_DEICTIC } lss_cf_reason;
typedef struct {
 size_t antecedent,root; int score; unsigned agreement;
} lss_coref_candidate;
typedef struct {
 size_t root,antecedent; /* SIZE_MAX when unresolved; ROOT points to itself. */
 size_t first,count; /* Slice in candidate output, in reverse mention order. */
 lss_cf_reason reason;
} lss_coref_decision;
typedef struct { unsigned sentence_window,mention_window; int min_score,margin; } lss_coref_config;
typedef enum { LSS_CF_OK, LSS_CF_ARGUMENT, LSS_CF_CAPACITY, LSS_CF_MEMORY } lss_coref_status;
/* Caller owns all arrays. Query with both outputs NULL and capacities 0.
   decisions require n slots, candidates require *needed. No writes on capacity error.
   Ordered, nonoverlapping mentions from one document. No cataphora. */
lss_coref_status lss_coref_resolve(const lss_coref_mention *m,size_t n,
 const lss_coref_config *cfg,lss_coref_decision *dec,size_t dec_cap,
 lss_coref_candidate *candidates,size_t cand_cap,size_t *needed);
/* Provisional single-token nominal/pronoun mentions from PLN lexical categories.
   Sentence IDs must be supplied per token. Features and roles remain unknown. */
lss_coref_status lss_pln_coref_mentions(const lss_pln_analysis *a,const size_t *sentences,
 size_t count,lss_coref_mention *out,size_t cap,size_t *needed);
#ifdef __cplusplus
}
#endif
#endif

#ifndef VMAR_LSS_SEMANTIC_H23_H
#define VMAR_LSS_SEMANTIC_H23_H

#include "vmar_lss_pln/evidence_h23.h"

#ifdef __cplusplus
extern "C" {
#endif

typedef enum {
 LSS_H23_REL_OK,
 LSS_H23_REL_ARGUMENT,
 LSS_H23_REL_EVIDENCE,
 LSS_H23_REL_AMBIGUOUS,
 LSS_H23_REL_UNMAPPED
} lss_h23_rel_status;

typedef struct {
 size_t subject, predicate, object;
 const char *type, *rule;
 lss_h23_evidence evidence;
} lss_h23_relation;

/* El lema corresponde al predicado comun.
   La relacion es candidata.
   Polaridad y modalidad requieren evaluacion posterior.
   document_id permanece bajo propiedad del llamador. */

lss_h23_rel_status lss_h23_relation_candidate(
 const char *text,
 const char *document_id,
 const lss_syn_token *tokens,
 size_t count,
 const lss_syn_edge *subject,
 const lss_syn_edge *object,
 const char *predicate_lemma,
 lss_h23_relation *out
);

#ifdef __cplusplus
}
#endif
#endif

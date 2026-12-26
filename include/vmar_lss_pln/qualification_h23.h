#ifndef VMAR_LSS_QUALIFICATION_H23_H
#define VMAR_LSS_QUALIFICATION_H23_H

#include "vmar_lss_pln/semantic_h23.h"
#include "vmar_lss_pln/alcance.h"

#ifdef __cplusplus
extern "C" {
#endif

typedef enum {
 LSS_H23_QUAL_OK,
 LSS_H23_QUAL_ARGUMENT,
 LSS_H23_QUAL_MISMATCH
} lss_h23_qual_status;

typedef struct {
 lss_h23_relation relation;
 lss_h15_polarity polarity;
 lss_h15_modality modality;
 lss_h15_decision decision;
 lss_h15_certainty certainty;
 unsigned issues;
 size_t scope_start, scope_end;
 size_t evidence_start, evidence_end;
 const char *rule;
} lss_h23_qualification;

/* Los argumentos deben pertenecer al mismo documento.
   OK indica una proyeccion estructural valida.
   La decision puede ser PLAIN, QUALIFIED o ABSTAIN.
   Los identificadores permanecen bajo propiedad del llamador. */

lss_h23_qual_status lss_h23_qualify(
 const char *text,
 const char *document_id,
 const lss_syn_token *tokens,
 size_t count,
 const lss_h23_relation *relation,
 const lss_h15_result *scope,
 lss_h23_qualification *out);

#ifdef __cplusplus
}
#endif
#endif

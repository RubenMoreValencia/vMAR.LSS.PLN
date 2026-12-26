#ifndef VMAR_LSS_EVIDENCE_H23_H
#define VMAR_LSS_EVIDENCE_H23_H

#include "vmar_lss_pln/syntax.h"

#ifdef __cplusplus
extern "C" {
#endif

typedef enum {
 LSS_H23_OK,
 LSS_H23_ARGUMENT,
 LSS_H23_UTF8,
 LSS_H23_SPAN,
 LSS_H23_RELATION,
 LSS_H23_CLAUSE
} lss_h23_status;

typedef struct {
 const char *document_id;
 const char *validator;
 size_t start,end;
} lss_h23_evidence;

/* document_id is borrowed.
   validator is static.
   Offsets are original UTF-8 bytes [start,end).
   Validates structural provenance of an H13 candidate. */

lss_h23_status lss_h23_validate_edge(
 const char *text,
 const char *document_id,
 const lss_syn_token *tokens,
 size_t count,
 const lss_syn_edge *edge,
 lss_h23_evidence *out
);

#ifdef __cplusplus
}
#endif

#endif

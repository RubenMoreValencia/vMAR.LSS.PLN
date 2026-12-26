#include "vmar_lss_pln/qualification_h23.h"
#include "vmar_lss/lss.h"
#include <string.h>

static int boundary(const char *s, size_t n, size_t p) {
 return p <= n &&
  (p == n || (((unsigned char)s[p] & 0xc0) != 0x80));
}

lss_h23_qual_status lss_h23_qualify(
 const char *text, const char *id,
 const lss_syn_token *t, size_t n,
 const lss_h23_relation *r,
 const lss_h15_result *s,
 lss_h23_qualification *out) {

 if (!out) return LSS_H23_QUAL_ARGUMENT;
 *out = (lss_h23_qualification){0};

 if (!text || !id || !*id || !t || !n ||
     n > 4096 || !r || !s)
  return LSS_H23_QUAL_ARGUMENT;

 size_t len = strlen(text);

 if (vmar_lss_utf8_validate(text, len) != VMAR_LSS_OK)
  return LSS_H23_QUAL_MISMATCH;

 if (!r->type || !r->rule || !r->evidence.document_id ||
     !s->document_id || !s->rule_id ||
     strcmp(id, r->evidence.document_id) ||
     strcmp(id, s->document_id) ||
     strcmp(s->rule_id, "lss.h15.es.scope.v1") ||
     r->subject >= n || r->predicate >= n || r->object >= n ||
     r->subject == r->predicate ||
     r->object == r->predicate ||
     r->subject == r->object ||
     s->predicate != r->predicate ||
     t[r->predicate].pos != LSS_SYN_VERB ||
     !s->evidence_count ||
     s->evidence_count > LSS_H15_MAX_EVIDENCE)
  return LSS_H23_QUAL_MISMATCH;

 for (size_t i = 0; i < n; i++) {
  if (t[i].start >= t[i].end ||
      !boundary(text, len, t[i].start) ||
      !boundary(text, len, t[i].end) ||
      (i && (t[i-1].end > t[i].start ||
             t[i-1].clause > t[i].clause)))
   return LSS_H23_QUAL_MISMATCH;
 }

 size_t a = r->subject;
 size_t b = r->object;
 size_t p = r->predicate;

 if (a >= p || b <= p ||
     t[a].clause != t[p].clause ||
     t[b].clause != t[p].clause ||
     r->evidence.start != t[a].start ||
     r->evidence.end != t[b].end ||
     s->scope_start > s->scope_end ||
     !boundary(text, len, s->scope_start) ||
     !boundary(text, len, s->scope_end) ||
     s->scope_start > t[p].start ||
     s->scope_end < t[p].end ||
     s->decision < LSS_H15_PLAIN ||
     s->decision > LSS_H15_ABSTAIN ||
     s->polarity < LSS_H15_UNMARKED ||
     s->polarity > LSS_H15_POL_UNKNOWN ||
     s->modality < LSS_H15_MODAL_NONE ||
     s->modality > LSS_H15_MODAL_UNKNOWN ||
     s->certainty < LSS_H15_CERT_UNASSESSED ||
     s->certainty > LSS_H15_CERT_INDETERMINATE)
  return LSS_H23_QUAL_MISMATCH;

 int predicate_seen = 0;

 for (size_t i = 0; i < s->evidence_count; i++) {
  const lss_h15_evidence *v = &s->evidence[i];

  if (v->token >= n ||
      v->start != t[v->token].start ||
      v->end != t[v->token].end ||
      t[v->token].clause != t[p].clause ||
      v->start < s->scope_start ||
      v->end > s->scope_end ||
      v->kind < LSS_H15_E_PREDICATE ||
      v->kind > LSS_H15_E_UNCERTAIN)
   return LSS_H23_QUAL_MISMATCH;

  if (v->kind == LSS_H15_E_PREDICATE && v->token == p)
   predicate_seen = 1;
 }

 if (!predicate_seen)
  return LSS_H23_QUAL_MISMATCH;

 out->relation = *r;
 out->polarity = s->polarity;
 out->modality = s->modality;
 out->decision = s->decision;
 out->certainty = s->certainty;
 out->issues = s->issues;
 out->scope_start = s->scope_start;
 out->scope_end = s->scope_end;

 out->evidence_start =
  r->evidence.start < s->scope_start ?
  r->evidence.start : s->scope_start;

 out->evidence_end =
  r->evidence.end > s->scope_end ?
  r->evidence.end : s->scope_end;

 out->rule = "lss.h23.qualify.h15.v1";

 return LSS_H23_QUAL_OK;
}

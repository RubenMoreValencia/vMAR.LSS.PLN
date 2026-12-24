#ifndef VMAR_LSS_SYNTAX_H
#define VMAR_LSS_SYNTAX_H
#include <stddef.h>
#ifdef __cplusplus
extern "C" {
#endif
/* H13: candidate dependencies for pre-tagged tokens. Offsets are original UTF-8 bytes. */
typedef enum { LSS_SYN_OTHER, LSS_SYN_NOUN, LSS_SYN_PRON, LSS_SYN_VERB,
 LSS_SYN_DET, LSS_SYN_ADJ, LSS_SYN_BOUNDARY } lss_syn_pos;
typedef enum { LSS_SYN_UNKNOWN=0, LSS_SYN_SINGULAR=1, LSS_SYN_PLURAL=2 } lss_syn_number;
typedef enum { LSS_SYN_NSUBJ, LSS_SYN_OBJ, LSS_SYN_DET_REL, LSS_SYN_AMOD } lss_syn_relation;
typedef struct { size_t start,end; lss_syn_pos pos; lss_syn_number number;
 size_t clause; } lss_syn_token;
typedef struct { size_t head,dependent,start,end; lss_syn_relation relation;
 unsigned flags; } lss_syn_edge;
enum { LSS_SYN_NUMBER_MATCH=1, LSS_SYN_NUMBER_UNKNOWN=2,
       LSS_SYN_MULTIPLE=4, LSS_SYN_LOCAL_RULE=8 };
typedef enum { LSS_SYN_OK, LSS_SYN_ARGUMENT, LSS_SYN_CAPACITY, LSS_SYN_MEMORY } lss_syn_status;
/* Tokens and output belong to caller. Pass out=NULL, capacity=0 for a size query.
   On CAPACITY no output is written; needed contains the required count.
   Clause IDs must be nondecreasing. Tokens are ordered, disjoint original spans.
   max_distance is 1..32 tokens. Edges are candidates, never confirmed parses. */
lss_syn_status lss_syn_candidates(const lss_syn_token *tokens,size_t count,
 size_t max_distance,lss_syn_edge *out,size_t capacity,size_t *needed);
#ifdef __cplusplus
}
#endif
#endif

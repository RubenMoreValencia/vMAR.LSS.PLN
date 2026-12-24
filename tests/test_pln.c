#include "vmar_lss_pln/pln.h"
#define CHECK(expr) do { if (!(expr)) { fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #expr); return 1; } } while (0)
#include <string.h>
#include <stdio.h>
int main(int argc,char **argv){
 CHECK(argc==2);lss_es_bundle *es=NULL;lss_lex_engine *lex=NULL;lss_pln_engine *p=NULL;
 lss_pln_analysis *a=NULL;lss_es_error err;
 CHECK(lss_es_load(argv[1],&es,&err)==LSS_ES_OK);
 CHECK(lss_lex_create(es,LSS_LEX_LEGACY_ES,&lex)==LSS_LEX_OK);
 CHECK(lss_pln_create(lex,es,&p)==LSS_PLN_OK);
 CHECK(lss_pln_analyze(p,"La calma llega despues de la lluvia","¿Qué cambia en el texto?",&a)==LSS_PLN_OK);
 CHECK(!strcmp(a->intent,"transformacion"));CHECK(a->lexical->count==7);
 CHECK(!strcmp(a->response,"El texto sugiere una transformacion apoyada en: llega, despues."));
 CHECK(strstr(a->traced_response,"trayectoria de transformacion"));lss_pln_analysis_free(a);
 CHECK(lss_pln_analyze(p,"Niño ve sol.","¿Qué evidencia hay?",&a)==LSS_PLN_OK);
 CHECK(!strcmp(a->intent,"evidencia"));
 for(size_t i=0;i<a->edge_count;i++){CHECK(a->edges[i].head<a->lexical->count);CHECK(a->edges[i].dependent<a->lexical->count);CHECK(a->edges[i].end>a->edges[i].start);}
 lss_pln_analysis_free(a);
 CHECK(lss_pln_analyze(p,"","",&a)==LSS_PLN_OK);
 CHECK(a->lexical->count==0&&a->edge_count==0);CHECK(strstr(a->response,"No se encontro"));lss_pln_analysis_free(a);
 CHECK(lss_pln_analyze(p,"zxqabc zxqabc","memoria",&a)==LSS_PLN_OK);
 CHECK(a->unknown_unique==1);CHECK(a->registered==0);lss_pln_analysis_free(a);
 CHECK(lss_pln_analyze(p,"texto","\xff",&a)==LSS_PLN_UTF8&&a==NULL);
 CHECK(lss_pln_analyze(p,"\xff","texto",&a)==LSS_PLN_UTF8&&a==NULL);
 CHECK(lss_pln_analyze(p,NULL,"",&a)==LSS_PLN_ARGUMENT&&a==NULL);
 CHECK(lss_pln_analyze(p,"La evidencia confirma la mejora del proceso","¿Qué relaciones aparecen?",&a)==LSS_PLN_OK);
 CHECK(!strcmp(a->intent,"relaciones"));CHECK(!strcmp(a->intent_rule,"functional"));
 int subject=0,object=0;for(size_t i=0;i<a->edge_count;i++){subject|=!strcmp(a->edges[i].type,"nsubj");object|=!strcmp(a->edges[i].type,"obj");}
 CHECK(subject&&object);
 size_t clauses[32]={0},needed=0; lss_syn_edge candidates[64];
 CHECK(a->lexical->count<=32);
 CHECK(lss_pln_syntax_candidates(a,clauses,NULL,a->lexical->count,6,NULL,0,&needed)==LSS_SYN_OK);
 CHECK(needed>0 && needed<=64);
 CHECK(lss_pln_syntax_candidates(a,clauses,NULL,a->lexical->count,6,candidates,64,&needed)==LSS_SYN_OK);
 for(size_t j=0;j<needed;j++) CHECK(candidates[j].end>candidates[j].start);
 CHECK(lss_pln_syntax_candidates(a,clauses,NULL,0,6,candidates,64,&needed)==LSS_SYN_ARGUMENT);
 lss_pln_analysis_free(a);
 lss_pln_free(p);lss_lex_free(lex);lss_es_free(es);puts("LSS-H05 contracts PASS");return 0;
}

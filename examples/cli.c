#include "vmar_lss_pln/pln.h"
#include <stdio.h>
static void csv(const char *s){putchar('"');for(;*s;s++){if(*s=='"')putchar('"');putchar(*s);}putchar('"');}
int main(int argc,char **argv){
 if(argc!=4){fprintf(stderr,"Uso: lss_pln_cli RECURSOS TEXTO PREGUNTA\n");return 2;}
 lss_es_bundle *es=NULL;lss_lex_engine *lex=NULL;lss_pln_engine *p=NULL;lss_pln_analysis *a=NULL;
 lss_es_error err;
 if(lss_es_load(argv[1],&es,&err)!=LSS_ES_OK){fprintf(stderr,"%s\n",err.message);return 1;}
 int rc=1;
 if(lss_lex_create(es,LSS_LEX_LEGACY_ES,&lex)||lss_pln_create(lex,es,&p)||lss_pln_analyze(p,argv[2],argv[3],&a))goto done;
 puts("intent,rule,pattern,score,tokens,registered,unknown_unique,edges,selected,response,traced_response");
 csv(a->intent);putchar(',');csv(a->intent_rule);putchar(',');csv(a->pattern_id);
 printf(",%.9f,%zu,%zu,%zu,%zu,\"",a->base_score,a->lexical->count,a->registered,a->unknown_unique,a->edge_count);
 int first=1;for(size_t i=0;i<a->lexical->count;i++)if(a->annotations[i].flags&LSS_PLN_SELECTED){if(!first)putchar(' ');printf("%zu",i+1);first=0;}
 printf("\",");csv(a->response);putchar(',');csv(a->traced_response);putchar('\n');rc=0;
done:lss_pln_analysis_free(a);lss_pln_free(p);lss_lex_free(lex);lss_es_free(es);return rc;
}

#include "vmar_lss_pln/pln.h"
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <stdint.h>

struct lss_pln_engine { const lss_lex_engine *lex; const lss_es_bundle *es; };
static const char *safe(const char *s){return s?s:"";}
static int has(const char *s,const char *pattern){
 s=safe(s);
 while(*pattern){const char *e=strchr(pattern,'|');size_t n=e?(size_t)(e-pattern):strlen(pattern);
  if(n){for(const char *p=s;*p;p++){size_t i=0;while(i<n&&p[i]&&tolower((unsigned char)p[i])==(unsigned char)pattern[i])i++;if(i==n)return 1;}}
  if(!e)break;
  pattern=e+1;
 }return 0;
}
typedef struct {const char *pattern,*intent,*module,*type,*level;} rule;
static const rule functional[]={
 {"senal dinamica|senales dinamica|dinamica aparecen|dinamicas aparecen|componentes dinamicos|senales de cambio","senales_dinamicas","modulo_senales_dinamicas","senales_dinamicas","medio"},
 {"relacion|vinculo","relaciones","modulo_relaciones_textuales","relaciones","alto"},
 {"temporal|tiempo|antes|despues|luego|durante|secuencia","temporalidad","modulo_temporalidad_textual","temporalidad","medio"},
 {"trayectoria|ruta del texto|proceso presenta|recorrido","trayectoria","modulo_trayectoria_textual","trayectoria","medio"},
 {"evidencia|sostiene la respuesta|fundamenta|respalda|soporte","evidencia","modulo_evidencia_textual","evidencia","medio"},
 {"contexto|contextual|marco|entorno","contexto","modulo_contexto_textual","contexto","medio"},
 {"causa|causal|por que|porque|debido|provoca|produce|genera","causalidad","modulo_relacion_causal","relacion_causal","alto"},
 {"contraste|contrasta|opone|diferencia|tension|pero|aunque|sin embargo","contraste","modulo_contraste_textual","contraste","alto"},
 {"memoria|recuerda|conserva|guarda","memoria","modulo_memoria_textual","memoria","medio"}
};
/* Word membership score matches the R pattern-token fraction. */
static int word_in(const char *q,const char *p,size_t n){
 while(*q){while(*q==' ')q++;const char *e=strchr(q,' ');size_t m=e?(size_t)(e-q):strlen(q);
 if(m==n&&!memcmp(q,p,n))return 1;
 if(!e)break;
 q=e+1;}return 0;
}
static double score(const char *q,const char *p){
 size_t n=0,k=0;while(*p){while(*p==' ')p++;if(!*p)break;const char *e=strchr(p,' ');size_t len=e?(size_t)(e-p):strlen(p);
 n++;k+=(size_t)word_in(q,p,len);if(!e)break;p=e+1;}return n?(double)k/(double)n:0;
}
static int same(const char *a,const char *b){return !strcmp(safe(a),safe(b));}
static int focus(const char *i,const char *r,const char *t,const char *d,int ev,const char *q){
 int marker=has(r,"marcador_referencial|operador_adicion");
 if(has(i,"transformacion|cambio"))return has(r,"flujo|transicion|transformacion")||has(t,"transformacion|tiempo");
 if(has(i,"emocion|afectivo"))return has(r,"afect|emocion|stock")||has(t,"emocion")||has(d,"afectivo");
 if(has(i,"naturaleza|campo_semantico"))return has(t,"naturaleza|ambiente")||has(d,"naturaleza");
 if(same(i,"contexto"))return !marker&&(has(r,"contexto")||has(t,"naturaleza|espacio|tiempo")||has(d,"naturaleza|ambiente|temporalidad|social|academico|aprendizaje"));
 if(same(i,"senales_dinamicas"))return !marker&&(has(r,"flujo|transformacion|accion|evidencia|stock|contexto")||has(t,"transformacion|accion|aprendizaje|estado|memoria|regimen|control")||has(d,"dinamico|aprendizaje|control|afectivo"));
 if(same(i,"evidencia"))return !marker&&(ev||has(r,"evidencia|stock|flujo|contexto"));
 if(has(i,"trayectoria|relaciones|temporalidad"))return !marker&&(has(r,"stock|flujo|transicion|contexto|evidencia")||has(t,"transformacion|accion|tiempo|estado|memoria|naturaleza|aprendizaje"));
 if(same(i,"causalidad"))return !has(r,"marcador_referencial")&&(has(r,"flujo|transformacion|transicion|evidencia|contexto")||has(t,"causalidad|transformacion|accion|tiempo"));
 if(same(i,"contraste"))return !has(r,"marcador_referencial")&&(has(r,"contraste|flujo|transformacion|evidencia|contexto")||has(t,"contraste|transformacion|estado"));
 if(same(i,"memoria"))return has(r,"memoria|stock")||has(t,"memoria|estado");
 if(has(i,"dsneuralrnas|roles")){
  if(has(q,"memoria"))return has(r,"memoria|stock")||has(t,"memoria|estado");
  if(has(q,"flujo|accion|transicion"))return has(r,"flujo|transicion|accion|transformacion")||has(t,"accion|transformacion|tiempo");
  return *safe(r)&&!marker;
 }
 return has(i,"frecuencia|lexico");
}
lss_pln_status lss_pln_create(const lss_lex_engine *l,const lss_es_bundle *e,lss_pln_engine **out){
 if(!out)return LSS_PLN_ARGUMENT;
 *out=NULL;
 if(!l||!e)return LSS_PLN_ARGUMENT;
 lss_pln_engine *p=malloc(sizeof(*p));if(!p)return LSS_PLN_MEMORY;p->lex=l;p->es=e;*out=p;return LSS_PLN_OK;
}
void lss_pln_free(lss_pln_engine *p){free(p);}
void lss_pln_analysis_free(lss_pln_analysis *a){if(!a)return;lss_lex_analysis_free(a->lexical);free(a->annotations);free(a->edges);free(a->response);free(a->traced_response);free(a);}
static lss_pln_status lex_status(lss_lex_status s){return s==LSS_LEX_UTF8?LSS_PLN_UTF8:s==LSS_LEX_MEMORY?LSS_PLN_MEMORY:LSS_PLN_ARGUMENT;}
static int boundary(const char *text,size_t a,size_t b){for(size_t i=a;i<b;i++)if(strchr(".!?;\n",text[i]))return 1;return 0;}
static void edge_add(lss_pln_analysis *a,size_t h,size_t d,const char *type){
 lss_lex_result *v=a->lexical->items;lss_pln_edge *e=&a->edges[a->edge_count++];
 e->head=h;e->dependent=d;e->start=v[h].start<v[d].start?v[h].start:v[d].start;
 e->end=v[h].end>v[d].end?v[h].end:v[d].end;e->type=type;e->rule="es_local_v1";
}
static void syntax(lss_pln_analysis *a,const char *text){
 lss_lex_result *v=a->lexical->items;size_t n=a->lexical->count;
 for(size_t i=0;i<n;i++){
  if(same(v[i].category,"verbo")){
   for(size_t j=i;j>0;){j--;if(boundary(text,v[j].end,v[i].start))break;
    if(has(v[j].category,"sustantivo|pronombre")){edge_add(a,i,j,"nsubj");break;}
    if(same(v[j].category,"verbo"))break;}
   for(size_t j=i+1;j<n;j++){if(boundary(text,v[i].end,v[j].start)||same(v[j].category,"verbo"))break;
    if(same(v[j].category,"sustantivo")){edge_add(a,i,j,"obj");break;}}
  }
  if(i+1<n&&!boundary(text,v[i].end,v[i+1].start)&&same(v[i+1].category,"sustantivo")){
   if(has(v[i].category,"articulo|determinante"))edge_add(a,i+1,i,"det");
   else if(same(v[i].category,"adjetivo"))edge_add(a,i+1,i,"amod");
  }
 }
}
static int duplicate(const lss_lex_analysis *l,size_t i,int selected,const lss_pln_annotation *ann){
 for(size_t j=0;j<i;j++)if((!selected||(ann[j].flags&LSS_PLN_SELECTED))&&same(l->items[j].normalized,l->items[i].normalized))return 1;
 return 0;
}
static char *response(const lss_pln_analysis *a){
 const char *prefix="La evidencia textual principal es: ";
 if(has(a->intent,"transformacion|cambio"))prefix="El texto sugiere una transformacion apoyada en: ";
 else if(has(a->intent,"emocion|afectivo"))prefix="La lectura afectiva se apoya en: ";
 else if(has(a->intent,"naturaleza|campo_semantico"))prefix="Los elementos semanticos relevantes son: ";
 size_t cap=strlen(prefix)+128,count=0;
 for(size_t i=0;i<a->lexical->count;i++)if(a->annotations[i].flags&LSS_PLN_SELECTED){
  const char *s=a->lexical->items[i].normalized;size_t len=strlen(s);
  if(len>SIZE_MAX-cap-2)return NULL;
  cap+=len+2;count++;
 }
 char *out=malloc(cap);if(!out)return NULL;
 if(!count){strcpy(out,"No se encontro evidencia textual suficiente con la configuracion actual del diccionario.");return out;}
 strcpy(out,prefix);int first=1;
 for(size_t i=0;i<a->lexical->count;i++)if((a->annotations[i].flags&LSS_PLN_SELECTED)&&!duplicate(a->lexical,i,1,a->annotations)){
  if(!first)strcat(out,", ");
  strcat(out,a->lexical->items[i].normalized);first=0;
 }
 strcat(out,".");return out;
}
/* Append unique normalized tokens in source order for a trajectory component. */
static void append_group(char *out,const char *label,const lss_pln_analysis *a,unsigned flag){
 int first=1;
 for(size_t i=0;i<a->lexical->count;i++){
  if(!(a->annotations[i].flags&flag))continue;
  int seen=0;
  for(size_t j=0;j<i;j++)if((a->annotations[j].flags&flag)&&same(a->lexical->items[j].normalized,a->lexical->items[i].normalized)){seen=1;break;}
  if(seen)continue;
  strcat(out,first?label:", ");strcat(out,a->lexical->items[i].normalized);first=0;
 }
}
static char *traced(const lss_pln_analysis *a){
 size_t cap=1024;
 for(size_t i=0;i<a->lexical->count;i++){
  size_t n=strlen(a->lexical->items[i].normalized);
  if(n>(SIZE_MAX-cap-32)/4)return NULL;
  cap+=4*(n+8);
 }
 char *out=malloc(cap);if(!out)return NULL;
 int selected=0;for(size_t i=0;i<a->lexical->count;i++)if(a->annotations[i].flags&LSS_PLN_SELECTED)selected=1;
 if(!selected){strcpy(out,"No se encontro evidencia textual suficiente con la configuracion actual del diccionario.");return out;}
 if(same(a->intent,"transformacion")||same(a->intent,"cambio")){
  strcpy(out,"El texto puede leerse como una trayectoria de transformacion");
  append_group(out," que parte de ",a,LSS_PLN_INITIAL);
  append_group(out,"; la transicion se apoya en ",a,LSS_PLN_TRANSITION);
  append_group(out,"; el contexto aparece en ",a,LSS_PLN_CONTEXT);
  append_group(out,"; el cambio final se refuerza con ",a,LSS_PLN_CHANGE);
  strcat(out,".");return out;
 }
 const char *prefix="La evidencia textual principal es: ";
 if(same(a->intent,"emocion")||same(a->intent,"afectivo"))prefix="La lectura afectiva se sostiene en: ";
 else if(same(a->intent,"naturaleza")||same(a->intent,"campo_semantico"))prefix="Los elementos semanticos relevantes son: ";
 else if(same(a->intent,"contexto"))prefix="El contexto textual relevante se sostiene en: ";
 else if(same(a->intent,"senales_dinamicas"))prefix="Las senales dinamicas principales son: ";
 else if(same(a->intent,"relaciones"))prefix="La lectura de relaciones textuales se apoya en: ";
 else if(same(a->intent,"causalidad"))prefix="La posible relacion causal o de apoyo se observa en: ";
 else if(same(a->intent,"contraste"))prefix="El posible contraste textual se sostiene en: ";
 else if(same(a->intent,"memoria"))prefix="La memoria textual se sostiene en: ";
 if(same(a->intent,"temporalidad")||same(a->intent,"trayectoria")){
  strcpy(out,same(a->intent,"temporalidad")?"La lectura temporal se resume asi: ":"La trayectoria textual se resume asi: ");
  size_t prefix_len=strlen(out);
  append_group(out,"estado o condicion inicial: ",a,LSS_PLN_INITIAL);
  (void)prefix_len;
  unsigned flags[]={LSS_PLN_INITIAL,LSS_PLN_TRANSITION,LSS_PLN_CONTEXT,LSS_PLN_CHANGE};
  const char *labels[]={"estado o condicion inicial: ","transicion o flujo textual: ","contexto: ","cambio final sugerido: "};
  int groups=0;
  strcpy(out,same(a->intent,"temporalidad")?"La lectura temporal se resume asi: ":"La trayectoria textual se resume asi: ");
  for(size_t g=0;g<4;g++){
   int present=0;for(size_t i=0;i<a->lexical->count;i++)if(a->annotations[i].flags&flags[g])present=1;
   if(present){if(groups++)strcat(out," | ");append_group(out,labels[g],a,flags[g]);}
  }
  strcat(out,".");return out;
 }
 strcpy(out,prefix);int first=1;
 for(size_t i=0;i<a->lexical->count;i++)if((a->annotations[i].flags&LSS_PLN_SELECTED)&&!duplicate(a->lexical,i,1,a->annotations)){
  if(!first)strcat(out,", ");
  strcat(out,a->lexical->items[i].normalized);first=0;
 }
 strcat(out,".");return out;
}
lss_pln_status lss_pln_analyze(const lss_pln_engine *p,const char *text,const char *question,lss_pln_analysis **out){
 if(!out)return LSS_PLN_ARGUMENT;
 *out=NULL;if(!p||!text||!question)return LSS_PLN_ARGUMENT;
 char *q=NULL;lss_lex_status ls=lss_lex_normalize(question,LSS_LEX_LEGACY_ES,&q);
 if(ls!=LSS_LEX_OK)return lex_status(ls);
 lss_pln_analysis *a=calloc(1,sizeof(*a));if(!a){free(q);return LSS_PLN_MEMORY;}
 ls=lss_lex_analyze(p->lex,text,&a->lexical);
 if(ls!=LSS_LEX_OK){free(q);free(a);return lex_status(ls);}
 a->intent="otro";a->module="modulo_generico";a->response_type="interpretacion";
 a->requires_evidence="si";a->difficulty="basico";a->intent_rule="pattern";a->pattern_id="";
 for(size_t i=0;i<lss_es_rows(p->es,LSS_ES_QUESTIONS);i++){
  char *pattern=NULL;
  ls=lss_lex_normalize(safe(lss_es_value(p->es,LSS_ES_QUESTIONS,i,1)),LSS_LEX_LEGACY_ES,&pattern);
  if(ls!=LSS_LEX_OK){free(q);lss_pln_analysis_free(a);return lex_status(ls);}
  double s=score(q,pattern);free(pattern);
  if(s>a->base_score){
   a->base_score=s;
   a->pattern_id=lss_es_value(p->es,LSS_ES_QUESTIONS,i,0);
   a->intent=lss_es_value(p->es,LSS_ES_QUESTIONS,i,2);
   a->module=lss_es_value(p->es,LSS_ES_QUESTIONS,i,3);
   a->response_type=lss_es_value(p->es,LSS_ES_QUESTIONS,i,4);
   a->requires_evidence=lss_es_value(p->es,LSS_ES_QUESTIONS,i,5);
   a->difficulty=lss_es_value(p->es,LSS_ES_QUESTIONS,i,6);
  }
 }
 for(size_t i=0;i<sizeof(functional)/sizeof(functional[0]);i++)if(has(q,functional[i].pattern)){
  const rule *r=&functional[i];a->intent=r->intent;a->module=r->module;a->response_type=r->type;
  a->difficulty=r->level;a->requires_evidence="si";a->intent_rule="functional";a->pattern_id="QFUNC";break;
 }
 size_t n=a->lexical->count;
 if(n>SIZE_MAX/sizeof(*a->annotations)||n>SIZE_MAX/(3*sizeof(*a->edges))){free(q);lss_pln_analysis_free(a);return LSS_PLN_MEMORY;}
 a->annotations=calloc(n?n:1,sizeof(*a->annotations));a->edges=calloc(n?3*n:1,sizeof(*a->edges));
 if(!a->annotations||!a->edges){free(q);lss_pln_analysis_free(a);return LSS_PLN_MEMORY;}
 size_t focused=0,initial=0,last_transition=SIZE_MAX,changes[2]={SIZE_MAX,SIZE_MAX};
 for(size_t i=0;i<n;i++){
  lss_lex_result *v=&a->lexical->items[i];const char *r=safe(v->role),*t=safe(v->semantic_type),*d=safe(v->domain);
  unsigned f=0;
  if(v->registered)a->registered++;
  else if(!duplicate(a->lexical,i,0,a->annotations))a->unknown_unique++;
  if(has(r,"stock|estado|afectivo|memoria")||has(v->dynamic_type,"stock|estado|afectivo|memoria")){
   if(initial<3)f|=LSS_PLN_INITIAL;
   initial++;
  }
  if(has(r,"flujo|transicion|transformacion|tiempo|accion")||has(t,"flujo|transicion|transformacion|tiempo|accion")){f|=LSS_PLN_TRANSITION;last_transition=i;}
  if((has(r,"contexto")||has(t,"naturaleza|espacio")||has(d,"naturaleza|ambiente|social|academico|aprendizaje"))&&
      !has(r,"marcador_referencial|operador_adicion")&&!(has(v->stopword,"si|sí|parcial")&&same(v->semantic_weight,"bajo")))f|=LSS_PLN_CONTEXT;
  if(v->evidence)f|=LSS_PLN_EVIDENCE;
  if(has(r,"flujo_transformacion|transformacion")||has(t,"flujo_transformacion|transformacion")){changes[0]=changes[1];changes[1]=i;}
  if(focus(a->intent,r,t,d,v->evidence,q)){f|=LSS_PLN_SELECTED;focused++;a->annotations[i].selection_rule="intent_filter";}
  a->annotations[i].flags=f;
 }
 if(!focused)for(size_t i=0;i<n;i++)if(a->annotations[i].flags&LSS_PLN_EVIDENCE){
  a->annotations[i].flags|=LSS_PLN_SELECTED;a->annotations[i].selection_rule="eligible_fallback";
 }
 if(changes[0]!=SIZE_MAX)a->annotations[changes[0]].flags|=LSS_PLN_CHANGE;
 if(changes[1]!=SIZE_MAX)a->annotations[changes[1]].flags|=LSS_PLN_CHANGE;
 if(changes[1]==SIZE_MAX&&last_transition!=SIZE_MAX)a->annotations[last_transition].flags|=LSS_PLN_CHANGE;
 free(q);syntax(a,text);a->response=response(a);a->traced_response=traced(a);
 if(!a->response||!a->traced_response){lss_pln_analysis_free(a);return LSS_PLN_MEMORY;}
 *out=a;return LSS_PLN_OK;
}

#include "vmar_lss_pln/alcance.h"
#include <stdio.h>
#include <string.h>
#define CHECK(x) do {if(!(x)){fprintf(stderr,"FAIL %d: %s\n",__LINE__,#x);return 1;}}while(0)
static int run(const char *text,const char *const *words,size_t n,size_t pred,
 unsigned ctx,lss_h15_result *out) {
 lss_h15_token t[32];size_t pos=0;
 for(size_t i=0;i<n;i++){
  size_t len=strlen(words[i]); /* test fixtures are ASCII with one space */
  t[i]=(lss_h15_token){words[i],pos,pos+len,0,i==pred||!strcmp(words[i],"puede")};
  pos+=len+1;
 }
 return lss_h15_analyze(text,"test-doc",t,n,pred,ctx,out);
}
int main(void) {
 lss_h15_result r;
 const char *plain[]={"la","evidencia","confirma","la","mejora"};
 const char *neg[]={"la","evidencia","no","confirma","la","mejora"};
 const char *mod[]={"la","evidencia","puede","confirmar","la","mejora"};
 const char *both[]={"la","evidencia","no","puede","confirmar","la","mejora"};
 const char *focus[]={"la","evidencia","no","solo","confirma"};
 CHECK(run("la evidencia confirma la mejora",plain,5,2,0,&r)==0 && r.decision==LSS_H15_PLAIN);
 CHECK(run("la evidencia no confirma la mejora",neg,6,3,0,&r)==0 &&
   r.polarity==LSS_H15_NEGATIVE && r.decision==LSS_H15_QUALIFIED && r.evidence_count==2);
 CHECK(r.scope_start==13 && r.evidence[1].kind==LSS_H15_E_NEGATION);
 CHECK(run("la evidencia puede confirmar la mejora",mod,6,3,0,&r)==0 &&
   r.modality==LSS_H15_POSSIBLE && r.decision==LSS_H15_QUALIFIED);
 CHECK(run("la evidencia no puede confirmar la mejora",both,7,4,0,&r)==0 &&
   r.decision==LSS_H15_ABSTAIN && r.scope==LSS_H15_SCOPE_UNKNOWN);
 CHECK(run("la evidencia no solo confirma",focus,5,4,0,&r)==0 &&
   r.decision==LSS_H15_ABSTAIN && (r.issues&LSS_H15_FOCUS));
 CHECK(run("la evidencia confirma la mejora",plain,5,2,LSS_H15_QUESTION,&r)==0 &&
   r.decision==LSS_H15_ABSTAIN);
 lss_h15_token bad={"confirma",1,2,0,1};
 CHECK(lss_h15_analyze("ñ","doc",&bad,1,0,0,&r)==LSS_H15_ARGUMENT);
 CHECK(lss_h15_analyze("\xff","doc",&bad,1,0,0,&r)==LSS_H15_ARGUMENT);
 puts("H15 scope contracts PASS");return 0;
}

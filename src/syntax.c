#include "vmar_lss_pln/syntax.h"
#include <stdint.h>
static int nominal(lss_syn_pos p) { return p==LSS_SYN_NOUN || p==LSS_SYN_PRON; }
static int agreement(lss_syn_number a,lss_syn_number b) {
 if(a==LSS_SYN_UNKNOWN || b==LSS_SYN_UNKNOWN) return LSS_SYN_NUMBER_UNKNOWN;
 return a==b ? LSS_SYN_NUMBER_MATCH : -1;
}
static void emit(const lss_syn_token *t,size_t h,size_t d,lss_syn_relation r,
 unsigned flags,lss_syn_edge *out,size_t *n) {
 if(out) {
  lss_syn_edge e={h,d,t[h].start<t[d].start?t[h].start:t[d].start,
   t[h].end>t[d].end?t[h].end:t[d].end,r,flags|LSS_SYN_LOCAL_RULE};
  out[*n]=e;
 }
 ++*n;
}
static size_t scan(const lss_syn_token *t,size_t n,size_t distance,lss_syn_edge *out) {
 size_t total=0;
 for(size_t i=0;i<n;i++) {
  if((t[i].pos==LSS_SYN_DET || t[i].pos==LSS_SYN_ADJ) && i+1<n &&
      t[i+1].pos==LSS_SYN_NOUN && t[i].clause==t[i+1].clause) {
   int a=agreement(t[i].number,t[i+1].number);
   if(a>=0) emit(t,i+1,i,t[i].pos==LSS_SYN_DET?LSS_SYN_DET_REL:LSS_SYN_AMOD,
                  (unsigned)a,out,&total);
  }
  if(t[i].pos!=LSS_SYN_VERB) continue;
  for(int side=0;side<2;side++) {
   size_t candidates[32],found=0;
   for(size_t k=1;k<=distance;k++) {
    if((side==0 && k>i)||(side==1 && k>=n-i)) break;
    size_t j=side==0?i-k:i+k;
    if(t[j].clause!=t[i].clause || t[j].pos==LSS_SYN_BOUNDARY ||
       t[j].pos==LSS_SYN_VERB) break;
    if(nominal(t[j].pos)) {
     if(side==0 && agreement(t[i].number,t[j].number)<0) continue;
     candidates[found++]=j;
    }
   }
   for(size_t k=0;k<found;k++) {
    size_t j=candidates[k];
    int a=side==0?agreement(t[i].number,t[j].number):LSS_SYN_NUMBER_UNKNOWN;
    unsigned flags=(unsigned)a | (found>1?LSS_SYN_MULTIPLE:0);
    emit(t,i,j,side==0?LSS_SYN_NSUBJ:LSS_SYN_OBJ,flags,out,&total);
   }
  }
 }
 return total;
}
lss_syn_status lss_syn_candidates(const lss_syn_token *t,size_t n,size_t distance,
 lss_syn_edge *out,size_t cap,size_t *needed) {
 if(!needed) return LSS_SYN_ARGUMENT;
 *needed=0;
 if((n && !t)||(!out && cap)||!distance||distance>32||n>4096) return LSS_SYN_ARGUMENT;
 for(size_t i=0;i<n;i++) {
  if(t[i].start>=t[i].end || t[i].pos<LSS_SYN_OTHER || t[i].pos>LSS_SYN_BOUNDARY ||
     t[i].number<LSS_SYN_UNKNOWN || t[i].number>LSS_SYN_PLURAL ||
     (i && (t[i-1].end>t[i].start || t[i-1].clause>t[i].clause))) return LSS_SYN_ARGUMENT;
 }
 size_t required=scan(t,n,distance,NULL);
 *needed=required;
 if(!out && !cap) return LSS_SYN_OK;
 if(cap<required) return LSS_SYN_CAPACITY;
 if(required) (void)scan(t,n,distance,out);
 return LSS_SYN_OK;
}

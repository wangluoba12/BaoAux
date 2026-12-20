#include "aux_core.h"
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <strings.h>
int aux_gate_split(AuxGate *g, uint64_t now, int on, int ms) {
    if(!on || !g) return 0;
    if(ms < 40) ms = 40;
    if(g->last_split && now >= g->last_split && now - g->last_split < (uint64_t)ms) return 0;
    g->last_split = now; return 1;
}
int aux_gate_feed(AuxGate *g, uint64_t now, int on, int ms) {
    if(!on || !g) return 0;
    if(ms < 40) ms = 40;
    if(g->last_feed && now >= g->last_feed && now - g->last_feed < (uint64_t)ms) return 0;
    g->last_feed = now; return 1;
}
static int sensitive(const char *s, size_t k) {
    const char *keys[]={"authorization","cookie","set-cookie","x-token","access_token","password","passwd","session"};
    for(size_t j=0;j<sizeof(keys)/sizeof(keys[0]);j++){
        if(k==strlen(keys[j]) && !strncasecmp(s,keys[j],k)) return 1;
    }
    return 0;
}
char *aux_redact_http(const char *in) {
    if(!in) return NULL; size_t n=strlen(in); char *out=malloc(n+1); if(!out) return NULL;
    size_t i=0,j=0;
    while(i<n){
        size_t line=i; while(i<n && in[i]!='\n' && in[i]!='\r') i++;
        size_t len=i-line, colon=(size_t)-1;
        for(size_t k=0;k<len;k++) if(in[line+k]==':' ){colon=k;break;}
        if(colon!=(size_t)-1 && colon<=32 && sensitive(in+line,colon)){
            memcpy(out+j,in+line,colon+1); j+=colon+1;
            out[j++]=' ';out[j++]='*';out[j++]='*';out[j++]='*';
        } else { memcpy(out+j,in+line,len); j+=len; }
        if(i<n){out[j++]=in[i++];}
    }
    out[j]=0; return out;
}
char *aux_hexdump(const unsigned char *b,size_t n,size_t max) {
    if(!b) return NULL; if(max==0)max=4096; if(n>max)n=max; size_t cap=n*4+16;char *o=malloc(cap);if(!o)return NULL;
    static const char h[]="0123456789abcdef";size_t j=0;for(size_t i=0;i<n;i++){o[j++]=h[b[i]>>4];o[j++]=h[b[i]&15];o[j++]=(i+1)%32?' ':'\n';}o[j]=0;return o;
}
void aux_free(void *p){free(p);}

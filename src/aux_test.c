#include "aux_core.h"
#include <stdio.h>
#include <string.h>
int main(void){
 AuxGate g={0}; if(!aux_gate_split(&g,100,1,100)||aux_gate_split(&g,150,1,100)||!aux_gate_split(&g,200,1,100))return 1;
 if(aux_gate_feed(&g,1000,0,100)||!aux_gate_feed(&g,1000,1,100)||aux_gate_feed(&g,1050,1,100))return 2;
 char *s=aux_redact_http("GET / HTTP/1.1\r\nAuthorization: secret\r\nX-Trace-ID: 42\r\n\r\n");
 if(!s||strstr(s,"secret")||!strstr(s,"X-Trace-ID: 42")){puts(s?s:"NULL");return 3;}
 char *h=aux_hexdump((const unsigned char*)"ABC",3,4096);if(!h||strcmp(h,"41 42 43 "))return 4;
 puts("aux_core: PASS");aux_free(s);aux_free(h);return 0;
}

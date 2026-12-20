#ifndef AUX_CORE_H
#define AUX_CORE_H
#include <stdint.h>
#include <stddef.h>
#ifdef __cplusplus
extern "C" {
#endif
typedef struct { int split; int feed; int capture; int interval_ms; } AuxSettings;
typedef struct { uint64_t last_split, last_feed; } AuxGate;
int aux_gate_split(AuxGate *g, uint64_t now_ms, int enabled, int interval_ms);
int aux_gate_feed(AuxGate *g, uint64_t now_ms, int enabled, int interval_ms);
char *aux_redact_http(const char *in);
char *aux_hexdump(const unsigned char *b,size_t n,size_t max);
void aux_free(void *p);
#ifdef __cplusplus
}
#endif
#endif

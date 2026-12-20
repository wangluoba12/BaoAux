#import "AuxBridge.h"
// Diagnostic build: no global libc/network hook. This isolates a possible crash source.
__attribute__((constructor)) static void BaoAuxStart(void){AUXBootHUD();}

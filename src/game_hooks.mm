#import "AuxBridge.h"
#import <dlfcn.h>
// Gameplay hook registration point. The target functions have been identified statically
// as ExternDllManager.AddFeed/BeFeed/SendSceneCmd in the sample metadata. Runtime handles
// and authoritative effects require a live-device test and are deliberately not simulated here.
void BaoAuxRegisterGameplayHooks(void) {
    void *unity = dlopen("UnityFramework", RTLD_NOLOAD);
    (void)unity;
}

#import "AuxBridge.h"
#import "aux_core.h"
#import <objc/runtime.h>
#import <objc/message.h>
#import <dlfcn.h>
#import <sys/socket.h>
#import <netinet/in.h>
#import <arpa/inet.h>
#import <unistd.h>
typedef void (*MSHook)(void*,void*,void**);
static ssize_t (*gConnect)(int,const struct sockaddr*,socklen_t);
static ssize_t (*gSend)(int,const void*,size_t,int);
static ssize_t (*gRecv)(int,void*,size_t,int);
static void AUXCaptured(int fd,const void *data,size_t n,char way){
 id capture=[NSUserDefaults.standardUserDefaults objectForKey:@"baoaux.capture"];if(!data||n<1||(capture&&![capture boolValue]))return;
 size_t cap=n<768?n:768;char*hex=aux_hexdump((const unsigned char*)data,cap,768);AUXLog([NSString stringWithFormat:@"%f [%d] %c bytes=%zu %s",[NSDate date].timeIntervalSince1970,fd,way,n,hex?hex:""]);if(hex)aux_free(hex);
}
static ssize_t hookConnect(int fd,const struct sockaddr*a,socklen_t l){ssize_t r=gConnect(fd,a,l);AUXLog([NSString stringWithFormat:@"%f connect(fd=%d) rc=%zd",[NSDate date].timeIntervalSince1970,fd,r]);return r;}
static ssize_t hookSend(int fd,const void*d,size_t n,int f){ssize_t r=gSend(fd,d,n,f);if(r>0)AUXCaptured(fd,d,(size_t)r,'T');return r;}
static ssize_t hookRecv(int fd,void*d,size_t n,int f){ssize_t r=gRecv(fd,d,n,f);if(r>0)AUXCaptured(fd,d,(size_t)r,'R');return r;}
__attribute__((constructor)) static void BaoAuxStart(void){
 void*sub=NULL;for(NSString*path in @[@"/usr/lib/libsubstrate.dylib",@"/usr/lib/libsubstitute.dylib",@"/usr/lib/libellekit.dylib"]){sub=dlopen(path.UTF8String,RTLD_LAZY);if(sub)break;}
 MSHook h=sub?(MSHook)dlsym(sub,"MSHookFunction"):NULL;
 if(h){gConnect=reinterpret_cast<decltype(gConnect)>(dlsym(RTLD_DEFAULT,"connect"));gSend=reinterpret_cast<decltype(gSend)>(dlsym(RTLD_DEFAULT,"send"));gRecv=reinterpret_cast<decltype(gRecv)>(dlsym(RTLD_DEFAULT,"recv"));if(gConnect)h(reinterpret_cast<void*>(gConnect),reinterpret_cast<void*>(hookConnect),reinterpret_cast<void**>(&gConnect));if(gSend)h(reinterpret_cast<void*>(gSend),reinterpret_cast<void*>(hookSend),reinterpret_cast<void**>(&gSend));if(gRecv)h(reinterpret_cast<void*>(gRecv),reinterpret_cast<void*>(hookRecv),reinterpret_cast<void**>(&gRecv));}
 AUXBootHUD();
}

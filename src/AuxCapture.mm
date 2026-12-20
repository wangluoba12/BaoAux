#import "AuxBridge.h"
#import "aux_core.h"
#import <objc/runtime.h>
#import <objc/message.h>
#import <dlfcn.h>
#import <sys/socket.h>
#import <netinet/in.h>
#import <arpa/inet.h>
#import <unistd.h>
#import <string.h>
#import <stdio.h>
#import <sys/time.h>

static NSString *gDir, *gLogPath;
static NSRecursiveLock *gLock;
static NSMutableArray<NSString *> *gLines;
static uint64_t gSerial=0;
static void *MSHookFunction_p;
static void (*g_orig_connect)(int,const struct sockaddr*,socklen_t) = NULL;
static ssize_t (*g_orig_send)(int,const void*,size_t,int);
static ssize_t (*g_orig_recv)(int,void*,size_t,int);
static NSString *AUXClock(void){struct timeval t;gettimeofday(&t,NULL);return [NSString stringWithFormat:@"%ld.%06d",(long)t.tv_sec,(int)t.tv_usec];}
void AUXLog(NSString *line){
    if(!line.length)return; if(!gLock)gLock=[NSRecursiveLock new];[gLock lock];if(!gLines)gLines=[NSMutableArray new];
    [gLines addObject:line];if(gLines.count>600)[gLines removeObjectAtIndex:0];
    if(!gLogPath){NSString*d=NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory,NSUserDomainMask,YES).firstObject;gDir=[d stringByAppendingPathComponent:@"BaoAux"];[[NSFileManager defaultManager]createDirectoryAtPath:gDir withIntermediateDirectories:YES attributes:nil error:NULL];gLogPath=[gDir stringByAppendingPathComponent:@"capture.log"];}
    if(![[NSFileManager defaultManager]fileExistsAtPath:gLogPath])[[NSFileManager defaultManager]createFileAtPath:gLogPath contents:nil attributes:nil];
    NSFileHandle*h=[NSFileHandle fileHandleForWritingAtPath:gLogPath];if(h){[h seekToEndOfFile];[h writeData:[[line stringByAppendingString:@"\n"]dataUsingEncoding:NSUTF8StringEncoding]];[h closeFile];}
    [gLock unlock];[[NSNotificationCenter defaultCenter]postNotificationName:@"BaoAuxLogChanged" object:nil];
}
NSString *AUXLogPath(void){if(!gLogPath)AUXLog(@"BaoAux 日志初始化");return gLogPath;}
NSArray *AUXLogLines(void){[gLock lock];NSArray*a=[gLines?:@[] copy];[gLock unlock];return a;}
void AUXClearLog(void){[gLock lock];[gLines removeAllObjects];[gLock unlock];[[NSFileManager defaultManager]removeItemAtPath:gLogPath error:NULL];AUXLog(@"日志已清空");}
static BOOL captureOn(void){id v=[[NSUserDefaults standardUserDefaults]objectForKey:@"baoaux.capture"];return v?[v boolValue]:YES;}
static NSString *peer(const struct sockaddr *a){if(a->sa_family==AF_INET){char b[64]={0};const struct sockaddr_in*s=(void*)a;inet_ntop(AF_INET,&s->sin_addr,b,sizeof b);return [NSString stringWithFormat:@"%s:%d",b,ntohs(s->sin_port)];}if(a->sa_family==AF_INET6){char b[64]={0};const struct sockaddr_in6*s=(void*)a;inet_ntop(AF_INET6,&s->sin6_addr,b,sizeof b);return [NSString stringWithFormat:@"[%s]:%d",b,ntohs(s->sin6_port)];}return @"socket";}
static void record(char direction,int fd,const void *data,size_t n,const struct sockaddr *peerAddr){
    if(!captureOn()||!data||!n)return;size_t lim=MIN(n,(size_t)768);
    char *h=aux_hexdump(data,lim,768);NSString*text=nil;
    if(direction=='T'&&lim>=4&&(!memcmp(data,"GET ",4)||!memcmp(data,"POST",4))){char*t=malloc(lim+1);if(t){memcpy(t,data,lim);t[lim]=0;char*r=aux_redact_http(t);if(r){text=[NSString stringWithUTF8String:r];aux_free(r);}free(t);}}
    NSString*l=[NSString stringWithFormat:@"%@ [%llu] %s fd=%d %@ len=%zu %@",AUXClock(),(unsigned long long)++gSerial,direction,fd,peerAddr?peer(peerAddr):@"stream",n,text?:[NSString stringWithUTF8String:h?:""]];aux_free(h);AUXLog(l);
}
static int managedConnect(int fd,const struct sockaddr *a,socklen_t len){int r=g_orig_connect(fd,a,len);AUXLog([NSString stringWithFormat:@"%@ CONNECT fd=%d %@ rc=%d",AUXClock(),fd,peer(a),r]);return r;}
static ssize_t managedSend(int fd,const void*b,size_t n,int f){ssize_t r=g_orig_send(fd,b,n,f);if(r>0)record('T',fd,b,(size_t)r,NULL);return r;}
static ssize_t managedRecv(int fd,void*b,size_t n,int f){ssize_t r=g_orig_recv(fd,b,n,f);if(r>0)record('R',fd,b,(size_t)r,NULL);return r;}
void AUXBootCapture(void){
    static dispatch_once_t once;dispatch_once(&once,^{
        void*live=dlopen("/usr/lib/libsubstrate.dylib",RTLD_LAZY);if(!live)live=dlopen("/usr/lib/libsubstitute.dylib",RTLD_LAZY);if(!live)live=dlopen("/usr/lib/libellekit.dylib",RTLD_LAZY);MSHookFunction_p=live?dlsym(live,"MSHookFunction"):NULL;
        if(MSHookFunction_p){int (*hook)(void*,void*,void**)=(void*)MSHookFunction_p;g_orig_connect=dlsym(RTLD_DEFAULT,"connect");g_orig_send=dlsym(RTLD_DEFAULT,"send");g_orig_recv=dlsym(RTLD_DEFAULT,"recv");if(g_orig_connect)hook(g_orig_connect,managedConnect,(void**)&g_orig_connect);if(g_orig_send)hook(g_orig_send,managedSend,(void**)&g_orig_send);if(g_orig_recv)hook(g_orig_recv,managedRecv,(void**)&g_orig_recv);AUXLog(@"抓包钩子已启动：connect/send/recv；不自动解析TLS明文。");}
        else AUXLog(@"未找到可用的Substrate/Substitute/ElleKit，抓包为调试界面就绪但钩子未安装。");
    });
}

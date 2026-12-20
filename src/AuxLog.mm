#import "AuxBridge.h"
#import "aux_core.h"
#import <objc/runtime.h>
static NSString *gPath;
static NSMutableArray<NSString *> *gLines;
static NSLock *gLock;
static void AXNotify(void){[[NSNotificationCenter defaultCenter]postNotificationName:@"BaoAuxLogChanged" object:nil];}
void AUXLog(NSString*line){
 if(!line.length)return;if(!gLock)gLock=[NSLock new];[gLock lock];if(!gLines)gLines=[NSMutableArray new];[gLines addObject:line];if(gLines.count>600)[gLines removeObjectAtIndex:0];NSString*p=gPath;if(!p){NSString*d=NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory,NSUserDomainMask,YES).firstObject;p=[[d stringByAppendingPathComponent:@"BaoAux"] stringByAppendingPathComponent:@"capture.log"];[[NSFileManager defaultManager]createDirectoryAtPath:[p stringByDeletingLastPathComponent]withIntermediateDirectories:YES attributes:nil error:NULL];gPath=p;}if(![[NSFileManager defaultManager]fileExistsAtPath:p])[[NSFileManager defaultManager]createFileAtPath:p contents:nil attributes:nil];NSFileHandle*h=[NSFileHandle fileHandleForWritingAtPath:p];if(h){[h seekToEndOfFile];[h writeData:[[line stringByAppendingString:@"\n"]dataUsingEncoding:NSUTF8StringEncoding]];[h closeFile];}[gLock unlock];dispatch_async(dispatch_get_main_queue(),^{AXNotify();});
}
NSString*AUXLogPath(void){if(!gPath){NSString*d=NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory,NSUserDomainMask,YES).firstObject;gPath=[[d stringByAppendingPathComponent:@"BaoAux"] stringByAppendingPathComponent:@"capture.log"];[[NSFileManager defaultManager]createDirectoryAtPath:[gPath stringByDeletingLastPathComponent]withIntermediateDirectories:YES attributes:nil error:NULL];if(![[NSFileManager defaultManager]fileExistsAtPath:gPath])[[NSFileManager defaultManager]createFileAtPath:gPath contents:nil attributes:nil];}return gPath;}
NSArray<NSString *>*AUXLogLines(void){[gLock lock];NSArray*a=gLines?[gLines copy]:@[];[gLock unlock];return a;}
void AUXClearLog(void){[gLock lock];[gLines removeAllObjects];NSString*p=gPath;[gLock unlock];if(p)[[NSFileManager defaultManager]removeItemAtPath:p error:NULL];AUXLog(@"抓包日志已清空");}

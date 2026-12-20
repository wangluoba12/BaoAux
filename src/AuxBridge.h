#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#ifndef AUX_BRIDGE_H
#define AUX_BRIDGE_H
void AUXBootCapture(void);
void AUXBootHUD(void);
NSString *AUXLogPath(void);
NSArray<NSString *> *AUXLogLines(void);
void AUXLog(NSString *line);
void AUXClearLog(void);
#endif

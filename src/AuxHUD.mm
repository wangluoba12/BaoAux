#import "AuxBridge.h"
#import "aux_core.h"
#import <objc/runtime.h>
@interface BAPanel : UIViewController
@property(nonatomic,strong) UIButton *ball;
@property(nonatomic,strong) UIView *sheet;
@property(nonatomic,strong) UISwitch *split,*feed,*capture;
@property(nonatomic,strong) UISlider *splitMs,*feedMs;
@property(nonatomic,strong) UITextView *logView;
@property(nonatomic,strong) UILabel *heading;
@end
@implementation BAPanel
-(void)loadView{self.view=[[UIView alloc]initWithFrame:[UIScreen mainScreen].bounds];self.view.backgroundColor=[UIColor clearColor];}
-(UILabel*)caption:(NSString*)s f:(CGRect)f size:(CGFloat)z color:(UIColor*)c{UILabel*l=[[UILabel alloc]initWithFrame:f];l.text=s;l.font=[UIFont systemFontOfSize:z];l.textColor=c;l.numberOfLines=1;return l;}
-(UIButton*)button:(NSString*)s action:(SEL)a frame:(CGRect)f{UIButton*b=[UIButton buttonWithType:UIButtonTypeSystem];b.frame=f;[b setTitle:s forState:UIControlStateNormal];[b addTarget:self action:a forControlEvents:UIControlEventTouchUpInside];b.backgroundColor=[UIColor colorWithWhite:0.18 alpha:1];b.layer.cornerRadius=7;return b;}
-(void)settings:(id)sender{NSUserDefaults*d=[NSUserDefaults standardUserDefaults];[d setBool:self.split.on forKey:@"baoaux.split"];[d setBool:self.feed.on forKey:@"baoaux.feed"];[d setBool:self.capture.on forKey:@"baoaux.capture"];[d setInteger:(NSInteger)self.splitMs.value forKey:@"baoaux.splitms"];[d setInteger:(NSInteger)self.feedMs.value forKey:@"baoaux.feedms"];[d synchronize];[self refresh];AUXLog([NSString stringWithFormat:@"[UI] split=%d feed=%d capture=%d split_ms=%ld feed_ms=%ld",self.split.on,self.feed.on,self.capture.on,(long)self.splitMs.value,(long)self.feedMs.value]);}
-(void)open{self.sheet.hidden=NO;self.ball.hidden=YES;[self refresh];}
-(void)close{self.sheet.hidden=YES;self.ball.hidden=NO;NSUserDefaults*d=[NSUserDefaults standardUserDefaults];[d setBool:self.capture.on forKey:@"baoaux.capture"];[d synchronize];[self refresh];AUXLog(@"面板已收起：抓包状态保持当前设置；球体逻辑开关保持当前状态");}
-(void)move:(UIPanGestureRecognizer*)g{UIView*v=g.view;v.center=[g locationInView:self.view];CGRect b=self.view.bounds;v.center=CGPointMake(MAX(32,MIN(CGRectGetWidth(b)-32,v.center.x)),MAX(32,MIN(CGRectGetHeight(b)-32,v.center.y)));}
-(void)clear{AUXClearLog();[self refresh];}
-(void)share{UIActivityViewController*v=[[UIActivityViewController alloc]initWithActivityItems:@[[NSURL fileURLWithPath:AUXLogPath()]] applicationActivities:nil];[self presentViewController:v animated:YES completion:nil];}
-(void)selfTest{AUXLog([NSString stringWithFormat:@"%@ SELFTEST 抓包页面工作正常，等待游戏网络收发",[NSDate date]]);[self refresh];}
-(void)refresh{UISwitch*d=self.split;if(!d)return;id v=[NSUserDefaults.standardUserDefaults objectForKey:@"baoaux.capture"];self.capture.on=v?[v boolValue]:YES;self.logView.text=[AUXLogLines() componentsJoinedByString:@"\n"];self.heading.text=[NSString stringWithFormat:@"分身 %ld ms  ·  吐球 %ld ms",(long)self.splitMs.value,(long)self.feedMs.value];}
-(void)viewDidLoad{[super viewDidLoad];NSUserDefaults*d=[NSUserDefaults standardUserDefaults];
 self.ball=[self button:@"A" action:@selector(open) frame:CGRectMake(8,92,58,58)];self.ball.layer.cornerRadius=29;self.ball.layer.borderWidth=2;self.ball.layer.borderColor=[UIColor cyanColor].CGColor;self.ball.titleLabel.font=[UIFont boldSystemFontOfSize:24];[self.ball addGestureRecognizer:[[UIPanGestureRecognizer alloc]initWithTarget:self action:@selector(move:)]];[self.view addSubview:self.ball];
 self.sheet=[UIView new];self.sheet.frame=CGRectMake(10,54,350,466);self.sheet.backgroundColor=[UIColor colorWithRed:0.055 green:0.075 blue:0.12 alpha:0.97];self.sheet.layer.cornerRadius=15;self.sheet.layer.borderColor=[UIColor cyanColor].CGColor;self.sheet.layer.borderWidth=1;self.sheet.hidden=YES;[self.view addSubview:self.sheet];
 [self.sheet addSubview:[self caption:@"BAO AUX / DEV TOOLS" f:CGRectMake(14,8,245,26) size:17 color:[UIColor cyanColor]]];[self.sheet addSubview:[self button:@"收起" action:@selector(close) frame:CGRectMake(282,6,58,28)]];
 [self.sheet addSubview:[self caption:@"分身快速粘合" f:CGRectMake(14,39,240,28) size:15 color:[UIColor whiteColor]]];self.split=[UISwitch new];self.split.frame=CGRectMake(267,40,60,30);self.split.on=[d boolForKey:@"baoaux.split"];[self.split addTarget:self action:@selector(settings:) forControlEvents:UIControlEventValueChanged];[self.sheet addSubview:self.split];
 self.splitMs=[UISlider new];self.splitMs.frame=CGRectMake(14,69,310,24);self.splitMs.minimumValue=40;self.splitMs.maximumValue=400;self.splitMs.value=[d integerForKey:@"baoaux.splitms"]?:120;[self.splitMs addTarget:self action:@selector(settings:) forControlEvents:UIControlEventValueChanged];[self.sheet addSubview:self.splitMs];
 [self.sheet addSubview:[self caption:@"快速吐球（连续触发）" f:CGRectMake(14,104,240,28) size:15 color:[UIColor whiteColor]]];self.feed=[UISwitch new];self.feed.frame=CGRectMake(267,103,60,30);self.feed.on=[d boolForKey:@"baoaux.feed"];[self.feed addTarget:self action:@selector(settings:) forControlEvents:UIControlEventValueChanged];[self.sheet addSubview:self.feed];
 self.feedMs=[UISlider new];self.feedMs.frame=CGRectMake(14,134,310,24);self.feedMs.minimumValue=40;self.feedMs.maximumValue=250;self.feedMs.value=[d integerForKey:@"baoaux.feedms"]?:80;[self.feedMs addTarget:self action:@selector(settings:) forControlEvents:UIControlEventValueChanged];[self.sheet addSubview:self.feedMs];
 [self.sheet addSubview:[self caption:@"抓包日志（缩小自动抓）" f:CGRectMake(14,170,240,28) size:15 color:[UIColor whiteColor]]];self.capture=[UISwitch new];self.capture.frame=CGRectMake(267,168,60,30);id cap=[d objectForKey:@"baoaux.capture"];self.capture.on=cap?[cap boolValue]:YES;[self.capture addTarget:self action:@selector(settings:) forControlEvents:UIControlEventValueChanged];[self.sheet addSubview:self.capture];
 [self.sheet addSubview:[self button:@"清空" action:@selector(clear) frame:CGRectMake(14,209,65,29)]];[self.sheet addSubview:[self button:@"导出" action:@selector(share) frame:CGRectMake(88,209,80,29)]];[self.sheet addSubview:[self button:@"测试抓包" action:@selector(selfTest) frame:CGRectMake(178,209,110,29)]];
 self.heading=[self caption:@"" f:CGRectMake(14,240,320,20) size:11 color:[UIColor lightGrayColor]];[self.sheet addSubview:self.heading];
 self.logView=[[UITextView alloc]initWithFrame:CGRectMake(10,264,330,154)];self.logView.editable=NO;self.logView.selectable=YES;self.logView.backgroundColor=[UIColor colorWithWhite:0 alpha:0.4];self.logView.textColor=[UIColor whiteColor];self.logView.font=[UIFont monospacedSystemFontOfSize:9 weight:UIFontWeightRegular];[self.sheet addSubview:self.logView];
 [self.sheet addSubview:[self caption:@"拖动悬浮球移动；收起面板后日志继续记录。\n仅采集二进制摘要和脱敏文本，不保存登录凭据。" f:CGRectMake(14,423,322,36) size:10 color:[UIColor lightGrayColor]]];
 [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(refresh) name:@"BaoAuxLogChanged" object:nil];[self refresh];
}
@end
static BAPanel *gHud;
void AUXBootHUD(void){dispatch_async(dispatch_get_main_queue(),^{if(gHud)return;UIWindow*w=UIApplication.sharedApplication.windows.firstObject;if(!w)return;gHud=[BAPanel new];gHud.view.frame=w.bounds;gHud.view.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;gHud.view.userInteractionEnabled=YES;[w addSubview:gHud.view];AUXLog(@"悬浮窗已挂载：收起后自动抓包继续");});}

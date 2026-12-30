// iOS cannot block screen recording, so while a video screen is open and the screen is being
// recorded (or mirrored), a black cover is placed over the app window. Switched on and off from
// JS (src/template/secureScreen.js) as the user moves between screens.

#import <React/RCTBridgeModule.h>
#import <UIKit/UIKit.h>

@interface SecureScreen : NSObject <RCTBridgeModule>
@end

@implementation SecureScreen {
  BOOL _enabled;
  UIView *_cover;
}

RCT_EXPORT_MODULE();

+ (BOOL)requiresMainQueueSetup
{
  return YES;
}

- (dispatch_queue_t)methodQueue
{
  return dispatch_get_main_queue();
}

- (instancetype)init
{
  if (self = [super init]) {
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(update)
                                                 name:UIScreenCapturedDidChangeNotification
                                               object:nil];
  }
  return self;
}

- (void)dealloc
{
  [[NSNotificationCenter defaultCenter] removeObserver:self];
}

RCT_EXPORT_METHOD(enable)
{
  _enabled = YES;
  [self update];
}

RCT_EXPORT_METHOD(disable)
{
  _enabled = NO;
  [self update];
}

- (UIWindow *)keyWindow
{
  for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
    if ([scene isKindOfClass:[UIWindowScene class]]) {
      UIWindow *window = ((UIWindowScene *)scene).keyWindow;
      if (window) return window;
    }
  }
  return nil;
}

- (void)update
{
  BOOL hide = _enabled && UIScreen.mainScreen.isCaptured;
  if (hide && !_cover) {
    UIWindow *window = [self keyWindow];
    if (!window) return;
    UIView *cover = [[UIView alloc] initWithFrame:window.bounds];
    cover.backgroundColor = UIColor.blackColor;
    cover.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectInset(window.bounds, 32, 0)];
    label.text = @"Videos are hidden while the screen is being recorded.";
    label.textColor = UIColor.whiteColor;
    label.textAlignment = NSTextAlignmentCenter;
    label.numberOfLines = 0;
    label.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [cover addSubview:label];
    [window addSubview:cover];
    _cover = cover;
  } else if (!hide && _cover) {
    [_cover removeFromSuperview];
    _cover = nil;
  }
}

@end

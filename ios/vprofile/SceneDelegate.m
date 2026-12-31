// UIScene lifecycle. Apps built with the iOS 27 SDK must use scenes or iOS 27 refuses to launch
// them. This creates nothing itself: it asks AppDelegate to start React Native in the scene's
// window and forwards links (app://...) that used to arrive at the app delegate.

#import <UIKit/UIKit.h>
#import <React/RCTLinkingManager.h>
#import "AppDelegate.h"

@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation SceneDelegate

- (void)scene:(UIScene *)scene
    willConnectToSession:(UISceneSession *)session
                 options:(UISceneConnectionOptions *)connectionOptions
{
  if (![scene isKindOfClass:[UIWindowScene class]]) return;

  // A link that launched the app goes in the launch options, where Linking.getInitialURL() reads it.
  NSMutableDictionary *launchOptions = [NSMutableDictionary dictionary];
  NSURL *url = connectionOptions.URLContexts.anyObject.URL;
  NSUserActivity *activity = connectionOptions.userActivities.anyObject;
  if (url) {
    launchOptions[UIApplicationLaunchOptionsURLKey] = url;
  } else if (activity.webpageURL) {
    launchOptions[UIApplicationLaunchOptionsUserActivityDictionaryKey] = @{
      @"UIApplicationLaunchOptionsUserActivityKey" : activity,
      UIApplicationLaunchOptionsUserActivityTypeKey : activity.activityType,
    };
  }

  AppDelegate *app = (AppDelegate *)UIApplication.sharedApplication.delegate;
  [app startReactNativeInScene:(UIWindowScene *)scene launchOptions:launchOptions];
  self.window = app.window;
}

// Links while the app is already running.
- (void)scene:(UIScene *)scene openURLContexts:(NSSet<UIOpenURLContext *> *)URLContexts
{
  for (UIOpenURLContext *context in URLContexts) {
    [RCTLinkingManager application:UIApplication.sharedApplication openURL:context.URL options:@{}];
  }
}

- (void)scene:(UIScene *)scene continueUserActivity:(NSUserActivity *)userActivity
{
  [RCTLinkingManager application:UIApplication.sharedApplication
            continueUserActivity:userActivity
              restorationHandler:^(NSArray<id<UIUserActivityRestoring>> *_Nullable restorable) {}];
}

// Rotation / size changes: same notification RCTAppDelegate posted as the old scene delegate.
- (void)windowScene:(UIWindowScene *)windowScene
    didUpdateCoordinateSpace:(id<UICoordinateSpace>)previousCoordinateSpace
        interfaceOrientation:(UIInterfaceOrientation)previousInterfaceOrientation
             traitCollection:(UITraitCollection *)previousTraitCollection
{
  // RCTAppDelegate implements this and posts RN's window-frame-changed notification.
  [(id<UIWindowSceneDelegate>)UIApplication.sharedApplication.delegate windowScene:windowScene
                                                   didUpdateCoordinateSpace:previousCoordinateSpace
                                                       interfaceOrientation:previousInterfaceOrientation
                                                            traitCollection:previousTraitCollection];
}

@end

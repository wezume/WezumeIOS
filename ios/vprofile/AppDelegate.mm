#import "AppDelegate.h"

#import <React/RCTBundleURLProvider.h>
#import <React/RCTLinkingManager.h>

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
  self.moduleName = @"vprofile";
  // You can add your custom initial props in the dictionary below.
  // They will be passed down to the ViewController used by React Native.
  self.initialProps = @{};

  // React Native is started from SceneDelegate once iOS gives us a window scene
  // (startReactNativeInScene:launchOptions: below), not here.
  return YES;
}

- (void)startReactNativeInScene:(UIWindowScene *)scene launchOptions:(NSDictionary *)launchOptions
{
  if (self.rootViewFactory != nil) return; // already started
  // React Native's own setup: creates the root view and a window.
  [super application:UIApplication.sharedApplication didFinishLaunchingWithOptions:launchOptions];
  // Attach that window to the scene and show it.
  self.window.windowScene = scene;
  self.window.frame = scene.coordinateSpace.bounds;
  [self.window makeKeyAndVisible];
}

- (NSURL *)sourceURLForBridge:(RCTBridge *)bridge
{
  return [self bundleURL];
}

- (NSURL *)bundleURL
{
#if DEBUG
  return [[RCTBundleURLProvider sharedSettings] jsBundleURLForBundleRoot:@"index"];
#else
  return [[NSBundle mainBundle] URLForResource:@"main" withExtension:@"jsbundle"];
#endif
}

// Universal links (https://wezume.com/reset-password?...) are handed to React Native's Linking
- (BOOL)application:(UIApplication *)application
    continueUserActivity:(NSUserActivity *)userActivity
      restorationHandler:(void (^)(NSArray<id<UIUserActivityRestoring>> *_Nullable))restorationHandler
{
  return [RCTLinkingManager application:application
                   continueUserActivity:userActivity
                     restorationHandler:restorationHandler];
}

@end

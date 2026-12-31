#import <RCTAppDelegate.h>
#import <UIKit/UIKit.h>

@interface AppDelegate : RCTAppDelegate

// Called by SceneDelegate when iOS creates the app's window (UIScene lifecycle, required by
// apps built with the iOS 27 SDK). Starts React Native and shows it in that scene.
- (void)startReactNativeInScene:(UIWindowScene *)scene launchOptions:(NSDictionary *)launchOptions;

@end

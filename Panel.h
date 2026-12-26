#pragma once
#import <UIKit/UIKit.h>
@interface NyxPanel : NSObject
+ (void)preload;   // builds the window off the critical path, call once at load
+ (void)toggle;    // show/hide, called from the sendEvent: hook
@end

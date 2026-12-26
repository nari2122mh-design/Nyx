#include "SendEventHook.h"
#include "Panel.h"
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <substrate.h>

static void (*orig_sendEvent)(UIApplication *, SEL, UIEvent *);
static NSTimeInterval lastTapAt = 0;

static void hooked_sendEvent(UIApplication *self_, SEL _cmd, UIEvent *event) {
    orig_sendEvent(self_, _cmd, event);  // let the game see every touch first
    if (event.type == UIEventTypeTouches) {
        NSSet *touches = event.allTouches;
        NSUInteger ended = 0, activeFingers = 0;
        for (UITouch *t in touches) {
            if (t.phase == UITouchPhaseEnded) ended++;
            if (t.phase != UITouchPhaseCancelled) activeFingers++;
        }
        if (ended >= 3 && activeFingers >= 3) {
            NSTimeInterval now = CACurrentMediaTime();
            if (now - lastTapAt < 0.4) { [NyxPanel toggle]; lastTapAt = 0; }
            else lastTapAt = now;
        }
    }
}

void NyxInstallSendEventHook(void) {
    Class cls = objc_getClass("UIApplication");
    Method m = class_getInstanceMethod(cls, @selector(sendEvent:));
    if (!m) { NSLog(@"[Nyx] sendEvent: not found, hook not installed"); return; }
    MSHookMessageEx(cls, @selector(sendEvent:), (IMP)hooked_sendEvent, (IMP *)&orig_sendEvent);
}

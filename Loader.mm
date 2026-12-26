#import <UIKit/UIKit.h>
#include "SendEventHook.h"
#include "Panel.h"
#include "RenderView.h"

__attribute__((constructor))
static void NyxInit(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        NyxInstallSendEventHook();
        [NyxPanel preload];
        [NyxRenderController attach];
        NSLog(@"[Nyx] loaded - triple-tap, two taps, to open the panel");
    });
}

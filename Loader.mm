#import <UIKit/UIKit.h>
#include "NyxToggleButton.h"
#include "Panel.h"
#include "RenderView.h"

__attribute__((constructor))
static void NyxInit(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        [NyxPanel preload];
        NyxInstallToggleButton();
        [NyxRenderController attach];
        NSLog(@"[Nyx] loaded - tap the button on the left edge to open the panel");
    });
}

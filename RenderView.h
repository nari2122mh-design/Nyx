#pragma once
#import <UIKit/UIKit.h>
// Transparent fullscreen MTKView + ImGui overlay. Ported from
// MoniteOB56-main's Esp_Full.mm, trimmed to just the render loop (that
// project's own menu UI is replaced by Nyx's Panel.mm). Does not hook the
// game's renderer: it's a separate always-on-top window, same technique the
// source project used.
@interface NyxRenderController : UIViewController
+ (void)attach; // creates the window once, call after preload
@end

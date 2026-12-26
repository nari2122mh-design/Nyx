// Minimal stand-in for MoniteOB56-main's load/globals.h: only the externs
// RequireESP/Esp.h actually needs that weren't defined anywhere in the
// original project either (ESPBoxShape/ESPHealthPosition/ESPNameShadow were
// declared extern there but never given a definition - a real bug in the
// source project, not something I introduced). Defined for real here so the
// link succeeds.
#pragma once
#import <UIKit/UIKit.h>
#include "../LIB/IMGUI/imgui.h"
extern ImFont* g_espFont;
extern UIColor* panelAccentColor;

// Nyx's own overlay view, so Esp.h's AFFindGameView() can skip it while
// walking the window's subviews looking for the game's real view - without
// this, AFFindGameView never knew which view was "us" and this didn't link
// (Esp.h used `renderView` with no declaration anywhere in the original
// drop). Defined in RenderView.mm, set once the overlay's MTKView exists.
extern UIView* renderView;

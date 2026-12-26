#pragma once
// Floating button on the left edge of the screen; tapping it shows/hides the
// panel. Replaces the old 3-finger double-tap hook. Needs no game offset.
// Call once from the main queue after NyxPanel preload.
#ifdef __cplusplus
extern "C" {
#endif
void NyxInstallToggleButton(void);
#ifdef __cplusplus
}
#endif

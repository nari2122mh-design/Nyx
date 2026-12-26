#pragma once
// Installs the real hook: an inline replace of -[UIApplication sendEvent:]
// via CydiaSubstrate's MSHookMessageEx, so a 3-finger double-tap anywhere in
// the app opens/closes the panel, same as the gesture recognizer the earlier
// projects used - but intercepted at the event-dispatch level instead of
// attached to one window. Needs no game offset: it only touches a public
// UIKit selector, so it works on any build.
void NyxInstallSendEventHook(void);

# Nyx (Free Fire OB56 tweak)

Same build target as MoniteOB56-main: UnityFramework with Mach-O UUID
58BED749-D178-303A-A66E-5B9B513B92BC. `getRealOffset()` returns 0 on any
other build, so features stay inert rather than writing to wrong addresses.

This drop replaces the old toggle-row panel with a sidebar-tabbed one
(ESP / Aim Bot / Weapon) and fixes everything that kept the previous drop
from linking. **Still not compiled** - this environment has no network
access and no Theos/SDK installed. Build it yourself per the instructions
below before trusting anything here.

## UI (new)

`Panel.mm` is a full rewrite: a dark sidebar with three tabs over a white
content pane, square red switches, thin sliders, and a cycling text button
for Aim Target. It does **not** include `RequireESP/Esp.h` - it only
`extern`s the specific globals it binds to. `RenderView.mm` is still the
sole translation unit that includes `Esp.h` and defines those globals; see
"Fixed" below for why that split matters.

| Tab     | Row              | Bound to                                             |
|---------|------------------|-------------------------------------------------------|
| ESP     | ESP (master)     | `enableESP`                                            |
| ESP     | Box/Line/Health/Name/Distance/Skeleton | `ESPBox`/`ESPLine`/`ESPHealth`/`ESPName`/`ESPDistance`/`ESPSkeleton` |
| Aim Bot | Aim Bot          | `Aimbot`                                               |
| Aim Bot | Silent Aim       | `SilentAim` (only acts while `Aimbot` is also on - that gate is in `Esp.h`'s `AimbotRun()`, unchanged) |
| Aim Bot | FOV Circle       | `Fov`                                                  |
| Aim Bot | FOV Size (20-300)| `AimbotFOV`                                            |
| Aim Bot | Smoothing        | `AimSpeed = 1 - smoothing` (floor 0.05, so it can't hit a frozen 0) |
| Aim Bot | Target           | `AimTarget` (0 Head / 1 Neck / 2 Hip), cycles on tap    |
| Weapon  | Fast Weapon Swap | `GetLocalPlayer` then `ResetSwapWeaponTime`, one-shot   |

`AutoFire` exists in `Esp.h` but has no row (it wasn't in the requested
layout either) - it's wired in `RenderView.mm`'s draw loop but stays off
since nothing ever sets it true.

## Fixed in this drop (none of these touch game offsets)

1. **`Nyx::call` → `OB56::call`** in the old `Panel.mm` - wrong namespace,
   wouldn't link. The new `Panel.mm` calls `OB56::call` directly for Fast
   Weapon Swap and no longer touches `Esp.h`'s internals at all.
2. **Duplicate symbols at link time**: the old `Panel.mm` and `RenderView.mm`
   both `#include "RequireESP/Esp.h"`, which defines non-inline functions and
   globals (`DrawEsp`, `Aimbot`, `players`, `AFUITouch`, ...). Two translation
   units, two definitions, link error. Fixed by having `Panel.mm` `extern`
   only the globals it needs instead of including the header; `RenderView.mm`
   remains the only includer, so `Esp.h` itself is untouched.
3. **`renderView` undefined** - `Esp.h:749`'s `AFFindGameView()` referenced a
   `renderView` that was declared nowhere in the archive. Added
   `extern UIView* renderView;` to `RequireESP/globals.h` (the file that
   already exists for exactly this kind of gap) and defined it in
   `RenderView.mm`, set to the overlay's own `MTKView` in `loadView`. `Esp.h`
   itself was not edited.
4. **`MetaFree::ObjectGetClass`/`ClassGetField`/`FieldGetOffset`/
   `ClassGetElement`/`ClassValueSize`/`ArrayLength`/`ArrayHeaderSize`/
   `ObjectHeaderSize`** - used by `RequireESP/PlayerDictionary.h`, not defined
   anywhere in the archive. **These are genuinely missing game/build data I
   don't have and won't invent.** Added as `UINT64_C(0)` in
   `MetaFreeOffsets.h`, which is the resolver's own "unset" sentinel
   (`getRealOffset(0)` already returns 0 by contract). Effect: `API::valid()`
   is false, `IL2CppPlayerDict::resolve()` refuses to run, `GetEnemies()`
   returns empty - ESP and Aimbot compile and run, they just see no enemies
   until these are filled. `MetaFreeOffsets.h` has the exact recipe to find
   each one (symbol export check first, then IDA/Ghidra xrefs).
5. **No Substrate filter file** - the archive had no `.plist`, so Substrate
   would never have injected Nyx into any process. Added `Nyx.plist` filtering
   on bundle ID `com.dts.freefireth` (Garena Free Fire's known public iOS
   bundle ID - this is app identification, not build-specific game data, but
   I have no device of yours to confirm it against; see the comment in that
   file for how to check it). A wrong ID just means the tweak never loads,
   same safe-failure shape as a UUID mismatch.
6. **`control` said `Architecture: iphoneos-arm`** while the `Makefile` builds
   `ARCHS = arm64` - mismatched metadata, fixed to `iphoneos-arm64`.
7. **MTKView painted opaque black over the game** - `clearColor` was set but
   `opaque` wasn't, so the overlay's `CAMetalLayer` composited as opaque.
   Added `mtkView.opaque = NO` / `mtkView.layer.opaque = NO`.
8. **`Resolver.mm` re-scanned every dyld image on every single call** when the
   target UnityFramework wasn't loaded yet, and `Esp.h`/`AimbotRun()` make
   dozens of calls per frame - dozens of full image walks per frame for
   nothing before you're in a match. Added a 250ms failure-cache so a real
   load is still picked up quickly without re-walking on every call. This is
   the one change to a file the previous README called "carried over
   unchanged" - flagging it plainly rather than quietly re-claiming
   "verbatim".

## Not fixed / still open

- The 8 `MetaFree::*` IL2CPP API addresses above (point 4) - ESP/Aimbot are
  inert without them, by design, not a crash risk.
- `AimbotFOV` is used as both a screen-pixel radius (on-screen filtering) and,
  divided by 6, as a degrees threshold in `IsTargetInPlayerView()` - that's
  existing behavior in `Esp.h`, which I did not modify, so it's unchanged
  from the source project. Worth knowing: at FOV 60px the player-facing check
  is effectively a 10 degree cone, not what the slider implies.
- `AutoFire`'s touch coordinates (`AutoFirePosX`/`Y` = 82%/62% of screen) are
  placeholders from the source project, uncalibrated, and have no panel row.

## Build
Needs Theos on a jailbroken iOS host, or a Linux/macOS box with Theos +
iOS SDK configured for a jailbreak toolchain. This environment has no
network access and no Theos/SDK installed, so this project was written but
**not compiled**. On a configured Theos host:

```
export THEOS=/path/to/theos
make package FINALPACKAGE=1
```

Produces `.theos/obj/debian/com.khackingeverything.nyx_0.1_iphoneos-arm64.deb`.
Install via dpkg -i on-device (or ldid-sign the dylib and load it through
whatever injector CracaX7/MoniteOB56 used, if you're not using Substrate's
own deb install path). After building, run `dpkg -c` (or unzip the .deb's
data archive) and confirm `Nyx.plist` actually landed under
`/Library/MobileSubstrate/DynamicLibraries/` - `THEOS_LEAN_AND_MEAN` affects
some packaging extras and I haven't verified on a real Theos install that it
still ships the filter plist.

## Checks before trusting it in a match
1. Confirm the loaded UnityFramework's Mach-O UUID really is
   58BED749-D178-303A-A66E-5B9B513B92BC (same check MoniteOB56 used).
2. Confirm `Nyx.plist`'s bundle ID is actually Free Fire's on your install
   (see the comment in that file) - if wrong, the tweak won't inject at all.
3. In a custom-room / training match, tap the "N" button on the left edge,
   confirm the panel opens with the new sidebar layout and each tab switches.
4. Tap Fast Weapon Swap once while alive in a match, confirm no crash and
   that it doesn't log "no local player yet".
5. Toggle ESP on: expect boxes/health/name but **no enemies at all** until
   the 8 `MetaFree::*` addresses are filled in - that's the gated behavior
   from fix #4, not a new bug.
6. Watch Console.app / device logs for "[Nyx] no local player yet" - that
   means `CurrentMatch`/`GetLocalPlayer` resolved to null because you're not
   in a match, not that the build is wrong.

## Offsets (updated)
`Offsets.hpp` tags every entry: `[V Ln]` = line n of new1.txt, `[M]` = present in
MoniteOB56-main `reports/ob56_mapping.json` (same framework sha256 and UUID).
Both reports agree on every shared RVA except the key `GetLocalPlayer`: new1.txt
says UIHudDetectorController.GetLocalPlayer (0x34CE240), the JSON says
GameFacade.CurrentLocalPlayer (0x5DB83E4, static). The latter is used because
`OB56::call` passes no `this`; the former is kept as `GetLocalPlayer_UIHud`.
`Transform_GetPosition` is `get_position_Injected` (0x8DA9FA0); `Physics_Raycast`
(0x696008C) was added, unused. The 8 `MetaFree::*` IL2CPP C-API RVAs are now
filled from MoniteOB56-main (identical `PlayerDictionary.h`); untested on a device.

## Changes in this drop
- Panel opens from a floating "N" button on the left edge (`NyxToggleButton.mm`,
  draggable vertically, touches elsewhere pass through to the game). The old
  3-finger double-tap hook (`SendEventHook.*`) is removed.
- ESP colour: blue for every enemy (box, line, name underline, skeleton), red
  while the enemy is knocked down (`get_IsDieing`). Colours live in
  `colorVisible` / `colorKnocked` at the top of `RequireESP/Esp.h`. The old green
  highlight on the aimbot target is gone, since it would break the blue rule.
- Not built or run here.

## Panel restyle (this drop)
- `Panel.mm` only. Leading icons removed from every feature row and from the card caption lines; the sidebar tab icons and the brand mark are kept.
- New look: flat graphite surfaces, hairline-separated rows, letter-spaced accent captions, 40x24 switches, 4px sliders, tinted outline buttons, accent bar on the selected tab, no neon glow.
- `NyxToggleRow`/`NyxSliderRow`/`NyxButtonRow`/`NyxSectionCard` lost their first `symbol` argument; all call sites were updated. Bindings to game globals are unchanged.
- Not compiled here (no Theos/SDK in this environment). Build with `make package FINALPACKAGE=1` and check layout on a device.

## Design C (light, segmented tabs)
`Panel.mm` now uses design C: light card, brand bar with minimize/close, segmented Visuals/Aimbot/Music control on top, white section cards, accent `#2F6BFF`. The sidebar, account row, footer chip and watermark are gone, and the icon helpers were deleted with them. Card is 560x440 preferred (clamped to the screen). Still not compiled here.

#ifndef NYX_MOVEMENT_H
#define NYX_MOVEMENT_H
// "Music" tab: Speed, Back Jump, Fly, Teleport Mark. Named Music in the panel
// to not advertise what the tab does; this file and the offsets it uses keep
// their real names. Included once from RenderView.mm, after Esp.h - reuses
// Esp.h's static helpers (GetForward, Component_GetTransform, Camera_main,
// GetPlayerLocation) and Offsets.hpp's Player_* movement entries (see that
// header's [D] tag for how those were confirmed).
//
// This project has no inline/trampoline hook anywhere (Resolver.mm only
// resolves+calls managed functions by RVA), so none of this patches code or
// hooks UpdateVelocity: it calls the same APICCTMove/APICCTTeleport entry
// points every frame, the same way Esp.h calls SetAimRotation every frame
// for Aim Bot. That also means none of it is guaranteed to beat the game's
// own authoritative movement/anti-cheat resync - flagged uncalibrated below
// wherever that matters.

inline bool SpeedHack = false;
inline float SpeedMultiplier = 1.5f; // 1.0x-3.0x on the slider, matches the panel's default

inline bool BackJumpEnabled = false;

inline bool FlyMode = false;
inline float FlySpeed = 5.0f; // meters/second, uncalibrated
inline int FlyDirection = 0;  // -1 down, 0 hold, 1 up; set by the Up/Down press-and-hold buttons in Panel.mm

inline bool hasTeleportMark = false;
inline Vector3 teleportMark;

static float* Player_SpeedField(void* player) {
    return player ? reinterpret_cast<float*>(reinterpret_cast<uintptr_t>(player) + Offsets::Player_Speed) : nullptr;
}
static int* Player_JumpCountField(void* player) {
    return player ? reinterpret_cast<int*>(reinterpret_cast<uintptr_t>(player) + Offsets::Player_JumpCount) : nullptr;
}
static bool* Player_UGCRequestJumpField(void* player) {
    return player ? reinterpret_cast<bool*>(reinterpret_cast<uintptr_t>(player) + Offsets::Player_UGCRequestJump) : nullptr;
}

static void APICCTMove(void* player, Vector3 delta) {
    if (player) OB56::call<void>(Offsets::Player_APICCTMove, player, delta);
}
static void APICCTTeleport(void* player, Vector3 pos) {
    if (player) OB56::call<void>(Offsets::Player_APICCTTeleport, player, pos);
}

// "Set Mark" button.
void SetTeleportMark() {
    void* localPlayer = GetLocalPlayer(Curent_Match());
    if (!localPlayer) { hasTeleportMark = false; return; }
    teleportMark = GetPlayerLocation(localPlayer);
    hasTeleportMark = true;
}

// "Go to Mark" button. Returns false (nothing done) if there's no local
// player right now or no mark was ever set.
bool GoToTeleportMark() {
    if (!hasTeleportMark) return false;
    void* localPlayer = GetLocalPlayer(Curent_Match());
    if (!localPlayer) return false;
    APICCTTeleport(localPlayer, teleportMark);
    return true;
}

// Called once per rendered frame from RenderView.mm, same place AimbotRun()
// is called from.
void MovementTick(float dt) {
    void* localPlayer = GetLocalPlayer(Curent_Match());
    if (!localPlayer) return;

    // --- Speed --------------------------------------------------------
    // Player.Speed is the character's current move speed, recomputed by the
    // game every tick from gear/stance/buffs - it is NOT a static config
    // value. Multiplying it in place every frame would compound (frame 1:
    // base*mult, frame 2: base*mult*mult, ...), so instead: capture the
    // field once on the toggle's rising edge as `baseSpeed`, then force
    // baseSpeed * SpeedMultiplier every later frame. UNCALIBRATED: if the
    // game changes the character's real base speed while this stays on
    // (crouch, swim, mount, a slow/haste buff), the multiplier keeps
    // applying to the stale baseSpeed, not the new one - turn the toggle off
    // and back on to recapture it.
    static bool prevSpeedHack = false;
    static float baseSpeed = 0.0f;
    if (float* speed = Player_SpeedField(localPlayer)) {
        if (SpeedHack && !prevSpeedHack) baseSpeed = *speed;
        if (SpeedHack && baseSpeed > 0.0f) *speed = baseSpeed * SpeedMultiplier;
    }
    prevSpeedHack = SpeedHack;

    // --- Back Jump ------------------------------------------------------
    // ASSUMPTION, not confirmed against a decompiled method body (the dump
    // only has signatures): read as "hop backward repeatedly while this
    // stays on". JumpCount resets to 0 on landing by its name/type, so it's
    // used here as the grounded check; UGCRequestJump is set true to ask for
    // a jump, and APICCTMove nudges the character opposite the camera's
    // forward vector for that physics step. If this isn't what "Back Jump"
    // means on this build, re-check by watching JumpCount/UGCRequestJump
    // live in ReClass while jumping normally, then adjust this function -
    // don't just assume it's right because it compiles and runs.
    if (BackJumpEnabled) {
        int* jumpCount = Player_JumpCountField(localPlayer);
        bool* reqJump = Player_UGCRequestJumpField(localPlayer);
        if (jumpCount && reqJump && *jumpCount <= 0) {
            *reqJump = true;
            Vector3 camForward = GetForward(Component_GetTransform(Camera_main()));
            Vector3 flatBack = Vector3(-camForward.x, 0.0f, -camForward.z);
            float len = sqrtf(flatBack.x * flatBack.x + flatBack.z * flatBack.z);
            if (len > 0.0001f) {
                flatBack = flatBack / len;
                APICCTMove(localPlayer, flatBack * 3.0f * dt);
            }
        }
    }

    // --- Fly --------------------------------------------------------------
    // RIOS-style fly adapted to Nyx: camera-forward glide + vertical control.
    // Uses APICCTTeleport (position set) instead of APICCTMove nudge for stronger
    // effect (closer to RIOS RunFly which uses Transform SetPosition).
    // No hook touches UpdateVelocity or gravity here, so it can still fight game
    // sync/anti-cheat. UNCALIBRATED.
    if (FlyMode) {
        void* localTF = Component_GetTransform(localPlayer);
        if (localTF) {
            Vector3 cur = get_position(localTF);
            Vector3 camForward = GetForward(Component_GetTransform(Camera_main()));
            Vector3 flat(camForward.x, 0.0f, camForward.z);
            float len = sqrtf(flat.x * flat.x + flat.z * flat.z);
            Vector3 next = cur;
            if (len > 0.0001f) {
                flat = flat / len;
                next.x += flat.x * (FlySpeed * dt);
                next.z += flat.z * (FlySpeed * dt);
            }
            if (FlyDirection != 0) {
                next.y += (float)FlyDirection * (FlySpeed * dt);
            }
            if (next.x != cur.x || next.y != cur.y || next.z != cur.z) {
                APICCTTeleport(localPlayer, next);
            }
        }
    }
}

#endif

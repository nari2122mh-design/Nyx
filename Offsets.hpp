#pragma once
#include <cstdint>
// Build-dependent constants for the OB56 UnityFramework (Mach-O UUID in
// MetaFreeOffsets.h). Every RVA below is relative to the image base, as
// consumed by getRealOffset() in Resolver.mm; field offsets are plain byte
// offsets inside the managed object.
//
// Provenance tags:
//   [V Ln]  verified: PASS line n of the user's new1.txt (old->new mapping report)
//   [M]     mapped: present in MoniteOB56-main reports/ob56_mapping.json (resolved from
//           the same framework, sha256 bc4285f3...03be6, via metadata tokens) but not in new1.txt.
//           Name/signature confirmed by metadata; never tested on a device.
//   [U]     unverified: in neither report.
//   [D Lxxxxxxx] dump-confirmed: present at that line of the user's dump.txt
//           (a Il2CppDumper-style dump.cs of this same OB56 build - 7 of the
//           [V]/[M] entries above matched it exactly by RVA+signature when
//           cross-checked). dump.txt has no module UUID of its own, so this
//           confirms the RVA exists with this name/signature in that dump,
//           not that the dump is this exact device's binary - getRealOffset()
//           still re-validates the live UUID before any of these are used.
//
// Duplicated names (Camera_main, Component_GetTransform, get_isLocalTeam) are
// aliases of the primary entry so the two copies can never drift apart again.
struct Offsets {
    // ---- UnityEngine.Camera / Component / Transform ----------------------
    static constexpr uintptr_t get_main                = 0x8D444B8; // [V L7]  Camera.get_main
    static constexpr uintptr_t get_transform           = 0x8D9AA20; // [V L6]  Component.get_transform
    static constexpr uintptr_t get_transformNode       = 0x714D934; // [M]     GCommon.TransformNode.get_transform; used by Esp.h get_transformNode()
    static constexpr uintptr_t WorldToViewpoint        = 0x8D43E38; // [V L8]  Camera.WorldToViewportPoint(Vector3)
    static constexpr uintptr_t WorldToScreenPoint      = 0x8D43DC4; // [M] Camera.WorldToScreenPoint
    static constexpr uintptr_t get_position            = 0x8DA9F3C; // [V L5]  Transform.get_position -> Vector3
    static constexpr uintptr_t Transform_GetPosition   = 0x8DA9FA0; // [V L28] Transform.get_position_Injected: void(Transform*, out Vector3*). NOT the Vector3-returning getter; use get_position for that
    static constexpr uintptr_t GetRotation             = 0x8DAA22C; // [M] Transform.get_rotation
    static constexpr uintptr_t GetForward              = 0x8DAA85C; // [V L13] Transform.get_forward
    static constexpr uintptr_t Camera_main             = get_main;
    static constexpr uintptr_t Component_GetTransform  = get_transform;

    // ---- UnityEngine.Physics ---------------------------------------------
    // Obfuscated: previous build IPBGFJNGLOH.FFLLOGJDGOJ, this build NCDPPPKFHHO.MOPLNHJHDOH.
    // Not called anywhere in the project yet.
    static constexpr uintptr_t Physics_Raycast         = 0x696008C; // [V L30]

    // ---- Player: state ---------------------------------------------------
    static constexpr uintptr_t Team                    = 0x5B3D6FC; // [V L10] Player.IsLocalTeammate(bool); Esp.h passes false
    static constexpr uintptr_t get_isLocalTeam         = Team;
    static constexpr uintptr_t Local                   = 0x5ADA6F0; // [M] Player.IsLocalPlayer
    static constexpr uintptr_t Nickname                = 0x5B15AF4; // [V L17] Player.get_NickName -> string
    static constexpr uintptr_t get_HP                  = 0x5B93E38; // [V L1]  Player.get_CurHP
    static constexpr uintptr_t get_maxHP               = 0x5AF5B4C; // [V L12] Player.get_MaxHP
    static constexpr uintptr_t get_IsDieing            = 0x5B03378; // [V L11] Player.get_IsDieing
    static constexpr uintptr_t get_IsVisible           = 0x5B21214; // [V L9]  Player.IsVisible
    static constexpr uintptr_t get_IsSighting          = 0x5B0F4BC; // [V L15] Player.get_IsSighting
    static constexpr uintptr_t get_IsFiring            = 0x5B05490; // [V L16] Player.IsFiring
    static constexpr uintptr_t IsAvatarReady           = 0x5B1683C; // [M] Player.get_IsAvatarInitialized

    // ---- Player: match / local player ------------------------------------
    // new1.txt maps the key "GetLocalPlayer" to UIHudDetectorController.GetLocalPlayer (0x34CE240),
    // but its static-ness is unknown and OB56::call passes no `this`. ob56_mapping.json gives
    // GameFacade.CurrentLocalPlayer, static, no params, ret Player: safe to call this way.
    static constexpr uintptr_t GetLocalPlayer          = 0x5DB83E4; // [M] GameFacade.CurrentLocalPlayer
    static constexpr uintptr_t GetLocalPlayer_UIHud    = 0x34CE240; // [V L3] UIHudDetectorController.GetLocalPlayer; unused, static-ness unknown
    static constexpr uintptr_t CurrentMatch            = 0x5DB7F50; // [V L2]  GameFacade.CurrentMatch -> match object

    // ---- Player: aim -----------------------------------------------------
    static constexpr uintptr_t GetAimRotation          = 0x5B09A1C; // [M] Player.GetAimRotation
    static constexpr uintptr_t set_aim                 = 0x5B1C3E0; // [V L14] Player.SetAimRotation(Quaternion, bool)
    static constexpr uintptr_t ResetSwapWeaponTime     = 0x5B1C25C; // [M] Player.ResetSwapWeaponTime
    static constexpr uintptr_t Player_GetHeadCollider  = 0x5B1A3A8; // [V L29] Player.get_HeadCollider

    // ---- Player: bone transforms -----------------------------------------
    static constexpr uintptr_t GetHeadPositions        = 0x5BB5D34; // [V L4]  Player.GetHeadTF
    static constexpr uintptr_t HipTF                   = 0x5BB5EE4; // [V L19] Player.GetHipTF
    // [M] Player.get_ArmBoneLeft / get_ArmBoneRight: real property getters, just stored far
    // from the GetXxxTF block. The name says "arm bone", so that it is the shoulder joint
    // is an assumption; check in the skeleton drawing.
    static constexpr uintptr_t LeftShoulderTF          = 0x5CD9394; // [M]
    static constexpr uintptr_t RightShoulderTF         = 0x5CD9500; // [M]
    static constexpr uintptr_t LeftAnkleTF             = 0x5BB632C; // [V L20] Player.GetLeftAnkleTF
    static constexpr uintptr_t RightAnkleTF            = 0x5BB6438; // [V L21] Player.GetRightAnkleTF
    static constexpr uintptr_t LeftToeTF               = 0x5BB6544; // [V L22] Player.GetLeftToeTF
    static constexpr uintptr_t RightToeTF              = 0x5BB665C; // [V L23] Player.GetRightToeTF
    static constexpr uintptr_t LeftHandTF              = 0x5B1B378; // [V L24] Player.get_LeftHandTF
    static constexpr uintptr_t RightHandTF             = 0x5B1B47C; // [V L25] Player.get_RightHandTF
    static constexpr uintptr_t LeftForeArmTF           = 0x5B1B580; // [V L26] Player.get_LeftForeArmTF
    static constexpr uintptr_t RightForeArmTF          = 0x5B1B684; // [V L27] Player.get_RightForeArmTF

    // ---- Player: movement (Music tab: Speed / Back Jump / Fly / Telemark) -
    // Both APICCT* entries are COW.GamePlay.Player's private explicit
    // implementation of IPhysicalCharacter - calling by RVA with `player` as
    // `this` works the same as any other instance method regardless of the
    // C# visibility/interface wrapping.
    static constexpr uintptr_t Player_APICCTMove       = 0x5B1137C; // [D L1339917] Player.IPhysicalCharacter.APICCTMove(Vector3); slot 82
    static constexpr uintptr_t Player_APICCTTeleport   = 0x5B11408; // [D L1339920] Player.IPhysicalCharacter.APICCTTeleport(Vector3); slot 83

    // ---- Guest (declared, not used by any source file) -------------------
    static constexpr uintptr_t GuestManager            = 0x7333464; // [M] GarenaMSDKMgr.get_Instance (static)
    static constexpr uintptr_t ResetGuest              = 0x7334E68; // [M] GarenaMSDKMgr.ResetGuest (instance)

    // ---- Field offsets (bytes inside the managed object, not RVAs) -------
    static constexpr uintptr_t MatchPlayers            = 0x148;     // [V L2][M]  match object field: Dictionary<byte,Player>; the report confirms it for this build
    static constexpr uintptr_t CameraMain              = 0x460;     // [M] Player.MainCameraTransform (Transform), offset registered in metadata
    static constexpr uintptr_t IsClientBot             = 0x518;     // [M] Player.IsClientBot (bool)
    static constexpr uintptr_t GuestSDKBind            = 0x78;      // [M] GarenaMSDKMgr.sdkBind; unused

    // Movement fields (Music tab). Recomputed by the game's own movement
    // code every tick (not a static config value) - see Movement.h for how
    // Player_Speed is used without fighting that each frame.
    static constexpr uintptr_t Player_Speed            = 0x5D8;     // [D L1336651] Player.Speed (float)
    static constexpr uintptr_t Player_JumpCount        = 0x2D4;     // [D L1336453] Player.JumpCount (int)
    static constexpr uintptr_t Player_UGCRequestJump   = 0x2D0;     // [D L1336451] Player.UGCRequestJump (bool)
};

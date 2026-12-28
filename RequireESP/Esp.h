#ifndef ESP_H
#define ESP_H

#ifndef IM_PI
#define IM_PI 3.14159265358979323846f
#endif
#define RAD2DEG(x) ((float)(x) * (float)(180.f / IM_PI))
#define DEG2RAD(x) ((float)(x) * (float)(IM_PI / 180.f))
#include <unordered_map>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <cfloat>
#include <math.h>
#include <string>
#include <vector>
#include <sys/mman.h>
#include <unistd.h>
#include <libkern/OSCacheControl.h>
#include <mach/mach.h>
#include <cerrno>
#include <pthread.h>
#include <dlfcn.h>
#ifndef MAP_JIT
#define MAP_JIT 0x800
#endif

#include "globals.h"
#include "Offsets.hpp"
#include "ManagedCall.h"
#include "PlayerDictionary.h"

ImU32 color = IM_COL32(255, 255, 255, 150);

static inline ImVec2 operator*(const ImVec2& lhs, const float rhs) { return ImVec2(lhs.x * rhs, lhs.y * rhs); }
static inline ImVec2 operator/(const ImVec2& lhs, const float rhs) { return ImVec2(lhs.x / rhs, lhs.y / rhs); }
static inline ImVec2 operator+(const ImVec2& lhs, const float rhs) { return ImVec2(lhs.x + rhs, lhs.y + rhs); }
static inline ImVec2 operator+(const ImVec2& lhs, const ImVec2& rhs) { return ImVec2(lhs.x + rhs.x, lhs.y + rhs.y); }
static inline ImVec2 operator-(const ImVec2& lhs, const ImVec2& rhs) { return ImVec2(lhs.x - rhs.x, lhs.y - rhs.y); }
static inline ImVec2 operator-(const ImVec2& lhs, const float rhs) { return ImVec2(lhs.x - rhs, lhs.y - rhs); }
static inline ImVec2 operator*(const ImVec2& lhs, const ImVec2& rhs) { return ImVec2(lhs.x * rhs.x, lhs.y * rhs.y); }
static inline ImVec2 operator/(const ImVec2& lhs, const ImVec2& rhs) { return ImVec2(lhs.x / rhs.x, lhs.y / rhs.y); }
static inline ImVec2& operator*=(ImVec2& lhs, const float rhs) {
    lhs.x *= rhs;
    lhs.y *= rhs;
    return lhs;
}
static inline ImVec2& operator/=(ImVec2& lhs, const float rhs) {
    lhs.x /= rhs;
    lhs.y /= rhs;
    return lhs;
}
static inline ImVec2& operator+=(ImVec2& lhs, const ImVec2& rhs) {
    lhs.x += rhs.x;
    lhs.y += rhs.y;
    return lhs;
}
static inline ImVec2& operator-=(ImVec2& lhs, const ImVec2& rhs) {
    lhs.x -= rhs.x;
    lhs.y -= rhs.y;
    return lhs;
}
static inline ImVec2& operator*=(ImVec2& lhs, const ImVec2& rhs) {
    lhs.x *= rhs.x;
    lhs.y *= rhs.y;
    return lhs;
}
static inline ImVec2& operator/=(ImVec2& lhs, const ImVec2& rhs) {
    lhs.x /= rhs.x;
    lhs.y /= rhs.y;
    return lhs;
}
static inline ImVec4 operator+(const ImVec4& lhs, const ImVec4& rhs) { return ImVec4(lhs.x + rhs.x, lhs.y + rhs.y, lhs.z + rhs.z, lhs.w + rhs.w); }
static inline ImVec4 operator-(const ImVec4& lhs, const ImVec4& rhs) { return ImVec4(lhs.x - rhs.x, lhs.y - rhs.y, lhs.z - rhs.z, lhs.w - rhs.w); }
static inline ImVec4 operator*(const ImVec4& lhs, const ImVec4& rhs) { return ImVec4(lhs.x * rhs.x, lhs.y * rhs.y, lhs.z * rhs.z, lhs.w * rhs.w); }

template <typename T>
inline T clamp(const T& n, const T& lower, const T& upper) {
    return std::max(lower, std::min(n, upper));
}


inline float lerp(float a, float b, float f) { return ::clamp<float>(a + f * (b - a), a > b ? b : a, a > b ? a : b); }

inline ImColor collerp(ImColor a, ImColor b, float f) { return {a.Value.x + f * (b.Value.x - a.Value.x), a.Value.y + f * (b.Value.y - a.Value.y), a.Value.z + f * (b.Value.z - a.Value.z), a.Value.w + f * (b.Value.w - a.Value.w)}; }

bool ESPEnable = false, ESPLine = false, ESPBox = false, ESP2DBox = false, ESP3DBox = false, ESP3DBox2 = false, Fov = false;
bool ESPCount = false, ESPArrow = false, ESPArrow2 = false, ESPHealth = false, ESPHealth2 = false, ESPName = false;
bool ESPOutline = false, ESPDistance = false, ESPDistance2 = false, RS = false;

// Music tab ("Wall Hack"): when off, DrawEsp() only draws an enemy if
// get_IsVisible() (Offsets::get_IsVisible, confirmed against dump.txt) says
// there is real line of sight - i.e. ESP behaves like a normal box+health
// readout with no wall bypass. On (default) draws every enemy in range
// regardless, which is what this ESP already did before this flag existed.
bool WallHack = true;

// Formato da box (0 = arredondada, 1 = retangular, 2 = com cantos)
extern int ESPBoxShape;

// Posição da barra de vida (0 = esquerda, 1 = direita)
extern int ESPHealthPosition;

// Sombra no nome (0 = com sombra)
extern int ESPNameShadow;

// Fonte usada para ESPName
extern ImFont* _espFont;

float sliderDistanceValue = 300.0f;
float AimbotFOV = 90.0f;
int AimCheck = 0;
int AimType = 0;
int AimWhen = 1;
bool Aimbot = false;
float AimDis = 150.0f;
bool Enable = true;
bool isAiming = false;
bool IgnoreBots = false;   // Pode ser ligado/desligado pelo menu
int AimMode = 1;           // 0 = Mais próximo do jogador | 1 = Mais próximo do centro da mira
bool IgnoreKnocked = false; // Ignora inimigos derrubados (knocked)
bool OnlyVisibleEnemies = false;
int AimTarget = 0;
bool ESPSkeleton = false;
bool SilentAim = false;
bool LimitToFOV = false;
bool enableESP = false;
float AimSpeed = 1.0f; // Valor entre 0.0f e 1.0f — 1.0 mira instantaneamente, 0.1 é bem lento
bool AutoFire = false;
float AutoFireDelay = 80.0f;
float AutoFirePosX = 82.0f;
float AutoFirePosY = 62.0f;
float AutoFireRadius = 60.0f;
float colorVisible[4]   = { 0.0f, 0.55f, 1.0f, 1.0f };  // ESP blue (RGBA, 0..1)
float colorInvisible[4] = { 0.0f, 0.55f, 1.0f, 1.0f };  // same blue (visibility does not change the colour)
float colorKnocked[4]   = { 1.0f, 0.0f, 0.0f, 1.0f };   // red while the enemy is knocked down (get_IsDieing)

void* get_main() {
    return OB56::call<void*>(Offsets::get_main);
}

void* get_transform(void* obj) {
    return obj ? OB56::call<void*>(Offsets::get_transform,obj) : nullptr;
}

void* get_transformNode(void* obj) {
    return obj ? OB56::call<void*>(Offsets::get_transformNode,obj) : nullptr;
}

Vector3 WorldToViewpoint(void* cam, Vector3 pos, int eye) {
    (void)eye;
    return cam ? OB56::call<Vector3>(Offsets::WorldToViewpoint,cam,pos) : Vector3();
}

Vector3 get_position(void* obj) {
    return obj ? OB56::call<Vector3>(Offsets::get_position,obj) : Vector3();
}

bool IsTeammate(void* player) {
    return player && OB56::call<bool>(Offsets::Team,player,false);
}

bool IsLocalPlayer(void* player) {
    return player && OB56::call<bool>(Offsets::Local,player);
}

ImVec2 world2screen_i(Vector3 pos) {
    auto cam = get_main();
    if (!cam) return {0, 0};

    Vector3 worldPoint = WorldToViewpoint(cam, pos, 2);
    Vector3 location;

    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;

    location.x = screenWidth * worldPoint.x;
    location.y = screenHeight - (screenHeight * worldPoint.y);
    location.z = worldPoint.z;

    return {location.x, location.y};
}

ImVec2 world2screen_c(Vector3 pos, bool& checker) {
    auto cam = get_main();
    if (!cam) return {0, 0};

    Vector3 worldPoint = WorldToViewpoint(cam, pos, 2);
    Vector3 location;

    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;

    location.x = screenWidth * worldPoint.x;
    location.y = screenHeight - (screenHeight * worldPoint.y);
    location.z = worldPoint.z;

    checker = location.z > 1;
    return {location.x, location.y};
}

int get_HP(void* player) {
    return player ? OB56::call<int>(Offsets::get_HP,player) : 0;
}

int get_maxHP(void* player) {
    return player ? OB56::call<int>(Offsets::get_maxHP,player) : 0;
}

bool get_isLiving(void* player) {
    if (get_HP(player) > 0) {
        return true;
    } else {
        return false;
    }
}

monoString* get_Nickname(void* player) {
    return player ? OB56::call<monoString*>(Offsets::Nickname,player) : nullptr;
}

std::string monoStringToStdString(monoString* mStr) {
    if (mStr == nullptr) return "";
    const char* s=mStr->toCString();
    return s ? std::string(s) : std::string();
}

std::string getPlayerNickname(void* player) {
    if (player == nullptr) return "";
    monoString* mStr = get_Nickname(player);
    return monoStringToStdString(mStr);
}

bool get_IsDieing(void* player) {
    return player && OB56::call<bool>(Offsets::get_IsDieing,player);
}

bool get_IsVisible(void* player) {
    return player && OB56::call<bool>(Offsets::get_IsVisible,player);
}

void* GetLocalPlayer(void* game) {
    (void)game;
    return OB56::call<void*>(Offsets::GetLocalPlayer);
}

void* Curent_Match() {
    return OB56::call<void*>(Offsets::CurrentMatch);
}

void* Camera_main() {
    return get_main();
}

Quaternion GetRotation(void* transform) {
    return transform ? OB56::call<Quaternion>(Offsets::GetRotation,transform) : Quaternion();
}

bool get_isLocalTeam(void* player) {
    return IsTeammate(player);
}

bool get_IsSighting(void* player) {
    return player && OB56::call<bool>(Offsets::get_IsSighting,player);
}

bool get_IsFiring(void* player) {
    return player && OB56::call<bool>(Offsets::get_IsFiring,player);
}

Vector3 WorldToScreenPoint(void* worldCam, Vector3 worldPos) {
    return worldCam ? OB56::call<Vector3>(Offsets::WorldToScreenPoint,worldCam,worldPos) : Vector3();
}

void* GetHeadPositions(void* player) {
    return player ? OB56::call<void*>(Offsets::GetHeadPositions,player) : nullptr;
}

void* Component_GetTransform(void* component) {
    return get_transform(component);
}

Quaternion GetRotationToTheLocation(Vector3 Target, float Height, Vector3 MyEnemy)
{
    return Quaternion::LookRotation((Target + Vector3(0, Height, 0)) - MyEnemy, Vector3(0, 1, 0));
}

static Vector3 GetHeadPosition(void* player) {
    return get_position(GetHeadPositions(player));
}

Vector3 GetNeckPosition(void* player) {
    Vector3 head = GetHeadPosition(player);
    Vector3 foot = get_position(Component_GetTransform(player));

    if (foot == Vector3(0, 0, 0)) {
        foot = Vector3(head.x, head.y - 1.0f, head.z);
    }

    float proportion = 0.9f; // Pescoço
    return head + (foot - head) * proportion;
}

Vector3 GetChestPosition(void* player) {
    Vector3 head = GetHeadPosition(player);
    Vector3 foot = get_position(Component_GetTransform(player));

    if (foot == Vector3(0, 0, 0)) {
        foot = Vector3(head.x, head.y - 1.0f, head.z);
    }

    float proportion = 0.75f; // Peito
    return head + (foot - head) * proportion;
}

Vector3 GetHipPosition(void* player) {
    return get_position(player ? OB56::call<void*>(Offsets::HipTF,player) : nullptr);
}

Vector3 GetLeftShoulderPosition(void* player) {
    return get_position(player ? OB56::call<void*>(Offsets::LeftShoulderTF,player) : nullptr);
}

Vector3 GetRightShoulderPosition(void* player) {
    return get_position(player ? OB56::call<void*>(Offsets::RightShoulderTF,player) : nullptr);
}

Vector3 GetLeftAnklePosition(void* player) {
    return get_position(player ? OB56::call<void*>(Offsets::LeftAnkleTF,player) : nullptr);
}

Vector3 GetRightAnklePosition(void* player) {
    return get_position(player ? OB56::call<void*>(Offsets::RightAnkleTF,player) : nullptr);
}

Vector3 GetLeftToePosition(void* player) {
    return get_position(player ? OB56::call<void*>(Offsets::LeftToeTF,player) : nullptr);
}

Vector3 GetRightToePosition(void* player) {
    return get_position(player ? OB56::call<void*>(Offsets::RightToeTF,player) : nullptr);
}

Vector3 GetLeftHandPosition(void* player) {
    return get_position(player ? OB56::call<void*>(Offsets::LeftHandTF,player) : nullptr);
}

Vector3 GetRightHandPosition(void* player) {
    return get_position(player ? OB56::call<void*>(Offsets::RightHandTF,player) : nullptr);
}

Vector3 GetRightForeArmPosition(void* player) {
    return get_position(player ? OB56::call<void*>(Offsets::RightForeArmTF,player) : nullptr);
}

Vector3 GetLeftForeArmPosition(void* player) {
    return get_position(player ? OB56::call<void*>(Offsets::LeftForeArmTF,player) : nullptr);
}

static Vector3 CameraMain(void* player) {
    if (!player) return Vector3();
    void* tf = *reinterpret_cast<void**>(reinterpret_cast<uintptr_t>(player)+Offsets::CameraMain);
    return get_position(tf);
}

Vector3 getPosition(void *transform) {
    return get_position(Component_GetTransform(transform));
}   

static Vector3 GetForward(void* transform) {
    return transform ? OB56::call<Vector3>(Offsets::GetForward,transform) : Vector3();
}

bool isFov(Vector3 vec1, Vector3 vec2, float diameter) {
    int x = vec1.x;
    int y = vec1.y;

    int x0 = vec2.x;
    int y0 = vec2.y;

    float radius = diameter / 2.0f; // Tính toán bán kính từ đường kính

    if ((pow(x - x0, 2) + pow(y - y0, 2)) <= pow(radius, 2)) {
        return true;
    } else {
        return false;
    }
}

Vector3 GetPlayerLocation(void* player) {
    Vector3 location;
    location = get_position(get_transform(player));
    return location;
}

bool IsClientBot(void* player) {
    return player && *reinterpret_cast<const bool*>(reinterpret_cast<uintptr_t>(player)+Offsets::IsClientBot);
}

bool IsAvatar(void* player) {
    return player && OB56::call<bool>(Offsets::IsAvatarReady,player);
}

bool ShouldIgnoreEnemy(void* enemy) {
    if (!enemy) return true;
    if (IgnoreBots && IsClientBot(enemy)) return true;
    if (IgnoreKnocked && get_IsDieing(enemy)) return true;
    if (get_HP(enemy) <= 0) return true;
    return false;
}

std::vector<void*> players;
void clearPlayers() {
    std::vector<void*> validPlayers;

    for (auto player : players) {
        if (!player) continue;
        if (!get_isLiving(player)) continue;
        if (get_HP(player) <= 0) continue;
        if (ShouldIgnoreEnemy(player)) continue;

        validPlayers.push_back(player);
    }

    players = validPlayers;
}


bool playerFind(void* pl) {
    if (pl != NULL) {
        for (int i = 0; i < players.size(); i++) {
            if (pl == players[i]) return true;
        }
    }
    return false;
}

static void* Player_GetHeadCollider(void* player) {
    return player ? OB56::call<void*>(Offsets::Player_GetHeadCollider,player) : nullptr;
}

static Vector3 Transform_GetPosition(void* transform) {
    return get_position(transform);
}

static void* GetTransform(void* player) {
    return get_transform(player);
}





bool IsVisible(void* player) {
    return get_IsVisible(player);
}

bool IsWithinFOV(float x, float y, float centerX, float centerY, float fovRadius) {
    float dx = x - centerX;
    float dy = y - centerY;
    return (dx * dx + dy * dy) <= (fovRadius * fovRadius);
}

Quaternion GetRotationToLocation(Vector3 targetLocation, float y_bias, Vector3 myLoc) {
    Vector3 direction = (targetLocation + Vector3(0, y_bias, 0)) - myLoc;
    return Quaternion::LookRotation(direction, Vector3::Up());
}

// Tested on device: `false` (MoniteOB56 original) still visually follows
// the head, and side shots deal zero damage - the bool does not separate
// visible aim from firing direction either way. `true` is what registered
// HEAD hits in front-facing tests, so it stays. True silent (crosshair
// stays put, bullet redirects) cannot be done through SetAimRotation at
// all: it rotates the character aim, while the bullet in this build
// follows the camera/crosshair ray. That needs hooking the actual
// shoot/fire method, whose RVA is not in this project's offset reports.
static void set_aim(void* player, Quaternion look) {
    if (player) OB56::call<void>(Offsets::set_aim,player,look,true);
}

// --- True-silent hook on Player.GetAimRotation ---------------------------
// Binary analysis: the weapon fire path calls GetAimRotation() and builds
// the outgoing fire message (UDPClient.Send id 988) from its yaw.
// Installed lazily - only inside a match, only when Silent Aim is on -
// never during game load. Links no libsubstrate (hard-linking it hung
// the sideloaded app at launch). The prologue patch is TRANSIENT: the
// trampoline is built once, but GetAimRotation's original 16 bytes go
// back the moment no silent shot can happen (NyxSetEntryPatch), so
// outside the shot window game memory is byte-identical to the original
// build - nothing for a memory scan to flag.
struct NyxQuatRaw { float x, y, z, w; };
using NyxGetAimRotationFn = NyxQuatRaw (*)(void* self, const void* methodInfo);
static NyxGetAimRotationFn nyxOrigGetAimRotation = nullptr;
static bool nyxSilentHookInstalled = false;
static bool g_silentHookActive = false;
static Quaternion g_silentAimRot;
static void* g_silentLocalPlayer = nullptr;
static int nyxHookFailStage = 0; // 1=mmap/vm_allocate tramp, 2=mprotect target, 4=no resolved addr
static int nyxHookErrno = 0;
static uintptr_t nyxUnitySlide = 0;
// Returning the fake angle to EVERY caller is what made the visible gun
// aim follow the head (animation/model code reads GetAimRotation too).
// Only the weapon fire path may see it: HNNODKIJGAI.DDIGKFOLCGI
// (RVA 0x60E91A8-0x60E9BE4 in dump.txt, identified by binary xref: it is
// the caller that builds the outgoing fire message from this getter).
// Everyone else gets the real angle, so nothing visibly moves.
static NyxQuatRaw NyxHookGetAimRotation(void* self, const void* methodInfo) {
    if (g_silentHookActive && self && self == g_silentLocalPlayer && nyxUnitySlide) {
        uintptr_t ret = reinterpret_cast<uintptr_t>(__builtin_return_address(0));
        uintptr_t rva = ret - nyxUnitySlide;
        if (rva >= 0x6000000 && rva < 0x6300000) {
            return NyxQuatRaw{g_silentAimRot.x, g_silentAimRot.y, g_silentAimRot.z, g_silentAimRot.w};
        }
    }
    return nyxOrigGetAimRotation(self, methodInfo);
}
// --- Stealth: transient entry patch --------------------------------------
// The trampoline is built ONCE, but GetAimRotation's prologue only holds
// the jump while a silent shot can actually happen (target locked with
// Silent Aim on). Every other moment - lobby, roaming, no target, aim
// bot only - the original 16 bytes are back in place and the page is
// R-X, so a memory scan finds byte-identical game code and no writable
// executable page. Every swap freezes the other threads first (patching
// without suspension raced game threads and crashed on the first shot).
static unsigned char nyxOrigEntry[16];
static uint64_t nyxTargetVA = 0;
static bool nyxEntryPatched = false;
static long nyxPageSz = 4096;

// pthread_jit_write_protect_np is not in the iOS SDK headers; resolve it
// once at runtime (present on iOS 14+) and use it if the kernel has it.
static void NyxJitWriteProtect(int mode) {
    static void (*fn)(int) = reinterpret_cast<void (*)(int)>(dlsym(RTLD_DEFAULT, "pthread_jit_write_protect_np"));
    if (fn) fn(mode);
}

// Build the trampoline + remember the original prologue WITHOUT touching
// the game's code. Returns the trampoline as the "original" function.
static bool NyxPrepareTrampoline(uint64_t va, void* hookFn, void** outOrig) {
    if (!va || !hookFn || !outOrig) return false;
    long ps = sysconf(_SC_PAGESIZE);
    if (ps <= 0) ps = 4096;
    nyxPageSz = ps;
    int mapFlags = MAP_PRIVATE | MAP_ANONYMOUS | MAP_JIT;
    NyxJitWriteProtect(0); // JIT page must be writable while we fill it
    void* tramp = mmap(nullptr, (size_t)ps, PROT_READ | PROT_WRITE | PROT_EXEC, mapFlags, -1, 0);
    if (tramp == MAP_FAILED) {
        // Fallback allocation via Mach VM (some sideload environments deny
        // RWX mmap but allow vm_allocate/vm_protect).
        vm_address_t vmAddr = 0;
        if (vm_allocate(mach_task_self(), &vmAddr, (vm_size_t)ps, VM_FLAGS_ANYWHERE) == KERN_SUCCESS &&
            vm_protect(mach_task_self(), vmAddr, (vm_size_t)ps, FALSE,
                       VM_PROT_READ | VM_PROT_WRITE | VM_PROT_EXECUTE) == KERN_SUCCESS) {
            tramp = reinterpret_cast<void*>(vmAddr);
        } else {
            nyxHookFailStage = 1;
            nyxHookErrno = errno;
            NyxJitWriteProtect(1);
            return false;
        }
    }
    unsigned char* t = static_cast<unsigned char*>(tramp);
    std::memcpy(t, reinterpret_cast<void*>(va), 16);           // original bytes -> trampoline
    std::memcpy(nyxOrigEntry, reinterpret_cast<void*>(va), 16); // original bytes -> restore copy
    uint64_t back = va + 16;
    uint32_t* tw = reinterpret_cast<uint32_t*>(t + 16);
    tw[0] = 0x58000050; // ldr x16, #8
    tw[1] = 0xD61F0200; // br x16
    std::memcpy(t + 24, &back, 8);
    sys_icache_invalidate(tramp, 32);
    // Trampoline page never stays writable: R-X like the rest of the binary.
    mprotect(tramp, (size_t)ps, PROT_READ | PROT_EXEC);
    NyxJitWriteProtect(1);
    nyxTargetVA = va;
    *outOrig = tramp;
    return true;
}

// Swap the prologue in (on) or put the game's own bytes back (off).
static void NyxSetEntryPatch(bool on) {
    if (!nyxTargetVA || on == nyxEntryPatched) return;
    long ps = nyxPageSz;
    uintptr_t page = nyxTargetVA & ~(uintptr_t)(ps - 1);
    NyxJitWriteProtect(0);
    if (mprotect(reinterpret_cast<void*>(page), (size_t)ps, PROT_READ | PROT_WRITE | PROT_EXEC) != 0) {
        nyxHookFailStage = 2;
        nyxHookErrno = errno;
        NyxJitWriteProtect(1);
        return;
    }
    // Freeze every other thread while the bytes change: patching without
    // suspension raced game threads inside GetAimRotation and crashed.
    thread_act_array_t threads = nullptr;
    mach_msg_type_number_t threadCount = 0;
    mach_port_t selfThread = mach_thread_self();
    bool suspended = (task_threads(mach_task_self(), &threads, &threadCount) == KERN_SUCCESS);
    thread_act_t* suspendedList = nullptr;
    mach_msg_type_number_t suspendedCount = 0;
    if (suspended) {
        suspendedList = new thread_act_t[threadCount];
        for (mach_msg_type_number_t i = 0; i < threadCount; i++) {
            if (threads[i] == selfThread) continue;
            if (thread_suspend(threads[i]) == KERN_SUCCESS) suspendedList[suspendedCount++] = threads[i];
        }
    }
    unsigned char* dst = reinterpret_cast<unsigned char*>(nyxTargetVA);
    if (on) {
        uint64_t hookAddr = reinterpret_cast<uint64_t>(NyxHookGetAimRotation);
        std::memcpy(dst + 8, &hookAddr, 8);
        uint32_t patch[2] = {0x58000050, 0xD61F0200}; // ldr x16,#8 ; br x16
        std::memcpy(dst, patch, 8);
    } else {
        std::memcpy(dst, nyxOrigEntry, 16); // byte-identical to the original build
    }
    sys_icache_invalidate(dst, 16);
    if (suspended) {
        for (mach_msg_type_number_t i = 0; i < suspendedCount; i++) {
            thread_resume(suspendedList[i]);
            mach_port_deallocate(mach_task_self(), suspendedList[i]);
        }
        delete[] suspendedList;
        for (mach_msg_type_number_t i = 0; i < threadCount; i++) mach_port_deallocate(mach_task_self(), threads[i]);
        vm_deallocate(mach_task_self(), reinterpret_cast<vm_address_t>(threads), threadCount * sizeof(thread_act_t));
        mach_port_deallocate(mach_task_self(), selfThread);
    }
    mprotect(reinterpret_cast<void*>(page), (size_t)ps, PROT_READ | PROT_EXEC);
    NyxJitWriteProtect(1);
    nyxEntryPatched = on;
}

static void NyxTryInstallSilentHook() {
    if (nyxSilentHookInstalled) return;
    uint64_t addr = getRealOffset(Offsets::GetAimRotation);
    if (!addr) { nyxHookFailStage = 4; nyxHookErrno = 0; return; }
    nyxUnitySlide = (uintptr_t)(addr - Offsets::GetAimRotation);
    void* orig = nullptr;
    if (NyxPrepareTrampoline(addr, reinterpret_cast<void*>(NyxHookGetAimRotation), &orig)) {
        nyxOrigGetAimRotation = reinterpret_cast<NyxGetAimRotationFn>(orig);
        nyxSilentHookInstalled = true;
        nyxEntryPatched = false; // game code untouched until the first shot window
    }
}


void* targetEnemy = nullptr;
static float lastTargetChangeTime = 0.0f;

bool IsTargetInPlayerView(void* player, void* target) {
    Vector3 playerForward = GetForward(Component_GetTransform(Camera_main())); 
    Vector3 playerToTarget = Vector3::Normalized(GetHeadPosition(target) - CameraMain(player));
    float angle = RAD2DEG(acos(fmaxf(-1.0f,fminf(1.0f,Vector3::Dot(playerForward, playerToTarget)))));

    return angle <= AimbotFOV / 6.0f;
}

struct BoneMovementTracker {
    Vector3 lastHip;
    int framesMoved = 0;
};

static std::unordered_map<void*, BoneMovementTracker> boneHistory;

std::vector<void*> GetEnemies(void* match) {
    std::vector<void*> enemies;

    if (!match) return enemies;

    void* localPlayer = GetLocalPlayer(match);
    if (!localPlayer) return enemies;

    IL2CppPlayerDict dict(*reinterpret_cast<void**>(reinterpret_cast<uintptr_t>(match)+Offsets::MatchPlayers));
    if (!dict.isValid()) return enemies;
    for (int i = 0; i < dict.getCount(); ++i) {
        void* player = dict.getPlayer(i);
        if (!player || player == localPlayer) continue;

        if (IsTeammate(player)) continue;
        if (!get_main()) continue;
        if (!IsAvatar(player)) continue; 
        if (get_maxHP(player) <= 0 || get_HP(player) <= 0) continue;
        if (!get_isLiving(player)) continue;
        if (!GetTransform(player)) continue;

        Vector3 pos = GetPlayerLocation(player);
        if ((pos.x == 0 && pos.y == 0 && pos.z == 0) ||
            !std::isfinite(pos.x) || !std::isfinite(pos.y) || !std::isfinite(pos.z)) continue;
        if (fabs(pos.x) > 10000 || fabs(pos.y) > 10000 || fabs(pos.z) > 10000) continue;

        Vector3 localPos = GetPlayerLocation(localPlayer);
        float distance = Vector3::Distance(pos, localPos);
        if (distance > 150.0f) continue;

        enemies.push_back(player);
    }

    return enemies;
}

void ClearBoneHistory() {
    boneHistory.clear();
}

void DrawText2(ImFont * _espFont, float fontSize, ImVec2 position, ImColor Color, const char *text, ImColor colorFilled)
{
    ImGui::GetBackgroundDrawList()->AddRectFilled(ImVec2(position.x - 3, position.y - 3), 
                                                  ImVec2(position.x + _espFont->CalcTextSizeA(fontSize, MAXFLOAT, 0.0f, text).x + 3, 
                                                         position.y + 12), colorFilled, 0, 0);
    ImDrawList* draw_list = ImGui::GetForegroundDrawList();
    draw_list->AddText(NULL, fontSize, position, Color, text);
}

void DrawEsp() {
    ImDrawList* drawList = ImGui::GetBackgroundDrawList();

    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;
    ImVec2 screenCenter(screenWidth / 2.0f, screenHeight / 2.0f);

    void* CurrentMatch = Curent_Match();
    void* LocalPlayer = GetLocalPlayer(CurrentMatch);
    void* Camera = Camera_main();
    void* mainCamera = get_main();

    if (!CurrentMatch) {
        ClearBoneHistory();
    }

    if (!LocalPlayer || !Camera || !mainCamera) {
        players.clear();
        targetEnemy = nullptr;
        return;
    }

    std::vector<void*> currentPlayers = GetEnemies(CurrentMatch);
    if (currentPlayers.empty()) { targetEnemy = nullptr; return; }

    for (void* player : currentPlayers) {
        if (!player || !get_main() || IsTeammate(player)) continue;
        if (!WallHack && !IsVisible(player)) continue;

        Vector3 headPos3D = GetPlayerLocation(player) + Vector3(0, 1.5f, 0);
        Vector3 footPos3D = GetPlayerLocation(player) + Vector3(0, -0.15f, 0);

        bool onScreenHead = false;
        bool onScreenFoot = false;
        ImVec2 headScreen = world2screen_c(headPos3D, onScreenHead);
        ImVec2 footScreen = world2screen_c(footPos3D, onScreenFoot);
        if (!onScreenHead || !onScreenFoot) continue;

        float boxHeight = fabs(headScreen.y - footScreen.y);
        float boxWidth = boxHeight * 0.6f;
        if (boxHeight < 2.0f || boxHeight > 2000.0f) continue;

        Vector3 playerLoc = GetPlayerLocation(player);
        Vector3 cameraLoc = GetPlayerLocation(get_main());
        float distance = Vector3::Distance(playerLoc, cameraLoc);
        if (distance > 150.0f) continue;

        ImVec2 topLeft(footScreen.x - boxWidth / 2.0f, headScreen.y);
        ImVec2 bottomRight(footScreen.x + boxWidth / 2.0f, footScreen.y);

        ImVec2 screenTopCenter(screenWidth / 2.0f, 0.0f);
        ImVec2 boxTopCenter((topLeft.x + bottomRight.x) / 2.0f, topLeft.y);
        // One colour per enemy for line, box, name underline and skeleton: blue, red once knocked.
        const float* espRGBA = get_IsDieing(player) ? colorKnocked : colorVisible;
        const ImColor lineColor(espRGBA[0], espRGBA[1], espRGBA[2], espRGBA[3]);

        if (ESPLine) drawList->AddLine(screenTopCenter, boxTopCenter, lineColor, 1.5f);
        if (ESPBox) {
            // OUTLAWS: full outline instead of corner brackets, plus a cheap glow
            // (two wider, fainter copies of the same rect drawn underneath).
            ImVec2 glowMin = topLeft - 2.0f, glowMax = bottomRight + 2.0f;
            ImColor glowColor(espRGBA[0], espRGBA[1], espRGBA[2], espRGBA[3] * 0.22f);
            drawList->AddRect(glowMin - 1.0f, glowMax + 1.0f, glowColor, 3.0f, 0, 4.0f);
            drawList->AddRect(glowMin, glowMax, glowColor, 3.0f, 0, 2.5f);
            drawList->AddRect(topLeft, bottomRight, lineColor, 3.0f, 0, 1.4f);
        }

        bool alive = get_isLiving(player);
        if (alive) {
            int health = get_HP(player);
            int maxhp = get_maxHP(player);
            float boxCenterX = (topLeft.x + bottomRight.x) / 2.0f;
            float hpFrac = (maxhp > 0) ? (float)health / (float)maxhp : 0.0f;
            if (hpFrac < 0.0f) hpFrac = 0.0f;
            if (hpFrac > 1.0f) hpFrac = 1.0f;
            ImColor healthColor = get_IsDieing(player) ? ImColor(255, 0, 0)
                : ImColor((int)((1.0f - hpFrac) * 255.0f), (int)(hpFrac * 255.0f), 0, 255);

            // OUTLAWS: vertical bar on the box's left edge instead of a horizontal
            // one above it - fills bottom-up with the health fraction.
            if (ESPHealth) {
                float barW = 4.0f;
                float barX = topLeft.x - 8.0f;
                float rounding = barW / 2.0f;
                ImVec2 barTopLeft(barX, topLeft.y), barBottomRight(barX + barW, bottomRight.y);
                drawList->AddRectFilled(barTopLeft, barBottomRight, ImColor(0, 0, 0, 110), rounding);
                float filledTop = bottomRight.y - (bottomRight.y - topLeft.y) * hpFrac;
                drawList->AddRectFilled(ImVec2(barX, filledTop), barBottomRight, healthColor, rounding);
            }

            if (ESPName) {
                std::string nickname = IsClientBot(player) ? "BOT" : getPlayerNickname(player);
                float fontScale = 0.40f;
                float textSizeY = ImGui::GetFontSize() * fontScale;
                ImVec2 textSize = ImGui::CalcTextSize(nickname.c_str()) * fontScale;
                ImVec2 namePosition(boxCenterX - textSize.x / 2, bottomRight.y + 4.0f);
                ImVec2 bgMin(namePosition.x - 4, namePosition.y - 2);
                ImVec2 bgMax(namePosition.x + textSize.x + 4, namePosition.y + textSize.y + 3);
                drawList->AddRectFilled(bgMin, bgMax, ImColor(6, 9, 14, 230), 3.0f);
                drawList->AddText(ImGui::GetFont(), textSizeY, namePosition, ImColor(235, 235, 240, 255), nickname.c_str());
            }

            if (ESPDistance) {
                char distanceText[32];
                sprintf(distanceText, "%.0f m", distance);
                ImVec2 distPos(bottomRight.x + 6.0f, topLeft.y);

                ImColor distColor = (distance <= 10.0f) ? ImColor(255, 0, 0) :
                                    (distance <= 20.0f) ? ImColor(255, 128, 0) :
                                    (distance <= 30.0f) ? ImColor(255, 255, 0) : ImColor(0, 255, 0);
                drawList->AddText(ImGui::GetFont(), ImGui::GetFontSize() * 0.45f, distPos, distColor, distanceText);
            }

            if (ESPSkeleton) {
                Vector3 head = GetHeadPosition(player);
                Vector3 hip = GetHipPosition(player);
                Vector3 neck = head - Vector3(0, 0.15f, 0);
                Vector3 leftShoulder = GetLeftShoulderPosition(player);
                Vector3 rightShoulder = GetRightShoulderPosition(player);
                Vector3 leftHand = GetLeftHandPosition(player);
                Vector3 rightHand = GetRightHandPosition(player);
                Vector3 leftForeArm = GetLeftForeArmPosition(player);
                Vector3 rightForeArm = GetRightForeArmPosition(player);
                Vector3 leftAnkle = GetLeftAnklePosition(player);
                Vector3 rightAnkle = GetRightAnklePosition(player);
                Vector3 leftToe = GetLeftToePosition(player);
                Vector3 rightToe = GetRightToePosition(player);

                const ImColor skeletonColor = lineColor;

                ImVec2 screenHead = world2screen_i(head);
                ImVec2 screenNeck = world2screen_i(neck);
                ImVec2 screenHip = world2screen_i(hip);
                ImVec2 screenLeftShoulder = world2screen_i(leftShoulder);
                ImVec2 screenRightShoulder = world2screen_i(rightShoulder);
                ImVec2 screenLeftHand = world2screen_i(leftHand);
                ImVec2 screenRightHand = world2screen_i(rightHand);
                ImVec2 screenLeftForeArm = world2screen_i(leftForeArm);
                ImVec2 screenRightForeArm = world2screen_i(rightForeArm);
                ImVec2 screenLeftAnkle = world2screen_i(leftAnkle);
                ImVec2 screenRightAnkle = world2screen_i(rightAnkle);
                ImVec2 screenLeftToe = world2screen_i(leftToe);
                ImVec2 screenRightToe = world2screen_i(rightToe);

                drawList->AddLine(screenNeck, screenHip, skeletonColor, 1.8f);
                drawList->AddLine(screenNeck, screenLeftShoulder, skeletonColor, 1.8f);
                drawList->AddLine(screenNeck, screenRightShoulder, skeletonColor, 1.8f);
                drawList->AddLine(screenLeftShoulder, screenLeftForeArm, skeletonColor, 1.8f);
                drawList->AddLine(screenRightShoulder, screenRightForeArm, skeletonColor, 1.8f);
                drawList->AddLine(screenLeftForeArm, screenLeftHand, skeletonColor, 1.8f);
                drawList->AddLine(screenRightForeArm, screenRightHand, skeletonColor, 1.8f);
                drawList->AddLine(screenHip, screenLeftAnkle, skeletonColor, 1.8f);
                drawList->AddLine(screenHip, screenRightAnkle, skeletonColor, 1.8f);
                drawList->AddLine(screenLeftAnkle, screenLeftToe, skeletonColor, 1.8f);
                drawList->AddLine(screenRightAnkle, screenRightToe, skeletonColor, 1.8f);
            }
        }
    }
}

@interface AFUITouch : UITouch
@property (nonatomic) UITouchPhase afPhase;
@property (nonatomic) CGPoint afLocation;
@property (nonatomic, weak) UIWindow *afWindow;
@property (nonatomic, weak) UIView *afView;
@property (nonatomic) NSTimeInterval afTimestamp;
@end

@implementation AFUITouch
- (UITouchPhase)phase { return self.afPhase; }
- (NSTimeInterval)timestamp { return self.afTimestamp; }
- (CGPoint)locationInWindow:(UIView *)view { return self.afLocation; }
- (CGPoint)locationInView:(UIView *)view { return [view convertPoint:self.afLocation fromView:nil]; }
- (UIWindow *)window { return self.afWindow; }
- (UIView *)view { return self.afView; }
- (NSUInteger)tapCount { return 1; }
- (CGFloat)majorRadius { return 18; }
- (CGFloat)majorRadiusTolerance { return 18; }
- (CGFloat)minorRadius { return 18; }
@end

static UIView *AFFindGameView(UIWindow *window) {
    if (!window) return nil;
    UIView *fallbackMTK = nil;
    NSMutableArray<UIView *> *stack = [NSMutableArray arrayWithArray:window.subviews];
    while (stack.count > 0) {
        UIView *v = stack.lastObject;
        [stack removeLastObject];
        if (v != renderView) {
            NSString *cn = NSStringFromClass([v class]);
            if ([cn containsString:@"Unity"]) return v;
            if ([v isKindOfClass:[MTKView class]] && !fallbackMTK) fallbackMTK = v;
        }
        [stack addObjectsFromArray:v.subviews];
    }
    return fallbackMTK ?: window;
}

static void AFDispatchTouch(UIView *targetView, UIWindow *window, CGPoint windowPoint, UITouchPhase phase) {
    AFUITouch *touch = [[AFUITouch alloc] init];
    touch.afPhase = phase;
    touch.afLocation = windowPoint;
    touch.afWindow = window;
    touch.afView = targetView;
    touch.afTimestamp = CACurrentMediaTime();
    NSSet *set = [NSSet setWithObject:touch];
    if (phase == UITouchPhaseBegan) {
        [targetView touchesBegan:set withEvent:nil];
    } else if (phase == UITouchPhaseEnded) {
        [targetView touchesEnded:set withEvent:nil];
    }
}

void AimbotRun() {
    ImDrawList* drawList = ImGui::GetBackgroundDrawList();

    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;
    ImVec2 screenCenter(screenWidth / 2.0f, screenHeight / 2.0f);
    Vector2 vecScreenCenter(screenCenter.x, screenCenter.y);
    static Quaternion afSavedRot;
    static bool afSavedValid = false;

    g_silentHookActive = false; // re-set below only on a live silent shot
    if (!SilentAim) NyxSetEntryPatch(false); // stealth: silent off = pristine bytes

    void* CurrentMatch = Curent_Match();
    if (!CurrentMatch) {
        ClearBoneHistory();
        NyxSetEntryPatch(false); // left the match: game bytes restored
        return;
    }

    void* LocalPlayer = GetLocalPlayer(CurrentMatch);
    void* Camera = Camera_main();

    if (!LocalPlayer || !Camera) {
        targetEnemy = nullptr;
        ClearBoneHistory();
        NyxSetEntryPatch(false);
        return;
    }

    std::vector<void*> currentPlayers = GetEnemies(CurrentMatch);
    if (currentPlayers.empty()) { targetEnemy = nullptr; NyxSetEntryPatch(false); return; }

    float closestDistance = FLT_MAX;
    void* closestEnemy = nullptr;
    float switchThreshold = 5.0f;

    if (targetEnemy && std::find(currentPlayers.begin(),currentPlayers.end(),targetEnemy)==currentPlayers.end()) targetEnemy=nullptr;
    if (targetEnemy && !ShouldIgnoreEnemy(targetEnemy) && !IsTeammate(targetEnemy)) {
        if (OnlyVisibleEnemies && !IsVisible(targetEnemy)) {
            targetEnemy = nullptr;
        } else {
            Vector3 targetPos = (AimTarget == 0) ? GetHeadPosition(targetEnemy) :
                                 (AimTarget == 1) ? (GetHeadPosition(targetEnemy) - Vector3(0, 0.15f, 0)) :
                                                    GetHipPosition(targetEnemy);
            bool onScreen = false;
            ImVec2 screenPos = world2screen_c(targetPos, onScreen);
            Vector2 vecScreenPos(screenPos.x, screenPos.y);

            float dist2D = Vector2::Distance(vecScreenCenter, vecScreenPos);

            if (onScreen && dist2D <= AimbotFOV) {
                closestEnemy = targetEnemy;
                closestDistance = (AimMode == 0) ?
                    Vector3::Distance(targetPos, CameraMain(LocalPlayer)) :
                    dist2D;
            }
        }
    }

    for (void* enemy : currentPlayers) {
        if (!enemy || IsTeammate(enemy) || ShouldIgnoreEnemy(enemy)) continue;
        if (OnlyVisibleEnemies && !IsVisible(enemy)) continue;
        if (!IsTargetInPlayerView(LocalPlayer, enemy)) continue;

        Vector3 targetPos = (AimTarget == 0) ? GetHeadPosition(enemy) :
                             (AimTarget == 1) ? (GetHeadPosition(enemy) - Vector3(0, 0.15f, 0)) :
                                                GetHipPosition(enemy);

        bool onScreen = false;
        ImVec2 screenPos = world2screen_c(targetPos, onScreen);
        if (!onScreen) continue;

        Vector2 vecScreenPos(screenPos.x, screenPos.y);
        float dist2D = Vector2::Distance(vecScreenCenter, vecScreenPos);
        if (dist2D > AimbotFOV) continue;

        float dist = (AimMode == 0) ?
            Vector3::Distance(targetPos, CameraMain(LocalPlayer)) :
            dist2D;

        if (dist + switchThreshold < closestDistance) {
            closestDistance = dist;
            closestEnemy = enemy;
        }
    }

    if (closestEnemy) {
        targetEnemy = closestEnemy;
        Vector3 targetPos = (AimTarget == 0) ? GetHeadPosition(closestEnemy) :
                             (AimTarget == 1) ? (GetHeadPosition(closestEnemy) - Vector3(0, 0.15f, 0)) :
                                                GetHipPosition(closestEnemy);

        Quaternion aimRot = GetRotationToLocation(targetPos, 0.0f, CameraMain(LocalPlayer));
        Quaternion currentRot = OB56::call<Quaternion>(Offsets::GetAimRotation,LocalPlayer);
        Quaternion finalRot = Quaternion::Lerp(currentRot, aimRot, AimSpeed);

        bool scoped = get_IsSighting(LocalPlayer);
        bool firing = get_IsFiring(LocalPlayer);

        // OUTLAWS: Silent Aim no longer needs the visible Aim Bot toggle on - it
        // used to be gated behind `Aimbot && SilentAim`, which meant turning the
        // feature on also forced the visible, smoothed crosshair-snap to run.
        // The two are mutually exclusive now: Silent Aim (if its own toggle is
        // on) always wins, since both would otherwise fight over the same
        // SetAimRotation call every frame.
        if (SilentAim) {
            // Only while firing (plus MoniteOB56's 3-frame hold afterwards,
            // to cover tap-shots whose firing flag drops between frames):
            // the fake angle must be there for the shot, but must NOT stay
            // applied while merely locked on - holding it is what made the
            // visible aim stick to the head like a normal aimbot.
            NyxTryInstallSilentHook();
            if (nyxSilentHookInstalled) {
                // Caller-filtered hook: only the fire path (see hook above)
                // ever reads the fake angle, and only while a target is
                // locked - independent of the firing flag, so there is no
                // race with the game's update order (the old firing-gated
                // version alternated red/yellow hits depending on which
                // frame the shot landed in). AimBot toggle stays untouched.
                if (AimWhen != 2 || scoped) {
                    g_silentAimRot = aimRot;
                    g_silentLocalPlayer = LocalPlayer;
                    g_silentHookActive = true;
                }
                // stealth: jump in place only while a shot can happen
                NyxSetEntryPatch(g_silentHookActive);
                afSavedValid = false;
            } else {
                // Hook not installed yet: proven SetAimRotation fallback,
                // only while firing (+3 frame hold for tap shots).
                static int afHoldFrames = 0;
                if (firing) afHoldFrames = 3;
                else if (afHoldFrames > 0) afHoldFrames--;
                bool silentActive = (firing || afHoldFrames > 0) && (AimWhen != 2 || scoped);
                if (silentActive) {
                    if (!afSavedValid) { afSavedRot = currentRot; afSavedValid = true; }
                    set_aim(LocalPlayer, aimRot);
                } else if (afSavedValid) {
                    set_aim(LocalPlayer, afSavedRot);
                    afSavedValid = false;
                }
            }
        } else if (Aimbot && (AimWhen == 0 || (AimWhen == 1 && firing) || (AimWhen == 2 && scoped))) {
            set_aim(LocalPlayer, finalRot);
            afSavedValid = false;
        } else {
            if (afSavedValid) {
                set_aim(LocalPlayer, afSavedRot);
                afSavedValid = false;
            }
        }

        if (AutoFire) {
            bool afOnScreen = false;
            ImVec2 afScreenPos = world2screen_c(targetPos, afOnScreen);
            float afDist2D = Vector2::Distance(vecScreenCenter, Vector2(afScreenPos.x, afScreenPos.y));
            bool afReady = afOnScreen && afDist2D <= AutoFireRadius && IsVisible(closestEnemy) && (AimWhen != 2 || scoped);
            static void *afTarget = nullptr;
            static CFTimeInterval afLockTime = 0;
            static CFTimeInterval afLastFire = 0;
            CFTimeInterval afNow = CACurrentMediaTime();
            if (afTarget != closestEnemy) { afTarget = closestEnemy; afLockTime = afNow; }
            if (afReady && (afNow - afLockTime) >= (AutoFireDelay / 1000.0) && (afNow - afLastFire) >= 0.18) {
                afLastFire = afNow;
                UIWindow *afWindow = [UIApplication sharedApplication].keyWindow;
                UIView *afGameView = AFFindGameView(afWindow);
                if (afWindow && afGameView) {
                    CGPoint afPoint = CGPointMake(screenWidth * AutoFirePosX / 100.0f, screenHeight * AutoFirePosY / 100.0f);
                    AFDispatchTouch(afGameView, afWindow, afPoint, UITouchPhaseBegan);
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.07 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        AFDispatchTouch(afGameView, afWindow, afPoint, UITouchPhaseEnded);
                    });
                }
            }
        }
    } else {
        targetEnemy = nullptr;
        NyxSetEntryPatch(false); // no target: game bytes restored
        if (afSavedValid && LocalPlayer) {
            set_aim(LocalPlayer, afSavedRot);
            afSavedValid = false;
        }
    }

    if (SilentAim) {
        // On-screen diagnostic so a single device test settles whether the
        // hook installed at all (manual trampoline succeeded in this process?)
        // Top-left, under where ESP text normally starts.
        char hookBuf[80];
        if (nyxSilentHookInstalled) {
            std::snprintf(hookBuf, sizeof(hookBuf),
                          nyxEntryPatched ? "SILENT HOOK ON (PATCHED)" : "SILENT HOOK ON (CLEAN)");
        } else {
            std::snprintf(hookBuf, sizeof(hookBuf), "SILENT HOOK OFF s%d e%d", nyxHookFailStage, nyxHookErrno);
        }
        ImU32 hookColor = nyxSilentHookInstalled
            ? (nyxEntryPatched ? IM_COL32(255, 255, 0, 255) : IM_COL32(0, 255, 0, 255))
            : IM_COL32(255, 0, 0, 255);
        drawList->AddText(ImVec2(16, 90), hookColor, hookBuf);
    }
}

#endif
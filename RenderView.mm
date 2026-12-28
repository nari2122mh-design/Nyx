#import "RenderView.h"
#import <Metal/Metal.h>
#import <MetalKit/MetalKit.h>
#include "LIB/IMGUI/imgui.h"
#include "LIB/IMGUI/imgui_impl_metal.h"
// Theme.h assumes imgui.h is already visible (no include guard/include of its own)
#include "LIB/Other/Theme.h"
#include "RequireESP/Vector3.h"
#include "RequireESP/Vector2.h"
#include "RequireESP/Quaternion.h"
#include "RequireESP/Monostring.h"
#include "RequireESP/Esp.h"
#include "RequireESP/Movement.h"

ImFont* g_espFont = nullptr;
UIColor* panelAccentColor = nil;
UIView* renderView = nil; // Nyx's own overlay view; see RequireESP/globals.h
int ESPBoxShape = 0;
int ESPHealthPosition = 0;
int ESPNameShadow = 0;

@interface NyxRenderController () <MTKViewDelegate>
@property (nonatomic, strong) id<MTLDevice> device;
@property (nonatomic, strong) id<MTLCommandQueue> queue;
@end

@implementation NyxRenderController

- (MTKView *)mtkView { return (MTKView *)self.view; }

- (void)loadView {
    CGRect bounds = UIScreen.mainScreen.bounds;
    self.view = [[MTKView alloc] initWithFrame:bounds];
    self.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    renderView = self.view; // let AFFindGameView() in Esp.h skip our own view
}

- (void)viewDidLoad {
    [super viewDidLoad];
    panelAccentColor = [UIColor colorWithRed:0.57 green:0.49 blue:1.00 alpha:1];

    _device = MTLCreateSystemDefaultDevice();
    if (!_device) { NSLog(@"[Nyx] no Metal device, overlay disabled"); return; }
    _queue = [_device newCommandQueue];

    self.mtkView.device = _device;
    self.mtkView.delegate = self;
    self.mtkView.clearColor = MTLClearColorMake(0, 0, 0, 0);
    self.mtkView.backgroundColor = UIColor.clearColor;
    self.mtkView.opaque = NO;        // without this the MTKView's CAMetalLayer
    self.mtkView.layer.opaque = NO;  // paints an opaque black frame over the game
    self.mtkView.userInteractionEnabled = NO; // overlay never eats game touches

    IMGUI_CHECKVERSION();
    ImGui::CreateContext();
    ImGuiIO &io = ImGui::GetIO();
    io.IniFilename = NULL;
    SetDarkThemeColors();
    g_espFont = io.Fonts->AddFontFromFileTTF("/System/Library/Fonts/Core/HelveticaNeue.ttc", 32.f);
    if (!g_espFont) g_espFont = io.Fonts->AddFontDefault();
    ImGui_ImplMetal_Init(_device);
}

- (void)drawInMTKView:(MTKView *)view {
    ImGuiIO &io = ImGui::GetIO();
    io.DisplaySize = ImVec2(view.bounds.size.width, view.bounds.size.height);
    CGFloat scale = view.window.screen.nativeScale ?: UIScreen.mainScreen.nativeScale;
    io.DisplayFramebufferScale = ImVec2(scale, scale);
    io.DeltaTime = 1.0f / (float)(view.preferredFramesPerSecond ?: 60);

    id<MTLCommandBuffer> cmd = [_queue commandBuffer];
    MTLRenderPassDescriptor *pass = view.currentRenderPassDescriptor;
    if (!pass) { [cmd commit]; return; }

    id<MTLRenderCommandEncoder> enc = [cmd renderCommandEncoderWithDescriptor:pass];
    ImGui_ImplMetal_NewFrame(pass);
    ImGui::NewFrame();

    // Fast Weapon Swap stays a one-shot action triggered from Panel.mm, not
    // a per-frame tick, so it isn't repeated here.
    if (enableESP) DrawEsp();
    if (Aimbot || SilentAim || AutoFire) AimbotRun();
    else { g_silentHookActive = false; NyxSetEntryPatch(false); } // all off: pristine game bytes
    MovementTick(io.DeltaTime);
    if (Fov) {
        // OUTLAWS: one continuous stroked circle instead of 48 rotating dashes.
        ImDrawList *dl = ImGui::GetBackgroundDrawList();
        CGFloat w = UIScreen.mainScreen.bounds.size.width, h = UIScreen.mainScreen.bounds.size.height;
        ImVec2 c(w / 2.f, h / 2.f);
        CGFloat r, g, b, a; [panelAccentColor getRed:&r green:&g blue:&b alpha:&a];
        ImColor col((float)r, (float)g, (float)b, (float)a);
        ImColor glow((float)r, (float)g, (float)b, (float)a * 0.25f);
        dl->AddCircle(c, AimbotFOV + 2.0f, glow, 0, 4.0f);
        dl->AddCircle(c, AimbotFOV, col, 0, 1.6f);
    }

    ImGui::Render();
    ImGui_ImplMetal_RenderDrawData(ImGui::GetDrawData(), cmd, enc);
    [enc endEncoding];
    [cmd presentDrawable:view.currentDrawable];
    [cmd commit];
}

- (void)mtkView:(MTKView *)view drawableSizeWillChange:(CGSize)size {}

+ (void)attach {
    static UIWindow *window;
    if (window) return;
    UIWindowScene *scene = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes)
        if ([s isKindOfClass:UIWindowScene.class]) { scene = (UIWindowScene *)s; break; }
    window = scene ? [[UIWindow alloc] initWithWindowScene:scene] : [[UIWindow alloc] init];
    window.frame = UIScreen.mainScreen.bounds;
    window.windowLevel = UIWindowLevelNormal + 1; // above the game, below Nyx's own panel
    window.backgroundColor = UIColor.clearColor;
    window.userInteractionEnabled = NO;
    window.rootViewController = [NyxRenderController new];
    window.hidden = NO;
}
@end

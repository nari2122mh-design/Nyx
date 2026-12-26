// Nyx panel: dark sidebar with tabs (ESP / Aim Bot / Weapon) + white content pane.
// UIKit only. Every control is bound to a global defined in RequireESP/Esp.h
// (compiled once, in RenderView.mm). This file deliberately does NOT include
// Esp.h: that header defines non-inline globals and functions, so including it
// from two translation units gives duplicate symbols at link time.
#import "Panel.h"
#include <math.h>
#include "Offsets.hpp"
#include "ManagedCall.h"

// Defined in RequireESP/Esp.h.
extern bool enableESP, ESPBox, ESPLine, ESPHealth, ESPName, ESPDistance, ESPSkeleton;
extern bool Aimbot, SilentAim, Fov;
extern float AimbotFOV, AimSpeed;
extern int AimTarget;

// ---------------------------------------------------------------- palette
static UIColor *NyxRGB(CGFloat r, CGFloat g, CGFloat b) {
    return [UIColor colorWithRed:r / 255.0 green:g / 255.0 blue:b / 255.0 alpha:1];
}
static UIColor *NyxAccent(void)      { return NyxRGB(235, 98, 80); }
static UIColor *NyxInk(void)         { return NyxRGB(28, 28, 34); }
static UIColor *NyxSidebarBG(void)   { return NyxRGB(27, 28, 34); }
static UIColor *NyxSidebarSel(void)  { return NyxRGB(44, 47, 60); }
static UIColor *NyxSidebarText(void) { return NyxRGB(125, 127, 150); }
static UIColor *NyxTrackOff(void)    { return NyxRGB(213, 215, 221); }
static UIColor *NyxSeparator(void)   { return NyxRGB(228, 229, 233); }

// ---------------------------------------------------------------- switch
@interface NyxSwitch : UIControl
@property (nonatomic) BOOL on;
@property (nonatomic, copy) void (^onChange)(BOOL on);
- (void)setOn:(BOOL)on animated:(BOOL)animated;
@end

@implementation NyxSwitch {
    UIView *_knob;
}
- (instancetype)init {
    if ((self = [super initWithFrame:CGRectMake(0, 0, 50, 28)])) {
        self.layer.cornerRadius = 8;
        _knob = [[UIView alloc] initWithFrame:CGRectMake(3, 3, 22, 22)];
        _knob.backgroundColor = UIColor.whiteColor;
        _knob.layer.cornerRadius = 6;
        _knob.layer.borderColor = NyxRGB(190, 192, 200).CGColor;
        _knob.userInteractionEnabled = NO;
        [self addSubview:_knob];
        [self addTarget:self action:@selector(tapped) forControlEvents:UIControlEventTouchUpInside];
        [self applyOn];
    }
    return self;
}
- (void)applyOn {
    self.backgroundColor = _on ? NyxAccent() : NyxTrackOff();
    CGRect f = _knob.frame;
    f.origin.x = _on ? 25 : 3;
    _knob.frame = f;
    _knob.layer.borderWidth = _on ? 0 : 1;
}
- (void)setOn:(BOOL)on { [self setOn:on animated:NO]; }
- (void)setOn:(BOOL)on animated:(BOOL)animated {
    _on = on;
    if (animated) [UIView animateWithDuration:0.15 animations:^{ [self applyOn]; }];
    else [self applyOn];
}
- (void)tapped {
    [self setOn:!_on animated:YES];
    if (self.onChange) self.onChange(_on);
}
@end

// ---------------------------------------------------------------- slider
@interface NyxSlider : UIControl
@property (nonatomic) float minValue, maxValue;
@property (nonatomic) float value;
@property (nonatomic, copy) void (^onChange)(float value);
@end

@implementation NyxSlider {
    CALayer *_track;
    CALayer *_fill;
}
- (instancetype)init {
    if ((self = [super initWithFrame:CGRectMake(0, 0, 120, 32)])) {
        _minValue = 0; _maxValue = 1; _value = 0;
        _track = [CALayer layer];
        _track.backgroundColor = NyxTrackOff().CGColor;
        _track.cornerRadius = 2.5;
        _fill = [CALayer layer];
        _fill.backgroundColor = NyxAccent().CGColor;
        _fill.cornerRadius = 2.5;
        [self.layer addSublayer:_track];
        [self.layer addSublayer:_fill];
    }
    return self;
}
- (void)layoutSubviews { [super layoutSubviews]; [self updateLayers]; }
- (void)updateLayers {
    const CGFloat h = 5, w = self.bounds.size.width, y = (self.bounds.size.height - h) / 2;
    float t = (_maxValue > _minValue) ? (_value - _minValue) / (_maxValue - _minValue) : 0.f;
    t = fminf(1.f, fmaxf(0.f, t));
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    _track.frame = CGRectMake(0, y, w, h);
    _fill.frame = CGRectMake(0, y, w * t, h);
    [CATransaction commit];
}
- (void)setValue:(float)v {
    _value = fminf(_maxValue, fmaxf(_minValue, v));
    [self updateLayers];
}
- (void)applyTouch:(UITouch *)touch {
    const CGFloat w = self.bounds.size.width;
    if (w <= 0) return;
    float t = (float)([touch locationInView:self].x / w);
    t = fminf(1.f, fmaxf(0.f, t));
    self.value = _minValue + t * (_maxValue - _minValue);
    if (self.onChange) self.onChange(_value);
}
- (BOOL)beginTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event { [self applyTouch:touch]; return YES; }
- (BOOL)continueTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event { [self applyTouch:touch]; return YES; }
@end

// ---------------------------------------------------------------- sidebar tab
@interface NyxTab : UIControl
- (instancetype)initWithTitle:(NSString *)title;
@end

@implementation NyxTab {
    UILabel *_label;
    UIView *_bar;
}
- (instancetype)initWithTitle:(NSString *)title {
    if ((self = [super initWithFrame:CGRectZero])) {
        _label = [UILabel new];
        _label.text = title;
        _label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        _label.translatesAutoresizingMaskIntoConstraints = NO;
        _bar = [UIView new];
        _bar.backgroundColor = NyxAccent();
        _bar.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_label];
        [self addSubview:_bar];
        [NSLayoutConstraint activateConstraints:@[
            [self.heightAnchor constraintEqualToConstant:44],
            [_label.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
            [_label.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [_bar.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [_bar.topAnchor constraintEqualToAnchor:self.topAnchor],
            [_bar.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [_bar.widthAnchor constraintEqualToConstant:3],
        ]];
        [self applySelected:NO];
    }
    return self;
}
- (void)applySelected:(BOOL)s {
    self.backgroundColor = s ? NyxSidebarSel() : UIColor.clearColor;
    _label.textColor = s ? UIColor.whiteColor : NyxSidebarText();
    _bar.hidden = !s;
}
- (void)setSelected:(BOOL)selected {
    [super setSelected:selected];
    [self applySelected:selected];
}
@end

// ---------------------------------------------------------------- row builders
// One settings row: title on the left, accessory on the right, hairline below.
// size: fixed accessory size; a zero component means "use intrinsic size".
static UIView *NyxRowView(NSString *title, UIView *accessory, CGSize size) {
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *label = [UILabel new];
    label.text = title;
    label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    label.textColor = NyxInk();
    label.translatesAutoresizingMaskIntoConstraints = NO;

    accessory.translatesAutoresizingMaskIntoConstraints = NO;

    UIView *sep = [UIView new];
    sep.backgroundColor = NyxSeparator();
    sep.translatesAutoresizingMaskIntoConstraints = NO;

    [row addSubview:label];
    [row addSubview:accessory];
    [row addSubview:sep];

    NSMutableArray<NSLayoutConstraint *> *c = [NSMutableArray arrayWithArray:@[
        [row.heightAnchor constraintEqualToConstant:50],
        [label.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [label.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [label.trailingAnchor constraintLessThanOrEqualToAnchor:accessory.leadingAnchor constant:-8],
        [accessory.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [accessory.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [sep.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [sep.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [sep.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
        [sep.heightAnchor constraintEqualToConstant:1],
    ]];
    if (size.width > 0)  [c addObject:[accessory.widthAnchor constraintEqualToConstant:size.width]];
    if (size.height > 0) [c addObject:[accessory.heightAnchor constraintEqualToConstant:size.height]];
    [NSLayoutConstraint activateConstraints:c];
    return row;
}

// Switch bound to a global flag; initial state is read from the flag.
static UIView *NyxToggleRow(NSString *title, bool *flag) {
    NyxSwitch *sw = [NyxSwitch new];
    [sw setOn:*flag animated:NO];
    sw.onChange = ^(BOOL on) { *flag = on; };
    return NyxRowView(title, sw, CGSizeMake(50, 28));
}

static UIView *NyxSliderRow(NSString *title, float lo, float hi, float initial, void (^onChange)(float)) {
    NyxSlider *s = [NyxSlider new];
    s.minValue = lo;
    s.maxValue = hi;
    s.value = initial;
    s.onChange = onChange;
    return NyxRowView(title, s, CGSizeMake(120, 32));
}

static UIButton *NyxAccentButton(NSString *title) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:NyxAccent() forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    return b;
}

static UIView *NyxTargetRow(void) {
    NSArray<NSString *> *names = @[@"Head", @"Neck", @"Hip"];   // AimTarget 0 / 1 / 2 in AimbotRun()
    if (AimTarget < 0 || AimTarget > 2) AimTarget = 0;
    UIButton *btn = NyxAccentButton(names[AimTarget]);
    __weak UIButton *weakBtn = btn;
    [btn addAction:[UIAction actionWithHandler:^(__kindof UIAction *action) {
        AimTarget = (AimTarget + 1) % 3;
        [weakBtn setTitle:names[AimTarget] forState:UIControlStateNormal];
    }] forControlEvents:UIControlEventTouchUpInside];
    return NyxRowView(@"Target", btn, CGSizeMake(0, 36));
}

// One-shot action, same call the previous panel used.
static BOOL NyxFastWeaponSwap(void) {
    void *player = OB56::call<void *>(Offsets::GetLocalPlayer);
    if (!player) {
        NSLog(@"[Nyx] no local player yet (not in a match, or build mismatch)");
        return NO;
    }
    OB56::call<void>(Offsets::ResetSwapWeaponTime, player);
    return YES;
}

static UIView *NyxSwapRow(void) {
    UIButton *btn = NyxAccentButton(@"Swap");
    __weak UIButton *weakBtn = btn;
    [btn addAction:[UIAction actionWithHandler:^(__kindof UIAction *action) {
        BOOL ok = NyxFastWeaponSwap();
        [weakBtn setTitle:(ok ? @"Done" : @"No match") forState:UIControlStateNormal];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.9 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [weakBtn setTitle:@"Swap" forState:UIControlStateNormal];
        });
    }] forControlEvents:UIControlEventTouchUpInside];
    return NyxRowView(@"Fast Weapon Swap", btn, CGSizeMake(0, 36));
}

static UIScrollView *NyxPage(NSArray<UIView *> *rows) {
    UIScrollView *sv = [UIScrollView new];
    sv.translatesAutoresizingMaskIntoConstraints = NO;
    sv.showsVerticalScrollIndicator = NO;
    sv.delaysContentTouches = NO;
    UIStackView *st = [[UIStackView alloc] initWithArrangedSubviews:rows];
    st.axis = UILayoutConstraintAxisVertical;
    st.translatesAutoresizingMaskIntoConstraints = NO;
    [sv addSubview:st];
    [NSLayoutConstraint activateConstraints:@[
        [st.topAnchor constraintEqualToAnchor:sv.contentLayoutGuide.topAnchor],
        [st.bottomAnchor constraintEqualToAnchor:sv.contentLayoutGuide.bottomAnchor],
        [st.leadingAnchor constraintEqualToAnchor:sv.contentLayoutGuide.leadingAnchor],
        [st.trailingAnchor constraintEqualToAnchor:sv.contentLayoutGuide.trailingAnchor],
        [st.widthAnchor constraintEqualToAnchor:sv.frameLayoutGuide.widthAnchor],
    ]];
    return sv;
}

static void NyxSetVisible(BOOL show);

// ---------------------------------------------------------------- controller
@interface NyxPanelVC : UIViewController
@end

@implementation NyxPanelVC {
    NSArray<NyxTab *> *_tabs;
    NSArray<UIScrollView *> *_pages;
    NSArray<NSString *> *_titles;
    UILabel *_title;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations { return UIInterfaceOrientationMaskAll; }

- (void)viewDidLoad {
    [super viewDidLoad];
    UIView *root = self.view;
    root.backgroundColor = UIColor.clearColor;

    // Dim backdrop; tapping outside the card closes the panel.
    UIView *backdrop = [UIView new];
    backdrop.backgroundColor = [UIColor colorWithWhite:0 alpha:0.35];
    backdrop.translatesAutoresizingMaskIntoConstraints = NO;
    [root addSubview:backdrop];
    [NSLayoutConstraint activateConstraints:@[
        [backdrop.topAnchor constraintEqualToAnchor:root.topAnchor],
        [backdrop.bottomAnchor constraintEqualToAnchor:root.bottomAnchor],
        [backdrop.leadingAnchor constraintEqualToAnchor:root.leadingAnchor],
        [backdrop.trailingAnchor constraintEqualToAnchor:root.trailingAnchor],
    ]];
    [backdrop addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissPanel)]];

    UIView *card = [UIView new];
    card.backgroundColor = UIColor.whiteColor;
    card.layer.cornerRadius = 18;
    card.clipsToBounds = YES;
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [root addSubview:card];

    NSLayoutConstraint *prefW = [card.widthAnchor constraintEqualToConstant:470];
    NSLayoutConstraint *prefH = [card.heightAnchor constraintEqualToConstant:320];
    prefW.priority = UILayoutPriorityDefaultHigh;
    prefH.priority = UILayoutPriorityDefaultHigh;
    [NSLayoutConstraint activateConstraints:@[
        [card.centerXAnchor constraintEqualToAnchor:root.centerXAnchor],
        [card.centerYAnchor constraintEqualToAnchor:root.centerYAnchor],
        prefW, prefH,
        [card.widthAnchor constraintLessThanOrEqualToAnchor:root.widthAnchor constant:-24],
        [card.heightAnchor constraintLessThanOrEqualToAnchor:root.heightAnchor constant:-24],
    ]];

    UIView *sidebar = [UIView new];
    sidebar.backgroundColor = NyxSidebarBG();
    sidebar.translatesAutoresizingMaskIntoConstraints = NO;
    UIView *content = [UIView new];
    content.backgroundColor = UIColor.whiteColor;
    content.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:content];
    [card addSubview:sidebar];
    [NSLayoutConstraint activateConstraints:@[
        [sidebar.topAnchor constraintEqualToAnchor:card.topAnchor],
        [sidebar.bottomAnchor constraintEqualToAnchor:card.bottomAnchor],
        [sidebar.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
        [sidebar.widthAnchor constraintEqualToConstant:120],
        [content.topAnchor constraintEqualToAnchor:card.topAnchor],
        [content.bottomAnchor constraintEqualToAnchor:card.bottomAnchor],
        [content.trailingAnchor constraintEqualToAnchor:card.trailingAnchor],
        [content.leadingAnchor constraintEqualToAnchor:sidebar.trailingAnchor],
    ]];

    // Tabs.
    _titles = @[@"ESP", @"Aim Bot", @"Weapon"];
    NSMutableArray<NyxTab *> *tabs = [NSMutableArray array];
    for (NSUInteger i = 0; i < _titles.count; ++i) {
        NyxTab *t = [[NyxTab alloc] initWithTitle:_titles[i]];
        t.tag = (NSInteger)i;
        [t addTarget:self action:@selector(tabTapped:) forControlEvents:UIControlEventTouchUpInside];
        [tabs addObject:t];
    }
    _tabs = tabs;
    UIStackView *tabStack = [[UIStackView alloc] initWithArrangedSubviews:tabs];
    tabStack.axis = UILayoutConstraintAxisVertical;
    tabStack.translatesAutoresizingMaskIntoConstraints = NO;
    [sidebar addSubview:tabStack];
    [NSLayoutConstraint activateConstraints:@[
        [tabStack.topAnchor constraintEqualToAnchor:sidebar.topAnchor constant:24],
        [tabStack.leadingAnchor constraintEqualToAnchor:sidebar.leadingAnchor],
        [tabStack.trailingAnchor constraintEqualToAnchor:sidebar.trailingAnchor],
    ]];

    // Title + page host.
    _title = [UILabel new];
    _title.font = [UIFont systemFontOfSize:24 weight:UIFontWeightBold];
    _title.textColor = NyxInk();
    _title.translatesAutoresizingMaskIntoConstraints = NO;
    [content addSubview:_title];

    UIView *host = [UIView new];
    host.translatesAutoresizingMaskIntoConstraints = NO;
    [content addSubview:host];
    [NSLayoutConstraint activateConstraints:@[
        [_title.topAnchor constraintEqualToAnchor:content.topAnchor constant:16],
        [_title.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:20],
        [_title.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-20],
        [host.topAnchor constraintEqualToAnchor:_title.bottomAnchor constant:6],
        [host.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:20],
        [host.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-20],
        [host.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-8],
    ]];

    NSArray<UIScrollView *> *pages = @[ [self espPage], [self aimPage], [self weaponPage] ];
    _pages = pages;
    for (UIScrollView *p in pages) {
        [host addSubview:p];
        [NSLayoutConstraint activateConstraints:@[
            [p.topAnchor constraintEqualToAnchor:host.topAnchor],
            [p.bottomAnchor constraintEqualToAnchor:host.bottomAnchor],
            [p.leadingAnchor constraintEqualToAnchor:host.leadingAnchor],
            [p.trailingAnchor constraintEqualToAnchor:host.trailingAnchor],
        ]];
    }
    [self selectTab:0];
}

- (UIScrollView *)espPage {
    return NyxPage(@[
        NyxToggleRow(@"ESP", &enableESP),            // master switch: DrawEsp() runs only when set
        NyxToggleRow(@"Box", &ESPBox),
        NyxToggleRow(@"Line", &ESPLine),
        NyxToggleRow(@"Health", &ESPHealth),
        NyxToggleRow(@"Name", &ESPName),
        NyxToggleRow(@"Distance", &ESPDistance),
        NyxToggleRow(@"Skeleton", &ESPSkeleton),
    ]);
}

- (UIScrollView *)aimPage {
    return NyxPage(@[
        NyxToggleRow(@"Aim Bot", &Aimbot),
        NyxToggleRow(@"Silent Aim", &SilentAim),     // only acts while Aim Bot is also on
        NyxToggleRow(@"FOV Circle", &Fov),
        NyxSliderRow(@"FOV Size", 20.f, 300.f, AimbotFOV, ^(float v) { AimbotFOV = v; }),
        // Smoothing is the inverse of AimSpeed (1.0 = snap instantly, small = slow follow).
        NyxSliderRow(@"Smoothing", 0.f, 0.95f, 1.f - AimSpeed, ^(float s) { AimSpeed = fmaxf(0.05f, 1.f - s); }),
        NyxTargetRow(),
    ]);
}

- (UIScrollView *)weaponPage {
    return NyxPage(@[ NyxSwapRow() ]);
}

- (void)selectTab:(NSInteger)index {
    for (NSInteger k = 0; k < (NSInteger)_tabs.count; ++k) {
        _tabs[k].selected = (k == index);
        _pages[k].hidden = (k != index);
    }
    _title.text = _titles[index];
}

- (void)tabTapped:(NyxTab *)tab { [self selectTab:tab.tag]; }
- (void)dismissPanel { NyxSetVisible(NO); }
@end

// ---------------------------------------------------------------- window
static UIWindow *gNyxWindow;
static __weak UIWindow *gPrevKeyWindow;

static void NyxSetVisible(BOOL show) {
    if (!gNyxWindow) return;
    if (show) {
        UIWindow *key = UIApplication.sharedApplication.keyWindow;
        if (key && key != gNyxWindow) gPrevKeyWindow = key;
        gNyxWindow.hidden = NO;
        [gNyxWindow makeKeyAndVisible];
    } else {
        gNyxWindow.hidden = YES;
        [gPrevKeyWindow makeKeyWindow];
    }
}

@implementation NyxPanel
+ (void)preload {
    if (gNyxWindow) return;

    // Starting values for the sliders / sub-toggles (the same ones the previous panel applied).
    // Aim values are uncalibrated.
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        ESPBox = true; ESPLine = true; ESPHealth = true; ESPName = true;
        AimbotFOV = 60.0f; AimSpeed = 0.35f; AimTarget = 0;
    });

    UIWindowScene *scene = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes)
        if ([s isKindOfClass:UIWindowScene.class]) { scene = (UIWindowScene *)s; break; }
    gNyxWindow = scene ? [[UIWindow alloc] initWithWindowScene:scene] : [[UIWindow alloc] init];
    gNyxWindow.windowLevel = UIWindowLevelAlert + 1;
    gNyxWindow.backgroundColor = UIColor.clearColor;
    gNyxWindow.rootViewController = [NyxPanelVC new];
    gNyxWindow.hidden = YES;
}

+ (void)toggle {
    if (!gNyxWindow) [self preload];
    NyxSetVisible(gNyxWindow.hidden);
}
@end

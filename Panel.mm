// OUTLAWS panel, design C: light card, brand bar, segmented tab control on
// top, white section cards with hairline-separated rows. UIKit only. Every
// control is bound to a global defined in RequireESP/Esp.h or
// RequireESP/Movement.h (both compiled once, in RenderView.mm). This file
// deliberately does NOT include those headers: they define non-inline
// globals/functions, so including them from a second translation unit gives
// duplicate symbols at link time.
#import "Panel.h"
#include <math.h>
#include "Offsets.hpp"
#include "ManagedCall.h"
#include "RequireESP/Vector3.h"

// Defined in RequireESP/Esp.h.
extern bool enableESP, ESPBox, ESPLine, ESPHealth, ESPName, ESPDistance, ESPSkeleton;
extern bool Aimbot, SilentAim, Fov, WallHack;
extern float AimbotFOV, AimSpeed;
extern int AimTarget;
// Defined in RequireESP/Movement.h ("Music" tab).
extern bool SpeedHack, BackJumpEnabled, FlyMode;
extern float SpeedMultiplier, FlySpeed;
extern int FlyDirection;
void SetTeleportMark(void);
bool GoToTeleportMark(void);

// ---------------------------------------------------------------- palette
static UIColor *NyxRGB(CGFloat r, CGFloat g, CGFloat b, CGFloat a) {
    return [UIColor colorWithRed:r / 255.0 green:g / 255.0 blue:b / 255.0 alpha:a];
}
static UIColor *NyxAccent(void)       { return NyxRGB(47, 107, 255, 1.0); }
static UIColor *NyxAccentDim(void)    { return NyxRGB(47, 107, 255, 0.10); }
static UIColor *NyxCardBG(void)       { return NyxRGB(246, 247, 251, 1.0); }
static UIColor *NyxSectionBG(void)    { return NyxRGB(255, 255, 255, 1.0); }
static UIColor *NyxSegmentBG(void)    { return NyxRGB(233, 236, 243, 1.0); }
static UIColor *NyxTextPrimary(void)  { return NyxRGB(20, 23, 31, 1.0); }
static UIColor *NyxTextSecondary(void){ return NyxRGB(107, 114, 128, 1.0); }
static UIColor *NyxTrackOff(void)     { return NyxRGB(213, 217, 226, 1.0); }
static UIColor *NyxHairline(void)     { return NyxRGB(229, 231, 235, 1.0); }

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
    if ((self = [super initWithFrame:CGRectMake(0, 0, 40, 24)])) {
        self.layer.cornerRadius = 12;
        _knob = [[UIView alloc] initWithFrame:CGRectMake(3, 3, 18, 18)];
        _knob.backgroundColor = UIColor.whiteColor;
        _knob.layer.cornerRadius = 9;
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
    f.origin.x = _on ? 19 : 3;
    _knob.frame = f;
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
    CALayer *_knob;
}
- (instancetype)init {
    if ((self = [super initWithFrame:CGRectMake(0, 0, 120, 28)])) {
        _minValue = 0; _maxValue = 1; _value = 0;
        _track = [CALayer layer];
        _track.backgroundColor = NyxTrackOff().CGColor;
        _track.cornerRadius = 2;
        _fill = [CALayer layer];
        _fill.backgroundColor = NyxAccent().CGColor;
        _fill.cornerRadius = 2;
        _knob = [CALayer layer];
        _knob.backgroundColor = UIColor.whiteColor.CGColor;
        _knob.cornerRadius = 7;
        _knob.borderWidth = 2;
        _knob.borderColor = NyxAccent().CGColor;
        [self.layer addSublayer:_track];
        [self.layer addSublayer:_fill];
        [self.layer addSublayer:_knob];
    }
    return self;
}
- (void)layoutSubviews { [super layoutSubviews]; [self updateLayers]; }
- (void)updateLayers {
    const CGFloat h = 4, w = self.bounds.size.width, y = (self.bounds.size.height - h) / 2;
    float t = (_maxValue > _minValue) ? (_value - _minValue) / (_maxValue - _minValue) : 0.f;
    t = fminf(1.f, fmaxf(0.f, t));
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    _track.frame = CGRectMake(0, y, w, h);
    _fill.frame = CGRectMake(0, y, w * t, h);
    _knob.frame = CGRectMake(w * t - 7, y + h / 2 - 7, 14, 14);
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

// ---------------------------------------------------------------- segmented tab
@interface NyxTab : UIControl
- (instancetype)initWithTitle:(NSString *)title;
@end

@implementation NyxTab {
    UILabel *_label;
    UIView *_bg;
}
- (instancetype)initWithTitle:(NSString *)title {
    if ((self = [super initWithFrame:CGRectZero])) {
        _bg = [UIView new];
        _bg.layer.cornerRadius = 9;
        _bg.userInteractionEnabled = NO;
        _bg.translatesAutoresizingMaskIntoConstraints = NO;
        _label = [UILabel new];
        _label.text = title;
        _label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
        _label.textAlignment = NSTextAlignmentCenter;
        _label.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_bg];
        [self addSubview:_label];
        [NSLayoutConstraint activateConstraints:@[
            [self.heightAnchor constraintEqualToConstant:32],
            [_bg.topAnchor constraintEqualToAnchor:self.topAnchor],
            [_bg.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [_bg.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [_bg.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [_label.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
            [_label.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        ]];
        [self applySelected:NO];
    }
    return self;
}
- (void)applySelected:(BOOL)sel {
    _bg.backgroundColor = sel ? NyxSectionBG() : UIColor.clearColor;
    _label.textColor = sel ? NyxAccent() : NyxTextSecondary();
}
- (void)setSelected:(BOOL)selected {
    [super setSelected:selected];
    [self applySelected:selected];
}
@end

// ---------------------------------------------------------------- row builders
// One item row inside a section card: title + subtitle on the left,
// trailing accessory on the right. No leading icon; the card draws the
// hairline between rows (see NyxSectionCard).
static UIView *NyxItemRow(NSString *title, NSString *subtitle, UIView *accessory, CGSize accessorySize) {
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *titleLbl = [UILabel new];
    titleLbl.text = title;
    titleLbl.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    titleLbl.textColor = NyxTextPrimary();
    titleLbl.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *subLbl = [UILabel new];
    subLbl.text = subtitle;
    subLbl.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightRegular];
    subLbl.textColor = NyxTextSecondary();
    subLbl.numberOfLines = 1;
    subLbl.translatesAutoresizingMaskIntoConstraints = NO;

    UIStackView *textStack = [[UIStackView alloc] initWithArrangedSubviews:@[titleLbl, subLbl]];
    textStack.axis = UILayoutConstraintAxisVertical;
    textStack.spacing = 2;
    textStack.translatesAutoresizingMaskIntoConstraints = NO;

    accessory.translatesAutoresizingMaskIntoConstraints = NO;

    [row addSubview:textStack];
    [row addSubview:accessory];

    NSMutableArray<NSLayoutConstraint *> *c = [NSMutableArray arrayWithArray:@[
        [row.heightAnchor constraintGreaterThanOrEqualToConstant:40],
        [textStack.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [textStack.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [textStack.trailingAnchor constraintLessThanOrEqualToAnchor:accessory.leadingAnchor constant:-12],
        [accessory.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [accessory.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
    ]];
    if (accessorySize.width > 0)  [c addObject:[accessory.widthAnchor constraintEqualToConstant:accessorySize.width]];
    if (accessorySize.height > 0) [c addObject:[accessory.heightAnchor constraintEqualToConstant:accessorySize.height]];
    [NSLayoutConstraint activateConstraints:c];
    return row;
}

static UIView *NyxToggleRow(NSString *title, NSString *subtitle, bool *flag) {
    NyxSwitch *sw = [NyxSwitch new];
    [sw setOn:*flag animated:NO];
    sw.onChange = ^(BOOL on) { *flag = on; };
    return NyxItemRow(title, subtitle, sw, CGSizeMake(40, 24));
}

// Slider item: the icon/title/subtitle/value-badge line from NyxItemRow, plus
// a full-width slider track underneath (two stacked rows in one view).
static UIView *NyxSliderRow(NSString *title, NSString *subtitle, float lo, float hi, float initial,
                             NSString *(^format)(float), void (^onChange)(float)) {
    UILabel *valueLbl = [UILabel new];
    valueLbl.font = [UIFont monospacedDigitSystemFontOfSize:11.5 weight:UIFontWeightBold];
    valueLbl.textColor = NyxAccent();
    valueLbl.textAlignment = NSTextAlignmentCenter;
    valueLbl.text = format(initial);
    valueLbl.backgroundColor = NyxAccentDim();
    valueLbl.layer.cornerRadius = 5;
    valueLbl.clipsToBounds = YES;

    UIView *badgeWrap = [UIView new];
    badgeWrap.translatesAutoresizingMaskIntoConstraints = NO;
    [badgeWrap addSubview:valueLbl];
    valueLbl.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [valueLbl.topAnchor constraintEqualToAnchor:badgeWrap.topAnchor],
        [valueLbl.bottomAnchor constraintEqualToAnchor:badgeWrap.bottomAnchor],
        [valueLbl.leadingAnchor constraintEqualToAnchor:badgeWrap.leadingAnchor],
        [valueLbl.trailingAnchor constraintEqualToAnchor:badgeWrap.trailingAnchor],
        [badgeWrap.widthAnchor constraintGreaterThanOrEqualToConstant:46],
        [badgeWrap.heightAnchor constraintEqualToConstant:22],
    ]];

    UIView *top = NyxItemRow(title, subtitle, badgeWrap, CGSizeMake(0, 22));

    NyxSlider *slider = [NyxSlider new];
    slider.minValue = lo; slider.maxValue = hi; slider.value = initial;
    slider.translatesAutoresizingMaskIntoConstraints = NO;
    slider.onChange = ^(float v) {
        onChange(v);
        valueLbl.text = format(v);
    };

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[top, slider]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 10;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[[slider.heightAnchor constraintEqualToConstant:18]]];
    return stack;
}

// Pill button accessory (e.g. "Set", "Go", "Swap"); label is set with
// setTitle:forState: (not UIButtonConfiguration, which needs iOS 15 - this
// project's Makefile targets iOS 14) so its text can be changed later the
// same way.
static UIButton *NyxPillButton(NSString *title) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold];
    b.backgroundColor = NyxAccent();
    b.layer.cornerRadius = 10;
    b.contentEdgeInsets = UIEdgeInsetsMake(6, 16, 6, 16);
    return b;
}

static UIView *NyxButtonRow(NSString *title, NSString *subtitle, UIView *accessory) {
    return NyxItemRow(title, subtitle, accessory, CGSizeMake(0, 30));
}

// Press-and-hold button: sets *out to `value` while held, back to 0 on release.
static UIButton *NyxHoldButton(NSString *title, int *out, int value) {
    UIButton *b = NyxPillButton(title);
    [b addAction:[UIAction actionWithHandler:^(__kindof UIAction *a) { *out = value; }] forControlEvents:UIControlEventTouchDown];
    UIActionHandler release = ^(__kindof UIAction *a) { if (*out == value) *out = 0; };
    [b addAction:[UIAction actionWithHandler:release] forControlEvents:UIControlEventTouchUpInside];
    [b addAction:[UIAction actionWithHandler:release] forControlEvents:UIControlEventTouchUpOutside];
    [b addAction:[UIAction actionWithHandler:release] forControlEvents:UIControlEventTouchCancel];
    return b;
}

// A card: letter-spaced caption, then rows separated by hairlines.
static UIView *NyxSectionCard(NSString *header, NSArray<UIView *> *rows) {
    UIView *card = [UIView new];
    card.backgroundColor = NyxSectionBG();
    card.layer.cornerRadius = 12;
    card.layer.borderWidth = 1;
    card.layer.borderColor = NyxHairline().CGColor;
    card.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *label = [UILabel new];
    label.attributedText = [[NSAttributedString alloc] initWithString:header attributes:@{
        NSFontAttributeName: [UIFont systemFontOfSize:10.5 weight:UIFontWeightBold],
        NSForegroundColorAttributeName: NyxAccent(),
        NSKernAttributeName: @1.4,
    }];
    label.translatesAutoresizingMaskIntoConstraints = NO;

    UIStackView *rowStack = [UIStackView new];
    rowStack.axis = UILayoutConstraintAxisVertical;
    rowStack.spacing = 0;
    rowStack.translatesAutoresizingMaskIntoConstraints = NO;
    for (NSUInteger i = 0; i < rows.count; ++i) {
        UIView *wrap = [UIView new];
        wrap.translatesAutoresizingMaskIntoConstraints = NO;
        UIView *r = rows[i];
        [wrap addSubview:r];
        [NSLayoutConstraint activateConstraints:@[
            [r.topAnchor constraintEqualToAnchor:wrap.topAnchor constant:8],
            [r.bottomAnchor constraintEqualToAnchor:wrap.bottomAnchor constant:-8],
            [r.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor],
            [r.trailingAnchor constraintEqualToAnchor:wrap.trailingAnchor],
        ]];
        if (i + 1 < rows.count) {
            UIView *line = [UIView new];
            line.backgroundColor = NyxHairline();
            line.translatesAutoresizingMaskIntoConstraints = NO;
            [wrap addSubview:line];
            [NSLayoutConstraint activateConstraints:@[
                [line.heightAnchor constraintEqualToConstant:1],
                [line.bottomAnchor constraintEqualToAnchor:wrap.bottomAnchor],
                [line.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor],
                [line.trailingAnchor constraintEqualToAnchor:wrap.trailingAnchor],
            ]];
        }
        [rowStack addArrangedSubview:wrap];
    }

    UIStackView *outer = [[UIStackView alloc] initWithArrangedSubviews:@[label, rowStack]];
    outer.axis = UILayoutConstraintAxisVertical;
    outer.spacing = 6;
    outer.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:outer];
    [NSLayoutConstraint activateConstraints:@[
        [outer.topAnchor constraintEqualToAnchor:card.topAnchor constant:14],
        [outer.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-6],
        [outer.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [outer.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
    ]];
    return card;
}

static UIScrollView *NyxPage(NSArray<UIView *> *cards) {
    UIScrollView *sv = [UIScrollView new];
    sv.translatesAutoresizingMaskIntoConstraints = NO;
    sv.showsVerticalScrollIndicator = NO;
    sv.delaysContentTouches = NO;
    UIStackView *st = [[UIStackView alloc] initWithArrangedSubviews:cards];
    st.axis = UILayoutConstraintAxisVertical;
    st.spacing = 12;
    st.translatesAutoresizingMaskIntoConstraints = NO;
    [sv addSubview:st];
    [NSLayoutConstraint activateConstraints:@[
        [st.topAnchor constraintEqualToAnchor:sv.contentLayoutGuide.topAnchor],
        [st.bottomAnchor constraintEqualToAnchor:sv.contentLayoutGuide.bottomAnchor constant:-4],
        [st.leadingAnchor constraintEqualToAnchor:sv.contentLayoutGuide.leadingAnchor],
        [st.trailingAnchor constraintEqualToAnchor:sv.contentLayoutGuide.trailingAnchor],
        [st.widthAnchor constraintEqualToAnchor:sv.frameLayoutGuide.widthAnchor],
    ]];
    return sv;
}

// ---------------------------------------------------------------- page content
static UIScrollView *NyxVisualsPage(void) {
    return NyxPage(@[
        NyxSectionCard(@"VISUALS", @[
            NyxToggleRow(@"ESP", @"Master switch for all ESP drawing", &enableESP),
            NyxToggleRow(@"Box", @"Full outline box around enemies", &ESPBox),
            NyxToggleRow(@"Line", @"Line from top of screen to target", &ESPLine),
            NyxToggleRow(@"Health", @"Vertical health bar on the box", &ESPHealth),
            NyxToggleRow(@"Name", @"Player name under the box", &ESPName),
            NyxToggleRow(@"Distance", @"Distance in meters next to the box", &ESPDistance),
            NyxToggleRow(@"Skeleton", @"Bone lines over the enemy model", &ESPSkeleton),
        ]),
    ]);
}

static UIScrollView *NyxAimbotPage(void) {
    NSArray<NSString *> *names = @[@"Head", @"Neck", @"Hip"]; // AimTarget 0 / 1 / 2 in AimbotRun()
    if (AimTarget < 0 || AimTarget > 2) AimTarget = 0;
    UIButton *targetBtn = NyxPillButton(names[AimTarget]);
    __weak UIButton *weakTarget = targetBtn;
    [targetBtn addAction:[UIAction actionWithHandler:^(__kindof UIAction *a) {
        AimTarget = (AimTarget + 1) % 3;
        [weakTarget setTitle:names[AimTarget] forState:UIControlStateNormal];
    }] forControlEvents:UIControlEventTouchUpInside];

    return NyxPage(@[
        NyxSectionCard(@"AIM BOT", @[
            NyxToggleRow(@"Aim Bot", @"Snap or smooth-follow the closest enemy", &Aimbot),
            NyxToggleRow(@"Silent Aim", @"Aim applied server-side without turning the camera", &SilentAim),
            NyxButtonRow(@"Target Point", @"Where on the enemy to aim", targetBtn),
        ]),
        NyxSectionCard(@"FOV", @[
            NyxToggleRow(@"FOV Circle", @"Draw the aim bot's field of view", &Fov),
            NyxSliderRow(@"FOV Size", @"Radius in screen pixels", 20.f, 300.f, AimbotFOV,
                ^NSString*(float v){ return [NSString stringWithFormat:@"%.0f px", v]; },
                ^(float v){ AimbotFOV = v; }),
            // Smoothing is the inverse of AimSpeed (1.0 = snap instantly, small = slow follow).
            NyxSliderRow(@"Smoothing", @"Higher is slower, more human-like aim", 0.f, 0.95f, 1.f - AimSpeed,
                ^NSString*(float v){ return [NSString stringWithFormat:@"%.0f%%", v * 100.f]; },
                ^(float s){ AimSpeed = fmaxf(0.05f, 1.f - s); }),
        ]),
    ]);
}

// "Music" is the disguised label for the Movement/utility tab (Speed, Back
// Jump, Fly, Teleport Mark, Wall Hack) - see RequireESP/Movement.h.
static UIScrollView *NyxMusicPage(void) {
    UIButton *setBtn = NyxPillButton(@"Set");
    [setBtn addAction:[UIAction actionWithHandler:^(__kindof UIAction *a) { SetTeleportMark(); }] forControlEvents:UIControlEventTouchUpInside];

    UIButton *goBtn = NyxPillButton(@"Go");
    __weak UIButton *weakGo = goBtn;
    [goBtn addAction:[UIAction actionWithHandler:^(__kindof UIAction *a) {
        BOOL ok = GoToTeleportMark();
        [weakGo setTitle:(ok ? @"Done" : @"No mark") forState:UIControlStateNormal];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.9 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [weakGo setTitle:@"Go" forState:UIControlStateNormal];
        });
    }] forControlEvents:UIControlEventTouchUpInside];

    UIButton *upBtn = NyxHoldButton(@"Up", &FlyDirection, 1);
    UIButton *downBtn = NyxHoldButton(@"Down", &FlyDirection, -1);
    UIStackView *flyButtons = [[UIStackView alloc] initWithArrangedSubviews:@[upBtn, downBtn]];
    flyButtons.axis = UILayoutConstraintAxisHorizontal;
    flyButtons.spacing = 8;
    flyButtons.distribution = UIStackViewDistributionFillEqually;

    return NyxPage(@[
        NyxSectionCard(@"MOVEMENT", @[
            NyxToggleRow(@"Speed", @"Increase your movement speed", &SpeedHack),
            NyxSliderRow(@"Multiplier", @"Applied to your speed while active", 1.0f, 3.0f, SpeedMultiplier,
                ^NSString*(float v){ return [NSString stringWithFormat:@"%.1fx", v]; },
                ^(float v){ SpeedMultiplier = v; }),
            NyxToggleRow(@"Back Jump", @"Hop backward while grounded (unverified, see README)", &BackJumpEnabled),
        ]),
        NyxSectionCard(@"FLY", @[
            NyxToggleRow(@"Fly", @"Free vertical movement with the buttons below", &FlyMode),
            NyxSliderRow(@"Fly Speed", @"Vertical meters per second", 1.0f, 15.0f, FlySpeed,
                ^NSString*(float v){ return [NSString stringWithFormat:@"%.1f m/s", v]; },
                ^(float v){ FlySpeed = v; }),
            NyxButtonRow(@"Hold to Fly", @"Press and hold while Fly is on", flyButtons),
        ]),
        NyxSectionCard(@"TELEPORT MARK", @[
            NyxButtonRow(@"Set Mark", @"Save your current position", setBtn),
            NyxButtonRow(@"Go to Mark", @"Teleport back to the saved position", goBtn),
        ]),
        NyxSectionCard(@"WORLD", @[
            NyxToggleRow(@"Wall Hack", @"Keep drawing ESP through walls", &WallHack),
        ]),
    ]);
}

static void NyxSetVisible(BOOL show);

// ---------------------------------------------------------------- controller
@interface NyxPanelVC : UIViewController
@end

@implementation NyxPanelVC {
    NSArray<NyxTab *> *_tabs;
    NSArray<UIScrollView *> *_pages;
    NSArray<NSString *> *_titles;
    NSArray<NSString *> *_subtitles;
    UILabel *_title;
    UILabel *_subtitle;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations { return UIInterfaceOrientationMaskAll; }

- (void)viewDidLoad {
    [super viewDidLoad];
    UIView *root = self.view;
    root.backgroundColor = UIColor.clearColor;

    // Dim backdrop; tapping outside the card closes the panel.
    UIView *backdrop = [UIView new];
    backdrop.backgroundColor = [UIColor colorWithWhite:0 alpha:0.45];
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
    card.backgroundColor = NyxCardBG();
    card.layer.cornerRadius = 18;
    card.layer.borderWidth = 1;
    card.layer.borderColor = NyxHairline().CGColor;
    card.layer.shadowColor = UIColor.blackColor.CGColor;
    card.layer.shadowOpacity = 0.28;
    card.layer.shadowRadius = 28;
    card.layer.shadowOffset = CGSizeMake(0, 10);
    card.clipsToBounds = NO;
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [root addSubview:card];

    UIView *clip = [UIView new]; // everything that must respect the rounded corners
    clip.backgroundColor = UIColor.clearColor;
    clip.layer.cornerRadius = 18;
    clip.clipsToBounds = YES;
    clip.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:clip];
    [NSLayoutConstraint activateConstraints:@[
        [clip.topAnchor constraintEqualToAnchor:card.topAnchor],
        [clip.bottomAnchor constraintEqualToAnchor:card.bottomAnchor],
        [clip.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
        [clip.trailingAnchor constraintEqualToAnchor:card.trailingAnchor],
    ]];

    NSLayoutConstraint *prefW = [card.widthAnchor constraintEqualToConstant:560];
    NSLayoutConstraint *prefH = [card.heightAnchor constraintEqualToConstant:440];
    prefW.priority = UILayoutPriorityDefaultHigh;
    prefH.priority = UILayoutPriorityDefaultHigh;
    [NSLayoutConstraint activateConstraints:@[
        [card.centerXAnchor constraintEqualToAnchor:root.centerXAnchor],
        [card.centerYAnchor constraintEqualToAnchor:root.centerYAnchor],
        prefW, prefH,
        [card.widthAnchor constraintLessThanOrEqualToAnchor:root.widthAnchor constant:-24],
        [card.heightAnchor constraintLessThanOrEqualToAnchor:root.heightAnchor constant:-24],
    ]];

    // --- brand bar: name + subtitle on the left, minimize/close on the right
    UILabel *brandName = [UILabel new];
    brandName.text = @"Outlaws";
    brandName.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
    brandName.textColor = NyxTextPrimary();
    UILabel *brandSub = [UILabel new];
    brandSub.text = @"Pro panel  \u00B7  OB56";
    brandSub.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightMedium];
    brandSub.textColor = NyxTextSecondary();
    UIStackView *brandText = [[UIStackView alloc] initWithArrangedSubviews:@[brandName, brandSub]];
    brandText.axis = UILayoutConstraintAxisVertical;
    brandText.spacing = 1;
    brandText.translatesAutoresizingMaskIntoConstraints = NO;
    [clip addSubview:brandText];

    // Minimize + close both just hide the panel (there is no separate
    // "minimized" state to show instead).
    UIButton *minimizeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [minimizeBtn setImage:[UIImage systemImageNamed:@"minus"] forState:UIControlStateNormal];
    [minimizeBtn addTarget:self action:@selector(dismissPanel) forControlEvents:UIControlEventTouchUpInside];
    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [closeBtn setImage:[UIImage systemImageNamed:@"xmark"] forState:UIControlStateNormal];
    [closeBtn addTarget:self action:@selector(dismissPanel) forControlEvents:UIControlEventTouchUpInside];
    for (UIButton *b in @[minimizeBtn, closeBtn]) {
        b.tintColor = NyxTextSecondary();
        b.backgroundColor = NyxSegmentBG();
        b.layer.cornerRadius = 9;
        b.translatesAutoresizingMaskIntoConstraints = NO;
        [clip addSubview:b];
        [NSLayoutConstraint activateConstraints:@[
            [b.widthAnchor constraintEqualToConstant:30],
            [b.heightAnchor constraintEqualToConstant:30],
            [b.centerYAnchor constraintEqualToAnchor:brandText.centerYAnchor],
        ]];
    }
    [NSLayoutConstraint activateConstraints:@[
        [brandText.topAnchor constraintEqualToAnchor:clip.topAnchor constant:16],
        [brandText.leadingAnchor constraintEqualToAnchor:clip.leadingAnchor constant:18],
        [closeBtn.trailingAnchor constraintEqualToAnchor:clip.trailingAnchor constant:-16],
        [minimizeBtn.trailingAnchor constraintEqualToAnchor:closeBtn.leadingAnchor constant:-8],
    ]];

    // --- segmented tab control ------------------------------------------
    _titles = @[@"Visuals", @"Aimbot", @"Music"];
    _subtitles = @[@"ESP and rendering", @"Aim assistance", @"Movement and utilities"];
    NSMutableArray<NyxTab *> *tabs = [NSMutableArray array];
    for (NSUInteger i = 0; i < _titles.count; ++i) {
        NyxTab *t = [[NyxTab alloc] initWithTitle:_titles[i]];
        t.tag = (NSInteger)i;
        [t addTarget:self action:@selector(tabTapped:) forControlEvents:UIControlEventTouchUpInside];
        [tabs addObject:t];
    }
    _tabs = tabs;
    UIStackView *tabStack = [[UIStackView alloc] initWithArrangedSubviews:tabs];
    tabStack.axis = UILayoutConstraintAxisHorizontal;
    tabStack.distribution = UIStackViewDistributionFillEqually;
    tabStack.spacing = 2;
    tabStack.translatesAutoresizingMaskIntoConstraints = NO;
    UIView *segment = [UIView new];
    segment.backgroundColor = NyxSegmentBG();
    segment.layer.cornerRadius = 12;
    segment.translatesAutoresizingMaskIntoConstraints = NO;
    [segment addSubview:tabStack];
    [clip addSubview:segment];
    [NSLayoutConstraint activateConstraints:@[
        [tabStack.topAnchor constraintEqualToAnchor:segment.topAnchor constant:3],
        [tabStack.bottomAnchor constraintEqualToAnchor:segment.bottomAnchor constant:-3],
        [tabStack.leadingAnchor constraintEqualToAnchor:segment.leadingAnchor constant:3],
        [tabStack.trailingAnchor constraintEqualToAnchor:segment.trailingAnchor constant:-3],
        [segment.topAnchor constraintEqualToAnchor:brandText.bottomAnchor constant:14],
        [segment.leadingAnchor constraintEqualToAnchor:clip.leadingAnchor constant:16],
        [segment.trailingAnchor constraintEqualToAnchor:clip.trailingAnchor constant:-16],
    ]];

    // --- page title + subtitle ------------------------------------------
    _title = [UILabel new];
    _title.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
    _title.textColor = NyxTextPrimary();
    _title.translatesAutoresizingMaskIntoConstraints = NO;
    _subtitle = [UILabel new];
    _subtitle.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    _subtitle.textColor = NyxTextSecondary();
    _subtitle.translatesAutoresizingMaskIntoConstraints = NO;
    [clip addSubview:_title];
    [clip addSubview:_subtitle];
    [NSLayoutConstraint activateConstraints:@[
        [_title.topAnchor constraintEqualToAnchor:segment.bottomAnchor constant:14],
        [_title.leadingAnchor constraintEqualToAnchor:clip.leadingAnchor constant:18],
        [_title.trailingAnchor constraintLessThanOrEqualToAnchor:clip.trailingAnchor constant:-18],
        [_subtitle.topAnchor constraintEqualToAnchor:_title.bottomAnchor constant:1],
        [_subtitle.leadingAnchor constraintEqualToAnchor:clip.leadingAnchor constant:18],
        [_subtitle.trailingAnchor constraintLessThanOrEqualToAnchor:clip.trailingAnchor constant:-18],
    ]];

    // --- pages ------------------------------------------------------------
    UIView *host = [UIView new];
    host.translatesAutoresizingMaskIntoConstraints = NO;
    [clip addSubview:host];
    [NSLayoutConstraint activateConstraints:@[
        [host.topAnchor constraintEqualToAnchor:_subtitle.bottomAnchor constant:10],
        [host.leadingAnchor constraintEqualToAnchor:clip.leadingAnchor constant:16],
        [host.trailingAnchor constraintEqualToAnchor:clip.trailingAnchor constant:-16],
        [host.bottomAnchor constraintEqualToAnchor:clip.bottomAnchor constant:-14],
    ]];
    NSArray<UIScrollView *> *pages = @[ NyxVisualsPage(), NyxAimbotPage(), NyxMusicPage() ];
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

- (void)selectTab:(NSInteger)index {
    for (NSInteger k = 0; k < (NSInteger)_tabs.count; ++k) {
        _tabs[k].selected = (k == index);
        _pages[k].hidden = (k != index);
    }
    _title.text = _titles[index];
    _subtitle.text = _subtitles[index];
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
    // Aim/Fly/Speed values are uncalibrated.
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        ESPBox = true; ESPLine = true; ESPHealth = true; ESPName = true;
        AimbotFOV = 60.0f; AimSpeed = 0.35f; AimTarget = 0;
        SpeedMultiplier = 1.5f; FlySpeed = 5.0f;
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

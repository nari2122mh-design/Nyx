#import "NyxToggleButton.h"
#import "Panel.h"
#import <UIKit/UIKit.h>

// Window that only reacts where the button is; every other touch falls through
// to the game window underneath.
@interface NyxPassthroughWindow : UIWindow
@end
@implementation NyxPassthroughWindow
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    return (hit == self || hit == self.rootViewController.view) ? nil : hit;
}
@end

static const CGFloat kNyxButtonWidth = 74.0;
static const CGFloat kNyxButtonHeight = 30.0;

@interface NyxToggleVC : UIViewController
@end

@implementation NyxToggleVC {
    UIButton *_button;
    CGFloat _centerYFraction; // 0..1 of the usable height; changed by dragging the button vertically
}

- (void)viewDidLoad {
    [super viewDidLoad];
    _centerYFraction = 0.4;
    self.view.backgroundColor = UIColor.clearColor;

    _button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_button setTitle:@"OUTLAWS" forState:UIControlStateNormal];
    _button.titleLabel.font = [UIFont boldSystemFontOfSize:12];
    _button.titleLabel.adjustsFontSizeToFitWidth = YES;
    _button.titleLabel.minimumScaleFactor = 0.7;
    [_button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    _button.backgroundColor = [UIColor colorWithRed:0.57 green:0.49 blue:1.00 alpha:0.92]; // panelAccentColor's RGB
    _button.layer.cornerRadius = 7;
    _button.layer.maskedCorners = kCALayerMaxXMinYCorner | kCALayerMaxXMaxYCorner; // flat edge against the screen side
    _button.layer.borderWidth = 1;
    _button.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.25].CGColor;
    [_button addTarget:self action:@selector(tapped) forControlEvents:UIControlEventTouchUpInside];
    [_button addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(panned:)]];
    [self.view addSubview:_button];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self placeButton];
}

- (void)placeButton {
    UIEdgeInsets inset = self.view.safeAreaInsets;
    CGFloat top = inset.top, usable = self.view.bounds.size.height - inset.top - inset.bottom - kNyxButtonHeight;
    if (usable < 0) usable = 0;
    CGFloat y = top + fmin(fmax(_centerYFraction, 0.0), 1.0) * usable;
    _button.frame = CGRectMake(inset.left, y, kNyxButtonWidth, kNyxButtonHeight); // left edge, inside the notch inset
}

- (void)tapped { [NyxPanel toggle]; }

- (void)panned:(UIPanGestureRecognizer *)pan {
    UIEdgeInsets inset = self.view.safeAreaInsets;
    CGFloat usable = self.view.bounds.size.height - inset.top - inset.bottom - kNyxButtonHeight;
    if (usable <= 0) return;
    CGFloat dy = [pan translationInView:self.view].y;
    [pan setTranslation:CGPointZero inView:self.view];
    _centerYFraction = fmin(fmax(_centerYFraction + dy / usable, 0.0), 1.0);
    [self placeButton];
}
@end

void NyxInstallToggleButton(void) {
    static UIWindow *window;
    if (window) return;
    UIWindowScene *scene = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes)
        if ([s isKindOfClass:UIWindowScene.class]) { scene = (UIWindowScene *)s; break; }
    window = scene ? [[NyxPassthroughWindow alloc] initWithWindowScene:scene] : [[NyxPassthroughWindow alloc] init];
    window.frame = UIScreen.mainScreen.bounds;
    window.windowLevel = UIWindowLevelAlert; // above the game and the overlay, below the panel (Alert + 1)
    window.backgroundColor = UIColor.clearColor;
    window.rootViewController = [NyxToggleVC new];
    window.hidden = NO; // visible but never made key, so the game keeps keyboard/touch focus
}

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

static NSString *kScriptText =
@"loadstring(game:HttpGet(\"https://raw.githubusercontent.com/HuyMythicIOS/SieuFixLag/refs/heads/main/FixLagHuyMythic.lua\"))()";

static NSString *kDiscordLink = @"https://discord.gg/XEaC68tVnv";

static UIButton *fixBtn = nil;
static UIView *panel = nil;
static BOOL shown = NO;

static CAGradientLayer *rainbow = nil;

static CGPoint panelCenterPercent = {0.55, 0.38};

static UIWindow *KeyWin(void) {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            for (UIWindow *w in ((UIWindowScene *)scene).windows) {
                if (w.isKeyWindow) return w;
            }
        }
    }
    for (UIWindow *w in [UIApplication sharedApplication].windows) {
        if (w.isKeyWindow) return w;
    }
    return [UIApplication sharedApplication].windows.firstObject;
}

static CGRect SafeB(UIWindow *w) {
    UIEdgeInsets insets = UIEdgeInsetsZero;
    if (@available(iOS 11.0, *)) insets = w.safeAreaInsets;
    return UIEdgeInsetsInsetRect(w.bounds, insets);
}

static void Toast(NSString *msg) {
    UIWindow *w = KeyWin();
    if (!w) return;

    UILabel *t = [[UILabel alloc] initWithFrame:CGRectZero];
    t.text = msg;
    t.textColor = UIColor.whiteColor;
    t.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.85];
    t.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    t.textAlignment = NSTextAlignmentCenter;
    t.numberOfLines = 2;
    t.layer.cornerRadius = 10;
    t.layer.masksToBounds = YES;

    CGSize s = [t sizeThatFits:CGSizeMake(w.bounds.size.width - 60, 80)];
    t.frame = CGRectMake((w.bounds.size.width - (s.width + 20)) / 2.0,
                         w.bounds.size.height - 140,
                         s.width + 20,
                         s.height + 12);
    t.alpha = 0;
    [w addSubview:t];

    [UIView animateWithDuration:0.2 animations:^{
        t.alpha = 1;
    }];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [UIView animateWithDuration:0.2 animations:^{
            t.alpha = 0;
        } completion:^(BOOL finished) {
            [t removeFromSuperview];
        }];
    });
}

static void RainbowBorder(UIView *v) {
    if (!v) return;
    if (rainbow) { [rainbow removeFromSuperlayer]; rainbow = nil; }

    CGFloat bw = 2.0;

    CAGradientLayer *g = [CAGradientLayer layer];
    g.frame = v.bounds;
    g.cornerRadius = v.layer.cornerRadius;
    g.startPoint = CGPointMake(0, 0.5);
    g.endPoint = CGPointMake(1, 0.5);

    g.colors = @[
        (id)[UIColor systemRedColor].CGColor,
        (id)[UIColor systemOrangeColor].CGColor,
        (id)[UIColor systemYellowColor].CGColor,
        (id)[UIColor systemGreenColor].CGColor,
        (id)[UIColor systemTealColor].CGColor,
        (id)[UIColor systemBlueColor].CGColor,
        (id)[UIColor systemPurpleColor].CGColor,
        (id)[UIColor systemRedColor].CGColor
    ];

    CAShapeLayer *m = [CAShapeLayer layer];
    UIBezierPath *p = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(v.bounds, bw/2, bw/2)
                                                 cornerRadius:v.layer.cornerRadius];
    m.path = p.CGPath;
    m.fillColor = UIColor.clearColor.CGColor;
    m.strokeColor = UIColor.blackColor.CGColor;
    m.lineWidth = bw;
    g.mask = m;

    [v.layer addSublayer:g];
    rainbow = g;

    CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:@"locations"];
    a.fromValue = @[@0.0,@0.15,@0.30,@0.45,@0.60,@0.75,@0.90,@1.0];
    a.toValue = @[@-0.4,@-0.25,@-0.10,@0.05,@0.20,@0.35,@0.50,@0.65];
    a.duration = 2.0;
    a.repeatCount = HUGE_VALF;
    [g addAnimation:a forKey:@"rb"];
}

static void UpdateFixBtnPos(void) {
    UIWindow *w = KeyWin();
    if (!w || !fixBtn) return;

    CGRect sb = SafeB(w);

    CGFloat size = 30.0;
    CGFloat margin = 14.0;

    CGFloat leftSafe = sb.origin.x + margin + size/2.0;
    CGFloat bottomSafe = sb.origin.y + sb.size.height - margin - size/2.0;

    CGFloat x = leftSafe + 60.0;
    CGFloat y = bottomSafe - 70.0;

    fixBtn.bounds = CGRectMake(0, 0, size, size);
    fixBtn.center = CGPointMake(x, y);
    fixBtn.layer.cornerRadius = 10;
}

static void UpdatePanelFrame(void) {
    UIWindow *w = KeyWin();
    if (!w || !panel) return;

    CGRect sb = SafeB(w);

    CGFloat pw = 280;
    CGFloat ph = 200;

    CGFloat cx = sb.origin.x + sb.size.width  * panelCenterPercent.x;
    CGFloat cy = sb.origin.y + sb.size.height * panelCenterPercent.y;

    CGFloat halfW = pw / 2.0;
    CGFloat halfH = ph / 2.0;

    cx = MAX(sb.origin.x + halfW + 10, MIN(cx, sb.origin.x + sb.size.width  - halfW - 10));
    cy = MAX(sb.origin.y + halfH + 10, MIN(cy, sb.origin.y + sb.size.height - halfH - 10));

    panel.frame = CGRectMake(cx - halfW, cy - halfH, pw, ph);

    if (rainbow) {
        rainbow.frame = panel.bounds;
        CAShapeLayer *m = (CAShapeLayer *)rainbow.mask;
        if ([m isKindOfClass:[CAShapeLayer class]]) {
            UIBezierPath *p = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(panel.bounds, 1, 1)
                                                         cornerRadius:panel.layer.cornerRadius];
            m.path = p.CGPath;
        }
    }
}

static void ClosePanel(void) {
    if (!panel) return;
    shown = NO;

    [UIView animateWithDuration:0.18 animations:^{
        panel.alpha = 0;
        panel.transform = CGAffineTransformMakeScale(0.98, 0.98);
    } completion:^(BOOL finished) {
        [panel removeFromSuperview];
        panel = nil;
        rainbow = nil;
    }];
}

@interface NSObject (HM)
- (void)hm_copy;
- (void)hm_discord;
- (void)hm_close;
- (void)hm_toggle;
- (void)hm_dragPanel:(UIPanGestureRecognizer *)g;
@end

@implementation NSObject (HM)

- (void)hm_copy {
    UIPasteboard.generalPasteboard.string = kScriptText;
    Toast(@"✅ Đã sao chép Script!");
}

- (void)hm_discord {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIApplication *app = [UIApplication sharedApplication];
        NSURL *appURL = [NSURL URLWithString:@"discord://discord.gg/XEaC68tVnv"];
        NSURL *webURL = [NSURL URLWithString:kDiscordLink];

        if (appURL && [app canOpenURL:appURL]) {
            [app openURL:appURL options:@{} completionHandler:nil];
        } else if (webURL) {
            [app openURL:webURL options:@{} completionHandler:nil];
        }
    });
}

- (void)hm_close {
    ClosePanel();
}

- (void)hm_dragPanel:(UIPanGestureRecognizer *)g {
    UIWindow *w = KeyWin();
    if (!w || !panel) return;

    CGPoint t = [g translationInView:w];
    CGPoint c = panel.center;
    c.x += t.x;
    c.y += t.y;
    [g setTranslation:CGPointZero inView:w];

    CGRect sb = SafeB(w);
    CGFloat halfW = panel.bounds.size.width / 2.0;
    CGFloat halfH = panel.bounds.size.height / 2.0;

    c.x = MAX(sb.origin.x + halfW + 10, MIN(c.x, sb.origin.x + sb.size.width  - halfW - 10));
    c.y = MAX(sb.origin.y + halfH + 10, MIN(c.y, sb.origin.y + sb.size.height - halfH - 10));

    panel.center = c;

    panelCenterPercent.x = (panel.center.x - sb.origin.x) / sb.size.width;
    panelCenterPercent.y = (panel.center.y - sb.origin.y) / sb.size.height;
}

- (void)hm_toggle {
    UIWindow *w = KeyWin();
    if (!w) return;

    if (shown) {
        ClosePanel();
        return;
    }

    shown = YES;

    panel = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 280, 200)];
    panel.backgroundColor = [[UIColor systemGray6Color] colorWithAlphaComponent:0.97];
    panel.layer.cornerRadius = 14;
    panel.layer.masksToBounds = YES;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(14, 12, 220, 24)];
    title.text = @"Script Fix Lag HuyMythic";
    title.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    [panel addSubview:title];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(280 - 38, 8, 30, 30);
    close.layer.cornerRadius = 10;
    close.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.10];
    [close setTitle:@"✕" forState:UIControlStateNormal];
    close.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightBold];
    [close addTarget:nil action:@selector(hm_close) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:close];

    UIButton *copy = [UIButton buttonWithType:UIButtonTypeSystem];
    copy.frame = CGRectMake(14, 50, 280 - 28, 44);
    copy.backgroundColor = [[UIColor systemBlueColor] colorWithAlphaComponent:0.16];
    copy.layer.cornerRadius = 12;
    [copy setTitle:@"Sao Chép Script" forState:UIControlStateNormal];
    copy.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [copy addTarget:nil action:@selector(hm_copy) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:copy];

    UILabel *ds = [[UILabel alloc] initWithFrame:CGRectMake(14, 106, 280 - 28, 18)];
    ds.text = @"Mời vào Discord server tôi";
    ds.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    ds.textColor = [UIColor secondaryLabelColor];
    [panel addSubview:ds];

    UIButton *open = [UIButton buttonWithType:UIButtonTypeSystem];
    open.frame = CGRectMake(14, 128, 280 - 28, 38);
    open.backgroundColor = [[UIColor systemPurpleColor] colorWithAlphaComponent:0.16];
    open.layer.cornerRadius = 12;
    [open setTitle:@"Mở Discord" forState:UIControlStateNormal];
    open.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    [open addTarget:nil action:@selector(hm_discord) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:open];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:nil action:@selector(hm_dragPanel:)];
    [panel addGestureRecognizer:pan];

    panel.alpha = 0;
    panel.transform = CGAffineTransformMakeScale(0.98, 0.98);
    [w addSubview:panel];

    UpdatePanelFrame();
    RainbowBorder(panel);

    [UIView animateWithDuration:0.18 animations:^{
        panel.alpha = 1;
        panel.transform = CGAffineTransformIdentity;
    }];
}

@end

static void SetupFixBtn(void) {
    UIWindow *w = KeyWin();
    if (!w || fixBtn) return;

    fixBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    fixBtn.frame = CGRectMake(0, 0, 30, 30);
    fixBtn.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.25];
    fixBtn.layer.cornerRadius = 12;
    fixBtn.layer.masksToBounds = YES;

    fixBtn.layer.borderWidth = 1.2;
    fixBtn.layer.borderColor = [[UIColor whiteColor] colorWithAlphaComponent:0.65].CGColor;

    [fixBtn setTitle:@"FixLag" forState:UIControlStateNormal];
    fixBtn.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightBold];
    [fixBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];

    [fixBtn addTarget:nil action:@selector(hm_toggle) forControlEvents:UIControlEventTouchUpInside];

    [w addSubview:fixBtn];
    UpdateFixBtnPos();
}

__attribute__((constructor))
static void Init(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        SetupFixBtn();

        [[NSNotificationCenter defaultCenter] addObserverForName:UIDeviceOrientationDidChangeNotification
                                                          object:nil
                                                           queue:[NSOperationQueue mainQueue]
                                                      usingBlock:^(NSNotification * _Nonnull note) {
            UpdateFixBtnPos();
            if (panel) UpdatePanelFrame();
        }];

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            SetupFixBtn();
            UpdateFixBtnPos();
        });
    });
}

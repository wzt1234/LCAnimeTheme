//
//  LCATThemeSheetController.m
//  LCAnimeTheme Apple Frosted Glass Edition (v6)
//

#import "LCATThemeSheetController.h"
#import "LCATWallpaperCanvasView.h"

@implementation LCATThemeSheetController {
    UIVisualEffectView *_bgBlur;
    UIScrollView       *_scrollView;
    UILabel            *_blurValueLabel;
    UILabel            *_radiusValueLabel;
    UISwitch           *_darkGlassSwitch;
    UISwitch           *_jitSwitch;
    UISwitch           *_sakuraSwitch;
    UIButton           *_clearWPBtn;
    NSMutableArray<UIButton *> *_presetButtons;
}

+ (void)presentFromViewController:(UIViewController *)presentingVC {
    if (!presentingVC) return;
    LCATThemeSheetController *vc = [[LCATThemeSheetController alloc] init];
    vc.modalPresentationStyle = UIModalPresentationPageSheet;
    if (@available(iOS 15.0, *)) {
        UISheetPresentationController *sheet = vc.sheetPresentationController;
        if (sheet) {
            sheet.detents = @[UISheetPresentationControllerDetent.mediumDetent, UISheetPresentationControllerDetent.largeDetent];
            sheet.prefersGrabberVisible = YES;
            sheet.preferredCornerRadius = 28.0;
            sheet.prefersScrollingExpandsWhenScrolledToEdge = YES;
        }
    }
    [presentingVC presentViewController:vc animated:YES completion:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor clearColor];

    _bgBlur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemChromeMaterial]];
    _bgBlur.frame = self.view.bounds;
    _bgBlur.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:_bgBlur];

    _scrollView = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    _scrollView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _scrollView.showsVerticalScrollIndicator = NO;
    [self.view addSubview:_scrollView];

    [self buildContent];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(refreshControlStates)
                                                 name:kLCATThemeDidChangeNotification
                                               object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)buildContent {
    CGFloat w = self.view.bounds.size.width;
    CGFloat pad = 18.0;
    CGFloat contentW = w - pad * 2.0;
    CGFloat y = 24.0;

    // Header Title + Close Button
    UILabel *titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(pad, y, contentW - 44, 28)];
    titleLbl.text = @"外观与毛玻璃工坊";
    titleLbl.font = [UIFont systemFontOfSize:20.0 weight:UIFontWeightBold];
    titleLbl.textColor = [UIColor labelColor];
    [_scrollView addSubview:titleLbl];

    UIButton *doneBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    doneBtn.frame = CGRectMake(w - pad - 32, y - 2, 32, 32);
    doneBtn.backgroundColor = [UIColor tertiarySystemFillColor];
    LCATApplyContinuousCorner(doneBtn.layer, 16.0);
    [doneBtn setImage:[UIImage systemImageNamed:@"xmark"] forState:UIControlStateNormal];
    doneBtn.tintColor = [UIColor secondaryLabelColor];
    [doneBtn addTarget:self action:@selector(dismissSelf) forControlEvents:UIControlEventTouchUpInside];
    [_scrollView addSubview:doneBtn];

    y += 42.0;

    // Section 1: Apple Native Wallpaper Presets
    [self addSectionHeader:@"苹果原生流体壁纸" atY:y width:contentW pad:pad];
    y += 26.0;

    _presetButtons = [NSMutableArray array];
    NSArray<NSString *> *presetTitles = @[@"深空极光", @"苹果雾蓝", @"极光薄荷", @"日落暖霞"];
    NSArray<UIColor *> *presetSwatches = @[
        [UIColor colorWithRed:0.10 green:0.16 blue:0.30 alpha:1.0],
        [UIColor colorWithRed:0.78 green:0.88 blue:0.98 alpha:1.0],
        [UIColor colorWithRed:0.74 green:0.91 blue:0.84 alpha:1.0],
        [UIColor colorWithRed:0.95 green:0.82 blue:0.86 alpha:1.0]
    ];

    CGFloat gap = 10.0;
    CGFloat swatchW = floor((contentW - gap * 3.0) / 4.0);
    for (NSInteger i = 0; i < 4; i++) {
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame = CGRectMake(pad + i * (swatchW + gap), y, swatchW, 64.0);
        btn.tag = 200 + i;
        btn.backgroundColor = presetSwatches[i];
        LCATApplyContinuousCorner(btn.layer, 16.0);
        btn.layer.borderWidth = 2.0;
        btn.layer.borderColor = [UIColor clearColor].CGColor;
        [btn setTitle:presetTitles[i] forState:UIControlStateNormal];
        UIColor *txtColor = (i == 0) ? [UIColor whiteColor] : [UIColor colorWithRed:0.15 green:0.18 blue:0.22 alpha:1.0];
        [btn setTitleColor:txtColor forState:UIControlStateNormal];
        btn.titleLabel.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold];
        [btn addTarget:self action:@selector(onPresetTapped:) forControlEvents:UIControlEventTouchUpInside];
        [_scrollView addSubview:btn];
        [_presetButtons addObject:btn];
    }
    y += 76.0;

    // Custom Wallpaper Import & Clear Row
    UIButton *importBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    importBtn.frame = CGRectMake(pad, y, contentW - 88.0, 44.0);
    importBtn.backgroundColor = LCATPrimaryAccentColor();
    LCATApplyContinuousCorner(importBtn.layer, 15.0);
    [importBtn setTitle:@"  导入相册壁纸 (静态图 / GIF)" forState:UIControlStateNormal];
    [importBtn setImage:[UIImage systemImageNamed:@"photo.on.rectangle.angled"] forState:UIControlStateNormal];
    importBtn.tintColor = [UIColor whiteColor];
    importBtn.titleLabel.font = [UIFont systemFontOfSize:14.0 weight:UIFontWeightSemibold];
    [importBtn addTarget:self action:@selector(onImportWallpaperTapped) forControlEvents:UIControlEventTouchUpInside];
    [_scrollView addSubview:importBtn];

    _clearWPBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    _clearWPBtn.frame = CGRectMake(pad + contentW - 80.0, y, 80.0, 44.0);
    _clearWPBtn.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
    LCATApplyContinuousCorner(_clearWPBtn.layer, 15.0);
    [_clearWPBtn setTitle:@"清除壁纸" forState:UIControlStateNormal];
    [_clearWPBtn setTitleColor:[UIColor systemRedColor] forState:UIControlStateNormal];
    _clearWPBtn.titleLabel.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightSemibold];
    [_clearWPBtn addTarget:self action:@selector(onClearWallpaperTapped) forControlEvents:UIControlEventTouchUpInside];
    [_scrollView addSubview:_clearWPBtn];

    y += 60.0;

    // Section 2: Real-Time Sliders Card
    [self addSectionHeader:@"毛玻璃与圆润度调节 (实时生效)" atY:y width:contentW pad:pad];
    y += 26.0;

    UIView *sliderCard = [self createGroupedCardFrame:CGRectMake(pad, y, contentW, 134.0)];
    [_scrollView addSubview:sliderCard];

    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    float curBlur = ([ud objectForKey:kLCATBlurIntensityKey] == nil) ? 0.65f : [ud floatForKey:kLCATBlurIntensityKey];
    float curRadius = ([ud objectForKey:kLCATIconRadiusRatioKey] == nil) ? 0.27f : [ud floatForKey:kLCATIconRadiusRatioKey];

    // Blur slider
    UILabel *blurLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 12, 160, 20)];
    blurLbl.text = @"壁纸毛玻璃模糊度";
    blurLbl.font = [UIFont systemFontOfSize:14.0 weight:UIFontWeightMedium];
    [sliderCard addSubview:blurLbl];

    _blurValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(contentW - 76, 12, 60, 20)];
    _blurValueLabel.textAlignment = NSTextAlignmentRight;
    _blurValueLabel.font = [UIFont monospacedDigitSystemFontOfSize:13.0 weight:UIFontWeightSemibold];
    _blurValueLabel.textColor = [UIColor secondaryLabelColor];
    _blurValueLabel.text = [NSString stringWithFormat:@"%d%%", (int)roundf(curBlur * 100)];
    [sliderCard addSubview:_blurValueLabel];

    UISlider *blurSlider = [[UISlider alloc] initWithFrame:CGRectMake(16, 34, contentW - 32, 28)];
    blurSlider.minimumValue = 0.0f;
    blurSlider.maximumValue = 1.0f;
    blurSlider.value = curBlur;
    [blurSlider addTarget:self action:@selector(onBlurSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [sliderCard addSubview:blurSlider];

    // Divider
    UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(16, 68, contentW - 32, 0.5)];
    sep.backgroundColor = [UIColor separatorColor];
    [sliderCard addSubview:sep];

    // Icon roundness slider
    UILabel *radLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 76, 160, 20)];
    radLbl.text = @"图标圆角圆润度";
    radLbl.font = [UIFont systemFontOfSize:14.0 weight:UIFontWeightMedium];
    [sliderCard addSubview:radLbl];

    _radiusValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(contentW - 76, 76, 60, 20)];
    _radiusValueLabel.textAlignment = NSTextAlignmentRight;
    _radiusValueLabel.font = [UIFont monospacedDigitSystemFontOfSize:13.0 weight:UIFontWeightSemibold];
    _radiusValueLabel.textColor = [UIColor secondaryLabelColor];
    _radiusValueLabel.text = [NSString stringWithFormat:@"%d%%", (int)roundf(((curRadius - 0.16f) / 0.18f) * 100)];
    [sliderCard addSubview:_radiusValueLabel];

    UISlider *radSlider = [[UISlider alloc] initWithFrame:CGRectMake(16, 98, contentW - 32, 28)];
    radSlider.minimumValue = 0.16f;
    radSlider.maximumValue = 0.34f;
    radSlider.value = curRadius;
    [radSlider addTarget:self action:@selector(onRadiusSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [sliderCard addSubview:radSlider];

    y += 150.0;

    // Section 3: Toggles Card
    [self addSectionHeader:@"质感与快捷功能" atY:y width:contentW pad:pad];
    y += 26.0;

    UIView *toggleCard = [self createGroupedCardFrame:CGRectMake(pad, y, contentW, 156.0)];
    [_scrollView addSubview:toggleCard];

    _darkGlassSwitch = [self addToggleRowInCard:toggleCard title:@"深色玻璃质感 (学习面板同款)" rowIndex:0 action:@selector(onDarkGlassToggled:)];
    _jitSwitch       = [self addToggleRowInCard:toggleCard title:@"点击应用默认启用 JIT 启动" rowIndex:1 action:@selector(onDefaultJITToggled:)];
    _sakuraSwitch    = [self addToggleRowInCard:toggleCard title:@"背景樱花微粒飘落特效" rowIndex:2 action:@selector(onSakuraToggled:)];

    y += 172.0;

    // Refresh Apps Button
    UIButton *rescanBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    rescanBtn.frame = CGRectMake(pad, y, contentW, 44.0);
    rescanBtn.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
    LCATApplyContinuousCorner(rescanBtn.layer, 15.0);
    [rescanBtn setTitle:@"  立即重新扫描容器内已安装 App" forState:UIControlStateNormal];
    [rescanBtn setImage:[UIImage systemImageNamed:@"arrow.clockwise"] forState:UIControlStateNormal];
    rescanBtn.titleLabel.font = [UIFont systemFontOfSize:14.0 weight:UIFontWeightSemibold];
    [rescanBtn addTarget:self action:@selector(onRescanTapped) forControlEvents:UIControlEventTouchUpInside];
    [_scrollView addSubview:rescanBtn];

    y += 68.0;
    _scrollView.contentSize = CGSizeMake(w, y);

    [self refreshControlStates];
}

- (void)addSectionHeader:(NSString *)title atY:(CGFloat)y width:(CGFloat)w pad:(CGFloat)pad {
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(pad + 4, y, w, 20)];
    lbl.text = title;
    lbl.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold];
    lbl.textColor = [UIColor secondaryLabelColor];
    [_scrollView addSubview:lbl];
}

- (UIView *)createGroupedCardFrame:(CGRect)frame {
    UIView *card = [[UIView alloc] initWithFrame:frame];
    card.backgroundColor = [[UIColor secondarySystemGroupedBackgroundColor] colorWithAlphaComponent:0.86];
    LCATApplyContinuousCorner(card.layer, 20.0);
    card.layer.borderWidth = 0.5;
    card.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
    return card;
}

- (UISwitch *)addToggleRowInCard:(UIView *)card title:(NSString *)title rowIndex:(NSInteger)idx action:(SEL)action {
    CGFloat rowH = 52.0;
    CGFloat y = idx * rowH;
    CGFloat w = card.bounds.size.width;

    if (idx > 0) {
        UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(16, y, w - 32, 0.5)];
        sep.backgroundColor = [UIColor separatorColor];
        [card addSubview:sep];
    }

    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(16, y, w - 84, rowH)];
    lbl.text = title;
    lbl.font = [UIFont systemFontOfSize:14.5 weight:UIFontWeightMedium];
    [card addSubview:lbl];

    UISwitch *sw = [[UISwitch alloc] init];
    sw.frame = CGRectMake(w - sw.bounds.size.width - 16, y + (rowH - sw.bounds.size.height) * 0.5, sw.bounds.size.width, sw.bounds.size.height);
    [sw addTarget:self action:action forControlEvents:UIControlEventValueChanged];
    [card addSubview:sw];
    return sw;
}

- (void)refreshControlStates {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSInteger preset = [ud integerForKey:kLCATWallpaperPresetKey];

    for (UIButton *btn in _presetButtons) {
        BOOL selected = ((btn.tag - 200) == preset);
        btn.layer.borderColor = selected ? LCATPrimaryAccentColor().CGColor : [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
        btn.layer.borderWidth = selected ? 2.5 : 0.8;
    }

    _darkGlassSwitch.on = LCATIsDarkGlassActive();
    _jitSwitch.on = [ud boolForKey:kLCATDefaultJITKey];
    _sakuraSwitch.on = [ud boolForKey:kLCATSakuraEnabledKey];

    BOOL hasWP = LCATHasCustomWallpaperFile();
    _clearWPBtn.enabled = hasWP;
    _clearWPBtn.alpha = hasWP ? 1.0 : 0.45;
}

#pragma mark - Actions

- (void)dismissSelf {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)onPresetTapped:(UIButton *)sender {
    LCATTriggerSelectionHaptic();
    NSInteger idx = sender.tag - 200;
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setInteger:idx forKey:kLCATWallpaperPresetKey];
    // Auto-match glass tone to preset (Preset 0 = Dark Glass, Presets 1-3 = Light Glass)
    [ud setBool:(idx == 0) forKey:kLCATDarkGlassModeKey];
    [ud synchronize];
    [self refreshControlStates];
    [[NSNotificationCenter defaultCenter] postNotificationName:kLCATThemeDidChangeNotification object:nil];
}

- (void)onImportWallpaperTapped {
    LCATTriggerLightHaptic();
    [[LCATWallpaperPickerHelper shared] presentPhotoPickerFromViewController:self];
}

- (void)onClearWallpaperTapped {
    [[LCATWallpaperPickerHelper shared] clearSavedWallpaper];
    [self refreshControlStates];
}

- (void)onBlurSliderChanged:(UISlider *)slider {
    _blurValueLabel.text = [NSString stringWithFormat:@"%d%%", (int)roundf(slider.value * 100)];
    [[NSUserDefaults standardUserDefaults] setFloat:slider.value forKey:kLCATBlurIntensityKey];
    [[NSNotificationCenter defaultCenter] postNotificationName:kLCATThemeDidChangeNotification object:nil];
}

- (void)onRadiusSliderChanged:(UISlider *)slider {
    int pct = (int)roundf(((slider.value - 0.16f) / 0.18f) * 100);
    _radiusValueLabel.text = [NSString stringWithFormat:@"%d%%", MAX(0, MIN(100, pct))];
    [[NSUserDefaults standardUserDefaults] setFloat:slider.value forKey:kLCATIconRadiusRatioKey];
    [[NSNotificationCenter defaultCenter] postNotificationName:kLCATThemeDidChangeNotification object:nil];
}

- (void)onDarkGlassToggled:(UISwitch *)sw {
    LCATTriggerSelectionHaptic();
    [[NSUserDefaults standardUserDefaults] setBool:sw.isOn forKey:kLCATDarkGlassModeKey];
    [[NSNotificationCenter defaultCenter] postNotificationName:kLCATThemeDidChangeNotification object:nil];
}

- (void)onDefaultJITToggled:(UISwitch *)sw {
    LCATTriggerSelectionHaptic();
    [[NSUserDefaults standardUserDefaults] setBool:sw.isOn forKey:kLCATDefaultJITKey];
    [[NSNotificationCenter defaultCenter] postNotificationName:kLCATThemeDidChangeNotification object:nil];
}

- (void)onSakuraToggled:(UISwitch *)sw {
    LCATTriggerSelectionHaptic();
    [[NSUserDefaults standardUserDefaults] setBool:sw.isOn forKey:kLCATSakuraEnabledKey];
    [[NSNotificationCenter defaultCenter] postNotificationName:kLCATThemeDidChangeNotification object:nil];
}

- (void)onRescanTapped {
    LCATTriggerMediumHaptic();
    [[NSNotificationCenter defaultCenter] postNotificationName:kLCATAppsNeedReloadNotification object:nil];
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end

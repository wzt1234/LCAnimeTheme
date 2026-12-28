//
//  LCATAppDesktopOverlay.m
//  LCAnimeTheme Apple Frosted Glass Edition (v6)
//

#import "LCATAppDesktopOverlay.h"
#import "LCATHostBridge.h"
#import "LCATWallpaperCanvasView.h"
#import "LCATThemeSheetController.h"

#pragma mark - Apple Continuous-Corner Frosted App Cell

@interface LCATGlassAppCell : UICollectionViewCell
@property (nonatomic, strong) UIVisualEffectView *bentoGlassCard;
@property (nonatomic, strong) UIImageView *bentoGlowView;
@property (nonatomic, strong) UIView *iconShadowBox;
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *versionPill;
@property (nonatomic, strong) UILabel *pinDot;
- (void)configureWithApp:(LCATAppEntry *)app isBentoCard:(BOOL)isBento radiusRatio:(CGFloat)ratio;
@end

@implementation LCATGlassAppCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.contentView.backgroundColor = [UIColor clearColor];

        _bentoGlassCard = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:LCATCardBlurStyle()]];
        LCATApplyContinuousCorner(_bentoGlassCard.layer, 22.0);
        _bentoGlassCard.clipsToBounds = YES;
        _bentoGlassCard.layer.borderWidth = 0.6;
        [self.contentView addSubview:_bentoGlassCard];

        _bentoGlowView = [[UIImageView alloc] init];
        _bentoGlowView.contentMode = UIViewContentModeScaleAspectFill;
        _bentoGlowView.alpha = 0.14;
        _bentoGlowView.clipsToBounds = YES;
        [_bentoGlassCard.contentView addSubview:_bentoGlowView];

        _iconShadowBox = [[UIView alloc] init];
        _iconShadowBox.backgroundColor = [UIColor clearColor];
        _iconShadowBox.layer.shadowColor = [UIColor blackColor].CGColor;
        _iconShadowBox.layer.shadowOpacity = 0.20;
        _iconShadowBox.layer.shadowOffset = CGSizeMake(0, 5);
        _iconShadowBox.layer.shadowRadius = 9.0;
        [self.contentView addSubview:_iconShadowBox];

        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
        _iconView.clipsToBounds = YES;
        _iconView.layer.borderWidth = 0.5;
        _iconView.backgroundColor = [UIColor colorWithWhite:0.95 alpha:0.25];
        [_iconShadowBox addSubview:_iconView];

        _titleLabel = [[UILabel alloc] init];
        [self.contentView addSubview:_titleLabel];

        _versionPill = [[UILabel alloc] init];
        _versionPill.font = [UIFont monospacedDigitSystemFontOfSize:10.5 weight:UIFontWeightSemibold];
        _versionPill.textAlignment = NSTextAlignmentCenter;
        _versionPill.clipsToBounds = YES;
        [self.contentView addSubview:_versionPill];

        _pinDot = [[UILabel alloc] init];
        _pinDot.text = @"★";
        _pinDot.font = [UIFont systemFontOfSize:10.0 weight:UIFontWeightBold];
        _pinDot.textColor = [UIColor whiteColor];
        _pinDot.textAlignment = NSTextAlignmentCenter;
        LCATApplyContinuousCorner(_pinDot.layer, 8.0);
        _pinDot.clipsToBounds = YES;
        _pinDot.hidden = YES;
        [self.contentView addSubview:_pinDot];
    }
    return self;
}

- (void)setHighlighted:(BOOL)highlighted {
    [super setHighlighted:highlighted];
    [UIView animateWithDuration:0.22
                          delay:0
         usingSpringWithDamping:0.68
          initialSpringVelocity:0.65
                        options:UIViewAnimationOptionAllowUserInteraction
                     animations:^{
        self.contentView.transform = highlighted ? CGAffineTransformMakeScale(0.93, 0.93) : CGAffineTransformIdentity;
        self.contentView.alpha = highlighted ? 0.88 : 1.0;
    } completion:nil];
}

- (void)configureWithApp:(LCATAppEntry *)app isBentoCard:(BOOL)isBento radiusRatio:(CGFloat)ratio {
    CGFloat w = self.contentView.bounds.size.width;
    CGFloat h = self.contentView.bounds.size.height;

    BOOL isDark = LCATIsDarkGlassActive();
    UIColor *accent = LCATPrimaryAccentColor();
    UIImage *icon = app.iconImage ?: [UIImage systemImageNamed:@"app.fill"];

    _iconView.image = icon;
    _iconView.layer.borderColor = LCATGlassBorderColor().CGColor;
    _bentoGlowView.image = icon;
    _pinDot.hidden = !app.isPinned;
    _pinDot.backgroundColor = accent;
    _titleLabel.textColor = LCATPrimaryTextColor();

    if (isBento) {
        _bentoGlassCard.hidden = NO;
        _bentoGlassCard.frame = CGRectMake(0, 0, w, h);
        _bentoGlassCard.effect = [UIBlurEffect effectWithStyle:LCATCardBlurStyle()];
        _bentoGlassCard.layer.borderColor = LCATGlassBorderColor().CGColor;

        _bentoGlowView.hidden = NO;
        _bentoGlowView.frame = _bentoGlassCard.bounds;

        CGFloat iconSz = 44.0;
        _iconShadowBox.frame = CGRectMake(14, (h - iconSz) * 0.5, iconSz, iconSz);
        _iconView.frame = _iconShadowBox.bounds;
        LCATApplyContinuousCorner(_iconView.layer, iconSz * ratio);

        _titleLabel.frame = CGRectMake(68, (h - iconSz) * 0.5 + 1, w - 82, 20);
        _titleLabel.font = [UIFont systemFontOfSize:14.0 weight:UIFontWeightSemibold];
        _titleLabel.textAlignment = NSTextAlignmentLeft;
        _titleLabel.numberOfLines = 1;
        _titleLabel.layer.shadowOpacity = 0.0;
        _titleLabel.text = app.displayName;

        NSString *verText = [NSString stringWithFormat:@"v%@", app.versionString ?: @"1.0"];
        CGFloat verW = MIN(w - 86, [verText sizeWithAttributes:@{NSFontAttributeName: _versionPill.font}].width + 14.0);
        _versionPill.hidden = NO;
        _versionPill.text = verText;
        _versionPill.frame = CGRectMake(68, (h - iconSz) * 0.5 + 24, verW, 18);
        LCATApplyContinuousCorner(_versionPill.layer, 9.0);
        _versionPill.backgroundColor = isDark
            ? [UIColor colorWithWhite:1.0 alpha:0.12]
            : [UIColor colorWithWhite:0.0 alpha:0.06];
        _versionPill.textColor = LCATSecondaryTextColor();

        _pinDot.frame = CGRectMake(w - 24, 8, 16, 16);
    } else {
        _bentoGlassCard.hidden = YES;
        _bentoGlowView.hidden = YES;
        _versionPill.hidden = YES;

        CGFloat iconSz = MIN(62.0, w - 14.0);
        _iconShadowBox.frame = CGRectMake((w - iconSz) * 0.5, 4, iconSz, iconSz);
        _iconView.frame = _iconShadowBox.bounds;
        LCATApplyContinuousCorner(_iconView.layer, iconSz * ratio);

        _titleLabel.frame = CGRectMake(1, iconSz + 10, w - 2, 17);
        _titleLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightMedium];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.numberOfLines = 1;
        _titleLabel.text = app.displayName;
        // Subtle text shadow guarantees crisp readability over any custom photo wallpaper
        _titleLabel.layer.shadowColor = (isDark ? [UIColor blackColor] : [UIColor whiteColor]).CGColor;
        _titleLabel.layer.shadowOpacity = 0.35;
        _titleLabel.layer.shadowOffset = CGSizeMake(0, 1);
        _titleLabel.layer.shadowRadius = 2.5;

        _pinDot.frame = CGRectMake((w + iconSz) * 0.5 - 12, 2, 16, 16);
    }
}

@end

#pragma mark - LCATAppDesktopOverlay Implementation

@interface LCATAppDesktopOverlay () <UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UITextFieldDelegate>
@end

@implementation LCATAppDesktopOverlay {
    __weak UIWindow               *_window;
    __weak UITabBarController     *_tabVC;
    __weak UIViewController       *_appTabRootVC;
    __weak UINavigationController *_appNavVC;

    UIView                        *_rootOverlayView;      // Mounted strictly INSIDE appNavVC.view (below navBar) or appTabRootVC.view
    LCATWallpaperCanvasView       *_wallpaperCanvas;

    UIVisualEffectView            *_heroGlassCard;        // 学习面板 Pro inspired super-rounded frosted header card
    UILabel                       *_heroTitleLabel;
    UILabel                       *_heroCountPill;
    UIButton                      *_layoutBtn;
    UIButton                      *_sortBtn;
    UIButton                      *_jitBtn;
    UIButton                      *_themeBtn;
    UIButton                      *_classicBtn;

    UIView                        *_searchPillBg;
    UIImageView                   *_searchIconView;
    UITextField                   *_searchField;
    UIScrollView                  *_categoryScrollView;
    UICollectionView              *_collectionView;
    UIRefreshControl              *_refreshControl;

    UIButton                      *_restoreGlassPill;     // Floating pill shown ONLY when user switches to Classic mode on App tab

    NSArray<LCATAppEntry *>       *_allApps;
    NSArray<LCATAppEntry *>       *_filteredApps;
    NSTimer                       *_layoutGuardTimer;
}

+ (instancetype)shared {
    static LCATAppDesktopOverlay *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[LCATAppDesktopOverlay alloc] init];
    });
    return inst;
}

- (void)attachToWindow:(UIWindow *)window {
    if (!window) return;
    _window = window;

    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    if ([ud objectForKey:kLCATGridColumnsKey] == nil)       [ud setInteger:4 forKey:kLCATGridColumnsKey];
    if ([ud objectForKey:kLCATSortAscendingKey] == nil)     [ud setBool:YES forKey:kLCATSortAscendingKey];
    if ([ud objectForKey:kLCATSelectedCategoryKey] == nil)  [ud setObject:@"全部" forKey:kLCATSelectedCategoryKey];
    if ([ud objectForKey:kLCATBlurIntensityKey] == nil)     [ud setFloat:0.65f forKey:kLCATBlurIntensityKey];
    if ([ud objectForKey:kLCATIconRadiusRatioKey] == nil)   [ud setFloat:0.27f forKey:kLCATIconRadiusRatioKey];

    UITabBarController *tabVC = LCATFindTabBarController(window.rootViewController);
    if (!tabVC) return;
    _tabVC = tabVC;

    UIViewController *appRoot = LCATFindAppTabRootVC(tabVC);
    if (!appRoot) return;
    _appTabRootVC = appRoot;
    _appNavVC = LCATFindNavigationControllerInVC(appRoot);

    UIView *mountParent = _appNavVC ? _appNavVC.view : _appTabRootVC.view;
    if (!mountParent) return;

    if (_rootOverlayView && _rootOverlayView.superview == mountParent) {
        [self updateFrameAndNativeNavBarState];
        [self reloadThemeAppearance];
        return;
    }

    [_rootOverlayView removeFromSuperview];
    [_restoreGlassPill removeFromSuperview];

    // Create full-bleed overlay inside App tab ONLY
    _rootOverlayView = [[UIView alloc] initWithFrame:mountParent.bounds];
    _rootOverlayView.tag = 98600;
    _rootOverlayView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _rootOverlayView.clipsToBounds = YES;

    // 1. Opaque + Apple Mesh/Custom Wallpaper + Frosted Glass Canvas (eliminates 100% of icon ghosting)
    _wallpaperCanvas = [[LCATWallpaperCanvasView alloc] initWithFrame:_rootOverlayView.bounds];
    _wallpaperCanvas.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [_rootOverlayView addSubview:_wallpaperCanvas];

    // 2. Build Frosted Hero Card + App Collection View
    [self buildHeroGlassCardIn:_rootOverlayView];
    [self buildAppCollectionIn:_rootOverlayView];

    if (_appNavVC && _appNavVC.navigationBar.superview == mountParent) {
        // Insert strictly BELOW navigationBar so native '+' and top right buttons stay 100% clickable!
        [mountParent insertSubview:_rootOverlayView belowSubview:_appNavVC.navigationBar];
    } else {
        [mountParent addSubview:_rootOverlayView];
    }

    // 3. Restore Glass Pill (ONLY visible when user switches to Classic Native mode on App tab)
    _restoreGlassPill = [UIButton buttonWithType:UIButtonTypeSystem];
    _restoreGlassPill.tag = 98601;
    LCATApplyContinuousCorner(_restoreGlassPill.layer, 16.0);
    _restoreGlassPill.backgroundColor = [LCATPrimaryAccentColor() colorWithAlphaComponent:0.92];
    _restoreGlassPill.layer.shadowColor = [UIColor blackColor].CGColor;
    _restoreGlassPill.layer.shadowOpacity = 0.22;
    _restoreGlassPill.layer.shadowOffset = CGSizeMake(0, 4);
    _restoreGlassPill.layer.shadowRadius = 8.0;
    [_restoreGlassPill setTitle:@"✨ 毛玻璃桌面" forState:UIControlStateNormal];
    [_restoreGlassPill setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    _restoreGlassPill.titleLabel.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold];
    [_restoreGlassPill addTarget:self action:@selector(toggleClassicMode) forControlEvents:UIControlEventTouchUpInside];
    _restoreGlassPill.hidden = YES;
    [mountParent addSubview:_restoreGlassPill];

    [self updateFrameAndNativeNavBarState];
    [self reloadAppsAndLayout];
    [self reloadThemeAppearance];

    if (!_layoutGuardTimer) {
        _layoutGuardTimer = [NSTimer scheduledTimerWithTimeInterval:0.25
                                                             target:self
                                                           selector:@selector(updateFrameAndNativeNavBarState)
                                                           userInfo:nil
                                                            repeats:YES];
    }
}

#pragma mark - UI Construction (Apple Continuous Squircle + 学习面板 Pro Frosted Aesthetic)

- (void)buildHeroGlassCardIn:(UIView *)parent {
    CGFloat w = parent.bounds.size.width;
    CGFloat pad = 14.0;
    CGFloat cardW = w - pad * 2.0;

    _heroGlassCard = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:LCATCardBlurStyle()]];
    _heroGlassCard.frame = CGRectMake(pad, 100, cardW, 134);
    _heroGlassCard.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    LCATApplyContinuousCorner(_heroGlassCard.layer, 24.0);
    _heroGlassCard.clipsToBounds = YES;
    _heroGlassCard.layer.borderWidth = 0.6;
    [parent addSubview:_heroGlassCard];

    UIView *cv = _heroGlassCard.contentView;

    // Row 1: Title + App Count Badge + Circular Frosted Action Buttons
    _heroTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 13, 100, 26)];
    _heroTitleLabel.text = @"我的应用";
    _heroTitleLabel.font = [UIFont systemFontOfSize:17.5 weight:UIFontWeightBold];
    [cv addSubview:_heroTitleLabel];

    _heroCountPill = [[UILabel alloc] initWithFrame:CGRectMake(92, 16, 36, 20)];
    _heroCountPill.font = [UIFont monospacedDigitSystemFontOfSize:11.5 weight:UIFontWeightBold];
    _heroCountPill.textAlignment = NSTextAlignmentCenter;
    LCATApplyContinuousCorner(_heroCountPill.layer, 10.0);
    _heroCountPill.clipsToBounds = YES;
    [cv addSubview:_heroCountPill];

    // 5 crisp circular glass buttons on top right (inspired by 学习面板 Pro icon row)
    CGFloat btnSz = 32.0;
    CGFloat btnGap = 7.0;
    CGFloat rightEdge = cardW - 14.0;

    _classicBtn = [self makeGlassIconButton:@"rectangle.on.rectangle.slash" frame:CGRectMake(rightEdge - btnSz, 10, btnSz, btnSz) action:@selector(toggleClassicMode)];
    _themeBtn   = [self makeGlassIconButton:@"paintbrush.pointed.fill"      frame:CGRectMake(rightEdge - (btnSz + btnGap) * 2 + btnGap, 10, btnSz, btnSz) action:@selector(openThemeStudio)];
    _jitBtn     = [self makeGlassIconButton:@"bolt.fill"                    frame:CGRectMake(rightEdge - (btnSz + btnGap) * 3 + btnGap, 10, btnSz, btnSz) action:@selector(onJITTapped)];
    _sortBtn    = [self makeGlassIconButton:@"arrow.up.arrow.down"          frame:CGRectMake(rightEdge - (btnSz + btnGap) * 4 + btnGap, 10, btnSz, btnSz) action:@selector(onSortTapped)];
    _layoutBtn  = [self makeGlassIconButton:@"square.grid.2x2.fill"         frame:CGRectMake(rightEdge - (btnSz + btnGap) * 5 + btnGap, 10, btnSz, btnSz) action:@selector(onLayoutTapped)];

    for (UIButton *b in @[_classicBtn, _themeBtn, _jitBtn, _sortBtn, _layoutBtn]) {
        b.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
        [cv addSubview:b];
    }

    // Row 2: Pill Search Bar
    _searchPillBg = [[UIView alloc] initWithFrame:CGRectMake(14, 50, cardW - 28, 34)];
    _searchPillBg.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    LCATApplyContinuousCorner(_searchPillBg.layer, 17.0);
    _searchPillBg.layer.borderWidth = 0.5;
    [cv addSubview:_searchPillBg];

    _searchIconView = [[UIImageView alloc] initWithFrame:CGRectMake(12, 9, 16, 16)];
    _searchIconView.image = [UIImage systemImageNamed:@"magnifyingglass"];
    _searchIconView.contentMode = UIViewContentModeScaleAspectFit;
    [_searchPillBg addSubview:_searchIconView];

    _searchField = [[UITextField alloc] initWithFrame:CGRectMake(34, 0, cardW - 72, 34)];
    _searchField.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _searchField.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightRegular];
    _searchField.clearButtonMode = UITextFieldViewModeWhileEditing;
    _searchField.returnKeyType = UIReturnKeySearch;
    _searchField.delegate = self;
    [_searchField addTarget:self action:@selector(onSearchChanged) forControlEvents:UIControlEventEditingChanged];
    [_searchPillBg addSubview:_searchField];

    // Row 3: Horizontal Category Capsule Bar
    _categoryScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(14, 92, cardW - 28, 32)];
    _categoryScrollView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _categoryScrollView.showsHorizontalScrollIndicator = NO;
    [cv addSubview:_categoryScrollView];
}

- (UIButton *)makeGlassIconButton:(NSString *)symbolName frame:(CGRect)frame action:(SEL)action {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = frame;
    LCATApplyContinuousCorner(btn.layer, frame.size.height * 0.5);
    btn.layer.borderWidth = 0.6;
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:13.0 weight:UIImageSymbolWeightSemibold];
    [btn setImage:[UIImage systemImageNamed:symbolName withConfiguration:cfg] forState:UIControlStateNormal];
    [btn addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return btn;
}

- (void)buildAppCollectionIn:(UIView *)parent {
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.minimumInteritemSpacing = 12.0;
    layout.minimumLineSpacing = 16.0;
    layout.sectionInset = UIEdgeInsetsMake(12, 16, 24, 16);

    _collectionView = [[UICollectionView alloc] initWithFrame:parent.bounds collectionViewLayout:layout];
    _collectionView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _collectionView.backgroundColor = [UIColor clearColor];
    _collectionView.alwaysBounceVertical = YES;
    _collectionView.showsVerticalScrollIndicator = NO;
    _collectionView.dataSource = self;
    _collectionView.delegate = self;
    [_collectionView registerClass:[LCATGlassAppCell class] forCellWithReuseIdentifier:@"LCATGlassAppCell"];
    [parent addSubview:_collectionView];

    _refreshControl = [[UIRefreshControl alloc] init];
    [_refreshControl addTarget:self action:@selector(onPullToRefresh) forControlEvents:UIControlEventValueChanged];
    _collectionView.refreshControl = _refreshControl;
}

#pragma mark - Dynamic Layout & Clean Native NavBar Coordination

- (void)updateFrameAndNativeNavBarState {
    if (!_rootOverlayView || !_rootOverlayView.superview) return;

    BOOL classicMode = [[NSUserDefaults standardUserDefaults] boolForKey:kLCATClassicModeKey];
    BOOL pushedDetail = (_appNavVC && _appNavVC.viewControllers.count > 1);
    BOOL shouldShowCustom = (!classicMode && !pushedDetail);

    _rootOverlayView.hidden = !shouldShowCustom;
    _rootOverlayView.userInteractionEnabled = shouldShowCustom;

    // Show compact restore button ONLY on root App tab when Classic Mode is enabled
    _restoreGlassPill.hidden = !(classicMode && !pushedDetail);

    // Hide native LargeTitle ("App") & native SearchBar inside App's UINavigationBar
    // ONLY while our frosted glass desktop is active so ZERO text/search ghosting occurs!
    // Keeps native '+' and right action buttons inside _UINavigationBarContentView 100% untouched!
    CGFloat topHeaderY = 0;
    UIView *superview = _rootOverlayView.superview;
    CGFloat safeTop = _window.safeAreaInsets.top > 0 ? _window.safeAreaInsets.top : 47.0;

    if (_appNavVC && _appNavVC.navigationBar) {
        UINavigationBar *navBar = _appNavVC.navigationBar;
        CGFloat compactBarMaxY = safeTop + 44.0;

        for (UIView *sub in navBar.subviews) {
            NSString *cls = NSStringFromClass([sub class]);
            if ([cls containsString:@"LargeTitle"] || [cls containsString:@"Search"]) {
                sub.hidden = shouldShowCustom;
            } else if ([cls containsString:@"ContentView"]) {
                CGRect converted = [navBar convertRect:sub.frame toView:superview];
                if (CGRectGetMaxY(converted) > safeTop + 20.0 && CGRectGetMaxY(converted) < safeTop + 76.0) {
                    compactBarMaxY = CGRectGetMaxY(converted);
                }
            }
        }
        topHeaderY = compactBarMaxY + 6.0;
    } else {
        topHeaderY = safeTop + 50.0;
    }

    // Dynamically calculate bottom clearance above the floating UITabBar
    CGFloat bottomSafe = _window.safeAreaInsets.bottom > 0 ? _window.safeAreaInsets.bottom : 34.0;
    CGFloat bottomInset = 64.0 + bottomSafe;
    if (_tabVC && _tabVC.tabBar && !_tabVC.tabBar.hidden) {
        CGRect tabFrame = [_tabVC.tabBar.superview convertRect:_tabVC.tabBar.frame toView:_rootOverlayView];
        CGFloat fromBottom = _rootOverlayView.bounds.size.height - CGRectGetMinY(tabFrame);
        if (fromBottom > 40.0 && fromBottom < 140.0) {
            bottomInset = fromBottom + 14.0;
        }
    }

    CGFloat w = _rootOverlayView.bounds.size.width;
    CGFloat h = _rootOverlayView.bounds.size.height;

    _heroGlassCard.frame = CGRectMake(14.0, topHeaderY, w - 28.0, 134.0);
    CGFloat gridTop = CGRectGetMaxY(_heroGlassCard.frame) + 6.0;
    _collectionView.frame = CGRectMake(0, gridTop, w, MAX(120.0, h - gridTop));
    _collectionView.contentInset = UIEdgeInsetsMake(0, 0, bottomInset, 0);

    _restoreGlassPill.frame = CGRectMake(w - 106.0, topHeaderY + 2.0, 92.0, 32.0);
}

#pragma mark - Theme Appearance Updates

- (void)reloadThemeAppearance {
    [_wallpaperCanvas reloadAppearance];

    BOOL isDark = LCATIsDarkGlassActive();
    UIColor *accent = LCATPrimaryAccentColor();
    UIColor *primaryTxt = LCATPrimaryTextColor();
    UIColor *secondaryTxt = LCATSecondaryTextColor();
    UIColor *borderCol = LCATGlassBorderColor();

    _heroGlassCard.effect = [UIBlurEffect effectWithStyle:LCATCardBlurStyle()];
    _heroGlassCard.layer.borderColor = borderCol.CGColor;

    _heroTitleLabel.textColor = primaryTxt;
    _heroCountPill.backgroundColor = [accent colorWithAlphaComponent:(isDark ? 0.28 : 0.16)];
    _heroCountPill.textColor = isDark ? [UIColor colorWithRed:0.65 green:0.84 blue:1.0 alpha:1.0] : accent;

    BOOL jitArmed = [[NSUserDefaults standardUserDefaults] boolForKey:kLCATDefaultJITKey];
    NSInteger cols = [[NSUserDefaults standardUserDefaults] integerForKey:kLCATGridColumnsKey];

    UIImageSymbolConfiguration *symCfg = [UIImageSymbolConfiguration configurationWithPointSize:13.0 weight:UIImageSymbolWeightSemibold];
    [_layoutBtn setImage:[UIImage systemImageNamed:(cols == 2 ? @"rectangle.grid.1x2.fill" : @"square.grid.2x2.fill") withConfiguration:symCfg] forState:UIControlStateNormal];

    for (UIButton *b in @[_classicBtn, _themeBtn, _jitBtn, _sortBtn, _layoutBtn]) {
        b.backgroundColor = isDark
            ? [UIColor colorWithWhite:1.0 alpha:0.10]
            : [UIColor colorWithWhite:1.0 alpha:0.55];
        b.layer.borderColor = borderCol.CGColor;
        b.tintColor = primaryTxt;
    }

    if (jitArmed) {
        _jitBtn.backgroundColor = [UIColor colorWithRed:1.0 green:0.68 blue:0.18 alpha:0.28];
        _jitBtn.tintColor = [UIColor systemOrangeColor];
        _jitBtn.layer.borderColor = [UIColor colorWithRed:1.0 green:0.68 blue:0.18 alpha:0.65].CGColor;
    }

    _searchPillBg.backgroundColor = isDark
        ? [UIColor colorWithWhite:1.0 alpha:0.09]
        : [UIColor colorWithWhite:1.0 alpha:0.52];
    _searchPillBg.layer.borderColor = borderCol.CGColor;
    _searchIconView.tintColor = secondaryTxt;
    _searchField.textColor = primaryTxt;
    _searchField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"搜索已安装游戏与应用"
                                                                         attributes:@{NSForegroundColorAttributeName: secondaryTxt}];

    _refreshControl.tintColor = primaryTxt;

    [self rebuildCategoryPills];
    [_collectionView reloadData];
}

- (void)rebuildCategoryPills {
    for (UIView *sub in _categoryScrollView.subviews) {
        [sub removeFromSuperview];
    }

    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSString *selectedCat = [ud stringForKey:kLCATSelectedCategoryKey] ?: @"全部";
    NSArray<NSString *> *customCats = [ud arrayForKey:kLCATCustomCategoriesKey] ?: @[];
    BOOL isDark = LCATIsDarkGlassActive();
    UIColor *accent = LCATPrimaryAccentColor();

    NSMutableArray<NSString *> *cats = [NSMutableArray arrayWithArray:@[@"全部", @"★ 置顶", @"大型游戏", @"模拟器", @"工具"]];
    [cats addObjectsFromArray:customCats];
    [cats addObject:@"+ 分类"];

    CGFloat x = 0;
    for (NSString *cat in cats) {
        BOOL isSelected = [cat isEqualToString:selectedCat];
        UIFont *font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold];
        CGFloat pillW = [cat sizeWithAttributes:@{NSFontAttributeName: font}].width + 24.0;

        UIButton *pill = [UIButton buttonWithType:UIButtonTypeSystem];
        pill.frame = CGRectMake(x, 2, pillW, 28);
        LCATApplyContinuousCorner(pill.layer, 14.0);
        pill.layer.borderWidth = 0.5;

        if (isSelected) {
            // Crisp high-contrast active pill matching 学习面板 Pro's "自动(今/明)" pill
            pill.backgroundColor = isDark ? [UIColor colorWithWhite:0.97 alpha:1.0] : accent;
            pill.layer.borderColor = [UIColor clearColor].CGColor;
            [pill setTitleColor:(isDark ? [UIColor colorWithRed:0.08 green:0.10 blue:0.16 alpha:1.0] : [UIColor whiteColor])
                       forState:UIControlStateNormal];
        } else {
            pill.backgroundColor = isDark
                ? [UIColor colorWithWhite:1.0 alpha:0.09]
                : [UIColor colorWithWhite:1.0 alpha:0.50];
            pill.layer.borderColor = LCATGlassBorderColor().CGColor;
            [pill setTitleColor:LCATSecondaryTextColor() forState:UIControlStateNormal];
        }

        [pill setTitle:cat forState:UIControlStateNormal];
        pill.titleLabel.font = font;
        [pill addTarget:self action:@selector(onCategoryPillTapped:) forControlEvents:UIControlEventTouchUpInside];

        // Allow long-pressing custom categories to delete them
        if ([customCats containsObject:cat]) {
            UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(onCustomCategoryLongPressed:)];
            [pill addGestureRecognizer:lp];
        }

        [_categoryScrollView addSubview:pill];
        x += pillW + 8.0;
    }
    _categoryScrollView.contentSize = CGSizeMake(x, 32);
}

#pragma mark - App Scanning & Filtering

- (void)reloadAppsAndLayout {
    _allApps = [[LCATHostBridge shared] scanInstalledContainerApps];
    [self rebuildCategoryPills];
    [self applyFilterAndSort];
}

- (void)applyFilterAndSort {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSString *selectedCat = [ud stringForKey:kLCATSelectedCategoryKey] ?: @"全部";
    BOOL ascending = [ud boolForKey:kLCATSortAscendingKey];
    NSString *keyword = [[_searchField.text ?: @"" stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] lowercaseString];

    NSMutableArray<LCATAppEntry *> *list = [NSMutableArray array];
    for (LCATAppEntry *app in _allApps) {
        if (keyword.length > 0) {
            NSString *haystack = [[NSString stringWithFormat:@"%@ %@", app.displayName, app.bundleId] lowercaseString];
            if (![haystack containsString:keyword]) continue;
        }
        if ([selectedCat isEqualToString:@"全部"]) {
            [list addObject:app];
        } else if ([selectedCat isEqualToString:@"★ 置顶"]) {
            if (app.isPinned) [list addObject:app];
        } else {
            if ([app.category isEqualToString:selectedCat]) [list addObject:app];
        }
    }

    [list sortUsingComparator:^NSComparisonResult(LCATAppEntry *a, LCATAppEntry *b) {
        if (a.isPinned != b.isPinned) {
            return a.isPinned ? NSOrderedAscending : NSOrderedDescending;
        }
        NSComparisonResult cmp = [a.displayName localizedCaseInsensitiveCompare:b.displayName];
        return ascending ? cmp : -cmp;
    }];

    _filteredApps = list;
    _heroCountPill.text = [NSString stringWithFormat:@"%lu", (unsigned long)_filteredApps.count];
    [_collectionView reloadData];
}

#pragma mark - Button & Gesture Actions

- (void)onPullToRefresh {
    LCATTriggerLightHaptic();
    [self reloadAppsAndLayout];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self->_refreshControl endRefreshing];
    });
}

- (void)toggleClassicMode {
    LCATTriggerSelectionHaptic();
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setBool:![ud boolForKey:kLCATClassicModeKey] forKey:kLCATClassicModeKey];
    [ud synchronize];
    [self updateFrameAndNativeNavBarState];
}

- (void)openThemeStudio {
    LCATTriggerLightHaptic();
    UIViewController *topVC = LCATGetTopViewController(_window.rootViewController);
    [LCATThemeSheetController presentFromViewController:topVC];
}

- (void)onLayoutTapped {
    LCATTriggerSelectionHaptic();
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSInteger cols = [ud integerForKey:kLCATGridColumnsKey];
    [ud setInteger:(cols == 4 ? 2 : 4) forKey:kLCATGridColumnsKey];
    [ud synchronize];

    [self reloadThemeAppearance];
    [UIView transitionWithView:_collectionView
                      duration:0.24
                       options:UIViewAnimationOptionTransitionCrossDissolve
                    animations:^{
        [self->_collectionView reloadData];
    } completion:nil];
}

- (void)onSortTapped {
    LCATTriggerSelectionHaptic();
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setBool:![ud boolForKey:kLCATSortAscendingKey] forKey:kLCATSortAscendingKey];
    [ud synchronize];
    [self applyFilterAndSort];
}

- (void)onJITTapped {
    LCATTriggerMediumHaptic();
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    BOOL nextState = ![ud boolForKey:kLCATDefaultJITKey];
    [ud setBool:nextState forKey:kLCATDefaultJITKey];
    [ud synchronize];
    [self reloadThemeAppearance];
    if (nextState) {
        [[LCATHostBridge shared] triggerHostJITAction];
    }
}

- (void)onSearchChanged {
    [self applyFilterAndSort];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

- (void)onCategoryPillTapped:(UIButton *)sender {
    LCATTriggerSelectionHaptic();
    NSString *title = [sender titleForState:UIControlStateNormal];
    if (!title) return;

    if ([title isEqualToString:@"+ 分类"]) {
        UIViewController *topVC = LCATGetTopViewController(_window.rootViewController);
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"新建自定义分类" message:nil preferredStyle:UIAlertControllerStyleAlert];
        [alert addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull tf) {
            tf.placeholder = @"输入分类名称（如：影音、学习）";
        }];
        [alert addAction:[UIAlertAction actionWithTitle:@"添加" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            NSString *name = [alert.textFields.firstObject.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            if (name.length > 0) {
                NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
                NSMutableArray *cats = [([ud arrayForKey:kLCATCustomCategoriesKey] ?: @[]) mutableCopy];
                if (![cats containsObject:name]) {
                    [cats addObject:name];
                    [ud setObject:cats forKey:kLCATCustomCategoriesKey];
                }
                [ud setObject:name forKey:kLCATSelectedCategoryKey];
                [ud synchronize];
                [self reloadAppsAndLayout];
            }
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
        [topVC presentViewController:alert animated:YES completion:nil];
        return;
    }

    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setObject:title forKey:kLCATSelectedCategoryKey];
    [ud synchronize];
    [self rebuildCategoryPills];
    [self applyFilterAndSort];
}

- (void)onCustomCategoryLongPressed:(UILongPressGestureRecognizer *)lp {
    if (lp.state != UIGestureRecognizerStateBegan) return;
    UIButton *btn = (UIButton *)lp.view;
    NSString *catName = [btn titleForState:UIControlStateNormal];
    if (!catName) return;

    LCATTriggerMediumHaptic();
    UIViewController *topVC = LCATGetTopViewController(_window.rootViewController);
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:[NSString stringWithFormat:@"删除分类「%@」？", catName]
                                                                   message:@"该分类下的应用将自动回到「全部」。"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"删除" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        NSMutableArray *cats = [([ud arrayForKey:kLCATCustomCategoriesKey] ?: @[]) mutableCopy];
        [cats removeObject:catName];
        [ud setObject:cats forKey:kLCATCustomCategoriesKey];
        if ([[ud stringForKey:kLCATSelectedCategoryKey] isEqualToString:catName]) {
            [ud setObject:@"全部" forKey:kLCATSelectedCategoryKey];
        }
        [ud synchronize];
        [self reloadAppsAndLayout];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [topVC presentViewController:alert animated:YES completion:nil];
}

#pragma mark - UICollectionViewDataSource, Delegate & Native Apple UIContextMenu

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return _filteredApps.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    LCATGlassAppCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LCATGlassAppCell" forIndexPath:indexPath];
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    BOOL isBento = ([ud integerForKey:kLCATGridColumnsKey] == 2);
    CGFloat ratio = ([ud objectForKey:kLCATIconRadiusRatioKey] == nil) ? 0.27 : [ud floatForKey:kLCATIconRadiusRatioKey];
    [cell configureWithApp:_filteredApps[indexPath.item] isBentoCard:isBento radiusRatio:ratio];
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    NSInteger cols = [[NSUserDefaults standardUserDefaults] integerForKey:kLCATGridColumnsKey];
    CGFloat width = collectionView.bounds.size.width;
    if (cols == 2) {
        CGFloat itemW = floor((width - 16.0 * 2.0 - 12.0) / 2.0);
        return CGSizeMake(itemW, 78.0);
    } else {
        CGFloat itemW = floor((width - 16.0 * 2.0 - 12.0 * 3.0) / 4.0);
        return CGSizeMake(itemW, 94.0);
    }
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.item >= (NSInteger)_filteredApps.count) return;
    LCATTriggerLightHaptic();
    LCATAppEntry *app = _filteredApps[indexPath.item];
    BOOL useJIT = [[NSUserDefaults standardUserDefaults] boolForKey:kLCATDefaultJITKey];
    [[LCATHostBridge shared] launchContainerApp:app withJIT:useJIT];
}

// Native Apple Peek-and-Pop Frosted Context Menu on Long Press
- (nullable UIContextMenuConfiguration *)collectionView:(UICollectionView *)collectionView
               contextMenuConfigurationForItemAtIndexPath:(NSIndexPath *)indexPath
                                                    point:(CGPoint)point API_AVAILABLE(ios(13.0)) {
    if (indexPath.item >= (NSInteger)_filteredApps.count) return nil;
    LCATAppEntry *app = _filteredApps[indexPath.item];
    __weak typeof(self) weakSelf = self;

    return [UIContextMenuConfiguration configurationWithIdentifier:nil
                                                   previewProvider:nil
                                                    actionProvider:^UIMenu * _Nullable(NSArray<UIMenuElement *> * _Nonnull suggestedActions) {
        UIAction *jitLaunch = [UIAction actionWithTitle:@"以 JIT 模式启动"
                                                  image:[UIImage systemImageNamed:@"bolt.fill"]
                                             identifier:nil
                                                handler:^(__kindof UIAction * _Nonnull action) {
            LCATTriggerMediumHaptic();
            [[LCATHostBridge shared] launchContainerApp:app withJIT:YES];
        }];

        UIAction *pinAction = [UIAction actionWithTitle:(app.isPinned ? @"取消置顶" : @"置顶到最前")
                                                  image:[UIImage systemImageNamed:(app.isPinned ? @"star.slash.fill" : @"star.fill")]
                                             identifier:nil
                                                handler:^(__kindof UIAction * _Nonnull action) {
            LCATTriggerSelectionHaptic();
            NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
            NSMutableArray *pinned = [([ud arrayForKey:kLCATPinnedAppsKey] ?: @[]) mutableCopy];
            if (app.isPinned) {
                [pinned removeObject:app.bundleId];
            } else {
                [pinned addObject:app.bundleId];
            }
            [ud setObject:pinned forKey:kLCATPinnedAppsKey];
            [ud synchronize];
            [weakSelf reloadAppsAndLayout];
        }];

        // Category Submenu
        NSArray<NSString *> *customCats = [[NSUserDefaults standardUserDefaults] arrayForKey:kLCATCustomCategoriesKey] ?: @[];
        NSMutableArray<NSString *> *allCats = [NSMutableArray arrayWithArray:@[@"大型游戏", @"模拟器", @"工具", @"全部"]];
        [allCats addObjectsFromArray:customCats];

        NSMutableArray<UIAction *> *catActions = [NSMutableArray array];
        for (NSString *cat in allCats) {
            UIAction *act = [UIAction actionWithTitle:cat
                                                image:([app.category isEqualToString:cat] ? [UIImage systemImageNamed:@"checkmark"] : nil)
                                           identifier:nil
                                              handler:^(__kindof UIAction * _Nonnull action) {
                LCATTriggerSelectionHaptic();
                NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
                NSMutableDictionary *map = [([ud dictionaryForKey:kLCATAppCategoryMapKey] ?: @{}) mutableCopy];
                map[app.bundleId] = cat;
                [ud setObject:map forKey:kLCATAppCategoryMapKey];
                [ud synchronize];
                [weakSelf reloadAppsAndLayout];
            }];
            [catActions addObject:act];
        }

        UIMenu *moveMenu = [UIMenu menuWithTitle:@"移动到分类"
                                           image:[UIImage systemImageNamed:@"folder"]
                                      identifier:nil
                                         options:0
                                        children:catActions];

        UIAction *copyId = [UIAction actionWithTitle:@"复制 Bundle ID"
                                               image:[UIImage systemImageNamed:@"doc.on.doc"]
                                          identifier:nil
                                             handler:^(__kindof UIAction * _Nonnull action) {
            LCATTriggerLightHaptic();
            [UIPasteboard generalPasteboard].string = app.bundleId ?: @"";
        }];

        return [UIMenu menuWithTitle:app.displayName children:@[jitLaunch, pinAction, moveMenu, copyId]];
    }];
}

@end

//
//  LCATHostBridge.m
//  LCAnimeTheme Apple Frosted Glass Edition (v6)
//

#import "LCATHostBridge.h"
#import <ImageIO/ImageIO.h>

@implementation LCATAppEntry
@end

#pragma mark - Tactile Haptics

void LCATTriggerLightHaptic(void) {
    UIImpactFeedbackGenerator *gen = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [gen prepare];
    [gen impactOccurred];
}

void LCATTriggerMediumHaptic(void) {
    UIImpactFeedbackGenerator *gen = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [gen prepare];
    [gen impactOccurred];
}

void LCATTriggerSelectionHaptic(void) {
    UISelectionFeedbackGenerator *gen = [[UISelectionFeedbackGenerator alloc] init];
    [gen prepare];
    [gen selectionChanged];
}

#pragma mark - Apple Continuous Corner & Adaptive Glass Colors

void LCATApplyContinuousCorner(CALayer *layer, CGFloat radius) {
    layer.cornerRadius = radius;
    if (@available(iOS 13.0, *)) {
        layer.cornerCurve = kCACornerCurveContinuous;
    }
}

BOOL LCATIsDarkGlassActive(void) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    if ([ud objectForKey:kLCATDarkGlassModeKey] == nil) {
        return YES; // Default: Dark frosted glass matching 学习面板 Pro aesthetic
    }
    return [ud boolForKey:kLCATDarkGlassModeKey];
}

UIColor *LCATPrimaryAccentColor(void) {
    NSInteger preset = [[NSUserDefaults standardUserDefaults] integerForKey:kLCATWallpaperPresetKey];
    switch (preset) {
        case 1:  return [UIColor colorWithRed:0.22 green:0.52 blue:0.88 alpha:1.0]; // 苹果雾蓝
        case 2:  return [UIColor colorWithRed:0.18 green:0.66 blue:0.52 alpha:1.0]; // 极光薄荷
        case 3:  return [UIColor colorWithRed:0.84 green:0.44 blue:0.54 alpha:1.0]; // 日落暖霞
        default: return [UIColor colorWithRed:0.32 green:0.58 blue:1.00 alpha:1.0]; // 深空极光蓝
    }
}

UIColor *LCATPrimaryTextColor(void) {
    return LCATIsDarkGlassActive()
        ? [UIColor colorWithWhite:0.98 alpha:1.0]
        : [UIColor colorWithRed:0.10 green:0.12 blue:0.16 alpha:1.0];
}

UIColor *LCATSecondaryTextColor(void) {
    return LCATIsDarkGlassActive()
        ? [UIColor colorWithWhite:0.78 alpha:0.92]
        : [UIColor colorWithRed:0.32 green:0.36 blue:0.44 alpha:0.90];
}

UIColor *LCATGlassBorderColor(void) {
    return LCATIsDarkGlassActive()
        ? [UIColor colorWithWhite:1.0 alpha:0.20]
        : [UIColor colorWithWhite:1.0 alpha:0.65];
}

UIBlurEffectStyle LCATCardBlurStyle(void) {
    return LCATIsDarkGlassActive()
        ? UIBlurEffectStyleSystemUltraThinMaterialDark
        : UIBlurEffectStyleSystemUltraThinMaterialLight;
}

#pragma mark - Window & App-Tab ViewController Finders

UIWindow * _Nullable LCATGetActiveKeyWindow(void) {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] &&
            scene.activationState == UISceneActivationStateForegroundActive) {
            UIWindowScene *ws = (UIWindowScene *)scene;
            for (UIWindow *w in ws.windows) {
                if (w.isKeyWindow) return w;
            }
            if (ws.windows.firstObject) return ws.windows.firstObject;
        }
    }
    return nil;
}

UIViewController * _Nullable LCATGetTopViewController(UIViewController * _Nullable root) {
    if (!root) return nil;
    while (root.presentedViewController) {
        root = root.presentedViewController;
    }
    if ([root isKindOfClass:[UINavigationController class]]) {
        return LCATGetTopViewController(((UINavigationController *)root).visibleViewController);
    }
    if ([root isKindOfClass:[UITabBarController class]]) {
        return LCATGetTopViewController(((UITabBarController *)root).selectedViewController);
    }
    return root;
}

UITabBarController * _Nullable LCATFindTabBarController(UIViewController * _Nullable vc) {
    if (!vc) return nil;
    if ([vc isKindOfClass:[UITabBarController class]]) {
        return (UITabBarController *)vc;
    }
    for (UIViewController *child in vc.childViewControllers) {
        UITabBarController *found = LCATFindTabBarController(child);
        if (found) return found;
    }
    return nil;
}

UIViewController * _Nullable LCATFindAppTabRootVC(UITabBarController * _Nullable tabVC) {
    if (!tabVC || tabVC.viewControllers.count == 0) return nil;

    NSArray<UIViewController *> *vcs = tabVC.viewControllers;
    NSArray<UITabBarItem *> *items = tabVC.tabBar.items;

    // 1. Exact title match ("App" / "Apps" / "应用" / "程序")
    for (NSUInteger i = 0; i < vcs.count; i++) {
        NSString *t1 = vcs[i].tabBarItem.title ?: @"";
        NSString *t2 = (i < items.count) ? (items[i].title ?: @"") : @"";
        for (NSString *t in @[t1, t2]) {
            if ([t isEqualToString:@"App"] ||
                [t isEqualToString:@"Apps"] ||
                [t isEqualToString:@"应用"] ||
                [t isEqualToString:@"程序"]) {
                return vcs[i];
            }
        }
    }

    // 2. Fallback by tab count:
    // 4-tab layout: [0: 源, 1: App, 2: 模块, 3: 设置] -> index 1
    // 3-tab layout: [0: App, 1: 模块, 2: 设置] -> index 0
    NSUInteger fallbackIndex = (vcs.count >= 4) ? 1 : 0;
    return (fallbackIndex < vcs.count) ? vcs[fallbackIndex] : vcs.firstObject;
}

UINavigationController * _Nullable LCATFindNavigationControllerInVC(UIViewController * _Nullable vc) {
    if (!vc) return nil;
    if ([vc isKindOfClass:[UINavigationController class]]) {
        return (UINavigationController *)vc;
    }
    for (UIViewController *child in vc.childViewControllers) {
        UINavigationController *found = LCATFindNavigationControllerInVC(child);
        if (found) return found;
    }
    return nil;
}

#pragma mark - Wallpaper Storage Helpers

NSString *LCATWallpaperDocumentsPath(void) {
    NSArray<NSString *> *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *base = docs.firstObject ?: NSTemporaryDirectory();
    return [base stringByAppendingPathComponent:kLCATWallpaperFilename];
}

BOOL LCATHasCustomWallpaperFile(void) {
    return [[NSFileManager defaultManager] fileExistsAtPath:LCATWallpaperDocumentsPath()];
}

UIImage * _Nullable LCATLoadSavedWallpaperImage(void) {
    NSData *data = [NSData dataWithContentsOfFile:LCATWallpaperDocumentsPath()];
    if (!data || data.length == 0) return nil;

    CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef)data, NULL);
    if (!source) return [UIImage imageWithData:data];

    size_t count = CGImageSourceGetCount(source);
    if (count <= 1) {
        CFRelease(source);
        return [UIImage imageWithData:data];
    }

    NSMutableArray<UIImage *> *frames = [NSMutableArray arrayWithCapacity:count];
    NSTimeInterval duration = 0.0;
    for (size_t i = 0; i < count; i++) {
        CGImageRef cgImg = CGImageSourceCreateImageAtIndex(source, i, NULL);
        if (!cgImg) continue;
        NSTimeInterval delay = 0.1;
        CFDictionaryRef props = CGImageSourceCopyPropertiesAtIndex(source, i, NULL);
        if (props) {
            CFDictionaryRef gif = CFDictionaryGetValue(props, kCGImagePropertyGIFDictionary);
            if (gif) {
                NSNumber *unclamped = (__bridge NSNumber *)CFDictionaryGetValue(gif, kCGImagePropertyGIFUnclampedDelayTime);
                NSNumber *d = (__bridge NSNumber *)CFDictionaryGetValue(gif, kCGImagePropertyGIFDelayTime);
                double v = (unclamped && unclamped.doubleValue > 0) ? unclamped.doubleValue : d.doubleValue;
                if (v > 0.011) delay = v;
            }
            CFRelease(props);
        }
        duration += delay;
        [frames addObject:[UIImage imageWithCGImage:cgImg]];
        CGImageRelease(cgImg);
    }
    CFRelease(source);
    if (frames.count == 0) return [UIImage imageWithData:data];
    return [UIImage animatedImageWithImages:frames duration:(duration > 0 ? duration : frames.count * 0.1)];
}

#pragma mark - LCATHostBridge Implementation

@implementation LCATHostBridge

+ (instancetype)shared {
    static LCATHostBridge *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[LCATHostBridge alloc] init];
    });
    return inst;
}

- (NSArray<LCATAppEntry *> *)scanInstalledContainerApps {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSArray<NSString *> *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *appsDir = [docs.firstObject stringByAppendingPathComponent:@"Applications"];

    NSMutableArray<LCATAppEntry *> *results = [NSMutableArray array];
    NSArray<NSString *> *entries = [fm contentsOfDirectoryAtPath:appsDir error:nil];
    if (!entries) return results;

    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSArray<NSString *> *pinnedList = [ud arrayForKey:kLCATPinnedAppsKey] ?: @[];
    NSDictionary<NSString *, NSString *> *catMap = [ud dictionaryForKey:kLCATAppCategoryMapKey] ?: @{};

    for (NSString *entry in entries) {
        if (![entry hasSuffix:@".app"]) continue;
        NSString *appFolder = [appsDir stringByAppendingPathComponent:entry];
        NSString *plistPath = [appFolder stringByAppendingPathComponent:@"Info.plist"];
        NSDictionary *info = [NSDictionary dictionaryWithContentsOfFile:plistPath];
        if (!info) continue;

        NSString *bundleId = info[@"CFBundleIdentifier"] ?: entry;
        NSString *name = info[@"CFBundleDisplayName"] ?: info[@"CFBundleName"] ?: [entry stringByDeletingPathExtension];
        NSString *ver = info[@"CFBundleShortVersionString"] ?: info[@"CFBundleVersion"] ?: @"1.0";

        LCATAppEntry *item = [[LCATAppEntry alloc] init];
        item.bundleId = bundleId;
        item.displayName = name;
        item.versionString = ver;
        item.folderPath = appFolder;
        item.isPinned = [pinnedList containsObject:bundleId] || [pinnedList containsObject:entry];
        item.iconImage = [self loadIconForAppFolder:appFolder infoDict:info];

        if (catMap[bundleId]) {
            item.category = catMap[bundleId];
        } else {
            item.category = [self inferCategoryForAppName:name bundleId:bundleId];
        }

        [results addObject:item];
    }

    return results;
}

- (nullable UIImage *)loadIconForAppFolder:(NSString *)appFolder infoDict:(NSDictionary *)info {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSMutableArray<NSString *> *candidates = [NSMutableArray array];

    NSDictionary *iconsDict = info[@"CFBundleIcons"];
    NSDictionary *primaryIcon = iconsDict[@"CFBundlePrimaryIcon"];
    NSArray<NSString *> *iconFiles = primaryIcon[@"CFBundleIconFiles"];
    if ([iconFiles isKindOfClass:[NSArray class]]) {
        for (NSString *prefix in iconFiles.reverseObjectEnumerator) {
            [candidates addObject:[NSString stringWithFormat:@"%@@3x.png", prefix]];
            [candidates addObject:[NSString stringWithFormat:@"%@@2x.png", prefix]];
            [candidates addObject:[NSString stringWithFormat:@"%@.png", prefix]];
        }
    }
    [candidates addObjectsFromArray:@[@"AppIcon60x60@3x.png", @"AppIcon60x60@2x.png", @"AppIcon76x76@2x~ipad.png", @"Icon.png"]];

    for (NSString *fileName in candidates) {
        NSString *fullPath = [appFolder stringByAppendingPathComponent:fileName];
        if ([fm fileExistsAtPath:fullPath]) {
            UIImage *img = [UIImage imageWithContentsOfFile:fullPath];
            if (img) return img;
        }
    }

    // Fallback: pick highest-resolution AppIcon*.png in bundle folder
    NSArray<NSString *> *files = [fm contentsOfDirectoryAtPath:appFolder error:nil];
    NSString *bestFile = nil;
    unsigned long long bestSize = 0;
    for (NSString *f in files) {
        if (([f hasPrefix:@"AppIcon"] || [f hasPrefix:@"Icon"]) && [f hasSuffix:@".png"]) {
            NSString *p = [appFolder stringByAppendingPathComponent:f];
            NSDictionary *attrs = [fm attributesOfItemAtPath:p error:nil];
            unsigned long long sz = [attrs fileSize];
            if (sz > bestSize) {
                bestSize = sz;
                bestFile = p;
            }
        }
    }
    if (bestFile) {
        return [UIImage imageWithContentsOfFile:bestFile];
    }

    // Last resort: check bundle Assets.car via NSBundle
    NSBundle *appBundle = [NSBundle bundleWithPath:appFolder];
    if (appBundle) {
        UIImage *assetIcon = [UIImage imageNamed:@"AppIcon" inBundle:appBundle compatibleWithTraitCollection:nil];
        if (assetIcon) return assetIcon;
    }
    return nil;
}

- (NSString *)inferCategoryForAppName:(NSString *)name bundleId:(NSString *)bundleId {
    NSString *lower = [[NSString stringWithFormat:@"%@ %@", name, bundleId] lowercaseString];
    if ([lower containsString:@"delta"] || [lower containsString:@"ppsspp"] ||
        [lower containsString:@"emu"] || [lower containsString:@"kirikiroid"] ||
        [lower containsString:@"3ds"] || [lower containsString:@"dolphin"]) {
        return @"模拟器";
    }
    if ([lower containsString:@"troll"] || [lower containsString:@"decrypt"] ||
        [lower containsString:@"解密"] || [lower containsString:@"camera"] ||
        [lower containsString:@"面板"] || [lower containsString:@"tool"] ||
        [lower containsString:@"ipadn"]) {
        return @"工具";
    }
    if ([lower containsString:@"game"] || [lower containsString:@"genshin"] ||
        [lower containsString:@"honkai"] || [lower containsString:@"pubg"]) {
        return @"大型游戏";
    }
    return @"全部";
}

- (void)launchContainerApp:(LCATAppEntry *)app withJIT:(BOOL)enableJIT {
    if (!app) return;
    NSString *folderName = [app.folderPath lastPathComponent];
    NSString *encoded = [folderName stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *urlStr = enableJIT
        ? [NSString stringWithFormat:@"livecontainer://livecontainer-launch?bundle-name=%@&jit=1", encoded]
        : [NSString stringWithFormat:@"livecontainer://livecontainer-launch?bundle-name=%@", encoded];

    NSURL *url = [NSURL URLWithString:urlStr];
    if (url) {
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
    }
}

- (void)triggerHostJITAction {
    NSURL *jitURL = [NSURL URLWithString:@"livecontainer://enable-jit"];
    if (jitURL && [[UIApplication sharedApplication] canOpenURL:jitURL]) {
        [[UIApplication sharedApplication] openURL:jitURL options:@{} completionHandler:nil];
    }
}

@end

//
//  LCATSharedConfig.h
//  LCAnimeTheme Apple Frosted Glass Edition (v6)
//
//  Architecture Guarantees:
//  1. Mounted directly inside the "App" tab's own ViewController / NavigationController (below navigationBar).
//     Architecturally IMPOSSIBLE to ever cover "源" (Sources), "模块" (Tweaks), or "设置" (Settings).
//  2. Full-bleed opaque + frosted glass backdrop inside the App tab overlay so underlying native SwiftUI
//     title/search/icons NEVER bleed through or ghost.
//  3. Native Apple continuous squircle corners (kCACornerCurveContinuous), multi-layer frosted glass,
//     interactive bottom sheet (UISheetPresentationController) with real-time sliders, native ContextMenu,
//     pull-to-refresh, and zero conflict with standalone LC120FPSBoost modules.
//

#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>

NS_ASSUME_NONNULL_BEGIN

// UserDefaults keys (isolated v6 namespace)
static NSString * const kLCATClassicModeKey          = @"LCAT_GlassV6_ClassicMode";
static NSString * const kLCATGridColumnsKey          = @"LCAT_GlassV6_GridColumns";      // 4 = 4-col icons, 2 = 2-col Bento glass cards
static NSString * const kLCATSortAscendingKey        = @"LCAT_GlassV6_SortAsc";
static NSString * const kLCATSelectedCategoryKey     = @"LCAT_GlassV6_SelectedCategory";
static NSString * const kLCATCustomCategoriesKey     = @"LCAT_GlassV6_CustomCategories";
static NSString * const kLCATPinnedAppsKey           = @"LCAT_GlassV6_PinnedApps";
static NSString * const kLCATAppCategoryMapKey       = @"LCAT_GlassV6_AppCategoryMap";
static NSString * const kLCATDefaultJITKey           = @"LCAT_GlassV6_DefaultJIT";

// Visual & Wallpaper keys
static NSString * const kLCATWallpaperPresetKey      = @"LCAT_GlassV6_WallpaperPreset";  // 0: 深空极光(学习面板暗色玻璃), 1: 苹果雾蓝, 2: 极光薄荷, 3: 日落暖霞
static NSString * const kLCATDarkGlassModeKey        = @"LCAT_GlassV6_DarkGlass";        // YES = Dark frosted glass (IMG_1988 style), NO = Light frosted glass
static NSString * const kLCATBlurIntensityKey        = @"LCAT_GlassV6_BlurIntensity";    // 0.0 .. 1.0 (default 0.72)
static NSString * const kLCATIconRadiusRatioKey      = @"LCAT_GlassV6_IconRadiusRatio";  // 0.18 .. 0.34 (default 0.27 ultra-round squircle)
static NSString * const kLCATSakuraEnabledKey        = @"LCAT_GlassV6_SakuraEnabled";    // default NO for clean Apple look
static NSString * const kLCATWallpaperFilename       = @"LCAT_CustomWallpaper_v6.dat";

// Notifications
static NSString * const kLCATThemeDidChangeNotification = @"LCATThemeDidChangeNotification_v6";
static NSString * const kLCATAppsNeedReloadNotification = @"LCATAppsNeedReloadNotification_v6";

@interface LCATAppEntry : NSObject
@property (nonatomic, copy) NSString *bundleId;
@property (nonatomic, copy) NSString *displayName;
@property (nonatomic, copy, nullable) NSString *versionString;
@property (nonatomic, copy) NSString *folderPath;
@property (nonatomic, strong, nullable) UIImage *iconImage;
@property (nonatomic, copy) NSString *category;
@property (nonatomic, assign) BOOL isPinned;
@end

// Shared helpers
UIWindow * _Nullable LCATGetActiveKeyWindow(void);
UIViewController * _Nullable LCATGetTopViewController(UIViewController * _Nullable root);
UITabBarController * _Nullable LCATFindTabBarController(UIViewController * _Nullable vc);
UIViewController * _Nullable LCATFindAppTabRootVC(UITabBarController * _Nullable tabVC);
UINavigationController * _Nullable LCATFindNavigationControllerInVC(UIViewController * _Nullable vc);

NSString *LCATWallpaperDocumentsPath(void);
UIImage * _Nullable LCATLoadSavedWallpaperImage(void);
BOOL LCATHasCustomWallpaperFile(void);

// Tactile haptics
void LCATTriggerLightHaptic(void);
void LCATTriggerMediumHaptic(void);
void LCATTriggerSelectionHaptic(void);

// Styling helpers
void LCATApplyContinuousCorner(CALayer *layer, CGFloat radius);
BOOL LCATIsDarkGlassActive(void);
UIColor *LCATPrimaryAccentColor(void);
UIColor *LCATPrimaryTextColor(void);
UIColor *LCATSecondaryTextColor(void);
UIColor *LCATGlassBorderColor(void);
UIBlurEffectStyle LCATCardBlurStyle(void);

NS_ASSUME_NONNULL_END

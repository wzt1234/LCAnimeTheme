//
//  LCATAppDesktopOverlay.h
//  Mounted strictly inside the "App" tab container (below UINavigationBar, below UITabBar):
//  - Zero bleed onto "源" (Sources), "模块" (Tweaks), or "设置" (Settings)
//  - Zero icon ghosting (opaque+frosted LCATWallpaperCanvasView fills entire App tab behind our UI)
//  - Apple continuous squircle corners, Bento frosted cards, native UIContextMenu long-press, pull-to-refresh.
//

#import "LCATSharedConfig.h"

NS_ASSUME_NONNULL_BEGIN

@interface LCATAppDesktopOverlay : NSObject

+ (instancetype)shared;
- (void)attachToWindow:(UIWindow *)window;
- (void)reloadThemeAppearance;
- (void)reloadAppsAndLayout;

@end

NS_ASSUME_NONNULL_END

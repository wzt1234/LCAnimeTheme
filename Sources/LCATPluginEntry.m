//
//  LCATPluginEntry.m
//  LCAnimeTheme Apple Frosted Glass Edition (v6)
//

#import "LCATSharedConfig.h"
#import "LCATAppDesktopOverlay.h"

static void LCATBootstrapOnScene(UIWindowScene *ws) {
    if (!ws) return;
    UIWindow *target = nil;
    for (UIWindow *w in ws.windows) {
        if (w.isKeyWindow) { target = w; break; }
    }
    if (!target) target = ws.windows.firstObject;
    if (target) {
        [[LCATAppDesktopOverlay shared] attachToWindow:target];
    }
}

__attribute__((constructor))
static void LCAnimeThemeAppleGlassV6Entry(void) {
    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];

    [nc addObserverForName:UISceneDidActivateNotification
                    object:nil
                     queue:[NSOperationQueue mainQueue]
                usingBlock:^(NSNotification * _Nonnull note) {
        if ([note.object isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *ws = (UIWindowScene *)note.object;
            // Attach immediately and retry once after SwiftUI finishes building its TabView tree
            LCATBootstrapOnScene(ws);
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.45 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                LCATBootstrapOnScene(ws);
            });
        }
    }];

    [nc addObserverForName:kLCATThemeDidChangeNotification
                    object:nil
                     queue:[NSOperationQueue mainQueue]
                usingBlock:^(NSNotification * _Nonnull note) {
        [[LCATAppDesktopOverlay shared] reloadThemeAppearance];
    }];

    [nc addObserverForName:kLCATAppsNeedReloadNotification
                    object:nil
                     queue:[NSOperationQueue mainQueue]
                usingBlock:^(NSNotification * _Nonnull note) {
        [[LCATAppDesktopOverlay shared] reloadAppsAndLayout];
    }];
}

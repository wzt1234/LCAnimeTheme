//
//  LCATThemeSheetController.h
//  Native iOS Frosted Glass Bottom Sheet Studio (UISheetPresentationController):
//  Replaces clunky alert menus with visual wallpaper swatches, real-time blur & icon-roundness sliders,
//  and instant dark/light glass toggles.
//

#import "LCATSharedConfig.h"

NS_ASSUME_NONNULL_BEGIN

@interface LCATThemeSheetController : UIViewController

+ (void)presentFromViewController:(UIViewController *)presentingVC;

@end

NS_ASSUME_NONNULL_END

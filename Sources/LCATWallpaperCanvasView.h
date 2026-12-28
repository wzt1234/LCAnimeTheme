//
//  LCATWallpaperCanvasView.h
//  Self-contained full-bleed opaque wallpaper + ambient mesh orbs + live frosted glass canvas.
//  Mounted inside the App-tab container so underlying native SwiftUI icons NEVER show through.
//

#import "LCATSharedConfig.h"
#import <PhotosUI/PhotosUI.h>

NS_ASSUME_NONNULL_BEGIN

@interface LCATWallpaperCanvasView : UIView

- (void)reloadAppearance;

@end

@interface LCATWallpaperPickerHelper : NSObject <PHPickerViewControllerDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate>

+ (instancetype)shared;
- (void)presentPhotoPickerFromViewController:(UIViewController *)vc;
- (void)clearSavedWallpaper;

@end

NS_ASSUME_NONNULL_END

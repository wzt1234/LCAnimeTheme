//
//  LCATWallpaperCanvasView.m
//  LCAnimeTheme Apple Frosted Glass Edition (v6)
//

#import "LCATWallpaperCanvasView.h"
#import <PhotosUI/PhotosUI.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

@implementation LCATWallpaperCanvasView {
    CAGradientLayer    *_baseGradient;
    CAGradientLayer    *_orbTopRight;
    CAGradientLayer    *_orbBottomLeft;
    UIImageView        *_customImageView;
    UIVisualEffectView *_frostedBlurView;
    UIView             *_dimTintView;
    CAEmitterLayer     *_sakuraEmitter;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.userInteractionEnabled = NO;
        self.clipsToBounds = YES;
        // Solid opaque base so underlying native views NEVER bleed through
        self.backgroundColor = [UIColor colorWithRed:0.06 green:0.09 blue:0.15 alpha:1.0];

        _baseGradient = [CAGradientLayer layer];
        _baseGradient.startPoint = CGPointMake(0.1, 0.0);
        _baseGradient.endPoint = CGPointMake(0.9, 1.0);
        [self.layer addSublayer:_baseGradient];

        // Soft Apple-style radial ambient orbs for rich mesh wallpaper depth
        _orbTopRight = [CAGradientLayer layer];
        _orbTopRight.type = kCAGradientLayerRadial;
        _orbTopRight.startPoint = CGPointMake(0.5, 0.5);
        _orbTopRight.endPoint = CGPointMake(1.0, 1.0);
        [self.layer addSublayer:_orbTopRight];

        _orbBottomLeft = [CAGradientLayer layer];
        _orbBottomLeft.type = kCAGradientLayerRadial;
        _orbBottomLeft.startPoint = CGPointMake(0.5, 0.5);
        _orbBottomLeft.endPoint = CGPointMake(1.0, 1.0);
        [self.layer addSublayer:_orbBottomLeft];

        _customImageView = [[UIImageView alloc] initWithFrame:self.bounds];
        _customImageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        _customImageView.contentMode = UIViewContentModeScaleAspectFill;
        _customImageView.clipsToBounds = YES;
        [self addSubview:_customImageView];

        _frostedBlurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark]];
        _frostedBlurView.frame = self.bounds;
        _frostedBlurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self addSubview:_frostedBlurView];

        _dimTintView = [[UIView alloc] initWithFrame:self.bounds];
        _dimTintView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        _dimTintView.backgroundColor = [UIColor clearColor];
        [self addSubview:_dimTintView];

        [self reloadAppearance];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGRect b = self.bounds;
    _baseGradient.frame = b;
    _orbTopRight.frame = CGRectMake(b.size.width * 0.25, -b.size.height * 0.12, b.size.width * 0.95, b.size.width * 0.95);
    _orbBottomLeft.frame = CGRectMake(-b.size.width * 0.30, b.size.height * 0.45, b.size.width * 0.95, b.size.width * 0.95);
    if (_sakuraEmitter) {
        _sakuraEmitter.emitterPosition = CGPointMake(b.size.width * 0.5, -10);
        _sakuraEmitter.emitterSize = CGSizeMake(b.size.width, 1);
    }
}

- (void)reloadAppearance {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSInteger preset = [ud integerForKey:kLCATWallpaperPresetKey];
    BOOL isDarkGlass = LCATIsDarkGlassActive();
    CGFloat blurIntensity = ([ud objectForKey:kLCATBlurIntensityKey] == nil) ? 0.65 : [ud floatForKey:kLCATBlurIntensityKey];
    BOOL sakura = [ud boolForKey:kLCATSakuraEnabledKey];

    // 1. Apply Apple native ambient mesh wallpaper palette
    switch (preset) {
        case 1: { // 苹果雾蓝 (iOS Mist Blue)
            self.backgroundColor = [UIColor colorWithRed:0.86 green:0.91 blue:0.97 alpha:1.0];
            _baseGradient.colors = @[
                (__bridge id)[UIColor colorWithRed:0.90 green:0.94 blue:0.99 alpha:1.0].CGColor,
                (__bridge id)[UIColor colorWithRed:0.78 green:0.86 blue:0.96 alpha:1.0].CGColor
            ];
            _orbTopRight.colors = @[
                (__bridge id)[UIColor colorWithRed:0.55 green:0.76 blue:0.98 alpha:0.45].CGColor,
                (__bridge id)[UIColor clearColor].CGColor
            ];
            _orbBottomLeft.colors = @[
                (__bridge id)[UIColor colorWithRed:0.74 green:0.68 blue:0.96 alpha:0.35].CGColor,
                (__bridge id)[UIColor clearColor].CGColor
            ];
            break;
        }
        case 2: { // 极光薄荷 (Fresh Sage Mint)
            self.backgroundColor = [UIColor colorWithRed:0.85 green:0.94 blue:0.90 alpha:1.0];
            _baseGradient.colors = @[
                (__bridge id)[UIColor colorWithRed:0.88 green:0.96 blue:0.93 alpha:1.0].CGColor,
                (__bridge id)[UIColor colorWithRed:0.75 green:0.89 blue:0.84 alpha:1.0].CGColor
            ];
            _orbTopRight.colors = @[
                (__bridge id)[UIColor colorWithRed:0.42 green:0.84 blue:0.72 alpha:0.38].CGColor,
                (__bridge id)[UIColor clearColor].CGColor
            ];
            _orbBottomLeft.colors = @[
                (__bridge id)[UIColor colorWithRed:0.52 green:0.78 blue:0.92 alpha:0.32].CGColor,
                (__bridge id)[UIColor clearColor].CGColor
            ];
            break;
        }
        case 3: { // 日落暖霞 (Apple Sunset Aurora)
            self.backgroundColor = [UIColor colorWithRed:0.95 green:0.88 blue:0.88 alpha:1.0];
            _baseGradient.colors = @[
                (__bridge id)[UIColor colorWithRed:0.98 green:0.90 blue:0.88 alpha:1.0].CGColor,
                (__bridge id)[UIColor colorWithRed:0.88 green:0.83 blue:0.94 alpha:1.0].CGColor
            ];
            _orbTopRight.colors = @[
                (__bridge id)[UIColor colorWithRed:0.98 green:0.66 blue:0.58 alpha:0.40].CGColor,
                (__bridge id)[UIColor clearColor].CGColor
            ];
            _orbBottomLeft.colors = @[
                (__bridge id)[UIColor colorWithRed:0.74 green:0.60 blue:0.96 alpha:0.36].CGColor,
                (__bridge id)[UIColor clearColor].CGColor
            ];
            break;
        }
        default: { // 0: 深空极光 (Midnight Glass - matches 学习面板 Pro)
            self.backgroundColor = [UIColor colorWithRed:0.06 green:0.09 blue:0.15 alpha:1.0];
            _baseGradient.colors = @[
                (__bridge id)[UIColor colorWithRed:0.06 green:0.09 blue:0.16 alpha:1.0].CGColor,
                (__bridge id)[UIColor colorWithRed:0.10 green:0.14 blue:0.24 alpha:1.0].CGColor,
                (__bridge id)[UIColor colorWithRed:0.07 green:0.10 blue:0.18 alpha:1.0].CGColor
            ];
            _orbTopRight.colors = @[
                (__bridge id)[UIColor colorWithRed:0.20 green:0.44 blue:0.92 alpha:0.36].CGColor,
                (__bridge id)[UIColor clearColor].CGColor
            ];
            _orbBottomLeft.colors = @[
                (__bridge id)[UIColor colorWithRed:0.44 green:0.26 blue:0.78 alpha:0.30].CGColor,
                (__bridge id)[UIColor clearColor].CGColor
            ];
            break;
        }
    }

    // 2. Load Custom Photo / GIF Wallpaper if user imported one
    UIImage *wp = LCATLoadSavedWallpaperImage();
    if (wp) {
        _customImageView.image = wp;
        _customImageView.hidden = NO;
    } else {
        _customImageView.image = nil;
        _customImageView.hidden = YES;
    }

    // 3. Apply live Frosted Glass intensity (0.0 = crystal clear HD, 1.0 = rich frosted blur)
    if (blurIntensity <= 0.02) {
        _frostedBlurView.hidden = YES;
        _dimTintView.backgroundColor = isDarkGlass
            ? [UIColor colorWithWhite:0.0 alpha:(wp ? 0.22 : 0.0)]
            : [UIColor clearColor];
    } else {
        _frostedBlurView.hidden = NO;
        UIBlurEffectStyle style = isDarkGlass
            ? (blurIntensity > 0.72 ? UIBlurEffectStyleSystemThinMaterialDark : UIBlurEffectStyleSystemUltraThinMaterialDark)
            : (blurIntensity > 0.72 ? UIBlurEffectStyleSystemThinMaterialLight : UIBlurEffectStyleSystemUltraThinMaterialLight);
        _frostedBlurView.effect = [UIBlurEffect effectWithStyle:style];
        _frostedBlurView.alpha = wp ? MIN(1.0, blurIntensity) : MIN(0.55, blurIntensity * 0.65);
        _dimTintView.backgroundColor = (isDarkGlass && wp)
            ? [UIColor colorWithRed:0.05 green:0.07 blue:0.13 alpha:0.18]
            : [UIColor clearColor];
    }

    [self updateSakura:sakura];
}

- (void)updateSakura:(BOOL)enabled {
    if (!enabled) {
        [_sakuraEmitter removeFromSuperlayer];
        _sakuraEmitter = nil;
        return;
    }
    if (_sakuraEmitter) return;

    UIGraphicsBeginImageContextWithOptions(CGSizeMake(14, 14), NO, 0);
    UIBezierPath *petal = [UIBezierPath bezierPath];
    [petal moveToPoint:CGPointMake(7, 1)];
    [petal addQuadCurveToPoint:CGPointMake(7, 13) controlPoint:CGPointMake(14, 5)];
    [petal addQuadCurveToPoint:CGPointMake(7, 1) controlPoint:CGPointMake(0, 5)];
    [[UIColor colorWithRed:1.0 green:0.78 blue:0.88 alpha:0.78] setFill];
    [petal fill];
    UIImage *petalImg = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    CAEmitterLayer *emitter = [CAEmitterLayer layer];
    emitter.emitterPosition = CGPointMake(self.bounds.size.width * 0.5, -10);
    emitter.emitterSize = CGSizeMake(self.bounds.size.width, 1);
    emitter.emitterShape = kCAEmitterLayerLine;

    CAEmitterCell *cell = [CAEmitterCell emitterCell];
    cell.contents = (__bridge id)petalImg.CGImage;
    cell.birthRate = 1.6;
    cell.lifetime = 14.0;
    cell.velocity = 26.0;
    cell.velocityRange = 12.0;
    cell.yAcceleration = 5.0;
    cell.xAcceleration = 3.0;
    cell.emissionRange = M_PI * 0.25;
    cell.spin = 0.5;
    cell.spinRange = 1.0;
    cell.scale = 0.50;
    cell.scaleRange = 0.20;
    cell.alphaSpeed = -0.05;

    emitter.emitterCells = @[cell];
    [self.layer addSublayer:emitter];
    _sakuraEmitter = emitter;
}

@end

#pragma mark - LCATWallpaperPickerHelper

@implementation LCATWallpaperPickerHelper

+ (instancetype)shared {
    static LCATWallpaperPickerHelper *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[LCATWallpaperPickerHelper alloc] init];
    });
    return inst;
}

- (void)presentPhotoPickerFromViewController:(UIViewController *)vc {
    if (!vc) return;
    if (@available(iOS 14.0, *)) {
        PHPickerConfiguration *config = [[PHPickerConfiguration alloc] init];
        config.selectionLimit = 1;
        config.filter = [PHPickerFilter imagesFilter];
        PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:config];
        picker.delegate = self;
        [vc presentViewController:picker animated:YES completion:nil];
    } else {
        UIImagePickerController *picker = [[UIImagePickerController alloc] init];
        picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
        picker.delegate = self;
        [vc presentViewController:picker animated:YES completion:nil];
    }
}

- (void)saveRawWallpaperData:(NSData *)data {
    if (!data || data.length == 0) return;
    if ([data writeToFile:LCATWallpaperDocumentsPath() atomically:YES]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            LCATTriggerMediumHaptic();
            [[NSNotificationCenter defaultCenter] postNotificationName:kLCATThemeDidChangeNotification object:nil];
        });
    }
}

- (void)clearSavedWallpaper {
    [[NSFileManager defaultManager] removeItemAtPath:LCATWallpaperDocumentsPath() error:nil];
    LCATTriggerLightHaptic();
    [[NSNotificationCenter defaultCenter] postNotificationName:kLCATThemeDidChangeNotification object:nil];
}

- (void)picker:(PHPickerViewController *)picker didFinishPicking:(NSArray<PHPickerResult *> *)results API_AVAILABLE(ios(14.0)) {
    [picker dismissViewControllerAnimated:YES completion:nil];
    PHPickerResult *item = results.firstObject;
    if (!item) return;

    NSItemProvider *provider = item.itemProvider;
    NSString *gifId = UTTypeGIF.identifier;
    NSString *imgId = UTTypeImage.identifier;

    if ([provider hasItemConformingToTypeIdentifier:gifId]) {
        [provider loadDataRepresentationForTypeIdentifier:gifId completionHandler:^(NSData * _Nullable data, NSError * _Nullable error) {
            if (data) [self saveRawWallpaperData:data];
        }];
    } else if ([provider hasItemConformingToTypeIdentifier:imgId]) {
        [provider loadDataRepresentationForTypeIdentifier:imgId completionHandler:^(NSData * _Nullable data, NSError * _Nullable error) {
            if (data) [self saveRawWallpaperData:data];
        }];
    } else if ([provider canLoadObjectOfClass:[UIImage class]]) {
        [provider loadObjectOfClass:[UIImage class] completionHandler:^(__kindof id<NSItemProviderReading> _Nullable obj, NSError * _Nullable error) {
            if ([obj isKindOfClass:[UIImage class]]) {
                [self saveRawWallpaperData:UIImagePNGRepresentation((UIImage *)obj)];
            }
        }];
    }
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info {
    [picker dismissViewControllerAnimated:YES completion:nil];
    UIImage *img = info[UIImagePickerControllerOriginalImage];
    if (img) [self saveRawWallpaperData:UIImagePNGRepresentation(img)];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

@end

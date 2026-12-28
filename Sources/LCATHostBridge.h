//
//  LCATHostBridge.h
//  Clean host integration: container scanning, icon extraction, livecontainer:// launch & JIT bridge.
//  Zero global UIView background swizzling so other tabs ("源", "模块", "设置") stay 100% native.
//

#import "LCATSharedConfig.h"

NS_ASSUME_NONNULL_BEGIN

@interface LCATHostBridge : NSObject

+ (instancetype)shared;
- (NSArray<LCATAppEntry *> *)scanInstalledContainerApps;
- (void)launchContainerApp:(LCATAppEntry *)app withJIT:(BOOL)enableJIT;
- (void)triggerHostJITAction;

@end

NS_ASSUME_NONNULL_END

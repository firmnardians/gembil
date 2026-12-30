#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The only place that touches Apple's private MenuBarClientCore framework (macOS 27).
/// It is looked up at run time, so a macOS update that removes it gives an error, not a crash.
BOOL MBPIsAvailable(void);

/// Shows only the given system items and apps in the menu bar. macOS hides the rest until the
/// returned assertion is invalidated or this process exits. The completion runs on the main queue.
void MBPActivate(NSArray<NSNumber *> *systemItems, NSArray<NSString *> *bundleIDs,
                 void (^completion)(id _Nullable assertion, NSError *_Nullable error));

void MBPInvalidate(id assertion);

NS_ASSUME_NONNULL_END

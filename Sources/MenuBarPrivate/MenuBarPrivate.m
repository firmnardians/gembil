// How this API is called was learned from Hidden Bar (MIT, https://github.com/consolelabs/hidden).
#import "MenuBarPrivate.h"
#import <dlfcn.h>
#import <libproc.h>

@protocol MBPConfiguration
- (instancetype)initWithAllowedSystemItems:(NSArray *)items allowedBundleIdentifiers:(NSArray *)bundleIDs;
@end

@protocol MBPAssertion
- (void)activateWithConfiguration:(id)configuration completionHandler:(void (^)(NSError *))handler;
- (void)invalidate;
@end

static Class ConfigurationClass, AssertionClass;

BOOL MBPIsAvailable(void) {
    static BOOL available;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        if (!dlopen("/System/Library/PrivateFrameworks/MenuBarClientCore.framework/MenuBarClientCore", RTLD_NOW)) return;
        ConfigurationClass = NSClassFromString(@"MBAssessmentModeConfiguration");
        AssertionClass = NSClassFromString(@"MBAssessmentModeAssertion");
        available = [ConfigurationClass instancesRespondToSelector:@selector(initWithAllowedSystemItems:allowedBundleIdentifiers:)]
            && [AssertionClass instancesRespondToSelector:@selector(activateWithConfiguration:completionHandler:)]
            && [AssertionClass instancesRespondToSelector:@selector(invalidate)];
    });
    return available;
}

static NSError *Failure(NSString *reason) {
    return [NSError errorWithDomain:@"MenuBarPrivate" code:1 userInfo:@{NSLocalizedDescriptionKey: reason}];
}

void MBPActivate(NSArray<NSNumber *> *systemItems, NSArray<NSString *> *bundleIDs,
                 void (^completion)(id, NSError *)) {
    void (^finish)(id, NSError *) = ^(id assertion, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{ completion(assertion, error); });
    };
    if (!MBPIsAvailable()) return finish(nil, Failure(@"MenuBarClientCore is not available"));
    @try {
        id configuration = [(id<MBPConfiguration>)[ConfigurationClass alloc] initWithAllowedSystemItems:systemItems
                                                                              allowedBundleIdentifiers:bundleIDs];
        id assertion = [[AssertionClass alloc] init];
        if (!configuration || !assertion) return finish(nil, Failure(@"Could not create the configuration"));
        [(id<MBPAssertion>)assertion activateWithConfiguration:configuration completionHandler:^(NSError *error) {
            finish(error ? nil : assertion, error);
        }];
    } @catch (NSException *exception) {
        finish(nil, Failure(exception.reason ?: exception.name));
    }
}

void MBPInvalidate(id assertion) {
    @try { [(id<MBPAssertion>)assertion invalidate]; }
    @catch (NSException *exception) { NSLog(@"Gembil: invalidate raised %@", exception.reason); }
}

BOOL MBPIsScreenshotAppBusy(void) {
    pid_t pids[8192];
    int count = proc_listallpids(pids, sizeof pids);
    for (int i = 0; i < count; i++) {
        char name[64] = "";
        if (proc_name(pids[i], name, sizeof name) > 0 && strcmp(name, "screencapture") == 0) return YES;
    }
    return NO;
}

BOOL MBPIsScreenWatched(void) {
    static bool (*isWatched)(void);
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        void *skyLight = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_NOW);
        if (skyLight) isWatched = dlsym(skyLight, "SLSIsScreenWatcherPresent");
    });
    return isWatched && isWatched();
}

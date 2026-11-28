// cn.qwq — Shortcuts Unauth Gate (author: 777qwq)
//
// Reproduces the Powercuts "Allow running sensitive actions unauthenticated"
// capability for iOS 15-17 rootless (Powercuts 1.2.2 officially stops at 16.7.7).
//
// Hook target verified on iOS 17.0.3 headers (MTACS/iOS-17-Runtime-Headers):
//   -[WFIntentExecutor showConfirmationForInteraction:confirmationRequired:
//     authenticationRequired:completionHandler:]
// The method signature is unchanged from iOS 16, where Powercuts used the same
// call site. When the toggle is ON, both requirement flags are forced to NO
// and the original implementation is called; when OFF the arguments pass
// through untouched. OS-level gates (e.g. device must be unlocked) are NOT
// touched — this only removes Shortcuts' own pre-run gate.

#import <Foundation/Foundation.h>
#import <CoreFoundation/CoreFoundation.h>
#import <objc/runtime.h>

static BOOL enabled = YES;

static void loadPrefs(void) {
    CFPreferencesAppSynchronize(CFSTR("cn.qwq"));
    enabled = CFPreferencesGetAppBooleanValue(
        CFSTR("allowRunningUnauthenticatedActions"), CFSTR("cn.qwq"), NULL);
}

static void prefsChanged(CFNotificationCenterRef center,
                         void *observer,
                         CFStringRef name,
                         const void *object,
                         CFDictionaryRef userInfo) {
    loadPrefs();
}

%hook WFIntentExecutor
- (bool)showConfirmationForInteraction:(id)interaction
                  confirmationRequired:(bool)confirmationRequired
                 authenticationRequired:(bool)authenticationRequired
                      completionHandler:(id /* block */)completionHandler {
    if (enabled) {
        // Both gate flags cleared, then the original flow continues as if the
        // action required neither confirmation nor authentication.
        return %orig(interaction, NO, NO, completionHandler);
    }
    return %orig;
}
%end

%ctor {
    loadPrefs();

    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        prefsChanged,
        CFSTR("cn.qwq/ReloadPrefs"),
        NULL,
        CFNotificationSuspensionBehaviorCoalesce);

    // Runtime diagnostics — check the hook target actually exists on the
    // running iOS version. iOS 17.0.3 verified; if a later 17.x/18.x removes
    // or renames this selector, this line will say so in the device console.
    Class cls = objc_getClass("WFIntentExecutor");
    if (cls && [cls instancesRespondToSelector:@selector(showConfirmationForInteraction:confirmationRequired:authenticationRequired:completionHandler:)]) {
        NSLog(@"[cn.qwq] WFIntentExecutor gate hook armed, enabled=%@", enabled ? @"YES" : @"NO");
    } else {
        NSLog(@"[cn.qwq] WARNING: -[WFIntentExecutor showConfirmationForInteraction:...] not found on this iOS version; hook inactive");
    }
}

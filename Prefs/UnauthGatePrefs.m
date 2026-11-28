#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>

@interface UnauthGatePrefsListController : PSListController
@end

@implementation UnauthGatePrefsListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

@end

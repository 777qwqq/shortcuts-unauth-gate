THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:latest:15.0:15.0
INSTALL_TARGET_PROCESSES = Shortcuts

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = UnauthGate
UnauthGate_FILES = Tweak.x
UnauthGate_CFLAGS = -fobjc-arc
UnauthGate_FRAMEWORKS = Foundation

include $(THEOS_MAKE_PATH)/tweak.mk

BUNDLE_NAME = UnauthGatePrefs
UnauthGatePrefs_FILES = UnauthGatePrefs/UnauthGatePrefs.m
UnauthGatePrefs_CFLAGS = -fobjc-arc
UnauthGatePrefs_INSTALL_PATH = /Library/PreferenceBundles
UnauthGatePrefs_FRAMEWORKS = Foundation
UnauthGatePrefs_LDFLAGS = -Wl,-undefined,dynamic_lookup
UnauthGatePrefs_RESOURCE_DIRS = UnauthGatePrefs/Resources
include $(THEOS_MAKE_PATH)/bundle.mk

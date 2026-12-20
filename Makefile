ARCHS = arm64
TARGET = iphone:clang:latest:15.0
THEOS_PACKAGE_SCHEME = rootless

TWEAK_NAME = BaoAux
BaoAux_FILES = src/BaoDylib.mm src/AuxHUD.mm src/AuxLog.mm src/aux_core.c
BaoAux_FRAMEWORKS = UIKit Foundation CoreGraphics
BaoAux_CFLAGS = -fobjc-arc -I$(THEOS_PROJECT_DIR)/src

include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/tweak.mk

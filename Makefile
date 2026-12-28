export THEOS ?= $(HOME)/theos
TARGET := iphone:clang:latest:14.0
ARCHS = arm64
DEBUG = 0
FINALPACKAGE = 1
THEOS_LEAN_AND_MEAN = 1
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Nyx
Nyx_FILES = Resolver.mm Panel.mm Loader.mm NyxToggleButton.mm RenderView.mm \
            LIB/IMGUI/imgui.cpp LIB/IMGUI/imgui_draw.cpp LIB/IMGUI/imgui_tables.cpp \
            LIB/IMGUI/imgui_widgets.cpp LIB/IMGUI/imgui_demo.cpp LIB/IMGUI/imgui_impl_metal.mm
Nyx_CCFLAGS = -std=c++17 -fno-rtti -Wall -Wno-unused-variable -Wno-unused-function -Wno-deprecated-declarations -fvisibility=hidden -I. -IRequireESP -ILIB
Nyx_CFLAGS = -fobjc-arc -Wall -Wno-deprecated-declarations -fvisibility=hidden -I. -IRequireESP -ILIB
Nyx_FRAMEWORKS = UIKit Foundation QuartzCore Metal MetalKit
Nyx_LIBRARIES = substrate

include $(THEOS_MAKE_PATH)/tweak.mk

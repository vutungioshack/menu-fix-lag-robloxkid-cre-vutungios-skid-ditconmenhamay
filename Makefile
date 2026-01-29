ARCHS = arm64
TARGET = iphone:clang:latest:13.6

include $(THEOS)/makefiles/common.mk

LIBRARY_NAME = HuyMenu
HuyMenu_FILES = HuyMenu.m
HuyMenu_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/library.mk

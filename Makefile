THEOS ?= $(HOME)/theos
ARCHS = arm64
TARGET = iphone:clang:latest:13.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = iFixRuntimeLogger
iFixRuntimeLogger_FILES = Logger.m fishhook.c
iFixRuntimeLogger_FRAMEWORKS = Foundation

include $(THEOS_MAKE_PATH)/tweak.mk

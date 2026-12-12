LOCAL_PATH := $(call my-dir)

# Prebuilt APK helper: $(call fly-app,Module,src_apk,Overridden AOSP modules)
define fly-app
include $(CLEAR_VARS)
LOCAL_MODULE := $(1)
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_SUFFIX := .apk
LOCAL_SRC_FILES := $(2)
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_DEX_PREOPT := false
LOCAL_OVERRIDES_PACKAGES := $(3)
include $(BUILD_PREBUILT)
endef

$(eval $(call fly-app,FossifyGallery,apps/FossifyGallery.apk,Gallery2 Photos))
$(eval $(call fly-app,FossifyCalculator,apps/FossifyCalculator.apk,ExactCalculator Calculator))
$(eval $(call fly-app,FossifyClock,apps/FossifyClock.apk,DeskClock DeskClock2))
$(eval $(call fly-app,FossifyFileManager,apps/FossifyFileManager.apk,))
$(eval $(call fly-app,OpenCamera,apps/OpenCamera.apk,Camera2 Snap))
$(eval $(call fly-app,Fennec,apps/Fennec.apk,Browser2 Browser))
$(eval $(call fly-app,HeliBoard,apps/HeliBoard.apk,LatinIME OpenWnn PinyinIME))
$(eval $(call fly-app,FlyOSBlackLiquidGlassIconPack,apps/FlyOSBlackLiquidGlassIconPack.apk,))

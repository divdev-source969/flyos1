PRODUCT_PACKAGES += \
    FossifyGallery \
    FossifyCalculator \
    FossifyClock \
    FossifyFileManager \
    OpenCamera \
    Fennec \
    HeliBoard \
    FlyOSBlackLiquidGlassIconPack \
    FlyOSSystemUIOverlay \
    FlyOSFrameworkOverlay

# Branding & Black Liquid Glass Theme metadata
PRODUCT_PROPERTY_OVERRIDES += \
    ro.flyos.version=1.1-liquid-glass \
    ro.modversion=FlyOS-1.1 \
    ro.flyos.iconpack=black_liquid_glass

# Camera2 API / HAL3 enablement
PRODUCT_PROPERTY_OVERRIDES += \
    persist.camera.HAL3.enabled=1 \
    persist.vendor.camera.HAL3.enabled=1 \
    persist.vendor.camera.privapp.list=net.sourceforge.opencamera \
    vendor.camera.aux.packagelist=net.sourceforge.opencamera

# Lighter dexopt
PRODUCT_PROPERTY_OVERRIDES += \
    pm.dexopt.bg-dexopt=speed-profile \
    pm.dexopt.install=speed-profile

# Real & Fake Blur / Translucent Shade / Wallpaper Zoom props (A11 & A12+)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.surface_flinger.supports_background_blur=1 \
    persist.sys.sf.disable_blurs=0 \
    ro.sf.blurs_are_expensive=0 \
    ro.launcher.blur.appLaunch=1

# Flagship UI responsiveness & smooth animation rendering
PRODUCT_PROPERTY_OVERRIDES += \
    debug.sf.latch_unsignaled=1 \
    debug.sf.enable_hwc_vds=1 \
    ro.surface_flinger.use_content_detection_for_refresh_rate=true \
    persist.sys.scrollingcache=3

# FlyOS boot animation
PRODUCT_COPY_FILES += vendor/flyos/bootanimation/bootanimation.zip:$(TARGET_COPY_OUT_PRODUCT)/media/bootanimation.zip

#
# TWRP product definition for the Samsung Galaxy Tab S6 Lite 2024 (SM-P625)
#

# Release name
PRODUCT_RELEASE_NAME := gta4xls

# Inherit device configuration
$(call inherit-product, device/samsung/gta4xls/device.mk)

## Device identifier. This must come after all inclusions
PRODUCT_NAME := twrp_gta4xls
PRODUCT_DEVICE := gta4xls
PRODUCT_MODEL := SM-P625
PRODUCT_BRAND := samsung
PRODUCT_MANUFACTURER := samsung
PRODUCT_GMS_CLIENTID_BASE := android-samsung

# Tablet characteristics
PRODUCT_CHARACTERISTICS := tablet

TARGET_SCREEN_HEIGHT := 2000
TARGET_SCREEN_WIDTH := 1200

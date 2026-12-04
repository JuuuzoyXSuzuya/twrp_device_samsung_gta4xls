#
# TWRP device configuration for the Samsung Galaxy Tab S6 Lite 2024 (SM-P625)
# Codename: gta4xls (Exynos 1280 / s5e8825)
#

DEVICE_PATH := device/samsung/gta4xls

# DEVICE_CODENAME is consumed by BoardConfigCommon.mk to locate per-device
# prebuilts and build TW_DEVICE_VERSION.
DEVICE_CODENAME := gta4xls

# Inherit from the common Exynos 1280 (s5e8825) TWRP tree.
include device/samsung/s5e8825-common/BoardConfigCommon.mk

# ---------------------------------------------------------------------------
# Kernel / DTB / DTBO
#
# Stock SM-P625 prebuilts (Android 16, P625XXS9CZB6) taken from a full
# firmware dump. The vendor kernel + the matching GTA4XLS_EUR_OPEN dtbo are
# required for the panel and touch controller to come up in recovery.
# ---------------------------------------------------------------------------
KERNEL_PREBUILT_PATH := $(DEVICE_PATH)/prebuilt/kernel

TARGET_PREBUILT_KERNEL := $(KERNEL_PREBUILT_PATH)/Image
TARGET_PREBUILT_DTB := $(KERNEL_PREBUILT_PATH)/dtb

BOARD_INCLUDE_RECOVERY_DTBO := true
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/recovery_dtbo

# ---------------------------------------------------------------------------
# Partition layout (tablet values, override the phone defaults from common)
# Pulled from LineageOS device/samsung/gta4xls-common
# ---------------------------------------------------------------------------
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 100663296
BOARD_DTBOIMG_PARTITION_SIZE := 8388608
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200

BOARD_SUPER_PARTITION_SIZE := 10380902400
BOARD_SAMSUNG_DYNAMIC_PARTITIONS_SIZE := 10376708096

TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# ---------------------------------------------------------------------------
# TWRP specific
# ---------------------------------------------------------------------------
# 1200x2000 @ 60 Hz
TW_FRAMERATE := 60

# No display cutout on this tablet
TW_Y_OFFSET := 0
TW_H_OFFSET := 0
TW_STATUS_ICONS_ALIGN := center

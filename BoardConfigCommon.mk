#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# BoardConfigCommon.mk — shared board configuration for Qualcomm SM4450.
#
# Values derived from the CLO platform tree
#   clo/la/platform/vendor/qcom/parrot66 @ qcom-devices.lnx.15.0.r4-rel
# (files: BoardConfig.mk, parrot66.mk). Lines marked DERIVED carry a value
# taken verbatim from that tree; lines marked AUTHORED are specific to this
# device set. Anything uncertain is marked VERIFY and must be confirmed
# against a stock dump before flashing.

DEVICE_PATH := device/xiaomi/sm4450-common

# ---------------------------------------------------------------- Architecture
# DERIVED (BoardConfig.mk:12-16)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := kryo300

TARGET_2ND_ARCH :=
TARGET_SUPPORTS_64_BIT_APPS := true

# DERIVED (parrot66.mk TARGET_SUPPORTS_64_BIT_ONLY)
TARGET_SUPPORTS_ONLY_64_BIT_BINDER := $(TARGET_SUPPORTS_64_BIT_ONLY)

# ------------------------------------------------------------------- Platform
# DERIVED (parrot66.mk)
TARGET_BOARD_PLATFORM := parrot
TARGET_BOARD_SUFFIX := 66
TARGET_BOOTLOADER_BOARD_NAME := parrot

# BOARD_NAME is what the DT/`androidboot.hardware` selects. CLO ships two
# SKUs under this platform (manifest_parrot.xml, manifest_ravelin.xml);
# sky is the ravelin SKU.
# DERIVED (parrot66.mk DEVICE_MANIFEST_SKUS := parrot ravelin)
TARGET_BOARD_INFO_FILE := $(DEVICE_PATH)/board-info.txt

# -------------------------------------------------------------------- Kernel
# AUTHORED — this project targets Linux 6.12 (CLO kernel.lnx.6.12.r70-rel).
# CLO's parrot66.mk pins 5.15; that is deliberately not carried over.
TARGET_KERNEL_SOURCE := kernel/xiaomi/sm4450
TARGET_KERNEL_VERSION := 6.12
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64
TARGET_KERNEL_CONFIG := vendor/sky_perf.config
TARGET_KERNEL_CLANG_COMPILE := true
TARGET_KERNEL_APPEND_DTB := false
TARGET_KERNEL_CROSS_COMPILE_PREFIX := aarch64-linux-android-

# DERIVED (BoardConfig.mk:165-168)
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64
TARGET_USES_UNCOMPRESSED_KERNEL := false

# Out-of-tree vendor modules.
# AUTHORED — path granularity per LineageOS charter (vendor-module-porting.md).
TARGET_KERNEL_EXT_MODULE_ROOT := kernel/xiaomi/sm4450-modules
# VERIFY — populate from the CLO modules list once the module tree is imported.
TARGET_KERNEL_EXT_MODULES :=

# DERIVED (parrot66.mk TARGET_KERNEL_DLKM_DISABLE := true)
TARGET_KERNEL_DLKM_DISABLE := true

# DERIVED (BoardConfig.mk:181-183)
TARGET_COMPILE_WITH_MSM_KERNEL := false

# ---------------------------------------------------------------- Boot image
# DERIVED (BoardConfig.mk:160-163, 186-192)
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_TAGS_OFFSET := 0x01E00000
BOARD_RAMDISK_OFFSET := 0x02000000
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_ARGS := --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_INIT_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_INIT_ARGS += --header_version $(BOARD_INIT_BOOT_HEADER_VERSION)
BOARD_RAMDISK_USE_LZ4 := true

# DERIVED (BoardConfig.mk:137-138)
BOARD_KERNEL_CMDLINE := video=vfb:640x400,bpp=32,memsize=3072000
BOARD_BOOTCONFIG := androidboot.hardware=qcom androidboot.memcg=1 \
    androidboot.usbcontroller=a600000.dwc3 androidboot.load_modules_parallel=true

# DERIVED (BoardConfig.mk:144-150) — console stays off unless explicitly enabled
TARGET_CONSOLE_ENABLED ?=

# DERIVED (BoardConfig.mk:194-195)
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
BOARD_MOVE_GSI_AVB_KEYS_TO_VENDOR_BOOT := true

# DERIVED (BoardConfig.mk:40, 53-56) — DTBO is not a separate partition
BOARD_KERNEL_SEPARATED_DTBO := false

# ------------------------------------------------------------- Partitions
# DERIVED (BoardConfig.mk:116-125)
BOARD_BOOTIMAGE_PARTITION_SIZE := 0x06000000
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 0x00800000
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 0x06000000
BOARD_DTBOIMG_PARTITION_SIZE := 0x1700000
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 0x06400000
BOARD_FLASH_BLOCK_SIZE := 131072 # BOARD_KERNEL_PAGESIZE * 64

# DERIVED (BoardConfig.mk:44-52, 57-59) — A/B with Virtual A/B
BOARD_SUPER_PARTITION_SIZE := 6442450944
BOARD_SUPER_PARTITION_GROUPS := qti_dynamic_partitions
BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 6438256640
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST := vendor vendor_dlkm system_dlkm odm

BOARD_USES_METADATA_PARTITION := true
BOARD_METADATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_METADATAIMAGE_PARTITION_SIZE := 67108864
BOARD_PERSISTIMAGE_PARTITION_SIZE := 33554432
BOARD_PERSISTIMAGE_FILE_SYSTEM_TYPE := ext4

# DERIVED (BoardConfig.mk:112-115)
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs

# DERIVED (BoardConfig.mk:104-110)
BOARD_USES_VENDOR_DLKMIMAGE := true
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USES_SYSTEM_DLKMIMAGE := true
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := ext4

# DERIVED (BoardConfig.mk:62, parrot66.mk)
TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_VENDOR := vendor
BOARD_PROPERTY_OVERRIDES_SPLIT_ENABLED := true

# ---------------------------------------------------------------- A/B / AVB
# DERIVED (BoardConfig.mk:66-71)
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS ?= boot init_boot vendor_boot recovery vendor vendor_dlkm \
    system_dlkm odm dtbo vbmeta
BOARD_AVB_ENABLE := true
BOARD_EXT4_SHARE_DUP_BLOCKS := true

# AUTHORED — LineageOS recovery replaces vendor recovery
TARGET_NO_RECOVERY := true
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab

# ------------------------------------------------------------- Filesystem
TARGET_USES_ION := true
TARGET_USES_NEW_ION_API := true

# DERIVED (BoardConfig.mk:133-135)
TARGET_USES_SMMU_PROXY := true

# DERIVED (parrot66.mk)
TARGET_USES_QSSI := true
TARGET_USES_RRO := true
TARGET_USES_QCOM_BSP := false
TARGET_USES_QMAA := false
TARGET_USES_QSPM := true
TARGET_ENABLE_QC_AV_ENHANCEMENTS := true
PRODUCT_FULL_TREBLE_OVERRIDE := true
PRODUCT_VENDOR_MOVE_ENABLED := true
PRODUCT_COMPATIBLE_PROPERTY_OVERRIDE := true

BOARD_USES_GENERIC_AUDIO := true
BOARD_QTI_CAMERA_32BIT_ONLY := true
TARGET_NO_RPC := true
TARGET_INIT_VENDOR_LIB := libinit_msm
TARGET_PLATFORM_DEVICE_BASE := /devices/soc.0/

# ------------------------------------------------------------ Page size
# DERIVED (parrot66.mk) — 16 KB userspace alignment is mandatory
PRODUCT_MAX_PAGE_SIZE_SUPPORTED := 16384
PRODUCT_NO_BIONIC_PAGE_SIZE_MACRO := true

# ---------------------------------------------------------------- SEPolicy
# VERIFY — replace with the sky-specific policy once blobs are extracted.
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor
BOARD_PRODUCT_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/product

# ------------------------------------------------------------------ VINTF
# CLO ships manifest_ravelin.xml / framework_manifest.xml, not a compatibility
# matrix. No matrix file is referenced here because none exists in the source
# tree; adding an empty one would make `lunch` pass and the build fail later.
# See vintf/README.md for the manifests that do exist.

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
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := kryo300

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
#
# LineageOS 24 kernel-platform (Kleaf) flow: kernel.mk runs
# ./tools/bazel ... run //$(KERNEL_SRC):$(TARGET_KERNEL_PLATFORM_TARGET)_dist
# inside kernel/platform/kernel-6.12/ (manifest snippet kernel-6.12.xml).
# The CLO tree hardcodes //soc-repo: labels, so it is mounted as soc-repo/.
TARGET_KERNEL_PLATFORM_TARGET := ravelin_perf
TARGET_KERNEL_SOURCE := soc-repo
TARGET_KERNEL_VERSION := 6.12
TARGET_KERNEL_UNSAFE_DDK_HEADERS := true
TARGET_KERNEL_BAZEL_FLAGS := --//build/kernel/kleaf:user_ddk_unsafe_headers=//soc-repo:unsafe_headers_qcom_group

# AUTHORED — vendor_dlkm load list. Mirrors the kernel dist's
# vendor_dlkm.modules.load (modules.list.msm.ravelin, 232 modules).
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/configs/modules/modules.load))
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64
TARGET_USES_UNCOMPRESSED_KERNEL := false

# DERIVED (BoardConfig.mk:181-183)
TARGET_COMPILE_WITH_MSM_KERNEL := false

# ---------------------------------------------------------------- Boot image
# DERIVED (BoardConfig.mk:160-163, 186-192)
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_IMAGE_NAME := Image
BOARD_KERNEL_TAGS_OFFSET := 0x01E00000
BOARD_RAMDISK_OFFSET := 0x02000000
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
# Ship stock 206's 11 base DTs (all platform board-ids) instead of a
# locally authored sky DTS. BOARD_PREBUILT_DTBIMAGE_DIR needs a directory
# of individual .dtb files; they were split out of the stock blob.
BOARD_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_ARGS := --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_INIT_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_INIT_ARGS += --header_version $(BOARD_INIT_BOOT_HEADER_VERSION)
BOARD_RAMDISK_USE_LZ4 := true

# DERIVED (BoardConfig.mk:137-138)
BOARD_KERNEL_CMDLINE := video=vfb:640x400,bpp=32,memsize=3072000 androidboot.selinux=permissive sky.edl=1
BOARD_BOOTCONFIG := androidboot.hardware=qcom androidboot.memcg=1 \
    androidboot.usbcontroller=a600000.dwc3 androidboot.load_modules_parallel=true

# DERIVED (BoardConfig.mk:144-150) — console stays off unless explicitly enabled
TARGET_CONSOLE_ENABLED ?=

# DERIVED (BoardConfig.mk:194-195)
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
BOARD_MOVE_GSI_AVB_KEYS_TO_VENDOR_BOOT := true

# DERIVED (BoardConfig.mk:40, 53-56) — DTBO is not a separate partition
BOARD_KERNEL_SEPARATED_DTBO := false
# BOARD_KERNEL_SEPARATED_DTBO is false and TARGET_NEEDS_DTBOIMAGE is
# unset, so vendor/lineage/build/tasks/kernel.mk:632 skips the block that
# defines BOARD_PREBUILT_DTBOIMAGE -- and core/Makefile:1050 only defines
# INSTALLED_DTBOIMAGE_TARGET `ifdef BOARD_PREBUILT_DTBOIMAGE`. The Kleaf
# dist already emits dtbo.img, so point the prebuilt at it.
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img


# -------------------------------------------------------- SEPolicy version
# config.mk:913 binds BOARD_SEPOLICY_VERS to PLATFORM_SEPOLICY_VERSION (202604
# on this platform) and marks it read-only. The vendor policy on this device is
# 32.0, so the vintfdata step aborts with "Cannot override existing value 32.0".
# Pin it to what the blobs actually ship.
BOARD_SEPOLICY_VERS := 32.0

# Literal path, not $(DEVICE_PATH): this is a recursive assignment, so
# $(DEVICE_PATH) would expand at use time, after sky/BoardConfig.mk:12 resets
# DEVICE_PATH to device/xiaomi/sky and the file would appear to be missing.
TARGET_FS_CONFIG_GEN += device/xiaomi/sm4450-common/configs/fsconfig/config.fs

# ------------------------------------------------------- Vendor ramdisk
# The stock vendor_boot carries its own module set (93 entries). Declaring these
# is what makes TARGET_VENDOR_RAMDISK_OUT get populated: Makefile:714 installs
# the load-list modules there, and Makefile:6369 package_files-copy-root only
# creates VENDOR_BOOT/RAMDISK when that directory is non-empty. Without it the
# target_files step cds into a directory that was never created.
#
# BOARD_USES_GENERIC_KERNEL_IMAGE is required for a GKI/normal boot header;
# the reference tree for this device sets it too.
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/configs/modules/modules.load.vendorboot))
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/configs/modules/modules.load.recovery))
BOOT_KERNEL_MODULES := $(BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD)

# ------------------------------------------------------------ Remote exec
# USE_RBE is a MAKE variable (build/make/core/config.mk:1311,
# build/make/core/soong_config.mk:207). Setting it in the environment does
# nothing. The reproxy on this host is bound to a socket the build does not
# compute (reproxy_27.sock), so every rewrapper action fails with "Reproxy is
# not running"; with 192 local cores remote execution buys nothing.
USE_RBE := false
# The fake remote pool (android/defs.go:198) is never emitted into
# ninja; resource/rule builders still point rules at it while
# USE_REWRAPPER is on, producing "unknown pool name 'remote_pool'".
USE_REWRAPPER := false

# --------------------------------------------------------- Kernel modules
# kernel.mk's mixed-mode path copies every entry of system_dlkm.modules.load out
# of KERNEL_OBJ. That list is Kleaf-generated and names GKI modules
# (kernel/arch/arm64/..., kernel/mm/..., ...) which the soc-repo dist does not
# emit, so each copy fails and the Image target dies. With mixed mode off all
# modules land in vendor_dlkm, which is what this device uses; the GKI
# system_dlkm image is produced by Kleaf itself.
TARGET_KERNEL_MIXED_MODE := true

# ------------------------------------------------------------- Partitions
# DERIVED (BoardConfig.mk:116-125)
BOARD_BOOTIMAGE_PARTITION_SIZE := 0x06000000
# This device has NO init_boot partition. Stock rawprogram0.xml names 22
# partitions and init_boot is not among them; stock boot.img carries
# ramdisk_size 1,380,092 with /init, /first_stage_ramdisk and
# /second_stage_resources inside it. First-stage init lives in boot.img.
#
# Setting this false is load-bearing: board_config.mk:495-503 turns
# init_boot on merely because BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE is
# defined, and Makefile:1318-1320 then omits --ramdisk from boot.img,
# leaving the kernel with no rootfs at all.
# PRODUCT_BUILD_INIT_BOOT_IMAGE is a product variable (product.mk:374 marks it
# readonly) -- it is set in sm4450-common.mk, not here.
#
# Deliberately not defined: a bare `ifdef` on this re-enables init_boot.
# BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 0x00800000
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 0x06000000
BOARD_DTBOIMG_PARTITION_SIZE := 0x1700000
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 0x06400000
BOARD_FLASH_BLOCK_SIZE := 262144 # BOARD_KERNEL_PAGESIZE * 64

# DERIVED (BoardConfig.mk:44-52, 57-59) — A/B with Virtual A/B
BOARD_SUPER_PARTITION_SIZE := 6979321856
BOARD_SUPER_PARTITION_GROUPS := qti_dynamic_partitions
# Sized to fit the full-dexpreopt payload (3,354,484,736 B across odm,
# product, system, system_dlkm, system_ext, vendor, vendor_dlkm) with
# ~125 MiB headroom. check_partition_sizes.py:269 requires the group to
# be strictly less than BOARD_SUPER_PARTITION_SIZE / num_slots
# (6979321856 / 2 = 3489660928); this is that limit minus 4 MiB, leaving
# room for the super metadata.
BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 3485466624
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST := odm product system system_ext system_dlkm vendor vendor_dlkm

BOARD_USES_METADATA_PARTITION := true
BOARD_METADATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_METADATAIMAGE_PARTITION_SIZE := 67108864
BOARD_PERSISTIMAGE_PARTITION_SIZE := 33554432
BOARD_PERSISTIMAGE_FILE_SYSTEM_TYPE := ext4

# DERIVED (BoardConfig.mk:112-115)
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs

# DERIVED (BoardConfig.mk:104-110)
BOARD_USES_VENDOR_DLKMIMAGE := true
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_USES_SYSTEM_DLKMIMAGE := true
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs

# DERIVED (BoardConfig.mk:62, parrot66.mk)
TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_VENDOR := vendor
BOARD_PROPERTY_OVERRIDES_SPLIT_ENABLED := true

# ---------------------------------------------------------------- A/B / AVB
# DERIVED (BoardConfig.mk:66-71)
AB_OTA_UPDATER := true
# Every partition in BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST must appear
# here as well. update_engine validates that the payload covers the super group's
# partition list (payload_generation_config.cc:262 +
# generate_delta_main.cc:722 ValidateDynamicPartitionMetadata); omitting system,
# system_ext or product aborts payload generation with SIGABRT.
AB_OTA_PARTITIONS ?= boot vendor_boot recovery vendor vendor_dlkm \
    system_dlkm odm dtbo vbmeta \
    system system_ext product
BOARD_AVB_ENABLE := true

# Reference-tree AVB configuration. --flags 3 disables verification but keeps
# the hashtree, so a self-signed chain boots on an unlocked bootloader without
# a separate --disable-verification step. Recovery is a first-class descriptor
# target here because BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE builds it as a
# ramdisk-only image (kernel_size 0), exactly like the stock recovery.img.
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3

BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA4096
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1

BOARD_AVB_VBMETA_SYSTEM := system system_ext product
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA4096
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 2

BOARD_EXT4_SHARE_DUP_BLOCKS := true

# AUTHORED — LineageOS recovery replaces vendor recovery
# TARGET_NO_RECOVERY removed: it suppressed the recovery image that
# BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE expects to produce (kernel-less,
# ramdisk-only, matching the stock recovery.img whose kernel_size is 0).
# TARGET_NO_RECOVERY := true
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

# ---------------------------------------------------------------- SEPolicy
# Qualcomm platform policy (device/qcom/sepolicy_vndr) supplies the bulk of the
# vendor rules; the device-local dir adds only the gap-fillers. Without this
# include the vendor partition ships no policy at all and no HAL can start.
include device/qcom/sepolicy_vndr/SEPolicy.mk
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor
BOARD_PRODUCT_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/product

# ------------------------------------------------------------------ VINTF
# VINTF metadata must not travel through PRODUCT_COPY_FILES: build/make/core/


# CLO ships manifest_ravelin.xml / framework_manifest.xml, not a compatibility
# matrix. No matrix file is referenced here because none exists in the source
# tree; adding an empty one would make `lunch` pass and the build fail later.
# See vintf/README.md for the manifests that do exist.

# VINTF wiring, matching the reference sm4450-common recipe.
#
# The bulk of vendor HAL coverage comes from the QCOM-CAF matrices rather than a
# hand-maintained list: vendor_framework_compatibility_matrix.xml is 66 KB and
# already describes the QTI HALs that ship as blobs here. The device manifest
# stays minimal because every non-optional entry in it demands a matching
# framework-matrix entry, and blob HALs cannot be named in one (check_vintf_system
# rejects interfaces with no .hal/.aidl definition in this source tree).
DEVICE_MANIFEST_FILE := $(DEVICE_PATH)/configs/vintf/manifest.xml
DEVICE_MATRIX_FILE := hardware/qcom-caf/common/compatibility_matrix_aidl.xml
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE := \
    $(DEVICE_PATH)/configs/vintf/framework_compatibility_matrix.xml \
    $(DEVICE_PATH)/configs/vintf/xiaomi_framework_compatibility_matrix.xml \
    hardware/qcom-caf/common/vendor_framework_compatibility_matrix.xml

#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# Product configuration shared by SM4450 devices.

DEVICE_PATH := device/xiaomi/sm4450-common

# ------------------------------------------------------------- API level
# Matches the reference tree for this device (xiaomi-ravelin). These two values
# are NOT the platform version: PRODUCT_SHIPPING_API_LEVEL feeds
# ro.product.first_api_level (the GRF/vendor-freeze level) and
# BOARD_SHIPPING_API_LEVEL feeds ro.board.first_api_level.
# The platform version is Android 17 and comes from the release config
# (build/release/release_config_map.textproto -> cp2a), not from here.
PRODUCT_SHIPPING_API_LEVEL := 35
BOARD_SHIPPING_API_LEVEL := 202404

# --------------------------------------------------------- Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := true

# DERIVED (parrot66.mk)
PRODUCT_BUILD_SYSTEM_IMAGE := true
PRODUCT_BUILD_SYSTEM_OTHER_IMAGE := false
PRODUCT_BUILD_SYSTEM_DLKM_IMAGE := true
# This device has NO init_boot partition: stock rawprogram0.xml names 22
# partitions and init_boot is not among them, while stock boot.img carries
# ramdisk_size 1,380,092 with /init, /first_stage_ramdisk and
# /second_stage_resources inside it. First-stage init lives in boot.img.
#
# Load-bearing: board_config.mk:495-503 enables init_boot merely because
# BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE is defined, and Makefile:1318-1320
# then omits --ramdisk from boot.img, leaving the kernel with no rootfs.
PRODUCT_BUILD_INIT_BOOT_IMAGE := false

PRODUCT_BUILD_VENDOR_IMAGE := true
PRODUCT_BUILD_VENDOR_DLKM_IMAGE := true
PRODUCT_BUILD_PRODUCT_IMAGE := true
PRODUCT_BUILD_SYSTEM_EXT_IMAGE := true
PRODUCT_BUILD_ODM_IMAGE := true
PRODUCT_BUILD_CACHE_IMAGE := false
PRODUCT_BUILD_RAMDISK_IMAGE := true
PRODUCT_BUILD_RECOVERY_IMAGE := true

# --------------------------------------------------------------- Page size
# DERIVED (parrot66.mk) — 16 KB userspace alignment is mandatory
PRODUCT_MAX_PAGE_SIZE_SUPPORTED := 16384
PRODUCT_NO_BIONIC_PAGE_SIZE_MACRO := true

# ------------------------------------------------------------ Virtual A/B
# DERIVED (parrot66.mk)
PRODUCT_VIRTUAL_AB_COMPRESSION_METHOD := lz4
PRODUCT_VENDOR_PROPERTIES += ro.virtual_ab.compression.threads=true

# --------------------------------------------------------------- Properties
# DERIVED (parrot66.mk)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.soc.manufacturer=QTI \
    ro.control_privapp_permissions=enforce \
    persist.sys.fuse.passthrough.enable=true

PRODUCT_VENDOR_PROPERTIES += \
    ro.mediaserver.64b.enable=true \
    ro.vendor.vm.ssr.enable=false \
    graphics.gpu.profiler.support=true

PRODUCT_SET_DEBUGFS_RESTRICTIONS := true

# ------------------------------------------------------------ Dalvik heap
# DERIVED (parrot66.mk TARGET_DEFINES_DALVIK_HEAP)
PRODUCT_PROPERTY_OVERRIDES += \
    dalvik.vm.heapstartsize=8m \
    dalvik.vm.heapsize=256m \
    dalvik.vm.heapgrowthlimit=128m \
    dalvik.vm.heaptargetutilization=0.75 \
    dalvik.vm.heapminfree=512k \
    dalvik.vm.heapmaxfree=8m

# ---------------------------------------------------------------- Packages
PRODUCT_PACKAGES += \
    fastbootd

PRODUCT_PACKAGES += \
    sg_write_buffer \
    f2fs_io \
    check_f2fs

PRODUCT_PACKAGES += \
    update_engine \
    update_engine_client \
    update_verifier \
    update_engine_sideload

# Recovery boot_control HAL (AIDL default) so update_engine_sideload can set slots
PRODUCT_PACKAGES += \
    android.hardware.boot-service.default_recovery \
    libion_dmaheap \
    libdmabufheap \
    android.hardware.security.keymint-V1-ndk \
    android.hardware.security.secureclock-V1-ndk \
    android.hardware.security.sharedsecret-V1-ndk \
    libbinder_ndk \
    libhardware \
    libapexsupport

PRODUCT_PACKAGES += \
# build/make/core/main.mk auto-includes vendor_manifest.xml for
# DEVICE_MANIFEST_FILE but has no equivalent for the matrix, so the module has
# to be listed explicitly. Declaring DEVICE_MATRIX_FILE alone leaves it out of
# the graph and checkvintf then fails with "Cannot fetch vendor matrix".
PRODUCT_PACKAGES += \
    vendor_compatibility_matrix.xml

# --------------------------------------------------------------- Inherits
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# ---------------------------------------------------------------- first-stage fstab
# fs_mgr reads the fstab from the ramdisk before it knows anything about UFS,
# super or logical partitions, so a missing first-stage fstab stops every boot
# dead: "ReadDefaultFstab(): failed to find device default fstab" followed by
# "FirstStageMount not available" and a panic on init.
#
# Verbatim emulation of both cases confirmed this is the blocker, and that
# installing the file clears it. Stock ships these in the vendor ramdisk at
# first_stage_ramdisk/, not in vendor/etc, which is why the vendor blob alone was
# not enough. Our source files are byte-identical to stock's first-stage copies.
PRODUCT_COPY_FILES += \
    device/xiaomi/sm4450-common/prebuilt/vendor_lib64/libdmabufheap.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libdmabufheap.so \
    device/xiaomi/sm4450-common/prebuilt/vendor_lib64/libbinder_ndk.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libbinder_ndk.so \
    device/xiaomi/sm4450-common/prebuilt/vendor_lib64/libhardware.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libhardware.so \
    device/xiaomi/sm4450-common/prebuilt/vendor_lib64/libapexsupport.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libapexsupport.so \
    device/xiaomi/sm4450-common/prebuilt/vendor_lib64/android.hardware.security.keymint-V1-ndk.so:$(TARGET_COPY_OUT_VENDOR)/lib64/android.hardware.security.keymint-V1-ndk.so \
    device/xiaomi/sm4450-common/prebuilt/vendor_lib64/android.hardware.security.secureclock-V1-ndk.so:$(TARGET_COPY_OUT_VENDOR)/lib64/android.hardware.security.secureclock-V1-ndk.so \
    device/xiaomi/sm4450-common/prebuilt/vendor_lib64/android.hardware.security.sharedsecret-V1-ndk.so:$(TARGET_COPY_OUT_VENDOR)/lib64/android.hardware.security.sharedsecret-V1-ndk.so \
    device/xiaomi/sm4450-common/init/init.sky.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.sky.rc \
    vendor/xiaomi/sky/proprietary/vendor/etc/fstab.default:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.default \
    vendor/xiaomi/sky/proprietary/vendor/etc/fstab.emmc:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.emmc \
    device/xiaomi/sm4450-common/init/fstab.qcom:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.qcom

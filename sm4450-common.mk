#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# Product configuration shared by SM4450 devices.

DEVICE_PATH := device/xiaomi/sm4450-common

# ------------------------------------------------------------- API level
# AUTHORED — overrides the platform default.
# parrot66.mk says SHIPPING_API_LEVEL := 35 (API 35 = Android 15), the level
# Qualcomm refreshed the tree for. This project targets Android 17 on
# lineage-24.0, so the product declares API 37 / Android 17.
#
# Note this variable maps to ro.product.first_api_level, which AOSP documents
# as frozen at launch. Declaring 37 is a deliberate project decision for a
# device that shipped on Android 13 (API 33); revisit if GRF/VNDK checks
# complain, and prefer BOARD_SHIPPING_API_LEVEL for the vendor-freeze value.
PRODUCT_SHIPPING_API_LEVEL := 37

# The vendor/board side is a separate variable and keeps Qualcomm's value.
# parrot66.mk's 35 is the chipset's vendor-freeze level (Android 15), not the
# device launch API. Both are frozen at their own point in time; a real tree
# carries two different numbers (cf. LineageOS sm8450-common: PRODUCT 32,
# BOARD 31).
BOARD_SHIPPING_API_LEVEL := 35

# --------------------------------------------------------- Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := true

# DERIVED (parrot66.mk)
PRODUCT_BUILD_SYSTEM_IMAGE := false
PRODUCT_BUILD_SYSTEM_OTHER_IMAGE := false
PRODUCT_BUILD_SYSTEM_DLKM_IMAGE := true
PRODUCT_BUILD_VENDOR_IMAGE := true
PRODUCT_BUILD_VENDOR_DLKM_IMAGE := true
PRODUCT_BUILD_PRODUCT_IMAGE := false
PRODUCT_BUILD_SYSTEM_EXT_IMAGE := false
PRODUCT_BUILD_ODM_IMAGE := true
PRODUCT_BUILD_CACHE_IMAGE := false
PRODUCT_BUILD_RAMDISK_IMAGE := true
PRODUCT_BUILD_RECOVERY_IMAGE := true
PRODUCT_BUILD_USERDATA_IMAGE := true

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
    qrtr-ns \
    qrtr-lookup \
    libqrtr \
    fastbootd

PRODUCT_PACKAGES += \
    sg_write_buffer \
    f2fs_io \
    check_f2fs

ifeq ($(AB_OTA_UPDATER),true)
PRODUCT_PACKAGES += \
    update_engine \
    update_engine_client \
    update_verifier \
    update_engine_sideload
endif

# --------------------------------------------------------------- Inherits
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

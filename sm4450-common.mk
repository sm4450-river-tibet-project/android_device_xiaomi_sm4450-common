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
    ro.hardware.egl=adreno \
    ro.hardware.vulkan=adreno \
    vendor.gralloc.enable_snapalloc=true \
    graphics.gpu.profiler.support=true \
    sky.qsee.done=0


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
    libdmabufheap.vendor \
    libhardware.vendor \
    libxml2.vendor \
    libandroidicu_vendor \
    libion.vendor \
    libdrm.vendor \
    libjson \
    libvmmem \
    libgatekeeper.vendor \
    libkeymaster_messages.vendor \
    android.hardware.common-V2-ndk.vendor \
    android.hardware.gatekeeper-V1-ndk.vendor \
    android.hardware.gatekeeper@1.0.vendor \
    android.hardware.keymaster@4.0.vendor \
    android.hardware.keymaster@4.1.vendor \
    android.hardware.security.keymint-V3-ndk.vendor \
    android.hardware.security.rkp-V3-ndk.vendor \
    android.hardware.security.secureclock-V1-ndk.vendor \
    android.hardware.security.sharedsecret-V1-ndk.vendor \
    android_hardware_security_keymint_V1_ndk_platform_vendor \
    android_hardware_security_secureclock_V1_ndk_platform_vendor \
    android_hardware_security_sharedsecret_V1_ndk_platform_vendor

# QTI AIDL health HAL, built from source (vendor/qcom/opensource/healthd-ext).
# BatteryService probes the AIDL service first (HealthServiceWrapperAidl ->
# IHealth/default); the stock HIDL health@2.1 blob is dropped as a build
# collision and HIDL would need hwservicemanager, which this ROM does not ship.
PRODUCT_PACKAGES += \
    android.hardware.health-service.qti

# QTI AIDL power HAL, built from source (vendor/qcom/opensource/power, AIDL V7).
# A17 HintManagerService resolves IPower via ServiceManager.waitForDeclaredService
# and dereferences SupportInfo.headroom unconditionally: with no VINTF-declared
# android.hardware.power the lookup returns null and system_server fatals in
# HintManagerService.<init>. The stock sky blob is an undeclared AIDL V1 stub
# (too old for the A17 compatibility matrix, min V5) and is dropped from the
# vendor repo; this module provides /vendor/bin/hw/android.hardware.power-service-qti,
# its rc (service vendor.power) and the VINTF fragment power.xml (V7).
PRODUCT_PACKAGES += \
    android.hardware.power-service-qti

# AOSP AIDL IR HAL (hardware/interfaces/ir/aidl/default). A17 ConsumerIrService
# throws RuntimeException in its constructor when FEATURE_CONSUMER_IR is
# advertised (vendor/etc/permissions/android.hardware.consumerir.xml) but no
# AIDL android.hardware.ir.IConsumerIr/default is declared: the framework calls
# ServiceManager.waitForDeclaredService() which returns null (the vendor
# manifest only declares the HIDL ir@1.0 instance), mHasNativeHal stays false
# and the constructor throws "FEATURE_CONSUMER_IR present, but no IR HAL loaded".
# This in-tree module installs /vendor/bin/hw/android.hardware.ir-service.example
# with its rc (service vendor.ir-default) and the android.hardware.ir V1 VINTF
# fragment, and loads the generic consumerir hw module (consumerir.default,
# built from hardware/libhardware) so IR keeps working.
PRODUCT_PACKAGES += \
    android.hardware.ir-service.example

PRODUCT_PACKAGES += \
    consumerir.default

# Vendor-variant platform libs needed by the Adreno EGL sub-driver
# (eglSubDriverAndroid.so) and by the stock/mist vendor binaries. Soong drops
# the proprietary blobs for these (lenient install-mk collision in
# generate-blobs.py), so request the vendor variants explicitly.
PRODUCT_PACKAGES += \
    vendor.qti.hardware.display.mapper@2.0.vendor \
    vendor.qti.hardware.display.mapper@3.0.vendor \
    vendor.qti.hardware.display.mapper@4.0.vendor \
    vendor.qti.hardware.display.mapperextensions@1.0.vendor \
    vendor.qti.hardware.display.mapperextensions@1.1.vendor \
    android.hardware.graphics.mapper@2.0.vendor \
    android.hardware.graphics.mapper@2.1.vendor \
    android.hardware.graphics.mapper@3.0.vendor \
    android.hardware.graphics.mapper@4.0.vendor \
    android.hardware.graphics.common@1.0.vendor \
    android.hardware.graphics.common@1.1.vendor \
    android.hardware.graphics.common@1.2.vendor \
    libgralloctypes.vendor \
    android.hardware.biometrics.fingerprint@2.1.vendor \
    android.hardware.bluetooth@1.0.vendor \
    android.hardware.camera.provider@2.5.vendor \
    android.hardware.drm@1.0.vendor \
    android.hardware.light-V2-ndk.vendor \
    android.hardware.nfc@1.0.vendor \
    android.hardware.nfc@1.2.vendor \
    android.hardware.secure_element@1.0.vendor \
    android.hardware.usb.gadget@1.0.vendor \
    android.hardware.usb@1.0.vendor \
    libaudioroute.vendor \
    libavservices_minijail.vendor \
    libcodec2.vendor \
    libcodec2_vndk.vendor \
    libhidlmemory.vendor \
    libhidltransport.vendor \
    libhwbinder.vendor \
    libjsoncpp.vendor \
    libnetutils.vendor \
    libnl.vendor \
    libprocessgroup.vendor \
    libprotobuf-cpp-full-3.9.1-vendorcompat \
    libprotobuf-cpp-lite-3.9.1-vendorcompat \
    libqti_vndfwk_detect_vendor \
    libsqlite.vendor \
    libssl.vendor \
    libui.vendor \
    libutilscallstack.vendor \
    vendor.qti.hardware.capabilityconfigstore@1.0.vendor \
    vendor.qti.hardware.perf@2.0.vendor \
    vendor.qti.hardware.perf@2.2.vendor \
    vendor.qti.hardware.servicetracker@1.2.vendor \
    vendor.qti.hardware.systemhelper@1.0.vendor

# Vendor-variant platform libs the mist4 (Android 17) display stack NEEDs.
# The mist composer/allocator/gralloc closure resolves into soong vendor rules
# that the product does not install today.
PRODUCT_PACKAGES += \
    android.frameworks.sensorservice@1.0.vendor \
    android.hardware.graphics.allocator-V2-ndk.vendor \
    android.hardware.graphics.allocator@2.0.vendor \
    android.hardware.graphics.allocator@3.0.vendor \
    android.hardware.graphics.allocator@4.0.vendor \
    android.hardware.graphics.bufferqueue@1.0.vendor \
    android.hardware.graphics.bufferqueue@2.0.vendor \
    android.hardware.graphics.common-V5-ndk.vendor \
    android.hardware.graphics.composer3-V3-ndk.vendor \
    android.hardware.media@1.0.vendor \
    android.hardware.sensors@1.0.vendor \
    android.hidl.token@1.0-utils.vendor \
    android.hidl.token@1.0.vendor \
    libfmq.vendor \
    libgui.vendor \
    liblzma.vendor \
    libunwindstack.vendor \
    vendor.display.config@2.0.vendor \
    vendor.qti.hardware.display.allocator@3.0.vendor \
    vendor.qti.hardware.display.mapperextensions@1.2.vendor \
    vendor.qti.hardware.display.mapperextensions@1.3.vendor

# Round-2 vendor-variant libs (DESL-7): libs still missing from the flashed vendor image
# after the DESL-4/5 rebuild. 21 soong modules (vendor variant) + 4 vendor-only modules.
PRODUCT_PACKAGES += \
    android.hardware.camera.provider@2.6.vendor \
    android.hardware.drm@1.1.vendor \
    android.hardware.gnss@1.0.vendor \
    android.hardware.media.c2@1.0.vendor \
    android.hardware.secure_element@1.1.vendor \
    android.hardware.thermal@1.0.vendor \
    android.hardware.thermal@2.0.vendor \
    android.hardware.usb.gadget@1.1.vendor \
    android.hardware.usb@1.1.vendor \
    android.hidl.allocator@1.0.vendor \
    android.hidl.memory.block@1.0.vendor \
    android.system.net.netd@1.1.vendor \
    com.dsi.ant@1.0.vendor \
    libcamera2ndk_vendor \
    libchrome.vendor \
    libcodec2_hal_common.vendor \
    libcurl.vendor \
    libgui_vendor \
    libwfdaac_vendor \
    libwifi-hal \
    libwpa_client \
    vendor.display.config@1.0.vendor \
    vendor.qti.hardware.display.allocator@4.0.vendor \
    vendor.qti.hardware.display.composer@3.0.vendor \
    vendor.qti.hardware.perf@2.3.vendor

# Power HAL (android.hardware.power-service-qti) links the AIDL display config
# interface directly: NEEDED vendor.qti.hardware.display.config-V12-ndk.so.
# The module (vendor/qcom/opensource/commonsys-intf/display, aidl_interface
# vendor.qti.hardware.display.config V12, vendor_available) had no
# PRODUCT_PACKAGES entry, so Soong built the vendor variant but never installed
# it to /vendor/lib64 and the HAL failed with CANNOT LINK, stalling
# PowerManagerService on android.hardware.power.IPower/default.
# The aidl_interface lives in a non-root Soong namespace
# (soong_namespace{} in vendor/qcom/opensource/commonsys-intf/display), so its
# modules are only exported to Make when that namespace is listed in
# PRODUCT_SOONG_NAMESPACES; without it PRODUCT_PACKAGES fails with
# "non-existent modules".
# Exporting the namespace also exposes every other aidl_interface in it, whose
# source-built vendor variants install to the same /vendor/lib64 paths as five
# stock QCOM blobs (color-V1, composer3-V1, config-V7, demura-V1, postproc-V1).
# Those blobs were dropped from vendor/xiaomi/sky (kati "overriding commands"),
# so the source-built vendor variants are packaged here instead.
PRODUCT_SOONG_NAMESPACES += \
    vendor/qcom/opensource/commonsys-intf/display

PRODUCT_PACKAGES += \
    vendor.qti.hardware.display.config-V12-ndk.vendor \
    vendor.qti.hardware.display.color-V1-ndk.vendor \
    vendor.qti.hardware.display.composer3-V1-ndk.vendor \
    vendor.qti.hardware.display.config-V7-ndk.vendor \
    vendor.qti.hardware.display.demura-V1-ndk.vendor \
    vendor.qti.hardware.display.postproc-V1-ndk.vendor

PRODUCT_PACKAGES += \
# build/make/core/main.mk auto-includes vendor_manifest.xml for
# DEVICE_MANIFEST_FILE but has no equivalent for the matrix, so the module has
# to be listed explicitly. Declaring DEVICE_MATRIX_FILE alone leaves it out of
# the graph and checkvintf then fails with "Cannot fetch vendor matrix".
PRODUCT_PACKAGES += \
    vndservicemanager \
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
    device/xiaomi/sm4450-common/init/init.sky.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.sky.rc \
    vendor/xiaomi/sky/proprietary/vendor/etc/fstab.default:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.default \
    vendor/xiaomi/sky/proprietary/vendor/etc/fstab.emmc:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.emmc \
    device/xiaomi/sm4450-common/init/fstab.qcom:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.qcom

# /vendor/firmware_mnt, /vendor/dsp and /vendor/bt_firmware are fstab.qcom
# mountpoints. /vendor is a read-only image, so those empty directories have
# to ship in the image or fs_mgr cannot mount the modem/dsp/bluetooth
# partitions (adsp.mdt/adsp.b* for ADSP live on the modem one). They are
# installed by the prebuilt_any placeholder modules in Android.bp; a
# PRODUCT_COPY_FILES entry into /vendor/firmware_mnt breaks Soong fsgen
# ("Path is outside directory: ../firmware_mnt", the dest dir is not in its
# install-path table).
PRODUCT_PACKAGES += \
    firmware_mnt_mountpoint \
    dsp_mountpoint \
    bt_firmware_mountpoint

# Audio: the mist4 A17 AIDL audio HAL (audiohalservice.qti) links the
# soundtrigger AIDL ndk libs, whose stock vendor blobs are dropped by
# generate-blobs.py as collisions with the platform AIDL interface modules.
# Package the source-built vendor variants so /vendor/lib64 has them.
PRODUCT_PACKAGES += \
    android.hardware.soundtrigger3-V1-ndk.vendor \
    android.media.soundtrigger.types-V1-ndk.vendor

# Audio: the mist4 A17 AIDL audio core HAL (libaudiocorehal.qti.so /
# libaudiocorehal.default.so) links libaudioserviceexampleimpl.so, which in turn
# links libtinyalsav2.so. Both come from platform source modules
# (hardware/interfaces/audio/aidl/default, external/tinyalsa_new) whose vendor
# install targets shadowed the stock blobs; package them here.
PRODUCT_PACKAGES += \
    libaudioserviceexampleimpl \
    libtinyalsav2.vendor

# Audio: AIDL ndk / util libs NEEDED by the mist4 A17 audio core+effect HAL
# chain (libaudiocorehal.qti.so, libaudiocorehal.default.so,
# libaudioeffecthal.qti.so, libsoundtriggerhal.qti.so, libpalipcservice.so).
# Their stock vendor blobs are dropped by generate-blobs.py collisions with the
# platform AIDL interface modules, so package the source-built vendor variants.
PRODUCT_PACKAGES += \
    android.hardware.audio.core-V2-ndk.vendor \
    android.hardware.audio.effect-V2-ndk.vendor \
    android.hardware.audio.core.sounddose-V1-ndk.vendor \
    android.media.audio.common.types-V2-ndk.vendor \
    android.media.audio.common.types-V3-ndk.vendor \
    qti-audio-types-aidl-V1-ndk.vendor \
    libmediautils_vendor.vendor \
    libtinycompress

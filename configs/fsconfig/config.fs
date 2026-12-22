# Vendor AIDs for SM4450, taken from the device's own /vendor/etc/passwd
# and /vendor/etc/group. Without these the platform generates EMPTY
# vendor/etc/passwd and host_init_verifier fails with getpwnam on the
# init scripts that reference these users/groups.

# Format: build/make/tools/fs_config (see device/google/sdv/*/config.fs).

[AID_VENDOR_QTI_DIAG]
value: 2901

[AID_VENDOR_QDSS]
value: 2902

[AID_VENDOR_RFS]
value: 2903

[AID_VENDOR_RFS_SHARED]
value: 2904

[AID_VENDOR_ADPL_ODL]
value: 2905

[AID_VENDOR_QRTR]
value: 2906

[AID_VENDOR_THERMAL]
value: 2907

[AID_VENDOR_FASTRPC]
value: 2908

[AID_VENDOR_QTR]
value: 2909

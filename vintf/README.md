# vintf

`manifest_ravelin.xml` is the vendor device manifest shipped by CLO at
`clo/la/platform/vendor/qcom/parrot66`, branch
`qcom-devices.lnx.15.0.r4-rel` (107 lines). It is **not yet wired** into the
build.

Why not: the device manifest is normally produced by vendor blob extraction,
which emits it alongside the HALs it actually installs. Wiring a static copy now
would declare HALs the extracted blobs may not provide, failing VINTF
compatibility checking at boot.

`framework_manifest.xml` from the same repo is a 39-line framework manifest
declaring only `vendor.qti.hardware.radio.atcmdfwd`; also reference material.

Neither is a *compatibility matrix*. The previously referenced
`compatibility_matrix.xml` and `framework_compatibility_matrix.xml` do not exist
in the CLO tree, so the `DEVICE_*_MATRIX_FILE` assignments were removed rather
than pointed at empty files.

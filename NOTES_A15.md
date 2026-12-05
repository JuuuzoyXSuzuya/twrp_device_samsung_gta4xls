# A15 (P625XXS6BYH1) build note

The working image in release `v3.7.0_12.1-a15` was built using A15 stock components pulled from the device:

- Kernel: stock boot kernel (Linux 5.10.223-android12-9, P625XXS6BYH1)
- DTB: stock vendor_boot dtb (232288 bytes)
- Recovery DTBO: stock dtbo partition (442016 bytes, 3 entries)
- Ramdisk modules: A15 vendor_boot ramdisk modules (same names, A15 vermagic)

Using Android 16 dump prebuilts (kernel 5.10.237 / A16 DTBO) on P625XXS6BYH1 caused boot failure (`dt load fail` / SVB fail).

For Odin flashing use `twrp-3.7.0_12.1-gta4xls-a15.tar.md5` (recovery only). If AVB blocks boot, flash `vbmeta-veroff-flags2.tar.md5` (flags=2).

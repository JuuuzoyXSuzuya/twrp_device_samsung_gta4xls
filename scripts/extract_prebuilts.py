#!/usr/bin/env python3
"""
Extracts the prebuilts needed to build TWRP for SM-P625 (gta4xls) out of a
full stock firmware dump laid out like Van-Firmware-Dumps/samsung/gta4xls.

Inputs (inside <src>):
    boot/kernel              - raw kernel Image (already extracted by the dump)
    boot.img                 - stock boot image (may carry a base dtb)
    dtbo.img                 - stock dtbo (GTA4XLS_EUR_OPEN overlays)
    vendor_dlkm/lib/modules  - stock kernel modules

Outputs (inside <dest>):
    kernel/Image
    kernel/dtb
    recovery_dtbo
    kernel/modules/lib/modules/*
"""

import os
import shutil
import struct
import subprocess
import sys

FDT_MAGIC = b"\xd0\x0d\xfe\xed"


def fdt_blobs(data):
    """Yield (offset, size) for every flattened device tree blob in data."""
    pos = 0
    while True:
        idx = data.find(FDT_MAGIC, pos)
        if idx < 0:
            return
        if idx + 8 <= len(data):
            (total,) = struct.unpack(">I", data[idx + 4:idx + 8])
            if 64 <= total <= len(data) - idx:
                yield idx, total
                pos = idx + total
                continue
        pos = idx + 1


def unpack_bootimg(script, img, outdir):
    os.makedirs(outdir, exist_ok=True)
    try:
        subprocess.run(
            [sys.executable, script, "--boot_img", img, "--out", outdir],
            check=True, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT)
    except subprocess.CalledProcessError as exc:
        print(f"    unpack of {img} failed: {exc}")
        return None
    return outdir


def find_dtb(src, unpack_script, workdir):
    candidates = []

    # 1) Proper unpack of boot.img (handles header v2/v3/v4)
    boot_img = os.path.join(src, "boot.img")
    if os.path.isfile(boot_img):
        out = unpack_bootimg(unpack_script, boot_img, os.path.join(workdir, "boot"))
        if out:
            print("    boot.img contents:", sorted(os.listdir(out)))
            dtb = os.path.join(out, "dtb")
            if os.path.isfile(dtb) and os.path.getsize(dtb) > 0:
                candidates.append(("boot.img:dtb", dtb))

    # 2) DTB appended to the kernel image itself
    kernel = os.path.join(src, "boot", "kernel")
    if os.path.isfile(kernel):
        data = open(kernel, "rb").read()
        blobs = list(fdt_blobs(data))
        print(f"    FDT blobs inside boot/kernel: {blobs}")
        for idx, size in blobs:
            path = os.path.join(workdir, f"kernel_dtb_{idx}.dtb")
            with open(path, "wb") as fh:
                fh.write(data[idx:idx + size])
            candidates.append((f"boot/kernel@{idx}", path))

    # 3) recovery.img / vendor_boot.img as a last resort
    for name in ("recovery.img", "vendor_boot.img"):
        img = os.path.join(src, name)
        if not os.path.isfile(img):
            continue
        out = unpack_bootimg(unpack_script, img, os.path.join(workdir, name))
        if out:
            print(f"    {name} contents:", sorted(os.listdir(out)))
            dtb = os.path.join(out, "dtb")
            if os.path.isfile(dtb) and os.path.getsize(dtb) > 0:
                candidates.append((f"{name}:dtb", dtb))

    if not candidates:
        return None, None

    # Prefer an explicit dtb field, otherwise the last appended blob.
    for origin, path in candidates:
        if path.endswith("dtb") and "kernel@" not in origin:
            return origin, path
    return candidates[-1]


def main():
    if len(sys.argv) != 4:
        sys.exit("usage: extract_prebuilts.py <src> <dest> <unpack_bootimg.py>")

    src, dest, unpack_script = sys.argv[1:4]
    workdir = os.path.join(dest, ".work")
    os.makedirs(os.path.join(dest, "kernel", "modules", "lib", "modules"), exist_ok=True)

    kernel = os.path.join(src, "boot", "kernel")
    if not os.path.isfile(kernel):
        sys.exit(f"ERROR: {kernel} not found")
    shutil.copy2(kernel, os.path.join(dest, "kernel", "Image"))
    print(f">>> Image: {os.path.getsize(kernel)} bytes")

    origin, dtb = find_dtb(src, unpack_script, workdir)
    if not dtb:
        sys.exit("ERROR: could not locate a base dtb in the dump")
    shutil.copy2(dtb, os.path.join(dest, "kernel", "dtb"))
    print(f">>> dtb: {os.path.getsize(dtb)} bytes (from {origin})")

    dtbo = os.path.join(src, "dtbo.img")
    if not os.path.isfile(dtbo):
        sys.exit("ERROR: dtbo.img not found")
    shutil.copy2(dtbo, os.path.join(dest, "recovery_dtbo"))
    print(f">>> dtbo: {os.path.getsize(dtbo)} bytes")

    # The stock recovery ramdisk carries the full module set that goes with
    # this kernel, already ordered for recovery in modules.load.recovery
    # (panel + himax touch included). vendor_dlkm only has two extras.
    mods_dst = os.path.join(dest, "kernel", "modules", "lib", "modules")
    mods_src = None
    for candidate in (os.path.join(src, "recovery", "ramdisk", "lib", "modules"),
                      os.path.join(src, "vendor_dlkm", "lib", "modules")):
        if os.path.isdir(candidate):
            mods_src = candidate
            break
    if not mods_src:
        print("WARNING: no kernel modules found in the dump")
    else:
        print(f">>> modules from {os.path.relpath(mods_src, src)}")
        for entry in sorted(os.listdir(mods_src)):
            s = os.path.join(mods_src, entry)
            if os.path.isfile(s):
                shutil.copy2(s, os.path.join(mods_dst, entry))
        count = len([f for f in os.listdir(mods_dst) if f.endswith(".ko")])
        print(f">>> modules: {count}")
        order = os.path.join(mods_dst, "modules.load.recovery")
        if os.path.isfile(order):
            missing = [m for m in open(order).read().split()
                       if not os.path.isfile(os.path.join(mods_dst, m))]
            print(f">>> modules.load.recovery: {len(open(order).read().split())} entries, "
                  f"{len(missing)} missing")
            if missing:
                print("    missing: " + ", ".join(missing[:10]))
        else:
            print("WARNING: modules.load.recovery missing, init will not load modules")

    shutil.rmtree(workdir, ignore_errors=True)


if __name__ == "__main__":
    main()

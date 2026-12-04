#!/usr/bin/env bash
#
# Downloads the stock SM-P625 (gta4xls) prebuilts we need for the TWRP build:
#   - Image      (vendor kernel extracted from stock boot.img)
#   - dtb        (base device tree)
#   - recovery_dtbo (GTA4XLS_EUR_OPEN overlay, stock dtbo.img)
#   - lib/modules (stock kernel modules: touch, panel, usb, ...)
#
# Source: Van-Firmware-Dumps/samsung/gta4xls on GitLab (full firmware dump,
# Android 16 / P625XXS9CZB6). Only the required subtrees are checked out.
#
set -euo pipefail

DEST="${1:?usage: fetch-prebuilts.sh <prebuilt-dir>}"

REPO="https://gitlab.com/Van-Firmware-Dumps/samsung/gta4xls.git"
REF="gta4xlsxx-user-16-BP2A.250605.031.A3-P625XXS9CZB6-release-keys-7407"
TMP="$(mktemp -d)"

echo ">>> fetching prebuilts from ${REPO} (${REF})"
git clone --depth 1 --branch "$REF" --filter=blob:none --sparse "$REPO" "$TMP/src"

declare -a WANT=(boot dtbo aosp-device-tree/prebuilts)
if git -C "$TMP/src" ls-tree -d --name-only HEAD | grep -qx vendor_dlkm; then
    WANT+=(vendor_dlkm)
elif git -C "$TMP/src" ls-tree -d --name-only HEAD | grep -qx vendor; then
    WANT+=(vendor/lib/modules)
fi
echo ">>> sparse-checkout: ${WANT[*]}"
git -C "$TMP/src" sparse-checkout set "${WANT[@]}"

mkdir -p "$DEST/kernel/modules/lib/modules"

cp "$TMP/src/boot/kernel" "$DEST/kernel/Image"
cp "$TMP/src/aosp-device-tree/prebuilts/dtb.img" "$DEST/kernel/dtb"
cp "$TMP/src/dtbo.img" "$DEST/recovery_dtbo"

for d in vendor_dlkm/lib/modules vendor/lib/modules; do
    if [ -d "$TMP/src/${d}" ]; then
        echo ">>> modules from ${d}"
        cp -a "$TMP/src/${d}/." "$DEST/kernel/modules/lib/modules/"
        break
    fi
done

# Sanity checks
fdt_magic() { xxd -p -l 4 "$1" | tr -d '\n'; }

[ "$(stat -c%s "$DEST/kernel/Image")" -gt 10000000 ] || { echo "ERROR: Image looks wrong"; exit 1; }
[ "$(fdt_magic "$DEST/kernel/dtb")" = "d00dfeed" ] || { echo "ERROR: dtb is not a flattened device tree"; exit 1; }
[ "$(fdt_magic "$DEST/recovery_dtbo")" = "d7b7ab1e" ] || echo "WARNING: dtbo magic is not 0xd7b7ab1e (may still be a valid dt table)"

MOD_COUNT=$(find "$DEST/kernel/modules/lib/modules" -name '*.ko' | wc -l)
echo ">>> modules: ${MOD_COUNT}"
if [ "$MOD_COUNT" -eq 0 ]; then
    echo "WARNING: no kernel modules found, touch/panel may not work in recovery"
fi

rm -rf "$TMP"
echo ">>> prebuilts ready in $DEST"

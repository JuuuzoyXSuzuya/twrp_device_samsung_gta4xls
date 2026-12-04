#!/usr/bin/env bash
#
# Downloads and extracts the stock SM-P625 (gta4xls) prebuilts we need for the
# TWRP build:
#   - Image          (vendor kernel from stock boot.img)
#   - dtb            (base device tree, from boot.img or appended to the kernel)
#   - recovery_dtbo  (GTA4XLS_EUR_OPEN overlays, stock dtbo.img)
#   - lib/modules    (stock kernel modules: touch, panel, usb, ...)
#
# Source: Van-Firmware-Dumps/samsung/gta4xls on GitLab (Android 16, P625XXS9CZB6).
#
set -euo pipefail

DEST="${1:?usage: fetch-prebuilts.sh <prebuilt-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

REPO="https://gitlab.com/Van-Firmware-Dumps/samsung/gta4xls.git"
REF="gta4xlsxx-user-16-BP2A.250605.031.A3-P625XXS9CZB6-release-keys-7407"
TMP="$(mktemp -d)"

echo ">>> fetching prebuilts from ${REPO} (${REF})"
git clone --depth 1 --branch "$REF" --filter=blob:none --sparse "$REPO" "$TMP/src"

declare -a WANT=(boot dtbo recovery/ramdisk/lib/modules)
if git -C "$TMP/src" ls-tree -d --name-only HEAD | grep -qx vendor_dlkm; then
    WANT+=(vendor_dlkm)
fi
echo ">>> sparse-checkout: ${WANT[*]}"
git -C "$TMP/src" sparse-checkout set "${WANT[@]}"

echo ">>> fetch unpack_bootimg.py from AOSP"
curl -fsSL --retry 5 --retry-delay 5 -o "$TMP/ub.b64" \
    "https://android.googlesource.com/platform/system/tools/mkbootimg/+/refs/heads/main/unpack_bootimg.py?format=TEXT"
base64 -d "$TMP/ub.b64" > "$TMP/unpack_bootimg.py"

echo ">>> extract"
mkdir -p "$DEST"
python3 "${SCRIPT_DIR}/extract_prebuilts.py" "$TMP/src" "$DEST" "$TMP/unpack_bootimg.py"

echo ">>> result:"
find "$DEST" -maxdepth 4 -type f -printf '    %-70p %10s\n' | sort
echo ">>> prebuilts ready in $DEST"
rm -rf "$TMP"

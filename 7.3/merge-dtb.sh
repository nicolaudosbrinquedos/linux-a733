#!/bin/bash
# merge-dtb.sh - put overlays into the board DTB (the firmware loads one DTB and applies no overlays).
#
#   ./merge-dtb.sh <output.dtb> <overlay>...      e.g. ./merge-dtb.sh board.dtb lcd cam2 i2c1
#
# Needs fdtoverlay (package device-tree-compiler) and a finished build.sh.
# SPDX-License-Identifier: GPL-2.0
set -euo pipefail
D=$(cd "$(dirname "$0")" && pwd)/work/dtb
[ $# -ge 2 ] || { sed -n '4p' "$0"; ls "$D/overlays" 2>/dev/null; exit 1; }
out=$1; shift

ovl=()
for o in "$@"; do ovl+=("$D/overlays/$o.dtbo"); done
fdtoverlay -i "$D/sun60i-a733-orangepi-4-pro.dtb" -o "$out" "${ovl[@]}"

#!/bin/bash
# build.sh - build Linux 7.3 for the Orange Pi 4 Pro (Allwinner A733) from pinned sources.
#
#   [JOBS=n] [KERNEL_GIT=url] ./build.sh   cross-builds on x86-64 (needs gcc-aarch64-linux-gnu) or natively on arm64
#
# Output in ./work: out/arch/arm64/boot/Image, dtb/ (board DTB and overlays) and modules/lib/modules/<version>.
#
# Sources (all GPL-2.0):
#   Linux 7.3.11         stable tree, commit pinned below
#   patches/armbian/     armbian/build 3342199, patch/kernel/archive/sun60iw2-7.3 (see README.md for the one left out)
#   patches/a733/        this repository: Orange Pi 4 Pro board, vendor drivers, fixes
#   radxa-pkg/aic8800    WiFi driver (SDIO and USB), commit pinned below, with its own patches and aic8800/
#
# WiFi/Bluetooth firmware is not built or shipped here (it is not GPL).
#
# SPDX-License-Identifier: GPL-2.0
set -euo pipefail
KERNEL_GIT=${KERNEL_GIT:-https://gitlab.com/linux-kernel/stable.git}
KERNEL_COMMIT=5e357b17c0c27529e0b1b9f1cf9abac3050b4d6f
KERNEL_TREE=62445b9be3e37938fe274a010d9f56044e112424
AIC_GIT=https://github.com/radxa-pkg/aic8800.git
AIC_COMMIT=d0b8883ce132d1d80b81ba1677a62ddf1f1d2cd9
BOARD=sun60i-a733-orangepi-4-pro
HERE=$(cd "$(dirname "$0")" && pwd)
W=$HERE/work; mkdir -p "$W"
K=$W/linux; A=$W/aic8800

# fetch <dir> <url> <commit>
fetch() {
  git init -q "$1"
  git -C "$1" fetch -q --depth 1 "$2" "$3"
  git -C "$1" checkout -q FETCH_HEAD
}
# apply <tree> <patch directory> <series file>
apply() {
  local p
  while read -r p; do
    (cd "$1" && patch -s -f -p1 --no-backup-if-mismatch) < "$2/$p" || { echo "failed: $p"; exit 1; }
  done < "$3"
}

echo "== 1. kernel 7.3.11 + patches"
if [ ! -e "$W/.kernel-ready" ]; then
  rm -rf "$K"
  fetch "$K" "$KERNEL_GIT" "$KERNEL_COMMIT"
  apply "$K" "$HERE/patches/armbian" "$HERE/patches/armbian/series"
  apply "$K" "$HERE/patches/a733" "$HERE/patches/a733/series"
  git -C "$K" add -A
  tree=$(git -C "$K" write-tree)
  [ "$tree" = "$KERNEL_TREE" ] || { echo "patched tree is $tree, expected $KERNEL_TREE"; exit 1; }
  touch "$W/.kernel-ready"
fi

echo "== 2. kernel, modules, device trees"
M=(make -C "$K" O="$W/out" ARCH=arm64 LOCALVERSION=-a733 KBUILD_BUILD_USER=build KBUILD_BUILD_HOST=linux-a733
   -j"${JOBS:-$(nproc)}")
[ "$(uname -m)" = aarch64 ] || M+=(CROSS_COMPILE=aarch64-linux-gnu-)
mkdir -p "$W/out"
[ -f "$W/out/.config" ] || "${M[@]}" orangepi4pro_defconfig
"${M[@]}" Image modules dtbs
rm -rf "$W/modules" "$W/dtb"
"${M[@]}" INSTALL_MOD_PATH="$W/modules" INSTALL_MOD_STRIP=1 modules_install
mkdir -p "$W/dtb/overlays"
cp "$W/out/arch/arm64/boot/dts/allwinner/$BOARD.dtb" "$W/dtb/"
for o in "$W/out/arch/arm64/boot/dts/allwinner/$BOARD"-*.dtbo; do
  o2=${o##*/$BOARD-}; cp "$o" "$W/dtb/overlays/$o2"
done
KREL=$(cat "$W/out/include/config/kernel.release")

echo "== 3. AIC8800 WiFi drivers"
if [ ! -e "$W/.aic-ready" ]; then
  rm -rf "$A"
  fetch "$A" "$AIC_GIT" "$AIC_COMMIT"
  # Two files have CRLF line ends, the patches for them do not.
  sed -i 's/\r$//' "$A"/src/USB/driver_fw/drivers/aic8800/aic_load_fw/{aicbluetooth.c,aic_bluetooth_main.c}
  # Series of the driver itself, without its two firmware path changes: the files stay where 6.18 has them.
  apply "$A" "$A/debian/patches" "$HERE/aic8800/series"
  (cd "$A" && patch -s -f -p1 --no-backup-if-mismatch) < "$HERE/aic8800/0001-aic8800-linux-7.3.patch"
  touch "$W/.aic-ready"
fi
# Firmware: SDIO in /usr/lib/firmware/aic8800d80, USB in /lib/firmware/aic8800D80.
SDIO=(M="$A/src/SDIO/driver_fw/driver/aic8800" CONFIG_AIC8800_BTLPM_SUPPORT=n
      CONFIG_AIC_FW_PATH=/usr/lib/firmware/aic8800d80)
USB=(M="$A/src/USB/driver_fw/drivers/aic8800" AIC_FDRV_NAME=aic8800_fdrv_usb)
INST=(INSTALL_MOD_PATH="$W/modules" INSTALL_MOD_STRIP=1)
"${M[@]}" "${SDIO[@]}" modules
"${M[@]}" "${SDIO[@]}" "${INST[@]}" INSTALL_MOD_DIR=updates/aic8800 modules_install
"${M[@]}" "${USB[@]}" modules
"${M[@]}" "${USB[@]}" "${INST[@]}" INSTALL_MOD_DIR=updates/aic8800-usb modules_install

echo
echo "Built $KREL"
ls -l "$W/out/arch/arm64/boot/Image" "$W/dtb/$BOARD.dtb"
ls "$W/dtb/overlays"
echo "modules: $W/modules/lib/modules/$KREL"

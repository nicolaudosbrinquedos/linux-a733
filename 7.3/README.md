# Linux 7.3 for the Orange Pi 4 Pro

Linux 7.3.11 with everything the board has: the port of this repository's 6.18 kernel, plus the cameras and the MIPI
display, which 6.18 did not have. For Ubuntu 26.04 through the edk2-a733 firmware.

**Status: it compiles, and nothing in this directory has run on the board yet.** The 6.18 kernel in the parent
directory stays the tested one.

```sh
sudo apt install build-essential gcc-aarch64-linux-gnu flex bison bc libssl-dev libelf-dev device-tree-compiler git
./build.sh                              # kernel, modules, WiFi drivers, board DTB, overlays -> work/
./merge-dtb.sh board.dtb lcd cam2 i2c1  # the board DTB with the overlays you want
```

## Contents

| Path | What |
|---|---|
| `build.sh` | Fetches the pinned sources, applies the patches, checks the resulting tree hash, builds |
| `patches/armbian/` | The A733 series of [armbian/build](https://github.com/armbian/build) at `3342199` (`sun60iw2-7.3`), in the order of `series` |
| `patches/a733/` | Our patches on top: board device tree, overlays, `orangepi4pro_defconfig`, vendor drivers, fixes |
| `aic8800/` | WiFi driver: the patches used from the driver's own repository (`series`) and one of ours |
| `merge-dtb.sh` | Merges overlays into the board DTB; the firmware does not apply overlays |

One Armbian patch is left out: `0236-pinctrl-sunxi-a733-use-adaptive-voltage`. It sets the pin voltage mode to `10`,
while the A733 manual (18.14.6.1) and mainline (`04b93ac5f082`, tested on an Orange Pi 4 Pro) use `01` for automatic.
`patches/a733/0007` is the mainline fix.

## Where each part comes from

| Part | Driver in 7.3 |
|---|---|
| HDMI, HDMI audio | sun4i-drm and dw-hdmi (Armbian series); I2S from our device tree |
| MIPI DSI, 10.1" panel with touch | sun4i-drm, sun6i-mipi-dphy and panel-ilitek-ili9881c, extended here; overlay `lcd` |
| Cameras (IMX219, OV13850) | Allwinner VIN, ported here; overlays `cam1`, `cam2` |
| Video decoder and encoder (Cedar) | Allwinner driver, ported here; needs the libcedarc user space |
| G2D, deinterlacer | Allwinner drivers, ported here |
| IOMMU of those engines, 40-pin PWM | Allwinner drivers, ported here |
| GPU | drm/imagination, 1008 MHz at 800 mV |
| NPU | etnaviv |
| WiFi and Bluetooth | aic8800, out of tree |

## Overlays

Everything on the 40-pin header is off in the base DTB, as on the vendor image. One overlay per function:
`i2c0` `i2c1` `i2c2` `i2c3` `spi3` `uart7` `uart8` `pwm0` `pwm2` `pwm3` `pwm4` `pwm5` `pwm6` `pwm7` `spwm2`.

| Overlay | Note |
|---|---|
| `lcd` | 10.1" MIPI panel, backlight and touch |
| `cam1` | Uses PB9/PB10, the pins of the debug console: **the serial console is off with this overlay** |
| `cam2` | |
| `emmc` | Only with a working module: a dead one costs about 35 s per boot |
| `usb-device` | The USB-C port as a device (adb) instead of a host |

## To check on the board first

Boot with the 6.18 entry still in GRUB. Then, in this order: boot and NVMe, HDMI, Ethernet, WiFi, GPU, HDMI audio,
Cedar, NPU, panel, cameras. The camera image processing (exposure, white balance) runs in an Allwinner user space
library that is not part of the kernel.

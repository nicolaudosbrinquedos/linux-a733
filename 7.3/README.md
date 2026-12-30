# Linux 7.3 for the Orange Pi 4 Pro

Linux 7.3.11 with everything the board has: the port of this repository's 6.18 kernel, plus the cameras and the MIPI
display, which 6.18 did not have. For Ubuntu 26.04 through the edk2-a733 firmware.

**Status: kernel, modules, WiFi, device tree and the 21 overlays compile without errors. Nothing has run on the board yet.**
The 6.18 kernel in the parent directory stays the tested one.

```sh
sudo apt install build-essential gcc-aarch64-linux-gnu flex bison bc libssl-dev libelf-dev device-tree-compiler git
./build.sh                              # kernel, modules, WiFi drivers, board DTB, overlays -> work/
./merge-dtb.sh board.dtb lcd cam2 i2c1  # the board DTB with the overlays you want
```

## Contents

| Path | What |
|---|---|
| `build.sh` | Fetches the pinned sources, applies the patches, checks the resulting tree hash, builds |
| `PATCHES.md` | Every patch: what it is for, where it comes from, and where the 6.18 patches went |
| `patches/armbian/` | The A733 series of [armbian/build](https://github.com/armbian/build) at `3342199` (`sun60iw2-7.3`), in the order of `series`: 237 of its 238 patches |
| `patches/a733/` | Our 60 patches on top: board device tree, overlays, `orangepi4pro_defconfig`, vendor drivers, fixes |
| `aic8800/` | WiFi driver: the patches used from the driver's own repository (`series`) and one of ours |
| `merge-dtb.sh` | Merges overlays into the board DTB; the firmware does not apply overlays |
| `userspace/` | Xorg configuration and udev rule for the new display driver; they also work with 6.18 |

One Armbian patch is left out: `0236-pinctrl-sunxi-a733-use-adaptive-voltage`. It sets the pin voltage mode to `10`,
while the A733 manual (18.14.6.1) and mainline (`04b93ac5f082`, tested on an Orange Pi 4 Pro) use `01` for automatic.
`patches/a733/0007` is the mainline fix.

## Where each part comes from

| Part | Driver in 7.3 |
|---|---|
| HDMI, HDMI audio | sun4i-drm and dw-hdmi (Armbian series); I2S from our device tree; `0046` calculates the PLL for modes that the table lacks, such as 1366x768 at 85.5 MHz (same fix as in U-Boot) |
| MIPI DSI, 10.1" panel with touch | sun4i-drm, sun6i-mipi-dphy and panel-ilitek-ili9881c, extended here; overlay `lcd` |
| Cameras (IMX219, OV13850, OV5647) | Allwinner VIN, ported here; overlays `cam1`, `cam2`, `cam1-ov5647` |
| Video decoder and encoder (Cedar) | Allwinner driver, ported here; needs the libcedarc user space |
| G2D, deinterlacer | Allwinner drivers, ported here |
| IOMMU of those engines, 40-pin PWM | Allwinner drivers, ported here |
| GPU | drm/imagination, 1008 MHz at 800 mV |
| NPU | etnaviv |
| WiFi and Bluetooth | aic8800, out of tree |
| Ethernet and Bluetooth addresses | From the chip ID, as in the vendor driver, so they stay the ones of 6.18 (`0048`) |
| Crypto engine, hardware RNG | sun8i-ce, extended here (AES and 3DES in CBC and ECB, MD5, SHA1, SHA2) |

`0027` to `0030` are the kernel changes of the `rdp-vulkan` branch, ported from 6.18: GPU timestamps, timeline syncobj in
the display driver, the PCIe reset for a cold NVMe start, and the workqueue guard. The Mesa patches of that branch work
unchanged, they use the same kernel interface.

## Overlays

Everything on the 40-pin header is off in the base DTB, as on the vendor image. One overlay per function:
`i2c0` `i2c1` `i2c2` `i2c3` `spi3` `uart7` `uart8` `pwm0` `pwm2` `pwm3` `pwm4` `pwm5` `pwm6` `pwm7` `spwm2`.
`spi3` uses the pins of `i2c2` and `i2c3`: choose one or the other.

| Overlay | Note |
|---|---|
| `lcd` | 10.1" MIPI panel, backlight and touch |
| `cam1` | Uses PB9/PB10 (I2C8). The debug console is on PB0/PB1, so both work together |
| `cam1-ov5647` | Raspberry Pi camera module V1.3 on CAM1, instead of `cam1`. The connector has the 15 signals of the Raspberry Pi one in the same order (schematic V1.3.2, sheet 10). Not tested on the board |
| `cam2` | Works together with `cam1` or `cam1-ov5647` |
| `emmc` | Only with a working module: a dead one costs about 35 s per boot. HS200 |
| `emmc-hs400` | On top of `emmc`. Test it on a module that holds nothing you need: if the mode fails, the card is not detected at all |
| `usb-device` | The blue port as a USB 2.0 device (adb) instead of a host. **Connect the cable to the other computer only after this kernel has started:** the port feeds 5 V until then. The black port below shares that 5 V switch and goes off too. The USB-C port is power only |

## Sources of the board device tree

Every pin and supply was checked against the schematic of the board
([V1.3.2, 2026-01-09](https://github.com/HBConline/orangepi4pro-skill/tree/master/schematics)), the user manual, the
boot0 of a real board, and the Armbian port of this board (`armbian/build`, `orangepi4pro.csc` and
`patch/kernel/archive/sun60iw2-opi-vendor`). Points where the sources differ:

| Part | What differs | Used here |
|---|---|---|
| Debug console | See below | PB0/PB1, function 3 |
| PB8 | Speaker amplifier (`SPK_CTL`) in the schematic; hub power in the 6.18 README and in the vendor init script, which drives it high | Speaker amplifier, see the first boot test |
| Audio codec | ES8388 in the schematic; ES8389 answers in the kernel log of the board | ES8389 |
| RTC chip | The manual does not mention one. The schematic has a HYM8563 (sheet 18), and it answers on the real board: `rtc-hym8563 15-0051: registered as rtc0` in the vendor kernel log | HYM8563 as `rtc0` (`0051`), see below |

**RTC.** The HYM8563 runs from the 5 V input. The pads for a battery are empty, so it keeps the time while the board has
power, also when it is off, and loses it when the cable is pulled. It then reports the time as invalid and Linux waits for
the network. The RTC inside the SoC is `rtc1`. The 32 kHz output of the chip feeds the WiFi and Bluetooth module, so the WiFi
depends on this chip. The device tree of 6.18 has it on another I2C bus (S-TWI1), so 6.18
does not use it.

The manual v1.4 shows board V1.3.1 in its photos and the schematic is V1.3.2. The revision of the board these logs come
from is not recorded.

**Console.** The boot0 of the 4 Pro, SPI and SD, holds `PB0` function 3 and `PB1` function 3 in its header (offset
`0xbc`). The SPI file is a dump of the first 237568 bytes of `/dev/mtd0` of the real board (sha256 `7f0babc2...c07`), which
is what starts it; the EDK2 installer leaves boot0 alone. It is byte for byte the file Armbian ships for the 4 Pro. The
SoC manual lists function 3 of PB0 as UART0-TX, and the schematic agrees. PB9/PB10 function 2 is in the boot0 of the Cubie
A7Z, the Zero 3W, the Zero 4 and the Sige6, and in the generic `sys_config_orangepi.fex`. The Armbian U-Boot patch `0032`
started from PB0/PB1 with function 2, which is UART2: a wrong function, not wrong pins.

## Installing next to 6.18

6.18 stays the default entry. Do the USB hub test below first, while 6.18 is running. As root, from this directory after
`build.sh`:

```sh
cp work/out/arch/arm64/boot/Image /boot/efi/vmlinuz-73
cp work/dtb/sun60i-a733-orangepi-4-pro.dtb /boot/efi/opi4pro-73.dtb   # or the output of merge-dtb.sh
cp -a work/modules/lib/modules/7.3.11-a733 /usr/lib/modules/
depmod -a 7.3.11-a733
install -m 644 userspace/62-a733-display.rules /etc/udev/rules.d/
install -m 644 userspace/20-a733-display.conf /etc/X11/xorg.conf.d/                # replaces the file of the image
udevadm control --reload && udevadm trigger --subsystem-match=drm
ls -l /dev/dri/a733-display                                                        # must exist before Xorg restarts
```

From the prebuilt files, unpack the modules with `tar -C /usr -xf modules-7.3.11-a733.tar.xz`. Never use `-C /`: `/lib` is a
link to `/usr/lib` on Ubuntu.

Add this entry **after** the existing one, with the same `root=` value, to both `/boot/efi/boot/grub/grub.cfg` and
`/boot/efi/EFI/BOOT/grub.cfg`:

```
menuentry "Ubuntu - Linux 7.3 (test)" {
    linux /vmlinuz-73 root=PARTUUID=<your PARTUUID> rootwait=60 rootfstype=ext4 cma=512M coherent_pool=2M swiotlb=65536 console=tty1 console=ttyS0,115200 earlycon=uart8250,mmio32,0x02500000 clk_ignore_unused pd_ignore_unused regulator_ignore_unused video=HDMI-A-1:e powervr.timestamps=0
    devicetree /opi4pro-73.dtb
}
```

These are the parameters of the 6.18 entry plus two for the first boots: `rootwait=60` reports a missing root disk instead of
waiting without end; `powervr.timestamps=0` gives Mesa the same kernel interface as the 6.18 module in use. Remove the last one in
a later boot to test the timestamps.

For a test session with someone at the board, 7.3 can be the default (`set default=1`, `set timeout=30`) with 6.18 in the menu. Do
not add `panic=` then: the board would restart into 7.3 again and again, and the message would be lost. Put the default back to 6.18
at the end. No initrd is needed: NVMe, SD, USB storage and ext4 are built in. `schedutil`
is the default governor. The live 6.18 entry of the board image
also passes `cma=512M coherent_pool=2M swiotlb=65536` and two `usb-storage.quirks`; keep them.

These parts of the 6.18 installation serve 7.3 without changes: GPU firmware (`/usr/lib/firmware/powervr`), WiFi firmware
(`/usr/lib/firmware/aic8800d80`), Mesa, Bluetooth service, Ethernet LED script. `a733-board-init.service` drives
PB8 and must not run on 7.3; this drop-in keeps it on 6.18:

```sh
mkdir -p /etc/systemd/system/a733-board-init.service.d
printf '[Unit]\nConditionKernelVersion=<7\n' > /etc/systemd/system/a733-board-init.service.d/6.18-only.conf
systemctl daemon-reload
```

## User space

`powervr.timestamps=0` hides the GPU timestamps from Mesa. Use it if EGL fails with "failed to create dri2 screen", as
two builds of the 6.18 module with that interface did on 2026-12-18.

Device permissions, as on the 6.6 system (`/etc/udev/rules.d/`): group `video` needs `cedar_dev`, `cedar_dev_ve2`, `g2d` and the
`dma_heap` nodes. libcedarc opens `/dev/dma_heap/system`, which this kernel has. `/dev/sunxi_soc_info` does not exist here;
libcedarc 1.0.7 logs that and goes on. Use libcedarc 1.0.7: `libfbm.so` of 1.0.4 aborts on HEVC.

## To check on the board first

**Before installing, on the running 6.18: does the USB hub need PB8?** Plug a keyboard into one of the two USB 2.0 ports
that sit together, open a session over SSH and run:

```sh
cd /sys/bus/platform/drivers/reg-fixed-voltage
ls | grep hub                                  # usb-hub-power, or regulator-usb-hub-power
echo usb-hub-power | sudo tee unbind           # the 6.18 device tree holds PB8 with this regulator
gpiodetect                                     # package gpiod; take the chip labelled 2000000.pinctrl
sudo gpioset -c gpiochipN 40=0                 # PB8 low, as 7.3 leaves it; runs until Ctrl+C
lsusb                                          # in a second session: the hub is 1a40:0101; try the keyboard
```

Reboot to go back.

Expected: nothing changes. The schematic powers the hub from 3.3 V without a GPIO, and the Trixie log of this board shows
the hub found by a kernel whose device tree does not use PB8. If the hub does drop out, do not install: remove
`speaker_amp`, its `aux-devs`, widgets and routes from the board DTS, and add
`enable-active-high; gpio = <&pio 1 8 GPIO_ACTIVE_HIGH>;` to the hub supply (`vcc5v-usb20`).

Boot with the 6.18 entry still in GRUB. Then, in this order: boot and NVMe, HDMI, Ethernet (the same
address as on 6.18, also after a second boot), RTC (`dmesg | grep hym8563` must say `registered as rtc0`), WiFi, Bluetooth, GPU, HDMI audio,
speaker and headphones, Cedar, NPU, panel, cameras. The camera image processing (exposure, white balance) runs in an Allwinner user space
library that is not part of the kernel.

## Test programs

`board/kt-g2d.c`, `board/kt-di.c` and `board/kt-crypto.py` compare the G2D, the deinterlacer and the crypto engine with the CPU.
Build the first two with `-static`, next to `sunxi-g2d.h` and `sunxi_di.h` of the patched kernel. `board/pb8.py` is the USB hub
test above and undoes its change. `board/grubedit.py` adds the 7.3 entry to the `grub.cfg` of the edk2-a733 image, first or
last in the menu; with 7.3 first, an empty file `usar-618` on a USB stick selects 6.18 when no keyboard is at hand.

## Open points

| Point | What is missing |
|---|---|
| SD card | UHS modes up to SDR104 at 150 MHz are described. The SoC switches the IO voltage of bank PF (user manual 18.14.6.3). Not tested on the board |
| eMMC module | HS200 at 1.8 V is described: the SPI NOR flash on the same bank is a 1.8 V part (XM25QU128C, vendor kernel log of this board). Before using the overlay, read `0x02000048`: bits 5:4 must be `00` (1.8 V). HS400 is ported from the vendor driver (`sunxi-mmc-v4p5x.c`) and off by default: `emmc` alone stops at HS200. Neither mode is tested on the board |
| WiFi | SDR104 at 200 MHz, as the vendor kernel log of this board shows. Not tested with 7.3 |
| Cache and interconnect (DSU) clock | Fixed at the 780 MHz of the firmware, as in 6.18. The scaling driver, ported from `bsp/drivers/dsufreq` of `orangepi-xunlong/linux-orangepi`, branch `orange-pi-6.6-sun60iw2`, hung the board on 2026-12-30 and is disabled in the device tree (0054). |
| PCIe WAKE# | PD21, from the SoC datasheet and the vendor device tree. The manual of the board does not list it. Not tested on the board |
| Crypto engine | Written from the user manual and the vendor driver. Run the kernel self-tests on the board before relying on it |
| GPU timestamps | On 6.18 the interface broke EGL on this board and the cause is unknown. Check that `glxinfo -B` names the PowerVR before anything else |
| Shared buffers | drm/imagination attaches no fences to buffers shared between processes, in 7.3 and 7.4 alike. Same behaviour as on 6.18 |
| Speaker | The amplifier (AW8735, PB8) is new here as an amplifier. Off by default: `Speaker` in the mixer |
| Headset button | Its contact is readable as an ADC voltage (channel 4), not as a key |

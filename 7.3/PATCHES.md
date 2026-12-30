# Every patch behind this kernel

| Set | Used | State |
|---|---|---|
| [Our patches](#our-patches) (`patches/a733/`) | 61 of 61 | Compiled; partial boots on the board on 2026-12-30; 0055 to 0061 not run yet, 0060 seen once |
| [Armbian A733 series](#armbian-series) (`patches/armbian/`) | 237 of 238 | Compiled; not run on the Orange Pi 4 Pro |
| [WiFi driver aic8800](#wifi-driver-aic8800) | 32 of the package plus 1 of ours | Compiled; not run on the board |
| [Mesa 26.3.1](#mesa) (`../mesa/`) | 15 of 15 | Ran on the board with 6.18; not run with 7.3 |
| [Mesa for the NPU](#mesa) (`../mesa/npu/`) | 17 of 17 | Ran on the board with 6.18; not run with 7.3 |

## Our patches

"6.18" means that the function was tested on the board with 6.18, with this code or with the vendor driver. A dash means that no test is on record.

| Patch | What it is for | Origin | Tested with |
|---|---|---|---|
| [`0001`](patches/a733/0001-dmaengine-sun6i-route-the-A733-channel-interrupts-to.patch) | Audio and other DMA: channel interrupts reach the ARM cores | Allwinner BSP values | – |
| [`0002`](patches/a733/0002-net-stmmac-dwmac-sun55i-support-an-external-TX-clock.patch) | Ethernet: 125 MHz clock from the PHY | Allwinner BSP behaviour | 6.18 |
| [`0003`](patches/a733/0003-Input-axp20x-pek-add-the-power-key-of-the-AXP318W.patch) | Power button | AXP318W datasheet, vendor DTS | – |
| [`0004`](patches/a733/0004-drm-etnaviv-A733-NPU-use-the-feature-words-tested-on.patch) | NPU: feature words tested on this board | our 6.18 `0026` | 6.18 |
| [`0005`](patches/a733/0005-usb-typec-displayport-prefer-pin-assignment-D-DP-USB.patch) | USB-C: prefer DisplayPort plus USB 3 (other A733 boards) | our 6.18 `0029` | – |
| [`0006`](patches/a733/0006-pinctrl-sunxi-a733-do-not-switch-the-mux-to-read-IRQ.patch) | SD card detection keeps working | mainline `a256b8c8083e` | – |
| [`0007`](patches/a733/0007-pinctrl-sunxi-use-automatic-voltage-detection-on-A73.patch) | Automatic pin voltage; replaces Armbian `0236` | mainline `04b93ac5f082` | – |
| [`0008`](patches/a733/0008-iommu-add-the-vendor-driver-for-the-Allwinner-A733-I.patch) | IOMMU for Cedar, cameras, G2D, deinterlacer | Allwinner BSP | 6.18 |
| [`0009`](patches/a733/0009-media-sunxi-add-the-vendor-video-engine-driver-Cedar.patch) | Cedar: video decoder and encoder | Allwinner BSP | 6.18 |
| [`0010`](patches/a733/0010-clk-sunxi-ng-a733-keep-the-clocks-the-vendor-kernel-.patch) | Clocks that must stay on | Allwinner BSP | – |
| [`0011`](patches/a733/0011-arm64-dts-allwinner-a733-add-VE-IOMMU-I2S3-4-idle-st.patch) | SoC nodes: Cedar, IOMMU, I2S, idle states, PMU | Allwinner BSP, SoC manual | – |
| [`0012`](patches/a733/0012-arm64-dts-allwinner-add-Orange-Pi-4-Pro.patch) | Board device tree | our 6.18 DTS, board manual | – |
| [`0013`](patches/a733/0013-arm64-configs-add-orangepi4pro_defconfig.patch) | Kernel configuration `orangepi4pro_defconfig` | our 6.18 config, Ubuntu config | – |
| [`0014`](patches/a733/0014-pwm-sunxi-add-the-Allwinner-BSP-PWM-driver.patch) | PWM on the 40-pin header | Allwinner BSP | – |
| [`0015`](patches/a733/0015-media-sunxi-add-the-Allwinner-BSP-camera-driver-VIN.patch) | Cameras IMX219 and OV13850 (VIN) | Allwinner BSP | – |
| [`0016`](patches/a733/0016-arm64-orangepi-4-pro-drop-the-RTC-build-PWM-cameras-.patch) | Drop the first RTC node, see `0051`; build PWM, cameras, MIPI PHY | board manual | – |
| [`0017`](patches/a733/0017-phy-allwinner-sun6i-mipi-dphy-add-the-A733.patch) | MIPI display: PHY | Allwinner BSP | – |
| [`0018`](patches/a733/0018-clk-sunxi-ng-de2-a733-route-display-1-to-TCON-LCD1.patch) | MIPI display: routing of display 1 | Allwinner BSP | – |
| [`0019`](patches/a733/0019-drm-sun4i-add-MIPI-DSI-output-for-the-A733.patch) | MIPI display: DSI output | Allwinner BSP | – |
| [`0020`](patches/a733/0020-drm-panel-ilitek-ili9881c-add-the-Orange-Pi-10.1-inc.patch) | MIPI display: 10.1 inch panel | Orange Pi BSP | – |
| [`0021`](patches/a733/0021-clk-sunxi-ng-a733-add-the-last-two-CSI-parents.patch) | Cameras: the last two clock parents | Allwinner BSP, SoC manual | – |
| [`0022`](patches/a733/0022-arm64-configs-orangepi4pro-build-the-MIPI-panel-driv.patch) | Configuration: panel driver | ours | – |
| [`0023`](patches/a733/0023-arm64-dts-orangepi-4-pro-header-display-cameras-eMMC.patch) | Overlays: header, display, cameras, eMMC, USB device | board manual, vendor DTS | – |
| [`0024`](patches/a733/0024-media-sunxi-vin-Fix-module-link-errors-on-7.3.patch) | Cameras: link errors on 7.3 | ours | – |
| [`0025`](patches/a733/0025-clk-sunxi-ng-de2-Hold-the-A733-display-system-reset.patch) | Display: hold the system reset | Allwinner BSP | – |
| [`0026`](patches/a733/0026-media-sunxi-Add-the-A733-G2D-and-deinterlacer-vendor.patch) | G2D and deinterlacer | Allwinner BSP | – |
| [`0027`](patches/a733/0027-drm-imagination-GPU-timestamp-buffers-and-per-job-PR.patch) | GPU timestamps | our `rdp-vulkan` branch | 6.18 |
| [`0028`](patches/a733/0028-drm-sun4i-advertise-DRM-syncobj-and-timeline-syncobj.patch) | Display: syncobj, needed for RDP | our `rdp-vulkan` branch | 6.18 |
| [`0029`](patches/a733/0029-PCI-dwc-sun60i-a733-reset-the-endpoint-and-retrain-o.patch) | PCIe: NVMe found on a cold start | our `rdp-vulkan` branch | 6.18 |
| [`0030`](patches/a733/0030-workqueue-guard-NULL-task-in-kick_pool.patch) | Workqueue: guard against a NULL task | our `rdp-vulkan` branch | 6.18 |
| [`0031`](patches/a733/0031-arm64-configs-orangepi4pro-game-controllers-systemd-.patch) | Configuration: game controllers, systemd | our 6.18 config | – |
| [`0032`](patches/a733/0032-crypto-sun8i-ce-Add-the-Allwinner-A733.patch) | Crypto engine and hardware RNG | SoC manual, Allwinner BSP | – |
| [`0033`](patches/a733/0033-arm64-dts-orangepi-4-pro-Answer-the-audit-of-the-dev.patch) | Device tree corrections | audit against manual and vendor DTS | – |
| [`0034`](patches/a733/0034-arm64-configs-orangepi4pro-more-HID-drivers-crypto-e.patch) | Configuration: more HID, crypto engine | ours | – |
| [`0035`](patches/a733/0035-pinctrl-sunxi-a733-Let-the-MMC-core-select-the-volta.patch) | SD card: 3.3 V to 1.8 V switch | SoC manual 18.14.6.3 | – |
| [`0036`](patches/a733/0036-cpufreq-sun60i-Scale-the-DSU-of-the-Allwinner-A733.patch) | Cache and interconnect clock follows the CPU | Orange Pi 6.6 BSP | – |
| [`0037`](patches/a733/0037-arm64-dts-allwinner-orange-pi-4-pro-UHS-SD-fast-eMMC.patch) | Fast SD, eMMC and WiFi; PCIe WAKE# | vendor DTS, vendor kernel log | – |
| [`0038`](patches/a733/0038-mmc-sunxi-Support-HS400-on-the-Allwinner-A733.patch) | eMMC HS400 | Orange Pi 6.6 BSP | – |
| [`0039`](patches/a733/0039-arm64-dts-allwinner-orange-pi-4-pro-Add-an-HS400-ove.patch) | HS400 overlay, off by default | ours | – |
| [`0040`](patches/a733/0040-media-sunxi-vin-Do-not-oops-without-a-negotiated-for.patch) | Cameras: no crash without a format | Armbian vendor patch `0007` | – |
| [`0041`](patches/a733/0041-drm-imagination-Add-a-parameter-to-turn-GPU-timestam.patch) | `powervr.timestamps=0` turns the GPU timestamps off | ours | – |
| [`0042`](patches/a733/0042-arm64-dts-allwinner-a733-Add-the-USB0-device-control.patch) | Blue USB port as a device (adb) | Allwinner BSP | – |
| [`0043`](patches/a733/0043-arm64-dts-allwinner-orange-pi-4-pro-Follow-the-schem.patch) | Device tree follows the schematic | schematic V1.3.2 | – |
| [`0044`](patches/a733/0044-arm64-configs-orangepi4pro-AppArmor-first-options-of.patch) | Configuration: AppArmor and about 200 options | Armbian configuration | – |
| [`0045`](patches/a733/0045-arm64-dts-allwinner-orange-pi-4-pro-Add-the-GPADC-an.patch) | ADC and headset contact | schematic V1.3.2 | – |
| [`0046`](patches/a733/0046-drm-sun4i-a733-hdmi-phy-calculate-the-PLL-for-clocks.patch) | HDMI: modes the table lacks, such as 1366x768 | Allwinner BSP, our U-Boot fix | – |
| [`0047`](patches/a733/0047-arm64-defconfig-orangepi4pro-enable-the-dummy-sound-.patch) | Configuration: dummy sound card | our 6.6 config | – |
| [`0048`](patches/a733/0048-soc-sunxi-derive-the-network-addresses-from-the-chip.patch) | Network addresses from the chip ID | Allwinner BSP | 6.18 |
| [`0049`](patches/a733/0049-arm64-dts-allwinner-orange-pi-4-pro-Add-the-network-.patch) | Same Ethernet and Bluetooth addresses as on 6.18 | our 6.18 DTS | 6.18 |
| [`0050`](patches/a733/0050-arm64-defconfig-orangepi4pro-room-for-the-UARTs-of-t.patch) | Configuration: ttyS7 and ttyS8 for the header UARTs | ours | – |
| [`0051`](patches/a733/0051-arm64-dts-allwinner-orange-pi-4-pro-Add-the-HYM8563-.patch) | RTC chip HYM8563, with the 32 kHz clock of WiFi and Bluetooth | schematic V1.3.2, vendor kernel log | – |
| [`0052`](patches/a733/0052-media-sunxi-vin-Add-the-OV5647-sensor-and-its-CAM1-o.patch) | Camera sensor OV5647 (Raspberry Pi camera V1.3) on CAM1 | mainline `ov5647.c` tables, VIN driver frame | – |
| [`0053`](patches/a733/0053-dmaengine-sun6i-complete-the-right-channel-on-the-A7.patch) | DMA interrupts complete the channel they belong to (was a BUG in the first SPI transfer) | vendor `sunxi-dma.c` | – |
| [`0054`](patches/a733/0054-arm64-dts-allwinner-orange-pi-4-pro-Keep-the-DSU-at-.patch) | DSU clock scaling off, it hangs the board | boot log of the board | – |
| [`0055`](patches/a733/0055-media-sunxi-g2d-export-the-module-alias.patch) | G2D: the module loads by itself (module alias) | ours, boot log of the board | – |
| [`0056`](patches/a733/0056-arm64-dts-allwinner-a733-Add-the-interrupts-of-I2S3-.patch) | Sound: interrupts of I2S3 (HDMI) and I2S4 (analog), SPI 45 and 29 | A733 User Manual V1.00, table 12-1 | – |
| [`0057`](patches/a733/0057-arm64-dts-allwinner-orange-pi-4-pro-GPU-and-WiFi-clo.patch) | GPU fixed at 1008 MHz; WiFi SDIO at 50 MHz high speed | our 6.18 DTS, boot log of the board | – |
| [`0058`](patches/a733/0058-clk-sunxi-ng-a733-Keep-the-PLLs-inside-their-VCO-ran.patch) | GPU, video, NPU, display and audio PLLs stay inside the VCO range (GPU 1008 MHz = 2016 MHz / 2) | A733 User Manual V1.00, table 4-2; Allwinner BSP limits | – |
| [`0059`](patches/a733/0059-drm-sun4i-a733-hdmi-phy-Calculate-the-PLL-for-54-MHz.patch) | HDMI: 54 MHz is calculated, the vendor table entry put the VCO at 702 MHz | A733 User Manual V1.00, table 4-2 | – |
| [`0060`](patches/a733/0060-PCI-dwc-sun60i-a733-Request-the-speed-change-again-o.patch) | NVMe found on every boot: speed change requested again once the link is up, as the vendor driver does | Allwinner BSP `sunxi_pcie_host_speed_change`; our 6.18 `0031` | – |
| [`0061`](patches/a733/0061-arm64-dts-allwinner-orange-pi-4-pro-SPI-flash-read-o.patch) | SPI flash read-only and read without DMA (RX DMA timed out and stalled the boot) | boot log of the board | – |

## Where the 6.18 patches went

| 6.18 patch | In 7.3 |
|---|---|
| `0001` board, `0002` USB, `0003` `0005` `0019` Ethernet, `0007` PMIC, `0008` PCIe, `0009` GPIOs, `0012` HDMI, `0013` LEDs, `0014` WiFi and Bluetooth, `0015` SD and SDIO, `0017` GPU and HDMI audio, `0025` SPI-NOR | Board device tree (`0012`, `0033`, `0037`, `0043`) on the drivers of the series |
| `0004` usbc0, `0006` MMC busy, `0016` HDMI hot plug, `0027` DisplayPort link | Dropped: they fix vendor drivers that are not used here |
| `0010` `0011` CPU frequencies | Table of the series; the supplies are in the board device tree |
| `0022` GPU fixes | `0107` is in 7.3; the series has its own form of `0108` |
| `0023` GPU at 600 MHz | Frequency table up to 1008 MHz at 800 mV |
| `0018` NVMe, `0020` zram, `0021` schedutil, `0024` NTFS3, `0028` USB storage | `orangepi4pro_defconfig` |
| `0026` NPU | `0004`; the 492 MHz limit is in the device tree |
| `0029` USB-C | `0005` |
| `0030` interrupt for KVM | Device tree of the SoC |
| `0031` text console on the display (`main`) | Not needed: sun4i-drm brings the console |
| `0031` PCIe retrain, `0032` syncobj, `kpatches/0001`, `kpatches/0002` (`rdp-vulkan`) | `0029`, `0028`, `0030`, `0027` |

## Mesa

The same build as on 6.18: `mesa/build-mesa.sh` applies all of them. Nothing in them depends on the kernel version.
`0009` to `0015` come from the `rdp-vulkan` branch.

| Patch | What it is for |
|---|---|
| `0001` | Loader entry for `sunxi-drm`; used only with 6.18, harmless on 7.3 |
| `0002` | Mark the GPU as conformant, so that Vulkan starts without an override |
| `0003` | Reuse render target data |
| `0004` | Reuse small mapped buffers |
| `0005` | Scaled vertex formats |
| `0006` | Keep the larger scratch buffer |
| `0007` | Cache of load shaders |
| `0008` | Linear filtering with DRM modifiers |
| `0009` to `0012` | GPU timestamps |
| `0013` to `0014` | 64-bit accesses and shared memory |
| `0015` | Announce the zero-initialised workgroup memory extension |
| `npu/0001` to `npu/0017` | NPU through TensorFlow Lite (Teflon) |

The `a733.26` Mesa packages (`mesa-a733` repository) are a separate line of work and are what the board has installed now.

## WiFi driver aic8800

From [radxa-pkg/aic8800](https://github.com/radxa-pkg/aic8800) at `d0b8883`, in the order of `aic8800/series`:

`fix-sdio-firmware-path`, `fix-sdio-fall-through`, `fix-debug-file-with-no-debug-symbols`, `fix-pcie-build`, `fix-pcie-firmware-path`, `fix-linux-6.1-build`, `fix-linux-6.7-build`, `fix-linux-6.5-build`, `fix-linux-6.9-build`, `fix-linux-6.12-build`, `fix-linux-6.13-build`, `fix-linux-6.14-build`, `fix-linux-6.15-build`, `fix-allwinner-dkms`, `fix-linux-6.16-build`, `fix-usb-build`, `fix-usb-add-missing-device-ids`, `fix-aic_btusb-use-bluez-by-default`, `fix-usbc1-controller-wifi-rate-of-sun60iw2p1`, `fix-linux-6.17-build`, `fix-Lower-the-debugging-log-level`, `fix-linux-6.19-build`, `fix-vmalloc-not-include`, `fix-build-on-low-memory-devices`, `fix-linux-7.1-build`, `fix-usb-suspend-reboot-hang`, `fix-linux-7.2-build`, `fix-linux-7.3-build`, `fix-sprintf-fw-path-overlap`, `fix-usb-aic8800dc-mcu-variant`, `fix-linux-7.4-build`, `fix-linux-7.3-usb-firmware-init-fs`.

`0001-aic8800-linux-7.3.patch` is ours: the SDIO firmware is read from kernel threads, which do not see the root file
system on 7.3, and the USB module gets a name of its own. The SDIO clock that the chip table asks for (150 MHz on the D80) is set only when it is lower than the clock the host already runs, so the card stays at the 50 MHz of the device tree. Left out from the package: `fix-sdio-per-chip-firmware-path`,
`fix-usb-firmware-path`, `fix-build-on-low-memory-devices-v2`, `fix-map-riscv64-subarch`.

## Armbian series

`patch/kernel/archive/sun60iw2-7.3` of armbian/build at `3342199`, 238 files. Left out:
`0236-pinctrl-sunxi-a733-use-adaptive-voltage`, which sets the pin voltage mode to `10`; the SoC manual (18.14.6.1) and
mainline use `01`, see our `0007`. The numbers `0230` to `0232` exist twice and there is no `0235`.

| Patch | Title |
|---|---|
| `0001` | dt-bindings: clk: sun60i-a733-ccu: Add allwinner A733 support |
| `0002` | clk: sunxi-ng: sdm: Add dual patterns support |
| `0003` | clk: sunxi-ng: a733: Add PRCM CCU |
| `0004` | clk: sunxi-ng: a733: Add PLL clocks support |
| `0005` | clk: sunxi-ng: a733: Add bus clocks support |
| `0006` | clk: sunxi-ng: a733: Add mod clocks support |
| `0007` | clk: sunxi-ng: a733: Add bus clock gates |
| `0008` | clk: sunxi-ng: a733: Add reset lines |
| `0009` | dt-bindings: arm: sunxi: add Radxa Cubie A7S |
| `0010` | arm64: dts: allwinner: add Allwinner A733 SoC |
| `0011` | arm64: dts: allwinner: add Radxa Cubie A7S |
| `0012` | pinctrl: sunxi: rename SUNXI_PINCTRL_NEW_REG_LAYOUT |
| `0013` | pinctrl: sunxi: only use PortK special handling on A523 |
| `0014` | pinctrl: sunxi: refactor IRQ register accessors |
| `0015` | pinctrl: sunxi: support A733 generation MMIO register layout |
| `0016` | pinctrl: sunxi: add support for set/clear regs |
| `0017` | dt-bindings: pinctrl: add compatible for Allwinner A733 |
| `0018` | pinctrl: sunxi: a523-r: add a733-r compatible string |
| `0019` | pinctrl: sunxi: Add support for the Allwinner A733 |
| `0020` | arm64: dts: allwinner: add Radxa Cubie A7A |
| `0021` | pinctrl: sunxi: keep the new disabled-mux value for both new layouts |
| `0022` | arm64: dts: allwinner: a733: describe the 26 MHz crystal |
| `0023` | arm64: dts: allwinner: a733: give the mmc0 pins their mux value |
| `0024` | dt-bindings: arm: sunxi: add Radxa Cubie A7A |
| `0025` | clk: sunxi-ng: a733: mark the CPUS bus gate as critical |
| `0026` | pinctrl: sunxi: fix EINT bank indexing for SoCs with empty leading banks |
| `0027` | dt-bindings: i2c: mv64xxx: Add Allwinner A733 compatible string |
| `0028` | dmaengine: sun6i-dma: Refactor to support A733 interrupt and register handling |
| `0029` | dmaengine: sun6i-dma: Support variable address widths using masks |
| `0030` | dmaengine: sun6i-dma: Add num_channels_per_reg for flexible interrupt mapping |
| `0031` | dt-bindings: dmaengine: sun50i-a64-dma: Add allwinner,sun60i-a733-dma compatible string |
| `0032` | dmaengine: sun6i-dma: Implement support for Allwinner A733 DMA controller |
| `0033` | mfd: axp20x: Constify axp313 and axp717 cells |
| `0034` | mfd: axp20x-i2c: Fix i2c instantiation |
| `0035` | dt-bindings: mfd: x-powers,axp152: Document AXP318W |
| `0036` | mfd: axp20x: Add support for AXP318W PMIC |
| `0037` | regulator: axp20x: add support for the AXP318W |
| `0038` | dt-bindings: net: sun8i-emac: Add A733 GMAC210 compatible |
| `0039` | net: stmmac: Add support for Allwinner A733 GMAC210 |
| `0040` | pinctrl: sunxi: a733: fix the GPIO withstand voltage encoding |
| `0041` | clk: sunxi-ng: a733: keep the MSI-Lite bus clocks running |
| `0042` | arm64: dts: allwinner: a733: add the RTC and the PRCM peripherals |
| `0043` | arm64: dts: allwinner: a733: add DMA, UART, I2C and SPI controllers |
| `0044` | arm64: dts: allwinner: a733: add MMC1, MMC2 and GMAC0 |
| `0045` | arm64: dts: allwinner: a733: cubie-a7a: add PMIC, storage, Ethernet and RTC |
| `0046` | clk: sunxi-ng: a733: keep the USB bus fabric clock running |
| `0047` | clk: sunxi-ng: a733: the USB reference clocks have a gate |
| `0048` | dt-bindings: clock: add the Allwinner A733 SerDes subsystem CCU |
| `0049` | clk: sunxi-ng: add the Allwinner A733 SerDes subsystem CCU |
| `0050` | dt-bindings: phy: sun50i-a64-usb-phy: add the A733 with its third PHY |
| `0051` | phy: sun4i-usb: request the PHY resets shared |
| `0052` | dt-bindings: usb: generic-ehci/ohci: add the Allwinner A733 |
| `0053` | dt-bindings: usb: add the Allwinner A733 DWC3 glue |
| `0054` | usb: dwc3: of-simple: add the Allwinner A733 |
| `0055` | arm64: dts: allwinner: a733: add the USB controllers |
| `0056` | arm64: dts: allwinner: a733: cubie-a7a: enable USB and the Wi-Fi module |
| `0057` | dt-bindings: clock: sun60i-a733-serdes-ccu: add the PCIe gate and a syscon |
| `0058` | clk: sunxi-ng: sun60i-a733-serdes: add the PCIe gate and register a syscon |
| `0059` | dt-bindings: phy: add the Allwinner A733 SerDes combo PHY |
| `0060` | phy: allwinner: add the A733 SerDes combo PHY driver |
| `0061` | dt-bindings: PCI: add the Allwinner A733 PCIe host controller |
| `0062` | PCI: dwc: add the Allwinner A733 host controller glue |
| `0063` | arm64: dts: allwinner: a733: add the PCIe controller and its PHY |
| `0064` | arm64: dts: allwinner: a733: cubie-a7a: enable the PCIe slot |
| `0065` | clk: sunxi-ng: a733: feed the GPU bus gate from the GPU AHB gate |
| `0066` | dt-bindings: gpu: img: add the Allwinner A733 BXM-4-64 |
| `0067` | arm64: dts: allwinner: a733: add the GPU node |
| `0068` | arm64: dts: allwinner: a733: cubie-a7a: enable the GPU |
| `0069` | dt-bindings: clock: add the Allwinner A733 CPU clock controller |
| `0070` | clk: sunxi-ng: add support for the A733 CPU clock controller |
| `0071` | dt-bindings: nvmem: add the Allwinner A733 SID |
| `0072` | dt-bindings: opp: add the Allwinner A733 operating points |
| `0073` | cpufreq: sun50i: add support for the Allwinner A733 |
| `0074` | arm64: dts: allwinner: a733: add CPU DVFS support |
| `0075` | arm64: dts: allwinner: a733: cubie-a7a: enable CPU DVFS |
| `0076` | dt-bindings: watchdog: sunxi: add the A733 watchdog |
| `0077` | arm64: dts: allwinner: a733: add the watchdog |
| `0078` | mmc: sunxi: Use readl_poll_timeout() |
| `0079` | mmc: sunxi: Name cleared IDMA status bits |
| `0080` | mmc: sunxi: Propagate clock phase errors |
| `0081` | mmc: sunxi: Double the module clock for UHS DDR50 |
| `0082` | mmc: sunxi: Add A523 clock phases |
| `0083` | mmc: sunxi: Add A523 delay-chain tuning |
| `0084` | dt-bindings: mmc: sunxi: the A733 controller is the A523 one |
| `0085` | arm64: dts: allwinner: a733: fall back to the A523 MMC controller |
| `0086` | dt-bindings: thermal: sun8i-ths: add the Allwinner A733 |
| `0087` | thermal/drivers/sun8i: add support for the Allwinner A733 |
| `0088` | arm64: dts: allwinner: a733: add the thermal sensor |
| `0089` | arm64: dts: allwinner: a733: slow the CPUs down when they get hot |
| `0090` | clk: sunxi-ng: de2: Fix Display Engine 3.3 definitions |
| `0091` | clk: sunxi-ng: de2: Export register regmap for DE33 |
| `0092` | drm/sun4i: Add support for DE33 CSC |
| `0093` | drm/sun4i: vi_layer: Limit formats for DE33 |
| `0094` | dt-bindings: display: allwinner: Add DE33 planes |
| `0095` | drm/sun4i: Add DE33 shared plane driver |
| `0096` | dt-bindings: display: allwinner: Split H616 DE33 layer reg space |
| `0097` | drm/sun4i: Switch DE33 to split plane bindings |
| `0098` | dt-bindings: display: Add H616 display engine compatibles |
| `0099` | drm/sun4i: Add support for H616 TCON TOP |
| `0100` | drm/sun4i: tcon: Add support for R40 LCD |
| `0101` | drm/sun4i: Add H616 TCON TV support |
| `0102` | drm/sun4i: Add support for H616 HDMI PHY |
| `0103` | drm/sun4i: Add compatible for H616 display engine |
| `0104` | arm64: dts: allwinner: h616: Add display pipeline |
| `0105` | arm64: dts: allwinner: h616: Enable HDMI on several boards |
| `0106` | dt-bindings: net: sun8i-emac: Add H616 EMAC1 compatible |
| `0107` | net: stmmac: dwmac-sun8i: Add support for H616 EMAC1 |
| `0108` | arm64: dts: allwinner: h616: Add second Ethernet MAC |
| `0109` | arm64: dts: allwinner: x96-mate: Enable Ethernet |
| `0110` | arm64: dts: allwinner: x96-mate: Ignore microSD card detect |
| `0111` | drm/sun4i: scaler: Use bulk writes for coefficients |
| `0112` | drm/sun4i: scaler: Refactor coefficient offset calculation |
| `0113` | drm/sun4i: mixer: Configure YUV scanline limits per channel |
| `0114` | drm/sun4i: mixer: Add RGB scanline sizes |
| `0115` | drm/sun4i: mixer: Describe scaler types per channel |
| `0116` | drm/sun4i: vi scaler: Add edge-detection support |
| `0117` | drm/sun4i: vi scaler: Add support for VSU8 type |
| `0118` | drm/sun4i: mixer: Remove read-modify-write operations |
| `0119` | drm/sun4i: csc: Move DE3 enable control to the mixer |
| `0120` | drm/sun4i: mixer: Simplify initialization |
| `0121` | drm/sun4i: Add register shadow helper |
| `0122` | drm/sun4i: Convert VI planes to register shadows |
| `0123` | drm/sun4i: Convert UI planes to register shadows |
| `0124` | drm/sun4i: Convert VI processing blocks to register shadows |
| `0125` | drm/sun4i: Convert UI scalers to register shadows |
| `0126` | drm/sun4i: Drop layer regmap plumbing |
| `0127` | drm/sun4i: Add hardware RCQ submission for DE33 |
| `0128` | drm/sun4i: Drop mixer regmaps |
| `0129` | drm/sun4i: Enable DE33 plane scalers |
| `0130` | drm/sun4i: Use layer alpha for VI formats without pixel alpha |
| `0131` | drm/sun4i: de3: Add XRGB2101010 support |
| `0132` | dt-bindings: display: Add Allwinner DE3 writeback |
| `0133` | drm/sun4i: Add DE3 writeback support |
| `0134` | arm64: dts: allwinner: h6: Add display writeback |
| `0135` | dt-bindings: display: allwinner: Add H616 DE33 writeback |
| `0136` | clk: sunxi-ng: de2: Allow H616 writeback routing register access |
| `0137` | iommu: sun50i: Support DRAM above 4 GiB |
| `0138` | drm/sun4i: Share the DE33 DMA address space |
| `0139` | arm64: dts: allwinner: h616: Add display writeback |
| `0140` | drm/sun4i: Add DE33 AYUV plane support |
| `0141` | drm/sun4i: Use layer alpha for XRGB UI planes |
| `0142` | drm/sun4i: Align VI buffer addresses for subsampled formats |
| `0143` | drm/gem: Validate AFBC framebuffer size with its sparse layout |
| `0144` | drm/gem: Use effective Y210 bpp for AFBC |
| `0145` | drm/sun4i: Allocate AFBC framebuffer metadata |
| `0146` | drm/sun4i: Add AFBC decompressor register support |
| `0147` | drm/sun4i: Add AFBC support to VI planes |
| `0148` | drm/sun4i: Enable AFBC on H6 |
| `0149` | drm/sun4i: Enable AFBC on H616 |
| `0150` | drm/sun4i: Handle page flips without TCON vblank |
| `0151` | drm/sun4i: Disable planes when their CRTC gets disabled |
| `0152` | drm/sun4i: Add self-timed DE33 writeback |
| `0153` | drm/sun4i: Use UI scale mode for packed YUV 4:2:2 |
| `0154` | iommu: sun50i: Rate-limit page fault messages |
| `0155` | drm/bridge: dw-hdmi: Select PHY configuration by TMDS clock |
| `0156` | drm/sun4i: dw-hdmi: Take part in bus format negotiation |
| `0157` | drm/sun4i: Track display engine output format and encoding in CRTC state |
| `0158` | drm/sun4i: de3: Make channel CSC aware of the output format and encoding |
| `0159` | drm/bridge: dw-hdmi: Support Colorspace property for AVI colorimetry |
| `0160` | drm/sun4i: dw-hdmi: Select CSC encoding from negotiated colorimetry |
| `0161` | drm/sun4i: tcon: Halve horizontal timings for YUV 4:2:0 output |
| `0162` | drm/sun4i: wb: Handle YUV blender output |
| `0163` | drm/sun4i: de3: Add formatter block support |
| `0164` | drm/sun4i: dw-hdmi: Enable YUV 4:2:0 output on H6 and H616 |
| `0165` | drm/bridge: dw-hdmi: Select PHY resource entry by output color depth |
| `0166` | drm/atomic-helper: Restore max_bpc default on connector reset |
| `0167` | drm/sun4i: de3: Fix formatter clamp values |
| `0168` | drm/sun4i: dw-hdmi: Enable 10-bit YUV 4:2:0 output on H6 and H616 |
| `0169` | drm/bridge: dw-hdmi: Use distinct video mapping code for YUV 4:4:4 |
| `0170` | drm/bridge: dw-hdmi: Signal AVMUTE around mode changes |
| `0171` | drm/bridge: dw-hdmi: Re-assert PHY clock select at max TMDS rate |
| `0172` | drm/sun4i: Add A733 display engine support |
| `0173` | arm64: dts: allwinner: a733: add the display engine and the TV timing controller |
| `0174` | arm64: dts: allwinner: a733: cubie-a7a: enable the display engine |
| `0175` | clk: sunxi-ng: a733: keep the display fabric clocks running |
| `0176` | drm/sun4i: dw-hdmi: Follow the current bridge and encoder API |
| `0177` | drm/sun4i: Export the page flip completion helper |
| `0178` | arm64: dts: allwinner: a733: add display writeback |
| `0179` | clk: sunxi-ng: de2: Add A733 display clocks |
| `0180` | drm/sun4i: de33: Describe the routing registers per SoC |
| `0181` | drm/sun4i: de33: Let the display queue carry the writeback |
| `0182` | clk: sunxi-ng: sun60i-a733: Keep the video output register bus running |
| `0183` | drm/sun4i: tcon-top: Add A733 support |
| `0184` | drm/sun4i: hdmi-phy: Add the A733 HDMI PHY |
| `0185` | drm/sun4i: dw-hdmi: Add A733 support |
| `0186` | arm64: dts: allwinner: a733: Add HDMI |
| `0187` | arm64: dts: allwinner: Enable HDMI on the Cubie A7A |
| `0188` | soc: sunxi: sram: Expose the HDMI resistance calibration on the A733 |
| `0189` | drm/sun4i: hdmi-phy: Calibrate the A733 transmit resistance |
| `0190` | arm64: dts: allwinner: a733: Add the system controller |
| `0191` | dt-bindings: display: sunxi: Add the A733 display engine |
| `0192` | dt-bindings: display: sunxi: Add the A733 TCON and TCON TOP |
| `0193` | dt-bindings: display: sunxi: Add the A733 HDMI |
| `0194` | drm/bridge: synopsys: dw-hdmi: Export the SVSRET helper |
| `0195` | drm/sun4i: hdmi-phy: Drive the A733 transmit clock from the wrapper PLL |
| `0196` | drm/sun4i: tcon-top: Clock the A733 TCON TV from the HDMI PHY |
| `0197` | drm/sun4i: hdmi-phy: Hand out the A733 PLL as a clock |
| `0198` | arm64: dts: allwinner: a733: Clock the TCON TV from the HDMI PHY |
| `0199` | dt-bindings: display: sunxi: Describe the A733 HDMI PHY clock |
| `0200` | arm64: dts: allwinner: cubie-a7a: Leave the LEDs off |
| `0201` | drm/imagination: Mark BXM-4-64 MC1 36.56.104.183 as supported |
| `0202` | dt-bindings: gpu: img,powervr-rogue: Allow scaling the core |
| `0203` | clk: sunxi-ng: sun60i-a733: Let the GPU clock retune its PLL |
| `0204` | arm64: dts: allwinner: a733: Scale the GPU with load |
| `0205` | arm64: dts: allwinner: cubie-a7a: Name the GPU supply |
| `0206` | drm/imagination: Add frequency scaling |
| `0207` | drm/imagination: Force a hard reset when the GPU will not idle |
| `0208` | arm64: dts: allwinner: cubie-a7a: Keep EEE off on the ethernet PHY |
| `0209` | drm/imagination: Add a debugfs trigger for GPU resets |
| `0210` | drm/imagination: Hard reset the GPU when jobs keep timing out |
| `0211` | drm/imagination: Let running jobs finish before unmapping a closed file's VM |
| `0212` | arm64: dts: allwinner: a733: enable the Cubie A7A USB hub |
| `0213` | usb: a733: bring up the DWC3 USB2 hub path |
| `0214` | phy: sun60i-a733-combophy: add USB 3.1 mode for combophy0 |
| `0215` | arm64: dts: allwinner: a733: enable USB 3.x via combophy0 |
| `0216` | arm64: dts: allwinner: a733: reserve BL31 DRAM region |
| `0217` | clk: sunxi-ng: a733: Fix CCU clock definitions |
| `0218` | arm64: dts: allwinner: a7s: Add UART0 pinmux value |
| `0219` | drm/sun4i: Write each shadow word to its own register |
| `0220` | drm/sun4i: Limit the FCC alpha shadow region |
| `0221` | drm/sun4i: Skip UI scaler writes without a scaler |
| `0222` | drm/sun4i: Reject non-linear writeback buffers |
| `0223` | drm/sun4i: dw-hdmi: Remove manual encoder cleanup |
| `0224` | drm/imagination: Fix reset work synchronization |
| `0225` | usb: host: xhci: Add W1C port change quirk for Allwinner A733 |
| `0226` | drm/sun4i: hdmi-phy: do not hold A733 wrapper in reset |
| `0227` | drm/sun4i: tcon: enable A733 TV output pins and VT timing |
| `0228` | clk: sunxi-ng: de2: route A733 disp0 to TCON_TV0 |
| `0229` | pmdomain: sunxi: pck600: initialize pd->pck in probe |
| `0230` | phy: sun4i-usb: sync the A733 fixes from mainline v4 |
| `0230` | soc: sunxi: sram: mux on-chip SRAM to NPU on A733 |
| `0231` | drm/etnaviv: support reset array and optional ahb clock |
| `0231` | usb: ehci-platform, ohci-platform: add Allwinner A733 support |
| `0232` | arm64: dts: allwinner: a733: enable NPU on Cubie A7A |
| `0232` | arm64: dts: allwinner: cubie-a7a: sync the SPI0 NOR flash with mainline |
| `0233` | drm/etnaviv: add GC9000 rev 9202 to hwdb |
| `0234` | dt-bindings: gpu: vivante,gc: allow ahb clock and reset array |

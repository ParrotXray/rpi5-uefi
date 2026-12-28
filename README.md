# End of support notice
This repository is no longer maintained and has been archived.

The firmware provided here was originally tested on early Raspberry Pi 5B models with the BCM2712C1 SoC. Boards with the BCM2712D0 SoC (for example the 2 GB and 16 GB models) failed to boot an OS: the D0 has smaller pin controllers with a different pin map, and the C1 pin tables wrote past them, leaving an SError that the OS takes as soon as it starts. The patches in `patches/edk2-platforms` (applied by `build.sh`) add the D0 pin tables, the D0 UART interrupt, and a fix for the hidden MCFG that broke Linux's view of the ACPI tables; the D0 device tree is shipped alongside the C1 one. They were tested on a 16 GB D0 board; reports from C1 boards are welcome.

Later patches in the same directory add support for the RP1 Ethernet port, GPIO pins and fan (PWM) in UEFI. These have only been tested in an emulator so far, so reports from any board are welcome.

Recent EEPROM firmware has also been reported to break the graphical output in UEFI.

If you are still interested in running UEFI on these boards, please contact Raspberry Pi for further support.

You may also want to consider using better supported hardware instead: https://github.com/edk2-porting/edk2-rk3588

# Raspberry Pi 5 UEFI
This repository contains a TF-A + EDK2 UEFI firmware port for Raspberry Pi 5.

![EDK2 Setup Screen](images/edk2_setup_screen.png)

# Getting started
Check the [Supported OSes](#supported-oses) and [Supported peripherals in UEFI](#supported-peripherals-in-uefi) sections to see what's currently possible with this firmware.

## 1. Prerequisites
* #### SD card, USB or NVME drive to store the firmware and/or operating system on

  **Note:** For OS, it is highly suggested to use a quality drive with **good random I/O performance**. In SD terms this means an A1/A2-rated card.
  
* #### Quality power supply and cable that can provide at least 5V 3A (15 W)
  Depending on the peripherals you use, more power may be needed. The recommended official power supply provides 5.1V 5A (25 W).

  **Note:** Using an inadequate supply can cause all sorts of issues, from underclocking to random crashes.

* #### HDMI display

* #### Some form of cooling (fan, heatsink)
  The device may thermal throttle otherwise.

Optionally, if display is not available or for debugging purposes, an UART serial adapter compatible with the special connector. Configuration is `115200 8n1`.

## 2. Download the firmware image
The latest version can be obtained from [Releases](https://github.com/worproject/rpi5-uefi/releases).

## 3. Flash the firmware
Prepare an empty boot drive by formatting the first partition as FAT32, then extract the archive downloaded above to the root of this partition.

**Note:** do not rename or delete any of the boot files.

## 4. Connect peripherals and power on the device
You should first see a QR code screen, then shortly after, a centered Raspberry Pi logo with progress bar at the bottom. This indicates that the UEFI firmware has loaded.

At this stage, you can press <kbd>Esc</kbd> to enter the firmware setup, <kbd>F1</kbd> to launch the UEFI Shell, or, provided you also have an UEFI bootloader/app on a storage device, you can let the system automatically run that, which is the default behavior if no action is taken.

Check the configuration options described below, some of which may need to be changed depending on the OS used.

# Configuration settings
The UEFI provides options that can be viewed and changed using the UI configuration menu.

Configuration through the user interface is fairly straightforward and help/navigation information is provided around the menus.

## Language
The menus are available in English (default), Traditional Chinese (繁體中文), Simplified Chinese (简体中文) and Japanese (日本語). To change the language, use the first option of the setup menu, `Select Language`. The change is immediate, and it's kept after a reset.

The main menus, the boot menus and the Raspberry Pi settings are translated. Less common pages (network, Secure Boot, RAM disk), some messages and the UEFI Shell are only in English. The Chinese and Japanese menus need a display: on the serial console, their characters are shown as `?`.

The translations have not been reviewed by native speakers yet, corrections are welcome. They are in the `.uni` files, which are changed by the patches in `patches/edk2` and `patches/edk2-platforms`. If you use new characters, run `edk2-platforms/Platform/RaspberryPi/Drivers/CjkFontDxe/MakeGlyphs.py edk2/MdeModulePkg edk2-platforms/Platform/RaspberryPi` to add them to the font.

## PCI Express
The PCIe connector is limited to Gen 2 speed by default. For other modes, go to `Device Manager`->`Raspberry Pi Configuration`->`PCI Express` and change `Link Speed`.

> [!NOTE]
> Raspberry Pi 5 is not officially rated for PCIe Gen 3. Some devices and adapters may run into reliability issues at this speed, either due to signal integrity or insufficient power.

## Cooling fan
By default, the fan follows the SoC temperature while in UEFI: it's off below 50 °C, and speeds up at 60, 67.5 and 75 °C. To use a fixed speed instead, go to `Device Manager`->`Raspberry Pi Configuration`->`Cooling Fan` and change `Fan Control`.

When the OS boots, the fan is left running at `Fan Speed in OS`, which is 100% by default. In Device Tree mode, the fan driver of the RPi kernel then takes over. In ACPI mode nothing controls the fan, so it stays at that speed. If you lower it, make sure that the cooling is still sufficient under full load.

## x86-64 (AMD64) emulation
UEFI programs made for x86-64 PCs can be run, for example from the UEFI Shell. This also applies to the drivers in the option ROMs of PCI Express cards, which most cards only have for x86-64: a network card may be used to boot from the network, or a graphics card to show the UEFI menus.

This only works in UEFI, so x86-64 operating systems can't be booted. To run x86-64 applications, use the emulation of an ARM64 OS: it's included in Windows 11, and there are Box64 and FEX for Linux.

It has been tested in QEMU with network cards and a simple graphics card, but not on a Raspberry Pi 5 and not with NVIDIA, AMD or Intel graphics cards. If a card causes problems at startup, remove it, and disable the emulation in `Device Manager`->`Raspberry Pi Configuration`->`x86-64 (AMD64) Emulation`.

## Ethernet
The Ethernet port can be used within UEFI, for example to boot from the network. It isn't exposed to the OS in ACPI mode.

## Linux
* If you're getting a Synchronous Exception when booting certain distros, go to `Device Manager`->`EFI Memory Attribute Protocol` and untick `Enable Protocol`.

* For maximum SD card performance, go to `Device Manager`->`Raspberry Pi Configuration`->`ACPI / Device Tree` and set `Compatibility Mode` to `Full Bay Trail`, then untick `Limit UHS-I Modes`.

  **Warning:** this may affect other OSes!

* To enable PCIe support, go to `Device Manager`->`Raspberry Pi Configuration`->`ACPI / Device Tree` and change `ECAM Compatibility Mode` to `AMAZON GRAVITON`.

* If you're running the RPi downstream kernel, enabling Device Tree instead of ACPI will provide better hardware support. To do so, go to `Device Manager`->`Raspberry Pi Configuration`->`ACPI / Device Tree` and change `System Table Mode`.

  Don't do this with the generic kernels of most distros. They may not support the included Device Tree, so they don't find USB drives and SD cards, and stop at `Mounting root file system`. To go back, change `System Table Mode` to `ACPI`.

# Status

## Supported OSes
### In ACPI mode
ACPI support is currently under development and limited to a few devices that have existing driver bindings.

| OS | Version | Tested/supported hardware | Notes |
| --- | --- | --- | --- |
| Windows | 11 (including insider) | Display, USB, SD, SDIO, PCIe | * SD is limited to DDR50.<br> * PL011 UART driver fails to start, but debugging over it still works via DBG2.<br> * PCIe is limited to single-function devices. |
| Linux | tested Ubuntu 22.04, kernel 5.15.0-75-generic | Display, UART, USB, SD, SDIO (incl. Wi-Fi), PCIe | * SD is limited to HS by default.<br> * Wi-Fi may require manual firmware installation.<br> * PCIe is limited to single-function devices; needs to be enabled manually.<br> See [Configuration settings - Linux](#Linux). |
| FreeBSD | 13.2 | Display, UART, USB, SD, PCIe | * SD is limited to HS. |
| NetBSD | recent daily build | Display, UART, USB, PCIe | * SD fails to communicate with the card. |
| VMware ESXi Arm Fling | 1.15 | Display, UART, USB, PCIe | * Requires compatible USB network adapter. |

### In Device Tree mode
The included DTB is meant for the RPi downstream 6.1.y kernel.

## Supported peripherals in UEFI
> [!NOTE]
> Only devices relevant to the firmware itself (not OS) are listed below.

| Device | Status | Notes |
| --- | --- | --- |
| RP1 USB                            | 🟢 Working     | |
| RP1 Ethernet                       | 🟡 Untested    | 10/100/1000 Mb/s, network boot (PXE, HTTP). Not tested on hardware yet. |
| RP1 GPIO                           | 🟡 Untested    | 40-pin header, via the `EMBEDDED_GPIO` protocol. Not tested on hardware yet. |
| RP1 PWM                            | 🟡 Untested    | [Fan control](#cooling-fan). Not tested on hardware yet. |
| PCIe                               | 🟢 Working     | |
| SD                                 | 🟢 Working     | SD cards up to SDR104. eMMC support is unknown. |
| Display                            | 🟢 Working     | HDMI, driven by the VPU firmware. |
| UART                               | 🟢 Working     | PL011 available on the dedicated connector at 115200 8n1. |
| GPIO                               | 🟢 Working     | GIO/AON, pin function. |
| RTC                                | 🟢 Working     | Get/set time, wake up alarm. |
| RNG                                | 🟢 Working     | |
| EEPROM                             | 🔴 Not working | Needed for proper NVRAM. |

## Building
This process assumes a Linux machine. On Windows, use WSL.

Ubuntu 24.04 (GCC 13) is known to work. The build tools of this version of EDK2 do not compile with GCC 15.

1. Install required packages:

   For Ubuntu/Debian:
   ```bash
   sudo apt install git gcc g++ build-essential gcc-aarch64-linux-gnu iasl python3-pyelftools uuid-dev
   ```
   For Arch Linux:
   ```bash
   sudo pacman -Syu
   sudo pacman -S git base-devel gcc dtc aarch64-linux-gnu-binutils aarch64-linux-gnu-gcc aarch64-linux-gnu-glibc python python-pyelftools iasl --needed
   ```

2. Clone the repository:
   ```bash
   git clone https://github.com/worproject/rpi5-uefi.git
   cd rpi5-uefi
   git submodule update --init
   git -C edk2 -c submodule.UnitTestFrameworkPkg/Library/SubhookLib/subhook.update=none submodule update --init
   ```
   **Note:** `--recurse-submodules` doesn't work, because the repository of the `subhook` submodule of EDK2 is gone. The last command skips it, as it's only used by unit tests.

3. Build the image:
   ```bash
   ./build.sh
   ```
   Append `--help` for more details.

If you get build errors, it is very likely that you're still missing some dependencies. The list of packages above is not complete and depending on the distro you may need to install additional ones. In most cases, looking up the error messages on the internet will point you at the right packages.

### Disk image
`make-image.sh` packs the firmware into a disk image that can be written to an SD card or USB drive, for example with Raspberry Pi Imager or balenaEtcher. **This erases the drive.** It takes a directory with `RPI_EFI.fd`, `config.txt` and both device trees, like an extracted archive from the releases:
```bash
./make-image.sh <directory> rpi5-uefi.img
```
It needs the `dosfstools`, `fdisk` and `mtools` packages. The `Test image` workflow does the same on GitHub, and uploads the images as artifacts of the run, without creating a release.

## Licenses
Most files are licensed under the default EDK2 license, [BSD-2-Clause-Patent](https://github.com/tianocore/edk2/blob/master/License.txt).

The Chinese and Japanese characters are from [GNU Unifont](https://unifoundry.com/unifont/), which is licensed under the [SIL Open Font License 1.1](https://openfontlicense.org).

The x86-64 emulator is [MultiArchUefiPkg](https://gitlab.com/riseproject/fw/MultiArchUefiPkg), licensed under the GNU LGPL 2.1 or later. It includes the [Unicorn Engine](https://gitlab.com/riseproject/fw/unicorn-for-efi), which has parts licensed under the [GNU GPL 2](https://gitlab.com/riseproject/fw/unicorn-for-efi/-/blob/main/COPYING), so that applies to the emulator as a whole. The source code of both is in the submodules of this repository.

For TF-A, see: <https://github.com/ARM-software/arm-trusted-firmware/blob/master/docs/license.rst>

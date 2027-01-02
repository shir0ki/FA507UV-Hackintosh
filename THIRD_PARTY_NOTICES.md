# Third-Party Notices & Attributions

This repository contains sanitized OpenCore configuration files, documentation, and local adaptation notes for **ASUS TUF Gaming A15 (`FA507UV`, Ryzen 7 8845H / Radeon 780M)**. Third-party kernel extensions, tools, and firmware remain under their respective upstream licenses.

## Core Bootloader & Foundation
- **[Acidanthera / OpenCorePkg](https://github.com/acidanthera/OpenCorePkg)** — BSD-3-Clause
- **[Acidanthera / Lilu](https://github.com/acidanthera/Lilu)** (`1.7.3`) — BSD-3-Clause
- **[Acidanthera / VirtualSMC](https://github.com/acidanthera/VirtualSMC)** (`1.3.9`: `VirtualSMC`, `SMCBatteryManager`, `SMCLightSensor`) — BSD-3-Clause
- **[Acidanthera / RestrictEvents](https://github.com/acidanthera/RestrictEvents)** (`1.1.7`) — BSD-3-Clause
- **[Acidanthera / NVMeFix](https://github.com/acidanthera/NVMeFix)** (`1.1.4`) — BSD-3-Clause
- **[Acidanthera / BrightnessKeys](https://github.com/acidanthera/BrightnessKeys)** (`1.0.4`) — BSD-3-Clause
- **[Acidanthera / BrcmPatchRAM](https://github.com/acidanthera/BrcmPatchRAM)** (`BlueToolFixup 2.7.3`, with `hexxyan/BlueToolFixup-FixA2DP` `-btlfxa2dpcheck`) — BSD-3-Clause
- **[Acidanthera / AMFIPass](https://github.com/dortania/OpenCore-Legacy-Patcher)** (`1.4.1`) — BSD-3-Clause
- **[AMD OSX / AMD_Vanilla](https://github.com/AMD-OSX/AMD_Vanilla)** — kernel patches & `AppleMCEReporterDisabler`
- **[MonkaKokosowa / XhciNudge](https://github.com/MonkaKokosowa/XhciNudge)** (`1.0.0`) — MIT (fixes AMD Phoenix/Hawk Point single-MSI XHCI lag)

## Graphics, Display & Audio
- **[lhdswl / ninpia](https://github.com/lhdswl/ninpia)** (`v1.1.1`, `d111fa9`) — AMD Radeon 780M native stack (`NinpiaKMD`, `NinpiaDisplay`, `NinpiaS0ix`, `NinpiaMTLDriver`, VCN 4.0.2). See `CUSTOM-PATCHES.md` / `lhdswl/ninpia#18` for FA507UV adaptations (`psp_13_0_11`, `gc_11_0_1`, RO-NVRAM failsafe, `NinpiaMTLFunctionConstant` subclass fix).
- **[nullmoth / nvidia-macos-driver](https://github.com/nullmoth/nvidia-macos-driver)** & **[nullmoth / 1401](https://github.com/nullmoth/1401)** (`NMXAudio 1.0.0`, FreeBSD `snd_hda`-derived) — Realtek ALC256 (`1022:15e3` / `1043:1c23`). Local COEF `0x46`/`0x36` patch per `nullmoth/1401#234` and `nullmoth/nvidia-macos-driver#863`.
- **ACP6x PDM Microphone (`ACPCapture.kext 0.2.0`)** — AMD ACP 6.3 (`1022:15e2`) built-in digital microphone capture.

## Input, USB & Networking
- **[VoodooI2C / VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)** (incl. CoolStar `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`, `VoodooI2CHID`) — GPL-2.0 / respective upstream licenses
- **[Acidanthera / VoodooPS2](https://github.com/acidanthera/VoodooPS2)** (`2.3.8`) — GPL-2.0
- **[USBToolBox / kext](https://github.com/USBToolBox/kext)** (`1.2.0`) — BSD-3-Clause
- **[Mieze / RTL8111_driver_for_OS_X](https://github.com/Mieze/RTL8111_driver_for_OS_X)** (`RealtekRTL8111 3.0.2`) — GPL-2.0
- **[OpenIntelWireless / IntelBluetoothFirmware](https://github.com/OpenIntelWireless/IntelBluetoothFirmware)** (`2.5.1`) — GPL-2.0
- **[retropineaple / ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm)** (`0.8.0-alpha.2`) & **BTLEAdvFixup** (`0.9.15`) — Intel AX210 native Wi-Fi / AWDL / AirDrop

## Reference Credits
- Sleep/wake architecture (`IRQ 7` polarity note under `-vi2c-force-polling`, `_GPE` audit methodology, safety/recovery documentation layout) inspired by [beiqi7 / METAPHYUNI-MetawiseBook-7840H-Hackintosh](https://github.com/beiqi7/METAPHYUNI-MetawiseBook-7840H-Hackintosh) (no 7840H binaries or ACPI tables copied).
- Companion control app: **[shir0ki / asus-control-macos](https://github.com/shir0ki/asus-control-macos)**.

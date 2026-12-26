# ASUS TUF Gaming A15 (FA507UV) — OpenCore 黑苹果 EFI

适用于 **华硕天选（ASUS TUF Gaming A15 `FA507UV`）** 的 OpenCore 黑苹果引导配置，测试运行于 **macOS Tahoe 26.7.3 (`25G342`)**。

> ⚠️ **使用前必读**
> 1. 本仓库中的 `EFI/OC/config.plist` 已清空个人三码（`MLB`、`ROM`、`SystemSerialNumber`、`SystemUUID`）。使用前请自行通过 GenSMBIOS 生成一组 `MacBookPro16,2` 三码填入 `PlatformInfo -> Generic`。
> 2. **切勿直接覆盖原机引导分区而不留备份**：建议先用 U 盘测试引导确认无误再写入硬盘 ESP。

---

## 💻 硬件配置

| 组件 | 型号 / 规格 |
| :--- | :--- |
| 机型 | ASUS TUF Gaming A15 (`FA507UV`) |
| 处理器 | AMD Ryzen 7 8845H (8 核 16 线程，Hawk Point) |
| 集成显卡（当前主力） | AMD Radeon 780M (`1002:1900`，12 CU / RDNA 3) |
| 独立显卡 | NVIDIA GeForce RTX 4060 Laptop GPU (`10DE:28E0`，当前纯核显模式已暂存禁用) |
| 内置屏幕 | 15.6" 1920x1080 @ 144Hz eDP |
| 无线网卡 / 蓝牙 | Intel Wi-Fi 6E AX210 |
| 有线网卡 | Realtek RTL8111/8168 |
| 声卡 / 麦克风 | Realtek ALC256 + AMD ACP 6.3 PDM 阵列麦克风 (`ACPCapture.kext`) |
| 触控板 | I2C HID 触控板（`VoodooI2C` + `VoodooI2CHID`） |
| 引导方式 | OpenCore + `MacBookPro16,2` SMBIOS |
| 系统版本 | macOS Tahoe 26.7.3 (`25G342`) |

---

## ✅ 功能状态

### 正常工作
- **AMD Radeon 780M 原生 Metal 3 桌面加速 + 144Hz 零拷贝 + 内屏背光**：
  - 通过 `PhxBringup.kext`（Build 70）+ `/Library/Extensions/PhxAccel.kext` + `PhxNativeMetal`（`NVMTLDriver.bundle`）+ `8845H` 专用 `psp_13_0_11_toc.bin` 实现 780M 完整驱动；
  - 开启 DCN 3.1.4 硬件零拷贝直出（`debug.phxfb_zerocopy=1`，单帧翻页 ~5 µs，满血 144Hz）与 `CG/GFXOFF` 省电；
  - 原生 `PhxBacklight` 屏幕亮度滑块与快捷键调节；
  - 保持华硕主板安全的 `DisableVariableWrite = True` / `WriteFlash = False`（不写主板 SPI 闪存），由 `NVRAM -> Add -> phxfb-boot=1` + `phxboot.sh` 自动防死循环回退机制接管。
- **内置麦克风**：通过 `ACPCapture.kext`（AMD ACP 6.3 PDM）正常工作
- **有线网络**：Realtek 千兆有线（`RealtekRTL8111.kext`）
- **Wi-Fi 与蓝牙**：原生系统 Wi-Fi 菜单、AirDrop（`149/80 MHz` + `enable_netagent=1`）与蓝牙外设连接（`ForbiddenItlwm` + `BlueToolFixup` + `BTLEAdvFixup` + `IntelBluetoothFirmware`）
- **触控板与键盘**：I2C 触控板多指手势与按键（`VoodooI2C` + `VoodooI2CHID` + `-vi2c-force-polling`）
- **USB 端口**：已定制端口映射（`USBToolBox.kext` + `UTBMap.kext` + `SSDT-USB-Reset.aml` + `SSDT-USBX.aml`）
- **电源与电池**：电量读取、充放电状态、80% 充电上限、780M SMU 遥测与智能调度（搭配 `AsusBridge.kext` + [ASUSControl](https://github.com/shir0ki/asus-control-macos)）

> 📌 **脱离上游的本地定制详情**请查看：[CUSTOM-PATCHES.md](CUSTOM-PATCHES.md)。

### 存在限制 / 待完善
- **RTX 4060 双显卡自动切换**：当前处于纯 780M 稳定版，双卡共存与动态切换待后续调试
- **内置扬声器（Realtek ALC256）**：需使用蓝牙或 USB 音频输出
- **iMessage / FaceTime / 短信接力**：受限于无苹果原生无线与平台支持，存在兼容性限制

---

## 📦 仓库内容

### EFI 核心组件 (`EFI/OC/`)
- **ACPI**：`SSDT-EC.aml`、`SSDT-PLUG-ALT.aml`、`SSDT-USB-Reset.aml`、`SSDT-USBX.aml`、`SSDT-XOSI.aml`、`SSDT-ALIBFix.aml`
- **780M 核显与音频**：`PhxBringup.kext`、`ACPCapture.kext`
- **基础与修复**：`Lilu`、`VirtualSMC`、`RestrictEvents`、`AppleMCEReporterDisabler`、`AMFIPass`、`IntelMKLFixup`、`NVMeFix`、`XhciNudge`（`WhateverGreen` 已通过 `-wegoff` 禁用以免干扰 780M 管线）
- **传感器与输入**：`SMCBatteryManager`、`SMCLightSensor`、`BrightnessKeys`、`VoodooI2C`、`VoodooI2CHID`、`VoodooPS2Controller`
- **网络与蓝牙**：`RealtekRTL8111`、`ForbiddenItlwm`、`BTLEAdvFixup`、`BlueToolFixup`、`IntelBluetoothFirmware`
- **USB 映射**：`USBToolBox`、`UTBMap`

### 780M 运行时脚本 (`780M-Runtime/`)
- `bringup5_fa507uv.sh`：适配 Ryzen 7 8845H（Hawk Point `psp_13_0_11_toc.bin` + `gc_11_0_1` / `sdma_6_0_1`）的 GPU 固件初始化脚本
- `phxboot_fa507uv_pure780m.sh`：开机守护脚本（自动开启 `debug.phxfb_zerocopy=1` + `CG/GFXOFF` 省电，并在异常时自动从 EFI 撤回 `phxfb-boot` 防死循环）

### 当前 Boot-Args
```text
-v debug=0x100 keepsyms=1 -vi2c-force-polling -ibtcompatbeta revpatch=sbvmm -amfipassbeta amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0 phxdebug=1 xhcinudge=1 -btlfxa2dpcheck -btleadv -itlwmwpa3 itlwm_cc=CN -btleadvnodupfilter -wegoff
```

---

## 🛠 配套设置提醒

1. **780M 系统盘组件**  
   除本仓库 EFI 外，系统内需配合安装 `PhxAccel.kext`（3 字节只读 NVRAM 补丁版）、`PhxNativeMetal`（`/Library/GPUBundles/NVMTLDriver.bundle`）以及 `/Users/Shared/gpu/phx-native-windowserver` 开关文件与 8845H 固件包。
2. **双系统时间差 8 小时（Windows + macOS）**  
   ```bat
   reg add "HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
   ```
3. **华硕电源、风扇与 780M 智能调度**  
   搭配 `AsusBridge.kext` + [ASUSControl](https://github.com/shir0ki/asus-control-macos)。

---

## 🙏 致谢（Credits）

- [lhdswl/mechrevo-wujie14-macos-tahoe](https://github.com/lhdswl/mechrevo-wujie14-macos-tahoe) — AMD Radeon 780M (`PhxBringup` / `PhxAccel` / `PhxNativeMetal`) 驱动栈
- [Game-5040/acp6x-pdm-macos](https://github.com/Game-5040/acp6x-pdm-macos) — AMD ACP 6.3 内置麦克风驱动 (`ACPCapture.kext`)
- [Acidanthera](https://github.com/acidanthera) — OpenCore、Lilu、VirtualSMC、BrcmPatchRAM、NVMeFix、VoodooPS2 等核心开源组件
- [AMD OS X](https://github.com/AMD-OSX/AMD_Vanilla) — AMD Ryzen 内核补丁
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) — I2C 触控板驱动
- [OpenIntelWireless](https://github.com/OpenIntelWireless) / `ForbiddenItlwm` / `BTLEAdvFixup` — Intel 无线与蓝牙驱动生态

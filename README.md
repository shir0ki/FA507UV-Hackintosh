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
| 处理器 | AMD Ryzen 7 8845H (8 核 16 线程) |
| 独立显卡 | NVIDIA GeForce RTX 4060 Laptop GPU (`10DE:28E0`) |
| 无线网卡 / 蓝牙 | Intel Wi-Fi 6E AX210 |
| 有线网卡 | Realtek RTL8111/8168 |
| 声卡 | Realtek ALC256 |
| 触控板 | I2C HID 触控板（`VoodooI2C` + `VoodooI2CHID`） |
| 引导方式 | OpenCore + `MacBookPro16,2` SMBIOS |
| 系统版本 | macOS Tahoe 26.7.3 (`25G342`) |

---

## ✅ 功能状态

### 正常工作
- **独立显卡硬件加速与内屏亮度**：配合 NullMoth `3.3`（`1401`）实现 RTX 4060 直连内屏显示与亮度调节
- **有线网络**：Realtek 千兆有线（`RealtekRTL8111.kext`）
- **Wi-Fi 与蓝牙**：原生系统 Wi-Fi 菜单、AirDrop（`149/80 MHz` + `enable_netagent=1`）与蓝牙外设连接（`ForbiddenItlwm` `0.7.0-beta.3 + PR #151` + `BlueToolFixup` `2.7.3` + `BTLEAdvFixup` `0.9.12` + `IntelBluetoothFirmware` `2.5.1` 含 `2026-09-23` AX210 固件与 PR `#518`）
- **触控板与键盘**：I2C 触控板多指手势与按键（`VoodooI2C` + `VoodooI2CHID` + `-vi2c-force-polling`）
- **USB 端口**：已定制端口映射（`USBToolBox.kext` + `UTBMap.kext` + `SSDT-USB-Reset.aml` + `SSDT-USBX.aml`）
- **电源与电池**：电量读取、充放电状态、80% 充电上限与性能模式（搭配 `AsusBridge.kext` + `ASUSControl` 控制端）

> 📌 **脱离上游的本地定制详情**请查看：[CUSTOM-PATCHES.md](CUSTOM-PATCHES.md)（升级上游 kext 前务必核对，以免覆盖本地修复）。

### 存在限制 / 不支持
- **内置声卡（Realtek ALC256）**：内置扬声器与麦克风不可用，需使用 USB 声卡或蓝牙音频设备
- **iMessage / FaceTime / 短信接力**：受限于无苹果原生无线与平台支持，存在兼容性限制
- **Wi-Fi / 蓝牙稳定性提醒**：当前启用的是带 AWDL / AirDrop 实验支持的 `ForbiddenItlwm` + `BTLEAdvFixup` 组合，若你觉得蓝牙键盘或 Wi-Fi 偶发断连，可在 `config.plist` 中切回纯 `itlwm.kext` + `IntelBTPatcher.kext`（配合 HeliPort，需去掉 `-btleadv`）

---

## 📦 EFI 核心内容

### ACPI (`EFI/OC/ACPI/`)
- `SSDT-EC.aml`：虚拟嵌入式控制器（EC）
- `SSDT-PLUG-ALT.aml`：CPU 电源管理节点修正
- `SSDT-USB-Reset.aml` / `SSDT-USBX.aml`：USB 控制器重置与供电修正
- `SSDT-XOSI.aml`：系统版本模拟（供 I2C 触控板等设备识别）
- `SSDT-ALIBFix.aml`：AMD ALIB 方法兼容补丁

### 主要 Kexts (`EFI/OC/Kexts/`)
- **基础与修复**：`Lilu`、`VirtualSMC`、`RestrictEvents`、`AppleMCEReporterDisabler`、`AMFIPass`、`IntelMKLFixup`、`NVMeFix`、`WhateverGreen`、`XhciNudge`
- **传感器与快捷键**：`SMCBatteryManager`、`SMCLightSensor`、`BrightnessKeys`
- **输入设备**：`VoodooI2C`（含 `VoodooI2CServices` / `VoodooGPIO` / `VoodooInput`）、`VoodooI2CHID`、`VoodooPS2Controller`
- **网络与蓝牙**：`RealtekRTL8111`、`ForbiddenItlwm`、`BTLEAdvFixup`、`BlueToolFixup`、`IntelBluetoothFirmware`（另附已禁用的 `itlwm.kext` 与 `IntelBTPatcher.kext` 备用）
- **USB 映射**：`USBToolBox`、`UTBMap`

### 主要 Boot-Args
```text
debug=0x100 keepsyms=1 -vi2c-force-polling -ibtcompatbeta revpatch=sbvmm nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0 gfxrst=4 xhcinudge=1 nvrmacpibl=1 -btlfxa2dpcheck -btleadv -itlwmwpa3 itlwm_cc=CN -btleadvnodupfilter
```

> 说明：`itlwm_cc=CN` 请按自己实际所在国家/地区调整；`Kernel -> Quirks -> PowerTimeoutKernelPanic` 已关闭以保证 Tahoe 下 AirDrop QUIC（`enable_netagent=1`）正常工作。

---

## 🛠 配套设置建议

1. **显卡硬件加速（NullMoth / 1401）**  
   本 EFI 仅包含引导端参数和故障恢复工具 `NullMothSafe.efi`，RTX 4060 驱动需在系统内安装对应 NullMoth 驱动包。如遇浏览器/视频硬解卡顿，建议在 `/Library/GPUBundles/nvmtl/nvrm610.conf` 中添加：
   ```ini
   NVENCVT_NO_AV1DEC=1
   NVENCVT_NO_VP9DEC=1
   ```
2. **双系统时间差 8 小时（Windows + macOS）**  
   在 Windows 管理员命令提示符执行一条注册表设置即可让两个系统时间一致：
   ```bat
   reg add "HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
   ```
3. **华硕电源与风扇控制**  
   如需在 macOS 下调节 80% 电池充电上限、静音/性能/增强模式、自定义风扇曲线与键盘灯效，可搭配 `AsusBridge.kext` + `ASUSControl.app`。

---

## 🙏 致谢（Credits）

- [Acidanthera](https://github.com/acidanthera) — OpenCore、Lilu、VirtualSMC、WhateverGreen、BrcmPatchRAM (`BlueToolFixup`)、NVMeFix、VoodooPS2 等核心开源组件
- [AMD OS X](https://github.com/AMD-OSX/AMD_Vanilla) — AMD Ryzen 内核补丁
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) — I2C 触控板驱动
- [OpenIntelWireless](https://github.com/OpenIntelWireless) / `ForbiddenItlwm` / `BTLEAdvFixup` — Intel 无线与蓝牙驱动生态
- `NullMoth` — macOS NVIDIA 独立显卡驱动支持

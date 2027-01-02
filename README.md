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
| 触控板 | I2C HID 触控板（`TPD1` / `ASUP1205`，`VoodooI2C` + `VoodooI2CHID` `dc1d2df` / `#606`） |
| 引导方式 | OpenCore + `MacBookPro16,2` SMBIOS |
| 系统版本 | macOS Tahoe 26.7.3 (`25G342`) |

---

## ✅ 功能状态

### 正常工作
- **AMD Radeon 780M 原生 Metal 3.2 桌面加速 + 144Hz 真硬件 VBL / DRR / 零拷贝 + 内屏背光**：
  - 已从旧版 `PhxBringup` / `PhxAccel` 升级为 **`lhdswl/ninpia v1.1.1`（`d111fa9`）**（`NinpiaKMD.kext` + `NinpiaDisplay.kext` + `NinpiaS0ix.kext` + `NinpiaMTLDriver.bundle`）；
  - 开启 DCN 3.1.4 硬件零拷贝（~11–21 µs/帧，零故障）、144Hz 真硬件 VBL 与 DRR 动态刷新率（48–144Hz）；
  - **VCN 4.0.2 硬解 / 硬编**：H.264 / HEVC / VP9 / AV1 就绪；
  - **已修复动态壁纸崩溃循环**：修复 `NinpiaMTLFunctionConstant` 继承自 `NSObject` 导致的 Swift/VFX 强转崩溃（详见 [`lhdswl/ninpia#18`](https://github.com/lhdswl/ninpia/issues/18)）；
  - 保持华硕主板安全的 `DisableVariableWrite = True` / `WriteFlash = False`（不写主板 SPI 闪存）。
- **内置扬声器（Realtek ALC256，`1022:15e3` / `1043:1c23`）**：通过 `NMXAudio 1.0.0` 最小字节补丁（对齐 `nullmoth/1401#234` 与 Linux `patch_realtek.c`，修复 `COEF 0x46` 反写与 `COEF 0x36` EAPD）正常工作；详见 [`nullmoth/nvidia-macos-driver#863`](https://github.com/nullmoth/nvidia-macos-driver/issues/863)
- **I2C 触控板（`TPD1` / `ASUP1205`）**：升级至含 **`VoodooI2C#606`（`dc1d2df`，`10ms×100` 丢失唤醒恢复）** 的自编 `Release` 构建（[`shir0ki/VoodooI2C`](https://github.com/shir0ki/VoodooI2C)）后实测恢复正常，`VoodooI2CHIDDevice` → `VoodooInput` → `AppleMultitouchDevice` 完整链路激活（`busy 0` 无超时）
- **内置麦克风**：通过 `ACPCapture.kext 0.2.0`（AMD ACP 6.3 PDM）正常工作
- **有线网络**：Realtek 千兆有线（`RealtekRTL8111.kext 3.0.2`）
- **Wi-Fi 与蓝牙**：原生系统 Wi-Fi 菜单、AirDrop 与蓝牙外设连接（`ForbiddenItlwm 0.8.0-alpha.2` + `BlueToolFixup 2.7.3` + `BTLEAdvFixup 0.9.15` + `IntelBluetoothFirmware 2.5.1`）
- **键盘与 USB 端口**：`VoodooPS2Controller 2.3.8` + `USBToolBox 1.2.0` + `UTBMap.kext` + `XhciNudge 1.0.0`（`xhcinudge=1` 消除 AMD 单 MSI XHCI ~2s 延迟）
- **电源与电池**：电量读取、80% 充电上限、780M SMU 遥测与智能调度（搭配 `AsusBridge.kext` + [ASUSControl](https://github.com/shir0ki/asus-control-macos)）；`/Users/Shared/ninpia/ctl/lpm` 已设为 `off` 避免与控制台低电量模式冲突。

> 📌 **脱离上游的本地定制、安全红线与协议声明**：
> - [CUSTOM-PATCHES.md](CUSTOM-PATCHES.md) — 本地补丁与已上报上游 Issue 汇总
> - [docs/SAFETY_AND_RECOVERY.md](docs/SAFETY_AND_RECOVERY.md) — 防砖红线、回滚速查与 `FA507UV` `DSDT` `_GPE` 睡眠审计
> - [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) — 第三方驱动归属与许可证声明

### 已知限制 / 待完善
- **AX210 ASPM 硬编码**：`ninpiappcd` 二进制内硬编码匹配 `2:0.0(8086:2723)`（AX200）；本机 AX210 位于 `4:0.0(8086:2725)`，因此当前 `4:0.0` 为 `ASPM=0`。
- **Edge 159 毛玻璃模糊黑点**：默认开启 `Skia Graphite` 时出现黑点，在 `edge://flags` 中禁用 `Skia Graphite`（退回 `Ganesh` GPU 加速）即可恢复（已报 [`lhdswl/ninpia#19`](https://github.com/lhdswl/ninpia/issues/19)）。
- **1080p 1× 非 HiDPI 字体锯齿**：可设置 `defaults -currentHost write -g AppleFontSmoothing -int 3`（或 `2`）改善。
- **睡眠模式**：当前保持 `sleep-mode=display`（`SleepDisabled=1`）；未来启用 `shallow` 浅睡前必须将 `ec_mods` 清零并使用 `FA507UV` 真实掩码 `0x110`（详见 [docs/SAFETY_AND_RECOVERY.md](docs/SAFETY_AND_RECOVERY.md)）。
- **RTX 4060 双显卡自动切换**：当前纯 780M 模式下 4060 已暂存禁用。
- **CPPC**：BIOS 未向 CPUID 暴露硬件 CPPC（`CPPC_bit27=0`），属于固件限制。
- **NMXAudio 细节**：`pcm1: Left Analog Headphones` 当前被注册为 1 声道，音量曲线为 `-64 dB..0 dB` 线性映射。
- **OpenCore 版本**：当前为 `DBG-109-2026-10-21`（待升级至 `1.0.9 RELEASE`）。

---

## 📦 仓库内容

### EFI 核心组件 (`EFI/OC/`)
- **ACPI**：`SSDT-EC.aml`、`SSDT-PLUG-ALT.aml`、`SSDT-USB-Reset.aml`、`SSDT-USBX.aml`、`SSDT-XOSI.aml`、`SSDT-ALIBFix.aml`
- **780M 核显与音频**：`NinpiaS0ix.kext`、`NinpiaKMD.kext`、`ACPCapture.kext`（已移除旧版 `PhxBringup.kext`、`WhateverGreen.kext` 与 `itlwm.kext`）
- **基础与修复**：`Lilu`、`VirtualSMC`、`RestrictEvents`、`AppleMCEReporterDisabler`、`AMFIPass`、`IntelMKLFixup`、`NVMeFix`、`XhciNudge`
- **传感器与输入**：`SMCBatteryManager`、`SMCLightSensor`、`BrightnessKeys`、`VoodooI2C`（`dc1d2df` / `#606`）、`VoodooI2CHID`（`dc1d2df`）、`VoodooPS2Controller`
- **网络与蓝牙**：`RealtekRTL8111`、`ForbiddenItlwm`、`BTLEAdvFixup`、`BlueToolFixup`、`IntelBluetoothFirmware`
- **USB 映射**：`USBToolBox`、`UTBMap`

### 780M 运行时脚本 (`780M-Runtime/`, 旧版归档参考)
- `bringup5_fa507uv.sh`：旧版 `PhxBringup` 8845H GPU 固件初始化脚本（已由 `ninpia v1.1.1` 替代，仅作归档参考）
- `phxboot_fa507uv_pure780m.sh`：旧版 `PhxBringup` 开机守护脚本（已由 `ninpiaboot` 替代，仅作归档参考）

### 当前 Boot-Args
```text
-v debug=0x100 keepsyms=1 -vi2c-force-polling -ibtcompatbeta revpatch=sbvmm -amfipassbeta amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0 xhcinudge=1 -btlfxa2dpcheck -btleadv -itlwmwpa3 itlwm_cc=CN -btleadvnodupfilter
```

---

## 🛠 配套设置提醒

1. **780M 系统盘组件**  
   除本仓库 EFI 外，系统内需配合安装 `lhdswl/ninpia v1.1.1` 对应的 `NinpiaDisplay.kext`、`NinpiaMTLDriver.bundle`（含 `#18` 热修复）、`NinpiaVADriver` / `AV1` 视频插件及 `/Users/Shared/ninpia/` 运行时守护组件。
2. **双系统时间差 8 小时（Windows + macOS）**  
   ```bat
   reg add "HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
   ```
3. **华硕电源、风扇与 780M 智能调度**  
   搭配 `AsusBridge.kext` + [ASUSControl](https://github.com/shir0ki/asus-control-macos)。

---

## 🙏 致谢（Credits）

- [lhdswl/ninpia](https://github.com/lhdswl/ninpia) — AMD Radeon 780M (`NinpiaKMD` / `NinpiaDisplay` / `NinpiaS0ix` / `NinpiaMTLDriver`) 驱动栈
- [nullmoth/nvidia-macos-driver](https://github.com/nullmoth/nvidia-macos-driver) & [nullmoth/1401](https://github.com/nullmoth/1401) — `NMXAudio`（及 `#234` / `#863` ALC256 扬声器补丁）
- [Game-5040/acp6x-pdm-macos](https://github.com/Game-5040/acp6x-pdm-macos) — AMD ACP 6.3 内置麦克风驱动 (`ACPCapture.kext`)
- [Acidanthera](https://github.com/acidanthera) — OpenCore、Lilu、VirtualSMC、BrcmPatchRAM、NVMeFix、VoodooPS2 等核心开源组件
- [AMD OS X](https://github.com/AMD-OSX/AMD_Vanilla) — AMD Ryzen 内核补丁
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) — I2C 触控板驱动
- [OpenIntelWireless](https://github.com/OpenIntelWireless) / `ForbiddenItlwm` / `BTLEAdvFixup` — Intel 无线与蓝牙驱动生态
- [beiqi7/METAPHYUNI-MetawiseBook-7840H-Hackintosh](https://github.com/beiqi7/METAPHYUNI-MetawiseBook-7840H-Hackintosh) — 防砖文档与浅层睡眠 `IRQ 7` 极性审计参考

完整许可与归属见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

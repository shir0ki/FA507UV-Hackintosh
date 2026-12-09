# ASUS TUF A15 (FA507UV) 黑苹果 OpenCore EFI

自用 **ASUS TUF Gaming A15 (`FA507UV`)** OpenCore EFI 归档与配置笔记，已清除个人三码及旧备份文件。

> ⚠️ **使用前必读**  
> `EFI/OC/config.plist` 中的 `PlatformInfo -> Generic`（`MLB`、`ROM`、`SystemSerialNumber`、`SystemUUID`）均已清零/脱敏。实际部署前请自行生成一组 `MacBookPro16,2` 三码填入。

## 本机配置

| 部件 | 规格 |
| :--- | :--- |
| CPU | AMD Ryzen 7 8845H (8 核 16 线程) |
| 独显 | NVIDIA GeForce RTX 4060 Laptop (`10DE:28E0`，直连内屏) |
| 无线网卡 / 蓝牙 | Intel AX210 |
| 声卡 | Realtek ALC256 |
| 系统版本 | macOS Tahoe 26.7.3 (`25G342`) |
| SMBIOS | `MacBookPro16,2` |

## 驱动与使用说明

- **显卡与背光（NullMoth 3.3 / 1401）**：
  - 本 EFI 仅含引导端 `boot-args` 与 `NullMothSafe.efi` 工具，显卡硬件加速需配合 NullMoth 系统驱动安装。
  - 若遇到 Edge/网页视频播放卡顿，在 `/Library/GPUBundles/nvmtl/nvrm610.conf` 中添加：
    ```ini
    NVENCVT_NO_AV1DEC=1
    NVENCVT_NO_VP9DEC=1
    ```
- **Wi-Fi 与蓝牙**：
  - 当前启用 `ForbiddenItlwm` (`0.7.0`) + `BTLEAdvFixup` (`0.9.12`) + `BlueToolFixup` (`2.7.3`) + `IntelBluetoothFirmware`（对应 `-btlfxa2dpcheck -btleadv -itlwmwpa3`）。
  - `EFI/OC/Kexts/` 中仍留有 `itlwm.kext` 与 `IntelBTPatcher.kext`（默认禁用），如需切回 `itlwm + HeliPort` 方案直接在 `config.plist` 调整启用状态即可。
- **触控板**：使用 `VoodooI2C` + `VoodooI2CHID` + `VoodooPS2Controller`（`boot-args` 含 `-vi2c-force-polling`）。
- **已知问题**：
  - 内置 Realtek ALC256 扬声器与麦克风不可用（建议使用 USB 声卡或蓝牙音频设备）。
  - 若与 Windows 双系统共享硬件时钟出现开机相差 8 小时，在 Windows 注册表 `HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation` 下新增 `RealTimeIsUniversal` (`DWORD = 1`) 即可。
- **控制中心参考**：电池 80% 充电限制、性能档位及风扇曲线管理需搭配 `AsusBridge.kext` + `ASUSControl.app`。

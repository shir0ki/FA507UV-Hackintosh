# FA507UV 安全红线、应急逃生与浅层睡眠审计笔记

> 适用机型：**ASUS TUF Gaming A15 (`FA507UV`)** — Ryzen 7 8845H / Radeon 780M (`1002:1900`) / `macOS Tahoe 26.7.3 (25G342)` + **`ninpia v1.1.1`**。

## 一、5 条防砖与防丢数据红线

1. **严禁直接 OTA 升级 macOS 小版本**：内核补丁、`NinpiaS0ix.kext` 及 `NMXAudio` 均强依赖 `macOS Tahoe 26.7.3 (Darwin 25.x)` ABI；升级前务必先查上游兼容并准备独立 OpenCore 救砖 U 盘。
2. **严禁开启 FileVault**：在关闭 SIP / `amfi=0x80` 状态下开启全盘加密，极易因 Preboot / AuxKC 校验失败导致无法启动。
3. **始终按 Partition UUID 定位 macOS EFI，绝不碰 Windows EFI**：
   - 本机 macOS EFI UUID：`AE840E94-903F-4344-9F65-8AA36E7EB574`
   - 任何自动脚本写入前必须断言分区下**不存在 `EFI/Microsoft`**。
4. **保持主板 SPI 保护不变量**：
   - 必须保持 `Booter -> Quirks -> DisableVariableWrite = True` 和 `NVRAM -> WriteFlash = False`（不向华硕主板 SPI Flash 写 NVRAM）。
5. **严禁照搬其他 Ryzen 机型（无界 14 / 玄派 7840H 等）的专有补丁**：
   - 不要套用他机 `SSDT-BATT`、`MmioWhitelist`、`PhxS0ix`、`edp-on.sh` 或默认 `ec_mods != 0` 的 EC RAM 修改。

## 二、应急逃生开关与回滚速查

| 场景 | 命令 / 操作 |
| --- | --- |
| **回滚 `NMXAudio` 原版** | `sudo bash /Users/youjun/.gemini/antigravity/scratch/dual-gpu/rollback_nmxaudio_fa507uv.sh` |
| **回滚 `VoodooI2C` 到 `v2.9.1`** | `sudo bash /Users/youjun/.gemini/antigravity/scratch/dual-gpu/rollback_voodooi2c.sh` |
| **禁用 `ninpia` 低电量模式自动干预** | `printf 'off\n' > /Users/Shared/ninpia/ctl/lpm` |
| **禁用 `ninpia`（若显卡异常）** | 备份位于 `/Users/Shared/ninpia-backup-origin` 及 `efi-backups/EFI-pre-ninpia-*` |
| **OpenCore 启动项隐藏工具** | 保持 `Misc -> Boot -> HideAuxiliary = true`；开机菜单按**空格键**显露 `OpenShell.efi` / `ResetNvramEntry.efi` |

## 三、`FA507UV` 专属 ACPI / 睡眠审计（源自实机 `DSDT.aml` / `FADT_1.aml`）

> 以下数据提取自 `FA507UV` BIOS `FA507UV.313`（`2025/05/29`）实机转储，供未来适配 `sleep-mode=shallow`（Zen 4 CC6）使用；**目前保持 `sleep-mode=display` 最稳**。

| 字段 | `FA507UV` 实测值 | 对比 `NinpiaS0ix` 当前默认（无界 14） | 结论 |
| --- | --- | --- | --- |
| `FACP` `LOW_POWER_S0_IDLE_CAPABLE` (bit 21) | **`1`** (`flags = 0x0020c5bd`) | — | 原生支持 Modern Standby / S0ix |
| `FACP` `PWR_BUTTON` (bit 4) | **`1`** | — | 控制方法电源键（`PWRB`） |
| `EC0._GPE` | **`0x04`**（bit 4 = `0x10`） | `gpe_mask = 51464` (`0xC908`) | **不匹配！** 无界 14 默认掩码未含 bit 4 |
| `LID0` 通知路径 | `EC0._Q2F` → `Notify(LID0, 0x80)` | — | 合盖/开盖同样走 **`EC0._GPE = 0x04`** |
| `Scope(_GPE)` 唤醒方法 | `XL08` → `Notify(GPP0, 2)` + `Notify(PWRB, 2)` | — | `EC0(0x04) + XL08(0x08)` = **`0x110`** (`272`) |
| `debug.ninpia_s0ix_ec_mods` | 应设为 **`0`** | **`11`**（无界 14 EC RAM 改写） | **高危：** 开启 `shallow` 前必须清零 `ec_mods` |
| `debug.ninpia_s0ix_gpio_wake` | 启用 `-vi2c-force-polling` 时需评估 bit 3 (`IRQ 7` `Level+ActiveLow`) | **`7`**（未含 bit 3） | 参考玄派 `METAPHYUNI` `IRQ 7` 极性分析 |

### 其他必保参数
- `revpatch=sbvmm`：**禁止**加 `cpuname`（Tahoe 下 `AppleSystemInfo` 会触发 `SIGBUS`）。
- `XhciNudge.kext` + `xhcinudge=1`：保留，消除 AMD Phoenix/Hawk Point 单 MSI 向量 XHCI ~2 秒输入延迟。

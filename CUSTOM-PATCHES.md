# 本地定制修改与非上游原版组件说明（`CUSTOM-PATCHES.md`）

为防止日后升级上游驱动时覆盖本机关键修复，本文件记录此 EFI 中**脱离上游正式发行版或经过本地修改/重编**的组件与参数。

---

## 1. 自定义修改 / 重编驱动清单

| 组件 | 上游基线 | 脱离上游的修改内容 |
| :--- | :--- | :--- |
| **`IntelBluetoothFirmware.kext` (`2.5.1`)** | `OpenIntelWireless/IntelBluetoothFirmware` (`a414375`, `2.5.0`) | 1. 合入上游 PR `#518`（`BtIntel::isReplyTo`，循环等待匹配 opcode 的 `Command Complete` / `Command Status` 事件，避免睡眠唤醒或热重启后中断管道残留的 LE 广播报告导致 `Intel version event size mismatch`）<br>2. 将 `fw/` 下的 `ibt-0040-0041.{sfi,ddc}`、`ibt-0040-1050.{sfi,ddc}`、`ibt-0040-4150.{sfi,ddc}`、`ibt-0041-0041.{sfi,ddc}` 全部更新为 `linux-firmware` `2026-09-23` 最新官方固件（`BT_Solar_REL82251_23.50.26393.82251`） |
| **`ForbiddenItlwm.kext` (`0.7.0-beta.3 + PR #151`)** | `retropineaple/ForbiddenItlwm` `v0.7.0-beta.3` (`5271d05`) | 合入上游开放 PR `#151`（`iwx_tvqm_enable_txq()` 失败回滚时刷出 TID 并发送 `IWX_SCD_QUEUE_CFG(flags = 0)` 禁用队列；`awdlCh6TxSetup` / `awdlCoexTxSetup` 回滚发送 `IWX_REMOVE_STA` 前先执行 `iwx_flush_sta_tids(..., 0xffff)`），面向 `tahoe` 目标编译 |
| **`BlueToolFixup.kext` (`2.7.3`)** | `acidanthera/BrcmPatchRAM` (`2.7.2`) | 带 `-btlfxa2dpcheck` 补丁的构建版（绕过 macOS `bluetoothd` FastConnect A2DP BT-Clock 门控），与 `BTLEAdvFixup 0.9.15` 协同工作 |
| **`XhciNudge.kext` (`1.0.0`)** | `MonkaKokosowa/XhciNudge` | 配合 `xhcinudge=1` 按 `1 ms` 周期消除 AMD Hawk Point 单 MSI 向量 XHCI ~2s 延迟 |
| **`NMXAudio.kext` (`1.0.0`, FA507UV 补丁版)** | `nullmoth/nvidia-macos-driver` `3.1`–`3.4.1`（原版 SHA-256 `61776769…c0d5`） | 基于 [`nullmoth/1401#234`](https://github.com/nullmoth/1401/issues/234) 与 [`nullmoth/nvidia-macos-driver#863`](https://github.com/nullmoth/nvidia-macos-driver/issues/863)：<br>1. `0x1d84`–`0x1d8b`（ALC255/256 `COEF 0x46`）：`|= 0x3000` → `&= ~0x3000`<br>2. `0x1b84`–`0x1c61`（ASUS EAPD 块）：匹配 `ALC256` + `1043:1c23`，读写 `COEF 0x36` 并清零 bit 13（`&= ~0x2000`）<br>*(补丁后 SHA-256：`712fc5767099d352e6f25d00f630f8286186e1e6916a783b2002089de0e97c96`)* |
| **`NinpiaMTLDriver.bundle` (`v1.1.1` 热修复)** | `lhdswl/ninpia` `v1.1.1` (`d111fa9`) | `metal/src/frontend/NinpiaMTLInternal.h:1314` 将 `NinpiaMTLFunctionConstant` 基类从 `NSObject` 改为 `MTLFunctionConstant`，修复 `DynamicBackgroundPosterExtension` 等 Swift/VFX 调用方 `SIGABRT` 崩溃循环（[`lhdswl/ninpia#18`](https://github.com/lhdswl/ninpia/issues/18)） |
| **`VoodooI2C` / `VoodooI2CHID`（`dc1d2df` CI 自编，已实测）** | `VoodooI2C/VoodooI2C` `v2.9.1` (`2024-11-06`) | 官方 release 已滞后 2 年；已由 `shir0ki/VoodooI2C`（`macos-15-intel` CI，`c7b0bbb6`）编出包含 `#578`（AMD LPSS 时钟门控保护）、`#574/#577`（AMD 总线时序）、`#595/#589`、`VoodooI2CHID#82/#86` 及 **`#606`（`10ms×100` 丢失唤醒恢复）** 的 `Release` 构建，实机重启验收通过（`VoodooI2C` UUID `7EC73561-34A0-36A7-8D07-EDE4EFE8035D`，`VoodooI2CHID` UUID `8F26B485-C019-3039-84C0-626B697DDE62`） |

---

## 1.5 已上报的上游 Issues（2027-01-02）

- [`nullmoth/nvidia-macos-driver#863`](https://github.com/nullmoth/nvidia-macos-driver/issues/863) — `NMXAudio` `ALC256`（`1043:1c23`）扬声器无声 & 过载（已补测 `COEF 0x46`/`0x36` 修复结果）
- [`nullmoth/1401#234`](https://github.com/nullmoth/1401/issues/234) — 同系列 `FA507NU` 补丁在 `FA507UV`（`1043:1c23`）上实测确认成功
- [`lhdswl/ninpia#18`](https://github.com/lhdswl/ninpia/issues/18) — `NinpiaMTLFunctionConstant` 继承自 `NSObject` 导致 Swift/VFX 强转崩溃（附一行修复）
- [`lhdswl/ninpia#19`](https://github.com/lhdswl/ninpia/issues/19) — Edge 159 默认开启 `Skia Graphite` 时模糊区域出现黑点（禁用退回 `Ganesh` 即恢复）

> **重要提示**：替换新版 `IntelBluetoothFirmware.kext` 后，需执行**完整关机断电再开机**（而非软重启），AX210 蓝牙芯片才会丢弃内存中的旧固件并重新加载 `2026-09-23` 固件。若升级上游包，请先确认上游已合入对应 PR 与新固件再替换。

---

## 2. `EFI/OC/config.plist` 关键调优

1. **`Kernel -> Quirks -> PowerTimeoutKernelPanic = False`**  
   在 macOS Tahoe 上开启此项会把内核字符串 `"com.apple"` 改写为 `"not.apple"`，导致 `pf` 校验失败并关闭用户态网络路径（`net.link.generic.system.enable_netagent = 0`），直接影响 AirDrop 的 QUIC 传输与速率。设为 `False` 后恢复 `enable_netagent = 1`。
2. **`boot-args` 无线与蓝牙调优参数**  
   * `itlwm_cc=CN`：开机即设定国家/地区代码（按实际所在国家/地区填写），使 5 GHz / AirDrop 信道直接就绪而不退回慢速信道 6；
   * `-btleadvnodupfilter`：关闭 Intel 蓝牙控制器按地址去重的扫描过滤，避免 AirDrop 与邻近设备的 BLE 广播变更延迟达 ~10 秒；
   * **避免启用 `-btleadvirklist`**：在当前上游状态（`ForbiddenItlwm#153` / `#156`）下启用该参数可能导致部分 BLE 键盘/鼠标外设无法自动重连。

---

## 3. 配套用户态软件定制（独立仓库）

* **`ASUSControl.app` (`0.4.1-zh`)**：基于 `ixboss/asus-control-macos` (`v0.4.0`) 本地修复了 `asusctld` 通知反馈死循环与 UI 卡顿问题，补充 `FA507UV` 机型适配及完整简体中文化界面。

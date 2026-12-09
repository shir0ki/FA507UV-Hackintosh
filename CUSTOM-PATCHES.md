# 本地定制修改与非上游原版组件说明（`CUSTOM-PATCHES.md`）

为防止日后升级上游驱动时覆盖本机关键修复，本文件记录此 EFI 中**脱离上游正式发行版或经过本地修改/重编**的组件与参数。

---

## 1. 自定义修改 / 重编驱动清单

| 组件 | 上游基线 | 脱离上游的修改内容 |
| :--- | :--- | :--- |
| **`IntelBluetoothFirmware.kext` (`2.5.1`)** | `OpenIntelWireless/IntelBluetoothFirmware` (`a414375`, `2.5.0`) | 1. 合入上游 PR `#518`（`BtIntel::isReplyTo`，循环等待匹配 opcode 的 `Command Complete` / `Command Status` 事件，避免睡眠唤醒或热重启后中断管道残留的 LE 广播报告导致 `Intel version event size mismatch`）<br>2. 将 `fw/` 下的 `ibt-0040-0041.{sfi,ddc}`、`ibt-0040-1050.{sfi,ddc}`、`ibt-0040-4150.{sfi,ddc}`、`ibt-0041-0041.{sfi,ddc}` 全部更新为 `linux-firmware` `2026-09-23` 最新官方固件（`BT_Solar_REL82251_23.50.26393.82251`） |
| **`ForbiddenItlwm.kext` (`0.7.0-beta.3 + PR #151`)** | `retropineaple/ForbiddenItlwm` `v0.7.0-beta.3` (`5271d05`) | 合入上游开放 PR `#151`（`iwx_tvqm_enable_txq()` 失败回滚时刷出 TID 并发送 `IWX_SCD_QUEUE_CFG(flags = 0)` 禁用队列；`awdlCh6TxSetup` / `awdlCoexTxSetup` 回滚发送 `IWX_REMOVE_STA` 前先执行 `iwx_flush_sta_tids(..., 0xffff)`），面向 `tahoe` 目标编译 |
| **`BlueToolFixup.kext` (`2.7.3`)** | `acidanthera/BrcmPatchRAM` (`2.7.2`) | 带 `-btlfxa2dpcheck` 补丁的构建版（绕过 macOS `bluetoothd` FastConnect A2DP BT-Clock 门控），与 `BTLEAdvFixup 0.9.12` 协同工作 |
| **`XhciNudge.kext` (`1.0.0`)** | 本地定制驱动 | 配合 `xhcinudge=1` 按 `1 ms` 周期向 AMD Hawk Point XHCI 控制器发送 LAPIC/x2APIC IPI，防止 USB 中断卡死 |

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

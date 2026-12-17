#!yaml-readme -p data/*.yaml --output README.md --group-by vendor

{{- $icons := dict "AIC" "🧩" "MediaTek" "📶" "Qualcomm Atheros" "🛰️" "Ralink" "📻" "Realtek" "📡"}}
{{- $descs := dict "AIC" "厂商驱动为主，主线内核尚未覆盖" "MediaTek" "mt76 主线驱动覆盖最广，Linux 免驱的主力" "Qualcomm Atheros" "ath9k_htc 老牌驱动，稳定、资料多" "Ralink" "rt2800usb 老芯片，免驱但性能和特性有限" "Realtek" "rtw88 / rtl8xxxu 陆续进主线，macOS 依赖第三方 kext"}}
{{- $status := dict "free" "✅ 免驱" "driver" "🔧 需驱动" "partial" "⚠️ 部分可用" "unsupported" "❌ 不支持" "unknown" "❓ 未验证"}}
{{- $total := 0}}
{{- $linuxFree := 0}}
{{- $winFree := 0}}
{{- $macFree := 0}}
{{- range $vendor, $items := .}}
{{- $total = add $total (len $items)}}
{{- range $item := $items}}
{{- if eq $item.linux "free"}}{{$linuxFree = add $linuxFree 1}}{{end}}
{{- if eq $item.windows "free"}}{{$winFree = add $winFree 1}}{{end}}
{{- if eq $item.macos "free"}}{{$macFree = add $macFree 1}}{{end}}
{{- end}}
{{- end}}
<div align="center">

<img src="docs/logo.svg" width="110" alt="awesome-usb-wifi logo" />

# 📡 Awesome USB Wi-Fi

**USB 无线网卡兼容性速查：一款芯片在 Windows / Linux / macOS 上要不要装驱动、能不能免驱，一查便知**

已收录 **{{$total}}** 款芯片 · **{{len .}}** 家厂商 · Linux 免驱 **{{$linuxFree}}** 款 · Windows 免驱 **{{$winFree}}** 款 · macOS 免驱 **{{$macFree}}** 款

[![Stars](https://img.shields.io/github/stars/LinuxSuRen/awesome-usb-wifi?style=flat-square)](https://github.com/LinuxSuRen/awesome-usb-wifi/stargazers)
[![Last Commit](https://img.shields.io/github/last-commit/LinuxSuRen/awesome-usb-wifi?style=flat-square)](https://github.com/LinuxSuRen/awesome-usb-wifi/commits)
[![Entries](https://img.shields.io/badge/entries-{{$total}}-blue?style=flat-square)](#目录)
[![License](https://img.shields.io/badge/license-Apache--2.0-green?style=flat-square)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen?style=flat-square)](CONTRIBUTING.md)
[![Validate](https://github.com/LinuxSuRen/awesome-usb-wifi/actions/workflows/validate.yaml/badge.svg)](https://github.com/LinuxSuRen/awesome-usb-wifi/actions/workflows/validate.yaml)

</div>

## 目录

{{- range $vendor, $items := .}}
- {{index $icons $vendor}} [{{$vendor}}](#{{lower $vendor | replace " " "-"}})（{{len $items}}）
{{- end}}

## 三分钟看懂

| 标记 | 含义 |
|---|---|
| ✅ 免驱 | 系统自带驱动，插上即用，不需要手动装任何东西 |
| 🔧 需驱动 | 有可用驱动，但需要手动安装：内核模块、DKMS、厂商驱动包或 kext |
| ⚠️ 部分可用 | 有驱动但受限：仅旧系统、仅 Intel Mac、需关闭 SIP、功能不全等，备注里会写清楚 |
| ❌ 不支持 | 目前没有可用驱动 |
| ❓ 未验证 | 缺少可靠证据。测试过之后欢迎提交 PR 把它变成确定值 |

**三个系统为什么答案差这么多：**

- **Linux**：USB Wi-Fi 驱动绝大多数在内核主线里（mac80211 体系），芯片进了主线就是免驱；只有厂商自己维护的 DKMS 驱动才需要安装。代价是版本门槛，备注里的「5.18 起」就是内核 5.18 起免驱。
- **Windows**：没有 Wi-Fi 的 USB 通用类驱动，插上后基本都要装厂商驱动。卖家说的「免驱」通常指随盒附了驱动盘、或机器上已预装该驱动，重装系统后往往就失效了。
- **macOS**：原生驱动只覆盖 Apple 自己的无线模块。第三方 USB 网卡要靠厂商 kext，现在只有 Realtek 系有社区 kext（[chris1111/macOS-RTL-WIFI](https://github.com/chris1111/macOS-RTL-WIFI)，仅 Intel Mac、需关闭 SIP、接口显示为「802.11n NIC」而不是 Wi-Fi 菜单），Apple Silicon 与 MediaTek / Ralink / Atheros 基本无解。

> 表里的「免驱」只认系统自带驱动。第三方 kext、DKMS、厂商安装包统一算「需驱动」或「部分可用」。

{{range $vendor, $items := .}}
<a id="{{lower $vendor | replace " " "-"}}"></a>
## {{index $icons $vendor}} {{$vendor}}({{len $items}})

> {{index $descs $vendor}}

| 芯片 | VID:PID | 规格 | Windows | Linux | macOS | 常见产品 | 驱动与备注 |
|---|---|---|---|---|---|---|---|
{{- range $item := $items}}
| [{{$item.name}}]({{$item.source}}) | `{{$item.vid_pid}}` | {{$item.wifi}} · {{$item.bus}} | {{index $status $item.windows}} | {{index $status $item.linux}} | {{index $status $item.macos}} | {{if $item.products}}{{$item.products}}{{else}}—{{end}} | {{if $item.note}}{{$item.note}}{{else}}—{{end}} |
{{- end}}
{{end}}

## 如何自查你的网卡

买之前先对芯片，买之后先对 VID:PID：

```bash
# Linux
lsusb                                  # 找到 148f:7601 这样的 VID:PID
sudo dmesg | grep -iE 'usb|firmware'   # 看有没有固件加载失败
lsmod | grep -E 'mt76|rtw|rtl|ath9k|rt2800'
```

- **Windows**：设备管理器 → 网络适配器 → 属性 → 详细信息 → 硬件 ID，形如 `USB\VID_0E8D&PID_7961`。
- **macOS**：`system_profiler SPUSBDataType` 里找厂商与产品 ID，或在「系统报告 → USB」里看。

查到 VID:PID 后直接在[表里](#目录)搜：同一款芯片不同品牌共用一行，「常见产品」列只是举例。

## 配套工具

本表只回答「这张网卡能不能用」。真要改本机网络配置（切静态 IP、改 DNS、连 Wi-Fi、改 hosts、开关系统代理），可以用 [net-tool](https://github.com/LinuxSuRen/net-tool)：单个二进制覆盖 macOS / Windows / Linux，同一套命令加自带 Web UI，`net-tool list` 一次看清本机网卡与地址，多张无线网卡时用 `--iface` 指定。

## 贡献

欢迎补充实测过的芯片与网卡。数据在 [data](data) 目录，每款芯片一个 YAML 文件，README 由 [generator workflow](.github/workflows/generator.yaml) 自动生成，**请不要直接改 README.md**。

字段说明、状态定义与证据要求见 [CONTRIBUTING.md](CONTRIBUTING.md)。没把握的字段写 `unknown`，比写错的结论有价值。

## 许可

本表以 [Apache-2.0](LICENSE) 发布；芯片与驱动资料的版权归各自厂商与作者所有。兼容性结论来自社区实测，不构成购买建议或可用性保证。

# 贡献指南

欢迎补充你实测过的 USB 无线网卡。本仓库的 README 由 [generator workflow](.github/workflows/generator.yaml) 基于 `data/` 目录下的 YAML 文件自动生成，请只改 `data/`，**不要直接编辑 README.md**。

一句话原则：**写你有证据的结论，没把握就写 `unknown`**。一条「未验证」不会误导人，一条写错的「免驱」会让人白买一块网卡。

## 收录粒度：按芯片，不按品牌

同一款芯片（如 RTL8812AU）会被几十个品牌做成不同外壳的网卡，驱动兼容性由芯片决定，因此：

- 一个芯片一个 YAML 文件，文件名用芯片名的 kebab-case：`data/rtl8812au.yaml`；
- 同一芯片不同品牌**不重复收录**，把验证过的型号写进 `products`；
- 芯片后缀不同就是不同芯片，例如 RTL8188EU 与 RTL8188FU、RTL8821AU 与 RTL8821CU，请分开收录。

## 字段说明

```yaml
name: RTL8812AU
vendor: Realtek
vid_pid: "0bda:8812"
wifi: Wi-Fi 5
bus: USB 3.0
windows: driver
linux: free
macos: partial
products: ALFA AWUS036ACH、TP-Link Archer T4U v1
note: 内核 rtw88（6.14 起），旧内核用 DKMS 驱动；macOS 需第三方 kext（仅 Intel Mac）
source: https://github.com/morrownr/8812au-20210820
```

| 字段 | 必填 | 说明 |
|---|---|---|
| `name` | ✅ | 芯片型号，用官方写法（`RTL8812AU`、`MT7921AU`），全仓库唯一 |
| `vendor` | ✅ | 芯片厂商，必须是下方[白名单](#厂商vendor白名单)之一 |
| `vid_pid` | ✅ | 十六进制 `vvvv:pppp`，小写；多个 ID 用 ` / ` 分隔（如 `0bda:8812 / 0bda:881a`） |
| `wifi` | ✅ | 无线规格：`Wi-Fi 4` / `Wi-Fi 5` / `Wi-Fi 6` / `Wi-Fi 6E` / `Wi-Fi 7` |
| `bus` | ✅ | 接口：`USB 2.0` / `USB 3.0` |
| `windows` | ✅ | Windows 支持情况，取值见[状态定义](#状态定义) |
| `linux` | ✅ | Linux 支持情况 |
| `macos` | ✅ | macOS 支持情况 |
| `source` | ✅ | 证据链接（https），见[证据要求](#证据要求) |
| `products` | 可选 | 验证过的具体型号，用顿号分隔，≤ 60 字 |
| `note` | 可选 | 驱动名、内核版本门槛、已知坑，≤ 120 字 |

所有字段都不能包含竖线 `|`（会破坏表格）。`note` 里不要写「4.2+」这种半角加号，写成「4.2 起」，否则会被模板转义成 `&#43;`。

## 状态定义

| 取值 | 含义 | 判定标准 |
|---|---|---|
| `free` | 免驱 | 系统自带驱动，插上即用 |
| `driver` | 需驱动 | 有可用驱动，但要手动安装（DKMS / 厂商安装包 / kext） |
| `partial` | 部分可用 | 有驱动但受限：仅旧系统、仅 Intel Mac、需关闭 SIP、功能不全等，必须在 `note` 里写清楚限制 |
| `unsupported` | 不支持 | 没有可用驱动 |
| `unknown` | 未验证 | 缺证据。宁可留空，不要猜 |

**怎么判断「免驱」：**

- Linux：驱动在内核主线（`lsmod` 里能看到对应模块，插上就出网卡），才算 `free`。厂商 DKMS 驱动、需要 `make install` 的一律 `driver`。
- Windows：Windows 自带或联网自动装好、不需要你手动跑安装包，才算 `free`。卖家说的「免驱」通常指附赠驱动盘或已预装驱动，不算。
- macOS：macOS 原生支持的才算 `free`。第三方 kext（如 chris1111 系列）算 `partial`，并注明「仅 Intel Mac / 需关闭 SIP」。

`partial` 与 `unsupported` 的区别：能跑但有限制是 `partial`；完全跑不起来是 `unsupported`。

## 证据要求

`source` 必填，指向能支撑这条结论的页面，优先级从高到低：

1. 内核驱动文档或源码（[LKDDb](https://cateee.net/lkddb/)、kernel.org、morrownr 的 [USB-WiFi 文档](https://github.com/morrownr/USB-WiFi)）；
2. 芯片厂商 / 品牌厂商的驱动下载页；
3. 你本人的实测记录（issue、博客、仓库里的说明），要写清系统版本、内核版本与现象。

多条芯片共用同一份驱动文档是允许的（例如多款 MediaTek 芯片都指向 morrownr 的内核支持列表）。CI 会检查 `source` 能否打开。

## 怎么拿到 VID:PID

- **Linux**：`lsusb`，输出形如 `Bus 001 Device 004: ID 0e8d:7961 MediaTek Inc. ...`；
- **Windows**：设备管理器 → 网络适配器 → 右键属性 → 详细信息 → 硬件 ID，形如 `USB\VID_0E8D&PID_7961`；
- **macOS**：`system_profiler SPUSBDataType`，或在「系统报告 → USB」里看厂商 ID / 产品 ID。

注意有些网卡有「双态」ID：插入时是一个 ID（如 bootrom），加载固件后会变成另一个 ID（如 `a69c:8d80` → `a69c:8d81`）。以 `lsusb` 实际看到的为准，必要时在 `note` 里说明。

## 厂商（vendor）白名单

`AIC`、`MediaTek`、`Qualcomm Atheros`、`Ralink`、`Realtek`

不随意新增厂商——分类一膨胀，目录就失去导航价值。确实需要新增（例如 Broadcom、Intel），请先开 issue 说明要收录哪些芯片。

## 提交流程

1. Fork 本仓库，在 `data/` 新增 YAML 文件（**不要动 README.md**）；
2. 本地自测：

   ```bash
   python3 -m pip install pyyaml
   python3 .github/scripts/validate_data.py
   python3 .github/scripts/check_links.py
   ```

3. 提交 PR，按 [PR 模板](.github/PULL_REQUEST_TEMPLATE.md) 写清测试环境与结论；
4. CI 通过后由维护者合并，README 由 generator 自动重新生成并提交（提交信息带 `ci skip`，不会再触发一次生成）。

## 会被拒绝的情况

1. **没有证据的结论**：`free` / `unsupported` 必须有 `source` 支撑；纯凭印象写的会被要求改成 `unknown`。
2. **拿品牌当芯片**：同一芯片换个品牌再提一条，会被合并到已有条目。
3. **把第三方驱动算成免驱**：DKMS、厂商安装包、kext 都不算免驱。
4. **改 README.md**：CI 会直接拦下。
5. **重复的 VID:PID**：同一个 ID 不能出现在两个条目里。
6. **来源是死链或推广页**：`source` 打不开、或指向电商推广页的 PR 不合并。

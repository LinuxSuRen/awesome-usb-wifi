## 收录检查清单

请确认以下各项后再提交：

- [ ] 在 `data/` 目录新增了独立的 YAML 文件（未直接编辑 `README.md`）
- [ ] 文件名是芯片名的 kebab-case（如 `rtl8812au.yaml`）
- [ ] `vid_pid` 在三个系统上都核对过（`lsusb` / 设备管理器 / 系统报告）
- [ ] 三列状态只写实测或可查证的结论，没把握写 `unknown`
- [ ] `source` 是可正常打开的驱动文档、厂商页面或实测记录（https）
- [ ] `vendor` 使用的是[现有厂商](../CONTRIBUTING.md#厂商vendor白名单)之一
- [ ] 已 `grep data/` 确认芯片此前没有被收录

### 芯片信息

<!-- 芯片型号、VID:PID、你在哪些系统 / 版本上测过、结果如何（1~3 句） -->

### 自测

<!-- 本地可执行：python3 .github/scripts/validate_data.py 与 python3 .github/scripts/check_links.py -->

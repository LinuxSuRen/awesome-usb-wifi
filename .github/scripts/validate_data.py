#!/usr/bin/env python3
"""校验 data/*.yaml：字段、vendor 白名单、状态枚举、VID:PID 格式、文件名与唯一性。

本地运行：python3 .github/scripts/validate_data.py
"""

from __future__ import annotations

import glob
import os
import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
VENDORS_FILE = ROOT / ".github" / "vendors.txt"
TPL_FILE = ROOT / "README.tpl"

REQUIRED = ("name", "vendor", "vid_pid", "wifi", "bus", "windows", "linux", "macos", "source")
OPTIONAL = ("products", "note", "ignore")
STATUS = {"free", "driver", "partial", "unsupported", "unknown"}

KEBAB = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
VID_PID = re.compile(r"^[0-9a-f]{4}:[0-9a-f]{4}$")
MAX_NOTE = 120
MAX_PRODUCTS = 60

errors: list[str] = []
sources: dict[str, str] = {}
vid_pids: dict[str, str] = {}
names: dict[str, str] = {}


def fail(rel: str, msg: str) -> None:
    errors.append(f"{rel}: {msg}")


def main() -> int:
    vendors = {
        line.strip()
        for line in VENDORS_FILE.read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.lstrip().startswith("#")
    }
    tpl = TPL_FILE.read_text(encoding="utf-8")

    files = sorted(glob.glob(str(ROOT / "data" / "*.yaml")))
    if not files:
        print("data/ 目录下没有找到任何 YAML 文件", file=sys.stderr)
        return 1

    for path in files:
        rel = os.path.relpath(path, ROOT)
        stem = Path(path).stem
        if not KEBAB.match(stem):
            fail(rel, "文件名必须是 kebab-case（如 rtl8812au.yaml）")

        try:
            item = yaml.safe_load(Path(path).read_text(encoding="utf-8"))
        except yaml.YAMLError as exc:
            fail(rel, f"YAML 解析失败：{exc}")
            continue
        if not isinstance(item, dict):
            fail(rel, "顶层必须是键值对象")
            continue

        unknown = set(item) - set(REQUIRED) - set(OPTIONAL)
        if unknown:
            fail(rel, f"出现未知字段：{', '.join(sorted(unknown))}")

        if item.get("ignore") is True:
            continue

        for field in REQUIRED:
            value = item.get(field)
            if not isinstance(value, str) or not value.strip():
                fail(rel, f"缺少必填字段或值为空：{field}")
        for field in ("products", "note"):
            value = item.get(field)
            if value is not None and not isinstance(value, str):
                fail(rel, f"{field} 必须是字符串")

        # 表格里出现竖线会把列切坏
        for field in REQUIRED + ("products", "note"):
            value = item.get(field)
            if isinstance(value, str) and "|" in value:
                fail(rel, f"{field} 不能包含竖线 |（会破坏表格）")

        name = item.get("name")
        if isinstance(name, str):
            key = name.strip().lower()
            if key in names:
                fail(rel, f"name 与 {names[key]} 重复：{name}")
            else:
                names[key] = rel

        vendor = item.get("vendor")
        if isinstance(vendor, str):
            if vendor not in vendors:
                fail(rel, f"vendor「{vendor}」不在白名单中（可选：{', '.join(sorted(vendors))}）")
            elif f'"{vendor}"' not in tpl:
                fail(rel, f"vendor「{vendor}」未在 README.tpl 的 $icons / $descs 中登记")

        for os_name in ("windows", "linux", "macos"):
            value = item.get(os_name)
            if isinstance(value, str) and value not in STATUS:
                fail(rel, f"{os_name} 的状态「{value}」不合法（可选：{', '.join(sorted(STATUS))}）")

        vid_pid = item.get("vid_pid")
        if isinstance(vid_pid, str):
            ids = [part.strip() for part in vid_pid.split("/")]
            if not ids or any(not VID_PID.match(part) for part in ids):
                fail(rel, f"vid_pid 必须是 4 位十六进制，如 0e8d:7961：{vid_pid}")
            for part in ids:
                if part in vid_pids:
                    fail(rel, f"vid_pid {part} 与 {vid_pids[part]} 重复")
                else:
                    vid_pids[part] = rel

        source = item.get("source")
        if isinstance(source, str):
            if not source.startswith("https://"):
                fail(rel, f"source 必须是 https 地址：{source}")
            elif source in sources:
                # 多个芯片共用同一份驱动文档是允许的
                pass
            else:
                sources[source] = rel

        products = item.get("products")
        if isinstance(products, str) and len(products) > MAX_PRODUCTS:
            fail(rel, f"products 超过 {MAX_PRODUCTS} 字（当前 {len(products)}）")
        note = item.get("note")
        if isinstance(note, str) and len(note) > MAX_NOTE:
            fail(rel, f"note 超过 {MAX_NOTE} 字（当前 {len(note)}）")

    if errors:
        print("校验未通过：\n", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"校验通过：{len(files)} 个条目，{len(vendors)} 个厂商，{len(sources)} 个证据链接")
    return 0


if __name__ == "__main__":
    sys.exit(main())

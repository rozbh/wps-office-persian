#!/usr/bin/env python3
"""Extract and convert the Persian (fa_IR) Hunspell dictionary for WPS Office.

Source: wachin/wps-office-12-language-packs
  -> submodule third-party/libreoffice-dictionaries-collection/dicts/dict-fa
     (https://github.com/wachin/libreoffice-dictionaries-collection/tree/main/dicts/dict-fa)

Upstream dictionary: Lilak Persian Spell Checking Dictionary (Apache-2.0)

Usage:
  python3 tools/extract_fa_dict.py
  python3 tools/extract_fa_dict.py --source /path/to/wps-office-12-language-packs
  python3 tools/extract_fa_dict.py --output Build/DICTS/dicts/fa_IR
"""

from __future__ import annotations

import argparse
import shutil
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_OUTPUT = ROOT / "Build/DICTS/dicts/fa_IR"

RAW_BASE = (
    "https://raw.githubusercontent.com/wachin/"
    "libreoffice-dictionaries-collection/main/dicts/dict-fa"
)

FILES = {
    "fa-IR.aff": "main.aff",
    "fa-IR.dic": "main.dic",
    "LICENSE": "LICENSE",
    "README_fa_IR.txt": "README_fa_IR.txt",
    "package-description.txt": "package-description.txt",
}

DICT_CONF = """\
[Dictionary]
DisplayName=فارسی (ایران)
DisplayName[fa_IR]=فارسی (ایران)
DisplayName[en_US]=Persian (Iran)
DisplayName[es_ES]=Persa (Irán)
DisplayName[zh_CN]=波斯语 (伊朗)
DisplayName[zh_TW]=波斯文 (伊朗)
DisplayName[zh_HK]=波斯文 (伊朗)
DisplayName[zh_MO]=波斯文 (伊朗)
DisplayName[zh_Hant_CN]=波斯文 (伊朗)
"""


def resolve_local_dict_fa(source: Path) -> Path | None:
    candidates = [
        source,
        source / "dicts/dict-fa",
        source / "third-party/libreoffice-dictionaries-collection/dicts/dict-fa",
    ]
    for candidate in candidates:
        if (candidate / "fa-IR.aff").is_file() and (candidate / "fa-IR.dic").is_file():
            return candidate
    return None


def extract_from_local(src_dir: Path, out_dir: Path) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    for src_name, dst_name in FILES.items():
        src_path = src_dir / src_name
        if src_path.is_file():
            shutil.copy2(src_path, out_dir / dst_name)
        elif src_name in ("fa-IR.aff", "fa-IR.dic"):
            raise FileNotFoundError(f"Required file missing: {src_path}")
    (out_dir / "dict.conf").write_text(DICT_CONF, encoding="utf-8")


def extract_from_github(out_dir: Path) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    for src_name, dst_name in FILES.items():
        url = f"{RAW_BASE}/{src_name}"
        print(f"Downloading {url} -> {out_dir / dst_name}")
        with urllib.request.urlopen(url, timeout=60) as resp:
            (out_dir / dst_name).write_bytes(resp.read())
    (out_dir / "dict.conf").write_text(DICT_CONF, encoding="utf-8")


def verify_output(out_dir: Path) -> None:
    aff = out_dir / "main.aff"
    dic = out_dir / "main.dic"
    conf = out_dir / "dict.conf"
    for p in (aff, dic, conf):
        if not p.is_file() or p.stat().st_size == 0:
            raise RuntimeError(f"Verification failed: {p} is missing or empty")
    aff_head = aff.read_text(encoding="utf-8", errors="replace")[:1024]
    if "SET UTF-8" not in aff_head:
        raise RuntimeError("Expected SET UTF-8 in main.aff")
    first_line = dic.open("r", encoding="utf-8").readline().strip()
    print(f"Verified {out_dir}: SET UTF-8, {first_line} entries in main.dic")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--source",
        type=Path,
        default=None,
        help="Path to local wps-office-12-language-packs or dict-fa folder. "
        "If omitted, downloads directly from wachin/libreoffice-dictionaries-collection.",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=DEFAULT_OUTPUT,
        help=f"Destination WPS dictionary folder (default: {DEFAULT_OUTPUT})",
    )
    args = parser.parse_args()

    if args.source is not None:
        local_dir = resolve_local_dict_fa(args.source)
        if local_dir is None:
            print(
                f"Error: Could not locate dict-fa/fa-IR.aff & fa-IR.dic under {args.source}",
                file=sys.stderr,
            )
            return 1
        print(f"Extracting from local path: {local_dir}")
        extract_from_local(local_dir, args.output)
    else:
        extract_from_github(args.output)

    verify_output(args.output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

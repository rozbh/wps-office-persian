#!/usr/bin/env python3
"""Package Persian standalone cross-platform bundles (including installers) in Build/Persian/."""

from __future__ import annotations

import argparse
import hashlib
import shutil
import subprocess
import tarfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DICT_FA = ROOT / "Build/DICTS/dicts/fa_IR"
MUI_FA = ROOT / "Build/MUI/mui/fa_IR"
MUI_FA_V12 = ROOT / "Build/MUI/mui-wps12/fa_IR"
ADDONS_FA_V12 = ROOT / "Build/MUI/mui-wps12/addons"
FIX_DIR = ROOT / "Fix-language-selector"
INSTALLERS_DIR = ROOT / "installers"
OUT_PERSIAN = ROOT / "Build/Persian"


def write_zip(entries: list[tuple[Path, str]], out_zip: Path) -> None:
    out_zip.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(out_zip, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for src_path, arc_prefix in entries:
            if src_path.is_file():
                zf.write(src_path, arc_prefix)
            elif src_path.is_dir():
                for p in sorted(src_path.rglob("*")):
                    if p.is_file():
                        rel = p.relative_to(src_path).as_posix()
                        zf.write(p, f"{arc_prefix}/{rel}")


def _clean_tarinfo(ti: tarfile.TarInfo) -> tarfile.TarInfo:
    """Strip host UID/GID/username from tar headers for privacy and safe root extraction."""
    ti.uid = 0
    ti.gid = 0
    ti.uname = "root"
    ti.gname = "root"
    if ti.isdir():
        ti.mode = 0o755
    elif ti.mode & 0o111:
        ti.mode = 0o755
    else:
        ti.mode = 0o644
    return ti


def write_tar_xz(entries: list[tuple[Path, str]], out_tar: Path) -> None:
    out_tar.parent.mkdir(parents=True, exist_ok=True)
    with tarfile.open(out_tar, "w:xz") as tf:
        for src_path, arc_prefix in entries:
            if src_path.is_file():
                tf.add(src_path, arcname=arc_prefix, filter=_clean_tarinfo)
            elif src_path.is_dir():
                for p in sorted(src_path.rglob("*")):
                    if p.is_file():
                        rel = p.relative_to(src_path).as_posix()
                        tf.add(p, arcname=f"{arc_prefix}/{rel}", filter=_clean_tarinfo)


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def rebuild_7z(src_dir: Path, out_7z: Path) -> None:
    if out_7z.exists():
        out_7z.unlink()
    cmd = ["7z", "a", "-t7z", "-mx=7", str(out_7z), src_dir.name]
    subprocess.run(cmd, cwd=src_dir.parent, check=True)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--persian-only",
        action="store_true",
        help="Only rebuild Build/Persian/ standalone bundles (skip 7z rebuild of full dicts.7z & mui.7z)",
    )
    args = parser.parse_args()

    for required in (DICT_FA / "main.aff", DICT_FA / "main.dic", DICT_FA / "dict.conf", MUI_FA / "lang.conf"):
        if not required.is_file():
            raise FileNotFoundError(f"Missing required artifact: {required}")

    OUT_PERSIAN.mkdir(parents=True, exist_ok=True)

    # 1. Standalone Persian Spellcheck Dict package
    dict_entries = [(DICT_FA, "fa_IR")]
    write_zip(dict_entries, OUT_PERSIAN / "wps-persian-dict-fa_IR.zip")
    write_tar_xz(dict_entries, OUT_PERSIAN / "wps-persian-dict-fa_IR.tar.xz")

    # 2. Standalone Persian MUI packages (WPS 11 & WPS 12)
    mui_entries = [(MUI_FA, "fa_IR")]
    write_zip(mui_entries, OUT_PERSIAN / "wps-persian-mui-fa_IR.zip")
    write_tar_xz(mui_entries, OUT_PERSIAN / "wps-persian-mui-fa_IR.tar.xz")
    if (MUI_FA_V12 / "lang.conf").is_file():
        mui12_entries = [(MUI_FA_V12, "fa_IR")]
        if ADDONS_FA_V12.is_dir():
            mui12_entries.append((ADDONS_FA_V12, "addons"))
        write_zip(mui12_entries, OUT_PERSIAN / "wps-persian-mui-wps12-fa_IR.zip")
        write_tar_xz(mui12_entries, OUT_PERSIAN / "wps-persian-mui-wps12-fa_IR.tar.xz")

    # 3. Full Persian cross-platform bundle (dict + WPS 11 & 12 mui + Main Page addons + lang_list + Office.conf + installers)
    full_entries: list[tuple[Path, str]] = [
        (DICT_FA, "dicts/fa_IR"),
        (MUI_FA, "mui/fa_IR"),
        (FIX_DIR / "lang_list_community.json", "lang_list/lang_list_community.json"),
        (FIX_DIR / "lang_list_wps12.json", "lang_list/lang_list.json"),
        (FIX_DIR / "lang_setting_wps12.json", "lang_list/lang_setting.json"),
        (FIX_DIR / "Office.conf.fa_IR", "config/Office.conf.fa_IR"),
        (ROOT / "Build/linux-x64/wps_langlist_fa.so", "linux-x64/wps_langlist_fa.so"),
    ]
    if (MUI_FA_V12 / "lang.conf").is_file():
        full_entries.append((MUI_FA_V12, "mui-wps12/fa_IR"))
    if ADDONS_FA_V12.is_dir():
        full_entries.append((ADDONS_FA_V12, "mui-wps12/addons"))
    for script_name in ("install_linux.sh", "install_windows.ps1", "install_windows.bat", "install_macos.sh"):
        sp = INSTALLERS_DIR / script_name
        if sp.is_file():
            full_entries.append((sp, script_name))

    write_zip(full_entries, OUT_PERSIAN / "wps-persian-full-pack.zip")
    write_tar_xz(full_entries, OUT_PERSIAN / "wps-persian-full-pack.tar.xz")

    # Checksums
    checksum_lines = []
    for artifact in sorted(OUT_PERSIAN.glob("wps-persian-*")):
        if artifact.suffix in (".zip", ".xz"):
            checksum_lines.append(f"{sha256_file(artifact)}  {artifact.name}")
    (OUT_PERSIAN / "SHA256SUMS.txt").write_text("\n".join(checksum_lines) + "\n", encoding="utf-8")

    print("Packaging complete! Generated files in Build/Persian/:")
    for p in sorted(OUT_PERSIAN.iterdir()):
        print(f"  {p.name:36s} {p.stat().st_size:10d} bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

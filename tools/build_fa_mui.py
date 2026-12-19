#!/usr/bin/env python3
"""Build the Persian (fa_IR) MUI language pack for WPS Office.

Generates:
  - Build/MUI/mui/fa_IR/fa_IR.png         (40x30 flag icon matching WPS MUI icons)
  - Build/MUI/mui/fa_IR/templates/        (RTL + fa-IR Normal.dotm based on A4 OOXML)
  - Build/MUI/mui/fa_IR/config/           (numberformat, wpsfieldnumber, replace_as_you_type)
  - Build/MUI/mui/fa_IR/l10n/             (Persian metric & guillemet defaults)
  - Build/MUI/mui/fa_IR/*.qm              (all 16 compiled Qt translation modules)
  - src/mui-fa_IR/ts/*.ts                 (editable Qt Linguist source files, optional)
"""

from __future__ import annotations

import argparse
import json
import shutil
import struct
import sys
import zipfile
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import qm_tool  # noqa: E402


def _png_chunk(chunk_type: bytes, data: bytes) -> bytes:
    crc = zlib.crc32(chunk_type + data) & 0xFFFFFFFF
    return struct.pack(">I", len(data)) + chunk_type + data + struct.pack(">I", crc)


def generate_iran_flag_png(path: Path, width: int = 40, height: int = 30) -> None:
    """Create a crisp 40x30 PNG Iran flag icon (green/white/red + subtle border & emblem dot)."""
    green = (35, 159, 64)
    white = (255, 255, 255)
    red = (218, 0, 0)
    border = (180, 180, 180)

    raw_rows = bytearray()
    cx, cy = width // 2, height // 2
    for y in range(height):
        raw_rows.append(0)  # filter type 0 (None)
        for x in range(width):
            if x == 0 or y == 0 or x == width - 1 or y == height - 1:
                r, g, b = border
            elif y < height // 3:
                r, g, b = green
            elif y < (2 * height) // 3:
                # Stylized small central red emblem in the white band
                dx, dy = x - cx, y - cy
                dist2 = dx * dx + dy * dy
                if (4 <= dist2 <= 10 and dy >= -2) or (abs(dx) <= 0 and abs(dy) <= 3):
                    r, g, b = red
                else:
                    r, g, b = white
            else:
                r, g, b = red
            raw_rows.extend((r, g, b))

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    png = (
        b"\x89PNG\r\n\x1a\n"
        + _png_chunk(b"IHDR", ihdr)
        + _png_chunk(b"IDAT", zlib.compress(bytes(raw_rows), 9))
        + _png_chunk(b"IEND", b"")
    )
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(png)


def build_persian_normal_dotm(src_dotm: Path, dst_dotm: Path) -> None:
    """Adapt an A4 RTL OOXML Normal.dotm template to default to Persian (fa-IR), RTL, and clean CS font."""
    dst_dotm.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(src_dotm, "r") as zin, zipfile.ZipFile(
        dst_dotm, "w", compression=zipfile.ZIP_DEFLATED
    ) as zout:
        for item in zin.infolist():
            content = zin.read(item.filename)
            if item.filename == "word/styles.xml":
                text = content.decode("utf-8")
                text = text.replace('w:bidi="ar-SA"', 'w:bidi="fa-IR"')
                if "<w:pPrDefault/>" in text:
                    text = text.replace(
                        "<w:pPrDefault/>",
                        "<w:pPrDefault><w:pPr><w:bidi/></w:pPr></w:pPrDefault>",
                    )
                content = text.encode("utf-8")
            elif item.filename == "word/theme/theme1.xml":
                text = content.decode("utf-8")
                text = text.replace('<a:cs typeface="Arial"/>', '<a:cs typeface="Tahoma"/>')
                text = text.replace('<a:cs typeface="Times New Roman"/>', '<a:cs typeface="Tahoma"/>')
                content = text.encode("utf-8")
            elif item.filename == "word/document.xml":
                text = content.decode("utf-8")
                # Remove East Asian hint/lang on initial paragraph and set Persian RTL
                text = text.replace(
                    '<w:rFonts w:hint="eastAsia" w:eastAsiaTheme="minorEastAsia"/>',
                    '<w:rFonts w:hint="cs" w:cstheme="minorBidi"/>',
                )
                text = text.replace(
                    '<w:lang w:val="en-US" w:eastAsia="zh-CN"/>',
                    '<w:lang w:val="en-US" w:bidi="fa-IR"/>',
                )
                if "<w:pPr>\r\n\t\t\t\t<w:rPr>" in text:
                    text = text.replace(
                        "<w:pPr>\r\n\t\t\t\t<w:rPr>",
                        "<w:pPr>\r\n\t\t\t\t<w:bidi/>\r\n\t\t\t\t<w:rPr>",
                    )
                elif "<w:pPr>\n\t\t\t\t<w:rPr>" in text:
                    text = text.replace(
                        "<w:pPr>\n\t\t\t\t<w:rPr>",
                        "<w:pPr>\n\t\t\t\t<w:bidi/>\n\t\t\t\t<w:rPr>",
                    )
                if '<w:p w:rsidR="00000000" w:rsidRDefault="00000000"/>' in text:
                    text = text.replace(
                        '<w:p w:rsidR="00000000" w:rsidRDefault="00000000"/>',
                        '<w:p w:rsidR="00000000" w:rsidRDefault="00000000"><w:pPr><w:bidi/></w:pPr></w:p>',
                    )
                content = text.encode("utf-8")
            zout.writestr(item, content)


def _detect_default_mui_dir(locale_name: str, fallback: Path) -> Path:
    candidates = [
        ROOT / "Build/MUI/mui" / locale_name,
        Path("/opt/kingsoft/wps-office/office6/mui") / locale_name,
        Path("/usr/lib/office6/mui") / locale_name,
        Path("/var/lib/flatpak/app/com.wps.Office/current/active/files/extra/wps-office/office6/mui")
        / locale_name,
    ]
    for c in candidates:
        if c.is_dir():
            return c
    return fallback


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--base-mui",
        type=Path,
        default=_detect_default_mui_dir("en_US", ROOT / "Build/MUI/mui/en_US"),
        help="Path to en_US base MUI folder (auto-detected from system/Flatpak WPS if installed)",
    )
    parser.add_argument(
        "--rtl-template-mui",
        type=Path,
        default=_detect_default_mui_dir("ar_SA", ROOT / "Build/MUI/mui/fa_IR"),
        help="Path to RTL template source MUI folder (ar_SA or fa_IR)",
    )
    parser.add_argument(
        "--glossary",
        type=Path,
        default=ROOT / "src/mui-fa_IR/glossary_fa_IR.json",
        help="Path to Persian glossary JSON",
    )
    parser.add_argument(
        "--out-mui",
        type=Path,
        default=None,
        help="Output fa_IR MUI folder (auto-selects Build/MUI/mui-wps12/fa_IR for WPS 12 or Build/MUI/mui/fa_IR for WPS 11)",
    )
    parser.add_argument(
        "--base-addons",
        type=Path,
        default=None,
        help="Optional WPS 12 office6/addons directory to also build Persian addon .qm files (Main Page / Start Page)",
    )
    parser.add_argument(
        "--out-addons",
        type=Path,
        default=None,
        help="Output directory for compiled Persian addon .qm files (default: <out-mui>/../addons)",
    )
    parser.add_argument(
        "--export-ts",
        action="store_true",
        help="Also export editable Qt Linguist .ts files to src/mui-fa_IR/ts/",
    )
    args = parser.parse_args()

    if not args.base_mui.is_dir() or not any(args.base_mui.glob("*.qm")):
        print(
            f"ERROR: Base en_US MUI directory not found or has no .qm files: {args.base_mui}\n"
            "Pass --base-mui /path/to/wps-office/office6/mui/en_US from a WPS Office installation.",
            file=sys.stderr,
        )
        return 1

    is_v12_base = (args.base_mui / "kdesign.qm").is_file() or (
        args.base_mui.parent / "lang_list/lang_list.json"
    ).is_file()
    out_mui = args.out_mui or (
        ROOT / "Build/MUI/mui-wps12/fa_IR" if is_v12_base else ROOT / "Build/MUI/mui/fa_IR"
    )
    if args.base_addons is None and is_v12_base:
        cand_addons = args.base_mui.parent.parent / "addons"
        if cand_addons.is_dir():
            args.base_addons = cand_addons
    out_mui.mkdir(parents=True, exist_ok=True)

    # 1. Icon (both fa_IR.png for WPS 11 and flag.png for WPS 12) + lang.conf
    generate_iran_flag_png(out_mui / "fa_IR.png")
    shutil.copy2(out_mui / "fa_IR.png", out_mui / "flag.png")
    (out_mui / "lang.conf").write_text(
        "[Language]\n"
        "DisplayName=فارسی (ایران)\n"
        "DisplayName[fa_IR]=فارسی (ایران)\n"
        "DisplayName[en_US]=Persian (Iran)\n"
        "DisplayName[es_ES]=Persa (Irán)\n"
        "DisplayName[zh_CN]=波斯语 (伊朗)\n"
        "Icon=flag.png\n"
        "FallBack=en_US\n",
        encoding="utf-8",
    )

    # 2. Config files (copied from en_US base)
    src_cfg = args.base_mui / "config"
    dst_cfg = out_mui / "config"
    if src_cfg.is_dir():
        dst_cfg.mkdir(parents=True, exist_ok=True)
        for f in src_cfg.iterdir():
            if f.is_file():
                shutil.copy2(f, dst_cfg / f.name)

    # 3. l10n defaults (Persian metric + guillemets + fallback et/wpp cfg)
    dst_l10n = out_mui / "l10n"
    dst_l10n.mkdir(parents=True, exist_ok=True)
    (dst_l10n / "common.cfg").write_text(
        "[L10N]\n"
        'DEFAULT_FONT = "Tahoma"\n'
        'DEFAULT_WORDART_TEXT_FONT = "Tahoma"\n'
        "FULL_WIDTH_CHARACTER_SUPPORT = false\n"
        "TCSC_CONVERSION_SUPPORT = false\n"
        'DEFAULT_MEASUREMENTUNIT = "cm"\n'
        'LEFT_DOUBLE_QUOTATION = "«"\n'
        'RIGHT_DOUBLE_QUOTATION = "»"\n',
        encoding="utf-8",
    )
    (dst_l10n / "wps.cfg").write_text(
        "[L10N]\n"
        "PHONETIC_GUIDE_SUPPORT = false\n"
        "ENCOLOSE_CHARACTERS_SUPPORT = false\n"
        "COMBINE_CHARACTERS_SUPPORT = false\n"
        "INSERT_NUMBER_SUPPORT = true\n"
        "STYLE_LOCAL_TYPE = 1\n"
        "GENKO_SUPPORT = false\n"
        "AUTO_CIRCLE_NUMBER_SUPPORT = false\n",
        encoding="utf-8",
    )
    for name in ("et.cfg", "wpp.cfg"):
        src_l = args.base_mui / "l10n" / name
        dst_l = dst_l10n / name
        if src_l.is_file() and not dst_l.exists():
            shutil.copy2(src_l, dst_l)

    # 4. RTL Persian Normal.dotm (skip ar_SA builtin.wpt which embeds Arabic style names)
    src_dotm = args.rtl_template_mui / "templates/Normal.dotm"
    dst_dotm = out_mui / "templates/Normal.dotm"
    if src_dotm.is_file() and src_dotm.resolve() != dst_dotm.resolve():
        build_persian_normal_dotm(src_dotm, dst_dotm)
    old_wpt = out_mui / "templates/builtin.wpt"
    if old_wpt.exists():
        old_wpt.unlink()

    # 5. Compile all 16 .qm files from en_US + Persian glossary
    payload = json.loads(args.glossary.read_text(encoding="utf-8"))
    exact_map: dict[str, str] = payload.get("exact", {})
    context_map: dict[str, dict[str, str]] = payload.get("context", {})

    out_ts_dir = (ROOT / "src/mui-fa_IR/ts") if args.export_ts else None
    if out_ts_dir:
        out_ts_dir.mkdir(parents=True, exist_ok=True)

    grand_tr = 0
    grand_total = 0
    for qm_path in sorted(args.base_mui.glob("*.qm")):
        base_qm = qm_tool.read_qm(qm_path)
        new_qm, tr_count, total_count = qm_tool.apply_glossary_to_qm(
            base_qm, exact_map, context_map
        )
        grand_tr += tr_count
        grand_total += total_count

        target_qm = out_mui / qm_path.name
        qm_tool.write_qm(new_qm, target_qm)
        ok, info = qm_tool.verify_qm_file(target_qm)
        if not ok:
            print(f"ERROR verifying {target_qm}: {info}", file=sys.stderr)
            return 1

        if out_ts_dir:
            qm_tool.export_ts(
                new_qm, out_ts_dir / qm_path.with_suffix(".ts").name, language="fa_IR"
            )

        pct = (tr_count / total_count * 100.0) if total_count else 0.0
        print(f"{qm_path.name:18s}: {tr_count:5d}/{total_count:5d} ({pct:5.1f}%) Persian | {info}")

    pct_all = (grand_tr / grand_total * 100.0) if grand_total else 0.0
    print(f"TOTAL             : {grand_tr:5d}/{grand_total:5d} ({pct_all:5.1f}%) Persian")

    # 6. Optional WPS 12 addon .qm modules (Start Page / Main Page / PDF / AI / Cloud dialogs)
    if args.base_addons and args.base_addons.is_dir():
        out_addons = args.out_addons or (out_mui.parent / "addons")
        addon_tr = 0
        addon_total = 0
        addon_count = 0
        for addon_dir in sorted(args.base_addons.iterdir()):
            if not addon_dir.is_dir():
                continue
            en_dir = addon_dir / "mui/en_US"
            if not en_dir.is_dir():
                continue
            qm_files = sorted(en_dir.glob("*.qm"))
            if not qm_files:
                continue
            addon_count += 1
            dst_dir = out_addons / addon_dir.name / "mui/fa_IR"
            for qm_path in qm_files:
                base_qm = qm_tool.read_qm(qm_path)
                new_qm, tr_c, tot_c = qm_tool.apply_glossary_to_qm(base_qm, exact_map, context_map)
                # In klangmanager.qm, KLangManager::tr("locale") (en_US value "English") is the language's own display label in Switch Language!
                if addon_dir.name == "klangmanager" and qm_path.name == "klangmanager.qm":
                    locale_hash = qm_tool.elf_hash(b"localeKLangManager")
                    for msg in new_qm.messages:
                        if msg.original_hash == locale_hash or msg.translations == ["English"]:
                            msg.translations = ["فارسی (ایران)"]
                            tr_c += 1
                addon_tr += tr_c
                addon_total += tot_c
                target_qm = dst_dir / qm_path.name
                qm_tool.write_qm(new_qm, target_qm)
                ok, info = qm_tool.verify_qm_file(target_qm)
                if not ok:
                    print(f"ERROR verifying addon {target_qm}: {info}", file=sys.stderr)
                    return 1
            # Also compile zh_CN-only floating AI toolbar .qm modules (cfgsxa.qm / cfgsintranetv7.qm)
            if addon_dir.name == "kpubaigcbox":
                zh_dir = addon_dir / "mui/zh_CN"
                for extra_name in ("cfgsxa.qm", "cfgsintranetv7.qm"):
                    extra_qm = zh_dir / extra_name
                    if extra_qm.is_file():
                        base_qm = qm_tool.read_qm(extra_qm)
                        new_qm, tr_c, tot_c = qm_tool.apply_glossary_to_qm(base_qm, exact_map, context_map)
                        addon_tr += tr_c
                        addon_total += tot_c
                        target_qm = dst_dir / extra_name
                        qm_tool.write_qm(new_qm, target_qm)
                        ok, info = qm_tool.verify_qm_file(target_qm)
                        if not ok:
                            print(f"ERROR verifying addon {target_qm}: {info}", file=sys.stderr)
                            return 1
        pct_a = (addon_tr / addon_total * 100.0) if addon_total else 0.0
        print(f"ADDONS ({addon_count:2d} pkgs) : {addon_tr:5d}/{addon_total:5d} ({pct_a:5.1f}%) Persian -> {out_addons}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())

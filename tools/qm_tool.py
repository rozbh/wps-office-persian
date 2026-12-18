#!/usr/bin/env python3
"""Pure-Python Qt .qm / .ts translation toolkit for WPS Office 11 & 12 MUI packs.

No external Qt tools (lrelease / lconvert) are required.
Supports BOTH:
  - Uncompressed .qm files (WPS Office 11: 0x42 + 0x69 with source/context + 0x88)
  - Compressed .qm files (WPS Office 12: 0x42 + 0x69 + 0x2f Contexts + 0x88),
    preserving exact precomputed Qt hashes & 0x2f Contexts section byte-for-byte.

Commands:
  - extract:        .qm -> Qt Linguist .ts XML
  - compile:        .ts -> Qt binary .qm
  - apply-glossary: en_US/*.qm + Persian glossary JSON -> fa_IR/*.qm (+ optional .ts)
  - verify:         verify .qm binary integrity, sorted hashes, and UTF-16BE validity
  - stats:          report Persian translation coverage for a directory of .qm files
"""

from __future__ import annotations

import argparse
import json
import re
import struct
import sys
import xml.etree.ElementTree as ET
from dataclasses import dataclass, field
from pathlib import Path

QM_MAGIC = bytes.fromhex("3cb86418caef9c95cd211cbf60a1bddd")
TAG_CONTEXTS = 0x2F
TAG_HASHES = 0x42
TAG_MESSAGES = 0x69
TAG_NUMERUS_RULES = 0x88

MSG_END = 1
MSG_SOURCE_TEXT_16 = 2
MSG_TRANSLATION = 3
MSG_CONTEXT_16 = 4
MSG_HASH = 5
MSG_SOURCE_TEXT = 6
MSG_CONTEXT = 7
MSG_COMMENT = 8
MSG_OBSOLETE1 = 9

# Qt placeholder patterns like %1, %2, %s, %d, %n
PLACEHOLDER_RE = re.compile(r"%(?:[1-9]\d*|n|[sdifu]|l?[dx])")


def elf_hash(ba: bytes) -> int:
    """Qt's exact ELF hash used in .qm 0x42 hash tables."""
    h = 0
    for b in ba:
        h = (h << 4) + b
        g = h & 0xF0000000
        if g:
            h ^= g >> 24
        h &= ~g
    return h if h != 0 else 1


@dataclass
class QmMessage:
    context: bytes
    source: bytes
    comment: bytes
    translations: list[str | None] = field(default_factory=list)
    source_is_null: bool = False
    context_is_null: bool = False
    comment_is_null: bool = False
    has_source: bool = True
    has_context: bool = True
    has_comment: bool = True
    # Preserved precomputed hash from 0x42 (critical for WPS 12 compressed .qm files!)
    original_hash: int | None = None
    # Exact subtag order from original message for byte-exact round-tripping
    field_order: list[int] = field(default_factory=lambda: [MSG_COMMENT, MSG_SOURCE_TEXT, MSG_CONTEXT])

    @property
    def context_str(self) -> str:
        return self.context.decode("utf-8", errors="surrogateescape")

    @property
    def source_str(self) -> str:
        return self.source.decode("utf-8", errors="surrogateescape")

    @property
    def comment_str(self) -> str:
        return self.comment.decode("utf-8", errors="surrogateescape")

    @property
    def effective_english(self) -> str:
        """Return the displayed English text for an en_US message."""
        if self.translations and self.translations[0] not in (None, ""):
            return self.translations[0] or ""
        return self.source_str


@dataclass
class QmFile:
    messages: list[QmMessage]
    contexts_section: bytes | None = None
    numerus_rules: bytes = b"\x01\x01"
    section_order: list[int] = field(default_factory=lambda: [TAG_HASHES, TAG_MESSAGES, TAG_NUMERUS_RULES])


def read_qm(path: Path) -> QmFile:
    data = path.read_bytes()
    if len(data) < 16 or data[:16] != QM_MAGIC:
        raise ValueError(f"Invalid .qm magic header in {path}")

    pos = 16
    msg_section = b""
    contexts_section: bytes | None = None
    numerus_rules = b"\x01\x01"
    hashes: list[tuple[int, int]] = []
    section_order: list[int] = []

    while pos + 5 <= len(data):
        tag = data[pos]
        length = struct.unpack(">I", data[pos + 1 : pos + 5])[0]
        sec = data[pos + 5 : pos + 5 + length]
        pos += 5 + length
        section_order.append(tag)
        if tag == TAG_HASHES:
            for i in range(0, len(sec), 8):
                hashes.append(struct.unpack(">II", sec[i : i + 8]))
        elif tag == TAG_MESSAGES:
            msg_section = sec
        elif tag == TAG_CONTEXTS:
            contexts_section = sec
        elif tag == TAG_NUMERUS_RULES:
            numerus_rules = sec

    # Map message byte offset -> original hash(es) from 0x42
    offset_to_hash: dict[int, int] = {}
    for h, off in hashes:
        offset_to_hash[off] = h

    messages: list[QmMessage] = []
    p = 0
    sec_len = len(msg_section)
    while p < sec_len:
        msg_start = p
        translations: list[str | None] = []
        source = b""
        context = b""
        comment = b""
        source_is_null = False
        context_is_null = False
        comment_is_null = False
        has_source = False
        has_context = False
        has_comment = False
        field_order: list[int] = []

        while p < sec_len:
            t = msg_section[p]
            p += 1
            if t == MSG_END:
                break
            if t == MSG_HASH:
                p += 4
                continue
            if t in (
                MSG_TRANSLATION,
                MSG_SOURCE_TEXT,
                MSG_CONTEXT,
                MSG_COMMENT,
                MSG_SOURCE_TEXT_16,
                MSG_CONTEXT_16,
            ):
                l = struct.unpack(">I", msg_section[p : p + 4])[0]
                p += 4
                is_null = l == 0xFFFFFFFF
                raw = b"" if is_null else msg_section[p : p + l]
                if not is_null:
                    p += l

                if t == MSG_TRANSLATION:
                    translations.append(None if is_null else raw.decode("utf-16-be"))
                elif t == MSG_SOURCE_TEXT:
                    source = raw
                    source_is_null = is_null
                    has_source = True
                    field_order.append(MSG_SOURCE_TEXT)
                elif t == MSG_SOURCE_TEXT_16:
                    source = raw.decode("utf-16-be").encode("utf-8")
                    source_is_null = is_null
                    has_source = True
                    field_order.append(MSG_SOURCE_TEXT)
                elif t == MSG_CONTEXT:
                    context = raw
                    context_is_null = is_null
                    has_context = True
                    field_order.append(MSG_CONTEXT)
                elif t == MSG_CONTEXT_16:
                    context = raw.decode("utf-16-be").encode("utf-8")
                    context_is_null = is_null
                    has_context = True
                    field_order.append(MSG_CONTEXT)
                elif t == MSG_COMMENT:
                    comment = raw
                    comment_is_null = is_null
                    has_comment = True
                    field_order.append(MSG_COMMENT)
            else:
                raise ValueError(f"Unsupported .qm message subtag {t} in {path} at offset {p - 1}")

        messages.append(
            QmMessage(
                context=context,
                source=source,
                comment=comment,
                translations=translations if translations else [None],
                source_is_null=source_is_null,
                context_is_null=context_is_null,
                comment_is_null=comment_is_null,
                has_source=has_source,
                has_context=has_context,
                has_comment=has_comment,
                original_hash=offset_to_hash.get(msg_start),
                field_order=field_order,
            )
        )

    return QmFile(
        messages=messages,
        contexts_section=contexts_section,
        numerus_rules=numerus_rules,
        section_order=section_order or [TAG_HASHES, TAG_MESSAGES, TAG_NUMERUS_RULES],
    )


def _pack_bytes_field(tag: int, raw: bytes, is_null: bool = False) -> bytes:
    if is_null:
        return struct.pack(">BI", tag, 0xFFFFFFFF)
    return struct.pack(">BI", tag, len(raw)) + raw


def write_qm(qm: QmFile, path: Path) -> None:
    msg_buf = bytearray()
    hash_entries: list[tuple[int, int]] = []

    for msg in qm.messages:
        offset = len(msg_buf)
        if msg.original_hash is not None:
            h = msg.original_hash
        else:
            h = elf_hash(msg.source + msg.comment)
        hash_entries.append((h, offset))

        trs = msg.translations if msg.translations else [None]
        for tr in trs:
            if tr is None:
                msg_buf.extend(struct.pack(">BI", MSG_TRANSLATION, 0xFFFFFFFF))
            else:
                enc = tr.encode("utf-16-be")
                msg_buf.extend(struct.pack(">BI", MSG_TRANSLATION, len(enc)))
                msg_buf.extend(enc)

        for ftag in msg.field_order:
            if ftag == MSG_COMMENT and msg.has_comment:
                msg_buf.extend(_pack_bytes_field(MSG_COMMENT, msg.comment, msg.comment_is_null))
            elif ftag == MSG_SOURCE_TEXT and msg.has_source:
                msg_buf.extend(_pack_bytes_field(MSG_SOURCE_TEXT, msg.source, msg.source_is_null))
            elif ftag == MSG_CONTEXT and msg.has_context:
                msg_buf.extend(_pack_bytes_field(MSG_CONTEXT, msg.context, msg.context_is_null))
        msg_buf.append(MSG_END)

    hash_entries.sort(key=lambda pair: (pair[0], pair[1]))
    hash_buf = bytearray()
    for h, off in hash_entries:
        hash_buf.extend(struct.pack(">II", h, off))

    sections: dict[int, bytes] = {
        TAG_HASHES: bytes(hash_buf),
        TAG_MESSAGES: bytes(msg_buf),
    }
    if qm.contexts_section is not None:
        sections[TAG_CONTEXTS] = qm.contexts_section
    if qm.numerus_rules:
        sections[TAG_NUMERUS_RULES] = qm.numerus_rules

    out = bytearray(QM_MAGIC)
    written: set[int] = set()
    for stag in qm.section_order:
        if stag in sections and stag not in written:
            sec = sections[stag]
            out.extend(struct.pack(">BI", stag, len(sec)))
            out.extend(sec)
            written.add(stag)
    for stag, sec in sections.items():
        if stag not in written:
            out.extend(struct.pack(">BI", stag, len(sec)))
            out.extend(sec)

    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(bytes(out))


def _xml_safe(text: str) -> str:
    """Strip XML 1.0 illegal control characters while preserving tab/LF/CR."""
    return "".join(
        ch
        for ch in text
        if ch in ("\t", "\n", "\r")
        or (0x20 <= ord(ch) <= 0xD7FF)
        or (0xE000 <= ord(ch) <= 0xFFFD)
        or (0x10000 <= ord(ch) <= 0x10FFFF)
    )


def export_ts(qm: QmFile, ts_path: Path, language: str = "fa_IR") -> None:
    root = ET.Element("TS", version="2.1", language=language)
    by_context: dict[str, list[QmMessage]] = {}
    for msg in qm.messages:
        ctx_key = msg.context_str if msg.has_context else "__compressed__"
        by_context.setdefault(ctx_key, []).append(msg)

    for ctx_name, msgs in by_context.items():
        ctx_el = ET.SubElement(root, "context")
        name_el = ET.SubElement(ctx_el, "name")
        name_el.text = _xml_safe(ctx_name)

        for msg in msgs:
            is_plural = len(msg.translations) > 1
            msg_el = ET.SubElement(ctx_el, "message")
            if is_plural:
                msg_el.set("numerus", "yes")
            if msg.original_hash is not None and not msg.has_source:
                msg_el.set("id", f"0x{msg.original_hash:08x}")

            src_el = ET.SubElement(msg_el, "source")
            src_el.text = _xml_safe(msg.source_str if msg.has_source else msg.effective_english)

            if msg.comment:
                cmt_el = ET.SubElement(msg_el, "comment")
                cmt_el.text = _xml_safe(msg.comment_str)

            tr_el = ET.SubElement(msg_el, "translation")
            if is_plural:
                all_null = all(t is None for t in msg.translations)
                if all_null:
                    tr_el.set("type", "unfinished")
                for t in msg.translations:
                    num_el = ET.SubElement(tr_el, "numerusform")
                    num_el.text = _xml_safe(t or "")
            else:
                t0 = msg.translations[0] if msg.translations else None
                if t0 is None:
                    tr_el.set("type", "unfinished")
                else:
                    tr_el.text = _xml_safe(t0)

    ET.indent(root, space="  ")
    ts_path.parent.mkdir(parents=True, exist_ok=True)
    xml_bytes = (
        b'<?xml version="1.0" encoding="utf-8"?>\n<!DOCTYPE TS>\n'
        + ET.tostring(root, encoding="utf-8")
        + b"\n"
    )
    ts_path.write_bytes(xml_bytes)


def import_ts(ts_path: Path, numerus_rules: bytes = b"\x01\x01") -> QmFile:
    tree = ET.parse(ts_path)
    root = tree.getroot()
    messages: list[QmMessage] = []

    for ctx_el in root.findall("context"):
        ctx_text = (ctx_el.findtext("name") or "").encode("utf-8")
        for msg_el in ctx_el.findall("message"):
            src_text = (msg_el.findtext("source") or "").encode("utf-8")
            cmt_el = msg_el.find("comment")
            cmt_text = (cmt_el.text or "").encode("utf-8") if cmt_el is not None else b""
            tr_el = msg_el.find("translation")

            translations: list[str | None] = []
            if tr_el is None:
                translations = [None]
            elif msg_el.get("numerus") == "yes":
                if tr_el.get("type") == "unfinished" and not any(
                    (n.text or "") for n in tr_el.findall("numerusform")
                ):
                    translations = [None for _ in tr_el.findall("numerusform")] or [None]
                else:
                    translations = [n.text or "" for n in tr_el.findall("numerusform")]
            else:
                tr_type = tr_el.get("type")
                if tr_type == "unfinished" and not (tr_el.text or ""):
                    translations = [None]
                else:
                    translations = [tr_el.text or ""]

            msg_id = msg_el.get("id")
            orig_hash = int(msg_id, 16) if msg_id and msg_id.startswith("0x") else None
            compressed = orig_hash is not None and ctx_text == b"__compressed__"

            messages.append(
                QmMessage(
                    context=b"" if compressed else ctx_text,
                    source=b"" if compressed else src_text,
                    comment=b"" if compressed else cmt_text,
                    translations=translations,
                    has_source=not compressed,
                    has_context=not compressed,
                    has_comment=not compressed,
                    original_hash=orig_hash,
                    field_order=[] if compressed else [MSG_COMMENT, MSG_SOURCE_TEXT, MSG_CONTEXT],
                )
            )

    return QmFile(messages=messages, numerus_rules=numerus_rules)


def _placeholders(text: str) -> list[str]:
    return sorted(PLACEHOLDER_RE.findall(text))


def _normalize_lookup(text: str) -> tuple[str, str, str]:
    """Strip whitespace, normalize Qt accelerators (&/&&), collapse ribbon newlines, and capture suffix."""
    stripped = text.strip()
    suffix = ""
    # Strip trailing Qt/Windows mnemonic like "(&S)", "(S)", "(&N)" before checking punctuation
    m_mnem = re.search(r"\s*\(&?[A-Za-z]\)$", stripped)
    if m_mnem:
        stripped = stripped[: m_mnem.start()].rstrip()
    for end in ("...", "…", ":", "："):
        if stripped.endswith(end):
            stripped = stripped[: -len(end)].rstrip()
            suffix = end
            break
    # Remove single Qt accelerator '&' before non-space chars and unescape literal '&&' -> '&'
    cleaned = re.sub(r"(?<!&)&(?!&|\s)", "", stripped).replace("&&", "&")
    # Collapse internal newlines/multiple spaces used in two-line ribbon buttons (e.g. "Find and \nReplace")
    cleaned = " ".join(cleaned.split())
    return cleaned, suffix, text


def _apply_suffix(translated: str, suffix: str) -> str:
    if not suffix:
        return translated
    if suffix in ("...", "…"):
        return translated + "..."
    if suffix in (":", "："):
        return translated + ":"
    return translated


def apply_glossary_to_qm(
    qm: QmFile,
    exact_map: dict[str, str],
    context_map: dict[str, dict[str, str]],
) -> tuple[QmFile, int, int]:
    """Apply verified Persian translations while preserving English fallback & WPS 12 hashes."""
    translated_count = 0
    total_count = len(qm.messages)
    new_messages: list[QmMessage] = []

    for msg in qm.messages:
        if len(msg.translations) > 1:
            new_messages.append(msg)
            continue

        ctx = msg.context_str if msg.has_context else ""
        eng = msg.effective_english
        new_tr: str | None = msg.translations[0] if msg.translations else None
        matched = False

        # 1. Context-specific exact override
        if ctx and ctx in context_map and eng in context_map[ctx]:
            candidate = context_map[ctx][eng]
            if _placeholders(eng) == _placeholders(candidate):
                new_tr = candidate
                matched = True

        # 2. Exact English text match
        if not matched and eng in exact_map:
            candidate = exact_map[eng]
            if _placeholders(eng) == _placeholders(candidate):
                new_tr = candidate
                matched = True

        # 3. Accelerator/suffix normalized match (e.g. "&File" -> "File", "Save As..." -> "Save As")
        if not matched and len(eng) >= 2:
            cleaned, suffix, _ = _normalize_lookup(eng)
            if cleaned in exact_map and cleaned != eng:
                candidate = _apply_suffix(exact_map[cleaned], suffix)
                if _placeholders(eng) == _placeholders(candidate):
                    new_tr = candidate
                    matched = True

        if matched:
            translated_count += 1

        new_messages.append(
            QmMessage(
                context=msg.context,
                source=msg.source,
                comment=msg.comment,
                translations=[new_tr],
                source_is_null=msg.source_is_null,
                context_is_null=msg.context_is_null,
                comment_is_null=msg.comment_is_null,
                has_source=msg.has_source,
                has_context=msg.has_context,
                has_comment=msg.has_comment,
                original_hash=msg.original_hash,
                field_order=list(msg.field_order),
            )
        )

    return (
        QmFile(
            messages=new_messages,
            contexts_section=qm.contexts_section,
            numerus_rules=qm.numerus_rules,
            section_order=list(qm.section_order),
        ),
        translated_count,
        total_count,
    )


def verify_qm_file(path: Path) -> tuple[bool, str]:
    data = path.read_bytes()
    if len(data) < 16 or data[:16] != QM_MAGIC:
        return False, "Invalid QM magic header"

    pos = 16
    hashes: list[tuple[int, int]] = []
    msgs = b""
    has_contexts = False
    while pos + 5 <= len(data):
        tag = data[pos]
        length = struct.unpack(">I", data[pos + 1 : pos + 5])[0]
        if pos + 5 + length > len(data):
            return False, f"Truncated section {hex(tag)}"
        sec = data[pos + 5 : pos + 5 + length]
        pos += 5 + length
        if tag == TAG_HASHES:
            if length % 8 != 0:
                return False, "Hash table length not multiple of 8"
            for i in range(0, length, 8):
                hashes.append(struct.unpack(">II", sec[i : i + 8]))
        elif tag == TAG_MESSAGES:
            msgs = sec
        elif tag == TAG_CONTEXTS:
            has_contexts = True

    if pos != len(data):
        return False, f"Trailing bytes: {len(data) - pos}"

    prev_h = -1
    for h, off in hashes:
        if h < prev_h:
            return False, "Hash table is not sorted ascending"
        prev_h = h
        if off >= len(msgs):
            return False, f"Offset {off} out of bounds ({len(msgs)})"
        p = off
        src = b""
        cmt = b""
        saw_source = False
        while p < len(msgs):
            t = msgs[p]
            p += 1
            if t == MSG_END:
                break
            if t == MSG_HASH:
                p += 4
                continue
            l = struct.unpack(">I", msgs[p : p + 4])[0]
            p += 4
            raw = b"" if l == 0xFFFFFFFF else msgs[p : p + l]
            if l != 0xFFFFFFFF:
                p += l
            if t == MSG_TRANSLATION and l != 0xFFFFFFFF:
                raw.decode("utf-16-be")
            elif t == MSG_SOURCE_TEXT:
                src = raw
                saw_source = True
            elif t == MSG_COMMENT:
                cmt = raw
        if saw_source and not has_contexts and elf_hash(src + cmt) != h:
            return False, f"Hash mismatch at offset {off}"

    qm = read_qm(path)
    if len(qm.messages) != len(hashes):
        return False, f"Message count {len(qm.messages)} != hash count {len(hashes)}"
    fmt = "WPS12-compressed" if has_contexts else "WPS11"
    return True, f"OK ({len(qm.messages)} msgs, {fmt})"


def cmd_extract(args: argparse.Namespace) -> int:
    src = Path(args.input)
    out = Path(args.output)
    if src.is_file():
        qm = read_qm(src)
        export_ts(qm, out, language=args.language)
        print(f"Extracted {len(qm.messages)} messages: {src} -> {out}")
        return 0
    out.mkdir(parents=True, exist_ok=True)
    for qm_path in sorted(src.glob("*.qm")):
        qm = read_qm(qm_path)
        ts_path = out / qm_path.with_suffix(".ts").name
        export_ts(qm, ts_path, language=args.language)
        print(f"Extracted {len(qm.messages):6d} messages: {qm_path.name} -> {ts_path.name}")
    return 0


def cmd_compile(args: argparse.Namespace) -> int:
    src = Path(args.input)
    out = Path(args.output)
    if src.is_file():
        qm = import_ts(src)
        write_qm(qm, out)
        ok, info = verify_qm_file(out)
        print(f"Compiled {src} -> {out} [{info}]")
        return 0 if ok else 1
    out.mkdir(parents=True, exist_ok=True)
    for ts_path in sorted(src.glob("*.ts")):
        qm = import_ts(ts_path)
        qm_path = out / ts_path.with_suffix(".qm").name
        write_qm(qm, qm_path)
        ok, info = verify_qm_file(qm_path)
        print(f"Compiled {ts_path.name:18s} -> {qm_path.name:18s} [{info}]")
        if not ok:
            return 1
    return 0


def cmd_apply_glossary(args: argparse.Namespace) -> int:
    base_dir = Path(args.base_mui)
    glossary_path = Path(args.glossary)
    out_qm_dir = Path(args.out_qm)
    out_ts_dir = Path(args.out_ts) if args.out_ts else None

    payload = json.loads(glossary_path.read_text(encoding="utf-8"))
    exact_map: dict[str, str] = payload.get("exact", {})
    context_map: dict[str, dict[str, str]] = payload.get("context", {})

    out_qm_dir.mkdir(parents=True, exist_ok=True)
    if out_ts_dir:
        out_ts_dir.mkdir(parents=True, exist_ok=True)

    grand_tr = 0
    grand_total = 0
    for qm_path in sorted(base_dir.glob("*.qm")):
        base_qm = read_qm(qm_path)
        new_qm, tr_count, total_count = apply_glossary_to_qm(base_qm, exact_map, context_map)
        grand_tr += tr_count
        grand_total += total_count

        target_qm = out_qm_dir / qm_path.name
        write_qm(new_qm, target_qm)
        ok, info = verify_qm_file(target_qm)
        if not ok:
            print(f"ERROR verifying {target_qm}: {info}", file=sys.stderr)
            return 1

        if out_ts_dir:
            export_ts(new_qm, out_ts_dir / qm_path.with_suffix(".ts").name, language=args.language)

        pct = (tr_count / total_count * 100.0) if total_count else 0.0
        print(f"{qm_path.name:24s}: {tr_count:5d}/{total_count:5d} ({pct:5.1f}%) Persian | {info}")

    pct_all = (grand_tr / grand_total * 100.0) if grand_total else 0.0
    print(f"TOTAL                   : {grand_tr:5d}/{grand_total:5d} ({pct_all:5.1f}%) Persian")
    return 0


def cmd_verify(args: argparse.Namespace) -> int:
    target = Path(args.target)
    files = [target] if target.is_file() else sorted(target.glob("*.qm"))
    all_ok = True
    for f in files:
        ok, info = verify_qm_file(f)
        status = "PASS" if ok else "FAIL"
        print(f"[{status}] {f.name:24s} {info}")
        if not ok:
            all_ok = False
    return 0 if all_ok else 1


def cmd_stats(args: argparse.Namespace) -> int:
    target = Path(args.target)
    files = [target] if target.is_file() else sorted(target.glob("*.qm"))
    persian_re = re.compile(r"[\u0600-\u06FF]")
    grand_fa = 0
    grand_total = 0
    for f in files:
        qm = read_qm(f)
        fa_count = sum(
            1
            for m in qm.messages
            if any(t and persian_re.search(t) for t in m.translations)
        )
        grand_fa += fa_count
        grand_total += len(qm.messages)
        pct = (fa_count / len(qm.messages) * 100.0) if qm.messages else 0.0
        print(f"{f.name:24s}: {fa_count:5d}/{len(qm.messages):5d} ({pct:5.1f}%) Persian")
    pct_all = (grand_fa / grand_total * 100.0) if grand_total else 0.0
    print(f"TOTAL                   : {grand_fa:5d}/{grand_total:5d} ({pct_all:5.1f}%) Persian")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_ext = sub.add_parser("extract", help="Extract .qm file(s) to Qt Linguist .ts XML")
    p_ext.add_argument("input", help="Input .qm file or directory")
    p_ext.add_argument("output", help="Output .ts file or directory")
    p_ext.add_argument("--language", default="fa_IR", help="Target TS language code")
    p_ext.set_defaults(func=cmd_extract)

    p_cmp = sub.add_parser("compile", help="Compile Qt .ts XML file(s) to .qm")
    p_cmp.add_argument("input", help="Input .ts file or directory")
    p_cmp.add_argument("output", help="Output .qm file or directory")
    p_cmp.set_defaults(func=cmd_compile)

    p_app = sub.add_parser("apply-glossary", help="Apply Persian glossary JSON to base en_US .qm directory")
    p_app.add_argument("--base-mui", required=True, help="Directory with base en_US *.qm files")
    p_app.add_argument("--glossary", required=True, help="Path to Persian glossary JSON")
    p_app.add_argument("--out-qm", required=True, help="Output directory for compiled *.qm files")
    p_app.add_argument("--out-ts", default=None, help="Optional output directory for Qt Linguist *.ts files")
    p_app.add_argument("--language", default="fa_IR", help="Target TS language code")
    p_app.set_defaults(func=cmd_apply_glossary)

    p_ver = sub.add_parser("verify", help="Verify .qm binary integrity")
    p_ver.add_argument("target", help="Target .qm file or directory")
    p_ver.set_defaults(func=cmd_verify)

    p_st = sub.add_parser("stats", help="Show Persian translation coverage stats")
    p_st.add_argument("target", help="Target .qm file or directory")
    p_st.set_defaults(func=cmd_stats)

    args = parser.parse_args()
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())

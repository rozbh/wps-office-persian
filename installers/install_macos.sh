#!/usr/bin/env bash
# macOS installer for WPS Office Persian (fa_IR) Spellcheck & MUI
# Supports: /Applications/wpsoffice.app, ~/Applications/wpsoffice.app, and App Store container paths.
#
# Works in 3 ways:
#   1. One-line remote install (no git clone needed, downloads ~1.7 MB pack + SHA-256 verify):
#        curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash
#   2. From an extracted wps-persian-full-pack.zip / .tar.xz folder:
#        ./install_macos.sh
#   3. From a cloned git repository:
#        ./installers/install_macos.sh

set -euo pipefail
umask 022

RAW_BASE="${WPS_PERSIAN_BASE_URL:-https://raw.githubusercontent.com/rozbh/wps-office-persian/main/Build/Persian}"
PACK_NAME="wps-persian-full-pack.zip"

SOURCE_PATH="${BASH_SOURCE[0]:-}"
SCRIPT_DIR=""
REPO_ROOT=""
if [[ -n "${SOURCE_PATH}" && -f "${SOURCE_PATH}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${SOURCE_PATH}")" && pwd)"
    REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
fi

MODE="full"
UNINSTALL=0
TMP_WORK=""

cleanup() {
    if [[ -n "${TMP_WORK}" && -d "${TMP_WORK}" ]]; then
        rm -rf "${TMP_WORK:?}"
    fi
}
trap cleanup EXIT

usage() {
    cat <<'EOF'
Usage: install_macos.sh [OPTIONS]

One-line remote install:
  curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash

Options:
  --dict-only   Install only the Persian (fa_IR) spellcheck dictionary
  --full        Install Persian spellcheck + Persian MUI (default)
  --uninstall   Remove installed Persian fa_IR files
  -h, --help    Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dict-only) MODE="dict-only"; shift ;;
        --full) MODE="full"; shift ;;
        --uninstall) UNINSTALL=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
    esac
done

download_file() {
    local url="$1"
    local dst="$2"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "${url}" -o "${dst}"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "${dst}" "${url}"
    else
        echo "Error: curl or wget is required for remote installation." >&2
        exit 1
    fi
}

run_root() {
    if [[ "${EUID}" -eq 0 ]]; then
        "$@"
    elif [[ -r /dev/tty ]]; then
        sudo "$@" </dev/tty
    else
        sudo "$@"
    fi
}

resolve_payload_paths() {
    # Mode 1: Cloned repo
    if [[ -n "${REPO_ROOT}" && -f "${REPO_ROOT}/Build/DICTS/dicts/fa_IR/main.aff" ]]; then
        DICT_SRC="${REPO_ROOT}/Build/DICTS/dicts/fa_IR"
        MUI_SRC="${REPO_ROOT}/Build/MUI/mui-wps12/fa_IR"
        [[ -d "${MUI_SRC}" ]] || MUI_SRC="${REPO_ROOT}/Build/MUI/mui/fa_IR"
        ADDONS_SRC="${REPO_ROOT}/Build/MUI/mui-wps12/addons"
        LANG_LIST_V11="${REPO_ROOT}/Fix-language-selector/lang_list_community.json"
        LANG_LIST_V12="${REPO_ROOT}/Fix-language-selector/lang_list_wps12.json"
        LANG_SETTING_V12="${REPO_ROOT}/Fix-language-selector/lang_setting_wps12.json"
        return 0
    fi

    # Mode 2: Extracted standalone wps-persian-full-pack
    local base=""
    if [[ -n "${SCRIPT_DIR}" && -f "${SCRIPT_DIR}/dicts/fa_IR/main.aff" ]]; then
        base="${SCRIPT_DIR}"
    elif [[ -n "${REPO_ROOT}" && -f "${REPO_ROOT}/dicts/fa_IR/main.aff" ]]; then
        base="${REPO_ROOT}"
    fi
    if [[ -n "${base}" ]]; then
        DICT_SRC="${base}/dicts/fa_IR"
        MUI_SRC="${base}/mui-wps12/fa_IR"
        [[ -d "${MUI_SRC}" ]] || MUI_SRC="${base}/mui/fa_IR"
        ADDONS_SRC="${base}/mui-wps12/addons"
        LANG_LIST_V11="${base}/lang_list/lang_list_community.json"
        LANG_LIST_V12="${base}/lang_list/lang_list.json"
        LANG_SETTING_V12="${base}/lang_list/lang_setting.json"
        return 0
    fi

    # Mode 3: One-line remote install (curl | bash)
    TMP_WORK="$(mktemp -d)"
    echo "Downloading Persian WPS pack (${PACK_NAME})..."
    download_file "${RAW_BASE}/${PACK_NAME}" "${TMP_WORK}/${PACK_NAME}"
    download_file "${RAW_BASE}/SHA256SUMS.txt" "${TMP_WORK}/SHA256SUMS.txt"

    local expected actual=""
    expected="$(awk -v f="${PACK_NAME}" '$2 == f {print tolower($1)}' "${TMP_WORK}/SHA256SUMS.txt")"
    if [[ -z "${expected}" ]]; then
        echo "Error: Could not find expected SHA-256 for ${PACK_NAME} in SHA256SUMS.txt!" >&2
        exit 1
    fi
    if command -v shasum >/dev/null 2>&1; then
        actual="$(shasum -a 256 "${TMP_WORK}/${PACK_NAME}" | awk '{print tolower($1)}')"
    elif command -v sha256sum >/dev/null 2>&1; then
        actual="$(sha256sum "${TMP_WORK}/${PACK_NAME}" | awk '{print tolower($1)}')"
    else
        echo "Error: shasum or sha256sum is required to verify download integrity." >&2
        exit 1
    fi
    if [[ "${expected}" != "${actual}" ]]; then
        echo "Error: SHA-256 verification failed for ${PACK_NAME}!" >&2
        exit 1
    fi
    echo "  [+] SHA-256 verified (${actual:0:12}...)"

    mkdir -p "${TMP_WORK}/pack"
    unzip -q "${TMP_WORK}/${PACK_NAME}" -d "${TMP_WORK}/pack"
    DICT_SRC="${TMP_WORK}/pack/dicts/fa_IR"
    MUI_SRC="${TMP_WORK}/pack/mui-wps12/fa_IR"
    [[ -d "${MUI_SRC}" ]] || MUI_SRC="${TMP_WORK}/pack/mui/fa_IR"
    ADDONS_SRC="${TMP_WORK}/pack/mui-wps12/addons"
    LANG_LIST_V11="${TMP_WORK}/pack/lang_list/lang_list_community.json"
    LANG_LIST_V12="${TMP_WORK}/pack/lang_list/lang_list.json"
    LANG_SETTING_V12="${TMP_WORK}/pack/lang_list/lang_setting.json"
}

APP_CANDIDATES=(
    "/Applications/wpsoffice.app/Contents/Resources/office6"
    "/Applications/WPS Office.app/Contents/Resources/office6"
    "${HOME}/Applications/wpsoffice.app/Contents/Resources/office6"
    "${HOME}/Applications/WPS Office.app/Contents/Resources/office6"
)

USER_CANDIDATES=(
    "${HOME}/Library/Containers/com.kingsoft.wpsoffice.mac/Data/Library/Application Support/Kingsoft/office6"
    "${HOME}/Library/Application Support/Kingsoft/office6"
)

replace_file_atomic() {
    local src="$1" dst="$2" need_sudo="$3"
    local cmd_prefix=()
    if [[ "${need_sudo}" -eq 1 ]]; then
        cmd_prefix=(run_root)
    fi
    "${cmd_prefix[@]}" cp "${src}" "${dst}.fa_IR.tmp"
    "${cmd_prefix[@]}" chmod 0644 "${dst}.fa_IR.tmp"
    "${cmd_prefix[@]}" mv -f "${dst}.fa_IR.tmp" "${dst}"
}

install_into() {
    local base="$1"
    local need_sudo="$2"
    local cmd_prefix=()
    if [[ "${need_sudo}" -eq 1 ]]; then
        cmd_prefix=(run_root)
    fi

    "${cmd_prefix[@]}" mkdir -p "${base}/dicts/spellcheck" "${base}/dicts"
    "${cmd_prefix[@]}" rm -rf "${base:?}/dicts/spellcheck/fa_IR" "${base:?}/dicts/fa_IR"
    "${cmd_prefix[@]}" cp -R "${DICT_SRC}" "${base}/dicts/spellcheck/fa_IR"
    "${cmd_prefix[@]}" cp -R "${DICT_SRC}" "${base}/dicts/fa_IR"
    echo "  [+] Installed Persian spellcheck -> ${base}/dicts/spellcheck/fa_IR"

    if [[ "${MODE}" == "full" ]]; then
        "${cmd_prefix[@]}" mkdir -p "${base}/mui"
        "${cmd_prefix[@]}" rm -rf "${base:?}/mui/fa_IR"
        "${cmd_prefix[@]}" cp -R "${MUI_SRC}" "${base}/mui/fa_IR"
        echo "  [+] Installed Persian MUI        -> ${base}/mui/fa_IR"
        if [[ -d "${ADDONS_SRC:-}" && -d "${base}/addons" ]]; then
            for addon_dir in "${ADDONS_SRC}"/*; do
                local name
                name="$(basename "${addon_dir}")"
                if [[ -d "${base}/addons/${name}/mui" && -d "${addon_dir}/mui/fa_IR" ]]; then
                    "${cmd_prefix[@]}" rm -rf "${base:?}/addons/${name}/mui/fa_IR"
                    "${cmd_prefix[@]}" cp -R "${addon_dir}/mui/fa_IR" "${base}/addons/${name}/mui/fa_IR"
                fi
            done
        fi
        local ll_dir="${base}/mui/lang_list"
        if [[ -f "${ll_dir}/lang_list.json" && -f "${LANG_LIST_V12:-}" ]]; then
            if [[ ! -f "${ll_dir}/lang_list.json.backup.fa_IR" ]]; then
                "${cmd_prefix[@]}" cp "${ll_dir}/lang_list.json" "${ll_dir}/lang_list.json.backup.fa_IR"
            fi
            if command -v python3 >/dev/null 2>&1; then
                local tmp_ll
                tmp_ll="$(mktemp)"
                python3 - "${ll_dir}/lang_list.json" "${LANG_LIST_V12}" "${tmp_ll}" <<'PY'
import json, sys
from pathlib import Path

dst_p, src_p, out_p = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
fa_entry = {"locale": "fa_IR", "display_name": "فارسی (ایران)", "plugin_name": ""}
try:
    cur = json.loads(dst_p.read_text(encoding="utf-8"))
    if isinstance(cur, list):
        filtered = [x for x in cur if not (isinstance(x, dict) and x.get("locale") == "fa_IR")]
        idx = next((i + 1 for i, x in enumerate(filtered) if isinstance(x, dict) and x.get("locale") == "en_US"), 0)
        filtered.insert(idx, fa_entry)
        out_p.write_text(json.dumps(filtered, ensure_ascii=False, indent=4) + "\n", encoding="utf-8")
    else:
        out_p.write_bytes(src_p.read_bytes())
except Exception:
    out_p.write_bytes(src_p.read_bytes())
PY
                chmod 0644 "${tmp_ll}"
                replace_file_atomic "${tmp_ll}" "${ll_dir}/lang_list.json" "${need_sudo}"
                rm -f "${tmp_ll}"
            else
                replace_file_atomic "${LANG_LIST_V12}" "${ll_dir}/lang_list.json" "${need_sudo}"
            fi
            echo "  [+] Updated language selector    -> ${ll_dir}/lang_list.json"
        fi
        if [[ -d "${ll_dir}" ]] && [[ -f "${ll_dir}/lang_list.json" || -f "${base}/mui/en_US/kdesign.qm" ]]; then
            local ls_file="${ll_dir}/lang_setting.json"
            local ls_marker="${ll_dir}/lang_setting.json.created_by_fa_IR"
            local ls_bak="${ll_dir}/lang_setting.json.backup.fa_IR"
            if [[ -f "${ls_file}" && ! -f "${ls_marker}" && ! -f "${ls_bak}" ]]; then
                "${cmd_prefix[@]}" cp "${ls_file}" "${ls_bak}"
            elif [[ ! -f "${ls_file}" && ! -f "${ls_bak}" ]]; then
                "${cmd_prefix[@]}" touch "${ls_marker}"
                "${cmd_prefix[@]}" chmod 0644 "${ls_marker}"
            fi
            if command -v python3 >/dev/null 2>&1; then
                local tmp_ls
                tmp_ls="$(mktemp)"
                python3 - "${ls_file}" "${ll_dir}/lang_list.json" "${LANG_SETTING_V12:-}" "${tmp_ls}" <<'PY'
import json, sys
from pathlib import Path

ls_p, ll_p, ref_p, out_p = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3]) if sys.argv[3] else None, Path(sys.argv[4])
fa_item = {"lang": "fa_IR", "name_current_lang": "فارسی (ایران)", "plugin_name": "", "type": "", "online": False}
items = None

if ls_p.is_file():
    try:
        cur = json.loads(ls_p.read_text(encoding="utf-8"))
        if isinstance(cur, dict) and isinstance(cur.get("list"), list):
            items = cur["list"]
    except Exception:
        items = None

if items is None and ll_p.is_file():
    try:
        ll = json.loads(ll_p.read_text(encoding="utf-8"))
        if isinstance(ll, list):
            items = []
            for x in ll:
                if isinstance(x, dict) and x.get("locale"):
                    plug = "" if x["locale"] == "fa_IR" else (x.get("plugin_name") or "")
                    items.append({
                        "lang": x["locale"],
                        "name_current_lang": x.get("display_name") or x["locale"],
                        "plugin_name": plug,
                        "type": "",
                        "online": bool(plug),
                    })
    except Exception:
        items = None

if items is not None:
    filtered = [x for x in items if not (isinstance(x, dict) and x.get("lang") == "fa_IR")]
    idx = next((i + 1 for i, x in enumerate(filtered) if isinstance(x, dict) and x.get("lang") == "en_US"), 0)
    filtered.insert(idx, fa_item)
    out_p.write_text(json.dumps({"list": filtered}, ensure_ascii=False, indent=4) + "\n", encoding="utf-8")
elif ref_p and ref_p.is_file():
    out_p.write_bytes(ref_p.read_bytes())
else:
    out_p.write_text(json.dumps({
        "list": [
            {"lang": "en_US", "name_current_lang": "English", "plugin_name": "", "type": "", "online": False},
            fa_item,
        ]
    }, ensure_ascii=False, indent=4) + "\n", encoding="utf-8")
PY
                chmod 0644 "${tmp_ls}"
                replace_file_atomic "${tmp_ls}" "${ls_file}" "${need_sudo}"
                rm -f "${tmp_ls}"
            elif [[ -f "${LANG_SETTING_V12:-}" ]]; then
                replace_file_atomic "${LANG_SETTING_V12}" "${ls_file}" "${need_sudo}"
            fi
            echo "  [+] Enabled Settings language    -> ${ls_file}"
        fi
        if [[ -f "${ll_dir}/lang_list_community.json" && -f "${LANG_LIST_V11:-}" ]]; then
            if [[ ! -f "${ll_dir}/lang_list_community.json.backup.fa_IR" ]]; then
                "${cmd_prefix[@]}" cp "${ll_dir}/lang_list_community.json" "${ll_dir}/lang_list_community.json.backup.fa_IR"
            fi
            replace_file_atomic "${LANG_LIST_V11}" "${ll_dir}/lang_list_community.json" "${need_sudo}"
            echo "  [+] Updated language selector    -> ${ll_dir}/lang_list_community.json"
        fi
    fi
}

uninstall_from() {
    local base="$1"
    local need_sudo="$2"
    local cmd_prefix=()
    if [[ "${need_sudo}" -eq 1 ]]; then
        cmd_prefix=(run_root)
    fi
    for sub in "dicts/spellcheck/fa_IR" "dicts/fa_IR" "mui/fa_IR" "templates/wps/fa_IR"; do
        if [[ -d "${base}/${sub}" ]]; then
            "${cmd_prefix[@]}" rm -rf "${base:?}/${sub}"
            echo "  [-] Removed ${base}/${sub}"
        fi
    done
    if [[ -d "${base}/addons" ]]; then
        "${cmd_prefix[@]}" find "${base}/addons" -type d -path "*/mui/fa_IR" -exec rm -rf {} + 2>/dev/null || true
    fi
    for f in "lang_list.json" "lang_list_community.json" "lang_setting.json"; do
        local ll_file="${base}/mui/lang_list/${f}"
        local bak="${ll_file}.backup.fa_IR"
        local marker="${ll_file}.created_by_fa_IR"
        "${cmd_prefix[@]}" rm -f "${ll_file}.fa_IR.tmp"
        if [[ -f "${marker}" ]]; then
            "${cmd_prefix[@]}" rm -f "${ll_file}" "${marker}" "${bak}"
            echo "  [-] Removed ${ll_file}"
        elif [[ -f "${bak}" ]]; then
            if [[ ! -f "${ll_file}" ]] || grep -q '"fa_IR"' "${ll_file}" 2>/dev/null; then
                "${cmd_prefix[@]}" mv -f "${bak}" "${ll_file}"
                echo "  [-] Restored ${ll_file}"
            else
                "${cmd_prefix[@]}" rm -f "${bak}"
            fi
        elif [[ -f "${ll_file}" ]] && grep -q '"fa_IR"' "${ll_file}" 2>/dev/null && command -v python3 >/dev/null 2>&1; then
            local tmp_clean
            tmp_clean="$(mktemp)"
            if python3 - "${ll_file}" "${tmp_clean}" <<'PY'
import json, sys
from pathlib import Path
src, out = Path(sys.argv[1]), Path(sys.argv[2])
data = json.loads(src.read_text(encoding="utf-8"))
if isinstance(data, list):
    cleaned = [x for x in data if not (isinstance(x, dict) and x.get("locale") == "fa_IR")]
    out.write_text(json.dumps(cleaned, ensure_ascii=False, indent=4) + "\n", encoding="utf-8")
elif isinstance(data, dict) and isinstance(data.get("list"), list):
    data["list"] = [x for x in data["list"] if not (isinstance(x, dict) and x.get("lang") == "fa_IR")]
    out.write_text(json.dumps(data, ensure_ascii=False, indent=4) + "\n", encoding="utf-8")
else:
    sys.exit(1)
PY
            then
                replace_file_atomic "${tmp_clean}" "${ll_file}" "${need_sudo}"
                echo "  [-] Removed fa_IR entry from ${ll_file}"
            fi
            rm -f "${tmp_clean}"
        fi
    done
}

if [[ "${UNINSTALL}" -eq 1 ]]; then
    echo "=== Uninstalling WPS Office Persian (fa_IR) Pack on macOS ==="
    for p in "${USER_CANDIDATES[@]}"; do
        [[ -d "${p}" ]] && uninstall_from "${p}" 0
    done
    for p in "${APP_CANDIDATES[@]}"; do
        if [[ -d "${p}" ]]; then
            if [[ -w "${p}" ]]; then
                uninstall_from "${p}" 0
            elif [[ -d "${p}/mui/fa_IR" || -d "${p}/dicts/fa_IR" || -f "${p}/mui/lang_list/lang_list.json.backup.fa_IR" || -f "${p}/mui/lang_list/lang_setting.json.created_by_fa_IR" ]]; then
                uninstall_from "${p}" 1
            fi
        fi
    done
    for conf_file in \
        "${HOME}/Library/Containers/com.kingsoft.wpsoffice.mac/Data/.config/Kingsoft/Office.conf" \
        "${HOME}/.config/Kingsoft/Office.conf"; do
        if [[ -f "${conf_file}" ]] && command -v python3 >/dev/null 2>&1; then
            python3 - "${conf_file}" <<'PY'
import re, sys
from pathlib import Path
p = Path(sys.argv[1])
t = p.read_text(encoding="utf-8", errors="ignore")
n = re.sub(r"^languages=fa_IR\s*$", "languages=en_US", t, flags=re.MULTILINE)
n = re.sub(r"^common\\DefaultLanguage=1065\s*$", r"common\\DefaultLanguage=1033", n, flags=re.MULTILINE)
n = re.sub(r"^common\\Local\\UILanguage=1065\s*$", r"common\\Local\\UILanguage=1033", n, flags=re.MULTILINE)
if n != t:
    p.write_text(n, encoding="utf-8")
PY
        fi
    done
    echo "Done! Quit WPS Office (Cmd+Q) and reopen it."
    exit 0
fi

resolve_payload_paths

if [[ ! -f "${DICT_SRC}/main.aff" || ! -f "${DICT_SRC}/main.dic" ]]; then
    echo "Error: Persian dictionary source not found at ${DICT_SRC}" >&2
    exit 1
fi

echo "=== Installing WPS Office Persian (fa_IR) Pack on macOS [mode: ${MODE}] ==="

for p in "${USER_CANDIDATES[@]}"; do
    parent_dir="$(dirname "${p}")"
    if [[ -d "${parent_dir}" || "${p}" == "${HOME}/Library/Application Support/Kingsoft/office6" ]]; then
        echo "-> User library (${p}):"
        install_into "${p}" 0
    fi
done

for p in "${APP_CANDIDATES[@]}"; do
    if [[ -d "${p}" ]]; then
        if [[ -w "${p}" ]]; then
            echo "-> App bundle (${p}):"
            install_into "${p}" 0
        else
            echo "  [i] Found ${p} (read-only/App Store signed). User container installation above is recommended."
        fi
    fi
done

echo ""
echo "Installation complete!"
echo "Next steps:"
echo "  1. Quit WPS Office completely (Cmd + Q) and reopen it."
echo "  2. Enable Persian spellcheck: Review -> Spell Check -> Set Language -> فارسی (ایران) / Persian (Iran)."
if [[ "${MODE}" == "full" ]]; then
    echo "  3. Switch UI language: Switch Language, or Preferences -> Language, whichever your version has -> فارسی (ایران), then restart."
    echo "     If Persian is not listed, your WPS version does not allow it; the spellcheck dictionary is separate from this list."
fi

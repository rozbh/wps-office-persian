#!/usr/bin/env bash
# Cross-distro Linux installer for WPS Office Persian (fa_IR) Spellcheck & MUI
# Supports: WPS Office 11, WPS Office 12 (DEB/RPM/Arch/AUR), Flathub Flatpak, and Snap.
#
# Works in 3 ways:
#   1. One-line remote install (no git clone needed, downloads ~1.7 MB pack + SHA-256 verify):
#        curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash
#        curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --set-ui-persian
#   2. From an extracted wps-persian-full-pack.tar.xz / .zip folder:
#        ./install_linux.sh
#   3. From a cloned git repository:
#        ./installers/install_linux.sh

set -euo pipefail
umask 022

RAW_BASE="${WPS_PERSIAN_BASE_URL:-https://raw.githubusercontent.com/rozbh/wps-office-persian/main/Build/Persian}"
PACK_NAME="wps-persian-full-pack.tar.xz"

SOURCE_PATH="${BASH_SOURCE[0]:-}"
SCRIPT_DIR=""
REPO_ROOT=""
if [[ -n "${SOURCE_PATH}" && -f "${SOURCE_PATH}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${SOURCE_PATH}")" && pwd)"
    REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
fi

MODE="full"           # full | dict-only
USER_ONLY=0
SET_UI_PERSIAN=0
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
Usage: install_linux.sh [OPTIONS]

One-line remote install:
  curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash
  curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --set-ui-persian

Options:
  --dict-only        Install only the Persian (fa_IR) spellcheck dictionary
  --full             Install Persian spellcheck + Persian MUI + language selector (default)
  --user-only        Install only in user profile / Flatpak / Snap directories (no sudo)
  --set-ui-persian   Also set WPS interface language to fa_IR (LCID 1065) in Office.conf
  --uninstall        Remove installed Persian fa_IR files and restore backed-up config files
  -h, --help         Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dict-only) MODE="dict-only"; shift ;;
        --full) MODE="full"; shift ;;
        --user-only) USER_ONLY=1; shift ;;
        --set-ui-persian) SET_UI_PERSIAN=1; shift ;;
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

resolve_payload_paths() {
    # Mode 1: Running from cloned repo (repo/installers/install_linux.sh)
    if [[ -n "${REPO_ROOT}" && -f "${REPO_ROOT}/Build/DICTS/dicts/fa_IR/main.aff" ]]; then
        DICT_SRC="${REPO_ROOT}/Build/DICTS/dicts/fa_IR"
        MUI_SRC_V11="${REPO_ROOT}/Build/MUI/mui/fa_IR"
        MUI_SRC_V12="${REPO_ROOT}/Build/MUI/mui-wps12/fa_IR"
        ADDONS_SRC_V12="${REPO_ROOT}/Build/MUI/mui-wps12/addons"
        LANG_LIST_V11="${REPO_ROOT}/Fix-language-selector/lang_list_community.json"
        LANG_LIST_V12="${REPO_ROOT}/Fix-language-selector/lang_list_wps12.json"
        LANG_SETTING_V12="${REPO_ROOT}/Fix-language-selector/lang_setting_wps12.json"
        LANG_SHIM="${REPO_ROOT}/Build/linux-x64/wps_langlist_fa.so"
        return 0
    fi

    # Mode 2: Running from extracted standalone wps-persian-full-pack
    local base=""
    if [[ -n "${SCRIPT_DIR}" && -f "${SCRIPT_DIR}/dicts/fa_IR/main.aff" ]]; then
        base="${SCRIPT_DIR}"
    elif [[ -n "${REPO_ROOT}" && -f "${REPO_ROOT}/dicts/fa_IR/main.aff" ]]; then
        base="${REPO_ROOT}"
    fi
    if [[ -n "${base}" ]]; then
        DICT_SRC="${base}/dicts/fa_IR"
        MUI_SRC_V11="${base}/mui/fa_IR"
        MUI_SRC_V12="${base}/mui-wps12/fa_IR"
        ADDONS_SRC_V12="${base}/mui-wps12/addons"
        LANG_LIST_V11="${base}/lang_list/lang_list_community.json"
        LANG_LIST_V12="${base}/lang_list/lang_list.json"
        LANG_SETTING_V12="${base}/lang_list/lang_setting.json"
        LANG_SHIM="${base}/linux-x64/wps_langlist_fa.so"
        return 0
    fi

    # Mode 3: One-line remote install (curl | bash) — download lightweight ~2 MB Persian pack
    TMP_WORK="$(mktemp -d)"
    if command -v xz >/dev/null 2>&1; then
        PACK_NAME="wps-persian-full-pack.tar.xz"
    else
        PACK_NAME="wps-persian-full-pack.zip"
    fi
    echo "Downloading Persian WPS pack (${PACK_NAME})..."
    download_file "${RAW_BASE}/${PACK_NAME}" "${TMP_WORK}/${PACK_NAME}"
    download_file "${RAW_BASE}/SHA256SUMS.txt" "${TMP_WORK}/SHA256SUMS.txt"

    local expected actual=""
    expected="$(awk -v f="${PACK_NAME}" '$2 == f {print tolower($1)}' "${TMP_WORK}/SHA256SUMS.txt")"
    if [[ -z "${expected}" ]]; then
        echo "Error: Could not find expected SHA-256 for ${PACK_NAME} in SHA256SUMS.txt!" >&2
        exit 1
    fi
    if command -v sha256sum >/dev/null 2>&1; then
        actual="$(sha256sum "${TMP_WORK}/${PACK_NAME}" | awk '{print tolower($1)}')"
    elif command -v shasum >/dev/null 2>&1; then
        actual="$(shasum -a 256 "${TMP_WORK}/${PACK_NAME}" | awk '{print tolower($1)}')"
    elif command -v python3 >/dev/null 2>&1; then
        actual="$(python3 -c 'import hashlib,sys; print(hashlib.sha256(open(sys.argv[1],"rb").read()).hexdigest())' "${TMP_WORK}/${PACK_NAME}")"
    else
        echo "Error: sha256sum, shasum, or python3 is required to verify download integrity." >&2
        exit 1
    fi
    if [[ "${expected}" != "${actual}" ]]; then
        echo "Error: SHA-256 verification failed for ${PACK_NAME}!" >&2
        exit 1
    fi
    echo "  [+] SHA-256 verified (${actual:0:12}...)"

    mkdir -p "${TMP_WORK}/pack"
    if [[ "${PACK_NAME}" == *.tar.xz ]]; then
        tar --no-same-owner -xJf "${TMP_WORK}/${PACK_NAME}" -C "${TMP_WORK}/pack"
    else
        if command -v unzip >/dev/null 2>&1; then
            unzip -q "${TMP_WORK}/${PACK_NAME}" -d "${TMP_WORK}/pack"
        elif command -v python3 >/dev/null 2>&1; then
            python3 - "${TMP_WORK}/${PACK_NAME}" "${TMP_WORK}/pack" <<'PY'
import os, sys, zipfile
zip_path, dest = sys.argv[1], os.path.realpath(sys.argv[2])
with zipfile.ZipFile(zip_path) as zf:
    for member in zf.infolist():
        target = os.path.realpath(os.path.join(dest, member.filename))
        if os.path.commonpath([dest, target]) != dest:
            raise RuntimeError(f"Unsafe path in archive: {member.filename}")
    zf.extractall(dest)
PY
        else
            echo "Error: xz, unzip, or python3 is required to extract ${PACK_NAME}." >&2
            exit 1
        fi
    fi
    DICT_SRC="${TMP_WORK}/pack/dicts/fa_IR"
    MUI_SRC_V11="${TMP_WORK}/pack/mui/fa_IR"
    MUI_SRC_V12="${TMP_WORK}/pack/mui-wps12/fa_IR"
    ADDONS_SRC_V12="${TMP_WORK}/pack/mui-wps12/addons"
    LANG_LIST_V11="${TMP_WORK}/pack/lang_list/lang_list_community.json"
    LANG_LIST_V12="${TMP_WORK}/pack/lang_list/lang_list.json"
    LANG_SETTING_V12="${TMP_WORK}/pack/lang_list/lang_setting.json"
    LANG_SHIM="${TMP_WORK}/pack/linux-x64/wps_langlist_fa.so"
}

run_root() {
    if [[ "${EUID}" -eq 0 ]]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        if [[ -r /dev/tty ]]; then
            sudo "$@" </dev/tty
        else
            sudo "$@"
        fi
    else
        echo "Error: root privileges (sudo) are required for system installation: $*" >&2
        exit 1
    fi
}

install_dict_to_dir() {
    local target_dir="$1"
    local use_root="$2"
    if [[ "${use_root}" -eq 1 ]]; then
        run_root mkdir -p "${target_dir}"
        run_root rm -rf "${target_dir:?}/fa_IR"
        run_root cp -r "${DICT_SRC}" "${target_dir}/fa_IR"
    else
        mkdir -p "${target_dir}"
        rm -rf "${target_dir:?}/fa_IR"
        cp -r "${DICT_SRC}" "${target_dir}/fa_IR"
    fi
    echo "  [+] Installed Persian spellcheck dictionary -> ${target_dir}/fa_IR"
}

install_mui_to_dir() {
    local src_dir="$1"
    local target_dir="$2"
    local use_root="$3"
    if [[ "${use_root}" -eq 1 ]]; then
        run_root mkdir -p "${target_dir}"
        run_root rm -rf "${target_dir:?}/fa_IR"
        run_root cp -r "${src_dir}" "${target_dir}/fa_IR"
    else
        mkdir -p "${target_dir}"
        rm -rf "${target_dir:?}/fa_IR"
        cp -r "${src_dir}" "${target_dir}/fa_IR"
        # Refresh cached Normal.dotm copy if WPS previously created one
        local cached_tpl
        cached_tpl="$(dirname "${target_dir}")/templates/wps/fa_IR/Normal.dotm"
        if [[ -f "${cached_tpl}" && -f "${src_dir}/templates/Normal.dotm" ]]; then
            cp "${src_dir}/templates/Normal.dotm" "${cached_tpl}"
        fi
    fi
    echo "  [+] Installed Persian MUI language pack    -> ${target_dir}/fa_IR"
}

install_persian_fontconfig() {
    local conf_dir="$1"
    local reject_noto_vf="$2"
    mkdir -p "${conf_dir}"
    local conf_file="${conf_dir}/99-wps-persian-fonts.conf"
    {
        echo '<?xml version="1.0"?>'
        echo '<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">'
        echo '<fontconfig>'
        if [[ "${reject_noto_vf}" -eq 1 ]]; then
            cat <<'EOF'
  <!-- WPS Office Linux misaligns GPOS-decomposed dots in Noto Sans/Naskh Arabic VF -->
  <selectfont>
    <rejectfont>
      <pattern><patelt name="family"><string>Noto Sans Arabic</string></patelt></pattern>
      <pattern><patelt name="family"><string>Noto Naskh Arabic</string></patelt></pattern>
    </rejectfont>
  </selectfont>
EOF
        fi
        cat <<'EOF'
  <!-- Prefer precomposed Persian fonts (Vazirmatn / Droid Arabic Kufi / DejaVu Sans) -->
  <alias>
    <family>Tahoma</family>
    <prefer><family>Vazirmatn</family><family>Droid Arabic Kufi</family><family>DejaVu Sans</family></prefer>
  </alias>
  <alias>
    <family>Traditional Arabic</family>
    <prefer><family>Vazirmatn</family><family>Droid Arabic Kufi</family><family>DejaVu Sans</family></prefer>
  </alias>
  <alias>
    <family>Simplified Arabic</family>
    <prefer><family>Vazirmatn</family><family>Droid Arabic Kufi</family><family>DejaVu Sans</family></prefer>
  </alias>
  <alias>
    <family>Arial</family>
    <prefer><family>Liberation Sans</family><family>Vazirmatn</family><family>Droid Arabic Kufi</family><family>DejaVu Sans</family></prefer>
  </alias>
  <alias>
    <family>Times New Roman</family>
    <prefer><family>Liberation Serif</family><family>Vazirmatn</family><family>Droid Arabic Kufi</family><family>DejaVu Sans</family></prefer>
  </alias>
  <alias>
    <family>Calibri</family>
    <prefer><family>Carlito</family><family>Vazirmatn</family><family>Droid Arabic Kufi</family><family>DejaVu Sans</family></prefer>
  </alias>
  <alias>
    <family>Cantarell</family>
    <prefer><family>Cantarell</family><family>Vazirmatn</family><family>Droid Arabic Kufi</family><family>DejaVu Sans</family></prefer>
  </alias>
</fontconfig>
EOF
    } > "${conf_file}"
    echo "  [+] Configured Persian font fallback       -> ${conf_file}"
}

install_online_lang_pool() {
    local kingsoft_base="$1"
    if [[ ! -d "${ADDONS_SRC_V12:-}" || ! -d "${MUI_SRC_V12:-}" ]]; then
        return 0
    fi
    for product in wps_intl wps; do
        local pool="${kingsoft_base}/${product}/addons/pool/linux-x64/klangfair_1.0.0"
        mkdir -p "${pool}"
        rm -rf "${pool}/fa_IR" "${pool}/addons"
        cp -r "${MUI_SRC_V12}" "${pool}/fa_IR"
        cp -r "${ADDONS_SRC_V12}" "${pool}/addons"
    done
    echo "  [+] Installed Main Page Persian addons     -> ${kingsoft_base}/wps_intl/addons/pool/linux-x64/klangfair_1.0.0"
}

install_office6_addons() {
    local office6_dir="$1"
    local use_root="$2"
    if [[ ! -d "${ADDONS_SRC_V12:-}" || ! -d "${office6_dir}/addons" ]]; then
        return 0
    fi
    for addon_dir in "${ADDONS_SRC_V12}"/*; do
        local name
        name="$(basename "${addon_dir}")"
        if [[ -d "${office6_dir}/addons/${name}/mui" && -d "${addon_dir}/mui/fa_IR" ]]; then
            if [[ "${use_root}" -eq 1 ]]; then
                run_root rm -rf "${office6_dir}/addons/${name}/mui/fa_IR"
                run_root cp -r "${addon_dir}/mui/fa_IR" "${office6_dir}/addons/${name}/mui/fa_IR"
            else
                rm -rf "${office6_dir}/addons/${name}/mui/fa_IR"
                cp -r "${addon_dir}/mui/fa_IR" "${office6_dir}/addons/${name}/mui/fa_IR"
            fi
        fi
    done
    echo "  [+] Installed Main Page Persian addons     -> ${office6_dir}/addons/*/mui/fa_IR"
}

pick_mui_src_for_office6() {
    local office6_dir="$1"
    if [[ -d "${MUI_SRC_V12}" && ( -f "${office6_dir}/mui/en_US/kdesign.qm" || -f "${office6_dir}/mui/lang_list/lang_list.json" ) ]]; then
        echo "${MUI_SRC_V12}"
    else
        echo "${MUI_SRC_V11}"
    fi
}

replace_file_atomic() {
    # Copy to a temp file then rename, so we never write in-place into a (possibly hardlinked) file.
    local src="$1" dst="$2" use_root="$3"
    if [[ "${use_root}" -eq 1 ]]; then
        run_root cp "${src}" "${dst}.fa_IR.tmp"
        run_root chmod 0644 "${dst}.fa_IR.tmp"
        run_root mv -f "${dst}.fa_IR.tmp" "${dst}"
    else
        cp "${src}" "${dst}.fa_IR.tmp"
        chmod 0644 "${dst}.fa_IR.tmp"
        mv -f "${dst}.fa_IR.tmp" "${dst}"
    fi
}

patch_lang_lists_dir() {
    local office6_dir="$1"
    local use_root="$2"
    local ll_dir="${office6_dir}/mui/lang_list"
    if [[ ! -d "${ll_dir}" ]]; then
        return 0
    fi
    if [[ -f "${ll_dir}/lang_list_community.json" && -f "${LANG_LIST_V11}" ]]; then
        if [[ ! -f "${ll_dir}/lang_list_community.json.backup.fa_IR" ]]; then
            if [[ "${use_root}" -eq 1 ]]; then
                run_root cp "${ll_dir}/lang_list_community.json" "${ll_dir}/lang_list_community.json.backup.fa_IR"
            else
                cp "${ll_dir}/lang_list_community.json" "${ll_dir}/lang_list_community.json.backup.fa_IR"
            fi
        fi
        if command -v python3 >/dev/null 2>&1; then
            local tmp_v11
            tmp_v11="$(mktemp)"
            python3 - "${ll_dir}/lang_list_community.json" "${LANG_LIST_V11}" "${tmp_v11}" <<'PY'
import json, sys
from pathlib import Path

dst_p, src_p, out_p = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
try:
    cur = json.loads(dst_p.read_text(encoding="utf-8"))
    ref = json.loads(src_p.read_text(encoding="utf-8"))
    fa_items = [x for x in ref if isinstance(x, dict) and x.get("locale") == "fa_IR"]
    if isinstance(cur, list) and fa_items:
        filtered = [x for x in cur if not (isinstance(x, dict) and x.get("locale") == "fa_IR")]
        idx = next((i + 1 for i, x in enumerate(filtered) if isinstance(x, dict) and x.get("locale") == "en_US"), len(filtered))
        filtered.insert(idx, fa_items[0])
        out_p.write_text(json.dumps(filtered, ensure_ascii=False, indent=4) + "\n", encoding="utf-8")
    else:
        out_p.write_bytes(src_p.read_bytes())
except Exception:
    out_p.write_bytes(src_p.read_bytes())
PY
            chmod 0644 "${tmp_v11}"
            if [[ "${use_root}" -eq 1 ]]; then
                replace_file_atomic "${tmp_v11}" "${ll_dir}/lang_list_community.json" 1
            else
                replace_file_atomic "${tmp_v11}" "${ll_dir}/lang_list_community.json" 0
            fi
            rm -f "${tmp_v11}"
        else
            if [[ "${use_root}" -eq 1 ]]; then
                replace_file_atomic "${LANG_LIST_V11}" "${ll_dir}/lang_list_community.json" 1
            else
                replace_file_atomic "${LANG_LIST_V11}" "${ll_dir}/lang_list_community.json" 0
            fi
        fi
        echo "  [+] Updated WPS 11 language selector       -> ${ll_dir}/lang_list_community.json"
    fi
    if [[ -f "${ll_dir}/lang_list.json" && -f "${LANG_LIST_V12}" ]]; then
        if [[ ! -f "${ll_dir}/lang_list.json.backup.fa_IR" ]]; then
            if [[ "${use_root}" -eq 1 ]]; then
                run_root cp "${ll_dir}/lang_list.json" "${ll_dir}/lang_list.json.backup.fa_IR"
            else
                cp "${ll_dir}/lang_list.json" "${ll_dir}/lang_list.json.backup.fa_IR"
            fi
        fi
        if command -v python3 >/dev/null 2>&1; then
            local tmp_v12
            tmp_v12="$(mktemp)"
            python3 - "${ll_dir}/lang_list.json" "${LANG_LIST_V12}" "${tmp_v12}" <<'PY'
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
            chmod 0644 "${tmp_v12}"
            if [[ "${use_root}" -eq 1 ]]; then
                replace_file_atomic "${tmp_v12}" "${ll_dir}/lang_list.json" 1
            else
                replace_file_atomic "${tmp_v12}" "${ll_dir}/lang_list.json" 0
            fi
            rm -f "${tmp_v12}"
        else
            if [[ "${use_root}" -eq 1 ]]; then
                replace_file_atomic "${LANG_LIST_V12}" "${ll_dir}/lang_list.json" 1
            else
                replace_file_atomic "${LANG_LIST_V12}" "${ll_dir}/lang_list.json" 0
            fi
        fi
        echo "  [+] Updated WPS 12 language selector       -> ${ll_dir}/lang_list.json"
    fi
    # WPS 12 Settings Center (☰ -> Settings -> Work Environment -> Language) reads lang_setting.json
    if [[ -f "${ll_dir}/lang_list.json" || -f "${office6_dir}/mui/en_US/kdesign.qm" || -f "${office6_dir}/libkprometheus.so" ]]; then
        local ls_file="${ll_dir}/lang_setting.json"
        local ls_marker="${ll_dir}/lang_setting.json.created_by_fa_IR"
        local ls_bak="${ll_dir}/lang_setting.json.backup.fa_IR"
        if [[ -f "${ls_file}" && ! -f "${ls_marker}" && ! -f "${ls_bak}" ]]; then
            if [[ "${use_root}" -eq 1 ]]; then
                run_root cp "${ls_file}" "${ls_bak}"
            else
                cp "${ls_file}" "${ls_bak}"
            fi
        elif [[ ! -f "${ls_file}" && ! -f "${ls_bak}" ]]; then
            if [[ "${use_root}" -eq 1 ]]; then
                run_root touch "${ls_marker}"
                run_root chmod 0644 "${ls_marker}"
            else
                touch "${ls_marker}"
                chmod 0644 "${ls_marker}"
            fi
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
            replace_file_atomic "${tmp_ls}" "${ls_file}" "${use_root}"
            rm -f "${tmp_ls}"
        elif [[ -f "${LANG_SETTING_V12:-}" ]]; then
            replace_file_atomic "${LANG_SETTING_V12}" "${ls_file}" "${use_root}"
        fi
        echo "  [+] Enabled WPS 12 Settings language menu  -> ${ls_file}"
    fi
}

configure_office_conf_persian() {
    local conf_file="$1"
    local conf_dir
    conf_dir="$(dirname "${conf_file}")"
    mkdir -p "${conf_dir}"
    if [[ -f "${conf_file}" && ! -f "${conf_file}.backup.fa_IR" ]]; then
        cp "${conf_file}" "${conf_file}.backup.fa_IR"
        echo "  [+] Backed up Office.conf                  -> ${conf_file}.backup.fa_IR"
    fi
    if command -v python3 >/dev/null 2>&1 && [[ -f "${conf_file}" ]]; then
        python3 - "${conf_file}" <<'PY'
import sys, re
from pathlib import Path

p = Path(sys.argv[1])
text = p.read_text(encoding="utf-8", errors="ignore")

def set_key(section: str, key: str, value: str, content: str) -> str:
    sec_pat = re.compile(rf"^(\[{re.escape(section)}\][^\[]*)", re.MULTILINE)
    m = sec_pat.search(content)
    line = f"{key}={value}"
    if not m:
        sep = "\n" if content and not content.endswith("\n") else ""
        return content + f"{sep}\n[{section}]\n{line}\n"
    block = m.group(1)
    key_pat = re.compile(rf"^{re.escape(key)}=.*$", re.MULTILINE)
    if key_pat.search(block):
        new_block = key_pat.sub(lambda _: line, block, count=1)
    else:
        if not block.endswith("\n"):
            block += "\n"
        new_block = block + line + "\n"
    return content[:m.start(1)] + new_block + content[m.end(1):]

text = set_key("General", "languages", "fa_IR", text)
text = set_key("6.0", r"common\DefaultLanguage", "1065", text)
text = set_key("6.0", r"common\Local\UILanguage", "1065", text)
text = set_key("6.0", r"common\onlineLangPath", "klangfair_1.0.0", text)
p.write_text(text, encoding="utf-8")
PY
    else
        cat > "${conf_file}" <<'EOF'
[General]
languages=fa_IR

[6.0]
common\DefaultLanguage=1065
common\Local\UILanguage=1065
common\onlineLangPath=klangfair_1.0.0
wpsoffice\Application%20Settings\AppComponentMode=prome_independ
wpsoffice\Application%20Settings\AppComponentModeInstall=prome_independ
EOF
    fi
    echo "  [+] Configured Office.conf for Persian     -> ${conf_file} (fa_IR / LCID 1065)"
}

has_flatpak_wps() {
    if [[ -d "${HOME}/.var/app/com.wps.Office" ]]; then
        return 0
    fi
    if command -v flatpak >/dev/null 2>&1 && flatpak info com.wps.Office >/dev/null 2>&1; then
        return 0
    fi
    return 1
}

reset_office_conf_english() {
    local conf_file="$1"
    # Reset only the language keys below: the backup predates any settings changed in WPS since.
    if [[ -f "${conf_file}.backup.fa_IR" ]]; then
        if [[ -f "${conf_file}" ]]; then
            rm -f "${conf_file}.backup.fa_IR"
        else
            mv "${conf_file}.backup.fa_IR" "${conf_file}"
        fi
    fi
    if [[ -f "${conf_file}" ]]; then
        if command -v python3 >/dev/null 2>&1; then
            python3 - "${conf_file}" <<'PY'
import sys, re
from pathlib import Path

p = Path(sys.argv[1])
text = p.read_text(encoding="utf-8", errors="ignore")
text = re.sub(r"^languages=fa_IR\s*$", "languages=en_US", text, flags=re.MULTILINE)
text = re.sub(r"^common\\DefaultLanguage=1065\s*$", r"common\\DefaultLanguage=1033", text, flags=re.MULTILINE)
text = re.sub(r"^common\\Local\\UILanguage=1065\s*$", r"common\\Local\\UILanguage=1033", text, flags=re.MULTILINE)
text = re.sub(r"^common\\onlineLangPath=klangfair_[^\r\n]*\r?\n?", "", text, flags=re.MULTILINE)
p.write_text(text, encoding="utf-8")
PY
        else
            sed -i \
                -e 's/^languages=fa_IR$/languages=en_US/' \
                -e 's/^common\\DefaultLanguage=1065$/common\\DefaultLanguage=1033/' \
                -e 's/^common\\Local\\UILanguage=1065$/common\\Local\\UILanguage=1033/' \
                -e '/^common\\onlineLangPath=klangfair_/d' \
                "${conf_file}"
        fi
        echo "  [-] Reset Office.conf to English (en_US)   -> ${conf_file}"
    fi
}

restore_or_strip_lang_list() {
    local ll_file="$1"
    local use_root="$2"
    local bak="${ll_file}.backup.fa_IR"
    local marker="${ll_file}.created_by_fa_IR"
    if [[ "${use_root}" -eq 1 ]]; then
        run_root rm -f "${ll_file}.fa_IR.tmp"
    else
        rm -f "${ll_file}.fa_IR.tmp"
    fi
    if [[ -f "${marker}" ]]; then
        if [[ "${use_root}" -eq 1 ]]; then
            run_root rm -f "${ll_file}" "${marker}" "${bak}"
        else
            rm -f "${ll_file}" "${marker}" "${bak}"
        fi
        echo "  [-] Removed ${ll_file}"
        return 0
    fi
    if [[ -f "${bak}" ]]; then
        if [[ ! -f "${ll_file}" ]] || grep -q '"fa_IR"' "${ll_file}" 2>/dev/null; then
            if [[ "${use_root}" -eq 1 ]]; then
                run_root mv -f "${bak}" "${ll_file}"
            else
                mv -f "${bak}" "${ll_file}"
            fi
            echo "  [-] Restored ${ll_file}"
            return 0
        else
            # Upstream WPS was updated since backup was taken; keep newer file and drop stale backup
            if [[ "${use_root}" -eq 1 ]]; then
                run_root rm -f "${bak}"
            else
                rm -f "${bak}"
            fi
        fi
    fi
    if [[ -f "${ll_file}" ]] && grep -q '"fa_IR"' "${ll_file}" 2>/dev/null && command -v python3 >/dev/null 2>&1; then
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
            replace_file_atomic "${tmp_clean}" "${ll_file}" "${use_root}"
            echo "  [-] Removed fa_IR entry from ${ll_file}"
        fi
        rm -f "${tmp_clean}"
    fi
}

# WPS 12 hides every lang_list.json entry missing from its built-in LangList allowlist
# (fa_IR is missing). Preload a small library, for the Flatpak only, that adds fa_IR to it.
FP_SHIM="${HOME}/.var/app/com.wps.Office/data/wps-persian/wps_langlist_fa.so"
FP_OVERRIDE="${HOME}/.local/share/flatpak/overrides/com.wps.Office"

install_flatpak_lang_shim() {
    if [[ ! -f "${LANG_SHIM:-}" || "$(uname -m)" != "x86_64" ]]; then
        echo "  [!] Language-list library unavailable; Persian will not appear in Switch Language (use --set-ui-persian)."
        return 0
    fi
    local current
    current="$({ flatpak override --user --show com.wps.Office; flatpak override --show com.wps.Office; } 2>/dev/null \
        | sed -n 's/^LD_PRELOAD=//p' | head -n 1 || true)"
    if [[ -n "${current}" && "${current}" != "${FP_SHIM}" ]]; then
        echo "  [!] LD_PRELOAD is already set for com.wps.Office (${current}); left unchanged. Use --set-ui-persian instead."
        return 0
    fi
    mkdir -p "$(dirname "${FP_SHIM}")"
    # Replace by rename: a running WPS may have the old file mapped.
    install -m 0644 "${LANG_SHIM}" "${FP_SHIM}.tmp"
    mv -f "${FP_SHIM}.tmp" "${FP_SHIM}"
    if flatpak override --user --env=LD_PRELOAD="${FP_SHIM}" com.wps.Office; then
        echo "  [+] Enabled فارسی (ایران) in Switch Language -> ${FP_SHIM}"
    else
        echo "  [!] Could not set the Flatpak override; Persian will not appear in Switch Language (use --set-ui-persian)."
    fi
}

remove_flatpak_lang_shim() {
    if [[ -f "${FP_OVERRIDE}" ]] && grep -qxF "LD_PRELOAD=${FP_SHIM}" "${FP_OVERRIDE}"; then
        local tmp_ov
        tmp_ov="$(mktemp)"
        grep -vxF "LD_PRELOAD=${FP_SHIM}" "${FP_OVERRIDE}" > "${tmp_ov}" || true
        if grep -q '=' "${tmp_ov}"; then
            cat "${tmp_ov}" > "${FP_OVERRIDE}"
        else
            rm -f "${FP_OVERRIDE}"
        fi
        rm -f "${tmp_ov}"
        echo "  [-] Removed Switch Language override for com.wps.Office"
    fi
    if [[ -f "${FP_SHIM}" ]]; then
        rm -f "${FP_SHIM}"
        rmdir "$(dirname "${FP_SHIM}")" 2>/dev/null || true
        echo "  [-] Removed ${FP_SHIM}"
    fi
}

# DEB/RPM/Arch start WPS through shell scripts in /usr/bin, so load the same library from there.
LAUNCHER_TAG="# wps-persian-fa_IR"

wps_launchers() {
    local name path
    for name in wps et wpp wpspdf; do
        path="$(readlink -f "/usr/bin/${name}" 2>/dev/null || true)"
        # Only WPS's own launcher scripts: never a binary or an unrelated command.
        if [[ -f "${path}" && "$(head -c 2 "${path}" | tr -d '\0')" == '#!' ]] && grep -q 'office6' "${path}"; then
            echo "${path}"
        fi
    done | sort -u
}

strip_launcher() {
    # cp onto the existing file keeps its owner, mode and SELinux label.
    local launcher="$1" tmp_l
    tmp_l="$(mktemp)"
    grep -vF "${LAUNCHER_TAG}" "${launcher}" > "${tmp_l}" || true
    run_root cp "${tmp_l}" "${launcher}"
    rm -f "${tmp_l}"
}

install_system_lang_shim() {
    local office6_dir="$1" shim="$1/wps_langlist_fa.so" launcher tmp_l found=0
    # Builds without the LangList allowlist (such as WPS 11) show Persian from lang_list.json alone.
    grep -qa 'LangList' "${office6_dir}/addons/klangmanager/libklangmanager.so" 2>/dev/null || return 0
    if [[ ! -f "${LANG_SHIM:-}" || "$(uname -m)" != "x86_64" ]]; then
        echo "  [!] Language-list library unavailable; use --set-ui-persian to switch the UI."
        return 0
    fi
    run_root cp "${LANG_SHIM}" "${shim}.tmp"
    run_root chmod 0644 "${shim}.tmp"
    run_root mv -f "${shim}.tmp" "${shim}"
    while IFS= read -r launcher; do
        [[ -n "${launcher}" ]] || continue
        tmp_l="$(mktemp)"
        {
            head -n 1 "${launcher}"
            echo "[ -f \"${shim}\" ] && export LD_PRELOAD=\"${shim}\${LD_PRELOAD:+:\$LD_PRELOAD}\" ${LAUNCHER_TAG}"
            tail -n +2 "${launcher}" | grep -vF "${LAUNCHER_TAG}" || true
        } > "${tmp_l}"
        if bash -n "${tmp_l}"; then
            run_root cp "${tmp_l}" "${launcher}"
            found=1
            echo "  [+] Enabled فارسی (ایران) in Switch Language -> ${launcher}"
        fi
        rm -f "${tmp_l}"
    done < <(wps_launchers)
    if [[ "${found}" -eq 0 ]]; then
        echo "  [!] No WPS launcher script found in /usr/bin; use --set-ui-persian to switch the UI."
    fi
}

remove_system_lang_shim() {
    local launcher office6_dir
    while IFS= read -r launcher; do
        if [[ -n "${launcher}" ]] && grep -qF "${LAUNCHER_TAG}" "${launcher}"; then
            strip_launcher "${launcher}"
            echo "  [-] Restored ${launcher}"
        fi
    done < <(wps_launchers)
    for office6_dir in "/opt/kingsoft/wps-office/office6" "/usr/lib/office6"; do
        if [[ -f "${office6_dir}/wps_langlist_fa.so" ]]; then
            run_root rm -f "${office6_dir}/wps_langlist_fa.so"
            echo "  [-] Removed ${office6_dir}/wps_langlist_fa.so"
        fi
    done
}

do_uninstall() {
    echo "Uninstalling WPS Office Persian (fa_IR) files and resetting to English..."
    local user_paths=(
        "${HOME}/.local/share/Kingsoft/office6"
        "${HOME}/.var/app/com.wps.Office/data/Kingsoft/office6"
        "${HOME}/snap/wps-office/current/.local/share/Kingsoft/office6"
        "${HOME}/snap/wps-office-multilang/current/.local/share/Kingsoft/office6"
        "${HOME}/snap/wps-2019-snap/current/.local/share/Kingsoft/office6"
    )
    for base in "${user_paths[@]}"; do
        for sub in "dicts/fa_IR" "dicts/spellcheck/fa_IR" "mui/fa_IR" "mui/lang_list" "templates/wps/fa_IR"; do
            if [[ -d "${base}/${sub}" ]]; then
                rm -rf "${base}/${sub}"
                echo "  [-] Removed ${base}/${sub}"
            fi
        done
        if [[ -d "${base}/addons" ]]; then
            find "${base}/addons" -type d -path "*/mui/fa_IR" -exec rm -rf {} + 2>/dev/null || true
            echo "  [-] Cleaned Persian addon translations in ${base}/addons"
        fi
    done

    local user_fp_extra="${HOME}/.local/share/flatpak/app/com.wps.Office/current/active/files/extra/wps-office/office6"
    if [[ -d "${user_fp_extra}" ]]; then
        for sub in "dicts/fa_IR" "dicts/spellcheck/fa_IR" "mui/fa_IR"; do
            if [[ -d "${user_fp_extra}/${sub}" ]]; then
                rm -rf "${user_fp_extra}/${sub}"
                echo "  [-] Removed ${user_fp_extra}/${sub}"
            fi
        done
        if [[ -d "${user_fp_extra}/addons" ]]; then
            find "${user_fp_extra}/addons" -type d -path "*/mui/fa_IR" -exec rm -rf {} + 2>/dev/null || true
        fi
        for f in "lang_list_community.json" "lang_list.json" "lang_setting.json"; do
            restore_or_strip_lang_list "${user_fp_extra}/mui/lang_list/${f}" 0
        done
    fi

    if [[ "${USER_ONLY}" -eq 0 ]]; then
        remove_system_lang_shim
        for sys_office6 in \
            "/opt/kingsoft/wps-office/office6" \
            "/usr/lib/office6" \
            "/var/lib/flatpak/app/com.wps.Office/current/active/files/extra/wps-office/office6"; do
            if [[ -d "${sys_office6}" ]]; then
                for sub in "dicts/fa_IR" "dicts/spellcheck/fa_IR" "mui/fa_IR" "templates/wps/fa_IR"; do
                    if [[ -d "${sys_office6}/${sub}" ]]; then
                        run_root rm -rf "${sys_office6}/${sub}"
                        echo "  [-] Removed ${sys_office6}/${sub}"
                    fi
                done
                if [[ -d "${sys_office6}/addons" ]]; then
                    run_root find "${sys_office6}/addons" -type d -path "*/mui/fa_IR" -exec rm -rf {} + 2>/dev/null || true
                fi
                for f in "lang_list_community.json" "lang_list.json" "lang_setting.json"; do
                    restore_or_strip_lang_list "${sys_office6}/mui/lang_list/${f}" 1
                done
            fi
        done
    else
        for sys_probe in \
            "/opt/kingsoft/wps-office/office6" \
            "/usr/lib/office6" \
            "/var/lib/flatpak/app/com.wps.Office/current/active/files/extra/wps-office/office6"; do
            if [[ -d "${sys_probe}/mui/fa_IR" || -f "${sys_probe}/mui/lang_list/lang_list.json.backup.fa_IR" || -f "${sys_probe}/mui/lang_list/lang_setting.json.created_by_fa_IR" ]]; then
                echo "  [i] Note: System/Flatpak files remain in ${sys_probe}; re-run --uninstall without --user-only to remove them."
            fi
        done
    fi

    for kbase in \
        "${HOME}/.local/share/Kingsoft" \
        "${HOME}/.var/app/com.wps.Office/data/Kingsoft" \
        "${HOME}/snap/wps-office/current/.local/share/Kingsoft" \
        "${HOME}/snap/wps-office-multilang/current/.local/share/Kingsoft" \
        "${HOME}/snap/wps-2019-snap/current/.local/share/Kingsoft"; do
        for product in wps_intl wps; do
            local pool_dir="${kbase}/${product}/addons/pool/linux-x64/klangfair_1.0.0"
            if [[ -d "${pool_dir}" ]]; then
                rm -rf "${pool_dir}"
                echo "  [-] Removed ${pool_dir}"
            fi
        done
        if [[ -d "${kbase}/addons/pool/linux-x64/klangfair_1.0.0" ]]; then
            rm -rf "${kbase}/addons/pool/linux-x64/klangfair_1.0.0"
            echo "  [-] Removed ${kbase}/addons/pool/linux-x64/klangfair_1.0.0"
        fi
    done

    for fc_file in \
        "${HOME}/.config/fontconfig/conf.d/99-wps-persian-fonts.conf" \
        "${HOME}/.var/app/com.wps.Office/config/fontconfig/conf.d/99-wps-persian-fonts.conf" \
        "${HOME}/snap/wps-office/current/.config/fontconfig/conf.d/99-wps-persian-fonts.conf" \
        "${HOME}/snap/wps-office-multilang/current/.config/fontconfig/conf.d/99-wps-persian-fonts.conf" \
        "${HOME}/snap/wps-2019-snap/current/.config/fontconfig/conf.d/99-wps-persian-fonts.conf"; do
        if [[ -f "${fc_file}" ]]; then
            rm -f "${fc_file}"
            echo "  [-] Removed ${fc_file}"
        fi
    done

    for conf_file in \
        "${HOME}/.config/Kingsoft/Office.conf" \
        "${HOME}/.var/app/com.wps.Office/config/Kingsoft/Office.conf" \
        "${HOME}/snap/wps-office/current/.config/Kingsoft/Office.conf" \
        "${HOME}/snap/wps-office-multilang/current/.config/Kingsoft/Office.conf" \
        "${HOME}/snap/wps-2019-snap/current/.config/Kingsoft/Office.conf"; do
        reset_office_conf_english "${conf_file}"
    done
    remove_flatpak_lang_shim
    echo "Done! WPS Office is restored to English (en_US). Restart WPS Office for changes to take effect."
}

if [[ "${UNINSTALL}" -eq 1 ]]; then
    do_uninstall
    exit 0
fi

resolve_payload_paths

if [[ ! -f "${DICT_SRC}/main.aff" || ! -f "${DICT_SRC}/main.dic" ]]; then
    echo "Error: Persian dictionary source not found at ${DICT_SRC}" >&2
    exit 1
fi
if [[ "${MODE}" == "full" && ! -f "${MUI_SRC_V11}/lang.conf" ]]; then
    echo "Error: Persian MUI source not found at ${MUI_SRC_V11}" >&2
    exit 1
fi

echo "=== Installing WPS Office Persian (fa_IR) Pack [mode: ${MODE}] ==="

# 1. User-level profile install (WPS 11 default, or WPS 12 if system WPS 12 is present on DEB/RPM/Arch)
USER_MUI_SRC="${MUI_SRC_V11}"
if [[ -d "${MUI_SRC_V12}" ]] && [[ -f "/opt/kingsoft/wps-office/office6/mui/en_US/kdesign.qm" || -f "/usr/lib/office6/mui/en_US/kdesign.qm" ]]; then
    USER_MUI_SRC="${MUI_SRC_V12}"
fi
USER_OFFICE6="${HOME}/.local/share/Kingsoft/office6"
echo "-> User profile (${USER_OFFICE6}):"
install_dict_to_dir "${USER_OFFICE6}/dicts" 0
install_dict_to_dir "${USER_OFFICE6}/dicts/spellcheck" 0
if [[ "${MODE}" == "full" ]]; then
    install_mui_to_dir "${USER_MUI_SRC}" "${USER_OFFICE6}/mui" 0
    install_online_lang_pool "${HOME}/.local/share/Kingsoft"
    install_persian_fontconfig "${HOME}/.config/fontconfig/conf.d" 0
fi

# Flatpak WPS Office if installed (Flathub com.wps.Office uses WPS 12 compressed .qm format)
if has_flatpak_wps; then
    FP_MUI_SRC="${MUI_SRC_V12}"
    [[ -d "${FP_MUI_SRC}" ]] || FP_MUI_SRC="${MUI_SRC_V11}"
    FP_OFFICE6="${HOME}/.var/app/com.wps.Office/data/Kingsoft/office6"
    echo "-> Flatpak WPS Office (${FP_OFFICE6}):"
    install_dict_to_dir "${FP_OFFICE6}/dicts" 0
    install_dict_to_dir "${FP_OFFICE6}/dicts/spellcheck" 0
    if [[ "${MODE}" == "full" ]]; then
        install_mui_to_dir "${FP_MUI_SRC}" "${FP_OFFICE6}/mui" 0
        install_online_lang_pool "${HOME}/.var/app/com.wps.Office/data/Kingsoft"
        mkdir -p "${FP_OFFICE6}/mui/lang_list"
        cp "${LANG_LIST_V12}" "${FP_OFFICE6}/mui/lang_list/lang_list.json"
        if [[ -f "${LANG_SETTING_V12:-}" ]]; then
            cp "${LANG_SETTING_V12}" "${FP_OFFICE6}/mui/lang_list/lang_setting.json"
        fi
        echo "  [+] Installed Flatpak language list        -> ${FP_OFFICE6}/mui/lang_list/lang_list.json"
        install_persian_fontconfig "${HOME}/.var/app/com.wps.Office/config/fontconfig/conf.d" 1
        install_flatpak_lang_shim
    fi
    USER_FP_EXTRA="${HOME}/.local/share/flatpak/app/com.wps.Office/current/active/files/extra/wps-office/office6"
    if [[ -d "${USER_FP_EXTRA}" ]]; then
        echo "-> User Flatpak app extra-data (${USER_FP_EXTRA}):"
        install_dict_to_dir "${USER_FP_EXTRA}/dicts/spellcheck" 0
        install_dict_to_dir "${USER_FP_EXTRA}/dicts" 0
        if [[ "${MODE}" == "full" ]]; then
            install_mui_to_dir "${FP_MUI_SRC}" "${USER_FP_EXTRA}/mui" 0
            install_office6_addons "${USER_FP_EXTRA}" 0
            patch_lang_lists_dir "${USER_FP_EXTRA}" 0
        fi
    elif [[ "${USER_ONLY}" -eq 1 && -d "/var/lib/flatpak/app/com.wps.Office/current/active/files/extra/wps-office/office6" ]]; then
        echo "  [i] Tip: Run without --user-only (with sudo) to also add فارسی (ایران) to Flatpak's Switch Language dialog."
    fi
fi

# Snap WPS Office if installed (wps-office, wps-office-multilang, wps-2019-snap)
for snap_name in wps-office wps-office-multilang wps-2019-snap; do
    if [[ -d "${HOME}/snap/${snap_name}/current" ]]; then
        SNAP_ROOT="${HOME}/snap/${snap_name}/current"
        SNAP_OFFICE6="${SNAP_ROOT}/.local/share/Kingsoft/office6"
        echo "-> Snap WPS Office (${SNAP_OFFICE6}):"
        install_dict_to_dir "${SNAP_OFFICE6}/dicts" 0
        install_dict_to_dir "${SNAP_OFFICE6}/dicts/spellcheck" 0
        if [[ "${MODE}" == "full" ]]; then
            install_mui_to_dir "${USER_MUI_SRC}" "${SNAP_OFFICE6}/mui" 0
            install_online_lang_pool "${SNAP_ROOT}/.local/share/Kingsoft"
            install_persian_fontconfig "${SNAP_ROOT}/.config/fontconfig/conf.d" 1
        fi
    fi
done

# 2. System-wide WPS install (DEB/RPM/Arch & system-wide Flathub extra-data for Switch Language dialog)
if [[ "${USER_ONLY}" -eq 0 ]]; then
    FOUND_SYS=0
    for sys_office6 in \
        "/opt/kingsoft/wps-office/office6" \
        "/usr/lib/office6" \
        "/var/lib/flatpak/app/com.wps.Office/current/active/files/extra/wps-office/office6"; do
        if [[ -d "${sys_office6}" ]]; then
            FOUND_SYS=1
            SYS_MUI_SRC="$(pick_mui_src_for_office6 "${sys_office6}")"
            echo "-> System WPS installation (${sys_office6}):"
            install_dict_to_dir "${sys_office6}/dicts/spellcheck" 1
            install_dict_to_dir "${sys_office6}/dicts" 1
            if [[ "${MODE}" == "full" ]]; then
                install_mui_to_dir "${SYS_MUI_SRC}" "${sys_office6}/mui" 1
                install_office6_addons "${sys_office6}" 1
                patch_lang_lists_dir "${sys_office6}" 1
                if [[ "${sys_office6}" != /var/lib/flatpak/* ]]; then
                    install_system_lang_shim "${sys_office6}"
                fi
            fi
        fi
    done
    if [[ "${FOUND_SYS}" -eq 0 ]]; then
        echo "  [i] No system WPS directory found under /opt/kingsoft/wps-office, /usr/lib/office6, or /var/lib/flatpak (installed to user profile)."
    fi
fi

if [[ "${SET_UI_PERSIAN}" -eq 1 && "${MODE}" == "full" ]]; then
    configure_office_conf_persian "${HOME}/.config/Kingsoft/Office.conf"
    if has_flatpak_wps; then
        configure_office_conf_persian "${HOME}/.var/app/com.wps.Office/config/Kingsoft/Office.conf"
    fi
    for snap_name in wps-office wps-office-multilang wps-2019-snap; do
        if [[ -d "${HOME}/snap/${snap_name}/current" ]]; then
            configure_office_conf_persian "${HOME}/snap/${snap_name}/current/.config/Kingsoft/Office.conf"
        fi
    done
fi

echo ""
echo "Installation complete!"
echo "Next steps:"
echo "  1. Close all WPS Office windows completely and reopen WPS Writer."
echo "  2. To enable Persian spellcheck: Review -> Spell Check -> Set Language -> فارسی (ایران) / Persian (Iran)."
if [[ "${MODE}" == "full" && "${SET_UI_PERSIAN}" -eq 0 ]]; then
    echo "  3. To switch UI to Persian:"
    echo "     - In WPS, open the settings or globe icon (top right) -> Switch Language -> فارسی (ایران), then restart WPS."
    echo "     - If Persian is not listed (Snap, --user-only, some versions), run this installer again with --set-ui-persian."
fi

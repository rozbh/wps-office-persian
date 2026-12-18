# WPS Office Persian (Farsi / `fa_IR`) Language Pack, RTL & Spell Check — Linux, Windows & macOS

**Complete Persian (`fa_IR`) User Interface (MUI), RTL Defaults & Hunspell Spell Check Pack for WPS Office 11 & 12 across Linux (DEB/RPM/Arch/Flatpak/Snap), Windows, and macOS.**

> **فارسی:** بسته کامل **زبان فارسی (`fa_IR`)** و **غلط‌گیر املایی فارسی (Spell Check)** برای **WPS Office** در لینوکس (نسخه ۱۱ و ۱۲)، ویندوز و مک. برای راهنمای کامل فارسی، **[README_FA.md](README_FA.md)** را بخوانید.

[![Platforms](https://img.shields.io/badge/Platforms-Linux%20%7C%20Windows%20%7C%20macOS-1793D1?logo=linux&logoColor=white)](#compatibility)
[![WPS Office](https://img.shields.io/badge/WPS%20Office-11.x%20%26%2012.x-D71920)](#compatibility)
[![Persian](https://img.shields.io/badge/Persian%20(fa__IR)-MUI%20%2B%20RTL%20%2B%20Spell%20Check-239F40)](#install-persian-fa_ir-on-all-platforms)
[![Strings](https://img.shields.io/badge/Persian%20UI-16%2C300%2B%20Strings-2E7D32)](#highlights)
[![Dictionary](https://img.shields.io/badge/Lilak%20Hunspell-104%2C024%20Stems-blue)](#highlights)

**Read in:** **English** · [فارسی (Persian)](README_FA.md)

---

## Highlights

- **Persian Spell Check (`fa_IR`)**: Extracted from [`wachin/wps-office-12-language-packs`](https://github.com/wachin/wps-office-12-language-packs) (`libreoffice-dictionaries-collection/dicts/dict-fa`, upstream **Lilak** v3.3, Apache-2.0) — UTF-8 Hunspell with **104,024 stems**, ZWNJ (`نیم‌فاصله`) affix rules, and Arabic/Persian `ی`/`ک` normalization.
- **Persian MUI & RTL Pack (`mui/fa_IR`)**: **16,300+ verified Persian UI strings, popups & button tooltips** across WPS 11 (16 `.qm`) and WPS 12 (23 core `.qm` + 65 addon modules covering Main Page, Writer, Sheets, Presentation, and PDF) aligned with Persian LibreOffice & Microsoft Office terminology (clean English fallback for untranslated strings), plus an **A4 RTL `Normal.dotm`** (`w:bidi="fa-IR"`), metric/guillemet `l10n` defaults (`cm`, `«»`), and WPS 11 & 12 language selector fixes (LCID `1065`).
- **Cross-Platform 1-Line Installers & Clean Uninstallers**: Automatic installers for **Linux (DEB/RPM/Arch/Flatpak/Snap)**, **Windows**, and **macOS**, supporting **Full Pack (UI + Spell Check)**, **Spell Check Only** (keep English UI + Persian spell check), or clean **Uninstall** back to English.
- **Zero-Dependency Qt `.qm` / `.ts` Toolkit**: Extract, translate in Qt Linguist, and compile WPS `.qm` packs using pure Python 3 ([`tools/qm_tool.py`](tools/qm_tool.py)).

---

## Compatibility

| Platform | WPS Office Versions | Persian (`fa_IR`) Spell Check & MUI | Auto-Installer |
| :--- | :--- | :---: | :--- |
| **Linux (DEB / RPM / Arch)** | WPS 11.x & WPS 12.x | ✅ | `./installers/install_linux.sh` |
| **Linux (Flatpak / Snap)** | `com.wps.Office` / Snap | ✅ | `./installers/install_linux.sh --user-only` |
| **Windows 10 / 11** | WPS 11.x & WPS 12.x | ✅ | `installers\install_windows.bat` / `.ps1` |
| **macOS (Intel & Apple Silicon)** | WPS Office for Mac | ✅ | `./installers/install_macos.sh` |

---

## Quick Download

**Fastest way:** Skip `git clone` and use the [1-line installer below](#install-persian-fa_ir-on-all-platforms) (automatically downloads only the ~2 MB Persian pack and verifies its SHA-256 checksum).

Or download pre-built archives directly from the repo (checksums in [`Build/Persian/SHA256SUMS.txt`](Build/Persian/SHA256SUMS.txt)):

| Package | Archive | What's Inside |
| :--- | :--- | :--- |
| **Persian Full Pack (Recommended)** | [`Build/Persian/wps-persian-full-pack.zip`](Build/Persian/wps-persian-full-pack.zip) · [`.tar.xz`](Build/Persian/wps-persian-full-pack.tar.xz) | `dicts/fa_IR` + WPS 11 & 12 `mui/fa_IR` + `lang_list` + `Office.conf.fa_IR` + all installers |
| **Persian Spell Check Only** | [`Build/Persian/wps-persian-dict-fa_IR.zip`](Build/Persian/wps-persian-dict-fa_IR.zip) · [`.tar.xz`](Build/Persian/wps-persian-dict-fa_IR.tar.xz) | `fa_IR` (`main.aff`, `main.dic`, `dict.conf`) — keep any UI language |
| **Persian MUI (WPS 12)** | [`Build/Persian/wps-persian-mui-wps12-fa_IR.zip`](Build/Persian/wps-persian-mui-wps12-fa_IR.zip) · [`.tar.xz`](Build/Persian/wps-persian-mui-wps12-fa_IR.tar.xz) | Native WPS 12 compressed `.qm` modules (23 core + 65 addons), `Normal.dotm`, `l10n` |
| **Persian MUI (WPS 11)** | [`Build/Persian/wps-persian-mui-fa_IR.zip`](Build/Persian/wps-persian-mui-fa_IR.zip) · [`.tar.xz`](Build/Persian/wps-persian-mui-fa_IR.tar.xz) | WPS 11 `.qm` modules (16 files), `lang.conf`, `Normal.dotm`, `l10n` |

---

## Install Persian (`fa_IR`) on All Platforms

> **Before installing:** Open WPS Office **once** and close it completely so its config folders are created.

### Linux (WPS 11, WPS 12, Flathub Flatpak & Snap)

**One-line install (downloads ~2 MB pack + SHA-256 verify, no `git clone` needed):**

```bash
# Full install (Persian Spell Check + WPS 11/12 MUI + enable Persian UI in Office.conf):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --set-ui-persian

# Spell Check ONLY (keep English / current UI):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --dict-only

# Flathub / user-only install (no sudo):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --user-only --set-ui-persian

# Clean uninstall & restore backups:
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --uninstall
```

*(Offline / local archive: extract `wps-persian-full-pack.tar.xz` and run `./install_linux.sh --set-ui-persian`.)*

<details>
<summary><strong>Manual Linux installation paths (WPS 12, WPS 11, Flatpak & Snap)</strong></summary>

- **WPS Office 12 (DEB / RPM / Arch):**
  ```bash
  sudo mkdir -p /opt/kingsoft/wps-office/office6/dicts/spellcheck
  sudo cp -r Build/DICTS/dicts/fa_IR /opt/kingsoft/wps-office/office6/dicts/spellcheck/
  sudo cp -r Build/MUI/mui/fa_IR /opt/kingsoft/wps-office/office6/mui/
  sudo cp Fix-language-selector/lang_list_wps12.json /opt/kingsoft/wps-office/office6/mui/lang_list/lang_list.json
  ```
  To switch UI to Persian in **WPS 12** (where the switcher button is hidden), copy [`Fix-language-selector/Office.conf.fa_IR`](Fix-language-selector/Office.conf.fa_IR) to `~/.config/Kingsoft/Office.conf`:
  ```ini
  [General]
  languages=fa_IR

  [6.0]
  common\DefaultLanguage=1065
  common\Local\UILanguage=1065
  wpsoffice\Application%20Settings\AppComponentMode=prome_independ
  wpsoffice\Application%20Settings\AppComponentModeInstall=prome_independ
  ```
- **WPS Office 11:** Copy `Build/DICTS/dicts/fa_IR` and `Build/MUI/mui/fa_IR` into `~/.local/share/Kingsoft/office6/dicts/` and `~/.local/share/Kingsoft/office6/mui/`, then copy `Fix-language-selector/lang_list_community.json` to `/opt/kingsoft/wps-office/office6/mui/lang_list/`.
- **Flatpak (`com.wps.Office`):**
  - Data: `~/.var/app/com.wps.Office/data/Kingsoft/office6/{dicts/spellcheck,mui}/fa_IR`
  - Config: `~/.var/app/com.wps.Office/config/Kingsoft/Office.conf` (handled automatically by `./installers/install_linux.sh --user-only --set-ui-persian`)
- **Snap:** `~/snap/wps-office/current/.local/share/Kingsoft/office6/{dicts/spellcheck,mui}/fa_IR`

</details>

### Windows (Windows 10 & 11)

Close WPS Office (including the system tray icon), then run the **1-line PowerShell installer** (downloads ~3.3 MB zip + SHA-256 verify):

```powershell
# Full install (Persian Spell Check + WPS 11/12 MUI):
irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex

# Spell Check ONLY (keep English UI):
$env:WPS_DICT_ONLY="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex

# Uninstall:
$env:WPS_UNINSTALL="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
```

*(Offline / GUI: download [`wps-persian-full-pack.zip`](Build/Persian/wps-persian-full-pack.zip), extract it, and double-click **`install_windows.bat`**.)*

<details>
<summary><strong>Manual Windows installation paths</strong></summary>

1. Press `Win + R` → `%LOCALAPPDATA%\Kingsoft\WPS Office` → open your `<version>\office6` folder.
2. Copy `Build\DICTS\dicts\fa_IR` into `office6\dicts\spellcheck\fa_IR` (and `office6\dicts\fa_IR`).
3. *(Optional)* Copy `Build\MUI\mui\fa_IR` into `office6\mui\fa_IR`.

</details>

### macOS (Intel & Apple Silicon)

Quit WPS Office (`Cmd + Q`), then run the **1-line installer** in Terminal:

```bash
# Full install (Persian Spell Check + MUI):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash

# Spell Check ONLY:
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash -s -- --dict-only

# Uninstall:
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash -s -- --uninstall
```

*(Offline: extract `wps-persian-full-pack.zip` and run `./install_macos.sh`.)*

<details>
<summary><strong>Manual macOS installation paths</strong></summary>

Copy `Build/DICTS/dicts/fa_IR` and `Build/MUI/mui/fa_IR` into the user WPS container (safe for Mac App Store code signing):
```bash
BASE="$HOME/Library/Containers/com.kingsoft.wpsoffice.mac/Data/Library/Application Support/Kingsoft/office6"
mkdir -p "$BASE/dicts/spellcheck" "$BASE/mui"
cp -R Build/DICTS/dicts/fa_IR "$BASE/dicts/spellcheck/fa_IR"
cp -R Build/MUI/mui/fa_IR "$BASE/mui/fa_IR"
```

</details>

---

## How to Enable Persian Spell Check, UI & RTL Inside WPS Office

1. **Fully restart WPS Office** (exit tray icon on Windows / `Cmd + Q` on macOS / close all windows on Linux) and create a **New Blank Document** (`سند خالی جدید`).
2. **Enable Persian Spell Check:** Go to **Review** (`بازبینی`) → **Spell Check ⌵** (`بررسی املا ⌵`) → **Set Spell Check Language** (`تنظیم زبان`) → select **`فارسی (ایران)` / `Persian (Iran)`** → click **Set As Default** (`تنظیم به‌عنوان پیش‌فرض`) → **OK**.
3. **Check the status bar:** In the bottom-left corner of WPS Writer, ensure **Spell Check** is **Enabled** (not Disabled). Test with `سلام` / `کتاب‌ها` (valid) and `سلاام` / `کتتاب` (red underline + Persian suggestions).
4. **Switch UI Language (Optional):**
   - **WPS 11 (Linux), Windows, macOS:** Click the top-right **Switch Language** icon → **`فارسی (ایران)`** → Apply & restart.
   - **WPS 12 (Linux):** Run `./installers/install_linux.sh --set-ui-persian` (sets `languages=fa_IR`, LCID `1065`) & restart.
   - **English UI + Persian Spell Check:** Install with `--dict-only` / `-DictOnly` and complete Step 2 above.
5. **RTL & Half-Space (`نیم‌فاصله / ZWNJ`):**
   - Use the **Right-to-Left** button on the **Home** tab (`Ctrl + Right Shift`). With `fa_IR` MUI installed, new documents default to A4 RTL (`fa-IR`) automatically.
   - Type half-space (ZWNJ) with **`Shift + Space`** (or `Ctrl + Shift + 2` on Windows) for proper spell checking of `می‌روم`, `کتاب‌ها`, `خانه‌ای`.
   - **Recommended Persian fonts:** [Vazirmatn](https://github.com/rastikerdar/vazirmatn), B Nazanin, B Roya, B Titr, and Tahoma.

---

## راهنمای سریع فارسی (Persian Quick Start)

نصب سریع **زبان فارسی و غلط‌گیر املایی فارسی در WPS Office** فقط با **یک دستور** (بدون نیاز به کلون کل مخزن، فقط دانلود بسته ۲ مگابایتی فارسی):

- **لینوکس (WPS 11، WPS 12، Flathub و Snap):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --set-ui-persian
  ```
- **ویندوز (PowerShell):**
  ```powershell
  irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
  ```
  *(یا فایل [`wps-persian-full-pack.zip`](Build/Persian/wps-persian-full-pack.zip) را دانلود و استخراج کرده و روی `install_windows.bat` دوبار کلیک کنید.)*
- **مک (macOS):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash
  ```

پس از نصب، WPS Office را کامل ببندید و دوباره باز کنید؛ سپس در WPS Writer از مسیر **بازبینی (`Review`) ← بررسی املا (`Spell Check ⌵`) ← تنظیم زبان (`Set Language`)** گزینه **فارسی (ایران)** را انتخاب و پیش‌فرض کنید.

📖 **راهنمای کامل و مفصل فارسی:** [README_FA.md](README_FA.md)

---

## Troubleshooting & FAQ

- **Persian shows in "Set Language", but words aren't underlined:** Confirm **Spell Check** is **Enabled** in the bottom-left status bar, and test in a **new document** (pasted text from English docs keeps `en-US` tags — press `Ctrl+A` and re-apply `Persian (Iran)`). On WPS 12 Linux, verify `/opt/kingsoft/wps-office/office6/dicts/spellcheck/fa_IR/` contains `main.aff`, `main.dic`, and `dict.conf`.
- **Language switcher button missing on WPS 12 Linux:** Chinese WPS 12 Linux builds hide it — use `./installers/install_linux.sh --set-ui-persian` or edit `~/.config/Kingsoft/Office.conf` directly.
- **Export to PDF fails on Debian 12 / Ubuntu 24.04 (`libtiff5`):**
  ```bash
  sudo apt install libtiff6
  sudo ln -s /usr/lib/x86_64-linux-gnu/libtiff.so.6 /usr/lib/x86_64-linux-gnu/libtiff.so.5
  ```
- **After updating WPS Office:** Re-run the installer script if a WPS update resets `/opt/kingsoft/wps-office/` or creates a new Windows `<version>` directory.

---

## Translator & Build Toolkit (`tools/`)

Pure Python 3 scripts — no Qt `lrelease` required:

```bash
python3 tools/extract_fa_dict.py                                                                # Re-extract fa_IR dict from wachin/wps-office-12-language-packs
python3 tools/build_fa_mui.py --base-mui /path/to/office6/mui/en_US \
  --rtl-template-mui /path/to/office6/mui/ar_SA \
  --out-mui Build/MUI/mui-wps12/fa_IR --base-addons /path/to/office6/addons                    # Rebuild WPS 12 Persian MUI + addons from src/mui-fa_IR/glossary_fa_IR.json
python3 tools/qm_tool.py extract Build/MUI/mui/fa_IR src/mui-fa_IR/ts --language fa_IR         # Export editable .ts files for Qt Linguist
python3 tools/qm_tool.py compile src/mui-fa_IR/ts Build/MUI/mui/fa_IR                          # Compile edited .ts files -> .qm
python3 tools/qm_tool.py verify Build/MUI/mui-wps12/fa_IR && python3 tools/package_persian.py  # Verify .qm binaries & rebuild Build/Persian/ archives
```

---

## Credits & Licenses

- **Persian (`fa_IR`) Dictionary:** [Lilak Persian Spell Checking Dictionary](https://github.com/b00f/lilak) (Apache-2.0), extracted from [`wachin/libreoffice-dictionaries-collection/dicts/dict-fa`](https://github.com/wachin/libreoffice-dictionaries-collection/tree/main/dicts/dict-fa) via [`wachin/wps-office-12-language-packs`](https://github.com/wachin/wps-office-12-language-packs).
- **Upstream Multi-Language Projects:** [`wachin/wps-office-all-mui-win-language`](https://github.com/wachin/wps-office-all-mui-win-language) and [`wachin/wps-office-12-language-packs`](https://github.com/wachin/wps-office-12-language-packs) (for 50+ other WPS Office languages).

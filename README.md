# WPS Office Persian (Farsi / `fa_IR`) Language Pack, RTL & Spell Check — Linux, Windows & macOS

**Complete Persian / Farsi (`fa_IR`) User Interface (MUI), Right-to-Left (RTL) Document Defaults, Linux Persian Font Fix & Hunspell Spell Checker for WPS Office 11 & 12 (Writer, Spreadsheets, Presentation & PDF) on Linux (Ubuntu/Debian DEB, Fedora/openSUSE RPM, Arch AUR, Flathub Flatpak, Snap), Windows 10/11, and macOS.**

<div dir="rtl">

> **فارسی‌ساز و غلط‌گیر املایی فارسی WPS Office:** بسته کامل **زبان فارسی (`fa_IR`)**، **راست‌چین پیش‌فرض (RTL)**، **تصحیح املای فارسی (Spell Check)** و **رفع مشکل نقطه‌ها و فونت فارسی در لینوکس** برای **WPS Office 11 و 12** در ویندوز، لینوکس (اوبونتو، دبیان، فدورا، آرچ، فلت‌پک و اسنپ) و مک. برای راهنمای کامل فارسی **[README_FA.md](README_FA.md)** را ببینید.

</div>

[![Platforms](https://img.shields.io/badge/Platforms-Linux%20%7C%20Windows%20%7C%20macOS-1793D1?logo=linux&logoColor=white)](#compatibility)
[![WPS Office](https://img.shields.io/badge/WPS%20Office-11.x%20%26%2012.x-D71920)](#compatibility)
[![Persian](https://img.shields.io/badge/Persian%20(fa__IR)-MUI%20%2B%20RTL%20%2B%20Spell%20Check-239F40)](#install-persian-fa_ir-on-all-platforms)
[![Strings](https://img.shields.io/badge/Persian%20UI-16%2C500%2B%20Strings-2E7D32)](#highlights)
[![Dictionary](https://img.shields.io/badge/Lilak%20Hunspell-104%2C024%20Stems-blue)](#highlights)
[![License](https://img.shields.io/badge/License-Apache%202.0-orange)](LICENSE)

**Read in:** **English** · [فارسی (Persian Guide)](README_FA.md)

---

## Highlights

- **Persian / Farsi Spell Checker (`dicts/fa_IR`)**: Extracted from [`wachin/wps-office-12-language-packs`](https://github.com/wachin/wps-office-12-language-packs) (`libreoffice-dictionaries-collection/dicts/dict-fa`, upstream **Lilak** v3.3, Apache-2.0) — UTF-8 Hunspell dictionary with **104,024 stems**, ZWNJ (`نیم‌فاصله`) affix rules, and Arabic/Persian `ی`/`ک` normalization.
- **Persian UI Translation & RTL Defaults (`mui/fa_IR`)**: **16,500+ verified Persian UI strings, popups, floating AI selection toolbar & button tooltips** across WPS 11 (16 `.qm` modules) and WPS 12 (23 core `.qm` + 65 addon packages covering Start Page, Writer, Spreadsheets/Sheets, Presentation/Slides, and PDF) aligned with Persian LibreOffice & Microsoft Office terminology, with clean English (`en_US`) fallback for untranslated items.
- **A4 RTL Template & Linux Persian Font Fix**: Ships an **A4 Right-to-Left `Normal.dotm`** (`w:bidi="fa-IR"`, metric `cm`, Persian guillemets `«»`, LCID `1065`) plus an automatic Linux Fontconfig rule (`99-wps-persian-fonts.conf`) that prevents misplaced dots and squished Persian glyphs caused by `Noto Sans Arabic` / `Noto Naskh Arabic` variable fonts in WPS Writer.
- **1-Line Cross-Platform Installers & Clean Uninstallers**: Automatic SHA-256-verified installers for **Linux (DEB/RPM/Arch/Flatpak/Snap)**, **Windows 10/11**, and **macOS** — install **Full Persian Pack (UI + Spell Check)**, **Spell Check Only** (keep English UI + Persian spell check), update in place by re-running, or cleanly **Uninstall** back to English.
- **Zero-Dependency Qt `.qm` / `.ts` Toolkit**: Extract, edit in Qt Linguist, verify, and compile WPS 11 & WPS 12 compressed `.qm` translation packs using pure Python 3 ([`tools/qm_tool.py`](tools/qm_tool.py)).

---

## Compatibility

| Platform / Package Format | WPS Office Versions | Persian Spell Check | Persian UI & RTL | Linux Font Fix | Auto-Installer |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Linux (Ubuntu/Debian `.deb`, Fedora/openSUSE `.rpm`, Arch AUR)** | WPS 11.x & WPS 12.x | ✅ | ✅ | ✅ | [`installers/install_linux.sh`](installers/install_linux.sh) |
| **Linux (Flathub Flatpak `com.wps.Office` & Snap)** | WPS 11.x & WPS 12.x | ✅ | ✅ | ✅ | `install_linux.sh --user-only` |
| **Windows 10 & Windows 11 (Per-user, MSI & Custom Drive)** | WPS 11.x & WPS 12.x | ✅ | ✅ | Native | [`installers/install_windows.ps1`](installers/install_windows.ps1) / [`.bat`](installers/install_windows.bat) |
| **macOS (Intel & Apple Silicon — App Store & DMG)** | WPS Office for Mac | ✅ | ✅ | Native | [`installers/install_macos.sh`](installers/install_macos.sh) |

---

## Quick Download

**Fastest way:** Skip `git clone` and run the [1-line installer for your OS below](#install-persian-fa_ir-on-all-platforms) (downloads only the ~2 MB pack, verifies its SHA-256 checksum, and installs automatically; re-running updates to the latest version).

Or download standalone archives directly (SHA-256 checksums in [`Build/Persian/SHA256SUMS.txt`](Build/Persian/SHA256SUMS.txt)):

| Package | Archive | What's Inside |
| :--- | :--- | :--- |
| **Persian Full Pack (Recommended)** | [`Build/Persian/wps-persian-full-pack.zip`](Build/Persian/wps-persian-full-pack.zip) · [`.tar.xz`](Build/Persian/wps-persian-full-pack.tar.xz) | `dicts/fa_IR` + WPS 11 & 12 `mui/fa_IR` + 65 WPS 12 addons + `lang_list` + `Office.conf.fa_IR` + all installers |
| **Persian Spell Check Only** | [`Build/Persian/wps-persian-dict-fa_IR.zip`](Build/Persian/wps-persian-dict-fa_IR.zip) · [`.tar.xz`](Build/Persian/wps-persian-dict-fa_IR.tar.xz) | `fa_IR` (`main.aff`, `main.dic`, `dict.conf`) — keep English or any other UI language |
| **Persian MUI (WPS 12)** | [`Build/Persian/wps-persian-mui-wps12-fa_IR.zip`](Build/Persian/wps-persian-mui-wps12-fa_IR.zip) · [`.tar.xz`](Build/Persian/wps-persian-mui-wps12-fa_IR.tar.xz) | Native WPS 12 compressed `.qm` modules (23 core + 65 addons), `Normal.dotm`, `l10n` |
| **Persian MUI (WPS 11)** | [`Build/Persian/wps-persian-mui-fa_IR.zip`](Build/Persian/wps-persian-mui-fa_IR.zip) · [`.tar.xz`](Build/Persian/wps-persian-mui-fa_IR.tar.xz) | WPS 11 `.qm` modules (16 files), `lang.conf`, `Normal.dotm`, `l10n` |

---

## Install Persian (`fa_IR`) on All Platforms

> **Before installing:** Open WPS Office **once** and close it completely so its configuration folders exist.

### Linux (Ubuntu, Debian, Fedora, Arch, Flathub Flatpak & Snap)

**One-line install / update (downloads ~2 MB pack + strict SHA-256 verification, no `git clone` needed):**

```bash
# Full install (Persian Spell Check + WPS 11/12 MUI + enable Persian UI + Persian font fix):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --set-ui-persian

# Flathub Flatpak / Snap / user-only install (no sudo required):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --user-only --set-ui-persian

# Spell Check ONLY (keep English / current UI):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --dict-only

# Clean uninstall & restore English UI:
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --uninstall
```

*(Offline archive: extract `wps-persian-full-pack.tar.xz` and run `./install_linux.sh --set-ui-persian`.)*

<details>
<summary><strong>Manual Linux installation paths (WPS 12, WPS 11, Flatpak & Snap)</strong></summary>

- **WPS Office 12 (DEB / RPM / Arch):**
  ```bash
  sudo mkdir -p /opt/kingsoft/wps-office/office6/dicts/spellcheck
  sudo cp -r Build/DICTS/dicts/fa_IR /opt/kingsoft/wps-office/office6/dicts/spellcheck/fa_IR
  sudo cp -r Build/MUI/mui-wps12/fa_IR /opt/kingsoft/wps-office/office6/mui/fa_IR
  sudo cp Fix-language-selector/lang_list_wps12.json /opt/kingsoft/wps-office/office6/mui/lang_list/lang_list.json
  sudo cp Fix-language-selector/lang_setting_wps12.json /opt/kingsoft/wps-office/office6/mui/lang_list/lang_setting.json
  ```
  Copying these files is not enough for Persian to appear in **Switch Language**, because WPS 12.1.2 hides languages missing from its built-in allowlist. The installer handles that. To switch manually, copy [`Fix-language-selector/Office.conf.fa_IR`](Fix-language-selector/Office.conf.fa_IR) to `~/.config/Kingsoft/Office.conf`:
  ```ini
  [General]
  languages=fa_IR

  [6.0]
  common\DefaultLanguage=1065
  common\Local\UILanguage=1065
  common\onlineLangPath=klangfair_1.0.0
  wpsoffice\Application%20Settings\AppComponentMode=prome_independ
  wpsoffice\Application%20Settings\AppComponentModeInstall=prome_independ
  ```
- **WPS Office 11:** Copy `Build/DICTS/dicts/fa_IR` and `Build/MUI/mui/fa_IR` into `~/.local/share/Kingsoft/office6/dicts/` and `~/.local/share/Kingsoft/office6/mui/`, then copy `Fix-language-selector/lang_list_community.json` to `/opt/kingsoft/wps-office/office6/mui/lang_list/`.
- **Flatpak (`com.wps.Office`):**
  - Data: `~/.var/app/com.wps.Office/data/Kingsoft/office6/{dicts/spellcheck,mui}/fa_IR`
  - Config: `~/.var/app/com.wps.Office/config/Kingsoft/Office.conf` (handled automatically by `./installers/install_linux.sh --user-only --set-ui-persian`)
- **Snap:** `~/snap/wps-office/current/.local/share/Kingsoft/office6/{dicts/spellcheck,mui}/fa_IR`

</details>

### Windows (Windows 10 & Windows 11)

Close WPS Office completely (including the system tray icon), then run the **1-line PowerShell installer** (auto-detects `%LOCALAPPDATA%`, `Program Files`, `%APPDATA%`, and custom install drives via Registry, with strict SHA-256 verification):

```powershell
# Full install + switch WPS UI to Persian automatically:
$env:WPS_SET_UI_PERSIAN="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex

# Full install (keep current UI language until switched in WPS Settings):
irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex

# Spell Check ONLY (keep English UI):
$env:WPS_DICT_ONLY="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex

# Clean uninstall & restore English:
$env:WPS_UNINSTALL="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
```

*(Offline / GUI: download [`wps-persian-full-pack.zip`](Build/Persian/wps-persian-full-pack.zip), extract it, and double-click **`install_windows.bat`**.)*

<details>
<summary><strong>Manual Windows installation paths</strong></summary>

1. Press `Win + R` → `%LOCALAPPDATA%\Kingsoft\WPS Office` → open your `<version>\office6` folder.
2. Copy `Build\DICTS\dicts\fa_IR` into `office6\dicts\spellcheck\fa_IR` (and `office6\dicts\fa_IR`).
3. *(Optional)* Copy `Build\MUI\mui-wps12\fa_IR` (WPS 12) or `Build\MUI\mui\fa_IR` (WPS 11) into `office6\mui\fa_IR`.

</details>

### macOS (Intel & Apple Silicon)

Quit WPS Office (`Cmd + Q`), then run the **1-line installer** in Terminal:

```bash
# Full install (Persian Spell Check + MUI):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash

# Spell Check ONLY (keep English UI):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash -s -- --dict-only

# Clean uninstall:
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash -s -- --uninstall
```

*(Offline: extract `wps-persian-full-pack.zip` and run `./install_macos.sh`.)*

<details>
<summary><strong>Manual macOS installation paths</strong></summary>

Copy `Build/DICTS/dicts/fa_IR` and `Build/MUI/mui-wps12/fa_IR` into the user WPS container (preserves Mac App Store code signing):
```bash
BASE="$HOME/Library/Containers/com.kingsoft.wpsoffice.mac/Data/Library/Application Support/Kingsoft/office6"
mkdir -p "$BASE/dicts/spellcheck" "$BASE/mui"
cp -R Build/DICTS/dicts/fa_IR "$BASE/dicts/spellcheck/fa_IR"
cp -R Build/MUI/mui-wps12/fa_IR "$BASE/mui/fa_IR"
```

</details>

---

## Switch WPS to Persian: Step-by-Step

There are two ways to switch the WPS interface to Persian. Close WPS completely before you start.

**Way 1: let the installer switch it.** This does not depend on the language list inside WPS.

- **Linux** (add `--user-only` after `-s --` for Flatpak or Snap):
  ```bash
  curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --set-ui-persian
  ```
- **Windows** (PowerShell):
  ```powershell
  $env:WPS_SET_UI_PERSIAN="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
  ```

**Way 2: choose it inside WPS.** Install the pack, open WPS, then:

1. Click the settings icon at the top right (a globe icon in WPS 11).
2. Click **Switch Language**. Some versions have it under **Settings → Language** instead.
3. Select **`فارسی (ایران)`**, click **Switch**, then **Restart**.

**Does `فارسی (ایران)` appear in the list?**

| System | In the list? | What to do |
| :--- | :--- | :--- |
| **Linux Flatpak** | Yes, tested on WPS 12.1.2 | Way 1 or Way 2. The entry in the list needs one install without `--user-only` (asks for `sudo`) |
| **Linux DEB / RPM / Arch** | Expected. Tested only in a simulated install of WPS 12.1.2 | Way 1 or Way 2 (asks for `sudo`) |
| **Linux Snap** | No, the Snap package cannot be modified | Way 1 |
| **Windows** | Not confirmed yet | Try Way 2. If Persian is missing, use Way 1 |
| **macOS** | Not confirmed yet | Try Way 2. The installer has no automatic switch on macOS |

**Persian is not in the list?**

1. Close every WPS window (and the tray icon on Windows), then open WPS again.
2. Run the installer again. A WPS update replaces the files it added.
3. Still missing? Use Way 1 on Linux or Windows.

**Help us complete this table:** if you use Windows, macOS, DEB, RPM or Arch, please [open an issue](https://github.com/rozbh/wps-office-persian/issues) with your system, your WPS version (settings icon → **About WPS Office**) and whether `فارسی (ایران)` appeared.

---

## How to Enable Persian Spell Check, UI & RTL Inside WPS Office

1. **Fully restart WPS Office** (exit tray icon on Windows / `Cmd + Q` on macOS / close all windows on Linux) and create a **New Blank Document** (`سند خالی جدید`).
2. **Enable Persian Spell Check:** Go to **Review** (`بازبینی`) → **Spell Check ⌵** (`بررسی املا ⌵`) → **Set Spell Check Language** (`تنظیم زبان`) → select **`فارسی (ایران)` / `Persian (Iran)`** → click **Set As Default** (`تنظیم به‌عنوان پیش‌فرض`) → **OK**.
3. **Check the status bar:** In the bottom-left corner of WPS Writer, ensure **Spell Check** is **Enabled**. Test with `سلام` / `کتاب‌ها` (valid) and `سلاام` / `کتتاب` (red underline + Persian suggestions).
4. **Switch UI Language (Optional):**
   - Follow [Switch WPS to Persian: Step-by-Step](#switch-wps-to-persian-step-by-step).
   - **Keep English UI + Persian Spell Check:** Install with `--dict-only` / `-DictOnly` and complete Step 2 above.
5. **RTL & Persian Half-Space (`نیم‌فاصله / ZWNJ`):**
   - Use the **Right-to-Left** button on the **Home** tab (`Ctrl + Right Shift`). With `fa_IR` MUI installed, new documents default to **A4 RTL (`fa-IR`)** automatically.
   - Type half-space (ZWNJ) with **`Shift + Space`** (or `Ctrl + Shift + 2` on Windows) for accurate Persian morphology and spell checking (`می‌روم`, `کتاب‌ها`, `خانه‌ای`).
   - **Recommended Persian fonts:** [Vazirmatn](https://github.com/rastikerdar/vazirmatn), B Nazanin, B Roya, B Titr, and Tahoma.

---

<div dir="rtl">

## راهنمای سریع فارسی (Persian Quick Start)

نصب و به‌روزرسانی سریع **فارسی‌ساز و غلط‌گیر املایی فارسی WPS Office** فقط با **یک دستور** (دانلود بسته ۲ مگابایتی فارسی + بررسی امنیتی SHA-256، بدون نیاز به `git clone`):

**لینوکس (اوبونتو، دبیان، فدورا، آرچ، Flathub Flatpak و Snap):**

</div>

<div dir="ltr">

```bash
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --set-ui-persian
```

</div>

<div dir="rtl">

**ویندوز ۱۰ و ۱۱ (در PowerShell — نصب کامل + فارسی‌سازی رابط کاربری):**

</div>

<div dir="ltr">

```powershell
$env:WPS_SET_UI_PERSIAN="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
```

</div>

<div dir="rtl">

*(یا فایل [`wps-persian-full-pack.zip`](Build/Persian/wps-persian-full-pack.zip) را استخراج کرده و روی `install_windows.bat` دوبار کلیک کنید.)*

**مک (macOS):**

</div>

<div dir="ltr">

```bash
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash
```

</div>

<div dir="rtl">

پس از نصب، WPS Office را کامل ببندید و دوباره باز کنید؛ سپس در WPS Writer از مسیر **بازبینی (`Review`) ← بررسی املا (`Spell Check ⌵`) ← تنظیم زبان (`Set Language`)** گزینه **فارسی (ایران)** را انتخاب و پیش‌فرض کنید.

📖 **راهنمای کامل و مفصل فارسی:** **[README_FA.md](README_FA.md)**

</div>

---

## Troubleshooting & FAQ

- **Persian letters have misplaced dots or look squished on Linux (`سلام خوبی`):** Linux systems often fall back from `Arial`/`Calibri` to `Noto Sans Arabic` / `Noto Naskh Arabic` variable fonts (`[wght]`), which use OpenType GPOS-decomposed dot marks that WPS Writer misaligns. Running `install_linux.sh` automatically installs `99-wps-persian-fonts.conf` to prefer precomposed Persian fonts (**Vazirmatn**, **Droid Arabic Kufi**, **DejaVu Sans**) and updates `Normal.dotm`. Install `vazirmatn` (`sudo dnf install vazirmatn-vf-fonts` / `sudo apt install fonts-vazirmatn`) for the sharpest rendering.
- **Persian appears in "Set Language", but misspelled words aren't underlined:** Confirm **Spell Check** is **Enabled** in the bottom-left status bar, and test in a **new blank document** (text pasted from English documents carries `en-US` language tags — press `Ctrl + A` and re-apply `Persian (Iran)`).
- **Why are a few `WPS AI` ribbon tab buttons still in English/Chinese?** Unlike standard WPS tabs and the floating AI selection toolbar (which use `.qm` files and are translated), WPS 12's `WPS AI` ribbon tab fetches encrypted protobuf labels from Kingsoft's cloud server (`KFpccomb`) and falls back to strings compiled inside `libkwpscopilot.so` / `libkpdfcopilot.so`.
- **How does Persian get into the WPS 12 language list on Linux?** WPS 12.1.2 reads `lang_list.json` but then drops every language missing from its built-in `LangList` allowlist, which does not include `fa_IR`. The installer adds a small library ([source](src/langlist-shim/wps_langlist_fa.c)) that adds `fa_IR` to that one setting. It is loaded only for WPS: through a per-user `flatpak override` on Flatpak, or through one line in the WPS launchers (`/usr/bin/wps`, `et`, `wpp`, `wpspdf`) on DEB/RPM/Arch. `--uninstall` removes it.
- **How do I update to the latest release (or after a WPS / Flatpak app update)?** Re-run the exact same 1-line `curl` / `irm` command and restart WPS Office — when WPS Office or `flatpak update` installs a new upstream build, its `office6` directory is refreshed, so re-running the 1-line installer re-registers `فارسی (ایران)` cleanly while preserving your original backup.
- **What does `--uninstall` revert & are there any side effects?**
  - **Modified during install:** Adds `fa_IR` dictionary/MUI/addon `.qm` directories, atomically configures `fa_IR` in `lang_list.json` and `lang_setting.json` (saving `.backup.fa_IR` or `.created_by_fa_IR` markers), adds `99-wps-persian-fonts.conf` on Linux (rejecting GPOS-broken Noto Arabic variable fonts inside WPS Flatpak/Snap only; host fontconfig only adds fallback aliases), and sets `fa_IR` / LCID `1065` in `Office.conf` or `HKCU\Software\Kingsoft\Office\6.0\Common` (`Language`, `DefaultLanguage`, `Local\UILanguage`) when Persian UI is enabled.
  - **Reverted on `--uninstall` / `$env:WPS_UNINSTALL="1"`:** Deletes all installed `fa_IR` dictionaries, MUI/addon `.qm` files, cached `templates/wps/fa_IR`, `klangfair_1.0.0` language pool, and `99-wps-persian-fonts.conf`; removes or restores `lang_setting.json` and `lang_list.json` (without downgrading if WPS updated in the meantime); and resets WPS UI language back to English (`en_US` / LCID `1033`). Your documents and unrelated WPS preferences are never touched.
- **Export to PDF fails on Debian 12 / Ubuntu 24.04 (`libtiff5`):**
  ```bash
  sudo apt install libtiff6
  sudo ln -s /usr/lib/x86_64-linux-gnu/libtiff.so.6 /usr/lib/x86_64-linux-gnu/libtiff.so.5
  ```

---

## Translator & Build Toolkit (`tools/`)

Pure Python 3 scripts — no Qt `lrelease` required:

```bash
python3 tools/extract_fa_dict.py                                               # Re-extract fa_IR dict from wachin/wps-office-12-language-packs
python3 tools/build_fa_mui.py --out-mui Build/MUI/mui-wps12/fa_IR \
  --base-addons /path/to/office6/addons                                        # Rebuild WPS 12 Persian MUI + addons (auto-detects installed WPS en_US/ar_SA)
python3 tools/qm_tool.py extract Build/MUI/mui/fa_IR src/mui-fa_IR/ts          # Export editable .ts files for Qt Linguist
python3 tools/qm_tool.py compile src/mui-fa_IR/ts Build/MUI/mui/fa_IR          # Compile edited .ts files -> .qm
python3 tools/qm_tool.py verify Build/MUI/mui-wps12/fa_IR                      # Verify compiled .qm binary structure & hashes
python3 tools/package_persian.py                                               # Rebuild Build/Persian/ archives & SHA256SUMS.txt
```

---

## Credits & License

Licensed under the **[Apache License 2.0](LICENSE)**.

- **Persian (`fa_IR`) Spell Check Dictionary:** [Lilak Persian Spell Checking Dictionary](https://github.com/b00f/lilak) (Apache-2.0), extracted from [`wachin/libreoffice-dictionaries-collection/dicts/dict-fa`](https://github.com/wachin/libreoffice-dictionaries-collection/tree/main/dicts/dict-fa) via [`wachin/wps-office-12-language-packs`](https://github.com/wachin/wps-office-12-language-packs).
- **Upstream Multi-Language Projects:** [`wachin/wps-office-all-mui-win-language`](https://github.com/wachin/wps-office-all-mui-win-language) and [`wachin/wps-office-12-language-packs`](https://github.com/wachin/wps-office-12-language-packs).

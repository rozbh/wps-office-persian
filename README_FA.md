# پشتیبانی کامل زبان فارسی (`fa_IR`) و بررسی املا در WPS Office (لینوکس، ویندوز و مک)

این مخزن (بر پایهٔ `wps-office-all-mui-win-language`) پشتیبانی کامل **زبان فارسی (`fa_IR`)** و **بررسی املا (Spell Check)** را برای **WPS Office** در همه پلتفرم‌ها (**لینوکس WPS 11 و WPS 12، ویندوز و macOS**) فراهم می‌کند.

---

## این بسته شامل چیست؟

1. **واژه‌نامه بررسی املا فارسی (`Build/DICTS/dicts/fa_IR`)**
   - استخراج و تبدیل‌شده از زیرماژول مخزن [wachin/wps-office-12-language-packs](https://github.com/wachin/wps-office-12-language-packs) (`libreoffice-dictionaries-collection/dicts/dict-fa`، مبتنی بر پروژه متن‌باز **Lilak** با مجوز Apache-2.0).
   - دارای کدگذاری استاندارد **`SET UTF-8`** و **۱۰۴٬۰۲۴ ریشه واژگانی** همراه با قواعد صرفی زبان فارسی و پشتیبانی از نیم‌فاصله (ZWNJ).
   - قابل بازتولید در هر زمان با دستور:
     ```bash
     python3 tools/extract_fa_dict.py
     ```

2. **بسته رابط کاربری و بومی‌سازی فارسی (`Build/MUI/mui/fa_IR`)**
   - `lang.conf` و نماد پرچم `fa_IR.png` با کد زبان `fa_IR` و LCID ویندوز/WPS برابر **`1065`**.
   - قالب پیش‌فرض راست‌به‌چپ (`templates/Normal.dotm`) با اندازه کاغذ **A4** و تنظیم `<w:bidi/>` و `w:bidi="fa-IR"` برای تشخیص خودکار املای فارسی.
   - تنظیمات `l10n/` سازگار با فارسی (واحد اندازه‌گیری سانتی‌متر `cm` و گیومه فارسی `«»`).
   - بیش از **۱۶٬۳۰۰ رشته رابط کاربری، پنجره‌های اعلان (Popup) و توضیحات دکمه‌ها (Tooltips) ترجمه‌شده به فارسی** در WPS 11 (۱۶ ماژول `.qm`) و WPS 12 (۲۳ ماژول اصلی + ۶۵ افزونه شامل صفحه اصلی، Writer، Sheets، Presentation و PDF) هماهنگ با اصطلاحات فارسی LibreOffice و Microsoft Office. رشته‌های ترجمه‌نشده به‌صورت خودکار به انگلیسی سالم (`en_US`) بازگشت می‌یابند.

3. **اصلاح انتخاب‌گر زبان (`Fix-language-selector/`)**
   - `lang_list_community.json` برای **WPS Office 11** (شامل ورودی فارسی `fa_IR`).
   - `lang_list_wps12.json` برای **WPS Office 12** (شامل `fa_IR` / `klangfair`).
   - `Office.conf.fa_IR` نمونه پیکربندی برای **WPS Office 12 لینوکس** (`languages=fa_IR`, `DefaultLanguage=1065`, `UILanguage=1065`).

4. **بسته‌های مستقل فارسی (`Build/Persian/`)**
   - `wps-persian-dict-fa_IR.zip` / `.tar.xz` (فقط بررسی املا)
   - `wps-persian-mui-fa_IR.zip` / `.tar.xz` (فقط بسته زبان MUI)
   - `wps-persian-full-pack.zip` / `.tar.xz` (بسته کامل فارسی + تنظیمات انتخاب‌گر زبان)
   - `SHA256SUMS.txt` (کدهای صحت‌سنجی SHA-256)

---

## نصب سریع تک‌خطی در همه پلتفرم‌ها (بدون نیاز به دانلود کل مخزن)

### ۱) لینوکس (WPS Office 11، WPS Office 12، Flathub Flatpak و Snap)

ابتدا WPS Office را حداقل یک‌بار باز و بسته کنید تا پوشه‌های تنظیمات ایجاد شوند، سپس فقط این یک دستور را در ترمینال اجرا کنید (بسته ۲ مگابایتی فارسی را دانلود، SHA-256 آن را بررسی و نصب می‌کند):

```bash
# نصب کامل (بررسی املا + بسته زبان فارسی WPS 11/12 + فعال‌سازی رابط فارسی در Office.conf):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --set-ui-persian

# نصب برای نسخه Flathub / بدون نیاز به sudo:
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --user-only --set-ui-persian

# فقط نصب بررسی املا فارسی (حفظ رابط کاربری انگلیسی):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --dict-only

# حذف نصب و بازگردانی فایل‌های پشتیبان:
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --uninstall
```

*(در حالت آفلاین: فایل `Build/Persian/wps-persian-full-pack.tar.xz` را استخراج کرده و `./install_linux.sh --set-ui-persian` را اجرا کنید.)*

> **نکته برای WPS Office 12 روی لینوکس:** اگر پس از نصب کامل، بررسی املا در یک سند جدید فعال نشد، از منوی **بازبینی (Review) ← بررسی املا (Spell Check) ← تنظیم زبان (Set Language)** گزینه **فارسی (ایران) / Persian (Iran)** را انتخاب کرده و روی **پیش‌فرض (Change Default)** کلیک کنید.

---

### ۲) ویندوز (Windows 10 / 11)

- **روش تک‌خطی PowerShell (بدون نیاز به کلون):**
  ```powershell
  # نصب کامل (بررسی املا + بسته زبان فارسی WPS 11/12)
  irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex

  # فقط نصب بررسی املا فارسی (رابط انگلیسی)
  $env:WPS_DICT_ONLY="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex

  # حذف نصب
  $env:WPS_UNINSTALL="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
  ```
- **روش گرافیکی آفلاین:** فایل `Build/Persian/wps-persian-full-pack.zip` را دانلود و استخراج کرده و روی **`install_windows.bat`** دوبار کلیک کنید.

اسکریپت به‌صورت خودکار مسیرهای `%LOCALAPPDATA%\Kingsoft\WPS Office\<version>\office6`، `%APPDATA%\Kingsoft\office6` و `Program Files` را شناسایی می‌کند.

---

### ۳) مک (macOS)

```bash
# نصب کامل تک‌خطی (بررسی املا + بسته زبان فارسی):
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash

# فقط نصب بررسی املا فارسی:
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash -s -- --dict-only

# حذف نصب:
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash -s -- --uninstall
```

پس از نصب، برنامه WPS Office را به‌طور کامل ببندید (`Cmd + Q`) و دوباره باز کنید.

---

## فعال‌سازی بررسی املا فارسی درون WPS Writer

1. WPS Office را به‌طور کامل ببندید و دوباره باز کنید.
2. یک سند جدید ایجاد کنید و به زبانه **بازبینی (Review)** بروید.
3. روی فلش کنار **بررسی املا (Spell Check ⌵)** کلیک کرده و **تنظیم زبان (Set Spell Check Language)** را بزنید.
4. **فارسی (ایران)** (`Persian (Iran)`) را انتخاب کنید و در صورت تمایل **تنظیم به‌عنوان پیش‌فرض (Set As Default)** را بزنید.
5. مطمئن شوید گزینه بررسی املا در نوار وضعیت پایین صفحه فعال (`Enabled`) باشد.

---

## فونت‌های پیشنهادی فارسی

برای نمایش و چاپ استاندارد متون فارسی در WPS Office، نصب فونت‌های زیر توصیه می‌شود:
- **Vazirmatn** (وزیرمتن — آزاد و استاندارد برای نمایشگر و چاپ)
- **B Nazanin / B Roya / B Titr** (برای سازگاری با اسناد اداری و دانشگاهی ایران)
- **Tahoma** (پیش‌فرض سازگار در ویندوز و لینوکس)

---

## مشارکت در تکمیل ترجمه فارسی رابط کاربری (`.ts` / `.qm`)

ابزار پایتون بدون وابستگی `tools/qm_tool.py` در این مخزن قرار دارد (نیازی به نصب `lrelease` ندارد):

```bash
# ۱) استخراج همه فایل‌های .qm به .ts قابل ویرایش در Qt Linguist
python3 tools/qm_tool.py extract Build/MUI/mui/fa_IR src/mui-fa_IR/ts --language fa_IR

# ۲) یا افزودن ترجمه‌های جدید به src/mui-fa_IR/glossary_fa_IR.json و ساخت مجدد کل بسته MUI
python3 tools/build_fa_mui.py --export-ts

# ۳) کامپایل فایل‌های ویرایش‌شده .ts به .qm
python3 tools/qm_tool.py compile src/mui-fa_IR/ts Build/MUI/mui/fa_IR

# ۴) بررسی صحت باینری و آمار درصد ترجمه
python3 tools/qm_tool.py verify Build/MUI/mui/fa_IR
python3 tools/qm_tool.py stats Build/MUI/mui/fa_IR

# ۵) بازسازی تمام بسته‌های فشرده فارسی در Build/Persian/
python3 tools/package_persian.py
```

---

## منابع و مجوزها

- **واژه‌نامه املایی فارسی (`fa_IR`):** پروژه [Lilak](https://github.com/b00f/lilak) (مجوز Apache 2.0)، استخراج‌شده از زیرماژول `libreoffice-dictionaries-collection` در [wachin/wps-office-12-language-packs](https://github.com/wachin/wps-office-12-language-packs).
- **مخزن اصلی:** [wachin/wps-office-all-mui-win-language](https://github.com/wachin/wps-office-all-mui-win-language).

<div dir="rtl">

# پشتیبانی کامل زبان فارسی (`fa_IR`) و بررسی املا در WPS Office (لینوکس، ویندوز و مک)

**[English README](README.md)** · **فارسی**

این مخزن (بر پایهٔ `wps-office-all-mui-win-language`) پشتیبانی کامل **زبان فارسی (`fa_IR`)**، **راست‌به‌چپ (RTL)** و **غلط‌گیر املایی فارسی (Spell Check)** را برای **WPS Office** در همه پلتفرم‌ها (**لینوکس WPS 11 و WPS 12، Flathub Flatpak، Snap، ویندوز و macOS**) فراهم می‌کند.

---

## این بسته شامل چیست؟

1. **واژه‌نامه بررسی املا فارسی (`Build/DICTS/dicts/fa_IR`)**
   - استخراج و تبدیل‌شده از زیرماژول مخزن [wachin/wps-office-12-language-packs](https://github.com/wachin/wps-office-12-language-packs) (`libreoffice-dictionaries-collection/dicts/dict-fa`، مبتنی بر پروژه متن‌باز **Lilak** با مجوز Apache-2.0).
   - دارای کدگذاری استاندارد `SET UTF-8` و **۱۰۴٬۰۲۴ ریشه واژگانی** همراه با قواعد صرفی زبان فارسی و پشتیبانی از نیم‌فاصله (ZWNJ).
2. **بسته رابط کاربری و بومی‌سازی فارسی (`Build/MUI/mui/fa_IR` و `Build/MUI/mui-wps12/`)**
   - `lang.conf` و نماد پرچم با کد زبان `fa_IR` و LCID برابر **`1065`**.
   - قالب پیش‌فرض راست‌به‌چپ (`templates/Normal.dotm`) با اندازه کاغذ **A4**، جهت RTL و زبان `fa-IR` برای تشخیص خودکار املای فارسی.
   - تنظیمات `l10n/` سازگار با فارسی (واحد اندازه‌گیری سانتی‌متر `cm` و گیومه فارسی `«»`) و اصلاح فونت فارسی در لینوکس برای جلوگیری از به‌هم‌ریختگی نقطه‌های فونت‌های متغیر `Noto Arabic`.
   - بیش از **۱۶٬۵۰۰ رشته رابط کاربری، پنجره‌های اعلان (Popup)، نوار شناور هوش مصنوعی و توضیحات دکمه‌ها (Tooltips)** ترجمه‌شده به فارسی در WPS 11 (۱۶ ماژول `.qm`) و WPS 12 (۲۳ ماژول اصلی + ۶۵ افزونه شامل صفحه اصلی، Writer، Sheets، Presentation و PDF) هماهنگ با اصطلاحات فارسی LibreOffice و Microsoft Office.
3. **اصلاح انتخاب‌گر زبان (`Fix-language-selector/`)**
   - `lang_list_community.json` برای **WPS Office 11**، فایل‌های `lang_list_wps12.json` و `lang_setting_wps12.json` برای **WPS Office 12** و نمونه پیکربندی `Office.conf.fa_IR`.
4. **بسته‌های مستقل فارسی (`Build/Persian/`)**
   - [`wps-persian-full-pack.zip`](Build/Persian/wps-persian-full-pack.zip) · [`.tar.xz`](Build/Persian/wps-persian-full-pack.tar.xz) (بسته کامل فارسی + نصب‌کننده‌ها)
   - [`wps-persian-dict-fa_IR.zip`](Build/Persian/wps-persian-dict-fa_IR.zip) · [`.tar.xz`](Build/Persian/wps-persian-dict-fa_IR.tar.xz) (فقط بررسی املا)
   - [`wps-persian-mui-wps12-fa_IR.zip`](Build/Persian/wps-persian-mui-wps12-fa_IR.zip) · [`.tar.xz`](Build/Persian/wps-persian-mui-wps12-fa_IR.tar.xz) (بسته زبان WPS 12)
   - [`wps-persian-mui-fa_IR.zip`](Build/Persian/wps-persian-mui-fa_IR.zip) · [`.tar.xz`](Build/Persian/wps-persian-mui-fa_IR.tar.xz) (بسته زبان WPS 11)
   - [`SHA256SUMS.txt`](Build/Persian/SHA256SUMS.txt) (کدهای صحت‌سنجی SHA-256)

---

## نصب سریع تک‌خطی در همه پلتفرم‌ها

> **پیش‌نیاز:** ابتدا WPS Office را حداقل یک‌بار باز کرده و به‌طور کامل ببندید تا پوشه‌های تنظیمات ایجاد شوند. نصب‌کننده فقط بسته ۲ مگابایتی فارسی را دانلود، کد SHA-256 آن را بررسی و نصب می‌کند (نیازی به `git clone` نیست).

### ۱) لینوکس (WPS 11، WPS 12، Flathub Flatpak و Snap)

**نصب کامل** (بررسی املا + بسته زبان فارسی WPS 11/12 + فعال‌سازی رابط فارسی در `Office.conf`):

</div>

<div dir="ltr">

```bash
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --set-ui-persian
```

</div>

<div dir="rtl">

**نصب برای نسخه Flathub / کاربری (بدون نیاز به `sudo`):**

</div>

<div dir="ltr">

```bash
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --user-only --set-ui-persian
```

</div>

<div dir="rtl">

**فقط نصب بررسی املا فارسی (حفظ رابط کاربری انگلیسی):**

</div>

<div dir="ltr">

```bash
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --dict-only
```

</div>

<div dir="rtl">

**حذف کامل و بازگردانی WPS به انگلیسی:**

</div>

<div dir="ltr">

```bash
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --uninstall
```

</div>

<div dir="rtl">

*(در حالت آفلاین: فایل [`wps-persian-full-pack.tar.xz`](Build/Persian/wps-persian-full-pack.tar.xz) را استخراج کرده و `./install_linux.sh --set-ui-persian` را اجرا کنید.)*

---

### ۲) ویندوز (Windows 10 / 11)

WPS Office را کامل ببندید (از جمله آیکون کنار ساعت) و دستور دلخواه را در **PowerShell** اجرا کنید:

**نصب کامل + فارسی‌سازی خودکار رابط کاربری** (بررسی املا + بسته زبان فارسی WPS 11/12):

</div>

<div dir="ltr">

```powershell
$env:WPS_SET_UI_PERSIAN="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
```

</div>

<div dir="rtl">

**نصب کامل بدون تغییر زبان فعلی منوها:**

</div>

<div dir="ltr">

```powershell
irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
```

</div>

<div dir="rtl">

**فقط نصب بررسی املا فارسی (حفظ رابط انگلیسی):**

</div>

<div dir="ltr">

```powershell
$env:WPS_DICT_ONLY="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
```

</div>

<div dir="rtl">

**حذف نصب:**

</div>

<div dir="ltr">

```powershell
$env:WPS_UNINSTALL="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
```

</div>

<div dir="rtl">

*(روش گرافیکی آفلاین: فایل [`wps-persian-full-pack.zip`](Build/Persian/wps-persian-full-pack.zip) را استخراج کرده و روی **`install_windows.bat`** دوبار کلیک کنید. اسکریپت به‌صورت خودکار مسیرهای `%LOCALAPPDATA%\Kingsoft\WPS Office\<version>\office6`، `%APPDATA%\Kingsoft\office6` و `Program Files` را شناسایی می‌کند.)*

---

### ۳) مک (macOS)

ابتدا WPS Office را کامل ببندید (`Cmd + Q`) و سپس دستور دلخواه را در Terminal اجرا کنید:

**نصب کامل** (بررسی املا + بسته زبان فارسی):

</div>

<div dir="ltr">

```bash
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash
```

</div>

<div dir="rtl">

**فقط نصب بررسی املا فارسی:**

</div>

<div dir="ltr">

```bash
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash -s -- --dict-only
```

</div>

<div dir="rtl">

**حذف نصب:**

</div>

<div dir="ltr">

```bash
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_macos.sh | bash -s -- --uninstall
```

</div>

<div dir="rtl">

---

<a id="switch-to-persian"></a>

## راهنمای گام‌به‌گام تغییر زبان WPS به فارسی

برای فارسی کردن منوهای WPS دو روش وجود دارد. پیش از شروع، WPS را کامل ببندید.

**روش ۱: تغییر زبان با نصب‌کننده.** این روش به فهرست زبان‌های داخل WPS وابسته نیست.

- **لینوکس** (برای Flatpak یا Snap، گزینه `--user-only` را بعد از `-s --` اضافه کنید):

</div>

```bash
curl -fsSL https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_linux.sh | bash -s -- --set-ui-persian
```

<div dir="rtl">

- **ویندوز** (PowerShell):

</div>

```powershell
$env:WPS_SET_UI_PERSIAN="1"; irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
```

<div dir="rtl">

**روش ۲: انتخاب از داخل WPS.** بسته را نصب کنید، WPS را باز کنید و سپس:

1. روی آیکون تنظیمات در بالا-راست کلیک کنید (در WPS 11 آیکون کره زمین).
2. گزینه **`Switch Language`** را بزنید. در بعضی نسخه‌ها این گزینه در **`Settings` ← `Language`** است.
3. **`فارسی (ایران)`** را انتخاب کنید، **`Switch`** و بعد **`Restart`** را بزنید.

**آیا «فارسی (ایران)» در فهرست دیده می‌شود؟**

| سیستم | در فهرست هست؟ | چه کار کنیم؟ |
| :--- | :--- | :--- |
| **لینوکس Flatpak** | بله، روی WPS 12.1.2 آزمایش شده | روش ۱ یا ۲. برای دیده شدن در فهرست، یک بار بدون `--user-only` نصب کنید (رمز `sudo` می‌خواهد) |
| **لینوکس DEB / RPM / Arch** | انتظار می‌رود باشد؛ فقط در نصب شبیه‌سازی‌شده WPS 12.1.2 آزمایش شده | روش ۱ یا ۲ (رمز `sudo` می‌خواهد) |
| **لینوکس Snap** | خیر، بسته Snap قابل تغییر نیست | روش ۱ |
| **ویندوز** | هنوز تأیید نشده | روش ۲ را امتحان کنید؛ اگر فارسی نبود، روش ۱ |
| **مک** | هنوز تأیید نشده | روش ۲ را امتحان کنید. نصب‌کننده مک تغییر خودکار زبان ندارد |

**فارسی در فهرست نیست؟**

1. همه پنجره‌های WPS (و در ویندوز آیکون کنار ساعت) را ببندید و دوباره WPS را باز کنید.
2. نصب‌کننده را دوباره اجرا کنید؛ به‌روزرسانی WPS فایل‌های اضافه‌شده را جایگزین می‌کند.
3. اگر باز هم نبود، در لینوکس یا ویندوز از روش ۱ استفاده کنید.

**به کامل شدن این جدول کمک کنید:** اگر از ویندوز، مک، DEB، RPM یا Arch استفاده می‌کنید، لطفاً در [بخش Issues](https://github.com/rozbh/wps-office-persian/issues) سیستم، نسخه WPS (آیکون تنظیمات ← **`About WPS Office`**) و دیده شدن یا نشدن «فارسی (ایران)» را بنویسید.

---

## فعال‌سازی بررسی املا فارسی درون WPS Writer

1. WPS Office را به‌طور کامل ببندید و دوباره باز کنید.
2. یک سند جدید ایجاد کنید و به زبانه **بازبینی (`Review`)** بروید.
3. روی فلش کنار **بررسی املا (`Spell Check ⌵`)** کلیک کرده و **تنظیم زبان (`Set Spell Check Language`)** را بزنید.
4. **فارسی (ایران)** (`Persian (Iran)`) را انتخاب کنید و در صورت تمایل **تنظیم به‌عنوان پیش‌فرض (`Set As Default`)** را بزنید.
5. مطمئن شوید گزینه بررسی املا در نوار وضعیت پایین صفحه فعال (`Enabled`) باشد.
6. برای تغییر زبان منوها، [راهنمای گام‌به‌گام تغییر زبان](#switch-to-persian) را ببینید.

---

## حذف کامل و بررسی اثرات جانبی (Uninstall & Side Effects)

- **تغییرات هنگام نصب:** افزودن پوشه‌های دیکشنری و ترجمه `fa_IR`، ثبت امن گزینه `فارسی (ایران)` در فایل‌های `lang_list.json` و `lang_setting.json` همراه با نگهداری نسخه پشتیبان (`.backup.fa_IR` / `.created_by_fa_IR`)، افزودن تنظیم فونت `99-wps-persian-fonts.conf` در لینوکس برای رفع مشکل نقطه‌های فارسی (محدودسازی فونت متغیر Noto Arabic فقط درون محیط ایزوله WPS Flatpak/Snap اعمال می‌شود و روی سایر برنامه‌های سیستم اثری ندارد)، و تنظیم کلید زبان `fa_IR` / `1065` در `Office.conf` یا رجیستری کاربر (`HKCU`) در صورت فعال‌سازی رابط فارسی.
- **بازگشت کامل با `--uninstall` یا `$env:WPS_UNINSTALL="1"`:** تمام فایل‌های دیکشنری، ترجمه‌های `.qm`، قالب کش‌شده `Normal.dotm`، تنظیم فونت WPS و گزینه `فارسی (ایران)` از فهرست زبان‌ها کاملاً حذف شده، وضعیت اصلی `lang_list.json` و `lang_setting.json` بازیابی می‌شود و زبان برنامه به انگلیسی (`en_US` / `1033`) برمی‌گردد؛ بدون آنکه اسناد یا سایر تنظیمات شخصی شما تغییر کند.
- **نکته پس از آپدیت WPS یا `flatpak update`:** در صورت به‌روزرسانی خود برنامه WPS Office، پوشه `office6` برنامه نوسازی می‌شود؛ کافی است همان دستور یک‌خطی نصب را دوباره اجرا کنید تا `فارسی (ایران)` مجدداً به فهرست زبان‌ها اضافه شود.

---

## فونت‌های پیشنهادی فارسی

برای نمایش و چاپ استاندارد متون فارسی در WPS Office، نصب فونت‌های زیر توصیه می‌شود:

- **Vazirmatn** (وزیرمتن — آزاد و استاندارد برای نمایشگر و چاپ)
- **B Nazanin / B Roya / B Titr** (برای سازگاری با اسناد اداری و دانشگاهی ایران)
- **Tahoma** (پیش‌فرض سازگار در ویندوز و لینوکس)

---

## مشارکت در تکمیل ترجمه فارسی رابط کاربری (`.ts` / `.qm`)

ابزار پایتون بدون وابستگی [`tools/qm_tool.py`](tools/qm_tool.py) در این مخزن قرار دارد (نیازی به نصب `lrelease` ندارد):

**۱) بازتولید واژه‌نامه فارسی از مخزن مرجع:**

</div>

<div dir="ltr">

```bash
python3 tools/extract_fa_dict.py
```

</div>

<div dir="rtl">

**۲) استخراج فایل‌های `.qm` به `.ts` قابل ویرایش در Qt Linguist:**

</div>

<div dir="ltr">

```bash
python3 tools/qm_tool.py extract Build/MUI/mui/fa_IR src/mui-fa_IR/ts --language fa_IR
```

</div>

<div dir="rtl">

**۳) ساخت مجدد بسته فارسی WPS 12 از فایل واژه‌نامه [`src/mui-fa_IR/glossary_fa_IR.json`](src/mui-fa_IR/glossary_fa_IR.json):**

</div>

<div dir="ltr">

```bash
python3 tools/build_fa_mui.py \
  --base-mui /path/to/office6/mui/en_US \
  --rtl-template-mui /path/to/office6/mui/ar_SA \
  --out-mui Build/MUI/mui-wps12/fa_IR \
  --base-addons /path/to/office6/addons
```

</div>

<div dir="rtl">

**۴) کامپایل `.ts` به `.qm`، بررسی صحت باینری و بازسازی بسته‌های `Build/Persian/`:**

</div>

<div dir="ltr">

```bash
python3 tools/qm_tool.py compile src/mui-fa_IR/ts Build/MUI/mui/fa_IR
python3 tools/qm_tool.py verify Build/MUI/mui-wps12/fa_IR
python3 tools/package_persian.py
```

</div>

<div dir="rtl">

---

## منابع و مجوزها

این پروژه تحت مجوز **[Apache License 2.0](LICENSE)** منتشر شده است.

- **واژه‌نامه املایی فارسی (`fa_IR`):** پروژه [Lilak](https://github.com/b00f/lilak) (مجوز Apache 2.0)، استخراج‌شده از زیرماژول `libreoffice-dictionaries-collection` در [wachin/wps-office-12-language-packs](https://github.com/wachin/wps-office-12-language-packs).
- **مخازن پایه چندزبانه:** [wachin/wps-office-all-mui-win-language](https://github.com/wachin/wps-office-all-mui-win-language) و [wachin/wps-office-12-language-packs](https://github.com/wachin/wps-office-12-language-packs).

</div>

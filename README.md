# Videotion 🎬

**زیرنویس هوشمند و کلمهبهکلمه برای ویدیو — مخصوص Termux (Android aarch64)**

Videotion شامل بستهٔ `subflow` است: یک ابزار خط فرمانی که بر پایهٔ **ffmpeg** و **whisper.cpp** ساخته شده و میتواند از روی گفتار،subtitle فارسی (و ۹۸ زبان دیگر) بسازد و دقیقاً همزمان با صدا، کلمهبهکلمه داخل تصویر چاپ کند.

> 💯 کاملاً رایگان و متنباز (open-source). بدون API پولی، بدون سرویس خارجی. بعد از دانلود مدل، آفلاین کار میکند.

---

## نمونه خروجی

نوار فریمها (پیشرفت زیرنویس کلمهبهکلمه در طول ویدیو):

<img src="assets/frames-strip.png" width="100%">

زیرنویس کلمهبهکلمه و همزمان با گفتار — **خروجی واقعی برنامه** (اینجا برای سهولت درقالب GIF، پخش میشود):

<img src="assets/demo.gif" width="100%">

📥 [دانلود ویدیو کامل خروجی (MP4، ۷.۷MB)](https://raw.githubusercontent.com/aishervin/Videotion/main/assets/demo.mp4?download=1)

---

## قابلیتها

### 🎤subtitle و تشخیص گفتار
- **`sync`** —subtitle **کلمهبهکلمه، کاملاً سینک با گفتار** (سوزاندهشده داخل تصویر)
- **`subs`** — تمام مسیر یکجا: صدا ← STT ← SRT ← چسباندن به ویدیو
- **`transcribe`** — فقط تبدیل گفتار به فایل `.srt`
- **`mux`** — اضافه کردن زیرنویس به عنوان track جدا (قابل خاموش/روشن)
- **`burn`** — سوزاندن زیرنویس داخل تصویر (hardsub) با فونت فارسی
- **`extract`** — استخراج صدای 16kHz مونو

### ✂️ ادیت ویدیو
- **`trim`** — برش ویدیو
- **`compress`** — فشردهسازی با x264
- **`resize`** — تغییر سایز

### 🧠 مدلها
- Whisper ggml: `tiny`, `base`, `small`, `medium`, `large-v3`, `large-v3-turbo` و نسخههای quantization
- دانلود عنداللزوم با `subflow model <name>`
- پشتیبانی از ۹۹ زبان از جمله **فارسی (`fa`)**
- تگ زبان استاندارد (`fa` → `fas`, `en` → `eng`, ...)

### 🔧 نگهداری
- **`doctor`** — بررسی سلامت نصب
- **`selftest.sh`** — تست خودکار ۱۳ موردی
- بستهٔ `.deb` با حجم ~1.2MB (مدلها جداگانه دانلود میشوند)

---

## نصب (روی Termux)

### روش سریع — یک خط 🚀

```bash
curl -fsSL https://raw.githubusercontent.com/aishervin/Videotion/main/install.sh | bash
```

### روش دستی

```bash
pkg install -y ffmpeg curl python3
curl -fLO https://raw.githubusercontent.com/aishervin/Videotion/main/packages/subflow_1.0.0_aarch64.deb
dpkg -i subflow_1.0.0_aarch64.deb
```

سپس مدل رو دانلود کن:

```bash
subflow model small      # 465MB، دقت بالا
# یا
subflow model base       # 145MB، سریعتر برای گوشی
```

بررسی:

```bash
subflow doctor
```

---

## استفاده

### ⭐ ساختsubtitle کلمهبهکلمه (همون چیزی که تو عکس بالا میبینی)

```bash
subflow sync film.mp4 -l fa -m small -o film_sync.mp4
```

خروجی:
- `film_sync.mp4` — ویدیو باsubtitle سوزاندهشده
- `film_sync.srt` — فایلsubtitle جدای حاوی ۸+ بلوک زمانبندیشده

اگرtrack جدا میخوای (قابل خاموش کردن):

```bash
subflow sync film.mp4 -l fa -m small --soft -o film_sync_soft.mp4
```

تنظیم فونت و سایز:

```bash
subflow sync film.mp4 -l fa --font "Noto Naskh Arabic" --size 34 -o out.mp4
```

### سایر دستورات

```bash
# subtitle معمولی (یک بلوک)
subflow subs film.mp4 -l fa -m small -o film_fa.mp4

# فقط متن
subflow transcribe film.mp4 -l fa -o film.srt

# چسباندن / سوزاندن فایل SRT موجود
subflow mux film.mp4 film.srt -o out.mp4
subflow burn film.mp4 film.srt -o out.mp4

# ادیت
subflow extract film.mp4 -o audio.wav
subflow trim film.mp4 --start 10 --dur 5 -o cut.mp4
subflow compress film.mp4 -o small.mp4
subflow resize film.mp4 640x360 -o resized.mp4

# مدلها و تست
subflow models
subflow model small
subflow doctor
./selftest.sh
```

---

## مرجع دستورات

| دستور | توضیح |
|-------|-------|
| `sync <video>` | subtitle کلمه به کلمه، سینک با گفتار، داخل تصویر |
| `subs <video>` | استخراج صدا ← STT ← SRT ← چسباندن |
| `transcribe <media>` | گفتار → `.srt` |
| `mux <video> <srt>` | subtitle به عنوان track جدا |
| `burn <video> <srt>` | subtitle داخل تصویر |
| `extract <video>` | صدای 16kHz mono |
| `trim <video> --start S --dur D` | برش |
| `compress <video> [-crf N]` | فشردهسازی |
| `resize <video> WxH` | تغییر سایز |
| `model <name\|list>` | دانلود / لیست مدلها |
| `doctor` | بررسی نصب |
| `version`, `help` | نسخه و راهنما |

**گزینههای مشترک:** `-o/--output`, `-m/--model`, `-l/--lang`, `-t/--threads`

---

## مدلها

| مدل | حجم | توضیح |
|------|-----|-------|
| `tiny` | ~75MB | تست سریع |
| `base` | ~145MB | پیشفرض مناسب گوشی |
| `small` | ~465MB | دقت بالاتر (روی گوشی کندتر) |
| `medium` | ~1.5GB | سنگین |
| `large-v3` | ~3.1GB | سنگین |

مدلها در `~/.subflow/models` ذخیره میشوند. همدیگه رو با `subflow models` ببینی (`*` یعنی دانلود شده).

---

## ساخت بسته از روی سورس

```bash
git clone https://github.com/aishervin/Videotion.git
cd Videotion
bash build.sh
dpkg -i packages/subflow_1.0.0_aarch64.deb
```

`build.sh` از باینریهای ازپیشکامپایلشدهٔ whisper.cpp در `vendor/whisper/bin/` استفاده میکند، پس نیازی به کامپایل مجدد نیست.

---

## ساختار ریپازیتوری

```
Videotion/
├── src/
│   ├── subflow          # CLI اصلی
│   └── sync_srt.py      # تبدیل word-timestamps به SRT
├── vendor/whisper/bin/  # whisper-cli + کتابخانهها (aarch64)
├── DEBIAN/control       # متادیتای بسته
├── packages/            # فایل .deb آماده
├── assets/              # ویدیو و GIF نمونه خروجی
├── install.sh           # نصاب تکدستوره
├── build.sh             # بازسازی .deb
├── selftest.sh          # تست خودکار
└── README.md
```

---

## نکات و محدودیتها

- فقط **Termux / aarch64** پشتیبانی میشود
- رابط گرافیکی ندارد (CLI است)
- مدل `small` روی گوشی حدود ۱۲ برابر زمان واقعی پردازش میکند؛ `base` سریعتر است
- نیازها: `ffmpeg`, `curl`, `python3`

---

## مجوز و اعتبارات

- کد Videotion / subflow: **MIT**
- [whisper.cpp](https://github.com/ggml-org/whisper.cpp): MIT
- [ffmpeg](https://ffmpeg.org/): LGPL/GPL
- فونت فارسی: Noto Naskh Arabic (AOSP)

ساختهشده توسط [@aishervin](https://github.com/aishervin) — ☬SHΞN™

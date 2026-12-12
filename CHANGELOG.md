# Changelog | سجل التغييرات

## 1.1.1

- Installer: quieter output (package-manager output goes to ~/.local/share/quran-player-install.log, `--verbose` shows it); extra audio codecs are installed only when no MP3 decoder is found; non-interactive apt
- Docs: download size (about 1.6 GB) and which systems were actually tested

- المثبّت: مخرجات أهدأ (يُحفظ ناتج مدير الحزم في ~/.local/share/quran-player-install.log ويعرضه الخيار `--verbose`)؛ ولا تُثبَّت مفككات الصوت الإضافية إلا إن لم يوجد مفكك MP3؛ وapt غير تفاعلي
- التوثيق: حجم التنزيل (نحو 1.6 جيجابايت) وبيان الأنظمة التي جُرّبت فعلًا

## 1.1.0

- One-line installer (`get.sh`) and beginner guides (GETTING-STARTED)
- Applications-menu entry; launching the player again opens the running copy's popup
- Fixed an Arabic message in the downloader

- مثبّت بسطر واحد (`get.sh`) وأدلة للمبتدئين (GETTING-STARTED)
- إضافة المشغّل إلى قائمة التطبيقات؛ وتشغيله مرة أخرى يُظهر نافذة النسخة العاملة
- إصلاح رسالة عربية في أداة التنزيل

## 1.0.0

- Tray player with a popup on every monitor, resume-where-you-left-off, seek and volume sliders, search by name or number
- Arabic / English interface with a one-click toggle (right-to-left with tashkeel in Arabic)
- Installer that checks and can install the requirements (dnf, apt, pacman, zypper), with systemd or XDG autostart
- `quran-player-download` fetches the Minshawi Murattal recitation (or another reciter) from mp3quran.net
- Single-instance protection

- مشغّل في الشريط العلوي بنافذة على كل شاشة، ويكمل من حيث توقفت، مع شريطي التقديم والصوت والبحث بالاسم أو الرقم
- واجهة عربية / إنجليزية بزر تبديل (من اليمين إلى اليسار مع التشكيل في العربية)
- مثبّت يفحص المتطلبات ويستطيع تثبيتها (dnf وapt وpacman وzypper)، مع تشغيل تلقائي عبر systemd أو XDG
- الأمر `quran-player-download` ينزّل تلاوة المنشاوي المرتّل (أو قارئًا آخر) من mp3quran.net
- منع تشغيل نسختين معًا

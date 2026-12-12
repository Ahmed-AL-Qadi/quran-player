# تثبيت مشغّل القرآن الكريم

[English](INSTALL.md) | **العربية**

## التثبيت السريع

بسطر واحد (افتح الطرفية والصقه):

    curl -fsSL https://raw.githubusercontent.com/Ahmed-AL-Qadi/quran-player/main/get.sh | bash

أو من نسخة من المستودع:

    git clone https://github.com/Ahmed-AL-Qadi/quran-player.git
    cd quran-player
    ./install.sh

ما يفعله المثبّت:

1. يفحص المتطلبات، ويثبّت الناقص منها بمدير الحزم عندك بعد موافقتك (ولا يستخدم `sudo` إلا لذلك)؛
2. يثبّت المشغّل في `~/.local/bin` ويشغّله عند تسجيل الدخول (خدمة systemd للمستخدم، أو ملف autostart في الأنظمة التي لا تحتوي systemd)؛
3. يعرض عليك تنزيل تلاوة المنشاوي المرتّل لتعمل الأداة فورًا.

الخيارات: `-y/--yes` (الموافقة على كل شيء)، `--no-deps`، `--no-audio`، `--english-only`، `--verbose` (يعرض ناتج مدير الحزم، وإلا فيُحفظ في `~/.local/share/quran-player-install.log`). ويمكن تشغيله مرة أخرى بأمان بعد أي تحديث.

## الأنظمة المدعومة

| العائلة | مدير الحزم | الحالة |
| --- | --- | --- |
| Fedora (وRHEL وRocky وAlma) | `dnf` | جُرّب Fedora Workstation 44 (GNOME)، والبقية بأفضل جهد |
| Debian وUbuntu وLinux Mint وPop!_OS وelementary وZorin وMX ومشتقاتها | `apt` | حاوية Ubuntu 24.04: عمل المثبّت وبدأ المشغّل دون واجهة حقيقية وتأكّد فك ترميز MP3؛ والاستخدام على سطح المكتب لم يُختبر |
| Arch وManjaro وEndeavourOS ومشتقاتها | `pacman` | حاوية Arch Linux: عمل المثبّت وبدأ المشغّل دون واجهة حقيقية وتأكّد فك ترميز MP3؛ والاستخدام على سطح المكتب لم يُختبر |
| openSUSE Leap / Tumbleweed | `zypper` | حاوية openSUSE Tumbleweed: عمل المثبّت وبدأ المشغّل دون واجهة حقيقية وتأكّد فك ترميز MP3؛ والاستخدام على سطح المكتب لم يُختبر |
| أي توزيعة أخرى | يدويًا | انظر «توزيعات أخرى» |

الأنظمة المعتمدة على الصور (Silverblue وKinoite وBazzite ونحوها): ثبّت الحزم بـ `rpm-ostree` أو شغّل المثبّت داخل toolbox/distrobox. لم تُختبر.

تعمل الأيقونة عبر بروتوكول AppIndicator / StatusNotifier. يحتاج GNOME إلى إضافة AppIndicator (يعرض المثبّت تثبيتها، وUbuntu تأتي بإضافة جاهزة). أما KDE Plasma وCinnamon وXFCE (مع إضافة status notifier) وغيرها مما يدعم StatusNotifier فمن المفترض أن تعمل لكنها لم تُختبر. وبدون systemd يستخدم المثبّت ملف autostart. وخدمة systemd تتطلب الإصدار 240 أو أحدث.

## التثبيت اليدوي

Fedora ومشتقات RHEL:

    sudo dnf install python3 python3-gobject python3-cairo gtk3 gstreamer1 \
      gstreamer1-plugins-base gstreamer1-plugins-good gstreamer1-plugins-ugly-free \
      libappindicator-gtk3
    sudo dnf install gnome-shell-extension-appindicator    # لـ GNOME فقط

إن لم تُوجد الحزمة `libappindicator-gtk3` فاستخدم `libayatana-appindicator-gtk3`.

Debian وUbuntu ومشتقاتهما:

    sudo apt update
    sudo apt install python3 python3-gi python3-gi-cairo gir1.2-gtk-3.0 gir1.2-gstreamer-1.0 \
      gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-plugins-ugly \
      gstreamer1.0-libav gir1.2-ayatanaappindicator3-0.1
    sudo apt install gnome-shell-extension-appindicator    # لـ GNOME فقط، وإن لم تكن هناك إضافة أيقونات مثبّتة

Arch ومشتقاتها:

    sudo pacman -S --needed python python-gobject python-cairo gtk3 gstreamer gst-plugins-base \
      gst-plugins-good gst-plugins-ugly gst-libav libayatana-appindicator
    sudo pacman -S --needed gnome-shell-extension-appindicator    # لـ GNOME فقط

openSUSE:

    sudo zypper install python3 python3-gobject python3-cairo typelib-1_0-Gtk-3_0 \
      typelib-1_0-Gst-1_0 gstreamer-plugins-base gstreamer-plugins-good \
      typelib-1_0-AyatanaAppIndicator3-0_1

في openSUSE تأتي مفككات MP3 (`gstreamer-plugins-ugly` و`gstreamer-plugins-libav`) عادةً من مستودع Packman.

ثم شغّل `./install.sh --no-deps`.

### توزيعات أخرى

ثبّت ما يعادل: Python 3 وPyGObject (وحدة `gi`) وpycairo وGTK 3 مع بياناته (typelib) وGStreamer (إضافتا base وgood مع مفكّك MP3) ومكتبة AppIndicator3 أو AyatanaAppIndicator3 (typelib). وفي GNOME ثبّت أيضًا إضافة AppIndicator. ثم شغّل `./install.sh --no-deps`.

## الملفات الصوتية

لا يتضمن المستودع أي تسجيلات. اختر أحد الطريقتين:

- **التنزيل** (يعرضه المثبّت): الأمر `quran-player-download` ينزّل تلاوة محمد صديق المنشاوي المرتّل من mp3quran.net. وله خيارات أخرى:

      quran-player-download --search alafasy       # قارئ آخر من mp3quran.net
      quran-player-download --only 1,18,112-114    # بعض السور فقط
      quran-player-download --dry-run              # يعرض الحجم دون تنزيل

  اطّلع على شروط الموقع أولًا؛ فالتسجيلات ملك لقرّائها وناشريها.
- **ملفاتك الخاصة:** ضعها في مجلد الصوتيات (`audio_dir` في `~/.config/quran-player/config.json`، والافتراضي `~/.local/share/quran-player/audio`) بأسماء `001.mp3` … `114.mp3` ثم أعد تشغيل المشغّل.

## حل المشكلات

- **لا تظهر الأيقونة (GNOME):** نفّذ `gnome-extensions list --enabled | grep -i indicator`. إن كان الناتج فارغًا فنفّذ `gnome-extensions enable appindicatorsupport@rgcjonas.gmail.com` ثم سجّل الخروج والدخول.
- **لا صوت أو لا تعمل ملفات MP3:** ثبّت إضافات GStreamer المسماة «ugly» و«libav» من توزيعتك.
- **الخط العربي يظهر بشكل سيئ:** ثبّت خطًا عربيًا مثل Noto Naskh Arabic أو Amiri من مدير الحزم.
- **النافذة في مكان غير مناسب:** عدّل `PANEL_OFFSET_X` و`PANEL_OFFSET_Y` في أعلى الملف `~/.local/bin/quran-player`.
- **لمعرفة ما يحدث:** `tail -f ~/.local/share/quran-player.log` أو شغّل `~/.local/bin/quran-player` في طرفية.
- **إعادة التشغيل:** `systemctl --user restart quran-player.service` (أو شغّل `./install.sh` مرة أخرى في الأنظمة بلا systemd).

## الإزالة

    ./uninstall.sh

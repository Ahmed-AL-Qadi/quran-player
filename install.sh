#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin"
UNIT_DIR="$HOME/.config/systemd/user"
CFG_DIR="$HOME/.config/quran-player"
DEFAULT_AUDIO="$HOME/.local/share/quran-player/audio"

say() { printf '%s\n' "$1"; printf '%s\n' "$2"; return 0; }

say "Checking dependencies..." "جارٍ فحص المتطلبات..."
if ! python3 - << 'PY'
import sys
import gi
problems = []
for name, ver in (("Gtk", "3.0"), ("Gdk", "3.0"), ("Gst", "1.0")):
    try:
        gi.require_version(name, ver)
    except ValueError:
        problems.append(f"{name} {ver}")
for name in ("AppIndicator3", "AyatanaAppIndicator3"):
    try:
        gi.require_version(name, "0.1")
        break
    except ValueError:
        continue
else:
    problems.append("AppIndicator3 / AyatanaAppIndicator3")
try:
    import cairo  # noqa: F401
except ImportError:
    problems.append("python cairo bindings")
if not problems:
    from gi.repository import Gst
    Gst.init(None)
    if Gst.ElementFactory.find("playbin") is None:
        problems.append("GStreamer playbin (gst-plugins-base)")
if problems:
    print("Missing: " + ", ".join(problems))
    sys.exit(1)
PY
then
  cat << 'HINT'

Install the missing packages, then run ./install.sh again. Package names
(from memory, check your distro):
  Fedora:        sudo dnf install python3-gobject python3-cairo gtk3 \
                   gstreamer1-plugins-base gstreamer1-plugins-good \
                   libappindicator-gtk3 gnome-shell-extension-appindicator
  Debian/Ubuntu: sudo apt install python3-gi python3-gi-cairo gir1.2-gtk-3.0 \
                   gir1.2-gstreamer-1.0 gstreamer1.0-plugins-base \
                   gstreamer1.0-plugins-good \
                   gir1.2-ayatanaappindicator3-0.1 gnome-shell-extension-appindicator
If MP3 files won't play later, install your distro's MP3-capable GStreamer plugins.
HINT
  exit 1
fi

mkdir -p "$BIN" "$UNIT_DIR" "$CFG_DIR" "$DEFAULT_AUDIO"
install -m 755 "$HERE/src/quran-player" "$BIN/quran-player"
install -m 644 "$HERE/systemd/quran-player.service" "$UNIT_DIR/quran-player.service"

if [ ! -f "$CFG_DIR/config.json" ]; then
  printf '{\n  "audio_dir": "%s"\n}\n' "$DEFAULT_AUDIO" > "$CFG_DIR/config.json"
fi

if systemctl --user daemon-reload 2>/dev/null; then
  systemctl --user enable quran-player.service
  systemctl --user restart quran-player.service
  say "Service started." "تم تشغيل الخدمة."
else
  say "systemd user session not available. Start it manually with: $BIN/quran-player" \
      "جلسة systemd للمستخدم غير متاحة. شغّل البرنامج يدويًا: $BIN/quran-player"
fi

AUDIO_DIR="$(python3 -c 'import json,os,sys; c=json.load(open(sys.argv[1])); print(os.path.expanduser(c.get("audio_dir","")))' "$CFG_DIR/config.json" 2>/dev/null || true)"
[ -n "$AUDIO_DIR" ] || AUDIO_DIR="$DEFAULT_AUDIO"

echo
say "Installed." "تم التثبيت."
say "Audio folder: $AUDIO_DIR" "مجلد الصوتيات: $AUDIO_DIR"
say "Put your own recordings there, named 001.mp3 ... 114.mp3, then run: systemctl --user restart quran-player.service" \
    "ضع تسجيلاتك هناك بأسماء 001.mp3 … 114.mp3 ثم نفّذ: systemctl --user restart quran-player.service"
say "Language: use the EN / ع button in the player (saved in $CFG_DIR/config.json)." \
    "اللغة: استخدم زر EN / ع في المشغّل (تُحفظ في $CFG_DIR/config.json)."
say "No tray icon? Run: gnome-extensions enable appindicatorsupport@rgcjonas.gmail.com  (then log out and back in)" \
    "لا تظهر الأيقونة؟ نفّذ: gnome-extensions enable appindicatorsupport@rgcjonas.gmail.com ثم أعد تسجيل الدخول"

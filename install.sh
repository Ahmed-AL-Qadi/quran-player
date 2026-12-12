#!/usr/bin/env bash
# Quran Player installer. Safe to re-run.
# مثبّت مشغّل القرآن الكريم. يمكن تشغيله أكثر من مرة بأمان.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin"
UNIT_DIR="$HOME/.config/systemd/user"
AUTOSTART_DIR="$HOME/.config/autostart"
CFG_DIR="$HOME/.config/quran-player"
DEFAULT_AUDIO="$HOME/.local/share/quran-player/audio"
LOG="$HOME/.local/share/quran-player.log"
PLAYER_PATTERN='^python3[0-9.]* .*/quran-player$'

ASSUME_YES=0
SKIP_DEPS=0
SKIP_AUDIO=0
ENGLISH_ONLY=0
VERBOSE=0
PKG_LOG="$HOME/.local/share/quran-player-install.log"
USE_SYSTEMD=0
SUDO=""
PM="none"

say() {
  printf '%s\n' "$1"
  if [ "$ENGLISH_ONLY" -eq 0 ] && [ -n "${2:-}" ]; then printf '%s\n' "$2"; fi
  return 0
}

usage() {
  cat << 'USAGE'
Usage: ./install.sh [options]
  -y, --yes        answer yes to every question (installs packages with sudo,
                   downloads the recitation)
      --no-deps    do not try to install system packages
      --no-audio   do not offer to download a recitation
      --english-only   do not print the Arabic lines
      --verbose    show the package manager's output (otherwise it is saved to a log file)
  -h, --help       show this help
USAGE
}

ask() {  # ask "English question" "Arabic question"
  if [ "$ASSUME_YES" -eq 1 ]; then return 0; fi
  if [ ! -t 0 ]; then return 1; fi
  local prompt="$1" reply
  if [ "$ENGLISH_ONLY" -eq 0 ] && [ -n "${2:-}" ]; then prompt="$1 / $2"; fi
  read -r -p "$prompt [Y/n] " reply || return 1
  case "$reply" in
    ""|y|Y|yes|YES|Yes|نعم) return 0 ;;
    *) return 1 ;;
  esac
}

is_gnome() {
  case "${XDG_CURRENT_DESKTOP:-}" in *GNOME*) return 0 ;; *) return 1 ;; esac
}

have_tray_extension() {
  command -v gnome-extensions >/dev/null 2>&1 || return 1
  local all
  all="$(gnome-extensions list 2>/dev/null || true)"
  [[ "${all,,}" == *indicator* ]]
}

enable_tray_extension() {
  is_gnome || return 0
  command -v gnome-extensions >/dev/null 2>&1 || return 0
  local enabled all uuid="" line
  enabled="$(gnome-extensions list --enabled 2>/dev/null || true)"
  if [[ "${enabled,,}" == *indicator* ]]; then return 0; fi
  all="$(gnome-extensions list 2>/dev/null || true)"
  while IFS= read -r line; do
    if [[ "${line,,}" == *indicator* ]]; then uuid="$line"; break; fi
  done <<< "$all"
  if [ -n "$uuid" ] && gnome-extensions enable "$uuid" 2>/dev/null; then
    say "Enabled the tray extension ($uuid). Log out and back in if no icon appears." \
        "تم تفعيل إضافة الأيقونة ($uuid). إن لم تظهر الأيقونة فسجّل الخروج ثم الدخول."
  else
    say "The tray extension could not be enabled yet. Log out and back in, then run: gnome-extensions enable appindicatorsupport@rgcjonas.gmail.com" \
        "تعذّر تفعيل إضافة الأيقونة الآن. سجّل الخروج ثم الدخول ثم نفّذ: gnome-extensions enable appindicatorsupport@rgcjonas.gmail.com"
  fi
}

detect_pm() {
  if [ -e /run/ostree-booted ]; then echo ostree; return; fi
  local pm
  for pm in dnf apt-get pacman zypper; do
    if command -v "$pm" >/dev/null 2>&1; then echo "$pm"; return; fi
  done
  echo none
}

check_deps() {
  command -v python3 >/dev/null 2>&1 || { echo "MISSING: python3"; return 1; }
  python3 - << 'PY'
import sys
try:
    import gi
except ImportError:
    print("MISSING: PyGObject (the python 'gi' module)")
    sys.exit(1)
problems, warnings = [], []
for name, ver in (("Gtk", "3.0"), ("Gdk", "3.0"), ("Gst", "1.0")):
    try:
        gi.require_version(name, ver)
    except ValueError:
        problems.append("%s %s typelib" % (name, ver))
for name in ("AppIndicator3", "AyatanaAppIndicator3"):
    try:
        gi.require_version(name, "0.1")
        break
    except ValueError:
        continue
else:
    problems.append("AppIndicator3 or AyatanaAppIndicator3 typelib")
try:
    import cairo  # noqa: F401
except ImportError:
    problems.append("python cairo bindings (pycairo)")
if not problems:
    try:
        from gi.repository import Gst
        Gst.init(None)
        if Gst.ElementFactory.find("playbin") is None:
            problems.append("GStreamer playbin (gst-plugins-base)")
        elif not any(Gst.ElementFactory.find(n) for n in
                     ("mpg123audiodec", "avdec_mp3", "mad", "flump3dec")):
            warnings.append("no GStreamer MP3 decoder found; MP3 files may not play")
    except Exception as exc:
        problems.append("GStreamer failed to initialise: %s" % exc)
for p in problems:
    print("MISSING:", p)
for w in warnings:
    print("WARNING:", w)
sys.exit(1 if problems else 0)
PY
}

pm_supported() {
  case "$PM" in dnf|apt-get|pacman|zypper) return 0 ;; *) return 1 ;; esac
}

pm_run() {  # run a package-manager command; quiet unless --verbose
  if [ "$VERBOSE" -eq 1 ]; then
    "$@"
  else
    "$@" >> "$PKG_LOG" 2>&1
  fi
}

pm_install() {
  case "$PM" in
    dnf)     pm_run $SUDO dnf install -y "$@" ;;
    apt-get) pm_run $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y "$@" ;;
    pacman)  pm_run $SUDO pacman -S --needed --noconfirm "$@" ;;
    zypper)  pm_run $SUDO zypper --non-interactive install "$@" ;;
    *) return 1 ;;
  esac
}

show_pkg_log_tail() {
  if [ "$VERBOSE" -eq 0 ] && [ -s "$PKG_LOG" ]; then
    echo "--- last lines of $PKG_LOG ---"
    tail -n 15 "$PKG_LOG"
    echo "--------------------------------"
  fi
  return 0
}

install_group() {  # install_group label pkg... (falls back to one package at a time)
  local label="$1" p
  shift
  echo "  installing: $label (this can take a few minutes)..."
  if pm_install "$@"; then return 0; fi
  echo "  '$label' as a group failed; trying packages one by one..."
  for p in "$@"; do
    pm_install "$p" || echo "    skipped (not available): $p"
  done
  return 0
}

install_first() {  # install the first package in the list that works
  local p
  for p in "$@"; do
    echo "  installing: $p ..."
    if pm_install "$p"; then return 0; fi
    echo "    not available: $p"
  done
  return 1
}

install_dependencies() {  # install_dependencies <need_core 0/1> <need_ext 0/1>
  local need_core="$1" need_ext="$2" ext_pkg="gnome-shell-extension-appindicator"
  mkdir -p "$(dirname "$PKG_LOG")"
  printf '\n=== %s ===\n' "$(date)" >> "$PKG_LOG"
  if [ "$VERBOSE" -eq 0 ]; then
    echo "Package manager output is saved to $PKG_LOG (use --verbose to see it)."
  fi
  if [ "$need_core" -eq 1 ]; then
    case "$PM" in
      dnf)
        install_group core python3 python3-gobject python3-cairo gtk3 gstreamer1 gstreamer1-plugins-base gstreamer1-plugins-good
        install_first libappindicator-gtk3 libayatana-appindicator-gtk3 || true
        ;;
      apt-get)
        pm_run $SUDO apt-get update || true
        install_group core python3 python3-gi python3-gi-cairo gir1.2-gtk-3.0 gir1.2-gstreamer-1.0 gstreamer1.0-plugins-base gstreamer1.0-plugins-good
        install_first gir1.2-ayatanaappindicator3-0.1 gir1.2-appindicator3-0.1 || true
        ;;
      pacman)
        install_group core python python-gobject python-cairo gtk3 gstreamer gst-plugins-base gst-plugins-good
        install_first libayatana-appindicator libappindicator-gtk3 || true
        ;;
      zypper)
        install_group core python3 python3-gobject python3-cairo typelib-1_0-Gtk-3_0 typelib-1_0-Gst-1_0 gstreamer-plugins-base gstreamer-plugins-good
        install_first typelib-1_0-AyatanaAppIndicator3-0_1 typelib-1_0-AppIndicator3-0_1 || true
        ;;
    esac
  fi
  if [ "$need_ext" -eq 1 ]; then
    if [ "$PM" = "apt-get" ]; then pm_run $SUDO apt-get update || true; fi
    install_group gnome-tray "$ext_pkg"
  fi
}

install_mp3_codecs() {  # only used when no MP3 decoder is found
  mkdir -p "$(dirname "$PKG_LOG")"
  case "$PM" in
    dnf)     install_group mp3 gstreamer1-plugins-ugly-free ;;
    apt-get) pm_run $SUDO apt-get update || true
             install_group mp3 gstreamer1.0-plugins-ugly gstreamer1.0-libav ;;
    pacman)  install_group mp3 gst-plugins-ugly gst-libav ;;
    zypper)  install_group mp3 gstreamer-plugins-ugly gstreamer-plugins-libav ;;
  esac
}

manual_help() {
  cat << 'HELP'

The requirements could not be set up automatically. Install these by hand
(INSTALL.md has exact commands for each distribution):
  - Python 3 with PyGObject (the "gi" module) and pycairo
  - GTK 3 with its GObject-introspection data (typelib)
  - GStreamer with the base and good plugins, plus an MP3 decoder (ugly or libav)
  - the AppIndicator3 or AyatanaAppIndicator3 typelib
  - GNOME only: the AppIndicator extension (appindicatorsupport@rgcjonas.gmail.com)
then run ./install.sh again.
HELP
  if [ "$ENGLISH_ONLY" -eq 0 ]; then
    cat << 'HELP_AR'

تعذّر تجهيز المتطلبات تلقائيًا. ثبّت ما يلي يدويًا (ملف INSTALL.ar.md فيه الأوامر لكل توزيعة):
  - Python 3 مع PyGObject (وحدة gi) وpycairo
  - GTK 3 مع بيانات GObject-introspection (typelib)
  - GStreamer مع إضافتي base وgood، ومفكّك MP3 (ugly أو libav)
  - مكتبة AppIndicator3 أو AyatanaAppIndicator3 (typelib)
  - في GNOME فقط: إضافة AppIndicator (appindicatorsupport@rgcjonas.gmail.com)
ثم شغّل ./install.sh مرة أخرى.
HELP_AR
  fi
}

restart_player() {
  if [ "$USE_SYSTEMD" -eq 1 ]; then
    systemctl --user restart quran-player.service || true
  else
    pkill -u "$(id -u)" -f "$PLAYER_PATTERN" 2>/dev/null || true
    sleep 1
    if [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
      nohup "$BIN/quran-player" >> "$LOG" 2>&1 &
      disown 2>/dev/null || true
    fi
  fi
}

setup_autostart() {
  if [ "$USE_SYSTEMD" -eq 1 ]; then
    install -d "$UNIT_DIR"
    install -m 644 "$HERE/systemd/quran-player.service" "$UNIT_DIR/quran-player.service"
    rm -f "$AUTOSTART_DIR/quran-player.desktop"
    systemctl --user daemon-reload
    systemctl --user enable quran-player.service
  else
    if command -v systemctl >/dev/null 2>&1 && [ -f "$UNIT_DIR/quran-player.service" ]; then
      systemctl --user disable --now quran-player.service 2>/dev/null || true
      rm -f "$UNIT_DIR/quran-player.service"
    fi
    install -d "$AUTOSTART_DIR"
    cat > "$AUTOSTART_DIR/quran-player.desktop" << DESKTOP
[Desktop Entry]
Type=Application
Name=Quran Player
Name[ar]=مشغّل القرآن الكريم
Comment=Quran recitation player in the top bar
Exec="$BIN/quran-player"
Icon=audio-headphones
Terminal=false
X-GNOME-Autostart-enabled=true
X-GNOME-Autostart-Delay=5
DESKTOP
  fi
}

# ------------------------------------------------------------------ arguments
while [ $# -gt 0 ]; do
  case "$1" in
    -y|--yes) ASSUME_YES=1 ;;
    --no-deps) SKIP_DEPS=1 ;;
    --no-audio) SKIP_AUDIO=1 ;;
    --english-only) ENGLISH_ONLY=1 ;;
    --verbose) VERBOSE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if [ "$(id -u)" -eq 0 ]; then
  say "Run this as your normal user, not root (it asks for sudo only when needed)." \
      "شغّل السكربت بحساب المستخدم العادي وليس root (سيطلب sudo عند الحاجة فقط)."
  exit 1
fi

for f in "$HERE/src/quran-player" "$HERE/src/quran-player-download" "$HERE/systemd/quran-player.service"; do
  if [ ! -f "$f" ]; then echo "Missing file: $f (run install.sh from the repository folder)"; exit 1; fi
done

if command -v sudo >/dev/null 2>&1; then SUDO="sudo"; elif command -v doas >/dev/null 2>&1; then SUDO="doas"; fi
PM="$(detect_pm)"

# ---------------------------------------------------------------- requirements
say "Checking requirements..." "جارٍ فحص المتطلبات..."
deps_rc=0
deps_out="$(check_deps 2>&1)" || deps_rc=$?
need_core=0
if [ "$deps_rc" -ne 0 ]; then need_core=1; fi
need_ext=0
if is_gnome && ! have_tray_extension; then need_ext=1; fi

if [ "$need_core" -eq 1 ] || [ "$need_ext" -eq 1 ]; then
  if [ -n "$deps_out" ]; then printf '%s\n' "$deps_out"; fi
  if [ "$need_ext" -eq 1 ]; then
    say "GNOME needs the AppIndicator extension to show the tray icon." \
        "يحتاج GNOME إلى إضافة AppIndicator لإظهار الأيقونة في الشريط."
  fi
  reason=""
  if [ "$SKIP_DEPS" -eq 1 ]; then reason="--no-deps was given"
  elif [ "$PM" = "ostree" ]; then reason="this looks like an image-based system (layer the packages with rpm-ostree, or use a toolbox/distrobox)"
  elif [ "$PM" = "none" ]; then reason="no supported package manager found (dnf, apt, pacman, zypper)"
  elif [ -z "$SUDO" ]; then reason="sudo/doas not found"
  fi
  if [ -z "$reason" ] && ask "Install the missing packages with $PM (uses $SUDO)?" "تثبيت الحزم الناقصة عبر $PM؟"; then
    install_dependencies "$need_core" "$need_ext"
    deps_rc=0
    deps_out="$(check_deps 2>&1)" || deps_rc=$?
  elif [ -n "$reason" ]; then
    echo "Not installing packages automatically: $reason"
  fi
  if [ "$deps_rc" -ne 0 ]; then
    printf '%s\n' "$deps_out"
    show_pkg_log_tail
    manual_help
    exit 1
  fi
fi
if [[ "$deps_out" == *"MP3 decoder"* ]]; then
  if [ "$SKIP_DEPS" -eq 0 ] && [ -n "$SUDO" ] && pm_supported \
     && ask "MP3 playback needs extra audio codecs. Install them with $PM? (can be a large download)" \
            "تشغيل MP3 يحتاج إلى مفككات صوت إضافية. تثبيتها عبر $PM؟ (قد يكون التنزيل كبيرًا)"; then
    install_mp3_codecs
    deps_out="$(check_deps 2>&1)" || true
  fi
  if [[ "$deps_out" == *"MP3 decoder"* ]]; then
    printf '%s\n' "$deps_out" | grep '^WARNING' || true
    say "MP3 files may not play until you install your distro's GStreamer 'ugly' and 'libav' plugins (see INSTALL.md)." \
        "قد لا تعمل ملفات MP3 حتى تثبّت إضافات GStreamer المسماة ugly وlibav (انظر INSTALL.ar.md)."
  fi
fi

# ---- files
mkdir -p "$BIN" "$CFG_DIR" "$DEFAULT_AUDIO" "$HOME/.local/share"
install -m 755 "$HERE/src/quran-player" "$BIN/quran-player"
install -m 755 "$HERE/src/quran-player-download" "$BIN/quran-player-download"
install -d "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/quran-player.desktop" << LAUNCHER_EOF
[Desktop Entry]
Type=Application
Name=Quran Player
Name[ar]=مشغّل القرآن الكريم
Comment=Quran recitation player
Comment[ar]=مشغّل تلاوة القرآن الكريم
Exec="$BIN/quran-player"
Icon=audio-headphones
Terminal=false
Categories=AudioVideo;Audio;Player;
Keywords=Quran;Koran;Recitation;Tilawa;القرآن;
LAUNCHER_EOF
if [ ! -f "$CFG_DIR/config.json" ]; then
  printf '{\n  "audio_dir": "%s"\n}\n' "$DEFAULT_AUDIO" > "$CFG_DIR/config.json"
fi

# ------------------------------------------------------------------- autostart
if command -v systemctl >/dev/null 2>&1 \
   && systemctl --user show-environment >/dev/null 2>&1 \
   && [ "$(systemctl --user is-active graphical-session.target 2>/dev/null || true)" = "active" ]; then
  USE_SYSTEMD=1
fi
setup_autostart
restart_player
enable_tray_extension
if [ "$USE_SYSTEMD" -eq 1 ]; then
  say "Autostart: systemd user service." "التشغيل التلقائي: خدمة systemd للمستخدم."
else
  say "Autostart: XDG autostart entry (systemd user session not available)." \
      "التشغيل التلقائي: ملف autostart (لا تتوفر جلسة systemd للمستخدم)."
fi

# ----------------------------------------------------------------------- audio
AUDIO_DIR="$(python3 - "$CFG_DIR/config.json" "$DEFAULT_AUDIO" << 'PY'
import json, os, sys
cfg_path, default = sys.argv[1], sys.argv[2]
try:
    with open(cfg_path, encoding="utf-8") as f:
        value = json.load(f).get("audio_dir")
except (OSError, ValueError, AttributeError):
    value = None
print(os.path.expanduser(str(value)) if value else default)
PY
)"
if [ "$SKIP_AUDIO" -eq 0 ]; then
  first_audio="$(find "$AUDIO_DIR" -maxdepth 1 -type f -name '[0-9]*' 2>/dev/null | head -n 1 || true)"
  if [ -z "$first_audio" ]; then
    echo
    say "No recordings found in $AUDIO_DIR" "لا توجد تسجيلات في: $AUDIO_DIR"
    dl_args=(--no-restart)
    if [ "$ASSUME_YES" -eq 1 ]; then dl_args+=(--yes); fi
    if [ "$ENGLISH_ONLY" -eq 1 ]; then dl_args+=(--english-only); fi
    dl_rc=0
    "$BIN/quran-player-download" "${dl_args[@]}" || dl_rc=$?
    if [ "$dl_rc" -eq 0 ]; then
      restart_player
    elif [ "$dl_rc" -eq 3 ]; then
      say "Skipped. Run quran-player-download later." "تم التخطي. نفّذ quran-player-download لاحقًا."
    else
      say "The download did not finish. Run quran-player-download again to resume." \
          "لم يكتمل التنزيل. أعد تشغيل quran-player-download للمتابعة."
    fi
  fi
fi

# ---------------------------------------------------------------------- finish
echo
say "Installed." "تم التثبيت."
say "Audio folder: $AUDIO_DIR" "مجلد الصوتيات: $AUDIO_DIR"
say "Other recordings: put 001.mp3 ... 114.mp3 there, or run: quran-player-download --search NAME" \
    "لتسجيلات أخرى: ضع الملفات 001.mp3 … 114.mp3 هناك، أو نفّذ: quran-player-download --search NAME"
say "Language: use the EN / ع button in the player." "اللغة: استخدم زر EN / ع في المشغّل."
case ":$PATH:" in
  *":$BIN:"*) ;;
  *) say "Note: $BIN is not in your PATH; use the full path or add it to PATH." \
         "ملاحظة: المجلد $BIN ليس ضمن PATH؛ استخدم المسار الكامل أو أضفه إلى PATH." ;;
esac
echo
say "How to use: click the headphones icon in the top bar and choose Show / Hide Player. No icon? Search for 'Quran' in your applications menu and open Quran Player." \
    "طريقة الاستخدام: انقر أيقونة السماعات في الشريط العلوي واختر «إظهار / إخفاء المشغّل». لا تظهر الأيقونة؟ ابحث عن «Quran» في قائمة التطبيقات وافتح Quran Player."
say "Need help? See GETTING-STARTED.md and the Troubleshooting part of INSTALL.md." \
    "تحتاج مساعدة؟ راجع GETTING-STARTED.ar.md وقسم حل المشكلات في INSTALL.ar.md."

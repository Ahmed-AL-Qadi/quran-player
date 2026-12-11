#!/usr/bin/env bash
# One-line installer for Quran Player.
# مثبّت بسطر واحد لمشغّل القرآن الكريم.
#
#   curl -fsSL https://raw.githubusercontent.com/Ahmed-AL-Qadi/quran-player/main/get.sh | bash
#
# Extra options are passed to install.sh:   ... | bash -s -- --yes
# Remove it:                                ... | bash -s -- uninstall
# Pin a released version:                   ... | QP_REF=v1.0.0 bash
set -euo pipefail

ENGLISH_ONLY=0
TMP=""

say() {
  printf '%s\n' "$1"
  if [ "${ENGLISH_ONLY:-0}" -eq 0 ] && [ -n "${2:-}" ]; then printf '%s\n' "$2"; fi
  return 0
}

download() {  # download URL DEST
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$1" -o "$2"
  elif command -v wget >/dev/null 2>&1; then
    wget -q -O "$2" "$1"
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c 'import sys, urllib.request; urllib.request.urlretrieve(sys.argv[1], sys.argv[2])' "$1" "$2"
  else
    return 1
  fi
}

main() {
  local repo="Ahmed-AL-Qadi/quran-player"
  local ref="${QP_REF:-main}"
  local url="https://github.com/${repo}/archive/${ref}.tar.gz"
  local a d dir="" run

  for a in "$@"; do
    if [ "$a" = "--english-only" ]; then ENGLISH_ONLY=1; fi
  done

  if [ "$(id -u)" -eq 0 ]; then
    say "Run this as your normal user, not root (it asks for your password only when needed)." \
        "شغّل السطر بحساب المستخدم العادي وليس root (سيطلب كلمة السر عند الحاجة فقط)."
    exit 1
  fi

  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT

  say "Downloading Quran Player ($ref)..." "جارٍ تنزيل مشغّل القرآن الكريم ($ref)..."
  if ! download "$url" "$TMP/qp.tar.gz"; then
    say "Download failed. Check your internet connection (and that curl, wget or python3 is installed), then try again." \
        "فشل التنزيل. تحقق من اتصالك بالإنترنت (ومن وجود curl أو wget أو python3) ثم أعد المحاولة."
    exit 1
  fi
  tar -xzf "$TMP/qp.tar.gz" -C "$TMP"
  for d in "$TMP"/*/; do dir="$d"; break; done

  if [ "${1:-}" = "uninstall" ]; then
    run="${dir}uninstall.sh"
    shift
  else
    run="${dir}install.sh"
  fi
  if [ ! -f "$run" ]; then
    say "Unexpected download contents." "محتويات التنزيل غير متوقعة."
    exit 1
  fi

  # Reconnect the keyboard so the installer can ask questions even though
  # this script itself is being piped in from curl.
  if ( : < /dev/tty ) 2>/dev/null; then
    bash "$run" "$@" < /dev/tty
  else
    bash "$run" "$@"
  fi
}

main "$@"

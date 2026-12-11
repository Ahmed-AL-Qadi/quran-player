#!/usr/bin/env bash
set -u
systemctl --user disable --now quran-player.service 2>/dev/null || true
pkill -u "$(id -u)" -f '^python3[0-9.]* .*/quran-player$' 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/quran-player.service" \
      "$HOME/.config/autostart/quran-player.desktop" \
      "$HOME/.local/share/applications/quran-player.desktop" \
      "$HOME/.local/bin/quran-player" "$HOME/.local/bin/quran-player-download"
systemctl --user daemon-reload 2>/dev/null || true
echo "Removed. Your config, saved position and audio files were left in place:"
echo "تمت الإزالة. بقيت الإعدادات والموضع المحفوظ والملفات الصوتية كما هي:"
echo "  ~/.config/quran-player/   (and your audio folder / ومجلد الصوتيات)"

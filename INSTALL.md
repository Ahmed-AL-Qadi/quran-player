# Installing Quran Player

**English** | [العربية](INSTALL.ar.md)

## Quick install

One line (open a terminal and paste it):

    curl -fsSL https://raw.githubusercontent.com/Ahmed-AL-Qadi/quran-player/main/get.sh | bash

Or from a copy of the repository:

    git clone https://github.com/Ahmed-AL-Qadi/quran-player.git
    cd quran-player
    ./install.sh

The installer:

1. checks the required components and, with your permission, installs the missing ones with your package manager (`sudo` is used only for that);
2. installs the player to `~/.local/bin` and starts it at login (a systemd user service, or an XDG autostart entry on systems without one);
3. offers to download the Minshawi Murattal recitation so it plays right away.

Options: `-y/--yes` (answer yes to everything), `--no-deps`, `--no-audio`, `--english-only`, `--verbose` (show package-manager output; otherwise it is saved to `~/.local/share/quran-player-install.log`). It is safe to run again after an update.

## Supported systems

| Family | Package manager | Status |
| --- | --- | --- |
| Fedora (and RHEL, Rocky, Alma) | `dnf` | Fedora Workstation 44 (GNOME) tested; the rest best effort |
| Debian, Ubuntu, Linux Mint, Pop!_OS, elementary, Zorin, MX and derivatives | `apt` | Ubuntu 24.04 container: installer ran, player started headless, MP3 decoding verified; desktop use untested |
| Arch, Manjaro, EndeavourOS and derivatives | `pacman` | Arch Linux container: installer ran, player started headless, MP3 decoding verified; desktop use untested |
| openSUSE Leap / Tumbleweed | `zypper` | openSUSE Tumbleweed container: installer ran, player started headless, MP3 decoding verified; desktop use untested |
| Any other Linux | manual | see "Other distributions" |

Image-based systems (Silverblue, Kinoite, Bazzite and similar): layer the packages with `rpm-ostree` or run the installer inside a toolbox/distrobox. Not tested.

The tray icon uses the AppIndicator / StatusNotifier protocol. GNOME needs the AppIndicator extension (the installer offers it; Ubuntu already ships one). KDE Plasma, Cinnamon, XFCE (with its status-notifier plugin) and other desktops with a StatusNotifier tray should work but are untested. Without systemd the installer uses an XDG autostart entry instead. Needs systemd 240 or newer if you use the systemd service.

## Manual install

Fedora / RHEL family:

    sudo dnf install python3 python3-gobject python3-cairo gtk3 gstreamer1 \
      gstreamer1-plugins-base gstreamer1-plugins-good gstreamer1-plugins-ugly-free \
      libappindicator-gtk3
    sudo dnf install gnome-shell-extension-appindicator    # GNOME only

If `libappindicator-gtk3` is not found, use `libayatana-appindicator-gtk3`.

Debian / Ubuntu family:

    sudo apt update
    sudo apt install python3 python3-gi python3-gi-cairo gir1.2-gtk-3.0 gir1.2-gstreamer-1.0 \
      gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-plugins-ugly \
      gstreamer1.0-libav gir1.2-ayatanaappindicator3-0.1
    sudo apt install gnome-shell-extension-appindicator    # GNOME only, and only if no tray extension is installed

Arch family:

    sudo pacman -S --needed python python-gobject python-cairo gtk3 gstreamer gst-plugins-base \
      gst-plugins-good gst-plugins-ugly gst-libav libayatana-appindicator
    sudo pacman -S --needed gnome-shell-extension-appindicator    # GNOME only

openSUSE:

    sudo zypper install python3 python3-gobject python3-cairo typelib-1_0-Gtk-3_0 \
      typelib-1_0-Gst-1_0 gstreamer-plugins-base gstreamer-plugins-good \
      typelib-1_0-AyatanaAppIndicator3-0_1

On openSUSE the MP3 decoders (`gstreamer-plugins-ugly`, `gstreamer-plugins-libav`) usually come from the Packman repository.

Then run `./install.sh --no-deps`.

### Other distributions

Install the equivalents of: Python 3, PyGObject (`gi`), pycairo, GTK 3 with its typelib, GStreamer (base and good plugins, plus an MP3 decoder), and the AppIndicator3 or AyatanaAppIndicator3 typelib. On GNOME also install the AppIndicator shell extension. Then run `./install.sh --no-deps`.

## Audio

No recordings are included. Pick one:

- **Download** (the installer offers it): `quran-player-download` fetches Mohammed Siddiq Al-Minshawi, Murattal, from mp3quran.net. Other options:

      quran-player-download --search alafasy       # another reciter on mp3quran.net
      quran-player-download --only 1,18,112-114    # only some surahs
      quran-player-download --dry-run              # show size, download nothing

  Read the site's terms first; the recordings belong to their reciters and publishers.
- **Your own files:** put them in the audio folder (`audio_dir` in `~/.config/quran-player/config.json`, default `~/.local/share/quran-player/audio`) named `001.mp3` ... `114.mp3`, then restart the player.

## Troubleshooting

- **No tray icon (GNOME):** check `gnome-extensions list --enabled | grep -i indicator`. If empty, run `gnome-extensions enable appindicatorsupport@rgcjonas.gmail.com`, then log out and back in.
- **No sound or MP3 won't play:** install your distro's GStreamer "ugly" and "libav" plugins.
- **Arabic text looks wrong:** install an Arabic font such as Noto Naskh Arabic or Amiri from your package manager.
- **Popup in the wrong place:** edit `PANEL_OFFSET_X` and `PANEL_OFFSET_Y` near the top of `~/.local/bin/quran-player`.
- **See what is happening:** `tail -f ~/.local/share/quran-player.log`, or run `~/.local/bin/quran-player` in a terminal.
- **Restart it:** `systemctl --user restart quran-player.service` (or run `./install.sh` again on systems without systemd).

## Uninstall

    ./uninstall.sh

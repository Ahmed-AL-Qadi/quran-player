# Quran Player for the GNOME top bar | مشغّل القرآن الكريم لشريط GNOME

**English** | [العربية](README.ar.md)

A small tray player for Quran recitation audio. The interface can be switched between **Arabic and English** at any time.

مشغّل صغير لتلاوة القرآن الكريم يعمل من شريط GNOME العلوي، بواجهة يمكن التبديل فيها بين **العربية والإنجليزية**. الشرح الكامل بالعربية في [README.ar.md](README.ar.md).

## Quick install (one line)

Open a terminal, paste this line and press Enter:

    curl -fsSL https://raw.githubusercontent.com/Ahmed-AL-Qadi/quran-player/main/get.sh | bash

No `curl`? Use `wget -qO- https://raw.githubusercontent.com/Ahmed-AL-Qadi/quran-player/main/get.sh | bash` instead.

It downloads the player, offers to install anything missing, sets it up to start at login, and offers to download the recitation. **New to the terminal?** Follow the step-by-step guide: [GETTING-STARTED.md](GETTING-STARTED.md). To read the scripts first, open [get.sh](get.sh) and [install.sh](install.sh).

To update, run the same line again. To remove it:

    curl -fsSL https://raw.githubusercontent.com/Ahmed-AL-Qadi/quran-player/main/get.sh | bash -s -- uninstall

The line installs the latest `main`. To pin a released version, put `QP_REF=v1.0.0` before `bash`.

## Features

- Tray icon in the GNOME top bar; its menu shows or hides the player
- A popup on every connected monitor, kept in sync
- Resumes where you left off (position saved on pause, close, shutdown and every 5 seconds)
- Seek and volume sliders; the next surah plays automatically
- Search by surah name (Arabic with or without tashkeel, or Latin letters) or by surah number
- Language button (EN / ع) with a right-to-left layout in Arabic
- Click or scroll outside the popup, or press Esc, to close it

## Language

The interface starts in your system language (Arabic if the locale starts with `ar`, English otherwise). Switch at any time with the **EN / ع** button at the top of the popup or the language entry in the tray menu. The choice is saved in `~/.config/quran-player/config.json`.

In Arabic mode the layout is mirrored right-to-left, and surah names are shown with tashkeel and Arabic-Indic numerals (١، ٢، ٣…). In English mode they use transliterated names and Western numerals. The seek bar and the time display (`39:35 / 54:08`) are always left-to-right.

## Supported systems

- **Tested:** Fedora Workstation 44 (GNOME, Wayland session, three monitors).
- **Installer support:** Fedora / RHEL family (`dnf`); Debian, Ubuntu, Linux Mint, Pop!_OS and derivatives (`apt`); Arch, Manjaro, EndeavourOS (`pacman`); openSUSE (`zypper`). In clean Ubuntu 24.04, Arch Linux and openSUSE Tumbleweed containers the installer ran, the player started on a virtual display, and downloaded recitation files decoded to the end with GStreamer. The tray icon, audible playback and real-desktop behaviour were only tested on Fedora; derivatives and other versions are untested. On any other distribution the installer tells you what to install by hand, see [INSTALL.md](INSTALL.md).
- **Desktops:** the tray icon uses the AppIndicator / StatusNotifier protocol. GNOME needs the AppIndicator extension (the installer offers it). KDE Plasma, Cinnamon, XFCE (with its status-notifier plugin) and other StatusNotifier desktops should work but are untested.
- **Autostart:** a systemd user service when available, otherwise an XDG autostart entry, so distributions without systemd work too.

## Requirements

The installer checks for these and can install them for you:

- Python 3 with PyGObject and pycairo
- GTK 3, GStreamer (base and good plugins) and an MP3 decoder
- The AppIndicator / Ayatana AppIndicator library, and on GNOME the AppIndicator shell extension
- A graphical Linux session (X11, or Wayland with XWayland)

## Audio

No recordings are included in this repository. The installer offers to download the **Mohammed Siddiq Al-Minshawi, Murattal (Hafs)** recitation from [mp3quran.net](https://www.mp3quran.net) straight to your computer (about 1.6 GB; it asks first and shows the size). Run it again any time:

    quran-player-download                 # Minshawi, Murattal
    quran-player-download --search NAME   # another reciter listed on mp3quran.net
    quran-player-download --yes           # no questions

The recordings belong to their reciters and publishers; read the site's terms before use. To use your own files, put them in the audio folder named `001.mp3` ... `114.mp3` (any format GStreamer plays) and restart the player.

## Install

    git clone https://github.com/Ahmed-AL-Qadi/quran-player.git
    cd quran-player
    ./install.sh

The installer checks the requirements (offering to install what is missing), sets up the player to start at login, and offers to download the recitation. Details and manual steps: [INSTALL.md](INSTALL.md).

## Configuration

Settings live in `~/.config/quran-player/config.json`:

    {
      "audio_dir": "/path/to/your/recordings",
      "language": "en"
    }

`language` is `"ar"` or `"en"`. After editing, run:

    systemctl --user restart quran-player.service

Popup position: `PANEL_OFFSET_X` and `PANEL_OFFSET_Y` near the top of `~/.local/bin/quran-player` (distance from each monitor's top-left corner).

Optional keyboard shortcut: bind this command to a key in your desktop's keyboard settings to show or hide the player:

    pkill -SIGUSR1 -f '^python3 .*/quran-player$'

Log file: `~/.local/share/quran-player.log`

## Known limitations

- Clicking the tray icon always shows a menu (an AppIndicator limitation); there is no single-click open.
- The popup opens on all monitors, because the app cannot tell which one you clicked.
- It forces the X11 backend, so it needs XWayland on Wayland sessions.

## Uninstall

    ./uninstall.sh

## Credits

Recitation audio and the reciter catalogue come from [MP3Quran.net](https://www.mp3quran.net). Thank you to the site and to the reciters. Quran Player is an independent project; it is not affiliated with or endorsed by MP3Quran.net or any reciter.

## License

MIT

# Quran Player for the GNOME top bar | مشغّل القرآن الكريم لشريط GNOME

**English** | [العربية](README.ar.md)

A small tray player for Quran recitation audio. The interface can be switched between **Arabic and English** at any time.

مشغّل صغير لتلاوة القرآن الكريم يعمل من شريط GNOME العلوي، بواجهة يمكن التبديل فيها بين **العربية والإنجليزية**. الشرح الكامل بالعربية في [README.ar.md](README.ar.md).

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

## Requirements

- GNOME with the AppIndicator extension (`appindicatorsupport@rgcjonas.gmail.com`)
- Python 3 with PyGObject, GTK 3, GStreamer and pycairo
- A systemd user session (for autostart and restart-on-crash)

Developed and used on Fedora (GNOME, Wayland session running the app through XWayland) with three monitors. Not tested elsewhere.

## Audio files

No recordings are included. Put your own files in the audio folder, with the surah number at the start of the file name:

    001.mp3, 002.mp3, ... 114.mp3
    (or 1.mp3 ... 114.mp3, or 001-anything.mp3)

Any format GStreamer can play works. Make sure you have the right to use the recordings you add.

## Install

    git clone https://github.com/Ahmed-AL-Qadi/quran-player.git
    cd quran-player
    ./install.sh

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

## License

MIT

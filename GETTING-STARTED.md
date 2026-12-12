# Getting started (no technical knowledge needed)

**English** | [العربية](GETTING-STARTED.ar.md)

This guide installs Quran Player on Linux, step by step. It takes a few minutes, plus the time to download the recitation.

## 1. Open a Terminal

A Terminal is a window where you paste a command. Open it like this:

- **Ubuntu, Linux Mint, Pop!_OS, Zorin:** press `Ctrl` + `Alt` + `T`.
- **Fedora, GNOME:** press the `Super` key (the Windows key), type `Terminal`, press `Enter`.
- **KDE Plasma:** press the `Super` key, type `Konsole`, press `Enter`.
- **Anything else:** open your applications menu and look for "Terminal".

## 2. Paste the install line

Copy this line:

    curl -fsSL https://raw.githubusercontent.com/Ahmed-AL-Qadi/quran-player/main/get.sh | bash

Click inside the Terminal window, paste with `Ctrl` + `Shift` + `V` (plain `Ctrl` + `V` does not work in most terminals; right-click and choose Paste also works), then press `Enter`.

If it says `curl: command not found`, use this line instead:

    wget -qO- https://raw.githubusercontent.com/Ahmed-AL-Qadi/quran-player/main/get.sh | bash

## 3. Answer the questions

The installer asks before it does anything big:

1. **"Install the missing packages ...? [Y/n]"**: press `Enter` (that means yes). It may ask for your password. Type it and press `Enter`. You will not see any letters or dots while typing; that is normal. Installing can take a few minutes and the screen may stay quiet meanwhile.
2. **"Download now? [Y/n]"**: press `Enter` to download the Minshawi recitation. The installer shows the size first (about 1.6 GB, so use Wi-Fi or a plan with enough data). Keep the computer plugged in and online. If the download is interrupted, run the install line again and it continues.

Wait until you see **Installed.**

## 4. If it asks you to log out

On GNOME the tray icon needs a small add-on. If the installer tells you to log out and back in, do that once.

## 5. Use it

- Look at the top bar for a **headphones icon**. Click it and choose **Show / Hide Player**.
- Can't see the icon? Open your applications menu, search for **Quran**, and open **Quran Player**. If it is already running, this opens the player.
- Click a surah to play it. The top slider moves through the recitation; the speaker slider changes the volume.
- The **EN / ع** button switches between English and Arabic.
- Click outside the player, or press `Esc`, to close it. It remembers where you stopped.

## If something goes wrong

| Problem | What to do |
| --- | --- |
| No headphones icon | Log out and back in, or open **Quran Player** from the applications menu |
| The download stopped | Run the install line again; it continues where it stopped |
| No sound | Check your volume. If the installer mentioned MP3, install your system's GStreamer "ugly" and "libav" plugins (see [INSTALL.md](INSTALL.md)) |
| Arabic letters look wrong | Install an Arabic font (Noto Naskh Arabic or Amiri) from your software center |
| The installer stops and says something is missing | Copy the message and open an [issue](https://github.com/Ahmed-AL-Qadi/quran-player/issues) |

## Update or remove

- **Update:** run the install line again.
- **Remove** (keeps your settings and recordings):

      curl -fsSL https://raw.githubusercontent.com/Ahmed-AL-Qadi/quran-player/main/get.sh | bash -s -- uninstall

Need help? Open an issue and paste the last lines of `~/.local/share/quran-player.log`.

Prefer to read the script before running it? Open [get.sh](get.sh) and [install.sh](install.sh) first.

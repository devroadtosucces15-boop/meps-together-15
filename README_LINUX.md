# Linux guide: step by step

Goal: stream a PS5 to your Linux PC and play with your own DualSense. Works on
Debian/Ubuntu/Kali, Fedora, Arch and openSUSE (anything that can run Flatpak).
Plan on about 10 minutes, mostly the download.

## 0. What you need

- A PS5 on the same home network (Wi-Fi or cable) as this PC. Different rooms is fine.
- A PlayStation account (PSN) that has a **profile on that PS5**.
- A DualSense controller and a USB **data** cable (a charge-only cable will not work), or Bluetooth.
- A normal desktop session (GNOME, KDE, etc.) and a user with `sudo` rights.

## 1. Get the files

Pick one.

**A. With git**
```bash
git clone https://github.com/devroadtosucces15-boop/meps-together-15.git
cd meps-together-15
```
**B. Without git**: on the repo page click **Code > Download ZIP**, unzip it, then
```bash
cd ~/Downloads/meps-together-15-main      # use the folder you unzipped
```
(The repo owner is `devroadtosucces15-boop`.)

## 2. Run the installer (one command)

```bash
bash install.sh
```
It will:
1. ask for your `sudo` password **once** (typing shows nothing, that is normal),
2. install Flatpak if you do not have it,
3. install the latest chiaki-ng from Flathub (or update it),
4. install a small rule so your user can use the controller,
5. run a health check,
6. open chiaki-ng.

Want to look first? `bash install.sh --dry-run` only prints what it would do.
Do not run it as root or with `sudo`; it asks for sudo itself.

## 3. Prepare the PS5 (once)

On the PS5, with any profile:
1. **Settings > System > Remote Play > Enable Remote Play**: turn on.
2. **Settings > System > Power Saving > Features Available in Rest Mode**: turn on
   *Stay Connected to the Internet* and *Enable Turning On PS5 from Network*.

If someone already did this on the console, you can skip it.

## 4. Connect your controller

- **USB (easiest):** plug the DualSense into the PC with a data cable. Done.
- **Bluetooth:** turn the controller off, hold **PS + Create** (small button left
  of the touchpad) until the light bar flashes fast, then pair "Wireless Controller"
  in your system's Bluetooth settings.

A DualSense connects to one device at a time. If it is paired to the PS5, unplug or
turn it off there first. If the PC still ignores it, unplug and replug it once.

## 5. Register your console (your account, done by you)

In the chiaki-ng window that opened (or start "chiaki-ng" from your app menu):

1. On the PS5, **sign in as your own profile**, then open
   **Settings > System > Remote Play > Link Device**. It shows an 8-digit code
   for a few minutes.
2. In chiaki-ng add or register the console (it usually appears by itself; if
   not, add it with the PS5's IP address from the PS5's network settings).
3. Sign in to your PlayStation account in the window that opens. This is the only
   login. EA or game accounts are never asked for.
4. Type the 8-digit code when asked and confirm.

> **Try this first (may skip the code):** after you sign in to PlayStation inside chiaki-ng, look at your
> console's tile. If it says **Automatic Registration Available**, click it and choose **Yes**. It registers
> itself with no link code and no help from the owner. If the label isn't there, use the code steps above/below.

> **Can't read the code yourself?** Send the console owner this message (text, chat, anything):
>
> *"Ready to register my PS5 Remote Play. Please sign in as my profile on the PS5, open Settings > System > Remote Play > Link Device, and tell me the 8-digit code (it expires in a few minutes)."*
>
> They sign in as your profile on the PS5 and read you the code. Nothing to install.
> (Owners who want a phone notification instead: [docs/OWNER_NOTIFY.md](docs/OWNER_NOTIFY.md), optional.)

The console now shows in the main list. Your keys and login stay only on your PC,
in `~/.var/app/io.github.streetpea.Chiaki4deck/config/Chiaki/Chiaki.conf`. Never share that file.

## 6. Play

Click your console in chiaki-ng. If it was in rest mode it wakes up. Video and audio
are on by default.

## 7. Check and fix

```bash
bash linux/bin/doctor.sh
```
| You see | Do this |
|---|---|
| `no Sony gamepad detected` | Plug in or pair the controller, replug once |
| `no console answered discovery` | PS5 off, not in rest mode, or on a different network |
| `video is turned off` | Close chiaki-ng, run `bash install.sh` again (it turns video back on) |
| Connection refused | PS5 is fully off or Remote Play is not enabled |
| Choppy picture | Use a cable for the PC, or lower resolution/bitrate in chiaki-ng Settings |

**Two people on one PS5:** only one stream works at a time. A second connection
cuts the first.

## Update or remove

- Update: run `bash install.sh` again.
- Remove: `bash linux/uninstall.sh` (keeps your login; add `--purge-config` to delete it too).

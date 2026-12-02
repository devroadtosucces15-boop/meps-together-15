# Windows guide: step by step

Goal: stream a PS5 to your Windows PC and play with your own DualSense.
Windows 10 or 11. Plan on about 10 minutes.

> Heads up: the Windows scripts were written carefully but have not been run on a
> real Windows PC yet. If a step behaves differently, the Troubleshooting table at
> the bottom covers the likely cases.

## 0. What you need

- A PS5 on the same home network (Wi-Fi or cable) as this PC. Different rooms is fine.
- A PlayStation account (PSN) that has a **profile on that PS5**.
- A DualSense controller and a USB **data** cable (a charge-only cable will not work), or Bluetooth.
- Internet access. No special Windows settings are needed.

## 1. Get the files

Pick one.

**A. With git**
```powershell
git clone https://github.com/devroadtosucces15-boop/meps-together-15.git
cd meps-together-15
```
**B. Without git**: on the repo page click **Code > Download ZIP**. Right-click the
ZIP, **Extract All**, and open the extracted folder.
(The repo owner is `devroadtosucces15-boop`.)

## 2. Run the installer (one command)

Easiest: **double-click `install.cmd`**.
If Windows shows "Windows protected your PC", click **More info > Run anyway**.

Or in PowerShell, from inside the folder (tip: click the folder's address bar,
type `powershell`, press Enter):
```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```
It will:
1. install the latest chiaki-ng with winget (it updates it if already installed),
2. fall back to Chocolatey, or show you a manual download link, if winget is missing,
3. run a health check,
4. open chiaki-ng.

Want to look first? Add `-DryRun` to the PowerShell command; it only prints what it would do.
If a "User Account Control" box asks to allow the chiaki-ng installer, click **Yes**.

## 3. Windows Firewall (first launch)

When Windows asks whether to allow chiaki-ng through the firewall, tick **Private
networks** and click **Allow access**. Do not tick Public networks. If you missed
the prompt, open **Start > Windows Defender Firewall > Allow an app through
Windows Defender Firewall**, find chiaki-ng and tick **Private**.

## 4. Prepare the PS5 (once)

On the PS5, with any profile:
1. **Settings > System > Remote Play > Enable Remote Play**: turn on.
2. **Settings > System > Power Saving > Features Available in Rest Mode**: turn on
   *Stay Connected to the Internet* and *Enable Turning On PS5 from Network*.

If someone already did this on the console, you can skip it.

## 5. Connect your controller

- **USB (easiest):** plug the DualSense into the PC with a data cable. No driver needed.
- **Bluetooth:** turn the controller off, hold **PS + Create** (small button left
  of the touchpad) until the light bar flashes fast, then **Settings > Bluetooth &
  devices > Add device > Bluetooth** and pick "Wireless Controller".

Close **DS4Windows** and **Steam** while streaming; they can take the controller
away from chiaki-ng. A DualSense connects to one device at a time, so disconnect it
from the PS5 first if it is paired there.

## 6. Register your console (your account, done by you)

In the chiaki-ng window that opened (or start "chiaki-ng" from the Start menu):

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

Your keys and login stay only on your PC (chiaki-ng's own settings). Never share them.

## 7. Play

Click your console in chiaki-ng. If it was in rest mode it wakes up. Video and audio
are on by default; in chiaki-ng Settings make sure *Disable Video* and *Disable
Audio* are **off**.

## 8. Check and fix

```powershell
powershell -ExecutionPolicy Bypass -File .\windows\bin\doctor.ps1
```
| You see | Do this |
|---|---|
| `no Sony gamepad detected` | Plug in or pair the controller |
| DS4Windows or Steam warning | Close them, or turn off their controller hiding |
| `no console answered discovery` | PS5 off, not in rest mode, different network, or the firewall prompt was declined (see step 3) |
| `video/audio are turned off` | Chiaki-ng Settings: turn *Disable Video / Audio* off |
| "running scripts is disabled" | Use `install.cmd`, or the `-ExecutionPolicy Bypass` command above |
| Choppy picture | Use a cable for the PC, or lower resolution/bitrate in chiaki-ng Settings |

**Two people on one PS5:** only one stream works at a time. A second connection
cuts the first.

## Update or remove

- Update: run the installer again.
- Remove: `powershell -ExecutionPolicy Bypass -File .\windows\uninstall.ps1`
  (keeps your login; add `-PurgeConfig` to delete it too).

# PS5 Remote Play Kit (Windows and Linux)

One-command setup for playing your own PS5 from a PC with a DualSense, using
[chiaki-ng](https://github.com/chiaki-ng/chiaki-ng) (a free, third-party Remote
Play client, not made or supported by Sony). Same setup on both systems.

The installer handles the PC side. The parts that need **your own account or
console** (PSN sign-in, the PS5's link code) you do yourself inside the app.
They are never stored in this repo.

> **Already use Sony's own PS Remote Play app on Windows or Mac?** If it already works for you with your
> controller, you may not need this kit at all. This kit installs chiaki-ng instead, a separate app that needs
> its own one-time registration (the two apps can't share it).

## Step-by-step guides

- **Windows:** [README_WINDOWS.md](README_WINDOWS.md)
- **Linux:** [README_LINUX.md](README_LINUX.md)

## Quick start (one command)

Download or clone this repo, open a terminal in its folder, and run the line for your system:

| Your PC | Run | Preview only |
|---|---|---|
| **Windows 10/11** | `.\install.ps1` (or double-click `install.cmd`) | `.\install.ps1 -DryRun` |
| **Linux** | `./install.sh` | `./install.sh --dry-run` |

That one command:

1. installs chiaki-ng, or updates it to the latest release if it is already there,
2. sets up controller access (Linux: one sudo prompt; Windows: nothing needed),
3. runs a health check, and
4. opens chiaki-ng.

**What is left for you:** in the app, add your console, sign in to your
PlayStation account when its sign-in window opens, and type the link code the PS5
shows (PS5 > Settings > System > Remote Play > Link Device). Before that, turn on
Remote Play on the PS5 ([docs/PS5_SETUP.md](docs/PS5_SETUP.md)). Remote Play only
needs the PlayStation login; EA and other game accounts are already on the PS5.

**Video and audio are on by default** (1080p, 60 fps, H.265; local bitrate tuned for a wired connection). If an existing chiaki-ng config has video or audio turned off, the Linux installer turns them back on (with a backup) and the doctor scripts flag it on both systems. Lower the bitrate/resolution in chiaki-ng Settings if the stream is choppy.

Re-run the same command any time to update. Use `--no-launch` / `-NoLaunch` to skip opening the app.

Console owner: [get pinged when someone needs the link code](docs/OWNER_NOTIFY.md)

More: [controller](docs/CONTROLLER.md) · [register a console](docs/REGISTER.md) · [network](docs/NETWORK.md)

## What each installer does

| | Windows | Linux |
|---|---|---|
| App | `winget install StreetPea.chiaki-ng` (falls back to Chocolatey, then manual-download instructions) | Flatpak `io.github.streetpea.Chiaki4deck` from Flathub, per user |
| Controller access | Nothing needed; Windows handles DualSense natively | Installs a udev rule so your user can use the gamepad's touchpad, haptics and triggers (sudo) |
| Default settings | Left to the app's defaults | Copies `linux/config/Chiaki.conf.template` (1080p, 60 fps, auto bitrate, H.265) only if you have no config |
| Firewall | Optional `-AddFirewallRule` (Admin), or click Allow on first run | None needed |

Neither installer registers a console, signs in, or changes your network.

## Tools

| Purpose | Windows | Linux |
|---|---|---|
| Start the app | `windows\bin\ps5-remoteplay.ps1` | `linux/bin/ps5-remoteplay` |
| Health check (read-only) | `windows\bin\doctor.ps1` | `linux/bin/doctor.sh` |
| Find consoles (UDP 9302) | `windows\bin\discover.ps1` | `linux/bin/discover.py` |
| Share PC internet to a cabled PS5 | manual, see [docs/NETWORK.md](docs/NETWORK.md) | `linux/bin/share-internet.sh` |
| Uninstall | `windows\uninstall.ps1` | `linux/uninstall.sh` |

## Privacy and safety

- After you register, chiaki-ng keeps your console keys and PSN tokens in its
  own settings (Linux: `~/.var/app/io.github.streetpea.Chiaki4deck/config/Chiaki/Chiaki.conf`;
  Windows: normally the registry key `HKCU\Software\Chiaki`). **Never commit,
  export or share them.** The `.gitignore` blocks config files.
- This kit adds no input macros, no controller spoofing and no Sony
  authentication tricks. It is plain chiaki-ng plus platform setup.
- chiaki-ng is AGPL-3.0 and is installed from Flathub/winget, not bundled here.
  Choose a license for the kit's own scripts before publishing.

## Troubleshooting

| Symptom | Likely fix |
|---|---|
| `Connection Refused` / console not found | PS5 is off or in a rest mode without network wake; see PS5_SETUP |
| Console found but registration fails | Link code expired (they last a few minutes); generate a new one |
| Windows: nothing found on the first run | You clicked Cancel on the firewall prompt; allow chiaki-ng on **Private** networks |
| Windows: controller ignored | Close DS4Windows / Steam, or turn off their controller hiding |
| Linux: touchpad or haptics missing | Replug the controller after install; run `doctor.sh` |
| Choppy video | Wired Ethernet on the PC; lower resolution/bitrate in chiaki-ng settings |

## Test status

Built from a setup that has run on Debian-based Linux (Kali) with chiaki-ng 1.10.x.
The Linux scripts passed syntax checks and a dry run. The **Windows scripts have
not been run on a Windows PC yet** (no Windows machine was available while
writing them), so treat the first Windows run as a test and check
[docs/CONTROLLER.md](docs/CONTROLLER.md) and the doctor output if anything differs.

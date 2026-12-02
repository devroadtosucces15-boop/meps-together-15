#!/usr/bin/env bash
# PS5 Remote Play Kit: one-command setup for Linux (Flatpak chiaki-ng).
#   install (or update to the latest) -> controller access -> health check -> open the app.
# It never creates logins, tokens or console registrations: the Sony sign-in is yours.
set -euo pipefail

APP_ID="io.github.streetpea.Chiaki4deck"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RULE_SRC="$HERE/udev/71-ps5-remoteplay-gamepads.rules"
RULE_DST="/etc/udev/rules.d/71-ps5-remoteplay-gamepads.rules"
CONF_DIR="$HOME/.var/app/$APP_ID/config/Chiaki"
CONF_SRC="$HERE/config/Chiaki.conf.template"
DRY=0
LAUNCH=1

usage() {
  cat <<EOF
Usage: ./install.sh [--dry-run] [--no-launch] [--help]

  --dry-run     print what would happen, change nothing
  --no-launch   do not open chiaki-ng at the end
Re-running this script updates chiaki-ng to the latest release.
EOF
}

for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;;
    --no-launch) LAUNCH=0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $a" >&2; usage; exit 2 ;;
  esac
done

run() { if [ "$DRY" = 1 ]; then echo "+ $*"; else "$@"; fi; }
say() { printf '\n==> %s\n' "$*"; }

if [ "$(id -u)" = 0 ]; then
  echo "Run this as your normal user, not root. It uses sudo only where needed." >&2
  exit 1
fi

# Ask for the sudo password once up front (udev rule and, if missing, Flatpak itself).
if [ "$DRY" = 0 ]; then
  say "Administrator access (asked once, used for the controller rule)"
  sudo -v
fi

# 1. Flatpak
if ! command -v flatpak >/dev/null 2>&1; then
  say "Flatpak is missing; installing it with your package manager"
  if   command -v apt-get >/dev/null; then run sudo apt-get install -y flatpak
  elif command -v dnf     >/dev/null; then run sudo dnf install -y flatpak
  elif command -v pacman  >/dev/null; then run sudo pacman -S --needed --noconfirm flatpak
  elif command -v zypper  >/dev/null; then run sudo zypper --non-interactive install flatpak
  else echo "Install Flatpak manually (https://flatpak.org/setup/), then re-run." >&2; exit 1
  fi
fi

# 2. chiaki-ng: install, or update to the latest release
say "chiaki-ng ($APP_ID)"
run flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
if flatpak info --user "$APP_ID" >/dev/null 2>&1; then
  echo "Already installed (user). Checking for a newer release..."
  run flatpak update --user -y "$APP_ID" || echo "Update check failed; keeping the installed version."
elif flatpak info "$APP_ID" >/dev/null 2>&1; then
  echo "Already installed (system). Checking for a newer release..."
  run flatpak update -y "$APP_ID" || echo "System-wide update needs admin rights; run: sudo flatpak update $APP_ID"
else
  echo "Installing the latest release from Flathub..."
  run flatpak install --user -y flathub "$APP_ID"
fi

# 3. Controller access (udev). Lets your logged-in user open the controller's hidraw node.
say "Controller access (udev rule)"
run sudo install -m 0644 "$RULE_SRC" "$RULE_DST"
run sudo udevadm control --reload-rules
run sudo udevadm trigger --subsystem-match=hidraw --action=change

# 4. Default config, only when you have none. Contains no logins and no console data.
say "Default settings"
if [ -f "$CONF_DIR/Chiaki.conf" ]; then
  echo "Existing config found; logins and console data are not touched."
  # Full video + audio: audio_video_disabled 0 = both on (1 audio off, 2 video off, 3 both off).
  cur="$(sed -n 's/^audio_video_disabled=//p' "$CONF_DIR/Chiaki.conf" | head -n1)"
  if [ -n "$cur" ] && [ "$cur" != "0" ]; then
    if flatpak ps --columns=application 2>/dev/null | grep -qx "$APP_ID"; then
      echo "Video/audio are turned off in your settings (value $cur) but chiaki-ng is running."
      echo "Close it and re-run this script, or enable video and audio in its Settings."
    else
      echo "Video/audio were turned off (value $cur). Turning both back on; backup kept."
      run cp -p "$CONF_DIR/Chiaki.conf" "$CONF_DIR/Chiaki.conf.before-av-$(date +%Y%m%d-%H%M%S)"
      run sed -i 's/^audio_video_disabled=.*/audio_video_disabled=0/' "$CONF_DIR/Chiaki.conf"
    fi
  else
    echo "Video and audio are enabled."
  fi
else
  run mkdir -p "$CONF_DIR"
  run install -m 0600 "$CONF_SRC" "$CONF_DIR/Chiaki.conf"
fi

# 5. Health check (never fails the install)
say "Health check"
if [ "$DRY" = 1 ]; then echo "+ $HERE/bin/doctor.sh"; else bash "$HERE/bin/doctor.sh" || true; fi

# 6. Hand over to the human: open the app so the only thing left is the sign-in.
say "Almost done"
cat <<'EOF'
Before you sign in, make sure the PS5 is ready (details: docs/PS5_SETUP.md):
  PS5 > Settings > System > Remote Play > Enable Remote Play
  PS5 > Settings > System > Power Saving > Features Available in Rest Mode:
        Stay Connected to the Internet + Enable Turning On PS5 from Network

Then, in chiaki-ng (opening now), your only steps are:
  1. Add / register your console (it should appear by itself).
  2. Sign in to your PlayStation account when the sign-in window opens.
  3. On the PS5: Settings > System > Remote Play > Link Device, and type the code shown.
(Remote Play only needs the PlayStation login. EA/game accounts are already on the PS5.)

Can't read the link code yourself? Send the console owner this message:
  "Ready to register my PS5 Remote Play. Please sign in as my profile on the PS5, open Settings > System > Remote Play > Link Device, and tell me the 8-digit code (it expires in a few minutes)."
Plug in or pair your DualSense any time. Re-run ./install.sh later to update.
EOF

# Optional: ping the console owner for the Link Device code (only if they sent a notify.conf).
if [ -f "$HERE/../notify.conf" ] && [ -t 0 ] && [ "$DRY" = 0 ]; then
  read -r -p "Need the PS5 link code from the owner? Send them a notification now? [y/N] " ans || ans=n
  if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then bash "$HERE/bin/ask-owner-for-code.sh" || true; fi
fi

if [ "$LAUNCH" = 1 ]; then
  if [ "$DRY" = 1 ]; then
    echo "+ flatpak run $APP_ID (detached)"
  elif [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
    setsid nohup flatpak run "$APP_ID" >/dev/null 2>&1 &
    echo "chiaki-ng started."
  else
    echo "No desktop session detected; start chiaki-ng from your app menu."
  fi
fi

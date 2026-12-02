#!/usr/bin/env bash
# Removes what install.sh added. Your Chiaki.conf (and so your registration/login)
# is kept unless you pass --purge-config.
set -euo pipefail
APP_ID="io.github.streetpea.Chiaki4deck"
RULE_DST="/etc/udev/rules.d/71-ps5-remoteplay-gamepads.rules"
PURGE=0
[ "${1:-}" = "--purge-config" ] && PURGE=1

echo "Removing chiaki-ng Flatpak..."
flatpak uninstall -y "$APP_ID" || true
echo "Removing udev rule (needs sudo)..."
sudo rm -f "$RULE_DST"
sudo udevadm control --reload-rules
if [ "$PURGE" = 1 ]; then
  echo "Deleting config and login data under ~/.var/app/$APP_ID ..."
  rm -rf "$HOME/.var/app/$APP_ID"
else
  echo "Config kept at ~/.var/app/$APP_ID (use --purge-config to delete it)."
fi
echo "If you ran bin/share-internet.sh, undo it with: bin/share-internet.sh --remove"

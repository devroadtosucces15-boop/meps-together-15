#!/usr/bin/env bash
# Read-only health check. Prints no keys, tokens or account data.
APP_ID="io.github.streetpea.Chiaki4deck"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF="$HOME/.var/app/$APP_ID/config/Chiaki/Chiaki.conf"
ok()   { printf '  [ ok ] %s\n' "$*"; }
bad()  { printf '  [FAIL] %s\n' "$*"; FAIL=1; }
warn() { printf '  [warn] %s\n' "$*"; }
FAIL=0

echo "App"
if flatpak info "$APP_ID" >/dev/null 2>&1; then
  ok "chiaki-ng installed ($(flatpak info "$APP_ID" | awk '/Version:/{print $2}'))"
else bad "chiaki-ng not installed: run ./install.sh"; fi

echo "Controller access"
[ -f /etc/udev/rules.d/71-ps5-remoteplay-gamepads.rules ] && ok "udev rule installed" || bad "udev rule missing: run ./install.sh"
found=0
for u in /sys/class/hidraw/hidraw*/device/uevent; do
  [ -r "$u" ] || continue
  if grep -qiE 'HID_ID=.*:0000054C:(00000CE6|00000DF2|000005C4|000009CC)' "$u"; then
    found=1; node="/dev/$(basename "$(dirname "$(dirname "$u")")")"
    if [ -r "$node" ] && [ -w "$node" ]; then ok "Sony gamepad found, $node is accessible"
    else bad "Sony gamepad found but $node is not accessible: replug it after install"; fi
  fi
done
[ "$found" = 1 ] || warn "no Sony gamepad detected right now (plug in or pair it)"

echo "Console registration"
if [ -f "$CONF" ] && grep -q '^\[registered_hosts\]' "$CONF" && grep -qE '^size=[1-9]' <(sed -n '/^\[registered_hosts\]/,/^\[/p' "$CONF"); then
  ok "a console is registered in the app"
else warn "no console registered yet: see docs/REGISTER.md"; fi

echo "Video and audio"
if [ -f "$CONF" ]; then
  av="$(sed -n 's/^audio_video_disabled=//p' "$CONF" | head -n1)"
  case "${av:-0}" in
    0) ok "video and audio streaming enabled" ;;
    1) bad "audio is turned off in chiaki-ng: run ./install.sh (with the app closed) or re-enable it in Settings" ;;
    2) bad "video is turned off in chiaki-ng (black screen): run ./install.sh (with the app closed) or re-enable it in Settings" ;;
    3) bad "video and audio are both turned off in chiaki-ng: run ./install.sh (with the app closed) or re-enable them in Settings" ;;
    *) warn "unrecognised audio_video_disabled value: $av" ;;
  esac
else warn "no config yet; defaults (video and audio on) apply"; fi

echo "Network"
if command -v python3 >/dev/null && python3 "$HERE/discover.py"; then ok "console answered discovery"
else warn "no console answered discovery (is it on, or in rest mode with network wake enabled?)"; fi

exit "$FAIL"

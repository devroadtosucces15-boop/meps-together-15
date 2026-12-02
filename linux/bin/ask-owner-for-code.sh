#!/usr/bin/env bash
# Sends the console owner a push notification: "I'm ready to register, please read me
# the Link Device code". Only runs when YOU run it. Sends a fixed message plus the
# first name you type; no IP, hostname, account or other data.
# Needs notify.conf in the repo root (the owner sends you that file privately).
# Usage: ask-owner-for-code.sh [--dry-run]
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF="$HERE/../../notify.conf"
DRY=0; [ "${1:-}" = "--dry-run" ] && DRY=1

if [ ! -f "$CONF" ]; then
  echo "No notify.conf found. Ask the owner to send you theirs, and put it in the repo's top folder."
  echo "Or just ask them for the PS5 link code yourself (PS5: Settings > System > Remote Play > Link Device)."
  exit 1
fi

# Read values as plain text (never executed).
getv() { sed -n "s/^$1=//p" "$CONF" | head -n1 | tr -d '\r"'"'"' '; }
TOPIC="$(getv NTFY_TOPIC)"; SERVER="$(getv NTFY_SERVER)"; SERVER="${SERVER:-https://ntfy.sh}"
[[ "$TOPIC"  =~ ^[A-Za-z0-9_-]{8,64}$ ]] || { echo "notify.conf: NTFY_TOPIC is missing or invalid."; exit 1; }
[[ "$SERVER" =~ ^https://[A-Za-z0-9.-]+(:[0-9]+)?$ ]] || { echo "notify.conf: NTFY_SERVER must look like https://ntfy.sh"; exit 1; }

# Once per 5 minutes, so nobody gets spammed.
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/ps5kit-last-ask"
if [ "$DRY" = 0 ] && [ -f "$STATE" ] && [ $(( $(date +%s) - $(cat "$STATE" 2>/dev/null || echo 0) )) -lt 300 ]; then
  echo "You already asked a few minutes ago. Give them a moment, then try again."
  exit 0
fi

read -r -p "Your first name (so they know it's you): " NAME
NAME="$(printf '%s' "$NAME" | tr -cd '[:alnum:] ._-' | cut -c1-40)"; NAME="${NAME:-Someone}"
MSG="$NAME is ready to register their PS5 Remote Play. On the PS5: sign in as $NAME's profile > Settings > System > Remote Play > Link Device, then tell $NAME the 8-digit code (valid a few minutes)."

if [ "$DRY" = 1 ]; then
  echo "+ POST $SERVER/<topic>  title='PS5 link code needed'"; echo "+ message: $MSG"; exit 0
fi
curl -fsS -m 15 -H "Title: PS5 link code needed" -H "Priority: high" -H "Tags: video_game" \
     -d "$MSG" "$SERVER/$TOPIC" >/dev/null \
  && { mkdir -p "$(dirname "$STATE")"; date +%s > "$STATE"; echo "Sent. Keep this window open; the owner will message you the code. Then type it into chiaki-ng."; } \
  || { echo "Could not send the message. Ask the owner for the code directly." >&2; exit 1; }

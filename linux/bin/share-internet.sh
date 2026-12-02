#!/usr/bin/env bash
# OPTIONAL. Only for a PS5 plugged by Ethernet straight into this PC.
# Creates a NetworkManager "shared" connection so the PS5 gets an address from
# the PC (10.42.0.x) and reaches the internet through the PC's other connection.
# Not needed if the PS5 and PC are both on your home router.
set -euo pipefail
NAME="ps5-share"

usage() { echo "Usage: $0 --interface <wired-iface> | --remove | --list"; }
command -v nmcli >/dev/null || { echo "Needs NetworkManager (nmcli)." >&2; exit 1; }

case "${1:-}" in
  --list)
    nmcli -t -f DEVICE,TYPE,STATE device | awk -F: '$2=="ethernet"{print}'
    ;;
  --remove)
    nmcli connection down "$NAME" 2>/dev/null || true
    nmcli connection delete "$NAME"
    echo "Removed. The PS5 will need its network set back to automatic on your router."
    ;;
  --interface)
    IF="${2:?missing interface name (see --list)}"
    nmcli -t -f DEVICE,TYPE device | grep -qx "$IF:ethernet" || { echo "$IF is not an ethernet device." >&2; exit 1; }
    echo "This will make $IF a shared (DHCP + NAT) port. It will not touch your Wi-Fi."
    read -r -p "Continue? [y/N] " a; [ "$a" = y ] || exit 1
    nmcli connection add type ethernet ifname "$IF" con-name "$NAME" ipv4.method shared ipv6.method ignore
    nmcli connection up "$NAME"
    echo "Done. On the PS5: Settings > Network > Set Up Internet > LAN, choose automatic (DHCP)."
    ;;
  *) usage; exit 2 ;;
esac

#!/usr/bin/env python3
"""Find PlayStation consoles on the local network (PS Remote Play discovery, UDP 9302).

Read-only: it sends the same discovery broadcast chiaki-ng uses and prints replies.
Usage: discover.py [console-ip]     (no argument = broadcast on every IPv4 interface)
"""
import json
import socket
import subprocess
import sys
import time

PORT = 9302
MSG = b"SRCH * HTTP/1.1\ndevice-discovery-protocol-version:00030010\n\0"


def broadcast_targets():
    try:
        rows = json.loads(subprocess.check_output(["ip", "-j", "-4", "addr"], text=True))
    except (OSError, subprocess.CalledProcessError, ValueError):
        return ["255.255.255.255"]
    out = {a["broadcast"] for r in rows for a in r.get("addr_info", []) if "broadcast" in a}
    return sorted(out) or ["255.255.255.255"]


def main():
    targets = [sys.argv[1]] if len(sys.argv) > 1 else broadcast_targets()
    found = {}
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        s.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)
        s.bind(("", 0))
        s.settimeout(0.3)
        for t in targets:
            try:
                s.sendto(MSG, (t, PORT))
            except OSError as e:
                print(f"skip {t}: {e}", file=sys.stderr)
        end = time.monotonic() + 2.5
        while time.monotonic() < end:
            try:
                data, addr = s.recvfrom(4096)
            except socket.timeout:
                continue
            lines = data.decode(errors="replace").splitlines()
            h = {k.strip().lower(): v.strip() for l in lines if ":" in l for k, v in [l.split(":", 1)]}
            found[addr[0]] = (lines[0] if lines else "", h)
    if not found:
        print("No console answered. Check: PS5 on (or rest mode with network wake), same network, Remote Play enabled.")
        return 1
    for ip, (status, h) in found.items():
        state = "READY" if status.startswith("HTTP/1.1 200") else ("REST MODE" if "620" in status else status)
        print(f"{ip}  {h.get('host-name', '?')}  type={h.get('host-type', '?')}  state={state}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

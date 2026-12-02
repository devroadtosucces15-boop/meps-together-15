# Network

## Normal case: PS5 and PC on the same router

Nothing to configure. Wired Ethernet for the PC (and ideally the PS5) gives the
smoothest stream. The discovery tool should list the console:
`windows\bin\discover.ps1` or `linux/bin/discover.py` (the doctor scripts run it).

A DHCP reservation on the router (so the PS5 keeps one IP) is recommended but
optional.

## Ports

Chiaki-ng makes **outbound** connections from the PC to the console, so a default
desktop firewall usually needs no changes. On Windows, click Allow for
**Private** networks when the firewall prompt appears the first time.

From this kit's own logs, these were observed:

- TCP **9295**: session request and control connection
- UDP **9302**: console discovery broadcast (replies come back to a random port,
  so a firewall must allow related/established replies)

Other ports (media streams, wake-up) are used by chiaki-ng but were not
verified here; see the upstream docs at <https://chiaki-ng.github.io/chiaki-ng/>.

## Cabled straight to the PC (optional)

If the PS5's Ethernet goes directly into a PC port, the PC can share its
internet connection to it. On the PS5 set Settings > Network > Set Up Internet >
LAN to automatic.

### Linux

```bash
./linux/bin/share-internet.sh --list                  # find the wired interface
./linux/bin/share-internet.sh --interface <name>      # asks before changing anything
./linux/bin/share-internet.sh --remove                # undo
```

Uses NetworkManager "shared" mode; the PS5 normally gets a `10.42.0.x` address
through the PC's other connection (such as Wi-Fi). Your Wi-Fi profile is untouched.

### Windows (manual; Internet Connection Sharing)

1. Open *Network Connections* (`ncpa.cpl`).
2. Right-click the adapter that has internet (Wi-Fi), choose *Properties* >
   *Sharing*, tick *Allow other network users to connect through this computer's
   Internet connection*, and pick the Ethernet adapter the PS5 is plugged into.
3. Windows hands the PS5 an address in `192.168.137.x`. To undo, untick the box.

This is not scripted on purpose: ICS changes the Ethernet adapter's address and
is easy to leave half-configured. Prefer connecting the PS5 to your router if you can.

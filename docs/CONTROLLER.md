# Controller

A **DualSense** (or DualSense Edge / DualShock 4) works over **USB** or
**Bluetooth**. No remapping is needed; chiaki-ng reads it directly and forwards
buttons, sticks, triggers, touchpad, gyro and (when available) haptics.

## Both systems

- **USB is the most reliable** for haptics and lowest latency. For Bluetooth,
  pair it through your system's normal Bluetooth settings.
- **Avoid two programs grabbing the pad.** Close Steam (or turn off its
  PlayStation controller support) while streaming.
- **After streaming over Bluetooth**, press the PS button to reconnect the pad to
  a nearby PS5 if it does not return on its own.
- **In-app mappings**: chiaki-ng has its own controller mapping screen if you
  want to change a button. This kit ships no custom mapping.

## Linux

`linux/install.sh` installs `linux/udev/71-ps5-remoteplay-gamepads.rules`, which
grants your logged-in user access to the gamepad's hidraw node. Replug the
controller afterwards. `linux/bin/doctor.sh` confirms access. For DualSense
haptics on Linux, the upstream project notes PipeWire is required.

## Windows

No driver or rule is needed: Windows exposes the DualSense directly. If the
controller is ignored, close **DS4Windows** (or disable *Hide DS4 Controller*)
and **Steam**, which can take exclusive control. `windows\bin\doctor.ps1`
warns when either is running.

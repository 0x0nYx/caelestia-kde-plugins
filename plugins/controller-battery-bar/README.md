# Controller Battery Bar

A plugin for [caelestia-kde](https://github.com/caelestia-kde/caelestia) that
shows the battery of connected game controllers in the bar as the device itself:
the glyph is a controller, and only the charged part of it is painted. A
half-drawn controller reads as half a battery at a glance, which a solid
green/amber/red icon does not.

| Level | Colour |
| --- | --- |
| above 30%, or plugged in | green |
| 10% to 30% | amber |
| below 10% | error (red) |

Hovering an icon names the device and shows its exact percentage. Clicking opens
a popout with the device's charge state, energy and capacity (Wh), power draw
(W), time until full or empty, battery health, MAC address and the sysfs device
name.

By default the bar shows one icon, for the device closest to running out (a
device on its dock is not allowed to mask one that is about to die), and the
popout lists every connected device. Turn on **One icon per device** to draw one
icon per device instead, each opening its own details.

The widget only lives in the panel and hides itself when nothing with a battery
is connected. It is visible while playing fullscreen games, when the desktop is
not.

*Not affiliated with or endorsed by Sony Interactive Entertainment or Valve.
PlayStation, PS5, DualSense and Steam are trademarks of their respective
owners.*

## How it finds devices

Battery data comes from UPower, which reads it from the kernel, so a device only
shows up while the kernel exposes a battery for it. A wireless Steam controller
can disappear from the list while the Steam client is running, because Steam
takes the device over.

A device counts as a controller when UPower reports it as gaming input or when
its sysfs path or model matches `steam`, `ps-controller`/`dualsense`/
`dualshock`, `xbox`, or `controller`/`gamepad`/`joystick`. Turn on **Also list
mice, keyboards and headsets** to give the other battery-powered peripherals an
icon too; each one gets the glyph for its kind (headset, keyboard, mouse, phone,
watch, ...).

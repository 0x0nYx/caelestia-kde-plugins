This is a plugin for [caelestia-kde](https://github.com/caelestia-kde/caelestia) to show the battery level of PS5, Steam or any other controllers and other peripherals.

*Not affiliated with or endorsed by Sony Interactive Entertainment or Valve. PlayStation, PS5, DualSense and Steam are trademarks of their respective owners.*

![Fullscreen-Demo](images/Fullscreen-Demo.jpeg)

## Customizing

The panel is movable across the whole desktop and saves its position across reboots. You can reset the position to the default by double clicking it.
[DesktopWidget.qml](DesktopWidget.qml) features a ton of customizing options in the `Tweak these` block near the top which should make adjusting to your preference easy. This is also where you can adjust the default position that double clicking resets to. If you want to use different icons to the default ones just replace them with the exact file name in `/icons`. 
When just one or no controller is connected the panel simply resizes or hides completely.

## Colour by battery level

Turn on **Colour by battery level** in the plugin's settings to colour the ring, icon and percentage like a traffic light instead of the theme accent, using the same levels as [controller-battery-bar](../controller-battery-bar):

| Level | Colour |
| --- | --- |
| above 30%, or plugged in | green |
| 10% to 30% | amber |
| below 10% | red (the theme's error colour) |

The levels and colours can be changed in the `Tweak these` block (`warnLevel`, `criticalLevel`, `okColour`, `warnColour`). With the setting off, the widget keeps the theme colours and only turns red at `lowThreshold`.

## Other peripherals

Turn on **Also list mice, keyboards and headsets** in the plugin's settings to give every other battery-powered peripheral a ring too. Controllers are always listed first, then headsets, mice, keyboards, touchpads, phones and watches.

Devices are recognised the same way as in [controller-battery-bar](../controller-battery-bar): UPower's own device type is used first, and the sysfs path and model name cover the devices the kernel reports as unknown (most controllers and wireless headsets). A device counts as a controller when UPower reports it as gaming input or its name matches `steam`, `dualsense`/`dualshock`/`ps-controller`, `xbox`, or `controller`/`gamepad`/`joystick`.

Controllers keep the SVG artwork from `/icons`. Every other kind is drawn with its Material Symbols glyph (headset, mouse, keyboard, ...). To use your own artwork for a kind, drop an SVG into `/icons` and add it to `kindIcons` in the `Tweak these` block, e.g. `mouse: "icons/mouse.svg"`.

A 🗲 icon next to the percentage means the controller is charging. If the controller finished charging, the 🗲 icon stays for as long as it is still plugged in.

## Known limitations

### Steam controller only shows up while Steam is closed

The widget reads battery levels from UPower, which gets them from the kernel. For a wireless Steam controller (tested with the Steam Controller Puck, `28de:1304`), the kernel's `hid-steam` driver exposes a battery only while the Steam client is **not** running. As far as I can tell, the driver steps aside when Steam opens the controller directly (Steam Input), and the battery entry disappears until Steam is closed.

- **Steam running:** the Steam controller is missing from the widget (and from `upower -e`). Steam's own UI still shows its battery level.
- **Steam closed:** the controller appears with its battery level as soon as it is awake and connected.
- **PS5 (DualSense):** not affected; it is exposed by the `hid-playstation` driver whether or not Steam is running.

To check what your system exposes:

```bash
upower -e
ls /sys/class/power_supply/
```

If a controller is not listed there, the widget cannot show it. This is a limitation of the kernel/UPower side, not of the widget.

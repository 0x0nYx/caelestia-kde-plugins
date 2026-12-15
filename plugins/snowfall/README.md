# Snowfall

A winter scene for [Caelestia](https://github.com/caelestia-kde/caelestia) that
lives on the desktop, over the wallpaper and under your widgets:

## Settings

| Setting | What it does | Default |
| --- | --- | --- |
| Show the winter scene | Master switch. Off draws nothing at all. | on |
| Snowflakes per screen | Approximate number of flakes emitted per screen. Wind can carry some offscreen. | `120` |
| Fall speed | 1 is a slow float, 10 is a squall. | `4` |
| Wind | Sideways drift. At `0` flakes sway gently without a sustained gust; at `10` they drift further. | `3` |
| Snow color | White or Icy blue. | White |
| Snow banks along the bottom | The settling banks. | on |
| Frosted screen edges | The frost vignette. | on |
| String of lights along the top | The garland. | on |
| Twinkle the lights | Animate the bulbs; off leaves them steadily lit. | on |
| Snow only when it is snowing outside | Show falling snow and banks only when the shell reports snow. | off |
| Mouse interactions with snow banks | Click or drag to move snow. Unavailable when banks are off; its setting is remembered. | off |
| Other winter scene interactions | Push flakes, wipe frost, toggle bulbs, and dig with the keyboard. | off |
| Show the winter fox | A fox explores the desktop, plays in snow, and can be picked up and tossed. | on |

Changes apply automatically. If you had play mode enabled before upgrading,
both interaction options remain enabled. Desktop widgets and icons receive
clicks and drags before the winter scene; play on an empty part of the desktop.
To dig with the keyboard, click the desktop, press Tab to focus the snowbank,
then use the arrow keys and Space. This depends on desktop keyboard focus.

The wind-shaped snow you move settles and gradually refills during snowfall.
The fox can be dragged at its larger drawn size, including when snow is hidden;
its snow interactions pause when snow is hidden. Animation follows the shell's
animation preference.

The grayed-out setting requires a shell version that supports dependent plugin
settings. On older shells, the control remains visible but has no effect while
snow banks are off.

Weather mode uses the shell's configured weather location and current
conditions. If weather is unavailable, falling snow and banks stay hidden
until snow is reported. Frost and lights remain controlled independently.
Older wiped frost returns after enough additional wiping.

If the desktop feels heavy on a large or high-refresh monitor, lower **Snowflakes
per screen** or turn off the lights.

## License and credits

Plugin code is GPL-3.0-or-later. See [LICENSE](LICENSE).

Fox sprite by [Elthen](https://linktr.ee/elthen), included with the permission
reported by the plugin author. The sprite is not GPL-licensed; Elthen retains
its rights. The [published asset license](https://www.patreon.com/elthen/posts/licensing-27430241)
prohibits redistribution without separate permission.

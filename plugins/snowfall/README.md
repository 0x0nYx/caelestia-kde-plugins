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
| Snow colour | White, Icy blue or Pale gold. | White |
| Snow banks along the bottom | The settling banks. | on |
| Frosted screen edges | The frost vignette. | on |
| String of lights along the top | The garland. | on |
| Twinkle the lights | Animate the bulbs; off leaves them steadily lit. | on |
| Snow only when it is snowing outside | Show falling snow and banks only when the shell reports snow. | off |
| Play with the winter scene | Enable pointer interactions with snow, banks, bulbs and frost. | off |

After changing settings, select **Done** to rebuild the widget with the new
values.

Weather mode uses the shell's configured weather location and current
conditions. If weather is unavailable, falling snow and banks stay hidden
until snow is reported. Frost and lights remain controlled independently.
Older wiped frost returns after enough additional wiping.

If the desktop feels heavy on a large or high-refresh monitor, lower **Snowflakes
per screen** or turn off the lights.

## Licence

GPL-3.0-or-later, like the shell. See [LICENSE](LICENSE).

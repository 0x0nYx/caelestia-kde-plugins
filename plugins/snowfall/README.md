# Snowfall

A winter scene for [Caelestia](https://github.com/caelestia-kde/caelestia) that
lives on the desktop, over the wallpaper and under your widgets:

- **Snow** falls from above the top edge to below the bottom one, with varied
  size, opacity and speed, drifting with the wind and swaying as it goes.
- **Banks** of snow settle along the bottom edge. They start as a light dusting
  and grow for the first half hour of active snowfall, then hold where they are.
  Their growth is saved separately for each screen across widget rebuilds.
- **Frost** creeps in from the four screen edges.
- **Lights** hang along the top edge on a sagging cord. They can twinkle on
  their own periods or stay steadily lit.

By default the scene is click-through. Turn on **Play with the winter scene**
to push falling flakes with the pointer, dig into the snowbanks, click bulbs
on or off, and wipe frost by dragging along the edges. Play mode captures
desktop input over the scene; turn it off to restore normal desktop clicks.
Dug shapes and other play changes reset when the widget is rebuilt. When the
desktop accepts keyboard focus, click the desktop, then Tab to the snowbank,
move with the arrow keys and press Space to dig. Keyboard access depends on the
shell's desktop focus configuration.

## Adding it

Install and enable the plugin in the shell's plugin page. Its background widget
is registered automatically and covers the screen.

Each monitor gets its own scene, so **Snowflakes per screen** applies per screen.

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

## Where it draws

The widget is registered with `z: 2`, which puts it above the wallpaper and
below widget cards (Controller Battery uses `4`, Wallpaper Depth's foreground
`8`). To let the snow fall in front of those cards instead, raise the `z` of the
`backgroundWidgets` entry in `metadata.json`.

Snow and frost follow the shell's light and dark theme: on a light wallpaper the
bank takes a cool near-white and the frost is denser, because plain white would
vanish otherwise.

If the bar sits along the top or the bottom, the garland and the snow banks are
inset by the bar's thickness so the bar does not cover them.

## Performance

Snow is batched using Qt Quick Particles. The plugin runs no external processes
and downloads nothing. Animation stops when the scene is disabled.

If the desktop feels heavy on a large or high-refresh monitor, lower **Snowflakes
per screen** or turn off the lights.

## Licence

GPL-3.0-or-later, like the shell. See [LICENSE](LICENSE).

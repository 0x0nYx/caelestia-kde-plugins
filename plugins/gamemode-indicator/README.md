# Game mode indicator

A green gamepad appears in the bar while game mode is active. It reacts to both
game mode sources:

- Caelestia's own game mode (the quick toggle). The shell already announces
  that change, so the plugin only draws the icon.
- Feral GameMode (`gamemoded`), i.e. anything launched with `gamemoderun`. The
  plugin announces when such a session starts and stops, using the shell's own
  toast, so it looks and lands exactly like the built-in game mode toast.

Announcements follow the shell's game mode toast setting, so turning that off
silences the plugin too.

## Installation

Add the **Game mode indicator** widget to a bar section from the bar editor
(Nexus, then panels, then the bar you want). No configuration needed.

`gamemoded` is optional: without it the plugin simply follows Caelestia's game
mode. Its status is polled every four seconds, and if the `gamemoded` binary is
not installed the plugin stops polling after the first attempt.

# Workspace Clock

A Material-style desktop clock for the Omarchy shell. It runs as a regular
Omarchy `overlay` plugin inside `omarchy-shell`; it does not start a separate
Quickshell process or install a systemd service.

![Workspace Clock preview](preview.png)

The overlay starts visible when enabled. The shell can show and hide it with
`open` and `close`, and it can be toggled over IPC:

```sh
omarchy-shell shell toggle zm.workspace-clock '{}'
```

## Install and update

Install it through Omarchy's plugin manager. This clones the repo into
`~/.config/omarchy/plugins/zm.workspace-clock`, validates it, and enables it:

```sh
omarchy plugin add https://github.com/zmata535-dev/empty-workspace-clock.git --enable
```

Update it through Omarchy as well. The update command shows the changes before
fast-forwarding the installed plugin:

```sh
omarchy plugin update zm.workspace-clock
```

To remove it:

```sh
omarchy plugin remove zm.workspace-clock
```

The configuration stays at `~/.config/zm-desktop-clock/config.json`, so
existing layout settings are preserved. By default, the clock follows the
active Omarchy theme: hours use `light_foreground`, minutes use `accent`, the
date uses `foreground`, and text shadows use `dark_background`.

Dim-It's **Empty Workspace Clock** controls can restore this theme palette or
generate a saved palette with contrast-selected hour, minute, and date text,
theme-derived glow colors, and a contrasting date outline.

The same controls can set **Only on empty workspace**. When enabled, the overlay
hides while the focused Hyprland workspace has any window and appears again
when that workspace becomes empty.

## Configure

Edit `~/.config/zm-desktop-clock/config.json`. The clock watches the file and
applies changes as they are saved. Settings include the time format, date,
font scale, overlap, position, card, opacity, and theme or custom colors.

## Files

- `DesktopClock.qml` — clock overlay and its configuration handling.
- `ThemeColors.qml` — reads colors from the active Omarchy theme.
- `fonts/RobotoFlex.ttf` — bundled Roboto Flex font.
- `preview.png` — screenshot of the clock.

## License

MIT. See [LICENSE](LICENSE).

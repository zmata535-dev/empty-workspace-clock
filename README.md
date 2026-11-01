# zm-desktop-clock

A sleek, modern Material Design overlapping desktop clock built on **Quickshell** and Wayland layer-shell.

![Desktop Clock Preview](preview.png)

## Highlights

- **Overlapping Typography**: Variable font styling with custom horizontal and vertical overlap calculation.
- **Dynamic Theming**: Automatically synchronizes with Omarchy / system desktop colors (`colors.toml`), supporting custom or template color palettes.
- **Clean Lifecycle**: Runs as an independent user systemd service. Clean instant enable, disable, and reload without hanging or polluting window managers.
- **Date Support**: Formatted date display with custom alignment and position offsets.
- **Multi-Monitor**: Automatically spans and renders properly across Wayland screens via layer-shell bottom layer.

## Quick Start

### Installation

Clone the repository and run the install script:

```bash
git clone https://github.com/zmata535-dev/zm-desktop-clock.git
cd zm-desktop-clock
chmod +x install.sh uninstall.sh toggle.sh
./install.sh
```

### Management

Start, stop, or toggle cleanly using systemd or the bundled script:

```bash
# Toggle on / off cleanly
./toggle.sh

# Or manage directly with systemctl
systemctl --user start zm-desktop-clock
systemctl --user stop zm-desktop-clock
systemctl --user restart zm-desktop-clock
systemctl --user status zm-desktop-clock
```

To remove the service:

```bash
./uninstall.sh
```

## Configuration

Configuration is stored in `~/.config/zm-desktop-clock/config.json`. The clock monitors this file and applies changes instantaneously on save.

Example:
```json
{
  "overlapY": 40.8,
  "overlapX": 96.9,
  "is12Hour": false,
  "fontScale": 0.83,
  "fontSizeScale": 1.44,
  "showTextShadow": true,
  "opacity": 0.92,
  "showCard": false,
  "showDate": true,
  "minutesInFront": true,
  "minutesOnTop": false,
  "colorMode": "theme",
  "hourColor": "#6c6d7e",
  "minuteColor": "#ffffff",
  "cardColor": "#111216",
  "fontFamily": "Roboto Flex",
  "xRatio": 0.5,
  "yRatio": 0.1667
}
```

### Options

| Option | Type | Default | Description |
|---|---|---|---|
| `overlapY` | number | `50.0` | Vertical overlap percentage (0 - 100) |
| `overlapX` | number | `50.0` | Horizontal overlap offset percentage |
| `is12Hour` | boolean | `true` | 12-hour vs 24-hour mode |
| `fontScale` | number | `1.0` | Overall clock scale |
| `fontSizeScale` | number | `1.0` | Relative digit size scale |
| `showDate` | boolean | `false` | Whether to display current date |
| `showCard` | boolean | `true` | Background card backdrop |
| `colorMode` | string | `"dark"` | `"dark"`, `"theme"`, or `"custom"` |
| `xRatio` | number | `0.5` | Horizontal anchor ratio across screen |
| `yRatio` | number | `0.38` | Vertical anchor ratio down screen |

## License

MIT © [zmata535-dev](https://github.com/zmata535-dev)

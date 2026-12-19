import Quickshell
import Quickshell.Io
import QtQuick

// Reads Omarchy theme colors directly from colors.toml.
// Falls back to sensible defaults when the file is missing.
QtObject {
  id: root

  readonly property string home: Quickshell.env("HOME")
  readonly property string colorsPath: home + "/.local/state/omarchy/current/theme/colors.toml"

  property color foreground: "#cacccc"
  property color background: "#101315"
  property color accent:     "#cacccc"
  property color muted:      "#707880"
  property color lightForeground: "#b6b8b7"
  property color brightForeground: "#bfc0bf"
  property color darkBackground: "#000008"

  function stripComment(value) {
    var quoted = false
    var quote = ""
    for (var i = 0; i < value.length; i++) {
      var ch = value.charAt(i)
      if (quoted) {
        if (ch === quote) quoted = false
      } else if (ch === "\"" || ch === "'") {
        quoted = true
        quote = ch
      } else if (ch === "#") {
        return value.substring(0, i).replace(/\s+$/g, "")
      }
    }
    return value.replace(/\s+$/g, "")
  }

  function parseToml(raw) {
    if (!raw || String(raw).trim().length === 0) return
    var lines = String(raw).split("\n")
    for (var i = 0; i < lines.length; i++) {
      var line = lines[i].replace(/^\s+|\s+$/g, "")
      if (line.length === 0 || line.charAt(0) === '#' || line.charAt(0) === '[') continue
      var eq = line.indexOf('=')
      if (eq < 0) continue
      var key = line.substring(0, eq).replace(/^\s+|\s+$/g, "")
      var val = stripComment(line.substring(eq + 1).replace(/^\s+|\s+$/g, ""))
      // Strip surrounding TOML basic or literal string quotes.
      if (val.length >= 2 && ((val.charAt(0) === '"' && val.charAt(val.length - 1) === '"')
          || (val.charAt(0) === "'" && val.charAt(val.length - 1) === "'")))
        val = val.substring(1, val.length - 1)
      if (!/^#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$/.test(val)) continue
      if (key === "foreground") root.foreground = val
      else if (key === "background") root.background = val
      else if (key === "accent") root.accent = val
      else if (key === "muted") root.muted = val
      else if (key === "light_foreground") root.lightForeground = val
      else if (key === "bright_foreground") root.brightForeground = val
      else if (key === "dark_background") root.darkBackground = val
    }
  }

  property FileView colorsFile: FileView {
    path: root.colorsPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.parseToml(text())
  }

  Component.onCompleted: {
    if (colorsFile) colorsFile.reload()
  }
}

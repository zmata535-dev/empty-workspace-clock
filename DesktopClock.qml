import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Effects

Item {
  id: root

  // Omarchy mounts this as a keep-loaded overlay. It starts visible when the
  // plugin is enabled and remains summonable/hideable through shell IPC.
  property bool opened: true
  property int workspaceRevision: 0

  function open() { opened = true }
  function close() { opened = false }
  function refreshWorkspaceState() {
    Hyprland.refreshWorkspaces()
    Hyprland.refreshToplevels()
    root.workspaceRevision++
  }

  // Theme colors watcher for standalone operation
  ThemeColors {
    id: themeColors
  }

  // Variable font Roboto Flex bundled with the app (OFL)
  FontLoader {
    id: bundledFont
    source: Qt.resolvedUrl("fonts/RobotoFlex.ttf")
  }

  readonly property string configPath: Quickshell.env("HOME") + "/.config/zm-desktop-clock/config.json"

  readonly property var defaults: ({
    overlapY: 50.0,
    overlapX: 50.0,
    overlap: 50.0,
    is12Hour: true,
    fontScale: 1.0,
    fontSizeScale: 1.0,
    showTextShadow: true,
    opacity: 0.95,
    showCard: true,
    showDate: false,
    minutesInFront: true,
    minutesOnTop: false,
    colorMode: "theme",
    hourColor: "#b6b8b7",
    minuteColor: "#677cb0",
    dateColor: "#bfc0bf",
    cardColor: "#111216",
    fontFamily: "Roboto Flex",
    xRatio: 0.5,
    xOffset: 0,
    yRatio: 0.38,
    showIcon: true,
    namespace: "zm.desktop-clock"
  })

  property var settings: root.defaults
  property string _lastRaw: ""
  property bool _configApplied: false

  function num(v, fallback) {
    if (v === null || v === undefined || v === "") return fallback
    var n = Number(v)
    return isNaN(n) ? fallback : n
  }

  readonly property real clockScale: root.num(root.settings.fontScale, 1.0)
  readonly property real fontSizeScale: root.num(root.settings.fontSizeScale, 1.0)
  readonly property real clockOpacity: root.num(root.settings.opacity, 0.95)
  readonly property real xRatio: root.num(root.settings.xRatio, 0.5)
  readonly property real xOffset: root.num(root.settings.xOffset, 0)
  readonly property real yRatio: root.num(root.settings.yRatio, 0.38)

  // Two overlap scales: Vertical and Horizontal
  readonly property real overlapYPercent: Math.max(0, Math.min(100, root.num(root.settings.overlapY !== undefined ? root.settings.overlapY : root.settings.overlap, 50)))
  readonly property real overlapXPercent: Math.max(0, Math.min(100, root.num(root.settings.overlapX !== undefined ? root.settings.overlapX : 50, 50)))

  readonly property bool showCard: root.settings.showCard !== false
  readonly property bool showDate: root.settings.showDate === true
  readonly property bool showTextShadow: root.settings.showTextShadow !== false
  readonly property bool minutesInFront: root.settings.minutesInFront !== false
  readonly property bool minutesOnTop: root.settings.minutesOnTop === true
  readonly property bool onlyOnEmptyWorkspace: root.settings.onlyOnEmptyWorkspace === true
  readonly property bool activeWorkspaceEmpty: {
    var revision = root.workspaceRevision
    var workspace = Hyprland.focusedWorkspace
    if (!workspace) return false
    var activeId = Number(workspace.id)
    var activeName = String(workspace.name || "")
    var windows = Hyprland.toplevels ? Hyprland.toplevels.values : []
    for (var i = 0; i < windows.length; i++) {
      var window = windows[i]
      if (!window) continue
      var ipc = window.lastIpcObject || ({})
      var windowWorkspace = window.workspace || ipc.workspace || ({})
      if (ipc.pinned === true) return false
      if ((activeId > 0 && Number(windowWorkspace.id) === activeId)
          || (activeName && String(windowWorkspace.name || "") === activeName)) return false
    }
    return true
  }
  readonly property bool shouldShowClock: root.opened
    && (!root.onlyOnEmptyWorkspace || root.activeWorkspaceEmpty)

  // Font resolution
  readonly property string activeFont: (root.settings.fontFamily && root.settings.fontFamily.length > 0)
    ? root.settings.fontFamily
    : "Roboto Flex"

  // Material 3 Colors, Dark Template, Custom, and Theme roles
  readonly property color activeHourColor: {
    if (root.settings.emptyWorkspaceClockColorMode === "generated")
      return root.savedClockColor("hourText", themeColors.lightForeground)
    var mode = String(root.settings.colorMode || root.defaults.colorMode)
    if (mode === "dark") return Qt.color("#6c6d7e") // Deep dark slate
    if (mode === "theme") return themeColors.lightForeground
    if (mode === "custom" && root.settings.hourColor) return Qt.color(root.settings.hourColor)
    return Qt.rgba(232/255, 222/255, 248/255, 1.0) // Opaque Material lavender
  }

  readonly property color activeMinuteColor: {
    if (root.settings.emptyWorkspaceClockColorMode === "generated")
      return root.savedClockColor("minuteText", themeColors.accent)
    var mode = String(root.settings.colorMode || root.defaults.colorMode)
    if (mode === "dark") return Qt.color("#ffffff") // Crisp solid white in front
    if (mode === "theme") return themeColors.accent
    if (mode === "custom" && root.settings.minuteColor) return Qt.color(root.settings.minuteColor)
    return Qt.rgba(208/255, 188/255, 255/255, 1.0) // Solid Material lavender
  }

  readonly property color activeDateColor: {
    if (root.settings.emptyWorkspaceClockColorMode === "generated")
      return root.savedClockColor("dateText", themeColors.foreground)
    if (String(root.settings.colorMode || root.defaults.colorMode) === "custom" && root.settings.dateColor)
      return Qt.color(root.settings.dateColor)
    if (String(root.settings.colorMode || root.defaults.colorMode) === "theme") return themeColors.foreground
    return root.activeMinuteColor
  }

  readonly property color activeShadowColor: String(root.settings.colorMode || root.defaults.colorMode) === "theme"
    ? themeColors.darkBackground
    : Qt.rgba(0, 0, 0, 0.40)

  readonly property color activeHourGlowColor: root.settings.emptyWorkspaceClockColorMode === "generated"
    ? root.savedClockColor("hourGlow", themeColors.accent) : root.activeShadowColor
  readonly property color activeMinuteGlowColor: root.settings.emptyWorkspaceClockColorMode === "generated"
    ? root.savedClockColor("minuteGlow", themeColors.lightForeground) : root.activeShadowColor
  readonly property color activeDateGlowColor: root.settings.emptyWorkspaceClockColorMode === "generated"
    ? root.savedClockColor("dateGlow", themeColors.accent) : root.activeShadowColor
  readonly property color activeDateOutlineColor: root.settings.emptyWorkspaceClockColorMode === "generated"
    ? root.savedClockColor("dateOutline", themeColors.darkBackground)
    : (String(root.settings.colorMode || root.defaults.colorMode) === "theme" ? themeColors.darkBackground : root.activeShadowColor)

  readonly property color activeCardColor: {
    var mode = String(root.settings.colorMode || root.defaults.colorMode)
    if (mode === "dark") return Qt.color("#111216") // Deep pitch obsidian card
    if (mode === "theme") return themeColors.background
    if (mode === "custom" && root.settings.cardColor) return Qt.color(root.settings.cardColor)
    return Qt.color("#1b1b22") // Material card container
  }

  readonly property color activeBorderColor: {
    var mode = String(root.settings.colorMode || root.defaults.colorMode)
    if (mode === "theme") return Qt.rgba(themeColors.lightForeground.r, themeColors.lightForeground.g, themeColors.lightForeground.b, 0.55)
    if (mode === "dark") return Qt.rgba(1, 1, 1, 0.35)
    return Qt.rgba(1, 1, 1, 0.35)
  }

  // Vertical overlap formula: 0% -> -10px, 100% -> -95px
  readonly property real minTranslateY: -10 * root.fontSizeScale
  readonly property real maxTranslateY: -95 * root.fontSizeScale
  readonly property real targetTranslateY: minTranslateY + ((overlapYPercent / 100) * (maxTranslateY - minTranslateY))
  readonly property real effectiveTranslateY: targetTranslateY * root.clockScale

  // Horizontal overlap formula: 0% -> -80px (shift left), 50% -> 0px (centered), 100% -> +80px (shift right)
  readonly property real minTranslateX: -80 * root.fontSizeScale
  readonly property real maxTranslateX: 80 * root.fontSizeScale
  readonly property real targetTranslateX: minTranslateX + ((overlapXPercent / 100) * (maxTranslateX - minTranslateX))
  readonly property real effectiveTranslateX: targetTranslateX * root.clockScale

  function applyRaw(raw) {
    if (!raw || String(raw).trim().length === 0) {
      root._configApplied = true
      return
    }
    if (raw === root._lastRaw) {
      root._configApplied = true
      return
    }
    root._lastRaw = raw
    try {
      var parsed = JSON.parse(raw)
      var merged = {}
      for (var k in root.defaults) merged[k] = root.defaults[k]
      for (var p in parsed) if (parsed.hasOwnProperty(p)) merged[p] = parsed[p]
      root.settings = merged
      root._configApplied = true
    } catch (e) {
      root._configApplied = true
    }
  }

  function setField(key, value) {
    var next = {}
    for (var k in root.settings) next[k] = root.settings[k]
    next[key] = value
    root.settings = next
  }

  function savedClockColor(key, fallback) {
    var colors = root.settings.emptyWorkspaceClockColors
    if (!colors || typeof colors !== "object" || typeof colors[key] !== "string") return fallback
    var color = Qt.color(colors[key])
    return color && color.a > 0 ? color : fallback
  }

  function resetLayout() {
    root.settings = root.defaults
    root.saveConfig()
  }

  function saveConfig() {
    var s = root.settings
    var json = JSON.stringify({
      "overlapY": Number(root.num(s.overlapY !== undefined ? s.overlapY : s.overlap, 50).toFixed(1)),
      "overlapX": Number(root.num(s.overlapX, 50).toFixed(1)),
      "overlap": Number(root.num(s.overlapY !== undefined ? s.overlapY : s.overlap, 50).toFixed(1)),
      "is12Hour": s.is12Hour !== false,
      "fontScale": Number(root.num(s.fontScale, 1.0).toFixed(4)),
      "fontSizeScale": Number(root.num(s.fontSizeScale, 1.0).toFixed(4)),
      "showTextShadow": s.showTextShadow !== false,
      "opacity": Number(root.num(s.opacity, 0.95).toFixed(2)),
      "showCard": s.showCard !== false,
      "showDate": s.showDate === true,
      "minutesInFront": s.minutesInFront !== false,
      "minutesOnTop": s.minutesOnTop === true,
      "onlyOnEmptyWorkspace": s.onlyOnEmptyWorkspace === true,
      "colorMode": String(s.colorMode || "theme"),
      "hourColor": String(s.hourColor || "#b6b8b7"),
      "minuteColor": String(s.minuteColor || "#677cb0"),
      "dateColor": String(s.dateColor || "#bfc0bf"),
      "emptyWorkspaceClockColorMode": String(s.emptyWorkspaceClockColorMode || "default"),
      "emptyWorkspaceClockColors": s.emptyWorkspaceClockColors || ({}),
      "cardColor": String(s.cardColor || "#111216"),
      "fontFamily": String(s.fontFamily || "Roboto Flex"),
      "showIcon": s.showIcon !== false,
      "xRatio": Number(root.xRatio.toFixed(4)),
      "xOffset": Number(root.xOffset.toFixed(1)),
      "yRatio": Number(root.yRatio.toFixed(4)),
      "namespace": s.namespace || "zm.desktop-clock"
    }, null, 2) + "\n"

    root._lastRaw = json
    if (configFile && typeof configFile.setText === "function") {
      configFile.setText(json)
    } else {
      Quickshell.execDetached(["bash", "-c", "mkdir -p \"$HOME/.config/zm-desktop-clock\" && cat > \"" + root.configPath + "\" <<'ZM_CLOCK_SAVE_EOF'\n" + json + "ZM_CLOCK_SAVE_EOF\n"])
    }
  }

  // Reactive FileView for instantaneous disk reload
  property FileView configFile: FileView {
    path: root.configPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.applyRaw(text())
    onLoadFailed: root._configApplied = true
  }

  Component.onCompleted: {
    if (configFile) configFile.reload()
    root.refreshWorkspaceState()
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      var name = String(event && event.name ? event.name : "")
      if (["openwindow", "closewindow", "movewindow", "movewindowv2", "workspace",
          "workspacev2", "focusedmon", "focusedmonv2", "activewindow", "activewindowv2",
          "changefloatingmode", "activespecial", "activespecialv2"].indexOf(name) >= 0)
        Qt.callLater(root.refreshWorkspaceState)
    }
  }

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  readonly property string hoursString: {
    var d = clock.date
    var h = d.getHours()
    if (root.settings.is12Hour !== false) {
      h = h % 12
      if (h === 0) h = 12
    }
    return (h < 10 ? "0" : "") + h
  }

  readonly property string minutesString: {
    var d = clock.date
    var m = d.getMinutes()
    return (m < 10 ? "0" : "") + m
  }

  readonly property string dateString: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: panel
      required property var modelData

      screen: modelData
      visible: root.shouldShowClock
      anchors { top: true; bottom: true; left: true; right: true }
      color: "transparent"
      updatesEnabled: true
      mask: Region {}

      WlrLayershell.namespace: root.settings.namespace || "zm.desktop-clock"
      WlrLayershell.layer: WlrLayer.Bottom
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      exclusionMode: ExclusionMode.Ignore

      Item {
        id: surface
        anchors.fill: parent

        Item {
          id: widgetContainer
          visible: root._configApplied
          x: Math.round(surface.width * root.xRatio - width / 2 + root.xOffset)
          y: Math.round(surface.height * root.yRatio - height / 2)
          opacity: root.clockOpacity
          width: Math.max(
            Math.round(400 * root.clockScale),
            Math.ceil(2 * (dateDisplay.implicitWidth + (root.showCard ? 20 * root.clockScale : 0)) - hourDisplay.width)
          )
          height: Math.round(root.showCard
            ? (root.showDate ? (dateDisplay.y + dateDisplay.contentHeight + 20 * root.clockScale) : (clockDisplay.clockBottomY + 22 * root.clockScale))
            : (root.showDate ? (dateDisplay.y + dateDisplay.contentHeight) : clockDisplay.clockBottomY))
          // Subtle box-shadow under card
          Rectangle {
            id: cardShadow
            visible: root.showCard
            anchors.fill: cardFrame
            anchors.topMargin: Math.round(12 * root.clockScale)
            anchors.bottomMargin: Math.round(-12 * root.clockScale)
            radius: cardFrame.radius
            color: "#33000000"
            z: 0
          }

          // Card frame
          Rectangle {
            id: cardFrame
            anchors.fill: parent
            radius: Math.round(28 * root.clockScale)
            color: root.showCard ? root.activeCardColor : "transparent"
            border.color: root.showCard ? root.activeBorderColor : "transparent"
            border.width: root.showCard ? Math.max(1, Math.round(root.clockScale)) : 0
            z: 1

            Item {
              id: clockDisplay
              anchors.fill: parent
              anchors.margins: root.showCard ? Math.round(20 * root.clockScale) : 0
              readonly property real clockBottomY: Math.max(hourDisplay.y + hourDisplay.contentHeight, minuteDisplay.y + minuteDisplay.contentHeight)

              Text {
                id: hourDisplay
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.minutesOnTop
                   ? Math.round(minuteDisplay.y + (83.2 * root.clockScale * root.fontSizeScale) + root.effectiveTranslateY)
                   : Math.round(10 * root.clockScale)
                font.family: root.activeFont
                font.weight: Font.Bold
                font.pixelSize: Math.round(152 * root.clockScale * root.fontSizeScale)
                font.letterSpacing: -6 * root.clockScale * root.fontSizeScale
                lineHeight: 0.8
                lineHeightMode: Text.ProportionalHeight
                layer.enabled: true
                layer.effect: MultiEffect {
                  autoPaddingEnabled: true
                  shadowEnabled: root.showTextShadow
                  shadowColor: root.activeHourGlowColor
                  shadowBlur: 0.35
                  shadowOpacity: 1.0
                  shadowHorizontalOffset: 0
                  shadowVerticalOffset: 0
                }
                color: root.activeHourColor
                text: root.hoursString
                horizontalAlignment: Text.AlignHCenter
                z: root.minutesInFront ? 2 : 10
              }

              Text {
                id: minuteDisplay
                x: Math.round(hourDisplay.x + (hourDisplay.width - minuteDisplay.width) / 2 + root.effectiveTranslateX)
                y: root.minutesOnTop
                   ? Math.round(10 * root.clockScale)
                   : Math.round(hourDisplay.y + (121.6 * root.clockScale * root.fontSizeScale) + root.effectiveTranslateY)
                font.family: root.activeFont
                font.weight: Font.Bold
                font.pixelSize: Math.round(104 * root.clockScale * root.fontSizeScale)
                font.letterSpacing: -4 * root.clockScale * root.fontSizeScale
                lineHeight: 0.8
                lineHeightMode: Text.ProportionalHeight
                layer.enabled: true
                layer.effect: MultiEffect {
                  autoPaddingEnabled: true
                  shadowEnabled: root.showTextShadow
                  shadowColor: root.activeMinuteGlowColor
                  shadowBlur: 0.8
                  shadowOpacity: 1.0
                  shadowHorizontalOffset: 0
                  shadowVerticalOffset: 0
                }
                color: root.activeMinuteColor
                text: root.minutesString
                horizontalAlignment: Text.AlignHCenter
                z: root.minutesInFront ? 10 : 2

                Behavior on x {
                  NumberAnimation { duration: 120; easing.type: Easing.OutQuad }
                }
                Behavior on y {
                  NumberAnimation { duration: 120; easing.type: Easing.OutQuad }
                }
              }

              // Date text - positioned -20px relative to clock bottom, aligned to the hour's left edge
              Text {
                id: dateDisplay
                visible: root.showDate
                x: hourDisplay.x
                width: Math.max(hourDisplay.width, dateDisplay.implicitWidth)
                y: Math.round(parent.clockBottomY + (-20) * root.clockScale)
                font.family: root.activeFont
                font.weight: Font.Medium
                font.pixelSize: Math.round(14 * root.clockScale * root.fontSizeScale)
                font.letterSpacing: 1
                layer.enabled: true
                layer.effect: MultiEffect {
                  autoPaddingEnabled: true
                  shadowEnabled: root.showTextShadow
                  shadowColor: root.activeDateGlowColor
                  shadowBlur: 0.8
                  shadowOpacity: 1.0
                  shadowHorizontalOffset: 0
                  shadowVerticalOffset: 0
                }
                style: Text.Outline
                styleColor: root.activeDateOutlineColor
                color: root.activeDateColor
                text: root.dateString
                horizontalAlignment: Text.AlignLeft
                z: 12
              }
            }
          }
        }
      }
    }
  }
}

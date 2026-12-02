import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Ui

// AETHER workspace indicator.
//   style "dots" (default):  active = cyan pill · occupied = gray dot · empty = dim ring
//   style "numbers":         01 02 03 with the active one in cyan
// The workspace logic is Omarchy 4.5's (shell/plugins/bar/widgets/Workspaces.qml):
// every monitor has workspaces 1-10 of its own, numbered by Hyprland in blocks
// of ten (1-10, 11-20, ...), and each bar shows its own monitor's block.
// The active workspace shows its layout when it isn't the default tiling
// (scrolling or floating); clicking it cycles the layout, as Super + L does.
// Event-driven through Quickshell.Hyprland — no polling.
BarWidget {
  id: root
  moduleName: "omarchy.workspaces"

  readonly property string style: String(setting("style", "dots"))
  readonly property color activeColor: Color.accent
  readonly property color occupiedColor: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.55)
  readonly property color emptyColor: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.22)
  readonly property color fg: bar ? bar.barForeground : Color.foreground
  readonly property int cellSize: style === "numbers" ? Style.space(22) : Style.space(14)

  // ---------------------------------------------------------------- Omarchy 4.5 logic
  readonly property int slots: 10

  readonly property var monitor: {
    var window = root.QsWindow.window
    var screen = window ? window.screen : null
    return screen ? Hyprland.monitorFor(screen) : Hyprland.focusedMonitor
  }
  readonly property string monitorName: root.monitor ? root.monitor.name : ""

  // Connector -> block, from the file Hyprland keeps them in.
  property var blocks: ({})

  function readBlocks(text) {
    var next = {}
    var lines = String(text || "").split("\n")
    for (var i = 0; i < lines.length; i++) {
      var fields = lines[i].split("\t")
      if (fields.length >= 3 && fields[1] !== "") next[fields[1]] = parseInt(fields[0], 10)
    }
    root.blocks = next
  }

  FileView {
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/omarchy/monitor-workspaces"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.readBlocks(text())
    onLoadFailed: root.readBlocks("")
  }

  function blockOf(id) {
    return Math.floor((id - 1) / root.slots)
  }

  function slotOf(id) {
    return (id - 1) % root.slots + 1
  }

  function activeWorkspaceId() {
    return root.monitor && root.monitor.activeWorkspace ? root.monitor.activeWorkspace.id : -1
  }

  readonly property int block: {
    var block = root.blocks[root.monitorName]
    if (block !== undefined) return block
    var active = root.activeWorkspaceId()
    return active > 0 ? root.blockOf(active) : 0
  }

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (values[i].id === id) return values[i]
    }
    return null
  }

  // The first five of the monitor's own, any of the rest that exist, then
  // workspaces only visiting from an unplugged monitor.
  function workspaceIds() {
    var base = root.block * root.slots
    var ids = [base + 1, base + 2, base + 3, base + 4, base + 5]
    var guests = []
    var values = Hyprland.workspaces.values

    for (var i = 0; i < values.length; i++) {
      var id = values[i].id
      if (id <= 0) continue
      if (root.blockOf(id) === root.block) {
        if (ids.indexOf(id) === -1) ids.push(id)
      } else if (values[i].monitor && values[i].monitor.name === root.monitorName) {
        guests.push(id)
      }
    }

    ids.sort(function(left, right) { return left - right })
    guests.sort(function(left, right) { return left - right })
    return ids.concat(guests)
  }

  function dispatch(expression) {
    if (root.bar) root.bar.run("hyprctl dispatch " + Util.shellQuote(expression))
  }

  function focusWorkspace(id) {
    if (root.blockOf(id) === root.block) {
      root.dispatch("o.workspaces.focus(" + root.slotOf(id) + ", \"" + root.monitorName + "\")")
    } else {
      root.dispatch("hl.dsp.focus({ workspace = \"" + id + "\" })")
    }
  }

  // A wheel notch moves one entry along the row; touchpad deltas add up.
  // Holds at either end rather than wrapping.
  property real wheelAccumulator: 0

  function scrollWorkspaces(delta) {
    var wheel = Util.wheelSteps(root.wheelAccumulator, delta)
    root.wheelAccumulator = wheel.remainder
    if (wheel.steps === 0) return

    var ids = root.workspaceIds()
    var index = ids.indexOf(root.activeWorkspaceId())
    if (index === -1) return
    var target = ids[Util.clamp(index - wheel.steps, 0, ids.length - 1)]
    if (target !== ids[index]) root.focusWorkspace(target)
  }

  // Layout of the workspace each monitor shows: dwindle tiles, scrolling, floating.
  property string activeMode: "dwindle"
  property bool modeStale: false

  function modeGlyph(mode) {
    if (mode === "scrolling") return "󰝥"
    if (mode === "floating") return "󰔶"
    return "󱓻"
  }

  property var modeCache: ({})
  property int modeGeneration: 0
  property int modeProcWorkspace: -1
  property int modeProcGeneration: 0

  function showActiveMode() {
    var mode = root.modeCache[root.activeWorkspaceId()]
    if (mode !== undefined) root.activeMode = mode
    else readMode()
  }

  function readMode() {
    if (modeProc.running) {
      root.modeStale = true
      return
    }
    var id = root.activeWorkspaceId()
    if (id === -1) return
    root.modeProcWorkspace = id
    root.modeProcGeneration = root.modeGeneration
    modeProc.command = ["omarchy-hyprland-workspace-layout-current", String(id)]
    modeProc.running = true
  }

  function refresh() {
    root.modeCache = ({})
    root.modeGeneration++
    readMode()
  }

  // The layout commands act on the focused workspace, so a click on another
  // monitor's bar focuses that monitor first.
  function cycleLayout() {
    if (!root.bar) return
    var command = "omarchy-hyprland-workspace-layout-toggle"
    if (root.monitor && !root.monitor.focused) {
      command = "hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ monitor = \"" + root.monitorName + "\" })") + " >/dev/null && " + command
    }
    root.bar.run(command)
  }

  Component.onCompleted: refresh()
  onMonitorChanged: root.showActiveMode()

  Connections {
    target: root.monitor
    function onActiveWorkspaceChanged() { root.showActiveMode() }
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      var name = event ? String(event.name) : ""
      if (name === "configreloaded") root.refresh()
      var switched = name === "workspacev2" && root.monitor !== null && root.monitor.focused
      if (switched || name === "moveworkspacev2" || name === "changeworkspaceid") {
        Hyprland.refreshMonitors()
        Hyprland.refreshWorkspaces()
      }
    }
  }

  Process {
    id: modeProc
    stdout: StdioCollector {
      onStreamFinished: {
        var mode = text.trim()
        if (!mode || root.modeProcGeneration !== root.modeGeneration) return
        root.modeCache[root.modeProcWorkspace] = mode
        if (root.modeProcWorkspace === root.activeWorkspaceId()) root.activeMode = mode
      }
    }
    onExited: {
      if (!root.modeStale) return
      root.modeStale = false
      Qt.callLater(root.showActiveMode)
    }
  }

  // Super + L and the default layout change the mode without a focus change,
  // so they ask every bar to read it again.
  ShellIpc {
    target: "omarchy.workspaces"

    function refresh(): void { root.broadcast("refresh") }
  }

  // ---------------------------------------------------------------- AETHER view
  implicitWidth: root.vertical ? root.barSize : flow.implicitWidth + Style.space(6)
  implicitHeight: root.vertical ? flow.implicitHeight + Style.space(6) : root.barSize

  Grid {
    id: flow
    anchors.centerIn: parent
    columns: root.vertical ? 1 : root.workspaceIds().length
    spacing: 0

    Repeater {
      model: root.workspaceIds()

      Item {
        id: cell
        required property int modelData
        required property int index

        readonly property var workspace: root.workspaceById(modelData)
        readonly property bool occupied: workspace !== null && workspace.toplevels.values.length > 0
        readonly property bool shown: root.monitor !== null && root.monitor.activeWorkspace !== null && root.monitor.activeWorkspace.id === modelData
        readonly property int slot: root.slotOf(modelData)
        readonly property bool showMode: shown && root.activeMode !== "dwindle" && root.activeMode !== ""
        // A gap sets visiting workspaces apart from the monitor's own.
        readonly property bool firstGuest: root.blockOf(modelData) !== root.block && index > 0 && root.blockOf(root.workspaceIds()[index - 1]) === root.block
        readonly property int guestGap: firstGuest ? Style.space(6) : 0

        width: root.vertical ? root.barSize : root.cellSize + guestGap + (root.style === "dots" && shown ? Style.space(8) : 0)
        height: root.vertical ? root.cellSize + guestGap : root.barSize

        Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

        Item {
          anchors.fill: parent
          anchors.leftMargin: root.vertical ? 0 : cell.guestGap
          anchors.topMargin: root.vertical ? cell.guestGap : 0

          // Dots: a capsule that stretches when the workspace is shown.
          Rectangle {
            visible: root.style !== "numbers" && !cell.showMode
            anchors.centerIn: parent
            height: Style.space(6)
            width: cell.shown ? Style.space(16) : Style.space(6)
            radius: height / 2
            color: cell.shown ? root.activeColor : (cell.occupied ? root.occupiedColor : "transparent")
            border.width: cell.shown || cell.occupied ? 0 : 1
            border.color: root.emptyColor

            Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 140 } }
          }

          // Numbers: 01 02 03, active one in cyan with a faint underline.
          // Either style shows the layout glyph when it isn't plain tiling.
          Text {
            visible: root.style === "numbers" || cell.showMode
            anchors.centerIn: parent
            textFormat: Text.PlainText
            text: cell.showMode ? root.modeGlyph(root.activeMode) : cell.slot.toString().padStart(2, "0")
            color: cell.shown ? root.activeColor : (cell.occupied ? root.occupiedColor : root.emptyColor)
            font.family: root.bar ? root.bar.fontFamily : Style.font.family
            font.pixelSize: Style.font.bodySmall
            font.bold: cell.shown
            Behavior on color { ColorAnimation { duration: 140 } }
          }
          Rectangle {
            visible: root.style === "numbers" && cell.shown
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Style.space(4)
            width: Style.space(10)
            height: 1
            color: root.activeColor
          }
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: {
            if (cell.shown) root.cycleLayout()
            else root.focusWorkspace(cell.modelData)
          }
        }
      }
    }
  }

  // Scroll on the indicator to move between this monitor's workspaces.
  WheelHandler {
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: function(event) { root.scrollWorkspaces(event.angleDelta.y) }
  }
}

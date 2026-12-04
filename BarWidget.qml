import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "klaus.omstrip"
  readonly property var monitor: root.QsWindow.window ? Hyprland.monitorFor(root.QsWindow.window.screen) : Hyprland.focusedMonitor
  property var windows: []
  property int selected: 0
  property int dragging: -1
  property int destination: -1
  readonly property int slot: Math.max(20, barSize)
  implicitWidth: windows.length * slot
  implicitHeight: barSize
  visible: windows.length > 0 && !vertical
  activeFocusOnTab: visible
  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
  function valid(a) { return /^0x[0-9a-f]+$/i.test(a) }
  function refresh() { if (!query.running && dragging < 0) query.running = true }
  function focusWindow(i) {
    if (windows[i] && valid(windows[i].address)) Hyprland.dispatch('hl.dsp.focus({window = "address:' + windows[i].address + '"})')
  }
  function reorder(from, to) {
    if (from === to || !windows[from] || !windows[to] || !valid(windows[from].address)) return
    mover.command = ["python3", Qt.resolvedUrl("move.py").toString().replace(/^file:\/\//, ""), windows[from].address, windows[to].address, String(monitor.activeWorkspace.id)]
    if (!mover.running) mover.running = true
  }
  Process { id: mover; onExited: root.refresh() }
  Process {
    id: query
    command: ["hyprctl", "-j", "clients"]
    stdout: StdioCollector {
      onStreamFinished: {
        if (!root.monitor || !root.monitor.activeWorkspace || root.dragging >= 0) return
        try {
          var ws = root.monitor.activeWorkspace.id
          var m = root.monitor.lastIpcObject
          var rows = JSON.parse(text).filter(w => w.workspace.id === ws && w.mapped && !w.hidden && !w.floating && root.valid(w.address))
          rows.sort((a,b) => a.at[0]-b.at[0] || a.at[1]-b.at[1])
          var next = rows.map(w => ({address:w.address, app:w.class, title:w.title, active:w.focusHistoryID===0, onscreen:!m || (w.at[0]+w.size[0]>m.x && w.at[0]<m.x+m.width/m.scale)}))
          if (JSON.stringify(next) !== JSON.stringify(root.windows)) root.windows = next
        } catch(e) { console.warn("omStrip: " + e) }
      }
    }
  }
  Connections { target: Hyprland; function onRawEvent(event) { settle.restart() } }
  Timer { id: settle; interval: 120; onTriggered: root.refresh() }
  Timer { interval: 700; repeat: true; running: root.windows.length > 1 && root.visible; onTriggered: root.refresh() }
  Component.onCompleted: refresh()
  Keys.onLeftPressed: selected = Math.max(0, selected-1)
  Keys.onRightPressed: selected = Math.min(windows.length-1, selected+1)
  Keys.onReturnPressed: focusWindow(selected)
  Keys.onPressed: event => {
    if ((event.modifiers & Qt.ShiftModifier) && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
      var to = Math.max(0, Math.min(windows.length-1, selected + (event.key === Qt.Key_Left ? -1:1)))
      reorder(selected,to); selected=to; event.accepted=true
    }
  }
  Row {
    anchors.centerIn: parent
    Repeater {
      model: root.windows.length
      delegate: Item {
        id: cell
        required property int index
        readonly property var win: root.windows[index] || ({})
        width: root.slot; height: root.barSize
        Rectangle {
          anchors.fill: parent; anchors.margins: 2; radius: 4
          color: mouse.containsMouse ? Qt.rgba(1,1,1,0.12) : "transparent"
          border.width: root.activeFocus && root.selected===cell.index ? 1 : 0
          border.color: Commons.Color.accent
        }
        Image {
          anchors.centerIn: parent; width: root.slot*0.65; height: width
          source: { var entry=DesktopEntries.heuristicLookup(cell.win.app || ""); return Quickshell.iconPath(entry ? entry.icon : cell.win.app || "application-x-executable", "application-x-executable") }
          opacity: cell.win.onscreen ? 1 : 0.38
          fillMode: Image.PreserveAspectFit
        }
        Rectangle { anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; width: parent.width*0.55; height: 2; radius: 1; color: Commons.Color.accent; visible: !!cell.win.active }
        Rectangle { anchors.right: parent.right; height: parent.height; width: 2; color: Commons.Color.accent; visible: root.dragging>=0 && root.destination===cell.index && root.dragging!==cell.index }
        MouseArea {
          id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
          property real start: 0
          onPressed: m => { start=m.x; root.selected=cell.index; root.forceActiveFocus() }
          onPositionChanged: m => { if (pressed && (Math.abs(m.x-start)>5 || root.dragging>=0)) { root.dragging=cell.index; root.destination=Math.max(0,Math.min(root.windows.length-1,Math.floor((cell.x+m.x)/root.slot))) } }
          onReleased: m => { if(root.dragging>=0) { var from=root.dragging; var to=root.destination; root.dragging=-1; root.destination=-1; root.reorder(from,to) } else root.focusWindow(cell.index) }
          onCanceled: { root.dragging=-1; root.destination=-1 }
          onEntered: if(root.bar) root.bar.showTooltip(cell, String(cell.win.title || cell.win.app || "").replace(/[<>&]/g," "))
          onExited: if(root.bar) root.bar.hideTooltip(cell)
        }
      }
    }
  }
}

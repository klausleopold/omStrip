import QtQuick
import QtQuick.Effects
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
  readonly property int activeWs: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : -1
  property var windows: []
  property var blocks: ({})
  property var dragging: null
  property var destination: null
  property int selected: 0
  readonly property int slot: Math.max(19, barSize-4)
  readonly property int block: monitor && blocks[monitor.name] !== undefined ? blocks[monitor.name] : Math.max(0,Math.floor((activeWs-1)/10))
  readonly property var groups: {
    var base=block*10, ids=[base+1,base+2,base+3,base+4,base+5]
    for(var w of Hyprland.workspaces.values)
      if(w.id>0 && (Math.floor((w.id-1)/10)===block || (monitor && w.monitor && w.monitor.name===monitor.name)) && !ids.includes(w.id)) ids.push(w.id)
    if(activeWs>0 && !ids.includes(activeWs)) ids.push(activeWs)
    return ids.sort((a,b)=>a-b)
  }
  readonly property var cells: {
    var result=[]
    for(var ws of groups) {
      result.push({ws:ws,address:""})
      for(var win of windows) if(win.ws===ws) result.push(win)
    }
    return result
  }
  implicitWidth: strip.implicitWidth
  implicitHeight: barSize
  visible: !vertical
  activeFocusOnTab: visible
  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
  FileView {
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME")+"/.local/state")+"/omarchy/monitors/workspaces"
    watchChanges: true; printErrors: false; preload: true
    onFileChanged: reload()
    onLoaded: {
      var next=Object.create(null)
      for(var line of text().split("\n")) { var f=line.split("\t"); if(f[1] && /^\d+$/.test(f[0])) next[f[1]]=Number(f[0]) }
      root.blocks=next
    }
  }
  function valid(a) { return /^0x[0-9a-f]+$/i.test(a) }
  property bool refreshPending: false
  function refresh() {
    refreshPending = true
    if (!query.running && !dragging && !mover.running && visible) {
      refreshPending = false
      query.running = true
      queryTimeout.restart()
    }
  }
  onDraggingChanged: if (!dragging && refreshPending) settle.start()
  onVisibleChanged: if (visible) settle.start()
  onActiveWsChanged: settle.start()
  onCellsChanged: selected = Math.max(0, Math.min(selected, cells.length - 1))
  function activate(cell) {
    if(!cell) return
    if(valid(cell.address)) Hyprland.dispatch('hl.dsp.focus({window = "address:'+cell.address+'"})')
    else if(Number.isInteger(cell.ws) && cell.ws>0) {
      if(Math.floor((cell.ws-1)/10)===block && monitor && /^[a-zA-Z0-9_.-]+$/.test(monitor.name))
        Hyprland.dispatch('o.workspaces.focus('+((cell.ws-1)%10+1)+', "'+monitor.name+'")')
      else Hyprland.dispatch('hl.dsp.focus({workspace = "'+cell.ws+'"})')
    }
  }
  function reorder(from,to) {
    if(!from || !to || !valid(from.address) || from.address===to.address || mover.running || (from.ws===to.ws && (from.floating || to.floating || !to.address))) return
    mover.command=["python3",Qt.resolvedUrl("move.py").toString().replace(/^file:\/\//,""),from.address,to.address||"",String(from.ws),String(to.ws)]
    mover.running=true
  }
  function at(x,y) {
    for(var i=0;i<repeater.count;i++) {
      var item=repeater.itemAt(i)
      if(item && x>=item.x && x<item.x+item.width && y>=0 && y<strip.height) return item
    }
    return null
  }
  Process { id: mover; onExited: (code)=>{ if(code!==0) console.warn("omStrip move failed: "+code); settle.restart() } }
  Process {
    id: query
    command: ["hyprctl","-j","clients"]
    onExited: {
      queryTimeout.stop()
      if (root.refreshPending) settle.start()
    }
    stdout: StdioCollector {
      onStreamFinished: {
        if(!root.monitor || root.dragging) return
        try {
          var rows=JSON.parse(text).filter(w=>w && w.workspace && Number.isInteger(w.workspace.id) && w.workspace.id>0 && w.mapped && !w.hidden && root.valid(w.address) && Array.isArray(w.at) && Number.isFinite(w.at[0]) && Number.isFinite(w.at[1]))
          rows.sort((a,b)=>a.workspace.id-b.workspace.id || a.at[0]-b.at[0] || a.at[1]-b.at[1] || a.address.localeCompare(b.address))
          var next=rows.map(w=>({ws:w.workspace.id,address:w.address,floating:!!w.floating,app:String(w.class || "").slice(0,256),title:String(w.title || "").slice(0,512),active:w.focusHistoryID===0}))
          if(JSON.stringify(next)!==JSON.stringify(root.windows)) root.windows=next
        } catch(e) { console.warn("omStrip: "+e) }
      }
    }
  }
  Connections { target: Hyprland; function onRawEvent(event) { settle.start() } }
  Timer { id: queryTimeout; interval: 3000; onTriggered: query.running=false }
  Timer { id: settle; interval: 150; onTriggered: root.refresh() }
  Timer { interval: 5000; repeat:true; running:root.visible && root.setting("pollGeometry", true); onTriggered:root.refresh() }
  Component.onCompleted: refresh()
  Keys.onPressed: event=>{
    if(event.key===Qt.Key_Left || event.key===Qt.Key_Right) {
      var to=Math.max(0,Math.min(cells.length-1,selected+(event.key===Qt.Key_Left?-1:1)))
      if(event.modifiers & Qt.ShiftModifier) reorder(cells[selected],cells[to])
      selected=to; event.accepted=true
    } else if(event.key===Qt.Key_Return || event.key===Qt.Key_Space) { activate(cells[selected]); event.accepted=true }
    else if(event.key===Qt.Key_Escape) { dragging=null; destination=null; focus=false; event.accepted=true }
  }
  Row {
    id: strip
    anchors.verticalCenter: parent.verticalCenter
    spacing: 1
    Repeater {
      id: repeater
      model: root.cells.length
      delegate: Item {
        id: cell
        required property int index
        readonly property var win: root.cells[index] || ({})
        readonly property bool header: !win.address
        property int heldButtons: Qt.NoButton
        property bool interactive: true
        property bool pressable: true
        function triggerPress(button) {
          if (button === Qt.LeftButton) {
            root.selected=cell.index
            root.activate(cell.win)
          }
        }
        Component.onCompleted: if(root.bar && root.bar.registerClickTarget) root.bar.registerClickTarget(cell)
        Component.onDestruction: if(root && root.bar && root.bar.unregisterClickTarget) root.bar.unregisterClickTarget(cell)
        readonly property bool current: win.ws===root.activeWs
        readonly property bool last: index===root.cells.length-1 || !root.cells[index+1].address
        width: header ? Math.round(root.slot*0.75) : root.slot
        height: root.barSize
        Rectangle {
          anchors.fill:parent; anchors.topMargin:3; anchors.bottomMargin:3
          color: cell.current ? Qt.alpha((root.bar ? root.bar.barForeground : Commons.Color.accent),0.18) : "transparent"
        }
        Rectangle {
          anchors.fill:parent; anchors.margins:2; radius:3
          color: mouse.containsMouse ? Qt.alpha((root.bar ? root.bar.barForeground : Commons.Color.foreground),0.12) : "transparent"
          border.width: root.activeFocus && root.selected===cell.index ? 1 : 0
          border.color: (root.bar ? root.bar.barForeground : Commons.Color.accent)
        }
        Text {
          anchors.centerIn:parent; visible:cell.header; textFormat:Text.PlainText
          text: Commons.I18n.formatNumber((cell.win.ws-1)%10+1)
          font.family:Style.font.family; font.pixelSize:Style.font.body
          color: (root.bar ? root.bar.barForeground : Commons.Color.foreground); opacity:cell.current?1:0.65
        }
        Image {
          anchors.centerIn:parent; visible:!cell.header; width:root.slot*0.72; height:width
          source: cell.header ? "" : (function(){var e=DesktopEntries.heuristicLookup(cell.win.app || ""); return Quickshell.iconPath(e ? e.icon : cell.win.app || "application-x-executable","application-x-executable")})()
          opacity: mouse.containsMouse || (cell.current && cell.win.active) ? 1
            : cell.current ? 0.75 : 0.50
          fillMode:Image.PreserveAspectFit
          sourceSize.width: Math.round(width * Screen.devicePixelRatio)
          sourceSize.height: Math.round(height * Screen.devicePixelRatio)
          layer.enabled: !cell.header && !cell.current && !mouse.containsMouse
          layer.effect: MultiEffect {
            saturation: -1
            colorization: 1
            colorizationColor: root.bar ? root.bar.barForeground : Commons.Color.foreground
            brightness: 0.12
          }
          Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
        }
        Rectangle { anchors.bottom:parent.bottom; anchors.bottomMargin:2; anchors.horizontalCenter:parent.horizontalCenter; width:parent.width*0.55; height:2; color:(root.bar ? root.bar.barForeground : Commons.Color.accent); visible:!!cell.win.active && cell.current }
        Rectangle { anchors.right:parent.right; anchors.verticalCenter:parent.verticalCenter; height:parent.height*0.55; width:1; color:Qt.alpha((root.bar ? root.bar.barForeground : Commons.Color.foreground),0.25); visible:cell.last }
        Rectangle { anchors.right:parent.right; height:parent.height; width:2; color:(root.bar ? root.bar.barForeground : Commons.Color.accent); visible:!!root.dragging && !!root.destination && root.destination.index===cell.index }
        MouseArea {
          id:mouse; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
          acceptedButtons: Qt.MiddleButton
          preventStealing: true
          property real start:0
          onPressed:m=>{if(cell.header){m.accepted=false;return} start=m.x; root.selected=cell.index; root.forceActiveFocus()}
          onPositionChanged:m=>{
            if(pressed && !cell.header && (Math.abs(m.x-start)>5 || root.dragging)) {
              root.dragging=cell.win
              var p=mapToItem(strip,m.x,m.y)
              root.destination=root.at(p.x,p.y)
            }
          }
          onReleased:m=>{
            if(root.dragging){var from=root.dragging; var to=root.destination ? root.destination.win:null; root.dragging=null;root.destination=null;root.reorder(from,to)}

          }
          onCanceled:{root.dragging=null;root.destination=null}
          onEntered:if(root.bar) root.bar.showTooltip(cell,cell.header?strings.t("workspace").arg((cell.win.ws-1)%10+1):String(cell.win.title||cell.win.app||"").replace(/[<>&]/g," "))
          onExited:if(root.bar) root.bar.hideTooltip(cell)
          onWheel:w=>{var i=root.groups.indexOf(root.activeWs); var n=Math.max(0,Math.min(root.groups.length-1,i+(w.angleDelta.y<0?1:-1))); root.activate({ws:root.groups[n]});w.accepted=true}
        }
      }
    }
  }
}

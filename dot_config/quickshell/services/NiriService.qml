// NiriService.qml
pragma Singleton
import Quickshell
import QtQuick
import Quickshell.Io

Singleton {
  id: root

  property int activeWorkspaceId: -1
  property var workspaces: []
  property var allWindows: []

  Timer {
    id: reconnectTimer
    interval: 1000
    repeat: false
    onTriggered: {
      if (!stream.running) stream.running = true
    }
  }

  Process {
    id: stream
    command: ["niri", "msg", "--json", "event-stream"]
    running: true
    onExited: reconnectTimer.restart()

    stdout: SplitParser {
      onRead: line => {
        try {
          const evt = JSON.parse(line)
          if (evt.WorkspacesChanged) {
            const ws = evt.WorkspacesChanged.workspaces || []
            // is_active is per monitor; only one workspace is focused
            const focused = ws.find(w => w.is_focused)
            if (focused) root.activeWorkspaceId = focused.id
            root.workspaces = ws
          } else if (evt.WorkspaceActivated) {
            const actId = evt.WorkspaceActivated.id
            const actFocused = evt.WorkspaceActivated.focused === true
            if (actFocused) root.activeWorkspaceId = actId
            const target = root.workspaces.find(w => w.id === actId)
            const targetOutput = target ? target.output : null
            root.workspaces = root.workspaces.map(w => {
              const sameOutput = targetOutput !== null && w.output === targetOutput
              return Object.assign({}, w, {
                is_active: sameOutput ? (w.id === actId) : w.is_active,
                is_focused: actFocused ? (w.id === actId) : w.is_focused
              })
            })
          } else if (evt.WorkspaceActiveWindowChanged) {
            const wsId = evt.WorkspaceActiveWindowChanged.workspace_id
            const newActive = evt.WorkspaceActiveWindowChanged.active_window_id
            if (wsId !== undefined) {
              root.workspaces = root.workspaces.map(w =>
                w.id === wsId ? Object.assign({}, w, { active_window_id: newActive }) : w
              )
            }
          } else if (evt.WindowsChanged) {
            root.allWindows = evt.WindowsChanged.windows || []
          } else if (evt.WindowOpenedOrChanged) {
            const w = evt.WindowOpenedOrChanged.window
            if (w) {
              const idx = root.allWindows.findIndex(x => x.id === w.id)
              const updated = Object.assign({}, w)
              if (updated.is_focused) {
                const next = root.allWindows.map(win =>
                  win.id === updated.id ? updated : Object.assign({}, win, { is_focused: false })
                )
                if (idx < 0) next.push(updated)
                root.allWindows = next
              } else if (idx >= 0) {
                const arr = root.allWindows.slice()
                arr[idx] = updated
                root.allWindows = arr
              } else {
                root.allWindows = root.allWindows.concat([updated])
              }
            }
          } else if (evt.WindowClosed) {
            root.allWindows = root.allWindows.filter(w => w.id !== evt.WindowClosed.id)
          } else if (evt.WindowFocusChanged) {
            const id = evt.WindowFocusChanged.id
            root.allWindows = root.allWindows.map(w =>
              Object.assign({}, w, { is_focused: id !== null && w.id === id })
            )
          } else if (evt.WindowLayoutsChanged) {
            const changes = evt.WindowLayoutsChanged.changes || []
            const m = new Map()
            for (const c of changes) m.set(c[0], c[1])
            root.allWindows = root.allWindows.map(w => {
              const layout = m.get(w.id)
              return layout ? Object.assign({}, w, { layout: layout }) : w
            })
          }
        } catch (e) {
          console.warn("niri event parse error:", e)
        }
      }
    }
  }
}

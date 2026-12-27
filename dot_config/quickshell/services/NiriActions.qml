pragma Singleton
import Quickshell

Singleton {
  function focusWindow(id) {
    Quickshell.execDetached(["niri", "msg", "action", "focus-window", "--id", String(id)])
  }

  function focusWorkspace(idx) {
    Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", String(idx)])
  }
}

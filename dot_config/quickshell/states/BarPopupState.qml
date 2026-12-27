// BarPopupState.qml
// Coordinates top-bar dropdown popups so only one is open at a time and
// Bar.qml has a single flag for its focusable workaround.
pragma Singleton
import Quickshell
import QtQuick

Singleton {
  property string activeId: ""
  property Item activeAnchor: null
  property bool anyOpen: false

  function toggle(id, anchor) {
    if (activeId === id && activeAnchor === anchor) {
      close(id)
      return false
    }
    // Close the previous popup before opening the next so Qt Wayland clears
    // its topmost grabbing popup before the new xdg_popup is created.
    if (activeId !== "" && activeId !== id) {
      activeId = ""
    }
    activeAnchor = anchor
    anyOpen = true
    activeId = id
    return true
  }

  function close(id) {
    if (!id || activeId === id) {
      activeId = ""
      activeAnchor = null
      anyOpen = false
    }
  }
}

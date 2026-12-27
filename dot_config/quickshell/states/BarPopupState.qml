// BarPopupState.qml
// Coordinates top-bar dropdown popups so only one is open at a time and
// Bar.qml has a single flag for its focusable workaround.
pragma Singleton
import Quickshell
import QtQuick

Singleton {
  property var current: null

  readonly property string activeId: current ? current.id : ""
  readonly property Item activeAnchor: current ? current.anchor : null
  readonly property bool anyOpen: current !== null

  function toggle(id, anchor) {
    if (current && current.id === id && current.anchor === anchor) {
      current = null
      return false
    }
    current = { id: id, anchor: anchor }
    return true
  }

  function close(id) {
    if (!id || (current && current.id === id)) {
      current = null
    }
  }
}

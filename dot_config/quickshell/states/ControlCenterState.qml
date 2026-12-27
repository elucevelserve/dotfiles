pragma Singleton
import Quickshell
import QtQuick

Singleton {
  readonly property bool visible: BarPopupState.activeId === "controlCenter"
  property string activeTab: "display"

  function openAt(tabKey, widget) {
    if (visible && BarPopupState.activeAnchor === widget) {
      BarPopupState.close("controlCenter")
      return
    }
    activeTab = tabKey
    BarPopupState.toggle("controlCenter", widget)
  }
}

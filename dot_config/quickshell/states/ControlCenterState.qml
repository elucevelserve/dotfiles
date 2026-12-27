pragma Singleton
import Quickshell
import QtQuick

Singleton {
  property bool visible: false
  property Item anchorItem: null
  property string activeTab: "display"

  function openAt(tabKey, widget) {
    if (visible && activeTab === tabKey && anchorItem === widget) {
      visible = false
      return
    }
    NotificationState.centerVisible = false
    TimeState.calendarVisible = false
    activeTab = tabKey
    anchorItem = widget
    visible = true
  }
}

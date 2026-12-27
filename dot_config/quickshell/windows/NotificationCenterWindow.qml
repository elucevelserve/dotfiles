import Quickshell
import QtQuick
import QtQuick.Layouts
import "../theme"
import "../states"
import "../components"

BarPopupWindow {
  id: root

  popupId: "notifications"
  implicitWidth: NotificationState.centerWidth
  implicitHeight: 560

  ColumnLayout {
    anchors.fill: parent
    anchors.margins: 12
    spacing: 8

    Row {
      spacing: 12
      Layout.fillWidth: true

      ActionText {
        label: "DND"
        active: NotificationState.dndEnabled
        onTriggered: NotificationState.setDndEnabled(!NotificationState.dndEnabled)
      }
      ActionText {
        label: "Clear"
        onTriggered: NotificationState.clearAll()
      }
      ActionText {
        label: "Close"
        onTriggered: root.close()
      }
      Text {
        text: NotificationState.count + " notifications"
        color: Theme.textMuted
        font.family: Theme.fontMainFamily
        font.pixelSize: Theme.fontSize
        anchors.verticalCenter: parent.verticalCenter
      }
    }

    ListView {
      id: listView
      Layout.fillWidth: true
      Layout.fillHeight: true
      clip: true
      spacing: 8

      // ScriptModel diffs by QObject identity (objectProp: "id") so
      // revisions update rows incrementally — scroll position survives.
      model: ScriptModel {
        objectProp: "id"
        values: NotificationState.items
      }

      delegate: NotificationItem {
        required property var modelData
        width: listView.width
        notification: modelData
      }
    }
  }

  component ActionText: Text {
    id: actionTextRoot
    property string label: ""
    property bool active: false
    signal triggered
    color: active ? Theme.accent : Theme.textMuted
    font.family: Theme.fontMainFamily
    font.pixelSize: Theme.fontSize
    anchors.verticalCenter: parent.verticalCenter
    text: label
    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: actionTextRoot.triggered()
    }
  }
}

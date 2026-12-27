import QtQuick
import Quickshell
import "../theme"

PopupWindow {
  id: root
  property string text: ""
  property Item anchorItem
  property var panelWindow
  property bool barAtTop: true
  property alias tipArea: tipArea

  grabFocus: false

  implicitWidth: tipText.implicitWidth + 16
  implicitHeight: tipText.implicitHeight + 10

  anchor.item: root.anchorItem
  anchor.edges: root.barAtTop ? Edges.Bottom : Edges.Top
  anchor.gravity: root.barAtTop ? Edges.Bottom : Edges.Top
  anchor.adjustment: PopupAdjustment.Slide

  onVisibleChanged: {
    if (visible) anchor.updateAnchor()
  }

  Rectangle {
    anchors.fill: parent
    color: Theme.surface
    border.width: 1
    border.color: Theme.notificationBorder
    radius: Theme.borderRadius

    Text {
      id: tipText
      anchors.centerIn: parent
      text: root.text
      color: Theme.textPrimary
      font.family: Theme.fontMainFamily
      font.pixelSize: Theme.fontSize
    }
  }

  MouseArea {
    id: tipArea
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.NoButton
  }
}

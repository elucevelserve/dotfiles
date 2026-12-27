// ClockWidget.qml
import QtQuick
import "../theme"
import "../states"

BarWidget {
  id: root
  acceptedButtons: Qt.LeftButton | Qt.RightButton

  property bool showDateTime: true

  onClicked: mouse => {
    if (mouse.button === Qt.LeftButton) {
      TimeState.openCalendar(root)
    } else if (mouse.button === Qt.RightButton) {
      root.showDateTime = !root.showDateTime
    }
  }

  Text {
    id: clockText
    text: root.showDateTime ? TimeState.widgetDateTime : TimeState.widgetTime
    color: Theme.textPrimary
    font.family: Theme.fontMainFamily
    font.pixelSize: Theme.fontSize
    font.bold: true
  }
}

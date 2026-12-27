import QtQuick
import Quickshell
import "../theme"
import "../states"

BarWidget {
  id: root

  onClicked: ControlCenterState.openAt("display", root)

  Text {
    id: iconText
    color: Theme.textPrimary
    font.family: Theme.fontIconFamily
    font.pixelSize: Theme.fontSize
    textFormat: Text.PlainText
    text: "\uf1de"
  }
}

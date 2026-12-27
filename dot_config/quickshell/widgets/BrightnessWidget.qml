// BrightnessWidget.qml
// need inotifywait and brightnessctl
import QtQuick
import "../theme"
import "../states"
import "../services"

BarWidget {
  id: root

  visible: BrightnessService.hasBacklight

  onClicked: ControlCenterState.openAt("display", root)
  onScrolled: delta => BrightnessService.adjustBrightness(delta)

  BarMetric {
    sampleText: "100%"
    text: BrightnessService.brightnessPercent >= 0 ? BrightnessService.brightnessPercent + "%" : "BRI N/A"
    icon: BrightnessService.brightnessPercent >= 0 ? "\uf185" : ""
    iconSample: "\uf185"
  }
}

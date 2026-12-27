// BatteryWidget.qml
import QtQuick
import Quickshell.Services.UPower
import "../theme"
import "../states"

BarWidget {
  id: root
  interactive: false

  // Hide on machines without a real laptop battery (VM/desktop): displayDevice
  // is never null but may not be initialized yet, so check ready, then use
  // isLaptopBattery to exclude peripheral/AC devices.
  readonly property bool hasBattery:
    UPower.displayDevice.ready && UPower.displayDevice.isLaptopBattery

  visible: hasBattery

  readonly property int percent: {
    const rawPercent = UPower.displayDevice.percentage
    if (rawPercent === undefined || rawPercent === null) {
      return -1
    }

    return rawPercent <= 1 ? Math.round(rawPercent * 100) : Math.round(rawPercent)
  }

  readonly property bool charging: {
    const state = UPower.displayDevice.state
    if (state === undefined || state === null) {
      return false
    }

    if (typeof state === "number") {
      // UPower: 1 = charging, 5 = pending charge
      return state === 1 || state === 5
    }

    const normalized = String(state).toLowerCase()
    return normalized.indexOf("charging") !== -1
  }

  readonly property color indicatorColor: {
    if (root.charging) {
      return Theme.batteryCharging
    }

    if (root.percent >= 0 && root.percent < 20) {
      return Theme.batteryLow
    }

    return Theme.textPrimary
  }

  function batteryIcon(percent) {
    if (percent < 20) {
      return "\uf244"
    }

    if (percent < 40) {
      return "\uf243"
    }

    if (percent < 60) {
      return "\uf242"
    }

    if (percent < 80) {
      return "\uf241"
    }

    return "\uf240"
  }

  Row {
    spacing: 4

    BarMetric {
      color: root.indicatorColor
      sampleText: "100%"
      text: root.percent >= 0 ? root.percent + "%" : "BAT N/A"
      icon: root.percent >= 0 ? root.batteryIcon(root.percent) : ""
      iconSample: "\uf240"
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.percent >= 0 && root.charging
      textFormat: Text.PlainText
      font.family: Theme.fontIconFamily
      font.pixelSize: Theme.fontSize
      color: root.indicatorColor
      text: "\uf0e7"
    }
  }
}

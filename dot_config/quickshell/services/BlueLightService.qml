// BlueLightService.qml
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  readonly property int modeOff: 0
  readonly property int modeLow: 1
  readonly property int modeAuto: 2

  property alias mode: adapter.mode
  property alias activeTemperature: adapter.activeTemperature
  property alias autoStartHour: adapter.autoStartHour
  property alias autoStartMinute: adapter.autoStartMinute
  property alias autoEndHour: adapter.autoEndHour
  property alias autoEndMinute: adapter.autoEndMinute

  property bool _loaded: false

  property string _storePath: {
    const base = Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")
    return base + "/quickshell/bluelight.json"
  }

  FileView {
    id: storeView
    path: root._storePath
    printErrors: false
    onLoaded: {
      root._loaded = true
      root.applyNow()
    }
    onLoadFailed: {
      root._loaded = true
      root.applyNow()
    }
    onAdapterUpdated: {
      if (root._loaded) saveTimer.restart()
    }

    JsonAdapter {
      id: adapter
      property int mode: root.modeOff
      property int activeTemperature: 3800
      property int autoStartHour: 20
      property int autoStartMinute: 0
      property int autoEndHour: 7
      property int autoEndMinute: 0
    }
  }

  Timer {
    id: saveTimer
    interval: 300
    repeat: false
    onTriggered: storeView.writeAdapter()
  }

  Timer {
    id: applyTimer
    interval: 40
    repeat: false
    onTriggered: root.applyNow()
  }

  function inWarmPeriod() {
    const now = new Date()
    const currentMinutes = now.getHours() * 60 + now.getMinutes()
    const startMinutes = autoStartHour * 60 + autoStartMinute
    const endMinutes = autoEndHour * 60 + autoEndMinute
    if (startMinutes === endMinutes) return false
    if (startMinutes > endMinutes) {
      return currentMinutes >= startMinutes || currentMinutes < endMinutes
    }
    return currentMinutes >= startMinutes && currentMinutes < endMinutes
  }

  function applyNow() {
    const warm = mode === modeLow || (mode === modeAuto && inWarmPeriod())
    const temp = warm ? activeTemperature : 6500
    Quickshell.execDetached([
      "busctl", "--user", "set-property", "rs.wl-gammarelay",
      "/", "rs.wl.gammarelay", "Temperature", "q", String(temp)
    ])
  }

  function apply() {
    applyTimer.restart()
  }

  function setMode(targetMode) {
    mode = targetMode
    applyNow()
  }

  function setActiveTemperature(temp) {
    activeTemperature = Math.round(temp)
    if (mode !== modeOff) apply()
  }

  Connections {
    target: TimeService
    function onTickMinutes() {
      if (root.mode === root.modeAuto) {
        root.applyNow()
      }
    }
  }
}

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property int brightnessPercent: -1
  property bool hasBacklight: false

  property int _pendingPercent: -1
  property int _pendingDelta: 0

  function refreshBrightness() {
    if (!hasBacklight || readProcess.running) {
      return
    }
    readProcess.running = true
  }

  function adjustBrightness(delta) {
    if (!hasBacklight) return
    _pendingPercent = -1
    _pendingDelta = Math.max(-20, Math.min(20, _pendingDelta + (delta > 0 ? 1 : -1)))
    _flushWrite()
  }

  function setBrightness(percent) {
    if (!hasBacklight) return
    _pendingDelta = 0
    _pendingPercent = Math.max(1, Math.min(100, Math.round(percent)))
    _flushWrite()
  }

  function _flushWrite() {
    if (writeProcess.running) return

    if (_pendingPercent >= 0) {
      const target = _pendingPercent
      _pendingPercent = -1
      writeProcess.command = ["brightnessctl", "--class=backlight", "set", target + "%"]
      writeProcess.running = true
      return
    }

    if (_pendingDelta !== 0) {
      const step = Math.abs(_pendingDelta)
      const arg = _pendingDelta > 0 ? ("+" + step + "%") : (step + "%-")
      _pendingDelta = 0
      writeProcess.command = ["brightnessctl", "--class=backlight", "set", arg]
      writeProcess.running = true
    }
  }

  Component.onCompleted: {
    detectProcess.running = true
  }

  Process {
    id: detectProcess
    command: ["brightnessctl", "-l"]

    onExited: {
      root.hasBacklight = detectStdout.text.indexOf("class 'backlight'") !== -1
      if (root.hasBacklight) {
        root.refreshBrightness()
      }
    }

    stdout: StdioCollector {
      id: detectStdout
    }
  }

  Timer {
    id: watcherRestartTimer
    interval: 2000
    repeat: false
    onTriggered: {
      if (root.hasBacklight && !watcherProcess.running) {
        watcherProcess.running = true
      }
    }
  }

  // Without a backlight inotifywait exits at once, so only run when present.
  Process {
    id: watcherProcess
    running: root.hasBacklight
    command: [
      "sh",
      "-c",
      "exec inotifywait -m -e modify /sys/class/backlight/*/brightness"
    ]
    onExited: {
      if (root.hasBacklight) watcherRestartTimer.restart()
    }

    stdout: SplitParser {
      onRead: root.refreshBrightness()
    }
  }

  Process {
    id: readProcess
    command: ["brightnessctl", "--class=backlight", "-m"]

    onExited: {
      const match = readStdout.text.match(/,(\d+)%/)
      root.brightnessPercent = match ? parseInt(match[1]) : -1
    }

    stdout: StdioCollector {
      id: readStdout
    }
  }

  Process {
    id: writeProcess
    onExited: {
      if (root._pendingPercent >= 0 || root._pendingDelta !== 0) {
        root._flushWrite()
      } else {
        root.refreshBrightness()
      }
    }
  }
}

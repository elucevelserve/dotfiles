// VolumeWidget.qml
import QtQuick
import "../theme"
import "../states"
import "../services"

Row {
  id: root
  required property var panelWindow

  height: parent.height
  spacing: 4

  readonly property bool hasSink: VolumeService.ready && !!VolumeService.sink && !!VolumeService.sink.audio
  readonly property int sinkPercent: hasSink ? Math.round(VolumeService.sink.audio.volume * 100) : -1
  readonly property bool sinkMuted: hasSink && VolumeService.sink.audio.muted

  readonly property bool hasSource: VolumeService.ready && !!VolumeService.source && !!VolumeService.source.audio
  readonly property int sourcePercent: hasSource ? Math.round(VolumeService.source.audio.volume * 100) : -1
  readonly property bool sourceMuted: hasSource && VolumeService.source.audio.muted

  function volumeColor(percent, muted, normalColor) {
    if (muted) {
      return Theme.textMuted
    }

    if (percent > VolumeService.dangerPercent) {
      return Theme.volumeDanger
    }

    if (percent > VolumeService.boostPercent) {
      return Theme.volumeBoost
    }

    return normalColor
  }

  function volumeIcon(percent, muted) {
    if (muted) {
      return "\uf6a9"
    }

    if (percent < 34) {
      return "\uf026"
    }

    if (percent < 67) {
      return "\uf027"
    }

    return "\uf028"
  }

  function micIcon(muted) {
    return muted ? "\uf131" : "\uf130"
  }

  BarWidget {
    panelWindow: root.panelWindow
    acceptedButtons: Qt.LeftButton | Qt.RightButton

    onClicked: mouse => {
      if (mouse.button === Qt.LeftButton) {
        ControlCenterState.openAt("volume", root)
        return
      }

      if (mouse.button === Qt.RightButton) {
        VolumeService.toggleSinkMute()
      }
    }

    onScrolled: delta => {
      if (!VolumeService.sink || !VolumeService.sink.audio) {
        return
      }

      VolumeService.adjustSinkVolume(delta)
    }

    BarMetric {
      color: root.hasSink ? root.volumeColor(root.sinkPercent, root.sinkMuted, Theme.textPrimary) : Theme.textPrimary
      bold: root.hasSink && !root.sinkMuted && root.sinkPercent > VolumeService.boostPercent
      sampleText: "200%"
      sampleBold: true
      text: root.hasSink ? root.sinkPercent + "%" : "VOL N/A"
      icon: root.hasSink ? root.volumeIcon(root.sinkPercent, root.sinkMuted) : ""
      iconSample: "\uf028"
    }
  }

  BarWidget {
    panelWindow: root.panelWindow
    acceptedButtons: Qt.LeftButton | Qt.RightButton

    onClicked: mouse => {
      if (mouse.button === Qt.LeftButton) {
        ControlCenterState.openAt("volume", root)
        return
      }

      if (mouse.button === Qt.RightButton) {
        VolumeService.toggleSourceMute()
      }
    }

    onScrolled: delta => {
      if (!VolumeService.source || !VolumeService.source.audio) {
        return
      }

      VolumeService.adjustSourceVolume(delta)
    }

    BarMetric {
      color: root.hasSource
        ? root.volumeColor(root.sourcePercent, root.sourceMuted, VolumeService.micActive ? Theme.micActive : Theme.textPrimary)
        : Theme.textPrimary
      bold: root.hasSource && !root.sourceMuted && root.sourcePercent > VolumeService.boostPercent
      sampleText: "200%"
      sampleBold: true
      text: root.hasSource ? root.sourcePercent + "%" : "MIC N/A"
      icon: root.hasSource ? root.micIcon(root.sourceMuted) : ""
      iconSample: "\uf131"
    }
  }
}

// BarMetric.qml
import QtQuick
import "../theme"

Row {
  id: root

  property string text: ""
  property string sampleText: ""
  property bool sampleBold: false
  property string icon: ""
  property string iconSample: ""
  property bool iconFirst: false
  property bool bold: false
  property color color: Theme.textPrimary

  spacing: 4
  layoutDirection: iconFirst ? Qt.RightToLeft : Qt.LeftToRight

  TextMetrics {
    id: valueMetrics
    font.family: Theme.fontMainFamily
    font.pixelSize: Theme.fontSize
    font.bold: root.sampleBold || root.bold
    text: root.sampleText
  }

  TextMetrics {
    id: iconMetrics
    font.family: Theme.fontIconFamily
    font.pixelSize: Theme.fontSize
    text: root.iconSample !== "" ? root.iconSample : root.icon
  }

  Text {
    id: valueText
    anchors.verticalCenter: parent.verticalCenter
    width: root.sampleText !== ""
      ? Math.ceil(Math.max(valueMetrics.advanceWidth, valueMetrics.boundingRect.width, implicitWidth))
      : implicitWidth
    horizontalAlignment: root.iconFirst ? Text.AlignLeft : Text.AlignRight
    textFormat: Text.PlainText
    font.family: Theme.fontMainFamily
    font.pixelSize: Theme.fontSize
    font.bold: root.bold
    color: root.color
    text: root.text
  }

  Text {
    id: iconText
    anchors.verticalCenter: parent.verticalCenter
    visible: root.icon !== "" || root.iconSample !== ""
    width: Math.ceil(Math.max(iconMetrics.advanceWidth, iconMetrics.boundingRect.width, implicitWidth))
    horizontalAlignment: Text.AlignHCenter
    textFormat: Text.PlainText
    font.family: Theme.fontIconFamily
    font.pixelSize: Theme.fontSize
    color: root.color
    text: root.icon
  }
}

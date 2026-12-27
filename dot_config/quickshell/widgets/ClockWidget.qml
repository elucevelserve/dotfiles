// ClockWidget.qml
import QtQuick
import Quickshell
import "../theme"
import "../states"
import "../services"

BarWidget {
  id: root
  acceptedButtons: Qt.LeftButton | Qt.RightButton

  property bool showDateTime: true
  property int viewYear: 2000
  property int viewMonth: 0

  Component.onCompleted: resetCalendarToToday()

  function resetCalendarToToday() {
    const now = TimeService.minuteDate
    viewYear = now.getFullYear()
    viewMonth = now.getMonth()
  }

  function shiftCalendarMonth(delta) {
    const monthIndex = viewMonth + delta
    viewYear = viewYear + Math.floor(monthIndex / 12)
    viewMonth = ((monthIndex % 12) + 12) % 12
  }

  onClicked: mouse => {
    if (mouse.button === Qt.LeftButton) {
      if (!detailsPopup.visible) {
        root.resetCalendarToToday()
      }
      TimeState.openCalendar(root)
    }
    if (mouse.button === Qt.RightButton) {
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

  PopupWindow {
    id: detailsPopup
    visible: TimeState.calendarVisible && TimeState.calendarAnchorItem === root
    grabFocus: true
    implicitWidth: 260
    implicitHeight: detailsColumn.implicitHeight + 24

    anchor.item: root
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    // PopupAnchor uses marginsRemoved (inward inset), so negative pushes below the bar.
    anchor.margins.bottom: -Theme.popupGap
    anchor.adjustment: PopupAdjustment.Slide

    onVisibleChanged: {
      if (visible) {
        anchor.updateAnchor()
      } else if (TimeState.calendarAnchorItem === root) {
        TimeState.calendarVisible = false
      }
    }

    Shortcut {
      sequence: "Escape"
      onActivated: TimeState.calendarVisible = false
    }

    Rectangle {
      anchors.fill: parent
      color: Theme.surface
      border.width: 1
      border.color: Theme.notificationBorder

      Column {
        id: detailsColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        spacing: 6

        Text {
          text: detailsPopup.visible ? TimeState.detailedTime : ""
          color: Theme.textPrimary
          font.family: Theme.fontMainFamily
          font.pixelSize: Theme.fontSize
        }

        Text {
          text: detailsPopup.visible ? TimeState.detailedDate : ""
          color: Theme.textPrimary
          font.family: Theme.fontMainFamily
          font.pixelSize: Theme.fontSize
        }

        Text {
          text: detailsPopup.visible ? TimeState.calendarMonthLabelFor(root.viewYear, root.viewMonth) : ""
          color: Theme.textPrimary
          font.family: Theme.fontMainFamily
          font.pixelSize: Theme.fontSize
        }

        Row {
          spacing: 8

          Text {
            text: "<"
            color: Theme.textPrimary
            font.family: Theme.fontMainFamily
            font.pixelSize: Theme.fontSize

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: root.shiftCalendarMonth(-1)
            }
          }

          Text {
            text: "Today"
            color: Theme.textPrimary
            font.family: Theme.fontMainFamily
            font.pixelSize: Theme.fontSize

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: root.resetCalendarToToday()
            }
          }

          Text {
            text: ">"
            color: Theme.textPrimary
            font.family: Theme.fontMainFamily
            font.pixelSize: Theme.fontSize

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: root.shiftCalendarMonth(1)
            }
          }
        }

        Text {
          text: detailsPopup.visible ? TimeState.calendarGridRichFor(root.viewYear, root.viewMonth) : ""
          textFormat: Text.RichText
          font.family: Theme.fontMainFamily
          font.pixelSize: Theme.fontSize
          color: Theme.textPrimary
        }
      }
    }
  }
}

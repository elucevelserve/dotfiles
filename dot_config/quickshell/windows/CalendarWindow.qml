// CalendarWindow.qml
import QtQuick
import "../theme"
import "../states"
import "../services"

BarPopupWindow {
  id: root

  popupId: "calendar"
  centered: true
  implicitWidth: 260
  implicitHeight: detailsColumn.implicitHeight + 24

  property int viewYear: 2000
  property int viewMonth: 0

  Component.onCompleted: resetToToday()
  onOpenChanged: {
    if (open) resetToToday()
  }

  function resetToToday() {
    const now = TimeService.minuteDate
    viewYear = now.getFullYear()
    viewMonth = now.getMonth()
  }

  function shiftMonth(delta) {
    const monthIndex = viewMonth + delta
    viewYear = viewYear + Math.floor(monthIndex / 12)
    viewMonth = ((monthIndex % 12) + 12) % 12
  }

  Column {
    id: detailsColumn
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.margins: 12
    spacing: 6

    Text {
      text: root.open ? TimeState.detailedTime : ""
      color: Theme.textPrimary
      font.family: Theme.fontMainFamily
      font.pixelSize: Theme.fontSize
    }

    Text {
      text: root.open ? TimeState.detailedDate : ""
      color: Theme.textPrimary
      font.family: Theme.fontMainFamily
      font.pixelSize: Theme.fontSize
    }

    Text {
      text: root.open ? TimeState.calendarMonthLabelFor(root.viewYear, root.viewMonth) : ""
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
          onClicked: root.shiftMonth(-1)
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
          onClicked: root.resetToToday()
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
          onClicked: root.shiftMonth(1)
        }
      }
    }

    Text {
      text: root.open ? TimeState.calendarGridRichFor(root.viewYear, root.viewMonth) : ""
      textFormat: Text.RichText
      font.family: Theme.fontMainFamily
      font.pixelSize: Theme.fontSize
      color: Theme.textPrimary
    }
  }
}

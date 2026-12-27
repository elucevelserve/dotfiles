// NotificationItem.qml
// Single notification item used by both the center (row) and the popups.
// popup: true = transient popup (expire timer, hover-pause, 2-line body);
// popup: false = center row (time row shown).
import QtQuick
import "../components"
import "../services"
import "../theme"
import "../states"

Rectangle {
  id: root
  property var notification: null
  property bool popup: false
  property bool isPrimaryTimerScreen: true
  property bool _hoverTracked: false

  Component.onDestruction: {
    if (root._hoverTracked && root.notification) {
      NotificationState.setPopupHovered(root.notification.id, false)
      root._hoverTracked = false
    }
  }

  color: Theme.notificationSurface
  border.width: root.notification && root.notification.urgency >= 2 ? 2 : 1
  border.color: {
    if (root.notification && NotificationService.isUnseen(root.notification.id)) return Theme.textPrimary
    if (root.notification && root.notification.urgency >= 2) return Theme.batteryLow
    return Theme.notificationBorder
  }
  radius: Theme.borderRadius
  implicitHeight: column.implicitHeight + 16
  width: root.popup ? 360 : (parent ? parent.width : 400)

  Accessible.role: Accessible.ListItem
  Accessible.name: root.notification ? (root.notification.summary || "") : ""
  Accessible.focusable: true

  readonly property string mediaSource: {
    if (!root.notification) return ""
    const img = NotificationState.normalizeImageSource(root.notification.image || "")
    if (img) return img
    return NotificationState.normalizeImageSource(root.notification.appIcon || "")
  }
  readonly property bool hasMedia: mediaSource.length > 0

  readonly property real textColWidth: width - (hasMedia ? 56 : 16)

  readonly property bool _popupHovered:
    root.popup && !!root.notification && NotificationState.isPopupHovered(root.notification.id)

  Timer {
    id: expireTimer
    running: root.popup && root.isPrimaryTimerScreen && !!root.notification && root.expireMs > 0 && !root._popupHovered
    interval: root.expireMs
    repeat: false
    onTriggered: {
      if (root.notification) NotificationService.markConsumed(root.notification.id)
    }
  }

  // expireTimeout: -1 = server default, 0 = never, critical forced to never
  readonly property real expireMs: {
    if (!root.notification) return 0
    if (root.notification.urgency >= 2) return 0
    const t = root.notification.expireTimeout
    if (t === 0) return 0
    if (t > 0) return t
    return NotificationState.popupAutoDismissMs
  }

  MouseArea {
    id: hoverArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onContainsMouseChanged: {
      if (!root.popup || !root.notification) return
      if (containsMouse !== root._hoverTracked) {
        root._hoverTracked = containsMouse
        NotificationState.setPopupHovered(root.notification.id, containsMouse)
      }
    }
    onClicked: function(mouse) {
      if (mouse.button === Qt.MiddleButton) {
        root.dismiss()
        return
      }
      const actions = (root.notification && root.notification.actions) || []
      const def = actions.find(a => a.identifier === "default")
      if (def) def.invoke()
      else if (actions.length === 1) actions[0].invoke()
      else root.dismiss()
    }
  }

  Column {
    id: column
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.margins: 8
    spacing: 4

    Row {
      spacing: 8
      width: parent.width

      Image {
        source: root.mediaSource
        visible: root.hasMedia
        width: 32
        height: 32
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        smooth: true
      }

      Column {
        width: root.textColWidth
        spacing: 2

        Text {
          text: root.notification ? (root.notification.summary || "Notification") : ""
          color: Theme.textPrimary
          font.family: Theme.fontMainFamily
          font.pixelSize: Theme.fontSize
          font.bold: true
          elide: Text.ElideRight
          width: parent.width
        }

        Text {
          id: bodyText
          // StyledText: renders inline markup without a QTextDocument —
          // maximumLineCount/elide work (RichText ignores both)
          textFormat: Text.StyledText
          linkColor: Theme.accent
          text: root.notification ? NotificationService.formatBody(root.notification.body) : ""
          color: Theme.textMuted
          font.family: Theme.fontMainFamily
          font.pixelSize: Theme.fontSize
          wrapMode: Text.Wrap
          maximumLineCount: root.popup ? 2 : 15
          elide: Text.ElideRight
          width: parent.width
          visible: text.length > 0
          onLinkActivated: function(link) {
            Qt.openUrlExternally(link)
            if (root.popup) root.dismiss()
          }
        }

        Text {
          textFormat: Text.RichText
          text: {
            if (!root.notification || root.popup) return ""
            const t = root.formatTime(root.notification)
            if (NotificationService.isArrivedDuringDnd(root.notification.id)) {
              return Theme.iconSpan("&#xf1f6;") + (t ? " " + t : "")
            }
            return t
          }
          color: Theme.textMuted
          font.family: Theme.fontMainFamily
          font.pixelSize: Theme.fontSize - 1
          width: parent.width
          visible: text.length > 0
        }
      }
    }

    NotificationActionsBar {
      visible: !!root.notification && (root.notification.actions || []).length > 0
      notification: root.notification
    }
  }

  function formatTime(notif) {
    if (!notif) return ""
    const ms = NotificationService.getTime(notif.id)
    if (!ms) return ""
    const d = new Date(ms)
    const diff = TimeService.minuteDate.getTime() - ms
    if (diff < 60000) return "just now"
    if (diff < 3600000) return Math.floor(diff / 60000) + "m ago"
    if (diff < 86400000) return Math.floor(diff / 3600000) + "h ago"
    return d.toLocaleDateString(Qt.locale(), "MMM d")
  }

  function dismiss() {
    if (root.notification) NotificationState.dismiss(root.notification.id)
  }
}

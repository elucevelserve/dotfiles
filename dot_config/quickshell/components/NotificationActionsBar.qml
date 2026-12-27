// NotificationActionsBar.qml
// Renders a notification's actions[] as a row of buttons.
import QtQuick
import "../components"
import "../services"

Row {
  id: root
  property var notification: null
  spacing: 6

  readonly property var actions: {
    void NotificationService.revision
    return root.notification
      ? NotificationService.getActions(String(root.notification.id))
      : []
  }

  function invoke(idx) {
    if (idx < 0 || idx >= actions.length) return
    if (!root.notification) return
    const raw = root.notification.actions && root.notification.actions[idx]
    if (raw && raw.invoke) raw.invoke()
  }

  Repeater {
    model: root.actions
    delegate: ActionButton {
      required property var modelData
      required property int index
      text: modelData ? (modelData.label || "") : ""
      visible: text.length > 0
      onClicked: root.invoke(index)
    }
  }
}

// BarPopupWindow.qml
// Shared root for top-bar dropdown popups: owns visibility sync with
// BarPopupState, anchor positioning, Esc dismissal, and the surface frame.
import QtQuick
import Quickshell
import "../theme"
import "../states"

PopupWindow {
  id: root

  required property string popupId
  property bool centered: false

  default property alias content: frame.data

  readonly property bool open: BarPopupState.activeId === root.popupId

  visible: open
  grabFocus: true

  anchor.item: open ? BarPopupState.activeAnchor : null
  anchor.edges: centered ? Edges.Bottom : (Edges.Bottom | Edges.Right)
  anchor.gravity: centered ? Edges.Bottom : (Edges.Bottom | Edges.Left)
  anchor.adjustment: PopupAdjustment.Slide

  function close() {
    BarPopupState.close(root.popupId)
  }

  onVisibleChanged: {
    if (visible) anchor.updateAnchor()
    else BarPopupState.close(popupId)
  }

  Connections {
    target: root.anchor
    function onItemChanged() {
      if (root.visible && root.anchor.item) root.anchor.updateAnchor()
    }
  }

  Shortcut {
    enabled: root.visible
    sequence: "Escape"
    onActivated: root.close()
  }

  Rectangle {
    id: frame
    anchors.fill: parent
    color: Theme.surface
    border.width: 1
    border.color: Theme.notificationBorder
  }
}

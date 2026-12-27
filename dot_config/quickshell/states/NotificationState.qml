// NotificationState.qml
// Read-only projections + DND/focus state.
pragma Singleton
import Quickshell
import QtQuick
import "../services"

Singleton {
  id: root

  property var service: NotificationService
  property bool dndEnabled: service.dndEnabled
  property int popupAutoDismissMs: 6000

  property bool centerVisible: false
  property Item centerAnchorItem: null
  readonly property int centerWidth: 420

  property var _hoveredCounts: ({})
  property int _hoverRevision: 0

  onCenterVisibleChanged: {
    service.setCenterOpen(centerVisible)
    if (!centerVisible) service.markAllSeen()
  }

  function openCenter(widget) {
    if (centerVisible && centerAnchorItem === widget) {
      centerVisible = false
      return
    }
    ControlCenterState.visible = false
    TimeState.calendarVisible = false
    centerAnchorItem = widget
    centerVisible = true
  }

  function setPopupHovered(id, hovered) {
    const key = String(id)
    const cur = _hoveredCounts[key] || 0
    const nextVal = Math.max(0, cur + (hovered ? 1 : -1))
    if (nextVal === cur) return
    const next = Object.assign({}, _hoveredCounts)
    if (nextVal === 0) delete next[key]
    else next[key] = nextVal
    _hoveredCounts = next
    _hoverRevision = _hoverRevision + 1
  }

  function isPopupHovered(id) {
    void _hoverRevision
    return (_hoveredCounts[String(id)] || 0) > 0
  }

  function _allNotifications() {
    const tracked = service.tracked
    const result = []
    for (const id in tracked) {
      const n = tracked[id]
      if (n) result.push(n)
    }
    return result
  }

  // Time-ordered (newest first) — survives restores, unlike id order.
  readonly property var items: _allNotifications().sort((a, b) => service.getTime(b.id) - service.getTime(a.id))

  readonly property int count: items.length

  readonly property var popupItems: {
    void service.revision
    if (centerVisible) return []
    return items.filter(n => !service.isConsumed(n.id))
  }

  readonly property int popupCount: popupItems.length

  function setDndEnabled(v) { service.setDndEnabled(v) }
  function dismiss(id) { service.dismissNotification(id) }
  function clearAll() { service.clearAll() }

  function normalizeImageSource(value) {
    if (!value || value.length === 0) return ""
    if (value.indexOf("://") !== -1) return value
    if (value.startsWith("/")) return "file://" + value
    return Quickshell.iconPath(value, true)
  }
}

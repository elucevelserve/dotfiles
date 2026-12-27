// TimeService.qml
pragma Singleton
import Quickshell
import QtQuick

Singleton {
  id: root

  property bool secondsEnabled: false

  readonly property date minuteDate: minuteClock.date
  readonly property date date: secondsEnabled ? secondClock.date : minuteClock.date

  signal tickSeconds
  signal tickMinutes

  SystemClock {
    id: secondClock
    enabled: root.secondsEnabled
    precision: SystemClock.Seconds
    onDateChanged: root.tickSeconds()
  }

  SystemClock {
    id: minuteClock
    precision: SystemClock.Minutes
    onDateChanged: root.tickMinutes()
  }
}

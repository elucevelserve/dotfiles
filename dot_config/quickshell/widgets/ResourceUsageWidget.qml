import QtQuick
import "../theme"
import "../states"
import "../services"

BarWidget {
  id: root
  interactive: false

  Row {
    id: usageRow
    spacing: 12

    BarMetric {
      sampleText: "100%"
      text: ResourceUsageService.cpuUsage
      icon: "\uf2db"
    }

    BarMetric {
      sampleText: "100%"
      text: ResourceUsageService.memoryUsage
      icon: "\uf538"
    }

    BarMetric {
      sampleText: "100%"
      text: ResourceUsageService.diskUsage
      icon: "\uf0a0"
    }

    BarMetric {
      sampleText: "100°C"
      text: ResourceUsageService.temperature
      icon: "\uf2c9"
    }
  }
}

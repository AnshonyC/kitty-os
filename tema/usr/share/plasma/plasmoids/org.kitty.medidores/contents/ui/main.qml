import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors

// 4 medidores en tiempo real (ksystemstats): procesador, RAM, disco y gráfica.
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    function par(a, b) { return (a.formattedValue || "") + " / " + (b.formattedValue || "") }
    component Sensor: Sensors.Sensor { updateRateLimit: 1500 }
    Sensor { id: cpu; sensorId: "cpu/all/usage" }
    Sensor { id: temp; sensorId: "cpu/all/averageTemperature"; updateRateLimit: 3000 }
    Sensor { id: ram; sensorId: "memory/physical/usedPercent" }
    Sensor { id: ramUsada; sensorId: "memory/physical/used" }
    Sensor { id: ramTotal; sensorId: "memory/physical/total"; updateRateLimit: 60000 }
    Sensor { id: disco; sensorId: "disk/all/usedPercent"; updateRateLimit: 10000 }
    Sensor { id: discoUsado; sensorId: "disk/all/used"; updateRateLimit: 10000 }
    Sensor { id: discoTotal; sensorId: "disk/all/total"; updateRateLimit: 60000 }
    Sensor { id: gpu; sensorId: "gpu/gpu0/usage" }
    Sensor { id: gpuFrec; sensorId: "gpu/gpu0/coreFrequency"; updateRateLimit: 3000 }

    fullRepresentation: Item {
        Layout.preferredWidth: 4 * 104 + 3 * 12
        Layout.preferredHeight: 104
        Row {
            anchors.centerIn: parent
            spacing: 12
            Burbuja { width: 104; height: 104; valor: cpu.value || 0; emoji: "🌸"; etiqueta: "CPU"; detalle: temp.formattedValue || "" }
            Burbuja { width: 104; height: 104; valor: ram.value || 0; emoji: "🍬"; etiqueta: "RAM"; detalle: root.par(ramUsada, ramTotal) }
            Burbuja { width: 104; height: 104; valor: disco.value || 0; emoji: "💾"; etiqueta: "Disco"; detalle: root.par(discoUsado, discoTotal) }
            Burbuja { width: 104; height: 104; valor: gpu.value || 0; emoji: "✨"; etiqueta: "Gráfica"; detalle: gpuFrec.formattedValue || "" }
        }
    }
}

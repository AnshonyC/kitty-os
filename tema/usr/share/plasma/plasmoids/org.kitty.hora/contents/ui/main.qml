import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

// Fecha y hora de la barra: rosa casi blanco con un halo ciruela difuminado detrás,
// para leerse sobre el cristal rosa sin el contraste duro del texto oscuro.
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    property date ahora: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.ahora = new Date() }

    fullRepresentation: Item {
        Layout.preferredWidth: fila.implicitWidth + 24
        Layout.minimumWidth: Layout.preferredWidth
        Layout.fillHeight: true

        Row {
            id: fila
            anchors.centerIn: parent
            spacing: 8
            Text {
                text: root.ahora.toLocaleDateString(Qt.locale("es_ES"), "dddd d 'de' MMMM")
                font { family: "Nunito"; pixelSize: 16; weight: Font.ExtraBold }
                color: "#fff3f9"
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: "✿"
                font { pixelSize: 12 }
                color: "#ffc2e0"
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: Qt.formatTime(root.ahora, "HH:mm")
                font { family: "Nunito"; pixelSize: 17; weight: Font.Black }
                color: "#ffffff"
                anchors.verticalCenter: parent.verticalCenter
            }
            visible: false
        }
        MultiEffect {
            source: fila
            anchors.fill: fila
            shadowEnabled: true
            shadowColor: "#5a1a4c"
            shadowOpacity: 1.0
            shadowBlur: 0.45
            shadowVerticalOffset: 1
            shadowHorizontalOffset: 0
        }
    }
}

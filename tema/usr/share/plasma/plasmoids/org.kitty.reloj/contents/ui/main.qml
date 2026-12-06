import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

// Reloj grande kawaii: hora en letra redonda gruesa, blanca con sombra ciruela suave
// (se lee sobre cielo claro u oscuro) y la fecha en una pastilla rosa.
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    property date ahora: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.ahora = new Date() }

    readonly property color ciruela: "#5a1f4a"
    readonly property color rosa: "#ff8fc6"

    fullRepresentation: Item {
        Layout.preferredWidth: 520
        Layout.preferredHeight: 260

        Item {
            id: contenido
            anchors.fill: parent

            Row {
                id: hora
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                spacing: 6
                Text {
                    text: Qt.formatTime(root.ahora, "hh")
                    font { family: "Nunito"; pixelSize: contenido.height * 0.58; weight: Font.Black }
                    color: "white"
                }
                Text {  // dos puntos que laten como un corazón
                    text: ":"
                    font { family: "Nunito"; pixelSize: contenido.height * 0.58; weight: Font.Black }
                    color: root.rosa
                    opacity: root.ahora.getSeconds() % 2 ? 0.55 : 1
                    Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.InOutSine } }
                }
                Text {
                    text: Qt.formatTime(root.ahora, "mm")
                    font { family: "Nunito"; pixelSize: contenido.height * 0.58; weight: Font.Black }
                    color: "white"
                }
            }

            Rectangle {   // pastilla de la fecha
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: hora.bottom
                anchors.topMargin: -contenido.height * 0.04
                height: fecha.implicitHeight + 14
                width: fecha.implicitWidth + 40
                radius: height / 2
                color: Qt.rgba(1, 0.56, 0.78, 0.82)
                border.color: Qt.rgba(1, 1, 1, 0.75); border.width: 1.5
                Text {
                    id: fecha
                    anchors.centerIn: parent
                    text: "🌸  " + root.ahora.toLocaleDateString(Qt.locale("es_ES"), "dddd, d 'de' MMMM")
                    font { family: "Nunito"; pixelSize: contenido.height * 0.085; weight: Font.ExtraBold }
                    color: "white"
                }
            }
        }

        // Sombra ciruela suave detrás de todo: contraste sobre cualquier parte del fondo
        MultiEffect {
            source: contenido
            anchors.fill: contenido
            shadowEnabled: true
            shadowColor: root.ciruela
            shadowOpacity: 0.75
            shadowBlur: 0.9
            shadowVerticalOffset: 3
            shadowHorizontalOffset: 0
        }
    }
}

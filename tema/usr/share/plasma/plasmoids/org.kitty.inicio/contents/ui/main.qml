import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

// Flor de inicio: más grande que la barra, sobresale por debajo . Al pulsarla abre el menú de aplicaciones (Kickoff).
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    P5Support.DataSource { id: sh; engine: "executable"; onNewData: (f) => disconnectSource(f) }

    fullRepresentation: Item {
        id: caja
        Layout.preferredWidth: height * 1.35
        Layout.minimumWidth: Layout.preferredWidth
        Layout.fillHeight: true

        Item {
            id: flor
            // más grande que su hueco: ocupa toda la altura de la barra, por encima de los márgenes
            // sobresale por debajo de la cápsula, hacia el margen flotante (que no se desenfoca)
            width: caja.height + 16; height: width
            x: (caja.width - width) / 2
            y: -2
            scale: zona.pressed ? 0.9 : (zona.containsMouse ? 1.08 : 1)
            Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
            rotation: zona.containsMouse ? 12 : 0
            Behavior on rotation { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }

            Image {
                id: img
                anchors.fill: parent
                source: Qt.resolvedUrl("../images/flor.png")
                sourceSize: Qt.size(256, 256)
                smooth: true; mipmap: true
                visible: false
            }
            // Contorno ciruela suave: se distingue sobre la barra rosa
            MultiEffect {
                anchors.fill: img
                source: img
                shadowEnabled: true
                shadowColor: "#6b1f55"
                shadowOpacity: 0.55
                shadowBlur: 0.4
                shadowVerticalOffset: 1.5
            }
        }
        MouseArea {
            id: zona
            anchors.fill: parent
            hoverEnabled: true
            onClicked: sh.connectSource("qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.activateLauncherMenu")
        }
    }
}

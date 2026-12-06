import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

// Actualizaciones pendientes (kitty-actualizaciones-revisar: dnf + flatpak + fwupd, sin root,
// cada 3 h y al pulsar ↻). «Actualizar ahora» abre Konsole con kitty-actualizar: Enter y listo.
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    property var lista: []
    property bool revisando: false
    property string revisado: ""
    property string version: ""
    readonly property int nSis: lista.filter(a => a.tipo === "SIS").length
    readonly property int nApp: lista.filter(a => a.tipo === "APP").length
    readonly property int nFw: lista.filter(a => a.tipo === "FW").length

    P5Support.DataSource {
        id: sh
        engine: "executable"
        onNewData: (fuente, datos) => {
            if (fuente.indexOf("revisar") !== -1) {
                const v = (datos.stdout || "").split("\n").find(l => l.startsWith("VER "))
                if (v) root.version = v.slice(4).trim()
                root.lista = (datos.stdout || "").split("\n").map(l => l.trim().split(/\s+/))
                    .filter(p => ["SIS", "APP", "FW"].indexOf(p[0]) !== -1)
                    .map(p => ({ tipo: p[0], nombre: p[1], version: p[2] || "" }))
                root.revisado = Qt.formatTime(new Date(), "HH:mm")
                root.revisando = false
            }
            disconnectSource(fuente)
        }
    }
    function revisar() {
        if (revisando) return
        revisando = true
        sh.connectSource("/usr/bin/kitty-actualizaciones-revisar # " + Date.now())
    }
    function actualizar() {
        sh.connectSource("konsole --hide-menubar -p tabtitle='Actualizar Kitty' -e /usr/bin/kitty-actualizar # " + Date.now())
    }
    Timer { interval: 3 * 60 * 60 * 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.revisar() }

    fullRepresentation: Item {
        Layout.preferredWidth: 360
        Layout.preferredHeight: 250

        FondoCristal { anchors.fill: tarjeta; radio: 26; suavidadBorde: 0.4 }   // desenfoque real detrás
        Rectangle {   // tarjeta de cristal
            id: tarjeta
            anchors.fill: parent; anchors.margins: 4
            radius: 26
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.20) }
                GradientStop { position: 1; color: Qt.rgba(1, 0.72, 0.87, 0.14) }
            }
            border.width: 1.5; border.color: Qt.rgba(1, 1, 1, 0.55)
            Rectangle { width: parent.width * 0.6; height: 22; radius: 11; x: 22; y: 8; color: Qt.rgba(1, 1, 1, 0.14) }
        }

        Item {
            id: contenido
            anchors.fill: tarjeta; anchors.margins: 18
            Column {
                id: col
                width: parent.width
                spacing: 8
                Row {
                    spacing: 8
                    Text { text: "🎀 Actualizaciones"; color: "white"; font { family: "Nunito"; pixelSize: 19; weight: Font.Black } }
                    Text { anchors.baseline: parent.children[0].baseline
                           text: root.revisando ? "revisando…" : (root.revisado ? "· " + root.revisado : "")
                           color: "#ffe3f1"; font { family: "Nunito"; pixelSize: 12; weight: Font.Bold } }
                }
                Text {
                    width: parent.width
                    text: root.lista.length === 0 ? (root.revisado ? "Todo al día ✓ ✿" : "Revisando…")
                          : root.lista.length + (root.lista.length === 1 ? " actualización pendiente" : " actualizaciones pendientes")
                    color: "#fff4fa"; wrapMode: Text.WordWrap
                    font { family: "Nunito"; pixelSize: 15; weight: Font.ExtraBold }
                }
                Row {   // contadores por tipo
                    spacing: 8
                    Repeater {
                        model: [["💻", "Sistema", root.nSis], ["🧸", "Apps", root.nApp], ["🔧", "Firmware", root.nFw]]
                        Rectangle {
                            height: 26; radius: 13
                            width: et.implicitWidth + 20
                            color: modelData[2] > 0 ? Qt.rgba(1, 0.45, 0.72, 0.85) : Qt.rgba(0.35, 0.1, 0.3, 0.30)
                            border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.45)
                            Text { id: et; anchors.centerIn: parent; text: modelData[0] + " " + modelData[1] + " " + modelData[2]
                                   color: "white"; font { family: "Nunito"; pixelSize: 12; weight: Font.Bold } }
                        }
                    }
                }
                Text {   // primeros nombres
                    width: parent.width
                    visible: root.lista.length > 0
                    text: root.lista.slice(0, 3).map(a => a.nombre).join(", ") + (root.lista.length > 3 ? "…" : "")
                    elide: Text.ElideRight
                    color: "#ffe3f1"; font { family: "Nunito"; pixelSize: 12; weight: Font.DemiBold }
                }
            }
            visible: false
        }
        MultiEffect {
            source: contenido; anchors.fill: contenido
            shadowEnabled: true; shadowColor: "#5a1a4c"; shadowOpacity: 0.9; shadowBlur: 0.45; shadowVerticalOffset: 1
        }

        Text {   // versión del sistema, abajo a la derecha de la tarjeta
            anchors { right: tarjeta.right; bottom: tarjeta.bottom; rightMargin: 18; bottomMargin: 66 }
            text: root.version ? "🌸 " + root.version : ""
            color: "#fff0f7"; style: Text.Raised; styleColor: "#6b2a5e"
            font { family: "Nunito"; pixelSize: 12; weight: Font.ExtraBold }
        }
        Row {   // botones (fuera del efecto para que reciban el ratón)
            anchors { left: tarjeta.left; bottom: tarjeta.bottom; leftMargin: 18; bottomMargin: 16 }
            spacing: 10
            Rectangle {
                id: boton
                height: 38; radius: 19
                width: etBoton.implicitWidth + 36
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: zonaAct.containsMouse ? "#ff5fa8" : "#ff7fb8" }
                    GradientStop { position: 1; color: zonaAct.containsMouse ? "#e36ad8" : "#f19be3" }
                }
                border.width: 1.5; border.color: Qt.rgba(1, 1, 1, 0.75)
                scale: zonaAct.pressed ? 0.95 : (zonaAct.containsMouse ? 1.04 : 1)
                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } }
                Text { id: etBoton; anchors.centerIn: parent; text: "✨ Actualizar ahora"
                       color: "white"; font { family: "Nunito"; pixelSize: 15; weight: Font.Black } }
                MouseArea { id: zonaAct; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.actualizar() }
            }
            Rectangle {
                width: 38; height: 38; radius: 19
                color: zonaRev.containsMouse ? Qt.rgba(1, 0.56, 0.78, 0.9) : Qt.rgba(0.35, 0.1, 0.3, 0.4)
                border.width: 1.5; border.color: Qt.rgba(1, 1, 1, 0.55)
                Text { anchors.centerIn: parent; text: "↻"; color: "white"; font { pixelSize: 20; weight: Font.Black }
                       RotationAnimator on rotation { running: root.revisando; loops: Animation.Infinite; from: 0; to: 360; duration: 900 } }
                MouseArea { id: zonaRev; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.revisar() }
            }
        }
    }
}

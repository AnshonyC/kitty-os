import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

// «Escritorio de Kitty» (Ajustes): mostrar/ocultar cada widget del escritorio, entrar al modo de
// edición para moverlos, configurar la frase y restablecer la colocación original. Habla con
// plasmashell por su API de guiones (evaluateScript). Se abre con «plasmawindowed org.kitty.ajustes».
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation

    // id del widget, nombre, emoji y su sitio por defecto (x, y, ancho, alto) en 1920x1080
    readonly property var widgets: [
        { id: "org.kitty.reloj", n: "Reloj grande", e: "🕰", g: [704, 32, 528, 256] },
        { id: "org.kitty.medidores", n: "Medidores (CPU, RAM, disco, gráfica)", e: "🌸", g: [32, 42, 464, 128] },
        { id: "org.kitty.escritorio", n: "Archivos recientes", e: "📁", g: [32, 176, 512, 112] },
        { id: "org.kitty.actualizaciones", n: "Actualizaciones", e: "🎀", g: [1520, 48, 368, 272] },
        { id: "org.kitty.frases", n: "Frase del día", e: "💬", g: [400, 752, 1120, 144] }
    ]
    property var presentes: ({})

    P5Support.DataSource {
        id: sh
        engine: "executable"
        onNewData: (fuente, datos) => {
            if (fuente.indexOf("#estado") !== -1) {
                const p = {}
                for (const l of (datos.stdout || "").split("\n")) {
                    const m = l.trim().split(" ")
                    if (m.length === 2) p[m[0]] = m[1] === "1"
                }
                root.presentes = p
            } else estado.restart()
            disconnectSource(fuente)
        }
    }
    function guion(js, marca) {
        sh.connectSource("qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \""
                         + js.replace(/"/g, '\\"') + "\" #" + (marca || "") + Date.now())
    }
    function leer() {
        guion("var d=desktops()[0]; var t=d.widgets().map(function(w){return w.type;});"
              + root.widgets.map(w => "print('" + w.id + " '+(t.indexOf('" + w.id + "')>=0?1:0)+'\\n');").join(""), "estado")
    }
    function poner(w, si) {
        if (si) guion("desktops()[0].addWidget('" + w.id + "'," + w.g.join(",") + ");")
        else guion("desktops()[0].widgets('" + w.id + "').forEach(function(x){x.remove();});")
    }
    // según el tamaño real de la pantalla (kitty-colocar-widgets); pone primero los que falten
    function restablecer() {
        guion("var d=desktops()[0];" + root.widgets.map(w =>
            "if(d.widgets('" + w.id + "').length==0) d.addWidget('" + w.id + "'," + w.g.join(",") + ");").join(""))
        sh.connectSource("sh -c 'sleep 1; kitty-colocar-widgets' #c" + Date.now())
    }
    Timer { id: estado; interval: 600; onTriggered: root.leer() }
    Component.onCompleted: leer()

    fullRepresentation: Item {
        Layout.preferredWidth: 620
        Layout.preferredHeight: 560
        Layout.minimumWidth: 520
        Layout.minimumHeight: 480
        Rectangle {
            anchors.fill: parent
            gradient: Gradient { GradientStop { position: 0; color: "#5c2452" } GradientStop { position: 1; color: "#8a3d78" } }
        }
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 22
            spacing: 12
            Text { text: "🌸 Escritorio de Kitty"; color: "white"; font { family: "Nunito"; pixelSize: 26; weight: Font.Black } }
            Text {
                Layout.fillWidth: true; wrapMode: Text.WordWrap
                text: "Elige qué widgets se ven en el escritorio. Para moverlos o cambiarles el tamaño usa «Mover widgets»."
                color: "#ffe3f1"; font { family: "Nunito"; pixelSize: 14; weight: Font.DemiBold }
            }
            Repeater {
                model: root.widgets
                Rectangle {
                    Layout.fillWidth: true
                    height: 52; radius: 16
                    color: Qt.rgba(1, 1, 1, 0.12); border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.3)
                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 12
                        Text { text: modelData.e + "  " + modelData.n; color: "white"; Layout.fillWidth: true
                               font { family: "Nunito"; pixelSize: 15; weight: Font.Bold } }
                        QQC2.Switch {
                            checked: root.presentes[modelData.id] === true
                            onToggled: root.poner(modelData, checked)
                        }
                    }
                }
            }
            Item { Layout.fillHeight: true }
            Flow {
                Layout.fillWidth: true; spacing: 8
                QQC2.Button { text: "✋ Mover widgets"; onClicked: sh.connectSource("qdbus-qt6 org.kde.plasmashell /PlasmaShell org.freedesktop.DBus.Properties.Set org.kde.PlasmaShell editMode true #m" + Date.now()) }
                QQC2.Button { text: "💬 Configurar la frase"; onClicked: root.guion("desktops()[0].widgets('org.kitty.frases').forEach(function(x){x.showConfigurationInterface();});") }
                QQC2.Button { text: "🖼 Cambiar fondo"; onClicked: root.guion("desktops()[0].showConfigurationInterface();") }
                QQC2.Button { text: "↺ Restablecer colocación"; onClicked: root.restablecer() }
            }
        }
    }
}

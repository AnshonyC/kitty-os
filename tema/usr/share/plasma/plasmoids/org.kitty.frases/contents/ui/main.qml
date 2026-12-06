import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

// Frase del día (Wikiquote en español, Plantilla:MMDD), portada del tablero de runikka con el
// estilo de Kitty: texto rosa casi blanco con halo ciruela, autor en pastilla rosa, ↻ otra frase
// y ⧉ copiar («frase» — Autor). Se descarga una vez al día y se guarda: sin internet se ve la última.
// Tamaño, tipografía, grosor, alineación y ancho: clic derecho → Configurar.
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    readonly property var cfg: Plasmoid.configuration
    property string hoy: Qt.formatDate(new Date(), "yyyy-MM-dd")
    property bool cargando: false
    property bool copiado: false

    function obtener(url, listo) {
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => { if (x.readyState === XMLHttpRequest.DONE) listo(x.status, x.responseText) }
        x.open("GET", url)
        x.send()
    }
    function limpiar(h) {
        return h.replace(/<br\s*\/?>/g, "\n").replace(/<[^>]+>/g, "")
                .replace(/&#160;|&nbsp;/g, " ").replace(/&amp;/g, "&").replace(/&quot;/g, "\"")
                .replace(/&#39;/g, "'").replace(/&lt;/g, "<").replace(/&gt;/g, ">")
                .replace(/[ \t]+/g, " ").trim()
    }
    function buscarFrase(otra) {
        hoy = Qt.formatDate(new Date(), "yyyy-MM-dd")
        if ((!otra && cfg.diaFrase === hoy) || cargando) return
        // otra frase: la de un día al azar (2024 es bisiesto: incluye el 29 de febrero)
        const md = Qt.formatDate(otra ? new Date(2024, 0, 1 + Math.floor(Math.random() * 366)) : new Date(), "MMdd")
        cargando = true
        obtener("https://es.wikiquote.org/w/api.php?action=parse&page=Plantilla:" + md
                + "&prop=text&format=json&formatversion=2&disablelimitreport=1", (estado, texto) => {
            cargando = false
            if (estado !== 200) return
            try {
                const t = JSON.parse(texto).parse.text
                const q = /text-align:center; ?font-weight: ?bold[^>]*>([\s\S]*?)<\/div>/.exec(t)
                const a = /text-align:right">([\s\S]*?)<br\s*\/?>/.exec(t)
                if (!q) return
                cfg.frase = limpiar(q[1])
                cfg.autor = a ? limpiar(a[1]) : ""
                cfg.diaFrase = hoy
            } catch (e) { console.warn("kitty-frases:", e) }
        })
    }
    Timer {   // de hoy: revisar cada 30 min (cambio de día); vieja o sin descargar: cada 2 min
        interval: root.cfg.diaFrase === root.hoy ? 30 * 60 * 1000 : 2 * 60 * 1000
        running: true; repeat: true
        onTriggered: root.buscarFrase(false)
    }
    Component.onCompleted: buscarFrase(false)

    // algunas frases ya traen comillas: se quitan antes de poner las nuestras
    readonly property string frase: cfg.frase ? cfg.frase.replace(/^[\s«"“']+|[\s»"”']+$/g, "") : ""
    function copiar() {
        portapapeles.text = "«" + frase + "»" + (cfg.autor ? "\n— " + cfg.autor : "")
        portapapeles.selectAll(); portapapeles.copy()
        copiado = true; finCopiado.restart()
    }
    TextEdit { id: portapapeles; visible: false }
    Timer { id: finCopiado; interval: 1800; onTriggered: root.copiado = false }

    readonly property int alineacion: [Qt.AlignLeft, Qt.AlignHCenter, Qt.AlignRight][cfg.alineacion] ?? Qt.AlignHCenter

    fullRepresentation: Item {
        id: caja
        Layout.preferredWidth: root.cfg.ancho
        Layout.preferredHeight: col.implicitHeight + 24
        Layout.minimumHeight: Layout.preferredHeight

        FondoCristal {   // mismo cristal borroso de bordes difuminados que la fila de carpetas
            x: col.x - 28; y: col.y - 18
            width: col.width + 56; height: col.height + 36
            radio: 30; suavidadBorde: 1.0
        }
        Column {
            id: col
            width: Math.min(caja.width, root.cfg.ancho) - 24
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom; anchors.bottomMargin: 10   // apoyada abajo: una frase corta no se queda arriba
            spacing: 10

            Item {   // la frase con halo ciruela (MultiEffect)
                width: parent.width
                height: texto.implicitHeight
                Text {
                    id: texto
                    width: parent.width
                    text: root.frase ? "«" + root.frase + "»" : "…"
                    wrapMode: Text.WordWrap
                    horizontalAlignment: root.cfg.alineacion === 0 ? Text.AlignLeft : root.cfg.alineacion === 2 ? Text.AlignRight : Text.AlignHCenter
                    font.family: root.cfg.fuente
                    font.pixelSize: root.cfg.tamano
                    font.weight: root.cfg.grosor
                    lineHeight: 1.12
                    color: "#fff4fa"
                    // un pelito más gruesa sin crecer: contorno de 1 px del mismo color (Comfortaa ya está en Bold)
                    style: Text.Outline; styleColor: Qt.rgba(1, 0.957, 0.98, 0.45)
                    visible: false
                }
                MultiEffect {
                    source: texto; anchors.fill: texto
                    shadowEnabled: true; shadowColor: "#5a1a4c"
                    shadowOpacity: 1.0; shadowBlur: 0.45; shadowVerticalOffset: 2
                }
            }

            Row {   // autor + botones
                spacing: 8
                anchors.horizontalCenter: root.cfg.alineacion === 1 ? parent.horizontalCenter : undefined
                anchors.right: root.cfg.alineacion === 2 ? parent.right : undefined
                Rectangle {
                    visible: root.cfg.autor !== ""
                    height: autor.implicitHeight + 10
                    width: autor.implicitWidth + 28
                    radius: height / 2
                    color: Qt.rgba(1, 0.56, 0.78, 0.85)
                    border.color: Qt.rgba(1, 1, 1, 0.7); border.width: 1.2
                    Text {
                        id: autor
                        anchors.centerIn: parent
                        text: "— " + root.cfg.autor
                        font.family: root.cfg.fuente
                        font.pixelSize: Math.max(13, Math.round(root.cfg.tamano * 0.55))
                        font.weight: Font.Bold
                        color: "white"
                    }
                }
                Boton {   // ⧉ copiar
                    icono: root.copiado ? "dialog-ok-apply" : "edit-copy"
                    ayuda: root.copiado ? "¡Copiada!" : "Copiar frase y autor"
                    onPulsado: root.copiar()
                }
                Boton {   // ↻ otra frase
                    icono: "view-refresh"
                    ayuda: "Otra frase"
                    girando: root.cargando
                    onPulsado: root.buscarFrase(true)
                }
            }
        }
    }

    component Boton: Rectangle {
        id: b
        property string icono
        property string ayuda
        property bool girando: false
        signal pulsado()
        width: 30; height: 30; radius: 15
        anchors.verticalCenter: parent.verticalCenter
        color: zona.containsMouse ? Qt.rgba(1, 0.56, 0.78, 0.95) : Qt.rgba(0.35, 0.1, 0.3, 0.45)
        border.width: 1.2; border.color: Qt.rgba(1, 1, 1, zona.containsMouse ? 0.85 : 0.4)
        Behavior on color { ColorAnimation { duration: 150 } }
        scale: zona.pressed ? 0.9 : 1
        Behavior on scale { NumberAnimation { duration: 120 } }
        Kirigami.Icon {
            anchors.centerIn: parent
            width: 16; height: 16
            source: b.icono
            color: "white"; isMask: true
            RotationAnimator on rotation { running: b.girando; loops: Animation.Infinite; from: 0; to: 360; duration: 900 }
        }
        MouseArea {
            id: zona
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: b.pulsado()
        }
    }
}

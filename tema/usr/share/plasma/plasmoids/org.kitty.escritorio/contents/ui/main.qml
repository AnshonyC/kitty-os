import QtQuick
import QtQuick.Layouts
import QtCore
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.private.desktopcontainment.folder as Folder

// Fila de recientes (portada de la fila de escritorio del tablero de runikka, estilo Kitty): lo usado
// recientemente en todo el sistema (recentlyused:/), lo más reciente primero. Caben las celdas que permita el ancho;
// clic abre con su programa; «•••» abre la carpeta en Archivos.
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    // lo usado recientemente en todo el sistema (archivos y carpetas), lo más nuevo primero (orden de KIO)
    readonly property url carpeta: "recentlyused:/"

    // Respaldo mientras no haya historial (instalación nueva): lo último modificado en la carpeta personal
    Folder.FolderModel {
        id: descargas
        url: StandardPaths.writableLocation(StandardPaths.HomeLocation)
        sortMode: 2; sortDesc: true; sortDirsFirst: false
        parseDesktopFiles: true; previews: true; usedByContainment: false
    }
    // Recientes primero; si son menos de 5 se completa con lo último de la carpeta personal (sin repetir)
    Repeater { id: contador; model: modelo; Item { required property string display } }
    Repeater { id: contadorCasa; model: descargas; Item { required property string display } }
    readonly property bool hayRecientes: contador.count > 0
    property var relleno: []          // índices de la carpeta personal que se muestran
    function recalcular() {
        const vistos = [], r = [], cupo = 5 - Math.min(5, contador.count)
        for (let i = 0; i < Math.min(5, contador.count); i++) if (contador.itemAt(i)) vistos.push(contador.itemAt(i).display)
        for (let i = 0; i < contadorCasa.count && r.length < cupo; i++) {
            const it = contadorCasa.itemAt(i)
            if (it && vistos.indexOf(it.display) === -1) r.push(i)
        }
        relleno = r
    }
    Timer { id: recalc; interval: 300; onTriggered: root.recalcular() }
    Connections { target: contador; function onCountChanged() { recalc.restart() } }
    Connections { target: contadorCasa; function onCountChanged() { recalc.restart() } }

    Folder.FolderModel {
        id: modelo
        url: root.carpeta
        sortMode: -1           // sin reordenar: recentlyused:/ ya viene por uso más reciente
        sortDirsFirst: false
        parseDesktopFiles: true
        previews: true
        usedByContainment: false
    }

    fullRepresentation: Item {
        id: e
        Layout.preferredWidth: 5 * 86 + 52 + 16
        Layout.preferredHeight: 104
        readonly property int celda: 86
        readonly property int caben: Math.min(5, Math.max(0, Math.floor((width - 68) / celda)))   // 5 como máximo

        FondoCristal { anchors.fill: parent; radio: 26; suavidadBorde: 1.0 }   // cristal borroso detrás de la fila
        Row {
            anchors.left: parent.left; anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            Repeater {   // recientes
                id: celdas
                model: modelo
                Celda { fuente: modelo; mostrar: index < Math.min(5, e.caben) }
            }
            Repeater {   // relleno con la carpeta personal
                model: descargas
                Celda { fuente: descargas; mostrar: root.relleno.indexOf(index) !== -1 && index >= 0 }
            }
            Item {   // «•••»: la carpeta completa
                width: 52; height: 100
                Rectangle {
                    anchors { top: parent.top; topMargin: 14; horizontalCenter: parent.horizontalCenter }
                    width: 38; height: 38; radius: 19
                    color: mas.containsMouse ? Qt.rgba(1, 0.56, 0.78, 0.9) : Qt.rgba(0.35, 0.1, 0.3, 0.45)
                    border.width: 1.2; border.color: Qt.rgba(1, 1, 1, mas.containsMouse ? 0.85 : 0.45)
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Text { anchors.centerIn: parent; text: "•••"; color: "white"; font { pixelSize: 12; weight: Font.Black; letterSpacing: 1 } }
                    MouseArea { id: mas; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: Qt.openUrlExternally(root.carpeta) }
                }
            }
        }
        Text {   // escritorio vacío
            visible: contador.count === 0 && contadorCasa.count === 0
            anchors.verticalCenter: parent.verticalCenter
            x: 60
            text: "🌸 Aún no hay archivos recientes"
            color: "#fff4fa"; style: Text.Raised; styleColor: "#6b2a5e"
            font { family: "Nunito"; pixelSize: 13; weight: Font.Bold }
        }
    }

    component Celda: Item {
        id: celda
        required property int index
        required property var model
        property var fuente
        property bool mostrar
                    visible: mostrar
                    width: visible ? 86 : 0; height: 100
                    Rectangle {   // burbuja de cristal al pasar el ratón
                        anchors.fill: parent; anchors.margins: 3
                        radius: 18
                        color: Qt.rgba(1, 0.75, 0.88, zona.containsMouse ? 0.28 : 0)
                        border.width: zona.containsMouse ? 1.2 : 0; border.color: Qt.rgba(1, 1, 1, 0.55)
                        Behavior on color { ColorAnimation { duration: 160 } }
                    }
                    Kirigami.Icon {
                        id: icono
                        anchors { top: parent.top; topMargin: 8; horizontalCenter: parent.horizontalCenter }
                        width: 48; height: 48
                        source: model.decoration
                        scale: zona.containsMouse ? 1.1 : 1
                        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
                    }
                    Text {
                        id: nombre
                        anchors { top: icono.bottom; topMargin: 6; horizontalCenter: parent.horizontalCenter }
                        width: 86 - 12
                        horizontalAlignment: Text.AlignHCenter
                        text: model.display
                        color: "#fff4fa"
                        font { family: "Nunito"; pixelSize: 11; weight: Font.Bold }
                        elide: Text.ElideRight   // una sola línea
                        style: Text.Outline; styleColor: Qt.rgba(0.35, 0.1, 0.3, 0.55)   // contorno discreto
                        // halo ciruela suave en vez de pastilla: se lee sobre el cristal
                        layer.enabled: true
                        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "#5a1a4c"; shadowOpacity: 0.95; shadowBlur: 0.5; shadowVerticalOffset: 1 }
                    }
                    MouseArea {
                        id: zona
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: celda.fuente.run(celda.index)
                    }
                }
}

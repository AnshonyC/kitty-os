import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_tamano: tamano.value
    property alias cfg_ancho: ancho.value
    property string cfg_fuente
    property int cfg_grosor
    property int cfg_alineacion

    readonly property var grosores: [[400, "Normal"], [500, "Medio"], [600, "Seminegrita"], [700, "Negrita"], [800, "Extranegrita"], [900, "Negra"]]

    Kirigami.FormLayout {
        QQC2.ComboBox {
            Kirigami.FormData.label: "Tipografía:"
            model: Qt.fontFamilies()
            Component.onCompleted: currentIndex = Math.max(0, model.indexOf(cfg_fuente))
            onActivated: cfg_fuente = currentText
        }
        QQC2.SpinBox { id: tamano; Kirigami.FormData.label: "Tamaño (px):"; from: 12; to: 72 }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Grosor:"
            model: grosores.map(g => g[1])
            Component.onCompleted: currentIndex = Math.max(0, grosores.findIndex(g => g[0] === cfg_grosor))
            onActivated: cfg_grosor = grosores[currentIndex][0]
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Alineación:"
            model: ["Izquierda", "Centro", "Derecha"]
            Component.onCompleted: currentIndex = cfg_alineacion
            onActivated: cfg_alineacion = currentIndex
        }
        QQC2.SpinBox { id: ancho; Kirigami.FormData.label: "Ancho máximo (px):"; from: 300; to: 1800; stepSize: 20 }
        QQC2.Label {
            text: "La posición se cambia arrastrando el widget en el escritorio (clic largo o modo edición)."
            wrapMode: Text.WordWrap; Layout.maximumWidth: Kirigami.Units.gridUnit * 20; opacity: 0.7
        }
    }
}

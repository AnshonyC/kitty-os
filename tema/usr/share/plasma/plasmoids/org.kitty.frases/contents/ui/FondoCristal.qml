import QtQuick
import QtQuick.Effects

// Cristal real para widgets del escritorio: copia en vivo el trozo del fondo de pantalla (el
// WallpaperItem de la contención, también si es vídeo) que queda detrás de este elemento, lo
// desenfoca y lo recorta con esquinas redondeadas y borde difuminado. KWin no puede desenfocar
// aquí: los widgets y el fondo están en la misma ventana. Se reutiliza en todos los widgets Kitty.
Item {
    id: c
    property real radio: 24          // esquinas (width/2 = círculo)
    property real desenfoque: 1.0    // 0..1
    property real suavidadBorde: 0.5 // 0..1: cuánto se difumina el borde
    property Item fondo: null

    function buscar(it) {
        if (!it) return null
        if (String(it).indexOf("WallpaperItem") === 0 || String(it).indexOf("WallpaperItem_QML") !== -1) return it
        for (let i = 0; i < it.children.length; i++) {
            const r = buscar(it.children[i])
            if (r) return r
        }
        return null
    }
    function enlazar() {
        if (!fondo && c.Window.window) fondo = buscar(c.Window.window.contentItem)
        if (fondo) zona = fondo.mapFromItem(c, 0, 0, c.width, c.height)
    }
    property rect zona: Qt.rect(0, 0, 1, 1)
    Timer { interval: 1500; running: true; repeat: true; triggeredOnStart: true; onTriggered: c.enlazar() }
    // también al moverse (p. ej. la frase cambia de alto y se recoloca): si no, desenfoca el trozo viejo
    onWidthChanged: enlazar(); onHeightChanged: enlazar(); onXChanged: enlazar(); onYChanged: enlazar()

    ShaderEffectSource {
        id: copia
        anchors.fill: parent
        sourceItem: c.fondo
        sourceRect: c.zona
        live: true; hideSource: false
        // va desenfocado: basta 1/4 de resolución (mucho menos GPU/CPU, se ve igual)
        textureSize: Qt.size(Math.max(8, c.width / 4), Math.max(8, c.height / 4))
        visible: false
    }
    Item {   // máscara: rectángulo redondeado con el borde difuminado
        id: mascara
        anchors.fill: parent
        visible: false
        layer.enabled: true
        Rectangle {
            anchors.fill: parent
            anchors.margins: 14 * c.suavidadBorde
            radius: Math.max(0, c.radio - anchors.margins)
            color: "black"
            layer.enabled: true
            layer.effect: MultiEffect { blurEnabled: true; blur: c.suavidadBorde; blurMax: 32 }
        }
    }
    MultiEffect {
        anchors.fill: parent
        visible: c.fondo !== null
        source: copia
        blurEnabled: true; blur: c.desenfoque; blurMax: 12
        saturation: 0.15
        maskEnabled: true; maskSource: mascara
        maskThresholdMin: 0.0; maskSpreadAtMin: 1.0
    }
}

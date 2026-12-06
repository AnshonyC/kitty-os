import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import QtQuick.Shapes

// Una app del dock: icono con ampliación, rebote e indicador.
Item {
    id: tarea
    required property int index
    required property var model
    required property Item d
    required property var lista
    signal menuPedido(Item quien)
    signal selectorPedido(Item quien)

    readonly property real aumento: d.aumentos[index] ?? 1
    property real salto: 0

    x: d.lado + index * d.hueco + (d.desplazamientos[index] ?? 0)
    width: d.hueco
    height: d.height
    z: aumento   // la más grande queda encima

    // Dónde está el icono (en reposo, coordenadas de pantalla): KWin lo usa para que la
    // lámpara mágica aspire la ventana hacia él al minimizar.
    function publicarGeometria() {
        if (tarea.model.IsLauncher) return
        const p = tarea.d.mapToGlobal(tarea.d.lado + tarea.index * tarea.d.hueco, tarea.d.height - tarea.d.icono - 5)
        const r = Qt.rect(p.x, p.y, tarea.d.hueco, tarea.d.icono)
        tarea.lista.requestPublishDelegateGeometry(tarea.lista.makeModelIndex(tarea.index), r, tarea)
        for (let c = 0; c < tarea.ventanas; c++)   // cada ventana de un grupo
            tarea.lista.requestPublishDelegateGeometry(tarea.lista.makeModelIndex(tarea.index, c), r, tarea)
    }
    readonly property bool esVentana: !model.IsLauncher
    readonly property int ventanas: model.ChildCount || 0
    onVentanasChanged: publicacion.restart()
    onEsVentanaChanged: { publicacion.restart(); if (esVentana) esperando = false }
    onIndexChanged: publicacion.restart()
    Component.onCompleted: publicacion.restart()
    Connections {
        target: tarea.d
        function onWidthChanged() { publicacion.restart() }
    }
    Timer { id: publicacion; interval: 300; onTriggered: tarea.publicarGeometria() }

    Accessible.role: Accessible.Button
    Accessible.name: model.AppName || model.display || ""

    // Brillo rosa muy sutil detrás del icono: sigue al ratón (crece con la ampliación)
    // y queda tenue en la app activa. Sustituye a cualquier fondo sólido del dock.
    readonly property real brillo: Math.min(1, (aumento - 1) / (d.maxAumento - 1)) * 0.75
                                   + (model.IsActive ? 0.30 : 0)
    Shape {
        id: halo
        // siempre dentro del panel (si se sale, el panel lo corta en recto): apoyado abajo y
        // nunca más alto que el dock; el degradado llega a 0 antes del borde
        readonly property real lado: Math.min(tarea.d.icono * tarea.aumento * 1.45, tarea.d.height - 2)
        width: lado; height: lado
        anchors.horizontalCenter: parent.horizontalCenter
        y: tarea.d.height - lado - Math.min(tarea.salto, tarea.d.height - lado)
        opacity: Math.min(1, tarea.brillo)
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: halo.lado / 2; centerY: halo.lado / 2
                focalX: centerX; focalY: centerY
                centerRadius: halo.lado / 2; focalRadius: 0
                GradientStop { position: 0.0; color: Qt.rgba(1, 0.62, 0.82, 0.55) }
                GradientStop { position: 0.45; color: Qt.rgba(1, 0.70, 0.86, 0.22) }
                GradientStop { position: 0.92; color: Qt.rgba(1, 0.75, 0.88, 0) }
            }
            PathAngleArc { centerX: halo.lado / 2; centerY: halo.lado / 2; radiusX: halo.lado / 2; radiusY: halo.lado / 2; startAngle: 0; sweepAngle: 360 }
        }
    }

    Kirigami.Icon {
        source: tarea.model.decoration
        // se dibuja al tamaño máximo (nítido) y se reduce en reposo
        width: tarea.d.icono * tarea.d.maxAumento
        height: width
        smooth: true
        roundToIconSize: false   // usar todo el tamaño, sin redondear a 48/64
        anchors.horizontalCenter: parent.horizontalCenter
        y: tarea.d.height - height - 5 - tarea.salto
        transformOrigin: Item.Bottom
        scale: tarea.aumento / tarea.d.maxAumento * (zona.pressed ? 0.88 : 1)
    }

    Rectangle { // indicador: punto = abierta, píldora degradada = activa
        visible: !tarea.model.IsLauncher
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 1
        height: 4; radius: 2
        width: tarea.model.IsActive ? 18 : 5
        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        color: tarea.model.IsDemandingAttention ? "#ff5fa8" : "#ffd6ea"
        gradient: tarea.model.IsActive ? activa : null
        Gradient {
            id: activa
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#ff8fc6" }
            GradientStop { position: 1; color: "#d9a6ff" }
        }
    }

    SequentialAnimation { // rebote al pulsar
        id: rebote
        alwaysRunToEnd: true
        NumberAnimation { target: tarea; property: "salto"; to: tarea.d.interior * 0.45; duration: 170; easing.type: Easing.OutQuad }
        NumberAnimation { target: tarea; property: "salto"; to: 0; duration: 520; easing.type: Easing.OutBounce }
    }
    // Esperando a que una app recién lanzada abra su ventana (como en macOS): rebota sin
    // parar hasta que aparece la ventana o pasan 15 s. Al parar, termina el salto en curso.
    property bool esperando: false
    Timer { id: limiteEspera; interval: 15000; onTriggered: tarea.esperando = false }
    SequentialAnimation { // rebote continuo mientras la app arranca
        running: tarea.model.IsStartup === true || tarea.esperando
        loops: Animation.Infinite
        alwaysRunToEnd: true
        NumberAnimation { target: tarea; property: "salto"; to: tarea.d.interior * 0.45; duration: 280; easing.type: Easing.OutQuad }
        NumberAnimation { target: tarea; property: "salto"; to: 0; duration: 420; easing.type: Easing.OutBounce }
    }

    PlasmaCore.ToolTipArea {
        // solo la altura del icono (abajo): la franja transparente de arriba no es parte de la app
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        height: tarea.d.icono * tarea.aumento + 10
        mainText: tarea.model.AppName || tarea.model.display || ""
        MouseArea {
            id: zona
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onClicked: (m) => {
                const i = tarea.lista.makeModelIndex(tarea.index)
                if (m.button === Qt.RightButton) { tarea.menuPedido(tarea); return }
                if (m.button === Qt.MiddleButton) { tarea.lista.requestNewInstance(i); rebote.restart(); return }
                if (tarea.ventanas > 1) { tarea.selectorPedido(tarea); return }   // varias ventanas: elegir
                if (!tarea.model.IsLauncher && tarea.model.IsActive) { tarea.lista.requestToggleMinimized(i); return }
                tarea.lista.requestActivate(i)   // abre la app fijada o trae su ventana
                // Solo rebota al LANZAR una app; al traer/restaurar una ventana no, para no
                // competir con la lámpara mágica que sale de este mismo icono.
                if (tarea.model.IsLauncher) { tarea.esperando = true; limiteEspera.restart() }
            }
        }
    }
}

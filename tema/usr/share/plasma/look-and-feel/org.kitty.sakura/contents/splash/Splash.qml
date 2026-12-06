// Kitty Sakura — pantalla de carga al iniciar sesión (KSplash QML): flor animada + f, fondo negro.
import QtQuick

Rectangle {
    id: root
    color: "black"
    property int stage            // KSplash lo va subiendo de 1 a 6 mientras carga el escritorio
    property int cuadro: 0
    readonly property int total: 90

    Item {
        id: centro
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -40
        width: 380; height: 380

        Image {
            id: flor
            anchors.centerIn: parent
            source: "images/flor-" + ("00" + root.cuadro).slice(-3) + ".png"
            asynchronous: false; cache: true; smooth: true
            // respiración y balanceo suaves (la f queda recta)
            SequentialAnimation on scale { loops: Animation.Infinite
                NumberAnimation { from: 0.96; to: 1.04; duration: 1500; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.04; to: 0.96; duration: 1500; easing.type: Easing.InOutSine } }
            SequentialAnimation on rotation { loops: Animation.Infinite
                NumberAnimation { from: -3.5; to: 3.5; duration: 2500; easing.type: Easing.InOutSine }
                NumberAnimation { from: 3.5; to: -3.5; duration: 2500; easing.type: Easing.InOutSine } }
        }
        Image { anchors.centerIn: parent; anchors.verticalCenterOffset: -2; source: "images/f.png"; smooth: true }
    }

    Timer { interval: 66; running: true; repeat: true; onTriggered: root.cuadro = (root.cuadro + 1) % root.total }

    // barra de progreso rosa (avanza con las etapas, suave)
    Rectangle {
        id: carril
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: centro.bottom; anchors.topMargin: 40
        width: 280; height: 8; radius: 4
        color: Qt.rgba(1, 1, 1, 0.27)
        Rectangle {
            height: parent.height; radius: 4
            width: Math.max(8, parent.width * Math.min(root.stage, 6) / 6)
            Behavior on width { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
            gradient: Gradient { orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#ff96c8" } GradientStop { position: 1; color: "#ffc6f0" } }
        }
    }
    OpacityAnimator { target: root; from: 0; to: 1; duration: 400; running: true }
}

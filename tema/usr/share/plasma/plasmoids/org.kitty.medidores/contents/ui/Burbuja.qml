import QtQuick
import QtQuick.Shapes
import QtQuick.Effects

// Medidor kawaii: burbuja de cristal (relleno blanco tenue + borde claro + brillo arriba),
// anillo rosa degradado con el porcentaje, icono-emoji, valor grande y dato real debajo.
Item {
    id: a
    property real valor: 0          // 0..100
    property string etiqueta: ""
    property string emoji: ""
    property string detalle: ""
    readonly property real r: width / 2 - 8
    Behavior on valor { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
    readonly property color tono: valor > 85 ? "#ff4f8f" : (valor > 60 ? "#ff7fb8" : "#ffa3cf")

    FondoCristal { anchors.fill: parent; anchors.margins: 2; radio: width / 2; suavidadBorde: 0.25 }   // desenfoque real detrás
    Rectangle {   // burbuja de cristal
        anchors.fill: parent; anchors.margins: 2
        radius: width / 2
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.24) }
            GradientStop { position: 1; color: Qt.rgba(1, 0.70, 0.86, 0.14) }
        }
        border.width: 1.5; border.color: Qt.rgba(1, 1, 1, 0.55)
        Rectangle {   // brillo de arriba
            width: parent.width * 0.55; height: parent.height * 0.18
            radius: height / 2
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.08
            color: Qt.rgba(1, 1, 1, 0.22)
        }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {   // pista
            strokeColor: Qt.rgba(0.35, 0.1, 0.3, 0.22); strokeWidth: 7
            fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: a.width / 2; centerY: a.height / 2; radiusX: a.r; radiusY: a.r; startAngle: 0; sweepAngle: 360 }
        }
        ShapePath {   // valor
            strokeWidth: 7; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            strokeColor: a.tono
            PathAngleArc {
                centerX: a.width / 2; centerY: a.height / 2; radiusX: a.r; radiusY: a.r
                startAngle: -90; sweepAngle: Math.max(0.5, Math.min(100, a.valor)) * 3.6
            }
        }
    }
    Item {
        anchors.fill: parent
        Column {
            id: textos
            anchors.centerIn: parent
            spacing: -1
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: a.emoji + " " + a.etiqueta
                   color: "#ffe3f1"; font { family: "Nunito"; pixelSize: a.width * 0.11; weight: Font.ExtraBold } }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(a.valor) + "%"
                   color: "white"; font { family: "Nunito"; pixelSize: a.width * 0.25; weight: Font.Black; features: { "tnum": 1 } } }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: a.detalle
                   width: a.r * 1.5; horizontalAlignment: Text.AlignHCenter
                   fontSizeMode: Text.HorizontalFit; minimumPixelSize: 7
                   color: "#fff0f7"; font { family: "Nunito"; pixelSize: a.width * 0.095; weight: Font.Bold; features: { "tnum": 1 } } }
            visible: false
        }
        MultiEffect {
            source: textos; anchors.fill: textos
            shadowEnabled: true; shadowColor: "#5a1a4c"; shadowOpacity: 0.95; shadowBlur: 0.45; shadowVerticalOffset: 1
        }
    }
}

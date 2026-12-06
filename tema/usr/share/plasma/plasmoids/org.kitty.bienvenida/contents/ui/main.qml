import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

// Recorrido de bienvenida de Kitty OS. Se abre en ventana con «plasmawindowed org.kitty.bienvenida»
// (autoarranque al iniciar sesión hasta que se marca «No volver a mostrar»; también en el menú).
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    P5Support.DataSource { id: sh; engine: "executable"; onNewData: (f) => disconnectSource(f) }
    function ejecutar(c) { sh.connectSource(c + " # " + Date.now()) }

    readonly property var pasos: [
        { t: "¡Bienvenida a Kitty! 🌸", i: "paso1.jpg",
          d: "Tu escritorio rosa de cristal: arriba la barra con la flor de inicio, la fecha y la bandeja; en el escritorio el reloj, los medidores del sistema, tus archivos recientes, las actualizaciones y una frase nueva cada día. Abajo, el dock con tus apps.",
          b: "", c: "" },
        { t: "Mueve, quita o añade widgets", i: "paso1.jpg",
          d: "En Ajustes → «Escritorio de Kitty» enciendes o apagas cada widget y entras a moverlos. Clic derecho sobre la frase → «Configurar» para su tipografía, tamaño y grosor.",
          b: "Abrir «Escritorio de Kitty»", c: "plasmawindowed org.kitty.ajustes" },
        { t: "El dock y el menú", i: "paso4.jpg",
          d: "La flor de arriba a la izquierda abre todas tus aplicaciones. En el dock: clic para abrir, clic derecho para fijar o quitar apps. El dock se esconde cuando hay ventanas y vuelve al llevar el ratón abajo.",
          b: "Abrir el menú", c: "qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.activateLauncherMenu" },
        { t: "Ventanas de cristal", i: "paso2.jpg",
          d: "Las ventanas son de cristal rosa con letras blancas y carpetas rosas. Se cambia en Ajustes → Colores y temas (esquema «Kitty Cristal», estilo Kvantum «KittyCristal», iconos «Papirus Kitty»).",
          b: "Abrir Colores y temas", c: "systemsettings kcm_colors" },
        { t: "Fondos animados", i: "paso6.jpg",
          d: "Tienes varios fondos animados: el río con cerezos, el invernadero-café, el muelle con noria y uno navideño al estilo Van Gogh. Clic derecho en el escritorio → «Configurar escritorio y fondo» para elegir otro.",
          b: "Cambiar el fondo", c: "qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'desktops()[0].showConfigurationInterface()'" },
        { t: "Bloqueo y PIN", i: "paso3.jpg",
          d: "El inicio de sesión y el bloqueo también están animados. Puedes crear un PIN de 4 números para entrar más rápido (tu contraseña sigue funcionando). Está en Ajustes → «PIN de acceso».",
          b: "Crear mi PIN", c: "cambiar-pin" },
        { t: "Mantén todo al día", i: "paso5.jpg",
          d: "La tarjeta de actualizaciones del escritorio te avisa. «Actualizar ahora» abre una terminal con todo preparado: sistema, aplicaciones y firmware; solo pulsa Enter.",
          b: "Actualizar ahora", c: "konsole --hide-menubar -e kitty-actualizar" }
    ]
    property int paso: 0

    fullRepresentation: Item {
        Layout.preferredWidth: 920
        Layout.preferredHeight: 760
        Layout.minimumWidth: 720
        Layout.minimumHeight: 600

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: "#5c2452" }
                GradientStop { position: 1; color: "#8a3d78" }
            }
        }
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 24
            spacing: 14
            Text {
                text: root.pasos[root.paso].t
                color: "white"; font { family: "Nunito"; pixelSize: 28; weight: Font.Black }
                Layout.fillWidth: true; wrapMode: Text.WordWrap
            }
            Rectangle {   // captura en marco de cristal
                Layout.fillWidth: true; Layout.fillHeight: true
                radius: 22; color: Qt.rgba(1, 1, 1, 0.10)
                border.width: 1.5; border.color: Qt.rgba(1, 1, 1, 0.4)
                clip: true
                Image {
                    anchors.fill: parent; anchors.margins: 10
                    source: Qt.resolvedUrl("../images/" + root.pasos[root.paso].i)
                    fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true
                }
            }
            Text {
                text: root.pasos[root.paso].d
                color: "#fff4fa"; font { family: "Nunito"; pixelSize: 16; weight: Font.DemiBold }
                Layout.fillWidth: true; wrapMode: Text.WordWrap; lineHeight: 1.15
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                QQC2.Button {
                    visible: root.pasos[root.paso].b !== ""
                    text: "✨ " + root.pasos[root.paso].b
                    onClicked: root.ejecutar(root.pasos[root.paso].c)
                }
                Item { Layout.fillWidth: true }
                QQC2.CheckBox {
                    id: noMostrar
                    text: "No volver a mostrar"
                    onToggled: root.ejecutar(checked ? "sh -c 'mkdir -p ~/.config && touch ~/.config/kitty-bienvenida-vista'"
                                                     : "rm -f ~/.config/kitty-bienvenida-vista")
                }
                Repeater {   // puntitos de progreso
                    model: root.pasos.length
                    Rectangle { width: 9; height: 9; radius: 4.5; color: index === root.paso ? "#ff8cc6" : Qt.rgba(1, 1, 1, 0.35) }
                }
                QQC2.Button { text: "Anterior"; enabled: root.paso > 0; onClicked: root.paso-- }
                QQC2.Button {
                    text: root.paso < root.pasos.length - 1 ? "Siguiente" : "¡Listo!"
                    highlighted: true
                    onClicked: root.paso < root.pasos.length - 1 ? root.paso++ : Qt.quit()
                }
            }
        }
    }
}

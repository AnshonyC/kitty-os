import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.pipewire as PipeWire
import org.kde.plasma.components as PlasmaComponents
import org.kde.taskmanager as TaskManager

// Miniatura en vivo de una ventana (KWin la transmite por PipeWire) con su título.
Item {
    id: mini
    required property int index
    required property var model
    required property bool activa   // solo transmitir mientras el selector está abierto
    signal elegida()
    signal cerrar()

    width: 240
    height: 172

    Accessible.role: Accessible.Button
    Accessible.name: mini.model.display || ""

    TaskManager.ScreencastingRequest {
        id: pedido
        // Sin uuid no hay transmisión: así no quedan flujos de PipeWire (memoria de la GPU)
        // abiertos con el selector cerrado.
        uuid: mini.activa && mini.model.WinIdList && mini.model.WinIdList.length ? mini.model.WinIdList[0] : ""
    }

    Rectangle { // marco de cristal: se aclara al pasar el ratón
        id: marco
        anchors { left: parent.left; right: parent.right; top: parent.top }
        height: 140
        radius: 12
        color: Qt.rgba(1, 1, 1, zona.containsMouse ? 0.16 : 0.06)
        Behavior on color { ColorAnimation { duration: 150 } }

        PipeWire.PipeWireSourceItem {
            anchors.fill: parent
            anchors.margins: 6
            nodeId: pedido.nodeId
            visible: pedido.nodeId > 0
        }
        Kirigami.Icon { // mientras llega la imagen (o si no hay transmisión)
            anchors.centerIn: parent
            width: 56; height: 56
            source: mini.model.decoration
            visible: pedido.nodeId === 0
        }
    }

    PlasmaComponents.Label {
        anchors { left: parent.left; right: parent.right; top: marco.bottom; topMargin: 6 }
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideMiddle
        text: mini.model.display || ""
        opacity: zona.containsMouse ? 1 : 0.8
    }

    MouseArea {
        id: zona
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: (m) => m.button === Qt.MiddleButton ? mini.cerrar() : mini.elegida()
    }
}

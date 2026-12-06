import QtQuick
import QtQml.Models
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

// Ventana emergente sobre el icono de una app con varias ventanas: miniaturas para elegir.
// Clic = traer esa ventana; clic central = cerrarla.
PlasmaCore.Dialog {
    id: selector
    required property var tareas
    property int grupo: -1

    location: Plasmoid.location
    hideOnWindowDeactivate: true
    flags: Qt.WindowStaysOnTopHint

    // Se elige el grupo y se muestra cuando la lista de ventanas ya cargó: mostrar un
    // diálogo vacío hace que Plasma lo rechace ("trying to show an empty dialog").
    property bool pendiente: false
    onVisibleChanged: if (!visible && !pendiente) grupo = -1
    readonly property int cuenta: ventanas.count
    function abrir(item, indice) {
        grupo = indice
        visualParent = item
        pendiente = true
        Qt.callLater(mostrar)
    }
    function mostrar() {
        console.log("runikka-selector grupo=" + grupo + " ventanas=" + ventanas.count)
        if (pendiente && ventanas.count > 0) { pendiente = false; visible = true }
    }

    // Tamaño explícito: una Row calcula su ancho un instante después, y un diálogo de
    // tamaño 0 se queda en un punto ("trying to show an empty dialog").
    mainItem: Item {
        width: Math.max(1, selector.cuenta * 250 - 10)
        height: 172
    Row {
        spacing: 10
        Repeater {
            model: DelegateModel {
                id: ventanas
                model: selector.tareas
                onCountChanged: if (selector.pendiente) selector.mostrar()
                rootIndex: selector.tareas.makeModelIndex(selector.grupo)
                delegate: Miniatura {
                    activa: selector.visible
                    onElegida: {
                        selector.tareas.requestActivate(selector.tareas.makeModelIndex(selector.grupo, index))
                        selector.visible = false
                    }
                    onCerrar: selector.tareas.requestClose(selector.tareas.makeModelIndex(selector.grupo, index))
                }
            }
        }
    }
    }
}

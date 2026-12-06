import QtQuick
import QtQml
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.taskmanager as TaskManager

// Dock Kitty (portado del dock de runikka): apps fijadas + abiertas, agrupadas por aplicación.
// Sin contenedor: solo los iconos. Ampliación tipo macOS: el icono bajo el ratón crece
// hacia arriba (franja transparente del estilo "south-") y los vecinos se apartan.
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation

    property bool listo: false
    TaskManager.VirtualDesktopInfo { id: escritorio }
    TaskManager.TasksModel {
        id: tareas
        groupMode: TaskManager.TasksModel.GroupApplications
        sortMode: TaskManager.TasksModel.SortManual
        launchInPlace: true
        separateLaunchers: false
        hideActivatedLaunchers: true
        // cada escritorio es su propio espacio: solo sus ventanas (+ apps fijadas)
        filterByVirtualDesktop: true
        virtualDesktop: escritorio.currentDesktop
        filterByScreen: true   // cada pantalla tiene su dock con sus ventanas
        screenGeometry: Plasmoid.containment.screenGeometry
        filterByActivity: false
        // no guardar la lista vacía inicial encima de la configuración
        onLauncherListChanged: if (root.listo) Plasmoid.configuration.launchers = launcherList
    }
    Component.onCompleted: { tareas.launcherList = Plasmoid.configuration.launchers; listo = true; repartir.restart() }

    // Selector de ventanas (apps con varias ventanas). Mientras está abierto, el panel no se oculta.
    Selector { id: selector; tareas: tareas }
    // Al minimizar cualquier ventana, el dock aparece un momento para que se vea cómo la
    // lámpara mágica la mete en su icono, y luego vuelve a ocultarse solo. (El estado
    // "necesita atención" no muestra un panel oculto en Plasma 6.8: se cambia el modo
    // del panel a "las ventanas pasan por debajo" y de vuelta a "ocultar automáticamente".)
    P5Support.DataSource {
        id: sh
        engine: "executable"
        onNewData: (fuente) => disconnectSource(fuente)
    }
    function guion(js) {
        sh.connectSource("qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \"" + js + "\"")
    }
    function modoPanel(modo) { guion("panelById(" + Plasmoid.containment.id + ").hiding='" + modo + "';") }
    // Pantalla sin ventanas visibles → todos sus paneles fijos; con ventanas → se ocultan solos
    // (antes lo hacía el script de KWin runikka-ventanas, para todas las pantallas a la vez).
    // Kitty: solo el dock se oculta cuando hay ventanas; la barra superior queda siempre fija.
    function modoPantalla(modo) { modoPanel(modo) }
    Timer { id: repartir; interval: 1500; onTriggered: aplicarPantalla.restart() }
    Connections { target: Qt.application; function onScreensChanged() { repartir.restart() } }
    function modoSegunVentanas() { return visiblesAqui.count > 0 ? "autohide" : "dodgewindows" }
    Timer { id: aplicarPantalla; interval: 400; onTriggered: if (!root.revelando) root.modoPantalla(root.modoSegunVentanas()) }
    // Realce: el icono de la app que se minimiza crece como si el ratón estuviera encima
    property string realceApp: ""
    property real realce: 0
    SequentialAnimation {
        id: animRealce
        NumberAnimation { target: root; property: "realce"; to: 1; duration: 280; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 600 }
        NumberAnimation { target: root; property: "realce"; to: 0; duration: 350; easing.type: Easing.InOutQuad }
    }
    property bool revelando: false
    // Con la pantalla vacía los paneles quedan fijos (modoPantalla):
    // tras revelarse, el dock solo vuelve a ocultarse si quedan ventanas visibles aquí.
    TaskManager.ActivityInfo { id: actividad }
    TaskManager.TasksModel {
        id: visiblesAqui
        filterByVirtualDesktop: true
        filterByActivity: true
        filterMinimized: true
        filterByScreen: true
        screenGeometry: Plasmoid.containment.screenGeometry
        onCountChanged: aplicarPantalla.restart()
        Component.onCompleted: aplicarPantalla.restart()
        virtualDesktop: escritorio.currentDesktop
        activity: actividad.currentActivity
    }
    Timer {
        id: ocultarTras; interval: 1500
        onTriggered: { root.revelando = false; root.modoPantalla(root.modoSegunVentanas()) }
    }
    function revelar(app) {
        realceApp = app || ""
        animRealce.restart()
        if (!revelando) modoPanel("dodgewindows")
        revelando = true
        ocultarTras.restart()
    }
    TaskManager.TasksModel {   // cada ventana por separado (sin agrupar ni lanzadores)
        id: ventanasSueltas
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByVirtualDesktop: false
        filterByScreen: true
        screenGeometry: Plasmoid.containment.screenGeometry
        filterByActivity: false
    }
    Instantiator {
        model: ventanasSueltas
        delegate: QtObject {
            required property var model
            readonly property bool minimizada: model.IsMinimized === true
            onMinimizadaChanged: if (minimizada) root.revelar(model.AppId)
        }
    }

    Plasmoid.status: selector.visible ? PlasmaCore.Types.RequiresAttentionStatus : PlasmaCore.Types.ActiveStatus

    // Menú de clic derecho (nativo de Plasma)
    property int menuIndice: -1
    property var menuUrl
    property bool menuEsVentana: false
    property bool menuFijada: false
    function abrirMenu(t) {
        menuIndice = t.index
        menuUrl = t.model.LauncherUrlWithoutIcon
        menuEsVentana = !t.model.IsLauncher
        menuFijada = t.model.IsLauncher || t.model.HasLauncher
        menu.visualParent = t
        menu.openRelative()
    }
    PlasmaExtras.Menu {
        id: menu
        placement: PlasmaExtras.Menu.TopPosedLeftAlignedPopup
        PlasmaExtras.MenuItem {
            text: qsTr("Nueva ventana"); icon: "window-new"
            onClicked: tareas.requestNewInstance(tareas.makeModelIndex(root.menuIndice))
        }
        PlasmaExtras.MenuItem {
            text: root.menuFijada ? qsTr("Quitar del dock") : qsTr("Fijar en el dock")
            icon: root.menuFijada ? "window-unpin" : "window-pin"
            onClicked: root.menuFijada ? tareas.requestRemoveLauncher(root.menuUrl) : tareas.requestAddLauncher(root.menuUrl)
        }
        PlasmaExtras.MenuItem {
            text: qsTr("Cerrar"); icon: "window-close"
            visible: root.menuEsVentana
            onClicked: tareas.requestClose(tareas.makeModelIndex(root.menuIndice))
        }
    }

    fullRepresentation: Item {
        id: dock
        Layout.fillHeight: true
        Layout.preferredWidth: lado * 2 + repetidor.count * hueco
        Layout.minimumWidth: Layout.preferredWidth

        // Geometría: arriba del panel hay una franja transparente (estilo "south-")
        readonly property real franja: 77                       // franja del SVG (84) - margen real del panel (~7); 50 px de aire para que el rebote no se corte
        readonly property real interior: height - franja        // alto útil dentro de la burbuja
        readonly property real icono: interior - 8              // en reposo: llena la burbuja (~53 px)
        readonly property real maxAumento: 1.7
        readonly property real hueco: icono + 10                // ancho de cada app
        readonly property real lado: icono * (maxAumento - 1) * 0.6  // espacio para que los vecinos se aparten
        readonly property real alcance: hueco * 2.4             // hasta dónde llega la ola

        HoverHandler {
            id: raton
            onPointChanged: if (dock.activo) dock.ratonX = point.position.x
        }
        readonly property bool activo: raton.hovered && raton.point.position.y > franja - 6
        property real hover: activo ? 1 : 0                     // entra/sale la ola suavemente
        Behavior on hover { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        // Icono de la app que se está minimizando (o -1)
        readonly property int realceIndice: {
            if (!root.realceApp) return -1
            for (let i = 0; i < repetidor.count; i++) {
                const it = repetidor.itemAt(i)
                if (it && it.model.AppId === root.realceApp) return i
            }
            return -1
        }
        readonly property real realce: realceIndice >= 0 ? root.realce : 0
        readonly property real intensidad: Math.max(hover, realce)
        // Centro de la ola: el ratón, o el icono que recibe la ventana minimizada
        readonly property real centroOla: hover >= realce ? ratonX : lado + realceIndice * hueco + hueco / 2
        property real ratonX: 0

        // Aumento de cada app según su posición en REPOSO (sin realimentación)
        readonly property var aumentos: {
            const a = []
            for (let j = 0; j < repetidor.count; j++) {
                const centro = lado + j * hueco + hueco / 2
                const cerca = Math.max(0, 1 - Math.abs(centroOla - centro) / alcance)
                a.push(1 + (maxAumento - 1) * intensidad * (1 - Math.cos(Math.PI * cerca)) / 2)
            }
            return a
        }
        // Desplazamiento lateral: cada app se aparta la mitad de lo que crecen las demás
        readonly property var desplazamientos: {
            const d = [], n = aumentos.length
            for (let j = 0; j < n; j++) {
                let s = 0
                for (let k = 0; k < n; k++)
                    if (k !== j) s += (k < j ? 1 : -1) * icono * (aumentos[k] - 1) / 2
                d.push(s)
            }
            return d
        }

        Repeater {
            id: repetidor
            model: tareas
            delegate: Tarea {
                d: dock
                lista: tareas
                onMenuPedido: (quien) => root.abrirMenu(quien)
                onSelectorPedido: (quien) => selector.visible ? (selector.visible = false) : selector.abrir(quien, quien.index)
            }
        }
    }
}

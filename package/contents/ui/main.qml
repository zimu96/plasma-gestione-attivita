/* SPDX-License-Identifier: LGPL-2.0-or-later */
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import "../code/monitor.js" as Monitor

PlasmoidItem {
    id: root

    // La voce si chiama come il programma che si aprirà.
    property string appName: ""
    readonly property string label: appName || (Qt.locale().name.startsWith("it") ? "Gestione attività" : "Task Manager")
    // Widget a cui si aggiunge la voce, oltre al pannello stesso.
    readonly property var taskManagers: ["org.kde.plasma.icontasks", "org.kde.plasma.taskmanager"]
    property var done: []
    // Icona dell'app che si aprirà.
    property string appIcon: "utilities-system-monitor"
    Plasmoid.icon: appIcon

    // Visibile solo in modalità modifica del pannello, per riconoscere il widget.
    // La "configurazione pannello" è userConfiguring del pannello, non editMode.
    Plasmoid.status: Plasmoid.containment?.userConfiguring || Plasmoid.containment?.corona?.editMode
        ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus
    // Serve fullRepresentation: con la sola "compact" Plasma non disegna niente.
    preferredRepresentation: fullRepresentation
    fullRepresentation: MouseArea {
        Layout.minimumWidth: Kirigami.Units.iconSizes.small
        Layout.minimumHeight: Kirigami.Units.iconSizes.small
        Layout.preferredWidth: Kirigami.Units.iconSizes.medium
        Layout.preferredHeight: Kirigami.Units.iconSizes.medium
        hoverEnabled: true
        onClicked: root.openTaskManager()

        Kirigami.Icon {
            anchors.fill: parent
            source: root.appIcon
            active: parent.containsMouse
        }
    }
    toolTipMainText: label

    // L'elenco "Aggiungi oggetti" cerca l'icona per nome nel tema: ci copia il logo.
    function installLogo() {
        const logo = decodeURIComponent(Qt.resolvedUrl("../images/logo.svg").toString().replace("file://", ""));
        const quoted = "'" + logo.replace(/'/g, "'\\''") + "'";
        shell.connectSource("d=\"${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/scalable/apps\"; "
            + "f=\"$d/org.zimu96.gestioneattivita.svg\"; "
            + "cmp -s " + quoted + " \"$f\" || { mkdir -p \"$d\" && cp " + quoted + " \"$f\"; }");
    }

    PlasmaCore.Action {
        id: openAction
        text: root.label
        icon.name: root.appIcon
        onTriggered: root.openTaskManager()
    }

    // Cerca i monitor installati; "launch" dice se poi aprirne uno.
    P5Support.DataSource {
        id: detector
        engine: "executable"
        property bool launch: false
        onNewData: (source, data) => {
            disconnectSource(source);
            root.found(Monitor.parse(data.stdout), launch);
        }
        function run(andLaunch) {
            launch = andLaunch;
            connectSource(Monitor.detectCommand(Plasmoid.configuration.app, Qt.locale().name));
        }
    }

    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: source => disconnectSource(source)
    }

    function found(apps, launch) {
        const id = Monitor.pick(apps, Plasmoid.configuration.app);
        const current = apps.find(app => app.id === id);
        appIcon = current ? current.icon : "utilities-system-monitor";
        appName = current ? current.name : "";
        if (launch) {
            if (id) {
                shell.connectSource("kstart --application " + Monitor.clean(id));
            }
        } else if (apps.length > 1 && !Plasmoid.configuration.app && !Plasmoid.configuration.asked) {
            // Più di uno: apre le impostazioni per far scegliere, una volta sola.
            Plasmoid.configuration.asked = true;
            const configure = Plasmoid.internalAction("configure");
            if (configure) {
                configure.trigger();
            }
        }
    }

    // Scelta cambiata: aggiorna subito l'icona.
    Connections {
        target: Plasmoid.configuration
        function onAppChanged() { detector.run(false) }
    }

    function openTaskManager() {
        detector.run(true);
    }

    Timer {
        interval: 1000
        running: true
        onTriggered: detector.run(false)
    }

    function addTo(applet) {
        if (applet && done.indexOf(applet) < 0) {
            applet.contextualActions.push(openAction);
            done.push(applet);
        }
    }

    function addEverywhere() {
        const panel = Plasmoid.containment;
        if (!panel) {
            return;
        }
        addTo(panel);
        for (const applet of panel.applets) {
            if (taskManagers.indexOf(applet.pluginName) >= 0) {
                addTo(applet);
            }
        }
    }

    Connections {
        target: Plasmoid.containment
        function onAppletAdded() { Qt.callLater(root.addEverywhere) }
    }

    // All'avvio gli altri widget del pannello possono arrivare dopo questo.
    Timer {
        interval: 3000
        running: true
        onTriggered: root.addEverywhere()
    }

    Component.onCompleted: {
        addEverywhere();
        installLogo();
    }
}

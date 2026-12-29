/* SPDX-License-Identifier: LGPL-2.0-or-later */
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    readonly property string label: Qt.locale().name.startsWith("it") ? "Gestione attività" : "Task Manager"
    // Widget a cui si aggiunge la voce, oltre al pannello stesso.
    readonly property var taskManagers: ["org.kde.plasma.icontasks", "org.kde.plasma.taskmanager"]
    property var done: []

    // Nascosto: il pannello lo mostra solo in modalità modifica.
    Plasmoid.status: PlasmaCore.Types.HiddenStatus
    preferredRepresentation: compactRepresentation
    compactRepresentation: Kirigami.Icon {
        source: "utilities-system-monitor"
    }
    toolTipMainText: label

    PlasmaCore.Action {
        id: openAction
        text: root.label
        icon.name: "utilities-system-monitor"
        onTriggered: root.openTaskManager()
    }

    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: source => disconnectSource(source)
    }

    function openTaskManager() {
        // Solo caratteri da nome di file .desktop: il valore finisce in una shell.
        const chosen = Plasmoid.configuration.app.replace(/[^A-Za-z0-9._-]/g, "");
        const apps = (chosen ? chosen + " " : "") + "io.missioncenter.MissionCenter org.kde.plasma-systemmonitor";
        shell.connectSource("for a in " + apps + "; do "
            + "for d in \"$HOME/.local/share\" /usr/local/share /usr/share "
            + "\"$HOME/.local/share/flatpak/exports/share\" /var/lib/flatpak/exports/share; do "
            + "[ -f \"$d/applications/$a.desktop\" ] && exec kstart --application \"$a\"; "
            + "done; done");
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

    Component.onCompleted: addEverywhere()
}

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasma5support as P5Support
import "../code/monitor.js" as Monitor

KCM.SimpleKCM {
    id: page

    property string cfg_app
    property var apps: []
    readonly property bool it: Qt.locale().name.startsWith("it")

    P5Support.DataSource {
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            page.apps = Monitor.parse(data.stdout);
        }
        Component.onCompleted: connectSource(Monitor.detectCommand(page.cfg_app, Qt.locale().name))
    }

    Kirigami.FormLayout {
        QQC2.ButtonGroup { id: choices }

        Repeater {
            model: page.apps
            QQC2.RadioButton {
                required property var modelData
                required property int index
                Kirigami.FormData.label: index === 0 ? (page.it ? "Quale monitor vuoi usare?" : "Which monitor do you want to use?") : ""
                text: modelData.name
                icon.name: modelData.icon
                checked: modelData.id === Monitor.pick(page.apps, page.cfg_app)
                QQC2.ButtonGroup.group: choices
                onToggled: page.cfg_app = modelData.id
            }
        }
    }
}

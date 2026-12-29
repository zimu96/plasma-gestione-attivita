import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_app: app.text
    readonly property bool it: Qt.locale().name.startsWith("it")

    Kirigami.FormLayout {
        QQC2.TextField {
            id: app
            Kirigami.FormData.label: it ? "App da aprire:" : "Application to open:"
            placeholderText: "org.kde.plasma-systemmonitor"
        }
        QQC2.Label {
            text: it ? "Nome del file .desktop senza estensione. Vuoto: Mission Center o Monitor di sistema."
                     : "Desktop file name without extension. Empty: Mission Center or System Monitor."
        }
    }
}

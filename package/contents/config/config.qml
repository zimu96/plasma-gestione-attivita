import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: Qt.locale().name.startsWith("it") ? "Generale" : "General"
        icon: "configure"
        source: "configGeneral.qml"
    }
}

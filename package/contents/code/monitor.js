.pragma library
// SPDX-License-Identifier: LGPL-2.0-or-later

// Monitor di sistema conosciuti (nome del file .desktop), in ordine di preferenza:
// prima quello di KDE, poi gli altri.
var known = [
    "org.kde.plasma-systemmonitor",
    "org.kde.ksysguard",
    "io.missioncenter.MissionCenter",
    "net.nokyan.Resources",
    "org.gnome.SystemMonitor",
    "gnome-system-monitor",
    "mate-system-monitor",
    "xfce4-taskmanager",
    "lxqt-taskmanager",
    "qps",
    "btop",
    "htop"
];

// Solo caratteri da nome di file .desktop: il valore finisce in una shell.
function clean(id) {
    return (id || "").replace(/[^A-Za-z0-9._-]/g, "");
}

// Comando che stampa "id|nome" per ogni app presente tra quelle richieste.
function detectCommand(extra, locale) {
    var ids = known.slice();
    var chosen = clean(extra);
    if (chosen && ids.indexOf(chosen) < 0) {
        ids.push(chosen);
    }
    var lang = clean(locale.split("_")[0]);
    return "for a in " + ids.join(" ") + "; do "
        + "for d in \"${XDG_DATA_HOME:-$HOME/.local/share}\" /usr/local/share /usr/share "
        + "\"$HOME/.local/share/flatpak/exports/share\" /var/lib/flatpak/exports/share; do "
        + "f=\"$d/applications/$a.desktop\"; [ -f \"$f\" ] || continue; "
        + "n=$(sed -n 's/^Name\\[" + lang + "\\]=//p' \"$f\" | head -n1); "
        + "[ -n \"$n\" ] || n=$(sed -n 's/^Name=//p' \"$f\" | head -n1); "
        + "printf '%s|%s\\n' \"$a\" \"$n\"; break; done; done";
}

function parse(output) {
    return output.split("\n").filter(function (line) {
        return line.indexOf("|") > 0;
    }).map(function (line) {
        var i = line.indexOf("|");
        return { id: line.slice(0, i), name: line.slice(i + 1) || line.slice(0, i) };
    });
}

// L'app scelta se c'è ancora, altrimenti la prima installata.
function pick(found, chosen) {
    var match = found.filter(function (app) { return app.id === chosen; });
    return match.length ? match[0].id : (found.length ? found[0].id : "");
}

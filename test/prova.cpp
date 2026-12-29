// Pannello finto, fuori schermo: carica il widget e stampa le voci aggiunte.
#include <Plasma/Applet>
#include <Plasma/Containment>
#include <Plasma/Corona>
#include <PlasmaQuick/AppletQuickItem>
#include <QAction>
#include <QApplication>
#include <QTimer>
#include <KConfigGroup>
#include <QIcon>
#include <cstdio>
#include <unistd.h>

struct FakeCorona : Plasma::Corona {
    QRect screenGeometry(uint) const override { return {0, 0, 1920, 1080}; }
};

static void dump(const char *title, Plasma::Applet *applet)
{
    printf("%s:\n", title);
    for (QAction *a : applet->contextualActions()) {
        printf("  %s [%s]\n", qPrintable(a->text()), qPrintable(a->icon().name()));
    }
    fflush(stdout);
}

int main(int argc, char **argv)
{
    QApplication app(argc, argv);
    QIcon::setThemeName(QStringLiteral("breeze"));
    auto *corona = new FakeCorona;
    fprintf(stderr, "[corona]\n");
    Plasma::Containment *panel = corona->createContainment(QStringLiteral("org.kde.panel"));
    fprintf(stderr, "[pannello %p]\n", static_cast<void *>(panel));
    Plasma::Applet *tasks = panel->createApplet(QStringLiteral("org.kde.plasma.icontasks"));
    Plasma::Applet *widget = panel->createApplet(QStringLiteral("org.zimu96.gestioneattivita"));
    fprintf(stderr, "[widget %p valido=%d]\n", static_cast<void *>(widget), widget && widget->pluginMetaData().isValid());
    if (qEnvironmentVariableIsSet("APP")) {
        widget->config().group(QStringLiteral("General")).writeEntry("app", qEnvironmentVariable("APP"));
    }
    PlasmaQuick::AppletQuickItem::itemForApplet(widget);
    QTimer::singleShot(5000, [&] {
        dump("pannello", panel);
        if (tasks) {
            dump("barra applicazioni", tasks);
        }
        printf("stato normale: %d\n", int(widget->status()));
        corona->setEditMode(true);
        QApplication::processEvents();
        printf("stato in modifica: %d\n", int(widget->status()));
        printf("chiesto quale usare: %s\n", widget->config().group(QStringLiteral("General")).readEntry("asked", false) ? "si" : "no");
        delete widget;
        dump("pannello dopo la rimozione", panel);
        _exit(0);
    });
    return app.exec();
}

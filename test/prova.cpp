// Pannello finto, fuori schermo: carica il widget e stampa le voci aggiunte.
#include <Plasma/Applet>
#include <Plasma/Containment>
#include <Plasma/Corona>
#include <PlasmaQuick/AppletQuickItem>
#include <QAction>
#include <QApplication>
#include <QTimer>
#include <QQuickItem>
#include <QQuickWindow>
#include <QImage>
#include <QSet>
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
    QQuickItem *item = PlasmaQuick::AppletQuickItem::itemForApplet(widget);
    // Disegna davvero il widget, come in un pannello alto 48 px in modifica.
    auto *window = new QQuickWindow;
    window->resize(48, 48);
    window->setColor(Qt::white);
    item->setParentItem(window->contentItem());
    item->setSize({48, 48});
    window->show();
    QTimer::singleShot(3000, [window] {
        const QImage image = window->grabWindow().convertToFormat(QImage::Format_RGB32);
        int painted = 0;
        for (int y = 0; y < image.height(); ++y) {
            for (int x = 0; x < image.width(); ++x) {
                painted += image.pixel(x, y) != qRgb(255, 255, 255);
            }
        }
        printf("pixel disegnati dall'icona: %d\n", painted);
    });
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

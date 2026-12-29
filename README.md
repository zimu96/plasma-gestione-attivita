# Gestione attività nel menu (widget per KDE Plasma 6)

<img src="store/logo.png" width="128" alt="logo">

Tasto destro sulla barra delle applicazioni o sul pannello → **Gestione attività**, come su Windows.
Trova i monitor installati (Monitor di sistema di KDE, Mission Center, Resources, btop, htop e altri):
se ce n'è più di uno, quando aggiungi il widget chiede quale usare. Voce e icona del menu sono quelle del programma scelto. Si può cambiare nelle sue impostazioni.
Solo QML: niente AUR, niente root, niente compilazione.

![Menu](store/anteprima-1-menu.png)
![Scelta del monitor](store/anteprima-2-scelta.png)

## Installazione

Dai sorgenti:

    kpackagetool6 -t Plasma/Applet -i package      # -u per aggiornare

Poi aggiungere il widget **Gestione attività nel menu** al pannello. Si vede solo in modalità
modifica, con l'icona del monitor scelto. Togliendolo sparisce anche la voce.

## Pacchetto per il KDE Store

    ./pacchetto.sh

## Prova senza toccare il pannello vero

    test/prova.sh      # serve cmake, extra-cmake-modules, compilatore C++

## Crediti e licenza

Idea da [plasma-taskbar-taskmanager-shortcut](https://github.com/BloodshedRomance/plasma-taskbar-taskmanager-shortcut),
realizzata qui in modo diverso (widget QML). Licenza LGPL-2.0-or-later.

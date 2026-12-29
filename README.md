# Gestione attività nel menu (widget per KDE Plasma 6)

Tasto destro sulla barra delle applicazioni o sul pannello → **Gestione attività**, come su Windows.
Apre Mission Center se installato, altrimenti Monitor di sistema (oppure l'app scelta nelle impostazioni del widget).
Solo QML: niente AUR, niente root, niente compilazione.

## Installazione

    kpackagetool6 -t Plasma/Applet -i package      # -u per aggiornare

Poi aggiungere il widget **Gestione attività nel menu** al pannello. Resta nascosto
(si vede solo in modalità modifica). Togliendolo sparisce anche la voce.

## Pacchetto per il KDE Store

    ./pacchetto.sh

## Prova senza toccare il pannello vero

    test/prova.sh      # serve cmake, extra-cmake-modules, compilatore C++

## Crediti e licenza

Idea da [plasma-taskbar-taskmanager-shortcut](https://github.com/BloodshedRomance/plasma-taskbar-taskmanager-shortcut),
realizzata qui in modo diverso (widget QML). Licenza LGPL-2.0-or-later.

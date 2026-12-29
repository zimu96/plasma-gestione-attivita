#!/bin/sh
# Prova il widget senza toccare Plasma: tutto in una home temporanea.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
mkdir -p "$tmp/home/.local/share/plasma/plasmoids"
cp -r package "$tmp/home/.local/share/plasma/plasmoids/org.zimu96.gestioneattivita"
cmake -S test -B "$tmp/build" -DCMAKE_PREFIX_PATH=/usr >/dev/null
cmake --build "$tmp/build" >/dev/null
HOME="$tmp/home" XDG_DATA_HOME="$tmp/home/.local/share" XDG_CONFIG_HOME="$tmp/home/.config" \
    QT_QPA_PLATFORM=offscreen timeout 60 "$tmp/build/prova"

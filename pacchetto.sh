#!/bin/sh
# Crea il file .plasmoid da caricare su store.kde.org
set -eu
cd "$(dirname "$0")/package"
v=$(sed -n 's/.*"Version": "\(.*\)".*/\1/p' metadata.json)
rm -f "../gestione-attivita-$v.plasmoid"
bsdtar --format zip -cf "../gestione-attivita-$v.plasmoid" metadata.json contents
echo "gestione-attivita-$v.plasmoid"

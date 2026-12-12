#!/bin/sh
# Refreshes the translation template, compiles translations and builds dist/*.plasmoid
set -e
cd "$(dirname "$0")"
id=com.github.techonerd.treatdrawer
version=$(sed -n 's/.*"Version": "\(.*\)".*/\1/p' metadata.json)
find contents -name '*.qml' -o -name '*.js' | sort | xargs xgettext --from-code=UTF-8 -C -kde -ci18n \
    -ki18n:1 -ki18nc:1c,2 -ki18np:1,2 --package-name=treatdrawer -o translate/template.pot 2>/dev/null
rm -rf contents/locale
for po in translate/*.po; do
    [ -e "$po" ] || continue
    dir=contents/locale/$(basename "$po" .po)/LC_MESSAGES
    mkdir -p "$dir"
    msgfmt -o "$dir/plasma_applet_$id.mo" "$po"
done
mkdir -p dist
rm -f dist/*.plasmoid
zip -qr "dist/treat-drawer-$version.plasmoid" contents metadata.json LICENSE
ls -l dist/*.plasmoid

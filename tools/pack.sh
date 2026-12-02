#!/bin/sh
# Packs every theme folder (one holding .rockbox/themes/<folder>.cfg) into
# <out>/<theme>.zip with its .rockbox at the zip's root, and all of them
# into <out>/all-themes.zip. Refuses a theme without its .cfg or .sbs,
# fonts with no licence beside them, and two themes that ship the same path
# with different contents, since one would overwrite the other.
#
#   sh tools/pack.sh [out]        out defaults to dist
set -eu
cd "$(dirname "$0")/.."
mkdir -p "${1:-dist}"
out=$(cd "${1:-dist}" && pwd)
rm -rf "$out"/*.zip "$out/all"
mkdir "$out/all"

for dir in */; do
    t=${dir%/}
    [ -f "$t/.rockbox/themes/$t.cfg" ] || continue
    [ -f "$t/.rockbox/wps/$t.sbs" ] ||
        { echo "$t: no .rockbox/wps/$t.sbs" >&2; exit 1; }
    if find "$t/.rockbox" -name '*.fnt' | grep -q .; then
        ls "$t/.rockbox/fonts/"LICENSE* >/dev/null 2>&1 ||
            { echo "$t: fonts with no licence in .rockbox/fonts" >&2; exit 1; }
    fi
    (cd "$t" && find .rockbox -type f) | while read -r f; do
        if [ -f "$out/all/$f" ] && ! cmp -s "$t/$f" "$out/all/$f"; then
            echo "$t: $f differs from another theme's copy" >&2
            exit 1
        fi
        mkdir -p "$out/all/$(dirname "$f")"
        cp "$t/$f" "$out/all/$f"
    done
    (cd "$t" && zip -qrX "$out/$t.zip" .rockbox)
    echo "$t.zip"
done

ls "$out"/*.zip >/dev/null 2>&1 || { echo "no themes found" >&2; exit 1; }
(cd "$out/all" && zip -qrX "$out/all-themes.zip" .rockbox)
rm -rf "$out/all"
echo "all-themes.zip"

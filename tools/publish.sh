#!/bin/sh
# Publishes <out>/*.zip as the rolling release "latest", its tag moved to
# the current commit. The zips are replaced in place and any zip no longer
# built is removed, so the release never goes missing between runs. Needs
# gh signed in (GH_TOKEN in the workflow).
#
#   sh tools/publish.sh [out]     out defaults to dist
set -eu
cd "$(dirname "$0")/.."
out=${1:-dist}
tag=latest
sha=$(git rev-parse --short HEAD)

notes=$(cat <<EOF
Themes for PodBox on the iPod Video and iPod Classic.

Each zip holds one theme's \`.rockbox\` folder: unzip it, copy \`.rockbox\` to
the root of the iPod, then choose **Settings > Appearance > Load Theme**.
\`all-themes.zip\` holds every theme at once.

Built from $sha.
EOF
)

git tag -f "$tag"
git push -f origin "refs/tags/$tag"

if gh release view "$tag" >/dev/null 2>&1; then
    gh release upload "$tag" "$out"/*.zip --clobber
    for name in $(gh release view "$tag" --json assets --jq '.assets[].name'); do
        [ -f "$out/$name" ] || gh release delete-asset "$tag" "$name" --yes
    done
    gh release edit "$tag" --title Themes --notes "$notes" --latest
else
    gh release create "$tag" "$out"/*.zip --title Themes --notes "$notes" --latest
fi

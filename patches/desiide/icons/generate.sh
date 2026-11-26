#!/usr/bin/env bash
# Regenerates the Desiide app icons in ../resources/ from desiide-icon.svg (a copy of the desiide repo's
# brand/app-icon-glossy.svg, ADR-023), plus the watermark and activity-bar icon from brand/mark-paper.svg.
# macOS only: Chromium (the repo's playwright-core) renders the SVG, sips resizes, iconutil builds the
# .icns. The outputs are committed, so this only needs re-running when the SVG changes.
set -euo pipefail

cd "$( dirname "${BASH_SOURCE[0]}" )"
OUT=../resources
TMP=$( mktemp -d )
trap 'rm -rf "${TMP}"' EXIT

SRC="${TMP}/desiide-icon.png"
node render.mjs desiide-icon.svg "${SRC}" 1024 # transparent corners (Quick Look rendered on white)

png() { sips -z "$1" "$1" "${SRC}" --out "$2" > /dev/null; }

mkdir -p "${OUT}/darwin" "${OUT}/linux" "${OUT}/server" "${TMP}/code.iconset"
for size in 16 32 128 256 512; do
  png "${size}" "${TMP}/code.iconset/icon_${size}x${size}.png"
  png "$(( size * 2 ))" "${TMP}/code.iconset/icon_${size}x${size}@2x.png"
done
iconutil -c icns "${TMP}/code.iconset" -o "${OUT}/darwin/code.icns"

png 512 "${OUT}/linux/code.png"
cp desiide-icon.svg "${OUT}/linux/code.svg"
png 192 "${OUT}/server/code-192.png"
png 512 "${OUT}/server/code-512.png"
png 32 "${TMP}/favicon.png"
sips -s format ico "${TMP}/favicon.png" --out "${OUT}/server/favicon.ico" > /dev/null

# Editor watermark ("letterpress") and the activity-bar icon: the wordmark's own D (ADR-016), as one
# path taken from brand/mark-paper.svg, centred on a square canvas.
D_PATH=$( sed -n 's/.*<path d="\([^"]*\)".*/\1/p' ../../../../brand/mark-paper.svg )
[[ -n "${D_PATH}" ]] || { echo "no D path in brand/mark-paper.svg" >&2; exit 1; }
D_VIEWBOX="-64 -20 954 913" # the D is 826 x 873
LETTERPRESS=../src/vs/workbench/browser/parts/editor/media
mkdir -p "${LETTERPRESS}"
letterpress() { # <file> <color> <opacity>
  cat > "${LETTERPRESS}/$1" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40" viewBox="${D_VIEWBOX}"><path d="${D_PATH}" fill="$2" fill-opacity="$3"/></svg>
SVG
}
# Quiet on purpose: the empty editor should feel calm, the D a soft emboss rather than a logo.
letterpress letterpress-dark.svg '#ECEDE8' 0.09
letterpress letterpress-light.svg '#131313' 0.07
letterpress letterpress-hcDark.svg '#FFFFFF' 0.6
letterpress letterpress-hcLight.svg '#000000' 0.6

# Activity-bar icon of the desiide-ai container (a mask: only the shape matters).
cat > ../../../../extensions/desiide-ai/media/desiide.svg <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="${D_VIEWBOX}"><path d="${D_PATH}" fill="currentColor"/></svg>
SVG

# Product icon used in the workbench (Welcome tab, About): the app icon cropped to its squircle.
# (Its gradients are inline, so the 16 px rendering keeps the gloss.)
mkdir -p ../src/vs/workbench/browser/media
sed -e 's|viewBox="0 0 1024 1024"|viewBox="100 100 824 824"|' -e 's|width="1024" height="1024"|width="16" height="16"|' \
  desiide-icon.svg > ../src/vs/workbench/browser/media/code-icon.svg

# Marketplace / Open VSX icon for the desiide-ai extension.
png 128 ../../../../extensions/desiide-ai/media/icon.png

echo "icons written to $( cd "${OUT}" && pwd )"

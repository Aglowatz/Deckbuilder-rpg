#!/usr/bin/env bash
# Steam kit, Part C: the upload masters in steam/trailers/ (not in git: about 100 MB each).
#   bash steam/tools/make_trailer_masters.sh
# Copies the finished trailer films without re-encoding (the picture and sound are bit-for-bit the render's) and moves the
# index to the front of the file ("fast start"), which upload sites like. Source: builds/trailers/v2b/ (the trailer generator).
# Dec 30: the masters come from v2b (v2 with the Capital shot and the "Not enough energy" clip replaced and the fastest cuts
# slowed). The older cut: TRAILER_CUT=v2 bash steam/tools/make_trailer_masters.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
cut="${TRAILER_CUT:-v2b}"
src=builds/trailers/$cut
out=steam/trailers
mkdir -p "$out"
copy() { # <source name> <master name>
  [ -f "$src/$1.mp4" ] || { echo "MISSING $src/$1.mp4 (render it: node trailer/scripts/render.mjs --edit=trailer/edits/$1.json --no-capture)"; return 1; }
  ffmpeg -v error -y -i "$src/$1.mp4" -map 0 -c copy -movflags +faststart "$out/$2.mp4"
  echo "$out/$2.mp4  $(du -m "$out/$2.mp4" | cut -f1) MB"
}
copy ${cut}_story_75s          wayward_path_gameplay_trailer_75s
copy ${cut}_story_75s_wishlist wayward_path_gameplay_trailer_75s_wishlist
copy ${cut}_teaser_30s          wayward_path_teaser_30s
copy ${cut}_teaser_30s_wishlist wayward_path_teaser_30s_wishlist

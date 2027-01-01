#!/usr/bin/env bash
# Steam kit, Part C: the upload masters in steam/trailers/ (not in git: 50 to 150 MB each).
#   bash steam/tools/make_trailer_masters.sh
# Copies the finished trailer films without re-encoding (the picture and sound are bit-for-bit the render's) and moves the
# index to the front of the file ("fast start"), which upload sites like.
# Jan 1: the masters are Trailer V5, "Welcome to Pathordia" (builds/trailers/v5, made by trailer/scripts/v5; see trailer/V5.md).
# The older masters (v2b: gameplay_trailer_75s, teaser_30s) are removed here: V5 replaces them.
set -euo pipefail
cd "$(dirname "$0")/../.."
src=builds/trailers/v5
out=steam/trailers
mkdir -p "$out"
rm -f "$out"/wayward_path_gameplay_trailer_75s*.mp4 "$out"/wayward_path_teaser_30s*.mp4
copy() { # <source name> <master name>
  [ -f "$src/$1.mp4" ] || { echo "MISSING $src/$1.mp4 (render it: node trailer/scripts/v5/render_v5.mjs --edit=trailer/edits/$1.json)"; return 1; }
  ffmpeg -v error -y -i "$src/$1.mp4" -map 0 -c copy -movflags +faststart "$out/$2.mp4"
  echo "$out/$2.mp4  $(du -m "$out/$2.mp4" | cut -f1) MB"
}
copy v5_steam           wayward_path_trailer_90s
copy v5_steam_wishlist  wayward_path_trailer_90s_wishlist
copy v5_social          wayward_path_trailer_30s
copy v5_social_wishlist wayward_path_trailer_30s_wishlist

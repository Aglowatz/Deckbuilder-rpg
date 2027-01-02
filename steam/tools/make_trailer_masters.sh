#!/usr/bin/env bash
# Steam kit, Part C: the upload masters in steam/trailers/ (not in git: 50 to 150 MB each).
#   bash steam/tools/make_trailer_masters.sh
# Copies the finished trailer films without re-encoding (the picture and sound are bit-for-bit the render's) and moves the
# index to the front of the file ("fast start"), which upload sites like.
# Jan 2: the masters are Trailer V6, "longer shots" (builds/trailers/v6, made by trailer/scripts/v6; see trailer/V6.md).
# The V5 masters (wayward_path_trailer_90s, the 30 s social cut and their _wishlist copies) are removed here: V6 replaces them.
set -euo pipefail
cd "$(dirname "$0")/../.."
src=builds/trailers/v6
out=steam/trailers
mkdir -p "$out"
rm -f "$out"/wayward_path_gameplay_trailer_75s*.mp4 "$out"/wayward_path_teaser_30s*.mp4 "$out"/wayward_path_trailer_90s*.mp4 "$out"/wayward_path_trailer_30s*.mp4
copy() { # <source name> <master name>
  [ -f "$src/$1.mp4" ] || { echo "MISSING $src/$1.mp4 (render it: node trailer/scripts/v5/render_v5.mjs --edit=trailer/edits/$1.json)"; return 1; }
  ffmpeg -v error -y -i "$src/$1.mp4" -map 0 -c copy -movflags +faststart "$out/$2.mp4"
  echo "$out/$2.mp4  $(du -m "$out/$2.mp4" | cut -f1) MB"
}
copy v6_master_60s          wayward_path_trailer_60s
copy v6_master_60s_altmusic wayward_path_trailer_60s_altmusic
copy v6_teaser_30s          wayward_path_trailer_30s

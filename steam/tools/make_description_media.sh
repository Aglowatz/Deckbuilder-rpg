#!/usr/bin/env bash
# Steam kit, Part D2: the five short clips for "About This Game", cut from the trailer's filmed shots (real gameplay, HUD on).
# Each: 1170 px wide, 30 fps, silent, 12 s at most, under 5 MB, as .webm (VP9) and .mp4 (H.264).
#   bash steam/tools/make_description_media.sh
cd "$(dirname "$0")/../.."
SHOTS=trailer/_capture/shots
OUT=steam/description_media
mkdir -p "$OUT"
clip() { # name shot start seconds
  local vf="scale=1170:658:flags=lanczos,fps=30"
  ffmpeg -y -loglevel error -ss "$3" -t "$4" -i "$SHOTS/$2.mp4" -an -vf "$vf" -c:v libvpx-vp9 -b:v 0 -crf "${5:-35}" -row-mt 1 -pix_fmt yuv420p "$OUT/$1.webm"
  ffmpeg -y -loglevel error -ss "$3" -t "$4" -i "$SHOTS/$2.mp4" -an -vf "$vf" -c:v libx264 -preset slow -crf "${6:-25}" -pix_fmt yuv420p -movflags +faststart "$OUT/$1.mp4"
  ls -la "$OUT/$1.webm" "$OUT/$1.mp4" | awk '{printf "%s %.2f MB\n", $NF, $5/1048576}'
}
clip 01_steal_and_throw v2_hook_steal_yeet 3.5 11.5
clip 02_walk_the_buffet v2_walk_buffet 0 7 42 27
clip 03_mass_layoffs v2_necro_layoffs 0 8
clip 04_open_a_pack pack_open 0 10
clip 05_draft_table draft_pick 0 9

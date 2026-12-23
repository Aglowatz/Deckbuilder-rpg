#!/usr/bin/env bash
# Steam kit, Part F3: makes the folder SteamPipe uploads (builds/steam_content/) from a finished build zip.
#   bash steam/tools/prepare_steam_build.sh            (the normal build: builds/TheWaywardPath-v1.0.0-windows.zip)
#   bash steam/tools/prepare_steam_build.sh slim       (the slim build:  ...-windows-slim.zip)
#   bash steam/tools/prepare_steam_build.sh <path to a zip>
# Left out of the Steam folder: README.txt (the playtest notes) and the Start (...).bat launchers; Steam's launch options
# do their job (steam/build_for_steam.md). Kept: the exe, the pck and THIRD_PARTY_LICENSES.txt.
# Nothing is uploaded: this only unpacks files on this PC.
set -e
cd "$(dirname "$0")/../.."
case "${1:-normal}" in
  normal) zip="builds/TheWaywardPath-v1.0.0-windows.zip" ;;
  slim) zip="builds/TheWaywardPath-v1.0.0-windows-slim.zip" ;;
  *) zip="$1" ;;
esac
[ -f "$zip" ] || { echo "prepare_steam_build: no such zip: $zip"; exit 2; }
out="builds/steam_content"
rm -rf "$out"
mkdir -p "$out"
unzip -q "$zip" -d "$out"
rm -f "$out"/README*.txt "$out"/*.bat "$out"/steam_appid.txt
for needed in TheWaywardPath.exe TheWaywardPath.pck; do
  [ -f "$out/$needed" ] || { echo "prepare_steam_build: $needed is missing from $zip"; exit 3; }
done
echo "prepare_steam_build: $zip -> $out"
ls -la "$out" | awk 'NR>1 && $NF != "." && $NF != ".." {printf "  %-32s %10.1f MB\n", $NF, $5/1048576}'
du -sm "$out" | awk '{printf "  total %d MB on disk\n", $1}'
( cd "$out" && sha256sum TheWaywardPath.exe TheWaywardPath.pck | sed 's/^/  sha256 /' )

#!/usr/bin/env bash
# Building overlap probe (Nov 28, Part B.4): tall structures whose footprints cut into each other, in Crosspath, the four zones and the Capital.
#   bash tools/run_building_overlap_probe.sh      OVERLAP_AREAS=gourmand to limit it.   Report: _screenshots/building_overlap/report.md
# Runs under SaveGuard (test saves only).
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe"
CONSOLE="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
"$CONSOLE" --headless --path . --import >/dev/null 2>&1
mkdir -p _screenshots/building_overlap
out="$(pwd)/_screenshots/building_overlap/stdout.log"
WAYWARD_TEST_SAVES=1 timeout 1800 "$GODOT" ${GODOT_ARGS:-} --path . --resolution 1280x720 res://tools/building_overlap_probe_launcher.tscn --no-save > "$out" 2>&1
code=$?
grep -E "^building_overlap_probe:|SCRIPT ERROR" "$out"
if grep -q "SCRIPT ERROR" "$out"; then echo "building_overlap_probe: script errors found"; code=1; fi
exit $code

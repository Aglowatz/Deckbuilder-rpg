#!/usr/bin/env bash
# Marker probe (Nov 28, Part A.1): every NPC's and object's markers (label anchor, quest mark, talk bubble) centred over its head and just above
# it, at the default and the steepest camera, in Crosspath, the four zones and the Capital.   bash tools/run_marker_probe.sh
#   MARKER_AREAS=gourmand,town to limit it; MARKER_SHOTS=1 for a shot per spot and camera.   Report: _screenshots/marker_probe/report.md
# Runs under SaveGuard (test saves only).
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe"
CONSOLE="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
"$CONSOLE" --headless --path . --import >/dev/null 2>&1
mkdir -p _screenshots/marker_probe
out="$(pwd)/_screenshots/marker_probe/stdout.log"
WAYWARD_TEST_SAVES=1 timeout 2400 "$GODOT" ${GODOT_ARGS:-} --path . --resolution 1600x900 res://tools/marker_probe_launcher.tscn --no-save > "$out" 2>&1
code=$?
grep -E "^marker_probe:|SCRIPT ERROR" "$out"
if grep -q "SCRIPT ERROR" "$out"; then echo "marker_probe: script errors found"; code=1; fi
exit $code

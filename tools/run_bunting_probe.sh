#!/usr/bin/env bash
# Bunting probe (Nov 29, Part A.1): both ends of every string of flags meet something solid, in Crosspath, the four zones and the Capital,
# oppressed and freed.   bash tools/run_bunting_probe.sh
#   BUNTING_AREAS=gourmand,town to limit it.   Report: _screenshots/bunting_probe/report.md
# Runs under SaveGuard (test saves only).
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe"
CONSOLE="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
"$CONSOLE" --headless --path . --import >/dev/null 2>&1
mkdir -p _screenshots/bunting_probe
out="$(pwd)/_screenshots/bunting_probe/stdout.log"
WAYWARD_TEST_SAVES=1 timeout 2400 "$GODOT" ${GODOT_ARGS:-} --path . --resolution 1600x900 res://tools/bunting_probe_launcher.tscn --no-save > "$out" 2>&1
code=$?
grep -E "^bunting_probe:|SCRIPT ERROR" "$out"
if grep -q "SCRIPT ERROR" "$out"; then echo "bunting_probe: script errors found"; code=1; fi
exit $code

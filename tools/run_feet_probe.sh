#!/usr/bin/env bash
# Feet probe (Nov 29 night, Part D.1): the height the hero walks at against the ground as it is drawn, over every walkable metre of
# Crosspath, the four zones and the Capital.   bash tools/run_feet_probe.sh
#   FEET_AREAS=beefcake,town to limit it.   Report: _screenshots/feet_probe/report.md
# Runs under SaveGuard (test saves only).
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe"
CONSOLE="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
"$CONSOLE" --headless --path . --import >/dev/null 2>&1
mkdir -p _screenshots/feet_probe
out="$(pwd)/_screenshots/feet_probe/stdout.log"
WAYWARD_TEST_SAVES=1 timeout 2400 "$GODOT" ${GODOT_ARGS:-} --path . --resolution 1600x900 res://tools/feet_probe_launcher.tscn --no-save > "$out" 2>&1
code=$?
grep -E "^feet_probe:|SCRIPT ERROR" "$out"
if grep -q "SCRIPT ERROR" "$out"; then echo "feet_probe: script errors found"; code=1; fi
exit $code

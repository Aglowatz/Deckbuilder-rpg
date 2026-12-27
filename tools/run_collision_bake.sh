#!/usr/bin/env bash
# Collision bake (Dec 26, Part B): rebuilds the solid masks in data/collision from what draws in every area, before and after the
# zones are freed (tools/collision_probe.gd). Run it after moving or adding solid things, then run the probe:
#   bash tools/run_collision_bake.sh && bash tools/run_collision_probe.sh
# Report: _screenshots/collision_probe/bake.md. Under the save guard (test saves only). One Godot at a time.
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
"$GODOT" --headless --path . --import >/dev/null 2>&1
mkdir -p _screenshots/collision_probe data/collision
out="$(pwd)/_screenshots/collision_probe/bake_stdout.log"
OCCLUSION_OFF=1 COLLISION_BAKE=1 WAYWARD_TEST_SAVES=1 timeout 3000 "$GODOT" ${GODOT_ARGS:-} --path . --resolution 640x360 res://tools/collision_probe_launcher.tscn --no-save > "$out" 2>&1
code=$?
grep -E "^collision_probe:|SCRIPT ERROR" "$out"
if grep -q "SCRIPT ERROR" "$out"; then echo "collision_probe: script errors found"; code=1; fi
"$GODOT" --headless --path . --import >/dev/null 2>&1
exit $code

#!/usr/bin/env bash
# Collision probe (Dec 26, Part B): the barriers match what you see. In the opening forest, Crosspath, the four zones and the Capital
# the hero is stood on every reachable place and checked against everything that draws: a body inside solid-looking geometry is a
# penetration, open-looking ground that cannot be stood on is an invisible wall.   bash tools/run_collision_probe.sh
#   COLLISION_AREAS=beefcake,town to limit it; COLLISION_DUMP=1 also lists what was left out as soft or see-through.
# OCCLUSION_OFF=1: the occlusion fader cuts buildings near the lens to see-through, and see-through meshes are not solid to the probe;
# with it on, which walls were measured depended on where the hero happened to stand (Dec 26: the town's two north shops).
# Report: _screenshots/collision_probe/report.md and report.json. Under the save guard (test saves only).
# It runs with a small window, not headless: the headless renderer keeps no MultiMesh transforms (tree and prop fields).
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
"$GODOT" --headless --path . --import >/dev/null 2>&1
mkdir -p _screenshots/collision_probe
out="$(pwd)/_screenshots/collision_probe/stdout.log"
OCCLUSION_OFF=1 WAYWARD_TEST_SAVES=1 timeout 3000 "$GODOT" ${COLLISION_HEADLESS:+--headless} ${GODOT_ARGS:-} --path . --resolution 640x360 res://tools/collision_probe_launcher.tscn --no-save > "$out" 2>&1
code=$?
grep -E "^collision_probe:|SCRIPT ERROR" "$out"
if grep -q "SCRIPT ERROR" "$out"; then echo "collision_probe: script errors found"; exit 1; fi
# The verdict: every finding must be on the known list (tools/collision_known.json, what Dec 26 left: see tools/collision_known.py).
grep -q "^collision_probe: \(OK\|FAILED\) - " "$out" || { echo "collision_probe: FAILED - the run did not finish"; exit 1; }
python tools/collision_known.py "_screenshots/collision_probe/${COLLISION_REPORT:-report}.json"
exit $?

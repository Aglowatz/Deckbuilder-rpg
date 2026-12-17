#!/usr/bin/env bash
# Dec 17 (Part B): no pick screen under a live dialogue box (tools/pick_dialogue_check.gd). Test saves only.
#   bash tools/run_pick_dialogue_smoke.sh [--keys=beefcake] [--quick]
set -u
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}"
export WAYWARD_TEST_SAVES=1
mkdir -p _logs
timeout 1200 "$GODOT" --headless --path . -s res://tools/pick_dialogue_smoke.gd -- "$@" 2>&1 | grep --line-buffered -E "pick_dialogue|SCRIPT ERROR|ERROR:" | tee _logs/pick_dialogue_smoke.log
grep -q "SCRIPT ERROR" _logs/pick_dialogue_smoke.log && { echo "pick_dialogue: FAILED - script errors"; exit 1; }
grep -q "^pick_dialogue: OK" _logs/pick_dialogue_smoke.log

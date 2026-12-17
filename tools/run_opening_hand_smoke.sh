#!/usr/bin/env bash
# Dec 17 day (Part B): nothing sits over the Opening-hand box (tools/opening_hand_check.gd). Test saves only.
#   bash tools/run_opening_hand_smoke.sh [--only=lab] [--quick]      --old-fault: the game before the fix (must FAIL)
set -u
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}"
export WAYWARD_TEST_SAVES=1
mkdir -p _logs
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
timeout 1200 "$GODOT" --headless --path . -s res://tools/opening_hand_smoke.gd -- "$@" 2>&1 | grep --line-buffered -E "opening_hand|SCRIPT ERROR|ERROR:" | tee _logs/opening_hand_smoke.log
grep -q "SCRIPT ERROR" _logs/opening_hand_smoke.log && { echo "opening_hand: FAILED - script errors"; exit 1; }
grep -q "^opening_hand: OK" _logs/opening_hand_smoke.log

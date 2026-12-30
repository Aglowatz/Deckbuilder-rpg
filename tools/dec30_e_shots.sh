#!/usr/bin/env bash
# Dec 30 (Part E): pictures of the "You haven't picked a card. Press E again to leave with no reward." warning on the gatekeeper's
# pick and on the fight's rewards, after one press of E with no card picked. One Godot window, under the save guard.
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
mkdir -p docs/critic/after _logs/dec30
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
timeout 300 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1920x1080 -s res://tools/dec30_e_shots.gd > _logs/dec30/e_shots.log 2>&1
grep -E "dec30_e_shots|SCRIPT ERROR" _logs/dec30/e_shots.log | head -20

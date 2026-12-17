#!/usr/bin/env bash
# Dec 17: Flex's portrait before and after the rule (Part C), "You own 1/3" on the champion's prize, the keep-one screen and a
# fight's reward (Part D), the Beefcake Alarm Clock with its tooltips (Part A). One Godot window, under the save guard.
# JPGs in docs/overnight_shots/dec17/.   DEC17_SHOTS=flex,prize,keep,reward,clock picks parts
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
mkdir -p docs/overnight_shots/dec17 _logs/dec17
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
timeout 420 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1920x1080 -s res://tools/dec17_shots.gd > _logs/dec17/shots_tool.log 2>&1
grep -E "dec17_shots|SCRIPT ERROR|ERROR" _logs/dec17/shots_tool.log | grep -v "leaked\|never freed" | head -40

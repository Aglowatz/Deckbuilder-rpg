#!/usr/bin/env bash
# Dec 27: every Batch 25 picture in the game (see tools/dec27_shots_tool.gd). One Godot window, under the save guard.
# JPGs in docs/overnight_shots/dec27/.   DEC27_SHOTS=loading,title,wake,cutscenes,memories,ending,credits,map,dump picks parts
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
mkdir -p docs/overnight_shots/dec27 _logs/dec27
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
timeout 900 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1920x1080 -s res://tools/dec27_shots.gd > _logs/dec27/shots_tool.log 2>&1
grep -E "dec27_shots|SCRIPT ERROR|ERROR" _logs/dec27/shots_tool.log | grep -v "leaked\|never freed" | head -90

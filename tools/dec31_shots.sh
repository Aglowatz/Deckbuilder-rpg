#!/usr/bin/env bash
# Dec 31: the after-pictures of this pass (see tools/dec31_shots_tool.gd). One Godot window, under the save guard.
# JPGs in docs/critic/after/.   DEC31_SHOTS=ending picks parts
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
mkdir -p docs/critic/after _logs/dec31
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
timeout 900 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1920x1080 ${DEC31_ARGS:-} -s res://tools/dec31_shots.gd > _logs/dec31/shots_tool.log 2>&1
grep -E "dec31_shots|SCRIPT ERROR|ERROR" _logs/dec31/shots_tool.log | grep -v "leaked\|never freed" | head -90

#!/usr/bin/env bash
# Dec 17 day: every Batch 24 picture in the game (see tools/dec17d_shots_tool.gd). One Godot window, under the save guard.
# JPGs in docs/overnight_shots/dec17d/.   DEC17D_SHOTS=portrait,graveside,throne,fenwick,loading,agnes,meatloaf,wheel picks parts
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
mkdir -p docs/overnight_shots/dec17d _logs/dec17d
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
timeout 600 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1920x1080 -s res://tools/dec17d_shots.gd > _logs/dec17d/shots_tool.log 2>&1
grep -E "dec17d_shots|SCRIPT ERROR|ERROR" _logs/dec17d/shots_tool.log | grep -v "leaked\|never freed" | head -60

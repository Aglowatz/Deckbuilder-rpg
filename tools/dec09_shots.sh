#!/usr/bin/env bash
# Dec 9: the Caught Unprepared shots (the "Before the fight" card, the badge in the battle, its tooltip, the alert notice), one Godot
# window, under the save guard. JPGs in docs/overnight_shots/dec09/.
#   bash tools/dec09_shots.sh
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
mkdir -p docs/overnight_shots/dec09 _logs/dec09
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
timeout 420 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1920x1080 -s res://tools/dec09_shots.gd > _logs/dec09/shots_tool.log 2>&1
grep -E "dec09_shots|SCRIPT ERROR|ERROR" _logs/dec09/shots_tool.log | head -30

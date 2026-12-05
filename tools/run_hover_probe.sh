#!/usr/bin/env bash
# Dec 5 (Part C): the hover-zoom probe (tools/hover_probe_tool.gd). No card stays enlarged after the pointer has left it, and a
# grown card is never cut off, on the draft's picks, the draft deck, a reward box and the battle's Refuse Piles; at 1920x1080,
# 1280x720 and the owner's 1515x809 window. Windowed, one Godot at a time, under the save guard. Exit 1 on any problem.
#   bash tools/run_hover_probe.sh [WxH ...]
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe"
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
sizes="${*:-1920x1080 1280x720 1515x809}"
status=0
for size in $sizes; do
	out=$(timeout 600 "$GODOT" --path . --resolution "$size" $GODOT_ARGS -s res://tools/hover_probe.gd 2>&1 | grep -E "^hover_probe|SCRIPT ERROR")
	echo "$out"
	echo "$out" | grep -q "problems=0" || status=1
	echo "$out" | grep -q "SCRIPT ERROR" && status=1
done
exit $status

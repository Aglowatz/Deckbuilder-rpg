#!/usr/bin/env bash
# Dec 4 (Part D1): the arrow sign audit - every zone's arrow signs point at a real place, or show no arrow (tools/arrow_sign_probe.gd).
# Windowed, one zone at a time, under the save guard. Exit 1 when any arrow is unaimed, missing, or more than 56 degrees off.
#   bash tools/run_arrow_sign_probe.sh [zone ...]      (default: gainlands buffet dna heap capital)
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe"
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
zones="${*:-gainlands buffet dna heap capital}"
status=0
for zone in $zones; do
	out=$(timeout 300 "$GODOT" --path . --resolution 960x540 $GODOT_ARGS res://tools/arrow_sign_probe.tscn -- --scene="res://scenes/${zone}_zone.tscn" --label="$zone" 2>&1 | grep -E "^arrow_sign|SCRIPT ERROR")
	echo "$out"
	echo "$out" | grep -q "problems=0" || status=1
done
exit $status

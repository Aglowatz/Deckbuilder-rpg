#!/usr/bin/env bash
# Dec 31 (Part F): every area's map with its markers, pictured and checked for anything cut off (tools/dec31_map_check_tool.gd).
# Windowed, one Godot, under the save guard. Pictures: docs/critic/after/f_map_<area>.jpg   (MAP_CHECK_TAG=before adds _before)
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
mkdir -p docs/critic/after _logs/dec31
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
log="_logs/dec31/map_check${MAP_CHECK_TAG:+_$MAP_CHECK_TAG}.log"
timeout ${MAP_CHECK_LIMIT:-900} /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1920x1080 -s res://tools/dec31_map_check.gd > "$log" 2>&1
code=$?
grep -E "^map_check:|SCRIPT ERROR" "$log" | head -80
grep -q "map_check: PASSED" "$log" || code=1
exit $code

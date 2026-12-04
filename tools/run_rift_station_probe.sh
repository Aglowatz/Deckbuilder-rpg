#!/usr/bin/env bash
# Dec 4 (Part D3): every Rip station of the game has the same size (tools/rift_station_probe.gd). Windowed, one area at a time,
# under the save guard. Exit 1 when an area has no station or any two stations differ in width, height or scale.
#   bash tools/run_rift_station_probe.sh [area ...]      (default: start town gainlands buffet dna heap capital)
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe"
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
areas="${*:-start town gainlands buffet dna heap capital}"
all=""
status=0
for area in $areas; do
	case "$area" in
		town) scene="res://scenes/town.tscn" ;;
		start) scene="res://scenes/starting_area.tscn" ;;
		*) scene="res://scenes/${area}_zone.tscn" ;;
	esac
	out=$(timeout 300 "$GODOT" --path . --resolution 960x540 $GODOT_ARGS res://tools/rift_station_probe.tscn -- --scene="$scene" --label="$area" --postgame=1 2>&1 | grep -E "^rift_station|SCRIPT ERROR")
	echo "$out"
	echo "$out" | grep -q "stations=[1-9]" || status=1
	all="$all
$out"
done
sizes=$(echo "$all" | grep "^rift_station: " | sed 's/.* \(width=[0-9.]* height=[0-9.]* scale=[0-9.]*\).*/\1/' | sort -u)
count=$(echo "$sizes" | grep -c "width")
if [ "$count" = "1" ]; then echo "rift_station_sizes: all the same ($sizes)"; else echo "rift_station_sizes: DIFFERENT SIZES:"; echo "$sizes"; status=1; fi
exit $status

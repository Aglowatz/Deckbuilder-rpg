#!/usr/bin/env bash
# Dec 8: the day's shots, one Godot window at a time, under the save guard. JPGs in docs/overnight_shots/dec08/.
#   bash tools/dec08_shots.sh [name part]        DEC08_SHOTS=a,c,d,town picks the tool's parts
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
OUT=docs/overnight_shots/dec08
mkdir -p "$OUT" _logs/dec08
ONLY="${1:-}"
shot() {  # scene, name, args...
	local scene="$1"; local name="$2"; shift 2
	[ -n "$ONLY" ] && [[ "$name" != *"$ONLY"* ]] && return
	[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
	rm -f "_screenshots/dec08_$name.jpg" "_screenshots/dec08_$name.png"
	SHOT_RES="${SHOT_RES:-1920x1080}" timeout 300 bash tools/shot.sh "$scene" "dec08_$name" --jpg=true "$@" > "_logs/dec08/shot_$name.log" 2>&1
	if [ -f "_screenshots/dec08_$name.jpg" ]; then cp "_screenshots/dec08_$name.jpg" "$OUT/$name.jpg" && echo "shot $name"; else echo "MISSING $name"; fi
}
if [ -z "$ONLY" ] || [[ "$ONLY" == tool ]]; then
	timeout 420 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1920x1080 -s res://tools/dec08_shots.gd > _logs/dec08/shots_tool.log 2>&1
	grep -E "dec08_shots|SCRIPT ERROR" _logs/dec08/shots_tool.log
fi
# Part D1: the well key's chest at its new spot east of the square (the hero beside it, and from the Buffet road)
shot res://scenes/town.tscn d_key_chest_new_spot --pos=54.0,19.5 --quiet=true --noroamers=true --wait=6
shot res://scenes/town.tscn d_key_chest_from_the_road --pos=52.0,12.5 --quiet=true --noroamers=true --wait=6
# Part E1: Trey Pickett in the Verdant Dump, right of the entrance, and the Rift station on the left
shot res://scenes/heap_zone.tscn e_trey_in_the_dump --pos=50.0,138.0 --noroamers=true --wait=7
shot res://scenes/heap_zone.tscn e_trey_close --pos=56.5,135.5 --noroamers=true --wait=7

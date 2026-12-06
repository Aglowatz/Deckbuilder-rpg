#!/usr/bin/env bash
# Dec 5 night: the night's shots, one Godot window at a time, under the save guard. JPGs in docs/overnight_shots/dec05n/.
#   bash tools/dec05n_shots.sh [name part]
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
OUT=docs/overnight_shots/dec05n
mkdir -p "$OUT" _logs/dec05n
ONLY="${1:-}"
shot() {  # scene, name, args...
	local scene="$1"; local name="$2"; shift 2
	[ -n "$ONLY" ] && [[ "$name" != *"$ONLY"* ]] && return
	[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
	rm -f "_screenshots/dec05n_$name.jpg" "_screenshots/dec05n_$name.png"
	SHOT_RES="${SHOT_RES:-1920x1080}" timeout 300 bash tools/shot.sh "$scene" "dec05n_$name" --jpg=true "$@" > "_logs/dec05n/shot_$name.log" 2>&1
	if [ -f "_screenshots/dec05n_$name.jpg" ]; then cp "_screenshots/dec05n_$name.jpg" "$OUT/$name.jpg" && echo "shot $name"; else echo "MISSING $name"; fi
}
BATTLE=res://scenes/battle.tscn
# Part B: Batch 23
# DEC05N_SHOTS=d1 TOOL_RES=1920x1080 bash tools/dec05n_shots.sh tool    (the tool's other parts: d1 the bug report, d4, d5)
if [ -z "$ONLY" ] || [[ "$ONLY" == b_tool* ]] || [[ "$ONLY" == tool ]]; then
	for res in ${TOOL_RES:-1920x1080 1280x720}; do
		timeout 300 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution "$res" -s res://tools/dec05n_shots.gd 2>&1 | grep -E "dec05n_shots|SCRIPT ERROR|ERROR"
	done
fi
shot $BATTLE b_battle_flex_sleeve --sleeve=flex --no_intro=true --fast=true --energy=1 "--traps=0:R-14;1:R-14" --wait=9
shot $BATTLE b_battle_octavia_full_art_sleeve --sleeve=shuffle_house_full --no_intro=true --fast=true --energy=1 "--traps=0:R-14;1:R-14" --wait=9
shot $BATTLE b_battle_pathology_shimmer --sleeve=pathology --no_intro=true --fast=true --energy=1 "--traps=0:R-14;1:R-14" --wait=9
shot $BATTLE b_battle_blast_doors --lab_fight=15 --no_intro=true --fast=true --energy=1 --wait=10
shot $BATTLE b_battle_safety_bar "--enemy=Squat Rack Sentinel" --no_intro=true --fast=true --energy=1 --wait=10
# Part D4: "why can't I play this?" over a hand card (turn 1, before any Infrastructure: the units cost too much)
shot $BATTLE d4_why_not_hover_spell --no_intro=true --keep=true --no_tutorial=true --hover=hand:0 --wait=7
shot $BATTLE d4_why_not_hover_unit --no_intro=true --keep=true --no_tutorial=true --hover=hand:2 --wait=7

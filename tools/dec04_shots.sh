#!/usr/bin/env bash
# Dec 4: the day's shots, one Godot window at a time, under the save guard. JPGs in docs/overnight_shots/dec04/.
#   bash tools/dec04_shots.sh [name part]
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
OUT=docs/overnight_shots/dec04
mkdir -p "$OUT"
ONLY="${1:-}"
shot() {  # scene, name, args...
	local scene="$1"; local name="$2"; shift 2
	[ -n "$ONLY" ] && [[ "$name" != *"$ONLY"* ]] && return
	[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
	rm -f "_screenshots/dec04_$name.jpg" "_screenshots/dec04_$name.png"
	SHOT_RES="${SHOT_RES:-1920x1080}" timeout 300 bash tools/shot.sh "$scene" "dec04_$name" --jpg=true "$@" > "_logs/dec04/shot_$name.log" 2>&1
	if [ -f "_screenshots/dec04_$name.jpg" ]; then cp "_screenshots/dec04_$name.jpg" "$OUT/$name.jpg" && echo "shot $name"; else echo "MISSING $name"; fi
}
MAP=res://scenes/dungeon_map.tscn
BATTLE=res://scenes/battle.tscn
# Part C: the Lab
shot $MAP c2_decontamination --dungeon=D-LAB --open=challenge --challenge_room=6 --hp=9 --quiet=true --wait=4
shot $MAP c2_decontamination_result --dungeon=D-LAB --open=challenge --challenge_room=6 --reveal=true --hp=9 --quiet=true --wait=7
shot $MAP c4_break_room --dungeon=D-LAB --open=event --event_id=dg_d_lab_9 --quiet=true --wait=4
shot $MAP c5_mentors_study --dungeon=D-LAB --open=event --event_id=dg_d_lab_12 --quiet=true --wait=4
shot $MAP c6_before_the_fight_sentry --dungeon=D-LAB --open=brief --brief_room=15 --quiet=true --wait=4
shot $BATTLE c6_blast_doors --lab_fight=15 --no_intro=true --fast=true --energy=1 --wait=10
shot $BATTLE c7_ambrose_choose_protocol --lab_fight=16:elowen --no_intro=true --fast=true --energy=1 --wait=12
shot $BATTLE c7_ambrose_jammed --lab_fight=16:elowen --no_intro=true --fast=true --energy=1 --jam=0 --wait=12
SHOT_RES=1280x720 shot $BATTLE c7_ambrose_choose_protocol_1280 --lab_fight=16:elowen --no_intro=true --fast=true --energy=1 --wait=12
SHOT_RES=1280x720 shot $BATTLE c7_ambrose_jammed_1280 --lab_fight=16:elowen --no_intro=true --fast=true --energy=1 --jam=0 --wait=12
shot $BATTLE c7_ambrose_alone --lab_fight=16 --no_intro=true --fast=true --energy=1 --wait=12
# Part A: sleeves
if [ -z "$ONLY" ] || [[ "a_picker" == *"$ONLY"* ]] || [[ "$ONLY" == a_* ]]; then
	for res in 1920x1080 1280x720; do
		timeout 300 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution "$res" -s res://tools/dec04_sleeve_shots.gd 2>&1 | grep -E "dec04_sleeve_shots|SCRIPT ERROR"
	done
fi
shot $BATTLE a_battle_pathology_sleeve --sleeve=pathology --no_intro=true --fast=true --energy=1 "--traps=0:R-14;1:R-14" --wait=9
shot $BATTLE a_battle_flex_full_art_sleeve --sleeve=flex_full --no_intro=true --fast=true --energy=1 "--traps=0:R-14;1:R-14" --wait=9
# Part E1: the reward screen with cards at their cap
shot res://scenes/rewards.tscn e1_reward_at_cap --at_cap=true --boss=false --wait=4
SHOT_RES=1280x720 shot res://scenes/rewards.tscn e1_reward_at_cap_1280 --at_cap=true --boss=false --wait=4
# Part D: the world
shot res://scenes/starting_area.tscn d2_forest_menu_open --postgame=1 --stand=station --open=menu --wait=8
shot res://scenes/starting_area.tscn d2_forest_character_screen --postgame=1 --open=character --wait=8
shot res://scenes/starting_area.tscn d3_forest_rip_station --postgame=1 --stand=station --wait=8
if [ -z "$ONLY" ] || [[ "$ONLY" == d4_* ]]; then
	for res in 1920x1080 1280x720; do
		timeout 300 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution "$res" -s res://tools/dec04_shop_shots.gd 2>&1 | grep -E "dec04_shop_shots|SCRIPT ERROR"
	done
fi

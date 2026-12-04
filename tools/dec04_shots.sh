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

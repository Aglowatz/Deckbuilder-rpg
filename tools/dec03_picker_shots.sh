#!/usr/bin/env bash
# Dec 3, Part A2: the "how many?" pop-up on three cards, at 1280x720 and 1920x1080.   bash tools/dec03_picker_shots.sh
cd "$(dirname "$0")/.." || exit 1
shot() {  # name, resolution, args...
	local name="$1" res="$2"; shift 2
	SHOT_RES="$res" WAYWARD_TEST_SAVES=1 timeout 240 bash tools/shot.sh res://scenes/battle.tscn "dec03_$name" --no_intro=true --fast=true --energy=1 --jpg=true --wait=9 "$@" >/dev/null 2>&1
	cp "_screenshots/dec03_$name.jpg" "docs/overnight_shots/dec03/$name.jpg" && echo "$name"
}
for res in 1280x720 1920x1080; do
	shot "a2_picker_sir_loin_$res" "$res" --hand=GB-13 --res=ingredient:5 --play=GB-13 --amount=3
	shot "a2_picker_mount_trashmore_$res" "$res" --hand=R-29 --res=garbage:4 --play=R-29
	shot "a2_picker_escoffina_x_$res" "$res" --field=G-33 --res=ingredient:6 --act=G-33 --amount=4
done

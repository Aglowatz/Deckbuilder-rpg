#!/usr/bin/env bash
# Dec 3 sleeves, Part A: the shots - the Deck Station's Sleeve button, the picker, a locked sleeve, the unlock notice, the draft
# deck, and two decks in different sleeves in a duel (plus the Dealer's Visor's face-up top card). One Godot at a time, under the
# save guard; nothing is saved.   bash tools/dec03s_sleeve_shots.sh
cd "$(dirname "$0")/.." || exit 1
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe"
export WAYWARD_TEST_SAVES=1
mkdir -p docs/overnight_shots/dec03s
for res in 1920x1080 1280x720; do
	timeout 300 "$GODOT" --path . --resolution "$res" -s res://tools/dec03s_sleeve_shots.gd 2>&1 | grep -E "dec03s_sleeve_shots|SCRIPT ERROR"
done
shot() {  # name, args...
	local name="$1"; shift
	SHOT_RES=1920x1080 timeout 240 bash tools/shot.sh res://scenes/battle.tscn "dec03s_$name" --no_intro=true --fast=true --energy=1 --jpg=true --wait=9 "$@" >/dev/null 2>&1
	cp "_screenshots/dec03s_$name.jpg" "docs/overnight_shots/dec03s/$name.jpg" && echo "$name"
}
shot a_battle_deck_in_flex_sleeve --sleeve=flex "--traps=0:R-14;1:R-14"
shot a_battle_deck_in_dex_sleeve --sleeve=dex "--traps=0:R-14;1:R-14"
shot a_battle_no_sleeve_path_back "--traps=0:R-14;1:R-14"
shot p0_dealers_visor_top_card --gear=dealers_visor

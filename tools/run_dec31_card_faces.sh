#!/usr/bin/env bash
# Dec 31 (Part B): the game's own card faces as PNGs (steam/_work/cards/<id>.png) for the store capsules.
#   bash tools/run_dec31_card_faces.sh "The Big Unit" "Toro Toro" "Mass Layoffs" "Landfill Leviathan" "Yeet"
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
mkdir -p _logs/dec31
timeout 300 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1280x720 -s res://tools/dec31_card_faces.gd -- "$@" > _logs/dec31/card_faces.log 2>&1
grep -E "card_faces|SCRIPT ERROR|Parse Error" _logs/dec31/card_faces.log | head -30

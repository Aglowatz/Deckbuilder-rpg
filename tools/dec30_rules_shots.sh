#!/usr/bin/env bash
# Dec 30 (Part D): pictures of "Rules of this fight" in four fights (Compostella, Primm, a Warden's trial, Mortimer's busy
# dungeon fight): the list at rest, the zone line hovered, "+N more" open at its last line, and a rule's banner when one fires.
# One Godot window per size, under the save guard. JPGs in docs/critic/after/ (d_rules_*).
#   RULES_SIZES="1920x1080 1280x720"   RULES_FIGHTS=compostella,primm,trial,mortimer   RULES_TEXT=2 (text-size setting)
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
mkdir -p docs/critic/after _logs/dec30
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
for size in ${RULES_SIZES:-1920x1080 1280x720}; do
	RULES_SIZE=$size timeout 600 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution $size -s res://tools/dec30_rules_shots.gd > _logs/dec30/rules_shots_$size.log 2>&1
	grep -E "dec30_rules|SCRIPT ERROR|ERROR" _logs/dec30/rules_shots_$size.log | grep -v "leaked\|never freed" | head -60
done

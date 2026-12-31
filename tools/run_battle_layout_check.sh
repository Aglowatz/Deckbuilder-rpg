#!/usr/bin/env bash
# Dec 31 (Part C): the battle-layout check - every row of both sides filled to its maximum in three real fights, failing if a
# card lies under the fixed interface or a tooltip covers To Combat, End Turn, the phase panel or the hand (see
# tools/battle_layout_check_tool.gd). Windowed, one Godot, under the save guard. Runs at 1920x1080, 1280x800 and 1280x720
# (BL_SIZES="1920x1080" for one).   BL_COPY=<prefix> copies the 1920x1080 pictures to docs/critic/after/.
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import >/dev/null 2>&1
mkdir -p _logs/dec31 _screenshots/battle_layout docs/critic/after
code=0
copy="${BL_COPY:-}"
for size in ${BL_SIZES:-1920x1080 1280x800 1280x720}; do
	log="_logs/dec31/battle_layout_$size.log"
	[ "$size" = "1920x1080" ] && export BL_COPY="$copy" || export BL_COPY=""
	BL_TAG="$size" timeout 900 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution "$size" -s res://tools/battle_layout_check.gd > "$log" 2>&1
	run=$?
	grep -E "^battle_layout:|SCRIPT ERROR" "$log" | head -${BL_LINES:-30}
	if grep -q "SCRIPT ERROR" "$log"; then echo "battle_layout: script errors at $size"; run=1; fi
	grep -q "battle_layout: PASSED" "$log" || run=1
	[ $run -ne 0 ] && code=1
	echo "battle_layout: $size exit $run"
done
exit $code

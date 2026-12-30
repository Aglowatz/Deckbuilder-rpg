#!/usr/bin/env bash
# Dec 30 (Part A5): the tip check - every tutorial tip of the game on screen, failing if one covers its target or a protected
# element (see tools/tip_check_tool.gd). Windowed, one Godot, under the save guard. Runs at 1920x1080, 1280x720 and 1280x800
# (TIP_SIZES="1920x1080" for one), then makes the contact sheet of the 1920x1080 run:
#   docs/critic/after/tip_check_contact_sheet.jpg   (TIP_SHEET=0 skips it)
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import >/dev/null 2>&1
mkdir -p _logs/dec30 _screenshots/tip_check
rm -f _screenshots/tip_check/*/*.jpg
code=0
for size in ${TIP_SIZES:-1920x1080 1280x720 1280x800}; do
	log="_logs/dec30/tip_check_$size.log"
	TIP_TAG="$size" timeout 900 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution "$size" -s res://tools/tip_check.gd > "$log" 2>&1
	run=$?
	grep -E "^tip_check:|SCRIPT ERROR" "$log" | head -60
	if grep -q "SCRIPT ERROR" "$log"; then echo "tip_check: script errors at $size"; run=1; fi
	grep -q "tip_check: PASSED" "$log" || run=1
	[ $run -ne 0 ] && code=1
	echo "tip_check: $size exit $run"
done
if [ "${TIP_SHEET:-1}" = 1 ] && [ -d _screenshots/tip_check/1920x1080 ]; then
	mkdir -p docs/critic/after
	args=""
	for f in _screenshots/tip_check/1920x1080/*.jpg; do n="$(basename "${f%.jpg}")"; args="$args $n=$f"; done
	python tools/contact_sheet.py docs/critic/after/tip_check_contact_sheet.jpg 6 480 $args
fi
exit $code

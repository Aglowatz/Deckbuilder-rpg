#!/usr/bin/env bash
# Nov 28 (Part C.2): the draft table's pick screens at 1280x720 and 1920x1080 -> _screenshots/draft_table/
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe"
cd "$(dirname "$0")/.."
for res in 1280x720 1920x1080; do
	WAYWARD_TEST_SAVES=1 timeout 300 "$GODOT" --path . --resolution $res res://tools/draft_table_shots.tscn --no-save 2>&1 | grep -E "draft_table_shots|SCRIPT ERROR"
done

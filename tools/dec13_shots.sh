#!/usr/bin/env bash
# Dec 13: Auntie Alembic's brewing screen (padlocks only), the Warden's trial picker with its progress icons, a trial's "Before the
# fight" card, the trial badge in the battle with its tooltip, and a dimmed off-Path card with its reason. One Godot window, under
# the save guard. JPGs in docs/overnight_shots/dec13/.     DEC13_SHOTS=brew,picker,brief,battle picks parts
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
mkdir -p docs/overnight_shots/dec13 _logs/dec13
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
timeout 420 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1920x1080 -s res://tools/dec13_shots.gd > _logs/dec13/shots_tool.log 2>&1
grep -E "dec13_shots|SCRIPT ERROR|ERROR" _logs/dec13/shots_tool.log | grep -v "leaked\|never freed" | head -30

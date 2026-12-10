#!/usr/bin/env bash
# Dec 9 night (Part B8): the Verdant Dump's Magic Beans against its vine growth spots (one bean per spot and a spare, each
# reachable, each mound with a bean of its own on its terrace). Headless, under the save guard.
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
WAYWARD_TEST_SAVES=1 timeout 300 "$GODOT" --headless --path . res://tools/bean_probe_launcher.tscn --no-save 2>&1 | grep "^bean_probe:\|SCRIPT ERROR"
exit ${PIPESTATUS[0]}

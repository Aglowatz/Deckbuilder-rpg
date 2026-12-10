#!/usr/bin/env bash
# Runs the named GUT scripts in one headless Godot (save guard on) and prints the summary and failures.
#   bash tools/t.sh tests/a.gd tests/b.gd
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
list=""
for f in "$@"; do list="$list,res://$f"; done
mkdir -p _logs
timeout 1200 /c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . -s res://addons/gut/gut_cmdln.gd -gconfig= -gtest="${list#,}" -gexit 2>&1 | sed 's/\x1b\[[0-9;]*m//g' > _logs/t.log
grep -E "SCRIPT ERROR|Parse Error|^\* test_|\[Failed\]|^ +at line|expected|^Tests |^Passing|^Failing|^Risky" _logs/t.log | grep -B1 -A3 -E "Failed|ERROR|Parse" | head -${T_LINES:-60}
grep -E "^Tests +|^Passing Tests|^Failing Tests|^Risky" _logs/t.log

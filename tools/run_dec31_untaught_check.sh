#!/usr/bin/env bash
# Dec 31 (Part E): which rules the early fights use and which tip teaches each (docs/design/first_zone_rules_dec31.md).
# Headless, under the save guard.
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
mkdir -p _logs/dec31
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
timeout 600 /c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . -s res://tools/dec31_untaught_check.gd > _logs/dec31/untaught_check.log 2>&1
grep -E "^\| |^untaught|^Words|SCRIPT ERROR" _logs/dec31/untaught_check.log | cut -c1-240

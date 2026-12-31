#!/usr/bin/env bash
# Dec 31 (Part D): records which files each area's load reads (data/loading/prefetch.json, read by AreaPrefetch). One fresh Godot
# window per area (a file read by an earlier area would be missing from the next one's list), one at a time, under the save guard.
#   bash tools/prefetch_record.sh            every area        bash tools/prefetch_record.sh town capital
# Re-run after an art import or a change of what an area shows.
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
export WAYWARD_NO_PREFETCH=1
mkdir -p _logs/dec31
areas="${*:-town start gainlands buffet dna dump capital}"
for area in $areas; do
  [ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
  timeout 600 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1600x900 -s res://tools/prefetch_record.gd -- "--area=$area" > "_logs/dec31/prefetch_record_$area.log" 2>&1
  grep -E "^prefetch_record:|SCRIPT ERROR" "_logs/dec31/prefetch_record_$area.log" | head -6
done

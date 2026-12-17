#!/usr/bin/env bash
# Dec 17 day (Part C): Siphon's Lens before and after (tools/dec17d_lens_sims_tool.gd). One headless Godot per variant, a
# 20-minute limit each, under the save guard; a finished variant is skipped on a second start.
#   bash tools/run_dec17d_lens_sims.sh <none|before|after|model> [--runs=6]
# Rows: docs/design/sim/dec17d/siphons_lens.md. Log: _logs/dec17d/sims.log
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}"
name="$1"; shift
mkdir -p _logs/dec17d docs/design/sim/dec17d
LOG=_logs/dec17d/sims.log
export WAYWARD_TEST_SAVES=1
grep -q "done lens_$name " "$LOG" 2>/dev/null && { echo "already done: $name"; exit 0; }
[ -f STOP_OVERNIGHT ] && { echo "$(date +%H:%M:%S) STOP_OVERNIGHT: stopped before lens_$name" >> "$LOG"; exit 3; }
echo "$(date +%H:%M:%S) start lens_$name" >> "$LOG"
timeout 1200 "$GODOT" --headless --path . -s res://tools/dec17d_lens_sims.gd -- --variant="$name" "$@" > "_logs/dec17d/lens_$name.log" 2>&1
code=$?
if [ $code -eq 124 ]; then echo "$(date +%H:%M:%S) KILLED at 20 minutes: lens_$name" >> "$LOG"; else echo "$(date +%H:%M:%S) done lens_$name (exit $code)" >> "$LOG"; fi
grep -c "SCRIPT ERROR" "_logs/dec17d/lens_$name.log" | sed "s/^/   script errors: /"
grep "^| " "_logs/dec17d/lens_$name.log"

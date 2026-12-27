#!/usr/bin/env bash
# Dec 27: the Reinstate hunt and the Necrocrat decks before and after, on tools/dec27_sims_tool.gd. One headless Godot per batch, 20-minute limit
# each, under the save guard; a finished batch is skipped on a second start.
#   bash tools/run_dec27_sims.sh <batch name> <tool arguments>
#   e.g. bash tools/run_dec27_sims.sh necro_before --part=necro --tag=before --games=10
# Rows: docs/design/sim/dec27/<part>.md. Log: _logs/dec27/sims.log
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}"
name="$1"; shift
mkdir -p _logs/dec27 docs/design/sim/dec27
LOG=_logs/dec27/sims.log
export WAYWARD_TEST_SAVES=1
grep -q "done $name " "$LOG" 2>/dev/null && { echo "already done: $name"; exit 0; }
[ -f STOP_OVERNIGHT ] && { echo "$(date +%H:%M:%S) STOP_OVERNIGHT: stopped before $name" >> "$LOG"; exit 3; }
echo "$(date +%H:%M:%S) start $name" >> "$LOG"
timeout 1200 "$GODOT" --headless --path . -s res://tools/dec27_sims.gd -- "$@" > "_logs/dec27/$name.log" 2>&1
code=$?
if [ $code -eq 124 ]; then echo "$(date +%H:%M:%S) KILLED at 20 minutes: $name" >> "$LOG"; else echo "$(date +%H:%M:%S) done $name (exit $code)" >> "$LOG"; fi
grep -c "SCRIPT ERROR" "_logs/dec27/$name.log" | sed "s/^/   script errors: /"
grep "^| " "_logs/dec27/$name.log"

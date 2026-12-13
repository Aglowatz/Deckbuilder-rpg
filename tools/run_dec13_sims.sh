#!/usr/bin/env bash
# Dec 13: the Warden's four Path trials on tools/dec13_sims_tool.gd. One headless Godot per batch (one trial, a few decks: never
# more than 30 variants), 20-minute limit each, under the save guard; a finished batch is skipped on a second start.
#   bash tools/run_dec13_sims.sh <round name> [extra tool arguments, e.g. --decks=third --hp=18]
#   TRIALS="beefcake gourmand" picks trials; GAMES=20
# Rows: docs/design/sim/dec13/<round>.md. Log: _logs/dec13/sims.log
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}"
ROUND="${1:-base}"; shift
TRIALS="${TRIALS:-beefcake gourmand refusemancer necrocrat}"
mkdir -p _logs/dec13 docs/design/sim/dec13
LOG=_logs/dec13/sims.log
export WAYWARD_TEST_SAVES=1
for trial in $TRIALS; do
	name="${ROUND}_${trial}"
	grep -q "done $name " "$LOG" 2>/dev/null && continue
	[ -f STOP_OVERNIGHT ] && { echo "$(date +%H:%M:%S) STOP_OVERNIGHT: stopped before $name" >> "$LOG"; exit 3; }
	echo "$(date +%H:%M:%S) start $name" >> "$LOG"
	timeout 1200 "$GODOT" --headless --path . -s res://tools/dec13_sims.gd -- --trial=$trial --games=${GAMES:-20} --out=res://docs/design/sim/dec13/$ROUND.md "$@" > "_logs/dec13/$name.log" 2>&1
	code=$?
	if [ $code -eq 124 ]; then echo "$(date +%H:%M:%S) KILLED at 20 minutes: $name" >> "$LOG"; else echo "$(date +%H:%M:%S) done $name (exit $code)" >> "$LOG"; fi
	grep -c "SCRIPT ERROR" "_logs/dec13/$name.log" | sed "s/^/   script errors: /" >> "$LOG"
	grep "^| " "_logs/dec13/$name.log"
done
echo "$(date +%H:%M:%S) batches finished: $ROUND" >> "$LOG"

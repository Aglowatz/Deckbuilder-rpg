#!/usr/bin/env bash
# Dec 9 night (Part A3): every zone's gatekeeper, roamers, side dungeon and main dungeon as the second and third zone, under
# tonight's rules (tools/dec09n_zone_fights_tool.gd). One headless Godot per batch, 20-minute limit each, under the save guard; rows
# are written as they are measured and a finished batch is skipped on a second start (the PC may shut down).
#   bash tools/run_dec09n_zone_fights.sh [parts="gate roam side main"] [places="2 3"]    rows: docs/design/sim/dec09n/zone_fights.md
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}"
PARTS="${1:-gate roam side main}"
PLACES="${2:-2 3}"
OUT=docs/design/sim/dec09n
mkdir -p _logs/dec09n "$OUT"
LOG=_logs/dec09n/zone_fights.log
export WAYWARD_TEST_SAVES=1
for part in $PARTS; do
	runs=10; [ "$part" = side ] && runs=8; [ "$part" = main ] && runs=8
	for place in $PLACES; do
		for zone in beefcake necrocrat gourmand refusemancer; do
			name="${zone}_p${place}_${part}"
			grep -q "done $name " "$LOG" 2>/dev/null && continue
			[ -f STOP_OVERNIGHT ] && { echo "$(date +%H:%M:%S) STOP_OVERNIGHT: stopped before $name" >> "$LOG"; exit 3; }
			echo "$(date +%H:%M:%S) start $name" >> "$LOG"
			timeout 1200 "$GODOT" --headless --path . -s res://tools/dec09n_zone_fights.gd -- --zone=$zone --place=$place --part=$part --runs=$runs --out=res://$OUT/zone_fights.md > "_logs/dec09n/$name.log" 2>&1
			code=$?
			if [ $code -eq 124 ]; then echo "$(date +%H:%M:%S) KILLED at 20 minutes: $name" >> "$LOG"; else echo "$(date +%H:%M:%S) done $name (exit $code)" >> "$LOG"; fi
			grep -c "SCRIPT ERROR" "_logs/dec09n/$name.log" | sed "s/^/   script errors: /" >> "$LOG"
		done
	done
done
echo "$(date +%H:%M:%S) batches finished: $PARTS ($PLACES)" >> "$LOG"

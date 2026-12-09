#!/usr/bin/env bash
# Dec 8 (Part A): the zones met as a second, third or fourth zone, before and after Caught Unprepared was reworked. One Godot per batch,
# headless, 20-minute limit each, at most 30 batches. "Before" carries the old zone-order ease for that place (HP %, attack); "after" is
# full strength. Heroes are the model's reference players at the level of that place (second 11, third 14, fourth 17).
#   bash tools/run_dec08_zone_sims.sh [runs=15]      rows: docs/design/sim/dec08/zone_runs.md
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}"
RUNS="${1:-15}"
OUT=docs/design/sim/dec08
mkdir -p _logs/dec08 "$OUT"
LOG=_logs/dec08/zone_sims.log
export WAYWARD_TEST_SAVES=1
run() {
	local name="$1"; shift
	[ -f STOP_OVERNIGHT ] && { echo "$(date +%H:%M:%S) STOP_OVERNIGHT: stopped before $name" >> "$LOG"; exit 3; }
	echo "$(date +%H:%M:%S) start $name" >> "$LOG"
	timeout 1200 "$GODOT" --headless --path . -s res://tools/zone_runs_nov26.gd -- --runs=$RUNS --out=res://$OUT/zone_runs.md "$@" > "_logs/dec08/$name.log" 2>&1
	local code=$?
	if [ $code -eq 124 ]; then echo "$(date +%H:%M:%S) KILLED at 20 minutes: $name" >> "$LOG"; else echo "$(date +%H:%M:%S) done $name (exit $code)" >> "$LOG"; fi
	grep "^| " "_logs/dec08/$name.log" | tail -1 >> "$LOG"
}
# dungeon, place, level, old HP %, old attack ease ("-" = the old rule did not ease it there, so before = after)
while read -r d place level hp attack; do
	for r in A B; do
		run "${d}_${r}_p${place}_after" --dungeon=$d --route=$r --level=$level "--label=place $place after"
		if [ "$hp" != "-" ]; then
			run "${d}_${r}_p${place}_before" --dungeon=$d --route=$r --level=$level --foe_hp=$hp --foe_attack=$attack "--label=place $place before"
		fi
	done
done <<'ROWS'
D-TTK 2 11 95 -1
D-ROT 2 11 94 -1
D-ROT 3 14 95 -1
D-HOG 2 11 - -
D-HFA 2 11 - -
D-TTK 3 14 - -
D-HFA 3 14 - -
D-ROT 4 17 - -
ROWS
echo "$(date +%H:%M:%S) batches finished" >> "$LOG"

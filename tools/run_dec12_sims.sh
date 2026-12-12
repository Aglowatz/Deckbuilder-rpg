#!/usr/bin/env bash
# Dec 12: the Compostella check (Part B5) and High Alert as the fourth zone (Part C), on tools/dec12_sims_tool.gd. One headless
# Godot per batch (one variant of one fight group), 20-minute limit each, under the save guard; a finished batch is skipped on a
# second start (the PC may shut down).
#   bash tools/run_dec12_sims.sh compost            the Rotheart as second zone, Compostella at full HP and at 90% (20 runs a Path)
#   bash tools/run_dec12_sims.sh alert "gate main"  every zone as fourth zone, before and after High Alert
# Rows: docs/design/sim/dec12/compostella.md, high_alert.md. Log: _logs/dec12/sims.log
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}"
WHAT="${1:-compost}"
KINDS="${2:-gate main}"
mkdir -p _logs/dec12 docs/design/sim/dec12
LOG=_logs/dec12/sims.log
export WAYWARD_TEST_SAVES=1
batch() {  # name, then the tool's arguments
	local name="$1"; shift
	grep -q "done $name " "$LOG" 2>/dev/null && return 0
	[ -f STOP_OVERNIGHT ] && { echo "$(date +%H:%M:%S) STOP_OVERNIGHT: stopped before $name" >> "$LOG"; exit 3; }
	echo "$(date +%H:%M:%S) start $name" >> "$LOG"
	timeout 1200 "$GODOT" --headless --path . -s res://tools/dec12_sims.gd -- "$@" > "_logs/dec12/$name.log" 2>&1
	local code=$?
	if [ $code -eq 124 ]; then echo "$(date +%H:%M:%S) KILLED at 20 minutes: $name" >> "$LOG"; else echo "$(date +%H:%M:%S) done $name (exit $code)" >> "$LOG"; fi
	grep -c "SCRIPT ERROR" "_logs/dec12/$name.log" | sed "s/^/   script errors: /" >> "$LOG"
}
if [ "$WHAT" = compost ]; then
	for variant in before after; do
		batch "compost_p${PLACE:-2}_$variant" --part=compost --place=${PLACE:-2} --variant=$variant --runs=${RUNS:-20}
	done
else
	for kind in $KINDS; do
		runs=10; [ "$kind" = main ] && runs=8
		for zone in beefcake necrocrat gourmand refusemancer; do
			for variant in before after; do
				batch "alert_${zone}_${kind}_$variant" --part=alert --zone=$zone --kind=$kind --variant=$variant --runs=$runs
			done
		done
	done
fi
echo "$(date +%H:%M:%S) batches finished: $WHAT $KINDS" >> "$LOG"

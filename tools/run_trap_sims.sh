#!/usr/bin/env bash
# Dec 5 (Part A): the trap sims (tools/trap_sim_tool.gd), before or after the tuning pass, in small batches (a game takes 3 to
# 6 seconds: the player's seat searches like a good human player):
#   heavy_<path>   trap-heavy decks against standard decks in the main game (the reference decks at level 14), one Path a batch
#   draft_<path>   trap-heavy drafted decks (six trap picks) against the draft's rivals, one Path a batch
#   cards_a/b/c    nine key traps by themselves in drafted decks (three copies in place of the weakest picks)
# The draft rivals play at elite skill (their own boss skill takes five times as long to simulate). One Godot at a time,
# headless, under the save guard, a 20-minute limit per batch (a batch over it is killed and logged; its finished rows are kept).
#   bash tools/run_trap_sims.sh <before|after> [batch names...]
# Tables: docs/design/sim/dec05/traps_<name>_<tag>.md; log: _logs/dec05/trap_sims.log; the summary: python tools/trap_sim_summary.py
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}"
TAG="${1:-after}"; shift
OUT=docs/design/sim/dec05
mkdir -p _logs/dec05 "$OUT"
LOG=_logs/dec05/trap_sims.log
export WAYWARD_TEST_SAVES=1
before="$(bash tools/save_hash.sh)"
run() {
	local name="$1"; shift
	[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT before $name" >> "$LOG"; exit 3; }
	echo "$(date +%H:%M:%S) start $name $TAG" >> "$LOG"
	timeout 1200 "$GODOT" --headless --path . -s res://tools/trap_sim.gd -- "$@" --tag=$TAG --out=res://$OUT/traps_${name}_$TAG.md > "_logs/dec05/traps_${name}_$TAG.log" 2>&1
	local code=$?
	if [ $code -eq 124 ]; then echo "$(date +%H:%M:%S) KILLED at 20 minutes: $name $TAG" >> "$LOG"; else echo "$(date +%H:%M:%S) done $name $TAG (exit $code), saves $([ "$(bash tools/save_hash.sh)" = "$before" ] && echo unchanged || echo CHANGED)" >> "$LOG"; fi
}
names="${*:-heavy_beefcake heavy_gourmand heavy_necrocrat heavy_refusemancer draft_beefcake draft_gourmand draft_necrocrat draft_refusemancer cards_a cards_b cards_c}"
for name in $names; do
	case "$name" in
		heavy_*) run "$name" --what=heavy --paths=${name#heavy_} --games=6 --level=14 ;;
		draft_*) run "$name" --what=draftheavy --paths=${name#draft_} --seeds=2 --games=4 --skill=elite ;;
		cards_a) run cards_a --what=cards --cards=BR-09,R-14,R-15 --seeds=2 --games=3 --skill=elite ;;
		cards_b) run cards_b --what=cards --cards=NR-07,G-17,GN-05 --seeds=2 --games=3 --skill=elite ;;
		cards_c) run cards_c --what=cards --cards=GRN-02,C-16,C-18 --seeds=2 --games=3 --skill=elite ;;
	esac
done
echo "$(date +%H:%M:%S) all done $TAG" >> "$LOG"

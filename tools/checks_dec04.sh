#!/usr/bin/env bash
# Dec 4, Part F (from the Dec 3 runner): every check before the build, one Godot at a time, under the save guard: all test shards (groups of 10), the card
# audit with the AI pass (cards, items, interactions, equipment, encounter rules), the draft smoke, the eight walk smokes, the
# probes, the four story bots one after another, and a 25-minute soak. One line per check in _logs/${CHECK_TAG:-dec04}/checks.txt; each check's
# full output in _logs/${CHECK_TAG:-dec04}/<name>.log. The owner's save folder is hashed before and after every check.
#   bash tools/checks_dec04.sh [names...]        CHECK_TAG=dec03s bash tools/checks_dec04.sh   (another day's log folder)
cd "$(dirname "$0")/.." || exit 1
mkdir -p _logs/${CHECK_TAG:-dec04}
export WAYWARD_TEST_SAVES=1
names="${*:-gut card_audit draft_smoke buffet_walk_smoke dna_walk_smoke capital_walk_smoke crosspath_walk_smoke gainlands_walk_smoke heap_walk_smoke hub_walk_smoke reach_walk_smoke feet_probe bunting_probe marker_probe building_overlap_probe npc_visibility_probe fade_probe quest_handin_probe sign_walkway_probe arrow_sign_probe rift_station_probe debug_mesh_probe hover_probe collision_probe story:beefcake story:gourmand story:necrocrat story:refusemancer soak}"
before="$(bash tools/save_hash.sh)"
for name in $names; do
	[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT: stopped before $name" | tee -a _logs/${CHECK_TAG:-dec04}/checks.txt; exit 3; }
	start=$(date +%s)
	log="_logs/${CHECK_TAG:-dec04}/${name/:/_}.log"
	case "$name" in
		gut) timeout 7200 bash tools/run_tests.sh --min-free=1200 > "$log" 2>&1 ;;
		card_audit) { timeout 1800 bash tools/card_audit/run.sh; python tools/card_audit/text_pass.py | tail -1; python tools/card_audit/rules_text_pass.py | tail -1; python tools/card_audit/report.py; } > "$log" 2>&1 ;;
		story:*) timeout 1500 bash tools/run_story_playthrough.sh "--path=${name#story:}" > "$log" 2>&1 ;;
		soak) SOAK_DIR=docs/overnight_shots/${CHECK_TAG:-dec04}/soak timeout 2400 bash tools/soak_bot.sh 6 25 1920x1080 > "$log" 2>&1 ;;
		*) timeout 2400 bash "tools/run_$name.sh" > "$log" 2>&1 ;;
	esac
	code=$?
	now="$(bash tools/save_hash.sh)"
	echo "$(date +%H:%M) $name: exit $code, $(( $(date +%s) - start )) s, script errors $(grep -c 'SCRIPT ERROR' "$log"), saves $([ "$now" = "$before" ] && echo unchanged || echo CHANGED); $(grep -iE 'passed|failed|PASS|FAIL|OK -|: OK|card_audit:|issues|summary' "$log" | tail -1 | cut -c1-170)" | tee -a _logs/${CHECK_TAG:-dec04}/checks.txt
done

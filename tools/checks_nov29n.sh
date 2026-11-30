#!/usr/bin/env bash
# Nov 29 night, Part E: the draft smoke, the eight walk smokes (each now checks the hero's feet against the drawn ground), the
# probes and the four story bots, one Godot at a time, under the save guard. One line per check; the full output of each is in
# _logs/n29n/<name>.log. The owner's save folder is hashed before and after every check.     bash tools/checks_nov29n.sh [names...]
cd "$(dirname "$0")/.." || exit 1
mkdir -p _logs/n29n
export WAYWARD_TEST_SAVES=1
saves() { (cd "$APPDATA/Deckbuilder-RPG" 2>/dev/null && find saves -type f -exec md5sum {} + 2>/dev/null | sort -k2; ls *.json 2>/dev/null | xargs -r md5sum) | md5sum | cut -c1-12; }
names="${*:-draft_smoke buffet_walk_smoke dna_walk_smoke capital_walk_smoke crosspath_walk_smoke gainlands_walk_smoke heap_walk_smoke hub_walk_smoke reach_walk_smoke feet_probe bunting_probe marker_probe building_overlap_probe npc_visibility_probe fade_probe quest_handin_probe sign_walkway_probe story:beefcake story:gourmand story:necrocrat story:refusemancer}"
before="$(saves)"
for name in $names; do
	[ -f STOP_OVERNIGHT ] && exit 3
	start=$(date +%s)
	log="_logs/n29n/${name/:/_}.log"
	case "$name" in
		story:*) timeout 1500 bash tools/run_story_playthrough.sh "--path=${name#story:}" > "$log" 2>&1 ;;
		*) timeout 2400 bash "tools/run_$name.sh" > "$log" 2>&1 ;;
	esac
	code=$?
	now="$(saves)"
	echo "$name: exit $code, $(( $(date +%s) - start )) s, script errors $(grep -c 'SCRIPT ERROR' "$log"), saves $([ "$now" = "$before" ] && echo unchanged || echo CHANGED); $(grep -iE 'passed|failed|PASS|FAIL|OK -|: OK' "$log" | tail -1 | cut -c1-170)"
done

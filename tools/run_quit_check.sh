#!/usr/bin/env bash
# Dec 9 night (Part A9): the game must end cleanly from everywhere. Starts the real game windowed, travels to each area, quits through
# the pause menu's Quit Game (the game's own way out) and checks: the process ended by itself with exit code 0, and the engine's exit
# report names no leaked node that holds renderer objects, no leaked instance dependency and no renderer call after the renderer was
# gone beyond the one the title screen itself has (an engine-side texture; quitting from the title screen was always clean).
#   bash tools/run_quit_check.sh [areas="town beefcake necrocrat gourmand refusemancer final"]      one Godot at a time, save guard on
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
AREAS="${1:-title town beefcake necrocrat gourmand refusemancer final}"
before="$(bash tools/save_hash.sh)"
bad=0
mkdir -p _logs/quit_check
for area in $AREAS; do
	script="_logs/quit_check/quit_$area.txt"
	if [ "$area" = title ]; then cp docs/review/play_scripts/dec09n/quit_at_title.txt "$script"; elif [ "$area" = town ]; then cp docs/review/play_scripts/dec09n/quit_in_town.txt "$script"; else sed "s/ZONE/$area/" docs/review/play_scripts/dec09n/quit_in_zone.txt > "$script"; fi
	GODOT_ARGS=--verbose bash tools/play.sh "$script" "quit_check_$area" 90 > "_logs/quit_check/$area.out" 2>&1
	code=$?
	log="_screenshots/play/quit_check_$area/stdout.log"
	# a leaked node that holds renderer objects (a mesh, particles, a control); an empty Node3D holds none and is only counted
	nodes=$(grep "Leaked instance: .* - Node path" "$log" | grep -vc "Leaked instance: Node3D:")
	empties=$(grep -c "Leaked instance: Node3D:" "$log")
	deps=$(grep -c "Leaked instance dependency" "$log")
	gone=$(grep -c 'RenderingServer::get_singleton()" is null' "$log")
	stayed=$(grep -c "the game did not close" "$log")
	errors=$(grep -c "SCRIPT ERROR" "$log")
	state=ok
	if [ "$code" != 0 ] || [ "$nodes" != 0 ] || [ "$deps" != 0 ] || [ "$gone" -gt 1 ] || [ "$stayed" != 0 ] || [ "$errors" != 0 ]; then state=FAIL; bad=1; fi
	echo "quit_check: $state  $area: exit $code, leaked nodes $nodes, leaked instance dependencies $deps, empty stray nodes $empties, renderer calls after shutdown $gone (the title screen's own is 1), did not close $stayed, script errors $errors"
	[ "$nodes" != 0 ] && grep "Leaked instance: .* - Node path" "$log" | sed 's/^/   /' | head -12
done
after="$(bash tools/save_hash.sh)"
[ "$before" = "$after" ] || { echo "quit_check: REAL SAVES TOUCHED ($before -> $after)"; bad=1; }
[ "$bad" = 0 ] && echo "quit_check: OK" || echo "quit_check: FAILED"
exit $bad

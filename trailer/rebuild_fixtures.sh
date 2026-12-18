#!/usr/bin/env bash
# Dec 17 night (the trailer generator, Part A4): rebuilds the saves the shots start from, by letting the story bots play the game.
#   bash trailer/rebuild_fixtures.sh [beefcake gourmand necrocrat refusemancer]      (default: all four; about 40 minutes each)
# Needed only when the save format changes and a fixture no longer loads ("the fixture ... did not load").
# Each bot plays a new game to the postgame in the capture runs' own user-data folder (trailer/_capture/userdata), never in yours,
# and leaves snapshots on the way; three of them per Path become fixtures:
#   <path>_first_zone   early game: level 4, entering the Path's own zone, the starting deck
#   <path>_four_zones   mid game: all four zones freed, back in Crosspath, the Capital ahead (also the "before Primm" start)
#   <path>_postgame     after the story: the Warden's trials done, the biggest collection a bot ends with
# One Godot at a time. STOP_OVERNIGHT stops it between two bots.
GODOT="${GODOT:-/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe}"
cd "$(dirname "$0")/.." || exit 1
root="$(pwd -W 2>/dev/null || pwd)"
paths="${*:-beefcake gourmand necrocrat refusemancer}"
real_before="$(bash tools/save_hash.sh)"
export APPDATA="$root/trailer/_capture/userdata"
export WAYWARD_TEST_SAVES=1
saves="$APPDATA/Deckbuilder-RPG/dev_saves"
mkdir -p "$APPDATA" trailer/_capture/fixture_logs
for p in $paths; do
	[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT: stopped before $p"; exit 3; }
	if tasklist 2>/dev/null | grep -qi "^Godot"; then echo "another Godot is running: one Godot at a time"; exit 2; fi
	echo "rebuild_fixtures: the $p story bot ..."
	timeout 3000 "$GODOT" --path . --resolution 1600x900 res://tools/story_playthrough_launcher.tscn -- --no-save --path="$p" --real=0 > "trailer/_capture/fixture_logs/$p.log" 2>&1
	echo "  exit $?; $(grep -c 'playthrough: PASS' "trailer/_capture/fixture_logs/$p.log") steps passed, $(grep -c 'playthrough: FAIL' "trailer/_capture/fixture_logs/$p.log") failed"
	last="$(ls -t "$saves"/bot_${p}_town_after_*.json 2>/dev/null | head -1)"
	if [ ! -f "$saves/bot_${p}_enter_${p}.json" ] || [ -z "$last" ] || [ ! -f "$saves/bot_${p}_trials_done.json" ]; then
		echo "  the bot did not leave all three snapshots; the $p fixtures are unchanged (see trailer/_capture/fixture_logs/$p.log)"
		continue
	fi
	cp "$saves/bot_${p}_enter_${p}.json" "trailer/fixtures/${p}_first_zone.json"
	cp "$last" "trailer/fixtures/${p}_four_zones.json"
	cp "$saves/bot_${p}_trials_done.json" "trailer/fixtures/${p}_postgame.json"
	echo "  fixtures written: ${p}_first_zone, ${p}_four_zones (from $(basename "$last")), ${p}_postgame"
done
unset APPDATA
bash tools/save_hash.sh "$real_before"

# rich_collection: beefcake_postgame plus one of every collectible card (the Collection Book and Deck Station shots)
cat > trailer/_capture/make_rich.json <<'JSON'
{"version": 1, "defaults": {"warmup": 0.5}, "shots": [{"id": "make_rich", "description": "builds the rich_collection fixture", "fixture": "beefcake_postgame", "scene": "town", "setup": ["clear", "collect", "dev save trailer_rich_out", "wait 0.5"], "script": ["wait 0.5"], "duration": 1}]}
JSON
node trailer/scripts/capture.mjs --list=trailer/_capture/make_rich.json --preview=30 --out=trailer/_capture/mk \
	&& cp trailer/_capture/userdata/Deckbuilder-RPG/dev_saves/trailer_rich_out.json trailer/fixtures/rich_collection.json \
	&& echo "  fixture written: rich_collection"

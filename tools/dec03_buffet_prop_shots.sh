#!/usr/bin/env bash
# Dec 3, Part A.6: close shots of the Buffet's silver and white painted props (cloche, cake stands, pots, flour sacks).
#   bash tools/dec03_buffet_prop_shots.sh before|after
cd "$(dirname "$0")/.." || exit 1
tag="${1:-after}"
for s in "banquet:36.5,66" "pots:57.5,76" "pastry:54.8,30.5" "flour:84.5,23.5"; do
	n=${s%%:*}; p=${s#*:}
	WAYWARD_TEST_SAVES=1 timeout 240 bash tools/shot.sh res://scenes/buffet_zone.tscn dec03_a6_${tag}_$n --pos=$p --dist=0.42 --nohud=true --noroamers=true --nopopups=true --jpg=true --wait=5 >/dev/null 2>&1
	cp _screenshots/dec03_a6_${tag}_$n.jpg docs/overnight_shots/dec03/a6_${tag}_$n.jpg
done
ls docs/overnight_shots/dec03/ | grep "a6_${tag}"

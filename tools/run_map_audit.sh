#!/usr/bin/env bash
# Map audit (Dec 26, Part C): writes each area's walk grid, map markers and painted-map rectangle to _screenshots/map_audit/<area>.json,
# then draws the check sheets (docs/art_review/maps/) and the D.N.A. layout overlay (docs/art_requests/refs/MAP-DNA-LAYOUT.png).
#   bash tools/run_map_audit.sh        Headless, under the save guard (test saves only).
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
"$GODOT" --headless --path . --import >/dev/null 2>&1
mkdir -p _screenshots/map_audit
out="$(pwd)/_screenshots/map_audit/stdout.log"
WAYWARD_TEST_SAVES=1 timeout 1800 "$GODOT" --headless ${GODOT_ARGS:-} --path . res://tools/map_audit_launcher.tscn --no-save > "$out" 2>&1
code=$?
grep -E "^map_audit:|SCRIPT ERROR" "$out"
if grep -q "SCRIPT ERROR" "$out"; then echo "map_audit: script errors found"; code=1; fi
[ $code -eq 0 ] && python tools/art/map_audit.py
exit $code

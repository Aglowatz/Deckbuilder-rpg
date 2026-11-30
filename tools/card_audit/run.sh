#!/usr/bin/env bash
# The card and mechanics audit (Nov 29 night, Part C): every card and token is played on a known board in both seats and checked
# against the expectation written from its text (tools/card_audit/expected/*.json); every keyword against the glossary; the AI
# takes a turn with each card.   bash tools/card_audit/run.sh [--only=<regex>] [--ai=false] [--seats=0]
# Output: _logs/card_audit/stdout.log, results.json; the table for docs/design/card_audit.md: python tools/card_audit/report.py
# Runs headless under SaveGuard (it touches no save at all).
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/../.."
if [ "$1" != "--noimport" ]; then "$GODOT" --headless --path . --import >/dev/null 2>&1; else shift; fi
mkdir -p _logs/card_audit
out="$(pwd)/_logs/card_audit/stdout.log"
WAYWARD_TEST_SAVES=1 timeout 1800 "$GODOT" --headless --path . res://tools/card_audit/card_audit_launcher.tscn --no-save -- "$@" > "$out" 2>&1
code=$?
# a script error is traced to the card that was running
awk '/^AUDIT /{card=$2} /SCRIPT ERROR|^ERROR: .*(Invalid|null instance|out of bounds)/{print "  SCRIPT ERROR during " card ": " $0}' "$out" | sort | uniq -c | head -40
grep -E "^  FAIL|^    |^card_audit:" "$out" | head -${AUDIT_LINES:-400}
if grep -q "SCRIPT ERROR" "$out"; then echo "card_audit: script errors found"; code=1; fi
exit $code

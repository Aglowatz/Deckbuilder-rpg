#!/usr/bin/env bash
# Debug-mesh probe (Dec 6, Part B): no debug or editor-only shape draws in the opening forest, Crosspath, the four zones or the
# Capital, before and after they are freed (the floating double cones of the Gainlands, a mesh with no material, a pure debug
# colour, a node named like a debug aid, the engine's debug drawing).   bash tools/run_debug_mesh_probe.sh
#   DEBUG_MESH_AREAS=beefcake,town to limit it; DEBUG_MESH_FREED=0 skips the freed pass.
# Report: _screenshots/debug_mesh_probe/report.md. Headless, under the save guard (test saves only).
CONSOLE="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
"$CONSOLE" --headless --path . --import >/dev/null 2>&1
mkdir -p _screenshots/debug_mesh_probe
out="$(pwd)/_screenshots/debug_mesh_probe/stdout.log"
WAYWARD_TEST_SAVES=1 timeout 2400 "$CONSOLE" --headless ${GODOT_ARGS:-} --path . res://tools/debug_mesh_probe_launcher.tscn --no-save > "$out" 2>&1
code=$?
grep -E "^debug_mesh_probe:|SCRIPT ERROR" "$out"
if grep -q "SCRIPT ERROR" "$out"; then echo "debug_mesh_probe: script errors found"; code=1; fi
exit $code

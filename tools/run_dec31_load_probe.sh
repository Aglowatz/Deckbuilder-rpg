#!/usr/bin/env bash
# Dec 31 (Part D): load times and first-open stutters, the way a player meets them (the real SceneManager in a window).
#   bash tools/run_dec31_load_probe.sh <run name>      COLD=1 clears the shader cache first (a cold start)
# Prints "load_probe:" lines; the log is _logs/dec31/load_probe_<run>.log. One Godot at a time; under the save guard.
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
run="${1:-run}"
mkdir -p _logs/dec31
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
if [ "${COLD:-0}" = "1" ]; then
  rm -rf "$APPDATA/Deckbuilder-RPG/shader_cache" "$APPDATA/Deckbuilder-RPG/vulkan"
  echo "load_probe: shader cache cleared (cold start)"
fi
LOAD_TIMING="${LOAD_TIMING:-}" timeout 900 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1920x1080 -s res://tools/dec31_load_probe.gd -- "--run=$run" > "_logs/dec31/load_probe_$run.log" 2>&1
code=$?
grep -E "^load_probe:|SCRIPT ERROR" "_logs/dec31/load_probe_$run.log" | head -60
exit $code

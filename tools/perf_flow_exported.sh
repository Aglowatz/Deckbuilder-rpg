#!/usr/bin/env bash
# Dec 5 night (Part C): a measuring play script (tools/perf_flow.gd: uncap / frames / loadtime) on an EXPORTED test pack, in a
# 1920x1080 window, under the save guard. The measuring code is copied beside the pack, so an older pack and a newer one are read
# by the same code. One Godot at a time.
#   bash tools/perf_flow_exported.sh <script.txt> <run_name> [quality 0|1|2] [limit seconds] [pck]
# Output: docs/perf/runs/<run_name>_flow.log (the driver's lines) and <run_name>_game.log (the game's output: the load_timing lines).
# PERF_EXE=builds/_export/TheWaywardPath.exe runs the pack with the exported (template) binary: what a player runs (the build cache
# then behaves as in the real export: baked results, and since Dec 5 night the build's own results in the user folder)
GODOT="${PERF_EXE:-/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe}"
cd "$(dirname "$0")/.."
root="$(pwd -W 2>/dev/null || pwd)"
script="$1"; name="${2:-flow}"; quality="${3:-1}"; limit="${4:-600}"; pck="${5:-$root/builds/_testpack/TheWaywardPath_test.pck}"
[ -f "$script" ] || { echo "usage: bash tools/perf_flow_exported.sh <script.txt> <run_name> [quality] [limit] [pck]"; exit 2; }
[ -f "$pck" ] || { echo "no pack at $pck (bash tools/export_test_pack.sh)"; exit 2; }
case "$script" in /*|[A-Za-z]:*) abs="$script" ;; *) abs="$root/$script" ;; esac
user_dir="$APPDATA/Deckbuilder-RPG"
export WAYWARD_TEST_SAVES=1
mkdir -p docs/perf/runs "$user_dir"
for f in settings.cfg boot_state.cfg; do [ -f "$user_dir/$f" ] && cp -f "$user_dir/$f" "$user_dir/$f.suite_backup"; done
printf "[video]\n\nquality=%s\n\n[meta]\n\nversion=2\n" "$quality" > "$user_dir/settings.cfg"
rm -f "$user_dir/boot_state.cfg"
run_dir="$(mktemp -d)"
mkdir -p "$run_dir/_screenshots" "$run_dir/tools"
cp -f tools/perf_flow.gd tools/perf_flow_launcher.gd tools/perf_flow_launcher.tscn "$run_dir/tools/"
out="$root/docs/perf/runs/${name}_game.log"
start=$(date +%s)
(cd "$run_dir" && WAYWARD_AS_EXPORT="${AS_EXPORT:-1}" LOAD_TIMING=1 timeout "$((limit + 60))" "$GODOT" --main-pack "$pck" --resolution "${PERF_RES:-1920x1080}" --rendering-driver d3d12 res://tools/perf_flow_launcher.tscn -- --no-save "--script=$abs" "--out=res://_screenshots/play/$name" "--limit=$limit" > "$out" 2>&1)
code=$?
[ -f "$run_dir/_screenshots/play/$name/play.log" ] && cp -f "$run_dir/_screenshots/play/$name/play.log" "docs/perf/runs/${name}_flow.log"
rm -rf "$run_dir"
for f in settings.cfg boot_state.cfg; do
	if [ -f "$user_dir/$f.suite_backup" ]; then mv -f "$user_dir/$f.suite_backup" "$user_dir/$f"; else rm -f "$user_dir/$f"; fi
done
echo "perf_flow_exported: $name exit=$code $(( $(date +%s) - start ))s"
grep -E "frames label=|loadtime |SCRIPT ERROR|play: done|time limit" "docs/perf/runs/${name}_flow.log" 2>/dev/null | cut -c1-330

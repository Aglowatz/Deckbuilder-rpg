#!/usr/bin/env bash
# Dec 6 (Part C): runs a tool scene of the exported TEST pack on a release TEMPLATE binary itself - the stock one or the custom
# one - the way a player's game starts: the binary finds the pack beside it by name. A release template refuses --main-pack, a
# scene path and -s, so the scene is chosen with an override.cfg beside the binary (project-setting overrides are a stock
# feature). Tool code that is not in the pack is read from tools/ beside the binary.
#   bash tools/run_on_template.sh <template.exe> <run_name> <scene> [limit seconds] [-- user args...]
#   env: TEMPLATE_DRIVER=d3d12|vulkan|opengl3 (default d3d12), TEMPLATE_RES=1920x1080, TEMPLATE_QUALITY=0|1|2 (default 1),
#        TEMPLATE_PCK=<pck> (default builds/_testpack/TheWaywardPath_test.pck), TEMPLATE_COPY="tools/a.gd tools/b.tscn" (loose
#        files copied beside the binary), LOAD_TIMING / WAYWARD_AS_EXPORT are passed through
# Output: _screenshots/template/<run_name>.log (the game's output) and whatever the tool wrote under _screenshots/ (copied to
# _screenshots/template/<run_name>/). Under the save guard; the player's settings.cfg and boot_state.cfg are put back after.
cd "$(dirname "$0")/.." || exit 2
root="$(pwd -W 2>/dev/null || pwd)"
exe="$1"; name="$2"; scene="$3"; limit="${4:-600}"
shift 4 2>/dev/null
[ "${1:-}" = "--" ] && shift
[ -f "$exe" ] && [ -n "$name" ] && [ -n "$scene" ] || { echo "usage: bash tools/run_on_template.sh <template.exe> <run_name> <scene> [limit] [-- user args]"; exit 2; }
pck="${TEMPLATE_PCK:-$root/builds/_testpack/TheWaywardPath_test.pck}"
[ -f "$pck" ] || { echo "no pack at $pck (bash tools/export_test_pack.sh)"; exit 2; }
user_dir="$APPDATA/Deckbuilder-RPG"
export WAYWARD_TEST_SAVES=1
mkdir -p "_screenshots/template/$name" "$user_dir"
for f in settings.cfg boot_state.cfg; do [ -f "$user_dir/$f" ] && cp -f "$user_dir/$f" "$user_dir/$f.suite_backup"; done
printf "[video]\n\nquality=%s\n\n[meta]\n\nversion=2\n" "${TEMPLATE_QUALITY:-1}" > "$user_dir/settings.cfg"
rm -f "$user_dir/boot_state.cfg"
# the run folder on the same drive as the pack, so the pack is a hard link (no 900 MB copy)
run_dir="$root/builds/_template_run_$$"
mkdir -p "$run_dir/_screenshots" "$run_dir/tools"
cp -f "$exe" "$run_dir/TheWaywardPath_test.exe"
cmd //c mklink //H "$(cygpath -w "$run_dir/TheWaywardPath_test.pck")" "$(cygpath -w "$pck")" > /dev/null || cp -f "$pck" "$run_dir/TheWaywardPath_test.pck"
printf '[application]\n\nrun/main_scene="%s"\n' "$scene" > "$run_dir/override.cfg"
for f in ${TEMPLATE_COPY:-}; do cp -f "$f" "$run_dir/tools/"; done
out="$root/_screenshots/template/$name.log"
start=$(date +%s)
# shellcheck disable=SC2086
(cd "$run_dir" && timeout "$((limit + 60))" ./TheWaywardPath_test.exe --resolution "${TEMPLATE_RES:-1920x1080}" --rendering-driver "${TEMPLATE_DRIVER:-d3d12}" ${TEMPLATE_ENGINE_ARGS:-} -- "$@" > "$out" 2>&1)
code=$?
cp -rf "$run_dir/_screenshots/." "_screenshots/template/$name/" 2>/dev/null
rm -f "$run_dir/TheWaywardPath_test.pck" "$run_dir/TheWaywardPath_test.exe" "$run_dir/override.cfg"
rm -rf "$run_dir"
for f in settings.cfg boot_state.cfg; do
	if [ -f "$user_dir/$f.suite_backup" ]; then mv -f "$user_dir/$f.suite_backup" "$user_dir/$f"; else rm -f "$user_dir/$f"; fi
done
echo "run_on_template: $name exit=$code $(( $(date +%s) - start ))s log=$out"
exit $code

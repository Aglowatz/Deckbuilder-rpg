#!/usr/bin/env bash
# Batch 25 (Dec 27): the whole import, one Godot at a time. See tools/art/batch25_import.py.
#   bash tools/art/batch25_import.sh
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/../.."
python tools/art/batch25_import.py || exit 1
echo "== key art";    bash tools/import_key_art.sh
echo "== zone kit";   bash tools/import_zone_kit.sh heap --only=DUMP-HERO-JUNK-MOUNTAIN,DUMP-HERO-THRONE-DUMPSTER,DUMP-PROP-TYRE,DUMP-TREE-BIRCH,DUMP-PROP-SCRAPPILE
echo "== opaque";     python tools/art/batch25_import.py --flatten
echo "== map";        python tools/art/batch25_import.py --map
node tools/apply_import_rules.js && "$GODOT" --headless --path . --import >/dev/null 2>&1
python tools/art/batch25_import.py --finish || exit 1
python tools/art/batch25_import.py --check

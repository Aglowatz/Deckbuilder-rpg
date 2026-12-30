#!/usr/bin/env bash
# Batch 26 (set up Dec 30): the whole import, one Godot at a time, once both pictures are in Pending Review/Batch 26.
# See tools/art/batch26_import.py.   bash tools/art/batch26_import.sh
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/../.."
python tools/art/batch26_import.py --ready || exit 1
python tools/art/batch26_import.py || exit 1          # stops here, with nothing changed, while the art is not there
echo "== key art";    bash tools/import_key_art.sh
echo "== opaque";     python tools/art/batch26_import.py --flatten
node tools/apply_import_rules.js && "$GODOT" --headless --path . --import >/dev/null 2>&1
python tools/art/batch26_import.py --finish || exit 1
python tools/art/batch26_import.py --check

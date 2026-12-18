"""Dec 17 night (the trailer generator): one picture per previewed shot, its frames side by side, for choosing shots by looking.
   python trailer/scripts/preview_sheet.py [shot ids...]   ->  trailer/_capture/preview/_sheet_<id>.jpg
Reads the JPGs that `node trailer/scripts/capture.mjs --preview=<n>` left in trailer/_capture/preview/."""
import glob
import os
import sys

from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "_capture", "preview")
COLS = 4
CELL = (480, 270)


def sheet(shot_id: str) -> str:
    frames = sorted(glob.glob(os.path.join(ROOT, f"{shot_id}_p*.jpg")))
    if not frames:
        return ""
    # at most 12 cells, spread over the shot
    if len(frames) > 12:
        step = (len(frames) - 1) / 11.0
        frames = [frames[round(i * step)] for i in range(12)]
    rows = (len(frames) + COLS - 1) // COLS
    out = Image.new("RGB", (COLS * CELL[0], rows * CELL[1]), (12, 10, 18))
    for index, path in enumerate(frames):
        cell = Image.open(path).resize(CELL)
        out.paste(cell, ((index % COLS) * CELL[0], (index // COLS) * CELL[1]))
    target = os.path.join(ROOT, f"_sheet_{shot_id}.jpg")
    out.save(target, quality=80)
    return target


if __name__ == "__main__":
    ids = sys.argv[1:]
    if not ids:
        ids = sorted({os.path.basename(p).rsplit("_p", 1)[0] for p in glob.glob(os.path.join(ROOT, "*_p*.jpg"))})
    for shot_id in ids:
        print(sheet(shot_id) or f"{shot_id}: no preview frames")

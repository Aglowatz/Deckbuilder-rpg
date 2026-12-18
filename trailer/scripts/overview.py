"""Dec 17 night (the trailer generator): several previewed shots on one picture, four frames each, to compare candidates.
    python trailer/scripts/overview.py <out name> <shot id> [<shot id> ...]     -> trailer/_capture/preview/_over_<out name>.jpg"""
import glob
import os
import sys

from PIL import Image, ImageDraw

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "_capture", "preview")
W, H, COLUMNS = 480, 270, 4
name, ids = sys.argv[1], sys.argv[2:]
sheet = Image.new("RGB", (W * COLUMNS, H * len(ids)))
draw = ImageDraw.Draw(sheet)
for row, shot in enumerate(ids):
    frames = sorted(glob.glob(os.path.join(ROOT, f"{shot}_p*.jpg")))
    if not frames:
        draw.text((6, row * H + 4), f"{shot}: no preview", fill=(255, 80, 80))
        continue
    for column in range(COLUMNS):
        frame = frames[int(column * (len(frames) - 1) / (COLUMNS - 1))]
        sheet.paste(Image.open(frame).resize((W, H)), (column * W, row * H))
        seconds = int(os.path.basename(frame).split("_p")[-1].split(".")[0]) / 60
        draw.text((column * W + 6, row * H + H - 16), f"{seconds:.1f} s", fill=(255, 255, 0))
    draw.text((6, row * H + 4), shot, fill=(255, 255, 0))
target = os.path.join(ROOT, f"_over_{name}.jpg")
sheet.save(target, quality=80)
print(target)

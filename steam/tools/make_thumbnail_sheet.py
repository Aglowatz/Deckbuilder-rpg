"""Steam kit, Part A3: every capsule variant at the sizes Steam really shows it, on Steam's dark page colour.

    python steam/tools/make_thumbnail_sheet.py      ->  steam/assets/thumbnail_check.jpg
"""
import glob
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ASSETS = os.path.join(ROOT, "steam", "assets")
ROWS = [
    ("small_capsule_*.png", [(120, 45), (184, 69), (231, 87), (462, 174)]),
    ("header_capsule_*.png", [(292, 136), (460, 215)]),
    ("main_capsule_*.png", [(616, 353)]),
    ("vertical_capsule*.png", [(374, 448)]),
    ("library_capsule.png", [(300, 450)]),
]


def main() -> None:
    try:
        font = ImageFont.truetype("arial.ttf", 15)
    except OSError:
        font = ImageFont.load_default()
    sheet = Image.new("RGB", (2000, 3400), (27, 40, 56))
    draw = ImageDraw.Draw(sheet)
    y = 12
    for pattern, sizes in ROWS:
        files = sorted(glob.glob(os.path.join(ASSETS, pattern)))
        if len(sizes) == 1 and len(files) > 1 or pattern.startswith(("vertical", "library")):
            # one size: the variants side by side
            x = 12
            tall = 0
            for path in files:
                size = sizes[0]
                draw.text((x, y), "%s at %dx%d" % (os.path.basename(path), size[0], size[1]), fill=(200, 210, 220), font=font)
                sheet.paste(Image.open(path).convert("RGB").resize(size, Image.LANCZOS), (x, y + 22))
                x += size[0] + 24
                tall = max(tall, size[1])
            y += tall + 46
            continue
        for path in files:
            x = 12
            draw.text((x, y), os.path.basename(path), fill=(200, 210, 220), font=font)
            tall = 0
            for size in sizes:
                draw.text((x, y + 20), "%dx%d" % size, fill=(140, 150, 160), font=font)
                sheet.paste(Image.open(path).convert("RGB").resize(size, Image.LANCZOS), (x, y + 40))
                x += size[0] + 24
                tall = max(tall, size[1])
            y += tall + 56
    sheet = sheet.crop((0, 0, 1900, y))
    sheet.save(os.path.join(ASSETS, "thumbnail_check.jpg"), quality=92)
    print("thumbnail_check.jpg %dx%d" % sheet.size)


if __name__ == "__main__":
    main()

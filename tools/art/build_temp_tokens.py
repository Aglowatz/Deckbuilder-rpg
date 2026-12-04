"""Dec 4 (Parts C6 and E2): stand-in pictures for three encounter tokens until Batch 23 paints them.
    python tools/art/build_temp_tokens.py
Writes assets/art/cards/TOK-BLASTDOOR.webp, TOK-SAFETYBAR.webp, TOK-GYMGOLEM.webp (768x1152, the token card art size), each built
from art already in the game. The painted ones replace these files under the same names; nothing else changes.
"""
import os
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageOps

ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
SIZE = (768, 1152)


def load(rel):
    return Image.open(os.path.join(ROOT, rel)).convert("RGB")


def cover(im, size=SIZE, focus=(0.5, 0.5)):
    return ImageOps.fit(im, size, Image.LANCZOS, centering=focus)


def tint(im, colour, amount):
    grey = ImageOps.grayscale(im)
    toned = ImageOps.colorize(grey, (8, 8, 12), colour)
    return Image.blend(im, toned, amount)


def vignette(im, strength=0.55):
    mask = Image.new("L", im.size, 0)
    draw = ImageDraw.Draw(mask)
    w, h = im.size
    draw.ellipse((-w * 0.25, -h * 0.15, w * 1.25, h * 1.15), fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(120))
    dark = ImageEnhance.Brightness(im).enhance(1.0 - strength)
    return Image.composite(im, dark, mask)


def blast_door():
    """A heavy riveted lab door: steel plates drawn over the Lab's battle board colours, with a hazard stripe and a wheel lock."""
    w, h = SIZE
    try:
        back = cover(load("assets/art/battleboards/BB-LAB.webp")).filter(ImageFilter.GaussianBlur(14))
    except Exception:
        back = Image.new("RGB", SIZE, (40, 52, 60))
    back = ImageEnhance.Brightness(tint(back, (150, 190, 200), 0.6)).enhance(0.55)
    draw = ImageDraw.Draw(back)
    left, top, right, bottom = 90, 110, w - 90, h - 90
    draw.rounded_rectangle((left - 26, top - 26, right + 26, bottom + 26), 36, fill=(34, 40, 46), outline=(16, 18, 22), width=8)
    for i in range(2):  # two leaves
        x0 = left + i * (right - left) // 2
        x1 = x0 + (right - left) // 2
        draw.rectangle((x0, top, x1, bottom), fill=(112 - i * 8, 126 - i * 8, 134 - i * 8), outline=(30, 34, 40), width=6)
        for y in range(top + 60, bottom - 20, 150):
            draw.line((x0 + 14, y, x1 - 14, y), fill=(70, 80, 88), width=5)
        for y in range(top + 26, bottom, 75):
            for x in (x0 + 26, x1 - 26):
                draw.ellipse((x - 9, y - 9, x + 9, y + 9), fill=(170, 182, 190), outline=(40, 46, 52), width=3)
    band = (h // 2 - 70, h // 2 + 70)
    draw.rectangle((left, band[0], right, band[1]), fill=(222, 178, 40), outline=(30, 30, 30), width=5)
    for x in range(left - 140, right, 70):
        draw.polygon([(x, band[1]), (x + 35, band[1]), (x + 175, band[0]), (x + 140, band[0])], fill=(28, 28, 30))
    draw.rectangle((left, band[0] - 6, right, band[0]), fill=(30, 30, 30))
    draw.rectangle((left, band[1], right, band[1] + 6), fill=(30, 30, 30))
    cx, cy, r = w // 2, h // 2, 96
    draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(60, 68, 76), outline=(18, 20, 24), width=8)
    draw.ellipse((cx - r + 26, cy - r + 26, cx + r - 26, cy + r - 26), outline=(190, 200, 208), width=14)
    for dx, dy in ((1, 0), (0, 1), (0.7, 0.7), (0.7, -0.7)):
        draw.line((cx - dx * (r - 30), cy - dy * (r - 30), cx + dx * (r - 30), cy + dy * (r - 30)), fill=(190, 200, 208), width=12)
    draw.ellipse((cx - 22, cy - 22, cx + 22, cy + 22), fill=(222, 178, 40), outline=(20, 20, 20), width=4)
    back = back.filter(ImageFilter.GaussianBlur(0.8))
    return vignette(back, 0.35)


def safety_bar():
    """The Squat Rack Sentinel's own picture, cropped to its rack, cooled to bare steel, with one bright bar across it."""
    im = cover(load("assets/art/bestiary/BST-SQUAT-RACK-SENTINEL.webp"), focus=(0.5, 0.35))
    im = ImageEnhance.Brightness(tint(im, (190, 200, 215), 0.55)).enhance(0.8)
    draw = ImageDraw.Draw(im)
    w, h = SIZE
    y = int(h * 0.56)
    draw.rounded_rectangle((40, y - 20, w - 40, y + 20), 18, fill=(214, 220, 228), outline=(30, 34, 40), width=5)
    draw.line((60, y - 8, w - 60, y - 8), fill=(250, 250, 252), width=4)
    for x in (70, w - 130):
        draw.rounded_rectangle((x, y - 62, x + 60, y + 62), 12, fill=(196, 60, 48), outline=(30, 20, 20), width=5)
    return vignette(im, 0.45)


def gym_golem():
    """The Protein Golem's picture, recast in cast iron."""
    im = cover(load("assets/art/cards/T-20.webp"))
    im = tint(im, (205, 205, 215), 0.72)
    im = ImageEnhance.Contrast(im).enhance(1.25)
    warm = Image.new("RGB", SIZE, (190, 70, 40))
    im = Image.blend(im, warm, 0.08)
    return vignette(im, 0.4)


def main():
    out = os.path.join(ROOT, "assets", "art", "cards")
    for name, make in (("TOK-BLASTDOOR", blast_door), ("TOK-SAFETYBAR", safety_bar), ("TOK-GYMGOLEM", gym_golem)):
        path = os.path.join(out, name + ".webp")
        make().save(path, "WEBP", quality=85, method=6)
        print("wrote", os.path.relpath(path, ROOT), os.path.getsize(path) // 1024, "KB")


if __name__ == "__main__":
    main()

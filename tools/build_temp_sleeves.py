"""Dec 3 sleeves (Part A.5): the TEMPORARY art of the six unlockable card sleeves, built from art already in the game until the
painted ones arrive (docs/art/batch23.csv, UI-SLEEVE-*). Each is an existing painted card back, shifted to its own colours, with a
new medallion in the middle: the freed leader's face, or the place's emblem. Same canvas as UI-CARDBACK-* (683x1024).

    python tools/build_temp_sleeves.py            # writes assets/art/ui/UI-SLEEVE-*.webp (only the ones not painted yet)
    python tools/build_temp_sleeves.py --force    # rebuilds all six
    python tools/build_temp_sleeves.py --sheet=<file.jpg>   # also a contact sheet

A painted sleeve imported later (import UI art) simply replaces the file of the same id; `data/sleeves/temp_sleeves.txt` lists
the ids that are still temporary (this script keeps it up to date) so the game and the art list know which are stand-ins.
"""
import colorsys
import os
import sys

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
UI = os.path.join(ROOT, "assets", "art", "ui")
PORTRAITS = os.path.join(ROOT, "assets", "art", "portraits")
ICONS = os.path.join(ROOT, "assets", "art", "icons")
TEMP_LIST = os.path.join(ROOT, "data", "sleeves", "temp_sleeves.txt")
SIZE = (683, 1024)
CENTRE = (341, 512)
MEDALLION = 168  # radius of the new medallion, rim included (the painted one is about 150)
GOLD_HUE = (20, 34)  # the gold trim of the painted backs, in PIL's 0-255 hue (about 28 to 48 degrees)

# id: (base back, hue shift in turns, saturation, brightness, medallion source, crop centre, crop radius, rim colour, field colour)
SLEEVES = {
    "UI-SLEEVE-FLEX": ("UI-CARDBACK-B", -0.03, 1.05, 0.72, ("portrait", "NPC-FLEX"), (272, 146), 142, (224, 172, 70), (96, 24, 22)),
    "UI-SLEEVE-ESCOFFINA": ("UI-CARDBACK-G", 0.53, 0.85, 0.82, ("portrait", "NPC-ESCOFFINA"), (268, 150), 150, (230, 184, 90), (22, 52, 96)),
    "UI-SLEEVE-AGNES": ("UI-CARDBACK-N", -0.03, 0.85, 0.66, ("portrait", "NPC-AGNES"), (262, 150), 150, (196, 200, 216), (40, 26, 66)),
    "UI-SLEEVE-COMPOSTELLA": ("UI-CARDBACK-R", 0.05, 0.95, 0.74, ("portrait", "NPC-COMPOSTELLA"), (250, 170), 156, (220, 176, 76), (20, 54, 34)),
    # Dec 4 (Part A2): the arena's sleeve shows its walrus host, Announcer Grand Bellows; the Shuffle House's shows Octavia Eightfold
    "UI-SLEEVE-CLASHATORIUM": ("UI-CARDBACK-C", 0.0, 0.25, 0.80, ("portrait", "NPC-BELLOWS"), (280, 190), 150, (236, 194, 96), (110, 30, 26)),
    "UI-SLEEVE-SHUFFLEHOUSE": ("UI-CARDBACK-N", 0.13, 1.0, 0.82, ("portrait", "NPC-OCTAVIA"), (184, 176), 140, (240, 200, 104), (70, 22, 60)),
    # Dec 4 (Part A4): Primm, ivory and gold
    "UI-SLEEVE-PRIMM": ("UI-CARDBACK-C", 0.0, 0.12, 1.0, ("portrait", "NPC-PRIMM"), (268, 124), 116, (246, 214, 120), (232, 226, 208)),
}

CARDS = os.path.join(ROOT, "assets", "art", "cards")
# Dec 4 (Part A3): the Full Art sleeves - the character edge to edge, a thin ornamental border. id: (source folder, file, field
# colour behind a cut-out, zoom, vertical focus 0..1, border colour)
FULL_ART = {
    "UI-SLEEVE-FLEX-FULL": (CARDS, "T-15", None, 1.0, 0.5, (224, 172, 70)),
    "UI-SLEEVE-ESCOFFINA-FULL": (CARDS, "G-33", None, 1.0, 0.5, (230, 184, 90)),
    "UI-SLEEVE-AGNES-FULL": (PORTRAITS, "NPC-AGNES", ((58, 36, 92), (18, 12, 34)), 1.0, 0.5, (196, 200, 216)),
    "UI-SLEEVE-COMPOSTELLA-FULL": (CARDS, "R-33", None, 1.0, 0.5, (220, 176, 76)),
    "UI-SLEEVE-CLASHATORIUM-FULL": (CARDS, "C-36", None, 1.0, 0.5, (236, 194, 96)),
    "UI-SLEEVE-SHUFFLEHOUSE-FULL": (CARDS, "P4-04", None, 1.0, 0.5, (240, 200, 104)),
    "UI-SLEEVE-PRIMM-FULL": (PORTRAITS, "CUT-PRIMM", ((236, 228, 206), (150, 132, 96)), 1.0, 0.5, (246, 214, 120)),
}
SPECIAL = ("UI-SLEEVE-PRISMATIC", "UI-SLEEVE-PATHOLOGY")
ALL_IDS = list(SLEEVES) + list(FULL_ART) + list(SPECIAL)


def thin_border(image, colour):
    """A thin ornamental border: a dark hairline, a gold line, a second fine line inside, and four small corner diamonds."""
    draw = ImageDraw.Draw(image)
    w, h = image.size
    dark = (22, 14, 12)
    draw.rectangle((0, 0, w - 1, h - 1), outline=dark, width=5)
    draw.rectangle((5, 5, w - 6, h - 6), outline=colour, width=7)
    draw.rectangle((12, 12, w - 13, h - 13), outline=dark, width=2)
    draw.rectangle((22, 22, w - 23, h - 23), outline=colour, width=2)
    for cx, cy in ((22, 22), (w - 23, 22), (22, h - 23), (w - 23, h - 23)):
        draw.polygon([(cx, cy - 15), (cx + 15, cy), (cx, cy + 15), (cx - 15, cy)], fill=colour, outline=dark)
    return image


def build_full(sleeve_id):
    folder, name, field, zoom, focus, colour = FULL_ART[sleeve_id]
    source = Image.open(os.path.join(folder, name + ".webp")).convert("RGBA")
    back = Image.new("RGBA", SIZE, (0, 0, 0, 255))
    if field is not None:
        top, bottom = field
        gradient = Image.new("RGB", (1, SIZE[1]))
        for y in range(SIZE[1]):
            k = y / float(SIZE[1] - 1)
            gradient.putpixel((0, y), tuple(int(top[i] + (bottom[i] - top[i]) * k) for i in range(3)))
        back = gradient.resize(SIZE).convert("RGBA")
        glow = Image.new("RGBA", SIZE, (0, 0, 0, 0))
        ImageDraw.Draw(glow).ellipse((60, 80, SIZE[0] - 60, SIZE[1] - 260), fill=(255, 255, 255, 70))
        back.alpha_composite(glow.filter(ImageFilter.GaussianBlur(90)))
    scale = max(SIZE[0] / float(source.size[0]), SIZE[1] / float(source.size[1])) * zoom
    scaled = source.resize((int(source.size[0] * scale + 0.5), int(source.size[1] * scale + 0.5)), Image.LANCZOS)
    left = (scaled.size[0] - SIZE[0]) // 2
    top_px = int((scaled.size[1] - SIZE[1]) * focus)
    back.alpha_composite(scaled.crop((left, top_px, left + SIZE[0], top_px + SIZE[1])))
    return thin_border(back.convert("RGB"), colour)


def build_prismatic():
    """Four Paths at once: the four painted Path backs as four diagonal quarters that melt into each other, the Pathless back's
    medallion in the middle, and a light prismatic wash over it all."""
    names = ["UI-CARDBACK-B", "UI-CARDBACK-G", "UI-CARDBACK-R", "UI-CARDBACK-N"]
    backs = [Image.open(os.path.join(UI, name + ".webp")).convert("RGB").resize(SIZE, Image.LANCZOS) for name in names]
    w, h = SIZE
    out = backs[0].copy()
    for index, corner in enumerate(((0, 0), (w, 0), (0, h), (w, h))):
        mask = Image.new("L", SIZE, 0)
        cx, cy = corner
        ImageDraw.Draw(mask).rectangle((min(cx, w // 2), min(cy, h // 2), max(cx, w // 2), max(cy, h // 2)), fill=255)
        out = Image.composite(backs[index], out, mask.filter(ImageFilter.GaussianBlur(46)))
    centre = Image.open(os.path.join(UI, "UI-CARDBACK-C.webp")).convert("RGB").resize(SIZE, Image.LANCZOS)
    ring = Image.new("L", SIZE, 0)
    ImageDraw.Draw(ring).ellipse((CENTRE[0] - 176, CENTRE[1] - 176, CENTRE[0] + 176, CENTRE[1] + 176), fill=255)
    out = Image.composite(centre, out, ring.filter(ImageFilter.GaussianBlur(5)))
    wash = Image.new("RGB", SIZE)
    pixels = wash.load()
    for y in range(h):
        for x in range(w):
            r, g, b = colorsys.hsv_to_rgb(((x + y * 0.6) / float(w * 1.3)) % 1.0, 0.55, 1.0)
            pixels[x, y] = (int(r * 255), int(g * 255), int(b * 255))
    out = Image.blend(out, ImageChops.screen(out, wash), 0.22)
    return ImageEnhance.Contrast(out).enhance(1.05)


def build_pathology():
    """Shiny, colourful and special: the Pathless back turned to mother-of-pearl - its hue runs through the whole rainbow along the
    diagonal, bright and saturated, with the gold trim kept. The game adds a moving shimmer on top (ui/shaders/sleeve_shimmer)."""
    base = Image.open(os.path.join(UI, "UI-CARDBACK-C.webp")).convert("RGB").resize(SIZE, Image.LANCZOS)
    w, h = SIZE
    grey = ImageEnhance.Contrast(base.convert("L")).enhance(1.25)
    rainbow = Image.new("RGB", SIZE)
    pixels = rainbow.load()
    values = grey.load()
    for y in range(h):
        for x in range(w):
            turn = ((x * 1.0 + y * 0.75) / float(w) * 0.9 + 0.55) % 1.0
            v = values[x, y] / 255.0
            r, g, b = colorsys.hsv_to_rgb(turn, 0.62 - 0.25 * v, min(1.0, 0.22 + v * 1.05))
            pixels[x, y] = (int(r * 255), int(g * 255), int(b * 255))
    hsv = base.convert("HSV")
    hh, ss, vv = hsv.split()
    gold = hh.point(lambda value: 255 if GOLD_HUE[0] <= value <= GOLD_HUE[1] else 0)
    gold = ImageChops.multiply(gold, ss.point(lambda value: 255 if value >= 95 else 0))
    gold = ImageChops.multiply(gold, vv.point(lambda value: 255 if value >= 120 else 0)).filter(ImageFilter.GaussianBlur(1.2))
    silver = ImageEnhance.Brightness(ImageEnhance.Color(base).enhance(0.25)).enhance(1.25)
    out = Image.composite(silver, rainbow, gold)
    sheen = Image.new("L", SIZE, 0)
    ImageDraw.Draw(sheen).polygon([(w * 0.1, 0), (w * 0.42, 0), (w * 0.9, h), (w * 0.58, h)], fill=70)
    white = Image.new("RGB", SIZE, (255, 255, 255))
    return Image.composite(white, out, sheen.filter(ImageFilter.GaussianBlur(60)))


def shifted(image, hue, saturation, brightness):
    """The back in another colour family: hue turned, saturation and brightness scaled - but the gold trim stays gold (pixels whose
    hue is in the gold band and that are saturated and light are only dimmed), so every sleeve keeps the frame of the family."""
    hsv = image.convert("HSV")
    h, s, v = hsv.split()
    gold = h.point(lambda value: 255 if GOLD_HUE[0] <= value <= GOLD_HUE[1] else 0)
    gold = ImageChops.multiply(gold, s.point(lambda value: 255 if value >= 95 else 0))
    gold = ImageChops.multiply(gold, v.point(lambda value: 255 if value >= 120 else 0)).filter(ImageFilter.GaussianBlur(1.2))
    turned_h = h.point(lambda value: int((value + hue * 255.0) % 256))
    turned_s = s.point(lambda value: int(max(0, min(255, value * saturation))))
    dim_v = v.point(lambda value: int(max(0, min(255, value * brightness))))
    turned = Image.merge("HSV", (turned_h, turned_s, dim_v)).convert("RGB")
    kept = Image.merge("HSV", (h, s, v.point(lambda value: int(max(0, min(255, value * min(1.0, brightness + 0.12))))))).convert("RGB")
    return Image.composite(kept, turned, gold)


def disc(radius, colour):
    side = radius * 2
    scale = 4
    big = Image.new("L", (side * scale, side * scale), 0)
    ImageDraw.Draw(big).ellipse((0, 0, side * scale - 1, side * scale - 1), fill=255)
    mask = big.resize((side, side), Image.LANCZOS)
    layer = Image.new("RGBA", (side, side), colour + (255,))
    layer.putalpha(mask)
    return layer


def medallion(kind, name, crop_centre, crop_radius, rim, field):
    """A round medallion: a dark rim, a metal rim, a coloured field, and the face or the emblem in it."""
    radius = MEDALLION
    out = Image.new("RGBA", (radius * 2, radius * 2), (0, 0, 0, 0))
    out.alpha_composite(disc(radius, (26, 16, 12)))
    metal = disc(radius - 5, rim)
    out.alpha_composite(metal, (5, 5))
    shade = disc(radius - 11, tuple(int(value * 0.55) for value in rim))
    out.alpha_composite(shade, (11, 11))
    lit = disc(radius - 14, rim)
    out.alpha_composite(lit, (14, 14))
    out.alpha_composite(disc(radius - 22, (26, 16, 12)), (22, 22))
    inner = radius - 26
    field_disc = disc(inner, field)
    # a soft light from above on the field, so it reads as enamel and not as a flat hole
    glow = Image.new("RGBA", (inner * 2, inner * 2), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse((inner * 0.2, -inner * 0.5, inner * 1.8, inner * 1.2), fill=(255, 255, 255, 46))
    glow = glow.filter(ImageFilter.GaussianBlur(inner * 0.25))
    field_disc.alpha_composite(Image.composite(glow, Image.new("RGBA", glow.size, (0, 0, 0, 0)), field_disc.getchannel("A")))
    folder = PORTRAITS if kind == "portrait" else ICONS
    source = Image.open(os.path.join(folder, name + ".webp")).convert("RGBA")
    box = (crop_centre[0] - crop_radius, crop_centre[1] - crop_radius, crop_centre[0] + crop_radius, crop_centre[1] + crop_radius)
    face = source.crop(box).resize((inner * 2, inner * 2), Image.LANCZOS)
    field_disc.alpha_composite(face)
    field_disc.putalpha(disc(inner, (0, 0, 0)).getchannel("A"))
    out.alpha_composite(field_disc, (26, 26))
    return out


def build(sleeve_id):
    if sleeve_id in FULL_ART:
        return build_full(sleeve_id)
    if sleeve_id == "UI-SLEEVE-PRISMATIC":
        return build_prismatic()
    if sleeve_id == "UI-SLEEVE-PATHOLOGY":
        return build_pathology()
    base_id, hue, saturation, brightness, source, crop_centre, crop_radius, rim, field = SLEEVES[sleeve_id]
    base = Image.open(os.path.join(UI, base_id + ".webp")).convert("RGB").resize(SIZE, Image.LANCZOS)
    back = shifted(base, hue, saturation, brightness)
    back = ImageEnhance.Contrast(back).enhance(1.06).convert("RGBA")
    shadow = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    radius = MEDALLION + 10
    ImageDraw.Draw(shadow).ellipse((CENTRE[0] - radius, CENTRE[1] - radius + 6, CENTRE[0] + radius, CENTRE[1] + radius + 6), fill=(0, 0, 0, 150))
    back.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(9)))
    back.alpha_composite(medallion(source[0], source[1], crop_centre, crop_radius, rim, field), (CENTRE[0] - MEDALLION, CENTRE[1] - MEDALLION))
    return back.convert("RGB")


def main():
    force = "--force" in sys.argv
    sheet_path = ""
    for arg in sys.argv[1:]:
        if arg.startswith("--sheet="):
            sheet_path = arg.split("=", 1)[1]
    still_temp = set()
    if os.path.exists(TEMP_LIST):
        still_temp = set(line.strip() for line in open(TEMP_LIST, encoding="utf-8") if line.strip() and not line.startswith("#"))
    built = []
    only = [arg.split("=", 1)[1] for arg in sys.argv[1:] if arg.startswith("--only=")]
    for sleeve_id in ALL_IDS:
        if only and sleeve_id not in only:
            continue
        target = os.path.join(UI, sleeve_id + ".webp")
        painted = os.path.exists(target) and sleeve_id not in still_temp
        if painted and not force:
            print("%s: painted art is in place, left alone" % sleeve_id)
            continue
        build(sleeve_id).save(target, "WEBP", quality=92, method=6)
        still_temp.add(sleeve_id)
        built.append(sleeve_id)
        print("%s: built (%d KB)" % (sleeve_id, os.path.getsize(target) // 1024))
    os.makedirs(os.path.dirname(TEMP_LIST), exist_ok=True)
    with open(TEMP_LIST, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("# Card sleeves whose art is still the temporary one built by tools/build_temp_sleeves.py (one id per line).\n")
        handle.write("# Remove a line when its painted image (docs/art/batch23.csv) has been imported.\n")
        for sleeve_id in sorted(still_temp):
            handle.write(sleeve_id + "\n")
    if sheet_path:
        ids = list(ALL_IDS)
        sheet = Image.new("RGB", (len(ids) * 180 + 10, 270 + 110), (24, 22, 30))
        for index, sleeve_id in enumerate(ids):
            image = Image.open(os.path.join(UI, sleeve_id + ".webp")).convert("RGB")
            sheet.paste(image.resize((170, 255), Image.LANCZOS), (10 + index * 180, 10))
            sheet.paste(image.resize((54, 81), Image.LANCZOS), (10 + index * 180, 280))  # the size of the back on the draw pile
        sheet.save(sheet_path, quality=88)
        print("sheet: %s" % sheet_path)


main()

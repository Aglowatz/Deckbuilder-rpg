"""Dec 26 (Part C): check sheets for the painted area maps, and the D.N.A.'s layout overlay.

Reads _screenshots/map_audit/<area>.json (bash tools/run_map_audit.sh) and writes
  docs/art_review/maps/<area>_check.jpg   the painting with the real walkable outline (cyan) and every map marker (numbered), beside
                                         the plain plan of the walk grid with the same markers
  docs/art_requests/refs/MAP-DNA-LAYOUT.png   the D.N.A.'s real floor plan from above with labelled areas (a reference for the painter)
"""
import json
import os
import sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
DATA = os.path.join(ROOT, "_screenshots", "map_audit")
OUT = os.path.join(ROOT, "docs", "art_review", "maps")
REFS = os.path.join(ROOT, "docs", "art_requests", "refs")
NAMES = {"town": "Crosspath", "beefcake": "The Gainlands", "gourmand": "The Endless Buffet", "necrocrat": "The D.N.A.", "refusemancer": "The Verdant Dump", "final": "The Capital"}
SIZE = 1400


def font(size):
    for name in ("arialbd.ttf", "arial.ttf", "DejaVuSans-Bold.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default()


def load(area):
    with open(os.path.join(DATA, area + ".json"), encoding="utf-8") as handle:
        return json.load(handle)


def to_px(data, rect, x, z, size):
    return ((x - rect[0]) / rect[2] * size, (z - rect[1]) / rect[3] * size)


def draw_outline(draw, data, rect, size, color, width=2):
    rows = data["rows"]
    step = data["step"]
    for r in range(data["h"]):
        for c in range(data["w"]):
            if rows[r][c] != "2":
                continue
            x = data["x0"] + (c - 0.5) * step
            z = data["z0"] + (r - 0.5) * step
            a = to_px(data, rect, x, z, size)
            b = to_px(data, rect, x + step, z + step, size)
            if r == 0 or rows[r - 1][c] != "2":
                draw.line([a[0], a[1], b[0], a[1]], fill=color, width=width)
            if r == data["h"] - 1 or rows[r + 1][c] != "2":
                draw.line([a[0], b[1], b[0], b[1]], fill=color, width=width)
            if c == 0 or rows[r][c - 1] != "2":
                draw.line([a[0], a[1], a[0], b[1]], fill=color, width=width)
            if c == data["w"] - 1 or rows[r][c + 1] != "2":
                draw.line([b[0], a[1], b[0], b[1]], fill=color, width=width)


def draw_plan(data, rect, size, walk=(222, 214, 190), land=(150, 150, 140), void=(52, 58, 70)):
    image = Image.new("RGB", (size, size), void)
    draw = ImageDraw.Draw(image)
    rows = data["rows"]
    step = data["step"]
    for r in range(data["h"]):
        for c in range(data["w"]):
            kind = rows[r][c]
            if kind == "0":
                continue
            x = data["x0"] + (c - 0.5) * step
            z = data["z0"] + (r - 0.5) * step
            a = to_px(data, rect, x, z, size)
            b = to_px(data, rect, x + step, z + step, size)
            draw.rectangle([a[0], a[1], b[0] + 1, b[1] + 1], fill=walk if kind == "2" else land)
    return image


def markers(data):
    seen = []
    for poi in data["pois"]:
        label = poi["label"] or poi["kind"].replace("_", " ").title()
        seen.append((label, poi["kind"], poi["x"], poi["z"]))
    return seen


def draw_markers(draw, data, rect, size, items, small):
    for index, (label, kind, x, z) in enumerate(items):
        p = to_px(data, rect, x, z, size)
        draw.ellipse([p[0] - 11, p[1] - 11, p[0] + 11, p[1] + 11], fill=(200, 30, 30), outline=(255, 255, 255), width=2)
        text = str(index + 1)
        box = draw.textbbox((0, 0), text, font=small)
        draw.text((p[0] - (box[2] - box[0]) / 2, p[1] - (box[3] - box[1]) / 2 - 2), text, fill=(255, 255, 255), font=small)


def check_sheet(area):
    data = load(area)
    painted = data["painted"]
    if not painted:
        return
    rect = (painted["x"], painted["z"], painted["w"], painted["h"])
    path = os.path.join(ROOT, painted["path"].replace("res://", ""))
    picture = Image.open(path).convert("RGB").resize((SIZE, SIZE), Image.LANCZOS)
    draw = ImageDraw.Draw(picture, "RGBA")
    draw_outline(draw, data, rect, SIZE, (0, 235, 255, 230), 2)
    small = font(14)
    items = markers(data)
    draw_markers(draw, data, rect, SIZE, items, small)
    plan = draw_plan(data, rect, SIZE)
    draw_markers(ImageDraw.Draw(plan), data, rect, SIZE, items, small)
    legend_w = 560
    sheet = Image.new("RGB", (SIZE * 2 + legend_w + 30, SIZE + 60), (24, 22, 30))
    sheet.paste(picture, (0, 60))
    sheet.paste(plan, (SIZE + 10, 60))
    sd = ImageDraw.Draw(sheet)
    sd.text((12, 14), "%s: the painted map with the real walkable outline (cyan) and the map markers" % NAMES[area], fill=(255, 255, 255), font=font(26))
    sd.text((SIZE + 22, 14), "The walk grid (pale = the hero can stand there)", fill=(255, 255, 255), font=font(26))
    y = 66
    for index, (label, kind, x, z) in enumerate(items):
        sd.text((SIZE * 2 + 24, y), "%d  %s" % (index + 1, label[:52]), fill=(240, 236, 220), font=font(17))
        y += 22
        if y > SIZE + 30:
            break
    os.makedirs(OUT, exist_ok=True)
    sheet.save(os.path.join(OUT, area + "_check.jpg"), quality=86)
    print("map_audit.py: %s_check.jpg (%d markers)" % (area, len(items)))


ROOM_COLORS = {"lobby": (214, 208, 196), "breakroom": (206, 190, 150), "farm_a": (120, 134, 150), "farm_b": (120, 134, 150), "mail": (196, 200, 204), "maze": (150, 150, 146),
               "bank": (190, 196, 206), "records": (138, 138, 140), "exec": (120, 44, 52)}
ROOM_NOTES = {
    "lobby": "THE LOBBY\nfront desk (Agnes Overdue), take-a-number machine,\nwaiting benches, queue ropes",
    "breakroom": "THE BREAKROOM\ncoffee machine, tables, vending,\ntime clock (safe room)",
    "farm_a": "CUBICLE FARM A\nrows of grey cubicles, desks, lamps",
    "farm_b": "CUBICLE FARM B\nrows of grey cubicles, desks, lamps",
    "mail": "THE MAIL ROOM\nsorting desks, pigeonholes, parcels,\nthe Filing Terminal",
    "maze": "THE FILING DEPARTMENT\na maze of tall filing cabinets",
    "bank": "THE ELEVATOR BANK\nlift doors (down to the\nWaiting Room of Eternity)",
    "records": "THE RECORDS BASEMENT\nshelves of ledgers and boxes",
    "exec": "THE EXECUTIVE FLOOR\ndark marble, red carpet up the middle,\nthe Stamp of Approval",
}


def dna_layout():
    data = load("necrocrat")
    painted = data["painted"]
    rect = (painted["x"], painted["z"], painted["w"], painted["h"])
    size = 2048
    image = draw_plan(data, rect, size, walk=(232, 228, 214), land=(176, 172, 160), void=(244, 240, 228))
    draw = ImageDraw.Draw(image, "RGBA")
    for room in data["rooms"]:
        a = to_px(data, rect, room["x"], room["z"], size)
        b = to_px(data, rect, room["x"] + room["w"], room["z"] + room["h"], size)
        color = ROOM_COLORS.get(room["id"], (200, 200, 200))
        draw.rectangle([a[0], a[1], b[0], b[1]], fill=color + (150,), outline=(40, 40, 50, 255), width=5)
    draw_outline(draw, data, rect, size, (30, 30, 40, 255), 2)
    big = font(30)
    mid = font(22)
    # the building's one axis (DnaLayout): the red runner from the entrance gate up to the stair of the Hall of Final Approvals,
    # the Hall itself beyond the north edge, the causeway and gate at the south
    c0 = to_px(data, rect, 45.5 - 1.1, 1.45, size)
    c1 = to_px(data, rect, 45.5 + 1.1, 60.5, size)
    draw.rectangle([c0[0], c0[1], c1[0], c1[1]], fill=(170, 24, 30, 170), outline=(110, 10, 16, 255), width=2)
    h0 = to_px(data, rect, 45.5 - 32.0, -18.2 - 12.0, size)
    h1 = to_px(data, rect, 45.5 + 32.0, -18.2 + 12.0, size)
    draw.rectangle([h0[0], max(h0[1], 6), h1[0], h1[1]], fill=(70, 74, 96, 215), outline=(20, 20, 30, 255), width=6)
    draw.text((h0[0] + 16, max(h0[1], 6) + 12), "THE HALL OF FINAL APPROVALS (a huge grey government hall; its stair comes down to the Executive Floor)", fill=(255, 255, 255), font=font(26))
    s0 = to_px(data, rect, 45.5 - 5.0, -6.2, size)
    s1 = to_px(data, rect, 45.5 + 5.0, 1.45, size)
    draw.rectangle([s0[0], s0[1], s1[0], s1[1]], fill=(150, 150, 160, 220), outline=(20, 20, 30, 255), width=3)
    draw.text((s1[0] + 10, s0[1] + 30), "stair", fill=(20, 20, 30), font=mid, stroke_width=3, stroke_fill=(255, 255, 255))
    g = to_px(data, rect, 26.0, 62.5, size)
    draw.text((g[0], g[1]), "THE WAY IN: a stone causeway\nfrom the south and the entrance gate", fill=(20, 20, 30), font=mid, stroke_width=3, stroke_fill=(255, 255, 255))
    r = to_px(data, rect, 47.2, 44.0, size)
    draw.text((r[0], r[1]), "red carpet runner,\ngate to Hall", fill=(120, 10, 16), font=mid, stroke_width=3, stroke_fill=(255, 255, 255))
    for room in data["rooms"]:
        a = to_px(data, rect, room["x"], room["z"], size)
        note = ROOM_NOTES.get(room["id"], room["title"].upper())
        lines = note.split("\n")
        draw.text((a[0] + 12, a[1] + 10), lines[0], fill=(255, 255, 255) if room["id"] == "exec" else (20, 20, 30), font=big, stroke_width=3,
                  stroke_fill=(60, 10, 14) if room["id"] == "exec" else (255, 255, 255))
        for i, line in enumerate(lines[1:]):
            draw.text((a[0] + 12, a[1] + 50 + i * 26), line, fill=(20, 20, 30), font=mid, stroke_width=3, stroke_fill=(255, 255, 255))
    # the places a player looks for, from the game's own map markers and spots
    wanted = {}
    for poi in data["pois"]:
        # fixed places only: a quest's pointer ("Take a Number: ...") moves with the story and is no part of the building
        if poi["label"] and ": " not in poi["label"] and " via " not in poi["label"]:
            wanted[poi["label"]] = (poi["x"], poi["z"])
    for spot in data["spots"]:
        if spot["title"] and spot["title"] not in wanted and spot["id"] in ("shrine", "quiz", "puzzle", "mini_dungeon", "main_dungeon", "heal", "vendor", "exit", "station", "matching", "coffee"):
            wanted[spot["title"]] = (spot["x"], spot["z"])
    numbered = sorted(wanted.items(), key=lambda item: (item[1][1], item[1][0]))
    small = font(20)
    for index, (label, (x, z)) in enumerate(numbered):
        p = to_px(data, rect, x, z, size)
        draw.ellipse([p[0] - 17, p[1] - 17, p[0] + 17, p[1] + 17], fill=(200, 30, 30, 255), outline=(255, 255, 255, 255), width=3)
        text = str(index + 1)
        box = draw.textbbox((0, 0), text, font=small)
        draw.text((p[0] - (box[2] - box[0]) / 2, p[1] - (box[3] - box[1]) / 2 - 3), text, fill=(255, 255, 255), font=small)
    # the key, in the empty lower corner
    key_x, key_y = 1350, 1340
    draw.rectangle([key_x - 14, key_y - 54, size - 16, key_y + 30 * len(numbered) + 16], fill=(255, 255, 255, 235), outline=(40, 40, 50, 255), width=3)
    draw.text((key_x, key_y - 44), "MAP-DNA-LAYOUT: where things are (north is up)", fill=(20, 20, 30), font=font(26))
    for index, (label, _) in enumerate(numbered):
        draw.text((key_x, key_y + index * 30), "%d  %s" % (index + 1, label[:58]), fill=(20, 20, 30), font=mid)
    os.makedirs(REFS, exist_ok=True)
    image.save(os.path.join(REFS, "MAP-DNA-LAYOUT.png"))
    print("map_audit.py: MAP-DNA-LAYOUT.png (%d rooms, %d places)" % (len(data["rooms"]), len(numbered)))


if __name__ == "__main__":
    for area_id in NAMES:
        if os.path.exists(os.path.join(DATA, area_id + ".json")):
            check_sheet(area_id)
    if os.path.exists(os.path.join(DATA, "necrocrat.json")):
        dna_layout()

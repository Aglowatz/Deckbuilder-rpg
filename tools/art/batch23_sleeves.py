"""Dec 3 sleeves (Part A.6): the art request for the six painted card sleeves. Writes docs/art/batch23.csv (the six UI-SLEEVE-* rows; rows
already there for other ids are kept) and copies the references as small JPGs (under 1 MB each) into the Drive folder
"Batch 23 Refs" (a new folder; nothing else on the Drive is touched).

    python tools/art/batch23_sleeves.py            # the CSV and the references
    python tools/art/batch23_sleeves.py --no-refs  # the CSV only
"""
import csv
import io
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CSV_PATH = os.path.join(ROOT, "docs", "art", "batch23.csv")
REFS = r"G:\My Drive\Card Game Art\Batch 23 Refs"
HEADER = ["id", "asset", "approved file (G:/My Drive/Card Game Art/...)", "size asked", "in-game use", "replaces", "status", "description", "references"]
SIZE = "1024x1536 PNG, opaque, the full canvas (no transparent corners, no border outside the frame)"
LAYOUT = ("A card back in the family of the six existing ones (UI-CARDBACK-*): the same size, upright 2:3, perfectly symmetrical left to right "
          "and top to bottom except for the medallion's picture, a carved gold frame with corner flourishes, a pale parchment ring, and ONE "
          "round medallion in the exact middle (about 30 % of the card's width). No text, no letters, no numbers, no card name. It is seen "
          "very small (54x81 px on the draw pile), so the medallion must read as a clear shape and the field as one strong colour.")
USE = ("A card sleeve: the back of the player's own cards in a duel (the draw pile, face-down traps, cards flying to and from the deck), "
       "on the deck's tile and Sleeve button at the Deck Station, and in the sleeve picker. Unlocks when %s.")

ROWS = [
    ("UI-SLEEVE-FLEX", "Card sleeve: Grandmaster Flex", "the Gainlands are freed",
     "Field: deep Beefcake red with warm sandstone and gold. Medallion: the face of Grandmaster Flex, the old lion in his ragged red-and-white robes, eyes closed, serene, half smiling, in three-quarter view, ringed by a heavy iron-and-gold band (a broken shackle link worked into the ring). Small sun motifs from his robe in the four corners.",
     ["UI-CARDBACK-B", "NPC-FLEX", "NPC-FLEX_REVEAL"]),
    ("UI-SLEEVE-ESCOFFINA", "Card sleeve: the Grand Chef", "the Endless Buffet is freed",
     "Field: Gourmand blue (the Path's colour in the game's palette) with cream and copper. Medallion: the Grand Chef (Escoffina), silver curls under her tall white toque with its gold fleur-de-lis band, warm knowing smile, red neckerchief, ringed by a polished copper band like the rim of a pan. Small whisks or ladles as the corner flourishes.",
     ["UI-CARDBACK-G", "NPC-ESCOFFINA"]),
    ("UI-SLEEVE-AGNES", "Card sleeve: Agnes Overdue", "the D.N.A. is freed",
     "Field: Necrocrat violet with slate grey and pale ghost-green light. Medallion: Agnes Overdue, the pale green ghost clerk with her cloud of grey hair, half-moon spectacles on a chain and pearl collar, unimpressed over the top of her glasses, ringed by a pewter band stamped like an office seal. Paper-clip and rubber-stamp shapes hidden in the corner flourishes.",
     ["UI-CARDBACK-N", "NPC-AGNES"]),
    ("UI-SLEEVE-COMPOSTELLA", "Card sleeve: Archdruid Compostella", "the Verdant Dump is freed",
     "Field: Refusemancer green with moss, bark brown and old gold. Medallion: Archdruid Compostella, silver braids, small antlers and a crown of wildflowers, gentle smile, ringed by a band of woven roots and vine with a few blossoms. Leaves and seed pods as the corner flourishes.",
     ["UI-CARDBACK-R", "NPC-COMPOSTELLA"]),
    ("UI-SLEEVE-CLASHATORIUM", "Card sleeve: the Grand Clashatorium", "the Grand Clashatorium is cleared (every bout of its last tier, the Diamond Sand, is won)",
     "Field: arena sandstone and bronze with crimson banners. Medallion: the Grand Clashatorium itself as on its map icon, the round red-and-stone arena seen from above the rim, ringed by a laurel wreath in gold. Crossed practice swords or laurel leaves as the corner flourishes; a small diamond at the top of the ring for the Diamond Sand.",
     ["UI-CARDBACK-C", "ICON-MAP-ARENA", "ARENA-MENU-BG", "BB-ARENA", "ICON-GEAR-CHAMPIONSLAURELS"]),
    ("UI-SLEEVE-SHUFFLEHOUSE", "Card sleeve: the Shuffle House", "the Shuffled Halls are cleared (Octavia Eightfold is beaten at the Big Wheel)",
     "Field: the Shuffle House's show colours, magenta and plum stripes with gold, a hint of green baize. Medallion: a fan of three cards with a gold star card in front (the house's map icon), or the Big Wheel seen face on, ringed by a band of small round stage lights. Octavia's peacock feather and gold coins as the corner flourishes.",
     ["UI-CARDBACK-DEX", "ICON-MAP-DRAFT", "NPC-OCTAVIA", "BB-SHUFFLE", "UI-DRAFT-MODE-CLASSIC"]),
]

SOURCES = {
    "UI-CARDBACK-": os.path.join(ROOT, "assets", "art", "ui"),
    "UI-DRAFT-": os.path.join(ROOT, "assets", "art", "ui"),
    "UI-SLEEVE-": os.path.join(ROOT, "assets", "art", "ui"),
    "NPC-": os.path.join(ROOT, "assets", "art", "portraits"),
    "ICON-": os.path.join(ROOT, "assets", "art", "icons"),
    "ARENA-": os.path.join(ROOT, "assets", "art", "vendors"),
    "BB-": os.path.join(ROOT, "assets", "art", "battleboards"),
}


def source_of(name):
    for prefix, folder in SOURCES.items():
        if name.startswith(prefix):
            return os.path.join(folder, name + ".webp")
    raise KeyError(name)


def write_csv():
    kept = []
    if os.path.exists(CSV_PATH):
        with io.open(CSV_PATH, encoding="utf-8", newline="") as handle:
            for row in csv.reader(handle):
                if row and row[0] != "id" and not row[0].startswith("UI-SLEEVE-"):
                    kept.append(row)
    with io.open(CSV_PATH, "w", encoding="utf-8", newline="") as handle:
        writer = csv.writer(handle, lineterminator="\n")
        writer.writerow(HEADER)
        for row in kept:
            writer.writerow(row)
        for sleeve_id, asset, unlock, look, refs in ROWS:
            names = ["%s.jpg" % name for name in refs] + ["TEMP-%s.jpg (the stand-in in the game now: the layout and the medallion's size)" % sleeve_id]
            writer.writerow([sleeve_id, asset, "Approved_UI/%s.png" % sleeve_id, SIZE, USE % unlock,
                             "temporary: built from the Path's card back and existing art (tools/build_temp_sleeves.py)", "To make (Batch 23)",
                             "%s %s" % (LAYOUT, look), "Batch 23 Refs: " + "; ".join(names)])
    print("wrote %s (%d rows)" % (CSV_PATH, len(kept) + len(ROWS)))


def copy_refs():
    if not os.path.isdir(os.path.dirname(REFS)):
        print("the Drive folder is not there: references not copied")
        return
    os.makedirs(REFS, exist_ok=True)
    wanted = {}
    for sleeve_id, _asset, _unlock, _look, refs in ROWS:
        for name in refs:
            wanted[name + ".jpg"] = source_of(name)
        wanted["TEMP-%s.jpg" % sleeve_id] = source_of(sleeve_id)
    for file_name, source in sorted(wanted.items()):
        image = Image.open(source).convert("RGBA")
        flat = Image.new("RGBA", image.size, (58, 58, 64, 255))  # transparent art on a neutral grey
        flat.alpha_composite(image)
        flat = flat.convert("RGB")
        flat.thumbnail((1536, 1536), Image.LANCZOS)
        target = os.path.join(REFS, file_name)
        quality = 90
        while True:
            flat.save(target, "JPEG", quality=quality)
            if os.path.getsize(target) < 1000 * 1000 or quality <= 50:
                break
            quality -= 8
        print("%s (%d KB)" % (file_name, os.path.getsize(target) // 1024))
    with io.open(os.path.join(REFS, "README.txt"), "w", encoding="utf-8", newline="\r\n") as handle:
        handle.write("Batch 23 references: the six card sleeves (docs/art/batch23.csv in the game's repository).\n\n")
        handle.write("Each sleeve is a card back like UI-CARDBACK-*: 1024x1536, opaque, symmetrical, one round medallion in the middle, no text.\n")
        handle.write("TEMP-UI-SLEEVE-*.jpg are the stand-ins in the game today (built from the old backs): use them for layout and the medallion's size only.\n\n")
        for sleeve_id, asset, unlock, _look, refs in ROWS:
            handle.write("%s  (%s; unlocks when %s)\n    %s\n" % (sleeve_id, asset, unlock, ", ".join(name + ".jpg" for name in refs)))
    print("references in %s (%d files)" % (REFS, len(wanted) + 1))


write_csv()
if "--no-refs" not in sys.argv:
    copy_refs()

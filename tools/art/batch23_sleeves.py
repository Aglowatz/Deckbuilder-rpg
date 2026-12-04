"""The Batch 23 art request (Dec 3; rewritten Dec 4, Part A6): every painted card sleeve still needed (nine medallion sleeves, seven
Full Art sleeves) and three token pictures. Writes docs/art/batch23.csv whole (19 rows) and copies the references as small JPGs (under 1 MB each) into the Drive folder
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
    ("UI-SLEEVE-CLASHATORIUM", "Card sleeve: Announcer Grand Bellows (the Grand Clashatorium)", "the Grand Clashatorium is cleared (every bout of its last tier, the Diamond Sand, is won)",
     "Field: arena sandstone and bronze with crimson banners. Medallion: Announcer Grand Bellows, the walrus who runs the arena - tusks, the great moustache, his small top hat with its white plume, red ringmaster's coat, mouth open mid-announcement, a hint of his brass megaphone - ringed by a laurel wreath in gold with a small diamond at the top for the Diamond Sand. Crossed practice swords or laurel leaves as the corner flourishes.",
     ["UI-CARDBACK-C", "NPC-BELLOWS", "C-36", "ICON-MAP-ARENA", "BB-ARENA"]),
    ("UI-SLEEVE-SHUFFLEHOUSE", "Card sleeve: Octavia Eightfold (the Shuffle House)", "the Shuffled Halls are cleared (Octavia Eightfold is beaten at the Big Wheel)",
     "Field: the Shuffle House's show colours, magenta and plum stripes with gold, a hint of green baize. Medallion: Octavia Eightfold, the octopus hostess - rose-red skin, her jewelled crimson turban with the peacock feather, gold hoop earrings, a delighted showgirl's smile, one tentacle fanning cards at the edge of the ring - ringed by a band of small round stage lights. Peacock feathers and gold coins as the corner flourishes.",
     ["UI-CARDBACK-DEX", "NPC-OCTAVIA", "P4-04", "ICON-MAP-DRAFT", "BB-SHUFFLE"]),
    ("UI-SLEEVE-PRIMM", "Card sleeve: Primm", "Primm is defeated",
     "Field: ivory and white-gold, immaculate, almost too symmetrical, with fine sunburst engraving. Medallion: Primm's face, pale gold hair swept back under his laurel circlet, eyes half closed, the faint superior smile, high white-and-gold collar, ringed by a flawless polished gold band (one hairline crack in it, the only flaw on the card). Small suns in the four corners.",
     ["UI-CARDBACK-C", "NPC-PRIMM", "CUT-PRIMM"]),
    ("UI-SLEEVE-PRISMATIC", "Card sleeve: Prismatic", "Primm is defeated",
     "No character. A four-Path prismatic design in the family of the Prismatic pack: the field divided into four quarters that melt into each other, Beefcake red, Gourmand blue, Refusemancer green and Necrocrat violet, under a pale rainbow glaze like light through a prism. Medallion: the four Path symbols around a four-pointed star (as on the Pathless back), in white gold, with thin prismatic rays leaving it. Gold frame as on the other backs.",
     ["UI-CARDBACK-C", "UI-PACK-PRISMATIC", "UI-CARDBACK-B", "UI-CARDBACK-G", "UI-CARDBACK-R", "UI-CARDBACK-N"]),
    ("UI-SLEEVE-PATHOLOGY", "Card sleeve: Path-ology", "the Path-ology Lab is cleared",
     "No character. The showpiece sleeve: SHINY, COLOURFUL and SPECIAL. An iridescent, colour-shifting back like mother-of-pearl or holographic foil: the whole field runs through the rainbow along the diagonal (teal to violet to rose to gold to green), bright, with pale silver-white trim instead of gold. Medallion: a round glass lens or specimen flask seen from above holding the four Path colours swirling together, ringed in polished silver with small rivets (the Lab). Fine laboratory glassware and root tendrils as the corner flourishes. Paint it bright and evenly lit: the game adds a moving holo shimmer over it.",
     ["UI-CARDBACK-C", "BB-LAB", "ICON-GEAR-SIPHONSLENS", "T-24"]),
]

FULL_LAYOUT = ("A FULL ART card sleeve: the same canvas as the card backs (1024x1536, upright 2:3, opaque), but the character is painted "
               "EDGE TO EDGE across the whole back as one illustration, with only a THIN ornamental border (a fine gold line with small "
               "corner ornaments, about 2 % of the width) and no medallion, no parchment ring, no text, no letters, no numbers. The character "
               "fills most of the height, face in the upper third, readable when the card is very small (54x81 px on the draw pile): a "
               "strong silhouette against a simpler, darker or lighter background in the sleeve's colour.")
FULL_ROWS = [
    ("UI-SLEEVE-FLEX-FULL", "Card sleeve (Full Art): Grandmaster Flex", "the Gainlands are freed",
     "Grandmaster Flex, the old lion, standing free: broken shackles falling from his wrists, ragged red-and-white robes, white mane, serene. Warm sandstone gym hall and golden light behind him, Beefcake red in the shadows.",
     ["NPC-FLEX", "NPC-FLEX_REVEAL", "T-15", "UI-SLEEVE-FLEX"]),
    ("UI-SLEEVE-ESCOFFINA-FULL", "Card sleeve (Full Art): the Grand Chef", "the Endless Buffet is freed",
     "The Grand Chef (Escoffina) in her white coat and tall toque with the gold fleur-de-lis band, ladle raised like a sceptre, red neckerchief, warm knowing smile. Her great kitchen behind her in Gourmand blue, cream and copper, with a cake or two at her feet.",
     ["NPC-ESCOFFINA", "G-33", "UI-SLEEVE-ESCOFFINA"]),
    ("UI-SLEEVE-AGNES-FULL", "Card sleeve (Full Art): Agnes Overdue", "the D.N.A. is freed",
     "Agnes Overdue, the pale green ghost clerk: cloud of grey hair, half-moon spectacles on a chain, pearl collar, grey cardigan, an enormous stack of overdue files in her arms, unimpressed over the top of her glasses. Necrocrat violet office gloom behind her, filing cabinets and a ghost-green glow.",
     ["NPC-AGNES", "UI-SLEEVE-AGNES"]),
    ("UI-SLEEVE-COMPOSTELLA-FULL", "Card sleeve (Full Art): Archdruid Compostella", "the Verdant Dump is freed",
     "Archdruid Compostella, cured: silver braids, small antlers and a crown of wildflowers, robe of leaves and patchwork, her root staff, gentle smile. The Verdant Dump in bloom behind her at sunrise, Refusemancer green and old gold.",
     ["NPC-COMPOSTELLA", "R-33", "UI-SLEEVE-COMPOSTELLA"]),
    ("UI-SLEEVE-CLASHATORIUM-FULL", "Card sleeve (Full Art): Announcer Grand Bellows", "the Grand Clashatorium is cleared (every bout of its last tier, the Diamond Sand, is won)",
     "Announcer Grand Bellows, the walrus ringmaster of the Grand Clashatorium, full figure: top hat with white plume, red coat with gold braid, cream waistcoat, one flipper flung wide, bellowing into his brass megaphone. The arena's sand, crowd and lanterns behind him in bronze and crimson.",
     ["NPC-BELLOWS", "C-36", "BB-ARENA", "UI-SLEEVE-CLASHATORIUM"]),
    ("UI-SLEEVE-SHUFFLEHOUSE-FULL", "Card sleeve (Full Art): Octavia Eightfold", "the Shuffled Halls are cleared (Octavia Eightfold is beaten at the Big Wheel)",
     "Octavia Eightfold, the octopus hostess of the Shuffle House, full figure: sequined crimson gown, jewelled turban with the peacock feather, tentacles fanning cards, flipping a coin and holding her gold microphone. The Big Wheel and the green baize table behind her in magenta, plum and gold.",
     ["NPC-OCTAVIA", "P4-04", "BB-SHUFFLE", "UI-SLEEVE-SHUFFLEHOUSE"]),
    ("UI-SLEEVE-PRIMM-FULL", "Card sleeve (Full Art): Primm", "Primm is defeated",
     "Primm, full figure, in his white-and-gold robes with the sun on the chest, one hand raised in a small correcting gesture, beside his tall gilt mirror (his reflection a little too perfect). Ivory and pale gold everywhere, cold and immaculate.",
     ["NPC-PRIMM", "CUT-PRIMM", "UI-SLEEVE-PRIMM"]),
]

TOKEN_SIZE = "768x1152 PNG, opaque, upright 2:3 (the token card art size, like T-21 or TOK-VELVETROPE)"
TOKEN_ROWS = [
    ("TOK-BLASTDOOR", "Token art: Blast Door (0/4, Wallflower)", "The two Blast Doors the Antechamber Sentry starts with in the Path-ology Lab (the last fight before Dr. Ambrose Siphon).",
     "A heavy riveted laboratory blast door, shut: two thick steel leaves, a wheel lock in the middle, a yellow-and-black hazard stripe, small warning lamps, white lab tiles and a few forest roots creeping in at the edges. Painted in the card art style of the other tokens; an object, not a creature. No text.",
     ["BB-LAB", "TOK-VELVETROPE", "TEMP-TOK-BLASTDOOR"]),
    ("TOK-SAFETYBAR", "Token art: Safety Bar (0/4, Wallflower)", "The Safety Bar the Squat Rack Sentinel starts with in Swolympus (the Gainlands' postgame side dungeon).",
     "A steel safety bar locked across a stone squat rack: thick, scuffed, with red end collars, chalk dust in the air, Gainlands sandstone and Beefcake red banners behind. An object, not a creature. No text.",
     ["BST-SQUAT-RACK-SENTINEL", "TOK-VELVETROPE", "TEMP-TOK-SAFETYBAR"]),
    ("TOK-GYMGOLEM", "Token art: Gym Golem (2/2)", "The Gym Golem that steps off the rack every fourth turn of the Squat Rack Sentinel.",
     "A squat golem built from gym equipment: weight plates for shoulders, a kettlebell head with two glowing eyes, dumbbell fists, a barbell spine, chalked hands, mid-stride as it steps down from a rack. Gainlands sandstone gym behind it. Sturdy and a little comic, in the card art style of the other Golem tokens. No text.",
     ["T-20", "T-21", "BST-SQUAT-RACK-SENTINEL", "TEMP-TOK-GYMGOLEM"]),
]

SOURCES = {
    "UI-CARDBACK-": os.path.join(ROOT, "assets", "art", "ui"),
    "UI-DRAFT-": os.path.join(ROOT, "assets", "art", "ui"),
    "UI-SLEEVE-": os.path.join(ROOT, "assets", "art", "ui"),
    "NPC-": os.path.join(ROOT, "assets", "art", "portraits"),
    "ICON-": os.path.join(ROOT, "assets", "art", "icons"),
    "ARENA-": os.path.join(ROOT, "assets", "art", "vendors"),
    "BB-": os.path.join(ROOT, "assets", "art", "battleboards"),
    "CUT-": os.path.join(ROOT, "assets", "art", "portraits"),
    "UI-PACK-": os.path.join(ROOT, "assets", "art", "ui"),
    "BST-": os.path.join(ROOT, "assets", "art", "bestiary"),
    "TOK-": os.path.join(ROOT, "assets", "art", "cards"),
}
CARD_ART = os.path.join(ROOT, "assets", "art", "cards")


def source_of(name):
    if name.startswith("TEMP-"):
        return source_of(name[5:])
    for prefix, folder in SOURCES.items():
        if name.startswith(prefix):
            return os.path.join(folder, name + ".webp")
    card = os.path.join(CARD_ART, name + ".webp")  # a card or token id (C-36, T-15...)
    if os.path.exists(card):
        return card
    raise KeyError(name)


def all_rows():
    """Every Batch 23 row: [csv row, reference names]."""
    out = []
    for sleeve_id, asset, unlock, look, refs in ROWS:
        names = list(refs) + ["TEMP-%s" % sleeve_id]
        out.append(([sleeve_id, asset, "Approved_UI/%s.png" % sleeve_id, SIZE, USE % unlock,
                     "temporary: built from a card back and existing art (tools/build_temp_sleeves.py)", "To make (Batch 23)",
                     "%s %s" % (LAYOUT, look)], names, "the stand-in in the game now: the layout and the medallion's size"))
    for sleeve_id, asset, unlock, look, refs in FULL_ROWS:
        names = list(refs) + ["TEMP-%s" % sleeve_id]
        out.append(([sleeve_id, asset, "Approved_UI/%s.png" % sleeve_id, SIZE, USE % unlock + " It sits beside the medallion sleeve of the same character in the picker and unlocks with it.",
                     "temporary: existing art of the character cropped to the card back, with a thin border (tools/build_temp_sleeves.py)", "To make (Batch 23)",
                     "%s %s" % (FULL_LAYOUT, look)], names, "the stand-in in the game now: the framing only"))
    for token_id, asset, use, look, refs in TOKEN_ROWS:
        out.append(([token_id, asset, "Approved_Cards/%s.png" % token_id, TOKEN_SIZE, use,
                     "temporary: a stand-in built from existing art (tools/art/build_temp_tokens.py)", "To make (Batch 23)", look], list(refs), "the stand-in in the game now"))
    return out


def ref_label(name, note):
    return "%s.jpg (%s)" % (name, note) if name.startswith("TEMP-") else "%s.jpg" % name


def write_csv():
    rows = all_rows()
    with io.open(CSV_PATH, "w", encoding="utf-8", newline="") as handle:
        writer = csv.writer(handle, lineterminator="\n")
        writer.writerow(HEADER)
        for row, names, note in rows:
            writer.writerow(row + ["Batch 23 Refs: " + "; ".join(ref_label(name, note) for name in names)])
    print("wrote %s (%d rows)" % (CSV_PATH, len(rows)))


def copy_refs():
    if not os.path.isdir(os.path.dirname(REFS)):
        print("the Drive folder is not there: references not copied")
        return
    os.makedirs(REFS, exist_ok=True)
    rows = all_rows()
    wanted = {}
    for _row, names, _note in rows:
        for name in names:
            wanted[name + ".jpg"] = source_of(name)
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
    stale = [name for name in os.listdir(REFS) if name.lower().endswith(".jpg") and name not in wanted]
    with io.open(os.path.join(REFS, "README.txt"), "w", encoding="utf-8", newline="\r\n") as handle:
        handle.write("Batch 23 references (docs/art/batch23.csv in the game's repository), rewritten Dec 4: %d images to make.\n\n" % len(rows))
        handle.write("Medallion sleeves: a card back like UI-CARDBACK-*: 1024x1536, opaque, symmetrical, one round medallion in the middle, no text.\n")
        handle.write("Full Art sleeves: the same canvas, the character painted edge to edge, only a thin ornamental border, no medallion, no text.\n")
        handle.write("Tokens: 768x1152 card art.\n")
        handle.write("TEMP-*.jpg are the stand-ins in the game today: use them for layout only.\n\n")
        for row, names, _note in rows:
            handle.write("%s  (%s)\n    %s\n" % (row[0], row[1], ", ".join(name + ".jpg" for name in names)))
        if stale:
            handle.write("\nNo longer referenced (left in place): %s\n" % ", ".join(sorted(stale)))
    biggest = max(os.path.getsize(os.path.join(REFS, name)) for name in wanted)
    print("references in %s: %d files, the largest %d KB; %d older files left in place" % (REFS, len(wanted), biggest // 1024, len(stale)))


write_csv()
if "--no-refs" not in sys.argv:
    copy_refs()

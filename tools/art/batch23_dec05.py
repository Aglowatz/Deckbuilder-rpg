"""Batch 23, completed on Dec 5 (Part E): three more rows in docs/art/batch23.csv, their references, and a check of the whole list.

  - LOAD-GAINLANDS: the Gainlands' loading screen, redone with the hamsters drawn right (they have extra legs today);
  - ICON-EQ-TRIPWIRETREADS and ICON-EQ-SNAPBACKSNEAKERS: the icons of the two trap boots (Part A6).

The rows are added to the CSV that tools/art/batch23_sleeves.py wrote (16 sleeves, 3 tokens): a row whose id is already there is
replaced, nothing else is touched. The references are copied as small JPGs into the Drive folder "Batch 23 Refs" (existing files
are left alone) and listed at the end of its README. Then every row of the CSV is checked: nine filled columns, a size, where it
goes, and every reference present in the folder as a JPG under 1 MB.

    python tools/art/batch23_dec05.py            # rows, references, check
    python tools/art/batch23_dec05.py --check    # the check only (exit 1 on any gap)
"""
import csv
import io
import os
import re
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CSV_PATH = os.path.join(ROOT, "docs", "art", "batch23.csv")
REFS = r"G:\My Drive\Card Game Art\Batch 23 Refs"
STATUS = "To make (Batch 23)"
ICON_SIZE = "256x256 PNG, transparent background, square (the size and framing of ICON-EQ-HALLPASSSLIPPERS and ICON-EQ-MATCHING-PAIR)"
ICON_STYLE = ("Painted in the game's equipment icon style (see ICON-EQ-HALLPASSSLIPPERS and ICON-EQ-MATCHING-PAIR): ONE object group with a clear "
              "silhouette in the middle of the square, a slight top-down three-quarter view, warm rim light from the upper left, a soft dark "
              "outline, saturated storybook colours, a transparent background, no ground shadow beyond a faint contact shadow, no text, no "
              "letters, no numbers, nothing cut off by the edge (leave about 8 % clear all round). It is seen from 128 px down to 24 px, so "
              "the shape must read at a glance.")
ICON_USE = ("The icon of %s (Boots): %s. Shown on the vendor's shelf or in the reward box, in the Boots slot of the Character page, on the "
            "Collection Book's Gear page and in a draft's equipment picks.")

ROWS = [
    ["LOAD-GAINLANDS", "Loading screen: the Gainlands (a redo: the hamsters drawn correctly)", "Approved_KeyArt/LOAD-GAINLANDS.png",
     "1536x864 PNG (16:9), opaque, the same framing as the image it replaces; larger at the same shape is fine",
     "Shown full screen while the Gainlands load. The bottom fifth must stay calm and fairly dark-friendly: a tip or a keyword line is written there in pale text over a soft dark band.",
     "LOAD-GAINLANDS as it is in the game: both hamsters in the wheels have too many legs",
     STATUS,
     ("REDO of the existing image: keep the SAME composition, the same characters, the same palette and the same painted anime-storybook style, and change "
      "only the hamsters. The scene, unchanged: a sunny grassy cliff edge in the foreground with a few rocks and flowers; a huge grinning Beefcake strongman in "
      "a white tank top, red scarf, leather harness and gloves, braced on one knee at the left, his arm flung up and out, having just THROWN a traveller; the "
      "traveller (the hero: brown hooded cloak, white shirt, dark trousers) flying through the air at the top right, arms out, heading for the floating islands; "
      "behind them a deep gorge of sandstone cliffs with waterfalls, wooden windmills and mill towers with red pennants, a stone aqueduct bridge, and floating "
      "islands with waterfalls in a bright blue sky with tall white clouds. Two COLOSSAL wooden hamster wheels stand on the cliffs: one large at the upper left, "
      "one smaller in the middle distance beside the bridge, each with a giant hamster running inside it. THE FIX: each hamster is an anatomically normal "
      "golden-and-white hamster, plump and cheerful, running on all fours inside its wheel, seen from the side and slightly from the front: exactly FOUR legs "
      "(two front paws, two hind paws), each with small pink toes, one head, two round ears, two dark eyes, a short stub of a tail or none, whiskers, a pink "
      "nose, mouth open as if panting happily. No extra limbs, no limbs growing from the belly or the back, no merged or doubled paws; the legs on the far side "
      "may be partly hidden by the body but must make sense. The wheels keep their thick plank rims and spokes and read as turning (a little motion blur on the "
      "slats is fine). Keep the bottom fifth of the picture calm (grass and soft shadow) for the tip text. No text, no letters, no logos."),
     ["LOAD-GAINLANDS", "LOAD-GAINLANDS-HAMSTER-1", "LOAD-GAINLANDS-HAMSTER-2", "B-05", "BR-06"],
     {"LOAD-GAINLANDS": "the image in the game now: keep everything but the hamsters", "LOAD-GAINLANDS-HAMSTER-1": "the upper-left hamster, enlarged: the extra legs to fix",
      "LOAD-GAINLANDS-HAMSTER-2": "the middle hamster, enlarged: the same fault", "B-05": "Hamster Wheel Runner: a hamster of this world drawn right",
      "BR-06": "Hamster Ball: another, for the face and the paws"}],
    ["ICON-EQ-TRIPWIRETREADS", "Equipment icon: Tripwire Treads (Boots)", "Approved_Icons/ICON-EQ-TRIPWIRETREADS.png", ICON_SIZE,
     ICON_USE % ("the Tripwire Treads", "you can have one more trap set at a time, and the first trap you set each duel costs 1 less; sold by Granny Gristle at the Compost Grange in the Verdant Dump"),
     "temporary: the Traveler's Boots icon (ICON-GEAR-TRAVELERSBOOTS) stands in",
     STATUS,
     ("A pair of sturdy, well-worn work boots in the Verdant Dump's colours: patched moss-green and bark-brown leather, brass eyelets, thick black rubber soles "
      "with a deep zig-zag TREAD (one boot tipped a little so its sole shows the tread). A thin pale cord, the tripwire, is strung taut between the two boots "
      "at ankle height, tied to a small peg on each, with a tiny brass bell hanging from its middle. A small rusty spring snare (a coiled spring with a toothless "
      "flat jaw, friendly rather than cruel) is tucked behind one heel, and a leaf or two is stuck to a sole. The boots stand side by side, toes towards the "
      "lower left. " + ICON_STYLE),
     ["ICON-EQ-HALLPASSSLIPPERS", "ICON-EQ-MATCHING-PAIR", "ICON-GEAR-TRAVELERSBOOTS", "C-16", "R-14"],
     {"ICON-EQ-HALLPASSSLIPPERS": "the icon style, size and framing to match", "ICON-EQ-MATCHING-PAIR": "the same, a pair of shoes",
      "ICON-GEAR-TRAVELERSBOOTS": "the stand-in in the game now, and the older boots icon", "C-16": "Tripwire, the card: the cord and its mood",
      "R-14": "Rusty Spring Trap, the card: the Dump's kind of trap"}],
    ["ICON-EQ-SNAPBACKSNEAKERS", "Equipment icon: Snapback Sneakers (Boots)", "Approved_Icons/ICON-EQ-SNAPBACKSNEAKERS.png", ICON_SIZE,
     ICON_USE % ("the Snapback Sneakers", "whenever one of your traps springs, you draw a card; the prize of Octavia Eightfold's first Puzzle Table, The Tea Garden Grows, at the Shuffle House"),
     "temporary: Dex's Matching Pair icon (ICON-EQ-MATCHING-PAIR) stands in",
     STATUS,
     ("A pair of bouncy high-top sneakers: cream canvas with plum-and-magenta side stripes and gold eyelets (the Shuffle House's show colours), red rubber toe "
      "caps, and instead of flat soles a fat coiled steel SPRING under each heel: one spring squeezed flat, the other stretched, as if the pair had just "
      "snapped back from a bounce. The laces are bright elastic, pulled taut and caught mid-snap with two or three small curved motion lines. One playing card "
      "(face towards us, a plain cream face with a simple gold diamond, no letters or numbers) is tucked behind the tongue of the nearer shoe, half drawn out. "
      "The shoes sit side by side at a slight angle, toes towards the lower left. " + ICON_STYLE),
     ["ICON-EQ-MATCHING-PAIR", "ICON-EQ-HALLPASSSLIPPERS", "NPC-OCTAVIA", "R-14"],
     {"ICON-EQ-MATCHING-PAIR": "the icon style to match, and the stand-in in the game now", "ICON-EQ-HALLPASSSLIPPERS": "the icon style, size and framing",
      "NPC-OCTAVIA": "Octavia Eightfold: the Shuffle House's colours", "R-14": "Rusty Spring Trap, the card: the springs"}],
]

# reference name -> (source inside the repo, crop box as fractions or None, enlarge factor)
SOURCES = {
    "LOAD-GAINLANDS": ("assets/art/keyart/LOAD-GAINLANDS.webp", None, 1.0),
    "LOAD-GAINLANDS-HAMSTER-1": ("assets/art/keyart/LOAD-GAINLANDS.webp", (0.0, 0.08, 0.24, 0.42), 2.5),
    "LOAD-GAINLANDS-HAMSTER-2": ("assets/art/keyart/LOAD-GAINLANDS.webp", (0.30, 0.38, 0.50, 0.64), 2.5),
    "B-05": ("assets/art/cards/B-05.webp", None, 1.0),
    "BR-06": ("assets/art/cards/BR-06.webp", None, 1.0),
    "C-16": ("assets/art/cards/C-16.webp", None, 1.0),
    "R-14": ("assets/art/cards/R-14.webp", None, 1.0),
    "ICON-EQ-HALLPASSSLIPPERS": ("assets/art/icons/ICON-EQ-HALLPASSSLIPPERS.webp", None, 1.0),
    "ICON-EQ-MATCHING-PAIR": ("assets/art/icons/ICON-EQ-MATCHING-PAIR.webp", None, 1.0),
    "ICON-GEAR-TRAVELERSBOOTS": ("assets/art/icons/ICON-GEAR-TRAVELERSBOOTS.webp", None, 1.0),
}


def refs_text(names, notes):
    return "Batch 23 Refs: " + "; ".join("%s.jpg (%s)" % (name, notes[name]) for name in names)


def write_rows():
    rows = list(csv.reader(io.open(CSV_PATH, encoding="utf-8-sig", newline="")))
    header, body = rows[0], rows[1:]
    for new in ROWS:
        line = new[:7] + [new[7], refs_text(new[8], new[9])]
        for index, row in enumerate(body):
            if row[0] == new[0]:
                body[index] = line
                break
        else:
            body.append(line)
    out = io.StringIO()
    csv.writer(out, lineterminator="\n").writerows([header] + body)
    io.open(CSV_PATH, "w", encoding="utf-8", newline="").write(out.getvalue())
    return len(body)


def copy_refs():
    made = 0
    for name, (source, box, enlarge) in SOURCES.items():
        target = os.path.join(REFS, name + ".jpg")
        if os.path.exists(target):
            continue
        image = Image.open(os.path.join(ROOT, source))
        if image.mode in ("RGBA", "LA", "P"):
            image = image.convert("RGBA")
            backing = Image.new("RGBA", image.size, (88, 92, 104, 255))  # an icon's transparent ground: neutral grey
            backing.alpha_composite(image)
            image = backing
        image = image.convert("RGB")
        if box is not None:
            w, h = image.size
            image = image.crop((int(box[0] * w), int(box[1] * h), int(box[2] * w), int(box[3] * h)))
        if enlarge != 1.0:
            image = image.resize((int(image.width * enlarge), int(image.height * enlarge)), Image.LANCZOS)
        if max(image.size) > 1600:
            image.thumbnail((1600, 1600), Image.LANCZOS)
        if max(image.size) < 384:  # a small icon: enlarge so it can be looked at
            scale = 512.0 / max(image.size)
            image = image.resize((int(image.width * scale), int(image.height * scale)), Image.LANCZOS)
        image.save(target, quality=88)
        made += 1
    readme = os.path.join(REFS, "README.txt")
    text = io.open(readme, encoding="utf-8").read() if os.path.exists(readme) else ""
    if "Dec 5" not in text:
        lines = ["", "Added Dec 5: three more images to make (22 in all).", "",
                 "Loading screen: 1536x864, opaque: the SAME picture as LOAD-GAINLANDS.jpg with the two hamsters drawn right (four legs each).",
                 "Equipment icons: 256x256, transparent, in the style of ICON-EQ-HALLPASSSLIPPERS.jpg.", ""]
        for new in ROWS:
            lines.append("%s  (%s)" % (new[0], new[1]))
            lines.append("    " + ", ".join(name + ".jpg" for name in new[8]))
        io.open(readme, "w", encoding="utf-8", newline="\n").write(text.rstrip("\n") + "\n" + "\n".join(lines) + "\n")
    return made


def check():
    rows = list(csv.reader(io.open(CSV_PATH, encoding="utf-8-sig", newline="")))
    problems = []
    kinds = {"sleeve": 0, "token": 0, "loading": 0, "icon": 0}
    for row in rows[1:]:
        if len(row) != 9 or any(not cell.strip() for cell in row):
            problems.append("%s: an empty column" % row[0])
            continue
        if row[0].startswith("UI-SLEEVE-"):
            kinds["sleeve"] += 1
        elif row[0].startswith("TOK-"):
            kinds["token"] += 1
        elif row[0].startswith("LOAD-"):
            kinds["loading"] += 1
        elif row[0].startswith("ICON-EQ-"):
            kinds["icon"] += 1
        if not re.search(r"\d+x\d+", row[3]):
            problems.append("%s: no size" % row[0])
        if not row[2].startswith("Approved"):
            problems.append("%s: no Drive folder to deliver to" % row[0])
        if len(row[7]) < 150:
            problems.append("%s: the description is too short to paint from (%d characters)" % (row[0], len(row[7])))
        if len(row[4]) < 40:
            problems.append("%s: where it goes is not said" % row[0])
        names = re.findall(r"([A-Za-z0-9_\-]+\.jpg)", row[8])
        if not names:
            problems.append("%s: no references" % row[0])
        for name in names:
            path = os.path.join(REFS, name)
            if not os.path.exists(path):
                problems.append("%s: reference %s is not in the folder" % (row[0], name))
            elif os.path.getsize(path) > 1024 * 1024:
                problems.append("%s: reference %s is over 1 MB" % (row[0], name))
    want = {"sleeve": 16, "token": 3, "loading": 1, "icon": 2}
    if kinds != want:
        problems.append("the list has %s, expected %s" % (kinds, want))
    files = [name for name in os.listdir(REFS) if name.lower().endswith(".jpg")]
    biggest = max(os.path.getsize(os.path.join(REFS, name)) for name in files) if files else 0
    print("batch23: %d rows (%d sleeves, %d tokens, %d loading screen, %d icons); %d reference JPGs, the largest %d KB; %d problems"
          % (len(rows) - 1, kinds["sleeve"], kinds["token"], kinds["loading"], kinds["icon"], len(files), biggest // 1024, len(problems)))
    for line in problems:
        print("  " + line)
    return not problems


def main():
    if "--check" not in sys.argv:
        count = write_rows()
        made = copy_refs()
        print("batch23.csv: %d rows; %d new reference JPGs in %s" % (count, made, REFS))
    sys.exit(0 if check() else 1)


if __name__ == "__main__":
    main()

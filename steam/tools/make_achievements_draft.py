"""Steam kit, Part F2: writes steam/achievements_draft.md from the game's own Feats (data/feats/feats.json), so every
achievement is something the game already tracks and every name is one the game already uses.

    python steam/tools/make_achievements_draft.py
"""
import json
import os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))

# feat id -> (API name, hidden on Steam, icon idea). Order = the order on the Steam page.
PICKS = [
    ("leaves_in_your_hair", False, "the hooded wanderer with leaves in the hood (from STORY-WAKE)"),
    ("old_stone_cold_nights", False, "the Forgotten Cave's mouth with a lantern"),
    ("first_gate", False, "an open gate with the four Path colours behind it"),
    ("hold_my_coat", False, "the Beefcake icon (flexed arm) on a gold banner"),
    ("chef_always_tastes", False, "the Gourmand icon (chef's hat) with a tasting spoon"),
    ("take_a_number_mortimer", False, "the Necrocrat icon (skull) and a queue ticket"),
    ("the_twelfth_tree", False, "the Refusemancer icon (leaf and arrows) on a sapling"),
    ("four_paths_one_kingdom", False, "the app icon's crossroads emblem, all four Paths lit"),
    ("sorry_about_the_hats", True, "a cracked white-and-gold mirror"),
    ("took_you_long_enough", True, "a laboratory door ajar, light behind it"),
    ("gold_sand", False, "a gold laurel over the arena's sand"),
    ("four_seals", False, "four wax seals in the Path colours"),
    ("the_oldest_trick", True, "a treasure chest with a ninja's eyes in the lid"),
    ("the_well_knows_you", True, "the old well with a glow from below"),
    ("one_more_rep", True, "a mountain peak with a dumbbell planted on it"),
    ("shelf_esteem", False, "a bookshelf a quarter full of cards"),
    ("foil", False, "a foil card catching the light"),
    ("complete_file", False, "the Collection Book closed with a gold ribbon"),
    ("mixed_properly", False, "Auntie Alembic's cauldron, two colours swirling"),
    ("fresh_foil", False, "a torn-open card pack"),
    ("overhead", False, "a barbell bent by the weight on it"),
    ("three_golems", False, "three food golems in one doorway"),
    ("properly_filed", False, "five loops of red tape round a folder"),
    ("nothing_is_wasted", False, "a raccoon in a bin, thumbs up"),
    ("restructuring", True, "a rubber stamp over four toppled chairs"),
    ("flawless", False, "a full heart with a crown"),
    ("by_a_thread", True, "a heart with one sliver left"),
    ("draft_first", False, "three cards fanned, one lifted"),
    ("draft_flawless", False, "three ticks on a scorecard"),
    ("draft_daily", False, "a chalkboard reading the day's special, with a card"),
]

# Tracked by the game but not a Feat today: each needs its own small check when achievements are built.
EXTRA = [
    ("PUZZLE_TABLES", "Table for One", "Solve all five of Octavia's puzzles.", False,
     "a puzzle piece on a green card table", "the five first-win flags the game sets for Octavia's Puzzle Tables"),
]


def main() -> None:
    with open(os.path.join(ROOT, "data", "feats", "feats.json"), encoding="utf-8") as handle:
        feats = {feat["id"]: feat for feat in json.load(handle)["feats"]}
    lines = [
        "# Achievements draft for The Wayward Path",
        "",
        "**Nothing here is built.** The Steam SDK is not in the game. The store page must not claim achievements until they work. You decide whether they ship at launch.",
        "",
        "The game already has 50 Feats (pause menu > Feats) with names the game already uses and triggers it already tracks. This draft takes %d of them as they are and adds %d for the Puzzle Tables, so each achievement is one line of glue: when the Feat is earned, tell Steam. The table is written by `steam/tools/make_achievements_draft.py` from `data/feats/feats.json`, so the names and conditions cannot drift from the game." % (len(PICKS), len(EXTRA)),
        "",
        "Steam needs for each: an API name, a display name, a description, whether it is hidden, and two 256x256 JPG icons (earned and not earned). No icons are made yet: no AI art was created in this run, and these would be new pictures. Icon ideas are in the last column; they could be cut from existing card art and Path icons, or go in an art batch.",
        "",
        "| # | API name | Name | Description | Hidden | Tracked by | Icon idea |",
        "|---|---|---|---|---|---|---|",
    ]
    number = 0
    for feat_id, hidden, icon in PICKS:
        feat = feats[feat_id]
        number += 1
        lines.append("| %d | `%s` | %s | %s | %s | Feat `%s` (%s) | %s |" % (
            number, "FEAT_" + feat_id.upper(), feat["name"], feat["earned_by"], "yes" if hidden else "no", feat_id, feat["group"], icon))
    for api, name, description, hidden, icon, tracked in EXTRA:
        number += 1
        lines.append("| %d | `%s` | %s | %s | %s | %s | %s |" % (number, api, name, description, "yes" if hidden else "no", tracked, icon))
    left = [feat for feat_id, feat in feats.items() if feat_id not in {pick[0] for pick in PICKS}]
    lines += [
        "",
        "Hidden ones show as \"Hidden achievement\" on Steam until earned. They are the ones whose name or condition gives away a story turn or a secret, and the ones the game itself hides.",
        "",
        "\"Table for One\" is a new name of mine for the puzzle achievement; change it freely.",
        "",
        "## Feats left out (%d)" % len(left),
        "",
        "Left out to keep the list near 30 and free of spoilers. Any of them can be added: they are tracked the same way.",
        "",
        "| Feat | Earned by | Why left out |",
        "|---|---|---|",
    ]
    reasons = {
        "right_up_to_my_door": "very early; three opening achievements are enough",
        "a_name": "story spoiler in the name",
        "home": "ending spoiler",
        "carry_them_gently": "ending spoiler",
        "through_the_glass": "postgame spoiler",
        "mixed_signals": "nearly everyone gets it by playing",
        "the_paths_unbound": "postgame",
        "draft_four_carts": "covered by the draft set",
        "draft_all_pairs": "long grind",
        "draft_high_roller": "covered by the draft set",
        "draft_halls": "covered by the draft set",
        "draft_dungeon": "covered by the draft set",
        "draft_every_table": "very long grind",
    }
    for feat in left:
        lines.append("| %s | %s | %s |" % (feat["name"], feat["earned_by"], reasons.get(feat["id"], "one side dungeon each: seven more of the same kind")))
    marker = "<!-- plan -->"
    path = os.path.join(ROOT, "steam", "achievements_draft.md")
    plan = ""
    if os.path.exists(path):
        with open(path, encoding="utf-8") as handle:
            text = handle.read()
        if marker in text:
            plan = text[text.index(marker):]
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines) + "\n\n" + (plan or marker + "\n"))
    print("achievements_draft.md: %d achievements, %d feats left out" % (number, len(left)))


if __name__ == "__main__":
    main()

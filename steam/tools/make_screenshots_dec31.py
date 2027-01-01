"""Dec 31 (Part B): the store screenshots from real play.

    python steam/tools/make_screenshots_dec31.py

Reads the full-size frames captured with steam/screenshots/steam_shots_dec31.json (in steam/_work/dec31 and dec31b, not in git),
writes the eight numbered screenshots and the eight alternates as JPG (quality 93) with lossless copies in png/, and the
600x338 check sheet. The Dec 23 set is kept in steam/screenshots/_dec23/ (moved there on the first run).
"""
import os
import shutil
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SHOTS = os.path.join(ROOT, "steam", "screenshots")
WORK = os.path.join(ROOT, "steam", "_work")

# (file name, captured frame, what it shows)
FINAL = [
    ("01_battle_gourmand_turn6", "dec31/d31_gour_mid_f00120", "Gourmand, turn 6 against a Gelatin Sentinel: four units each, three Feastforges, a hand of four"),
    ("02_walk_endless_buffet", "dec31b/v4_walk_buffet_f00180", "Walking into the Grand Pantry of the Endless Buffet"),
    ("03_battle_big_unit_attacks", "dec31b/v4_giant_f00750", "Beefcake, turn 11: The Big Unit and two more swing for lethal"),
    ("04_talk_bertram", "dec31b/v2_talk_bertram_f00420", "Bertram Beetsworth, Assistant TO the Regional Merchant"),
    ("05_boss_clench_rules", "dec31b/d31_boss_f00180", "Chancellor Clench's boss fight, turn 5, with the rules of his fight listed"),
    ("06_draft_table", "dec31b/v4_draft_f00180", "A draft at Trey Pickett's table: pick 1 of 25"),
    ("07_battle_mass_layoffs", "dec31b/v4_layoffs_f00090", "Necrocrat, turn 10: Mass Layoffs in hand against a full row"),
    ("08_deck_station_yeet", "dec31b/v4_deck_add_f00420", "The Deck Station: the card won from the elite (Yeet), found by search"),
]
ALTERNATES = [
    ("alt_09_battle_two_paths", "dec31b/v4_mix_f00420", "A two-Path deck (Refusemancer and Gourmand), turn 10: Landfill Leviathan has just landed"),
    ("alt_10_battle_refusemancer_turn6", "dec31/d31_ref_mid_f00120", "Refusemancer, turn 6 against a Hungry Scarecrow"),
    ("alt_11_battle_necrocrat_turn6", "dec31/d31_necro_mid_f00120", "Necrocrat, turn 6 against a Shambling Middle Manager"),
    ("alt_12_battle_beefcake_turn5", "dec31b/d31_beef_mid_f00180", "Beefcake, turn 5 against a Protein Shake Golem"),
    ("alt_13_reward_pick", "dec31b/v4_reward_f00420", "The reward after an elite fight: gold, XP and a card to keep"),
    ("alt_14_walk_crosspath", "dec31b/v4_walk_town_f00300", "Crosspath: the notice board and the stalls"),
    ("alt_15_walk_gainlands", "dec31b/v4_walk_gain_f00180", "The Gainlands: the gym town"),
    ("alt_16_walk_verdant_dump", "dec31b/v4_walk_dump_f00090", "The Verdant Dump: Compost Commons"),
]
OLD = ["01_battle_big_attack.jpg", "02_crosspath_town.jpg", "03_dungeon_house_of_gains_rules.jpg", "04_draft_table.jpg", "05_talk_bertram.jpg",
       "06_battle_mass_layoffs.jpg", "07_collection_book.jpg", "08_deck_station.jpg", "check_600x338.jpg"]


def keep_old() -> None:
    old = os.path.join(SHOTS, "_dec23")
    if os.path.isdir(old):
        return
    os.makedirs(os.path.join(old, "alternates"))
    for name in OLD:
        shutil.move(os.path.join(SHOTS, name), os.path.join(old, name))
    for name in os.listdir(os.path.join(SHOTS, "alternates")):
        shutil.move(os.path.join(SHOTS, "alternates", name), os.path.join(old, "alternates", name))
    png = os.path.join(SHOTS, "png")
    if os.path.isdir(png):
        os.makedirs(os.path.join(png, "_dec23"), exist_ok=True)
        for name in os.listdir(png):
            if name.endswith(".png"):
                shutil.move(os.path.join(png, name), os.path.join(png, "_dec23", name))


def main() -> int:
    keep_old()
    os.makedirs(os.path.join(SHOTS, "png"), exist_ok=True)
    os.makedirs(os.path.join(SHOTS, "alternates"), exist_ok=True)
    small = []
    for group, folder in ((FINAL, SHOTS), (ALTERNATES, os.path.join(SHOTS, "alternates"))):
        for name, frame, what in group:
            source = os.path.join(WORK, frame + ".png")
            img = Image.open(source).convert("RGB")
            assert img.size == (1920, 1080), "%s is %s" % (frame, img.size)
            img.save(os.path.join(folder, name + ".jpg"), quality=93, subsampling=0)
            img.save(os.path.join(SHOTS, "png", name + ".png"))
            small.append((name, img.resize((600, 338), Image.LANCZOS)))
            print("%-36s %s" % (name, what))
    font = ImageFont.truetype("arial.ttf", 15)
    sheet = Image.new("RGB", (4 * 620 + 20, 4 * 372 + 20), (27, 40, 56))
    draw = ImageDraw.Draw(sheet)
    for index, (name, img) in enumerate(small):
        x, y = 20 + (index % 4) * 620, 20 + (index // 4) * 372
        sheet.paste(img, (x, y))
        draw.text((x, y + 342), name, fill=(200, 210, 220), font=font)
    sheet.save(os.path.join(SHOTS, "check_600x338.jpg"), quality=90)
    return 0


if __name__ == "__main__":
    sys.exit(main())

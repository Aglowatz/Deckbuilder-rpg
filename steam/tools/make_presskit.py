"""Dec 31 (Part G): the press kit, steam/presskit/index.html, a page that works offline with its pictures beside it.

    python steam/tools/make_presskit.py

Copies the eight store screenshots, the capsules, the logo and the key art into steam/presskit/images/, cuts three GIFs from
Trailer V4's real takes (trailer/_capture/shots, not in git; kept GIFs are not made again without them) and writes the page.
Nothing is uploaded. Fields in <ANGLE BRACKETS> are for the owner to fill in.
"""
import html
import os
import re
import shutil
import subprocess
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
import make_assets as kit  # noqa: E402

ROOT = kit.ROOT
STEAM = os.path.join(ROOT, "steam")
OUT = os.path.join(STEAM, "presskit")
IMAGES = os.path.join(OUT, "images")
TAKES = os.path.join(ROOT, "trailer", "_capture", "shots")

GIFS = [  # name, take, start second, length, caption
    ("gif_steal_and_throw", "v4_hook", 10.0, 6.5, "Yeet throws the boss's own Big Unit back at her for the win (a real game, turn 9)"),
    ("gif_mass_layoffs", "v4_layoffs", 0.5, 6.5, "Mass Layoffs clears the table; every pink slip is a Red Tape (a real game, turn 10)"),
    ("gif_walk_the_buffet", "v4_walk_buffet", 2.0, 5.0, "Over the bridge into the Endless Buffet"),
]
PATHS = [
    ("Beefcake", "Gym monks who keep the lights on by running in giant hamster wheels. Spend Iron, get big, hit hard."),
    ("Gourmand", "Chefs at war. Cook Ingredients into golems, second helpings and very large main courses."),
    ("Necrocrat", "The undead civil service. Tie your opponent up in Red Tape, then file the paperwork."),
    ("Refusemancer", "Junkyard druids with raccoons. Turn Garbage into growth; nothing is wasted, including your opponent."),
]
FEATURES = [
    "A 15 to 20 hour story campaign with a postgame, single-player, offline.",
    "A town, four lands and a capital to walk around in: shops, side quests, minigames, dungeons.",
    "Duels on a real board: units, spells, traps, tools and wonders; you choose your blockers.",
    "Bosses with special rules, listed on the board, whose big moves are announced a turn ahead.",
    "330+ cards to collect and keep for the whole game; beat a boss and pick one of its cards.",
    "Two-, three- and four-Path decks; brew two-Path cards from your spares.",
    "Four draft modes and a Draft of the Day, \"win this turn\" puzzles, an arena of set-piece fights.",
    "No microtransactions, no paid packs, no online account.",
]
FACTS = [
    ("Developer", "Alex Glowatz <span class=\"todo\">(placeholder from the Steam kit: confirm the name to show)</span>"),
    ("Platform", "Windows (Steam)"),
    ("Release", "Coming soon <span class=\"todo\">(no date set)</span>"),
    ("Price", "$19.99 <span class=\"todo\">(planned, not final)</span>"),
    ("Genre", "Card RPG / deckbuilding adventure with a story campaign"),
    ("Players", "Single-player"),
    ("Length", "15 to 20 hours for the story (an estimate from the campaign's own timeline model: 16.5 hours), plus a postgame"),
    ("Cards", "330+ (335 collectible cards)"),
    ("Languages", "English (interface and text; no voice acting)"),
    ("Controller", "Yes: the whole game plays with a gamepad; keyboard and mouse too"),
    ("Age", "Family friendly: cartoon fantasy card battles, comic undead, no strong language"),
    ("Made with", "Godot 4. One developer. Art made with AI image tools and edited by hand (disclosed on the store page)"),
]


def copy(source: str, name: str) -> str:
    shutil.copyfile(source, os.path.join(IMAGES, name))
    return "images/" + name


def make_gifs() -> list:
    made = []
    for name, take, start, length, caption in GIFS:
        target = os.path.join(IMAGES, name + ".gif")
        source = os.path.join(TAKES, take + ".mp4")
        if os.path.exists(source):
            # a walk changes every pixel every frame: smaller and slower, or the file is 8 MB
            shape = "fps=10,scale=480:-1" if "walk" in name else "fps=12,scale=640:-1"
            filters = shape + ":flags=lanczos,split[a][b];[a]palettegen=max_colors=160:stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle"
            subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", str(start), "-t", str(length), "-i", source, "-filter_complex", filters, target], check=True)
        if os.path.exists(target):
            made.append(("images/" + name + ".gif", caption, os.path.getsize(target)))
    return made


def main() -> int:
    os.makedirs(IMAGES, exist_ok=True)
    shots = []
    readme = open(os.path.join(STEAM, "screenshots", "README.md"), encoding="utf-8").read()
    for name in sorted(f for f in os.listdir(os.path.join(STEAM, "screenshots")) if re.match(r"\d\d_.*\.jpg$", f)):
        row = re.search(r"`%s` \| ([^|]+) \|" % re.escape(name), readme)
        shots.append((copy(os.path.join(STEAM, "screenshots", name), name), row.group(1).strip() if row else name))
    art = []
    for name, label in (("header_capsule_D_cards_right.png", "Header capsule, 920x430"), ("main_capsule_D_cards.png", "Main capsule, 1232x706"),
                        ("small_capsule_E_one_card.png", "Small capsule, 462x174"), ("vertical_capsule_D_cards.png", "Vertical capsule, 748x896"),
                        ("library_logo.png", "Logo on a clear background, 1280 wide (PNG)")):
        art.append((copy(os.path.join(STEAM, "assets", name), name), label))
    key = kit.art("TITLE-KEYART").convert("RGB")
    key.save(os.path.join(IMAGES, "key_art.jpg"), quality=92)
    art.append(("images/key_art.jpg", "Key art, %dx%d, no logo" % key.size))
    gifs = make_gifs()

    def esc(text: str) -> str:
        return html.escape(text, quote=True)

    shot_html = "".join('<figure><a href="%s" download><img src="%s" alt="%s" loading="lazy"></a><figcaption>%s</figcaption></figure>' % (p, p, esc(c), esc(c)) for p, c in shots)
    gif_html = "".join('<figure><a href="%s" download><img src="%s" alt="%s" loading="lazy"></a><figcaption>%s (%.1f MB)</figcaption></figure>' % (p, p, esc(c), esc(c), size / 1e6) for p, c, size in gifs)
    art_html = "".join('<figure class="%s"><a href="%s" download><img src="%s" alt="%s" loading="lazy"></a><figcaption>%s</figcaption></figure>' % ("logo" if "logo" in p else "", p, p, esc(c), esc(c)) for p, c in art)
    facts = "".join("<tr><th>%s</th><td>%s</td></tr>" % (k, v) for k, v in FACTS)
    paths = "".join("<li><b>%s.</b> %s</li>" % (n, esc(t)) for n, t in PATHS)
    features = "".join("<li>%s</li>" % esc(t) for t in FEATURES)
    page = """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>The Wayward Path - press kit</title>
<style>
:root{--ink:#e9e4d6;--dim:#a9a4b8;--back:#14162a;--panel:#1e2140;--gold:#f0c060;--line:#34385e}
*{box-sizing:border-box}body{margin:0;background:var(--back);color:var(--ink);font:17px/1.55 Georgia,"Times New Roman",serif}
main{max-width:1080px;margin:0 auto;padding:28px 22px 80px}
h1{font-size:40px;margin:18px 0 6px;color:var(--gold)}h2{font-size:25px;margin:44px 0 12px;color:var(--gold);border-bottom:1px solid var(--line);padding-bottom:6px}
.pitch{font-size:21px;line-height:1.45}.not{display:inline-block;background:var(--gold);color:#1a1530;font-weight:bold;padding:2px 10px;border-radius:4px;margin-right:6px}
img{max-width:100%%;height:auto;display:block;border-radius:6px}.hero{width:100%%;border:1px solid var(--line)}
table{border-collapse:collapse;width:100%%}th,td{text-align:left;vertical-align:top;padding:7px 10px;border-bottom:1px solid var(--line)}th{width:150px;color:var(--dim);font-weight:normal}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(330px,1fr));gap:16px}figure{margin:0;background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:8px}
figcaption{font-size:14px;color:var(--dim);padding:6px 2px 0}.logo img{background:repeating-conic-gradient(#2a2d50 0 25%%,#1e2140 0 50%%) 0 0/24px 24px}
a{color:var(--gold)}.todo{color:#ff9c6a;font-size:14px}ul{padding-left:22px}li{margin:4px 0}code{background:var(--panel);padding:1px 6px;border-radius:4px;font-size:15px}
.box{background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:14px 18px}
</style></head><body><main>
<img class="hero" src="images/header_capsule_D_cards_right.png" alt="The Wayward Path">
<h1>The Wayward Path</h1>
<p class="pitch"><span class="not">Not a roguelite.</span> A cozy, funny single-player card RPG you walk around in: a 15 to 20 hour story across four absurd lands, 330+ cards you collect and keep, and bosses who announce their dirty tricks.</p>
<p>You wake in a forest with no memory, a deck of cards, and soldiers looking for you. The kingdom of Pathordia once ran on four Paths that argued constantly and needed each other anyway. Then Primm, the Royal Minister of Improvements, took the throne and "perfected" them all. Walk the four lands, beat their rulers at cards, and find out who you were before the forest. Steal a boss's best card. Then throw it at him.</p>

<h2>Fact sheet</h2>
<table>%(facts)s</table>

<h2>The four Paths</h2>
<ul>%(paths)s</ul>
<p>Start on one Path. Free a land and you earn a second; later decks mix three and four.</p>

<h2>Features</h2>
<ul>%(features)s</ul>

<h2>Trailer</h2>
<div class="box"><p>Files on this PC for now (not uploaded anywhere):</p><ul>
<li>Trailer, 70 seconds, 1920x1080: <a href="../../builds/trailers/v4/v4_steam.mp4"><code>builds/trailers/v4/v4_steam.mp4</code></a></li>
<li>Short cut, 30 seconds: <a href="../../builds/trailers/v4/v4_social_coming.mp4"><code>builds/trailers/v4/v4_social_coming.mp4</code></a> (also square and vertical: <code>v4_social_coming_square.mp4</code>, <code>v4_social_coming_vertical.mp4</code>)</li>
</ul><p class="todo">Before sending this page to anyone: replace these with the trailer's public address, or put the files beside this page.</p></div>

<h2>Screenshots</h2>
<p>1920x1080. Every battle is a real game in progress: nothing was placed on the table. Click a picture to download it.</p>
<div class="grid">%(shots)s</div>

<h2>GIFs</h2>
<div class="grid">%(gifs)s</div>

<h2>Logo, capsules and key art</h2>
<div class="grid">%(art)s</div>

<h2>About the developer</h2>
<p class="todo">&lt;DEVELOPER BIO: two or three sentences. Who you are, where you are, why you made a card game with a story. Placeholder.&gt;</p>

<h2>Contact and keys</h2>
<div class="box">
<p>Press and creators: <b>&lt;CONTACT EMAIL&gt;</b></p>
<p><b>Want a key?</b> Write to the address above from the address shown on your channel or site, with a link to it, and say what you would like to make. Keys go only to addresses that a channel or outlet publishes itself.</p>
<p>You may record, stream and monetise the game, including its music.</p>
</div>
</main></body></html>
""" % {"facts": facts, "paths": paths, "features": features, "shots": shot_html, "gifs": gif_html, "art": art_html}
    with open(os.path.join(OUT, "index.html"), "w", encoding="utf-8", newline="\n") as handle:
        handle.write(page)
    total = sum(os.path.getsize(os.path.join(IMAGES, f)) for f in os.listdir(IMAGES))
    print("wrote steam/presskit/index.html: %d screenshots, %d GIFs, %d art files, images %.1f MB" % (len(shots), len(gifs), len(art), total / 1e6))
    for p, c, size in gifs:
        print("  %s %.1f MB" % (p, size / 1e6))
    return 0


if __name__ == "__main__":
    sys.exit(main())

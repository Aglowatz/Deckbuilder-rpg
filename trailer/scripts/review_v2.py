"""Trailer v2 (Dec 18): writes the owner's review file, docs/trailer/shotlist_review_v2.md, with a thumbnail for every clip.
   python trailer/scripts/review_v2.py
Reads the v2 edit files (trailer/edits/v2_*.json) and the films in trailer/_capture/shots; thumbnails go to docs/trailer/thumbs_v2.
The hand-written parts (the audit of v1, the scores, the Necrocrat candidates, the music) are in this file, below.
"""
import json
import os
import subprocess

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
DOCS = os.path.join(ROOT, "docs", "trailer")
THUMBS = os.path.join(DOCS, "thumbs_v2")
SHOTS = os.path.join(ROOT, "trailer", "_capture", "shots")

# every v2 clip scored 1-10 against the director's eleven questions, with the one-line reason
SCORES = {
    "v2_hook_steal_yeet": (9, "Two cards, one joke, a win: readable with no rules knowledge. The first second is a hand hovering over a card, not yet a pay-off."),
    "v2_walk_town": (8, "Smooth, busy, sunlit; the hero is small in frame."),
    "still_wake": (8, "The game's best single picture; one line of story."),
    "v2_talk_bertram": (7, "A funny line and a clean portrait; the type is small for a phone."),
    "world_map": (6, "Says 'a country to cross' in one look; it is a menu."),
    "capital_wheels": (6, "A different place, but pale; kept short."),
    "v2_walk_into_boss": (8, "The game's own boss entrance; big readable character art."),
    "boss_rotheart": (8, "A second boss in a different key."),
    "v2_infra_gourmand": (7, "The whole energy-and-resource idea in two plays, and the game itself says 'not enough energy'. The counters are small."),
    "v2_pick": (8, "Victory, three cards, one kept: the reward reads at once."),
    "collection_book": (7, "A wall of card art under the number."),
    "v2_deck_add": (6, "The same card found by search; short and plain."),
    "v2_big_unit": (9, "The earned card lands as a 12/12 and the whole row swings: 21 damage, lethal."),
    "v2_walk_buffet": (8, "Pink bridge, the Grand Pantry banner."),
    "v2_gour_feast": (7, "A 12/12 carved up; the twelve Ingredients arrive as small coins."),
    "v2_walk_gain": (8, "Sandstone gym town, banners."),
    "v2_beef_bulk": (9, "A 1/1 becomes an 11/1 on screen; the funniest card in the cut."),
    "v2_walk_dump": (8, "Compost Commons in autumn colours."),
    "v2_ref_recycle": (7, "The Possum grows with each click; the numbers are small."),
    "v2_walk_dna": (6, "The Lobby is dark; it reads as 'office' but not at a glance."),
    "v2_necro_layoffs": (8, "The music stops, the stamp lands, the table is fired unit by unit."),
    "v2_plague": (8, "Four attackers die at once and four Rats take their place."),
    "brewing": (6, "A handsome screen that does not move."),
    "draft_pick": (7, "Three cards, one picked: drafting in two seconds."),
    "v2_leviathan": (8, "One card fills the board."),
    "gear_loadouts": (5, "Proof that gear exists; a static page."),
    "v2_boss_quadzilla": (9, "The best character art in the game and its funniest line."),
    "v2_necro_mortimer": (8, "The CE-No. Used where Quadzilla already opened the cut."),
    "v2_talk_kestrel": (7, "'I'm a surprise.' Hero beside her, both readable."),
    "zone_freed": (7, "What the campaign is for, in the game's own words."),
}

V1_AUDIT = [
    ("hook_big_turn (two clips)", 5, "A late-game board with eleven Infrastructure and three unexplained plays. Half a second of it was a frozen picture. Replaced by the steal-and-throw."),
    ("title card", 6, "Three seconds without the game. Replaced by the wordmark over a walk through Crosspath."),
    ("still_wake", 8, "Kept."),
    ("walk_forest", 3, "Nearly black, and the walk changed direction in two snaps. Dropped."),
    ("talk_elowen", 5, "The portrait swap was caught half-way: two portraits through each other. The game was fixed; Bertram's line is funnier and is used instead."),
    ("walk_crosspath", 4, "The hero walked into the fountain and stood for two seconds. Replaced by a smooth loop."),
    ("still_memory1", 6, "A second storybook picture inside twenty seconds. Dropped: one is enough."),
    ("four zone walks", 6, "Good places, jerky walks (three key-held legs). Re-filmed on smooth paths."),
    ("beef_play / gour_play / ref_play / necro_play", 6, "One card each with no problem and no result. Replaced by plays with a visible before and after."),
    ("boss_clench, boss_rotheart", 8, "Kept (Clench re-filmed as a walk into the boss)."),
    ("zone_freed", 7, "Kept."),
    ("late_big_turn", 3, "Filmed in the Hall of Mirrors, where the second spell is refused: the shot did not show what its caption said. Dropped."),
    ("draft_pick, pack_open, brewing", 6, "Draft and brewing kept, shorter. The pack is replaced by a boss's card pick, which is how a card is earned."),
    ("collection_book, deck_station, gear_loadouts", 6, "Kept as the middle of a story now: earn, collect, build, play."),
    ("talk_kestrel, talk_bertram", 4, "The hero stood on the person he was talking to. The game was fixed and both were re-filmed."),
    ("puzzle, trials, quest_log, world_map, capital_walk", 5, "Menus and a grey road. Only the map is kept."),
    ("end card", 7, "Kept, with the claims the game can back."),
]

NECRO = [
    ("v2_necro_layoffs", 3.4, "Board: Mass Layoffs", "**Chosen.** The card's art is a rubber stamp; it fires every unit on the table one at a time, each with the game's own stamp-and-rip sound, which carries the silence."),
    ("v2_necro_ghosttown", 2.2, "Board: Ghost Town and a Requisition Form", "The truest 'file paperwork' (a form is filed and two cards are drawn), but small on screen: one coin and two cards."),
    ("v2_necro_prudence", 3.2, "Gatekeeper: Prudence Pallor", "'Your number is zero, as it always is. Please hold.' The funniest line; too small to read in 1.6 seconds."),
    ("v2_necro_mortimer", 3.2, "Boss: Mortimer Grimsby, CE-No", "'The answer is no.' Strong art; used in opening C's cut in place of the second boss."),
    ("v2_walk_dna", 3.0, "Zone: the Lobby of the D.N.A.", "Used as the lead-in to the stamp, under 'NECROCRATS -'."),
]


def thumb(shot: str, seconds: float, name: str) -> str:
    os.makedirs(THUMBS, exist_ok=True)
    film = os.path.join(SHOTS, f"{shot}.mp4")
    target = os.path.join(THUMBS, f"{name}.jpg")
    if os.path.exists(film):
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", f"{seconds:.3f}", "-i", film, "-frames:v", "1", "-vf", "scale=360:-2", "-q:v", "6", target], check=False)
    return f"thumbs_v2/{name}.jpg" if os.path.exists(target) else ""


def cut_table(edit: dict, prefix: str, upto: float = 1e9) -> list:
    lines = ["| Time | Picture | Shot | On screen | Why it is there | Score |", "|---|---|---|---|---|---|"]
    time = 0.0
    for index, clip in enumerate(edit["timeline"]):
        length = clip["duration"] if "card" in clip else clip["out"] - clip["in"]
        if time >= upto:
            break
        words = [c["text"] for c in edit.get("captions", []) if time - 0.01 <= c["at"] < time + length]
        if "shot" in clip:
            picture = thumb(clip["shot"], clip["in"] + length * 0.6, f"{prefix}_{index:02d}")
            score = SCORES.get(clip["shot"], (0, ""))
            lines.append(f"| {time:.1f}-{time + length:.1f} | ![]({picture}) | `{clip['shot']}` {clip['in']:.2f}-{clip['out']:.2f} | {' / '.join(words)} | {clip.get('note', '')} | {score[0]} |")
        else:
            lines.append(f"| {time:.1f}-{time + length:.1f} | (end card) | the wordmark on the title art | {edit['end_card']['recap']} / {edit['end_card']['call_to_action']} | {clip.get('note', '')} | 7 |")
        time += length
    return lines


def main() -> None:
    def load(name):
        with open(os.path.join(ROOT, "trailer", "edits", f"{name}.json"), encoding="utf8") as handle:
            return json.load(handle)
    story = load("v2_story_75s")
    out = ["# Trailer v2: the shot list for review (Dec 18)", "",
           "Every clip of the v2 cuts with a picture, what is on screen and why. The files are in `builds/trailers/v2/`. Written by `python trailer/scripts/review_v2.py` from the edit files; the cut itself is described once in `trailer/scripts/build_v2_edits.py`.", "",
           "All cuts are on one grid: 150 BPM, a beat is 0.4 s. Each is 75.2 s (the teaser 30.4 s), 1920x1080 at 60 fps.", "",
           "## The audit of v1", "", "Each v1 shot scored 1 to 10 against the director's questions, and what became of it.", "",
           "| v1 shot | Score | Verdict |", "|---|---|---|"]
    out += [f"| {name} | {score} | {verdict} |" for name, score, verdict in V1_AUDIT]
    out += ["", "## The primary cut: `v2_story_75s.mp4`", "", f"Music: {story['music']['why']} The alternate-music version, `v2_story_75s_alt_music.mp4`, is the same picture.", ""]
    out += cut_table(story, "story")
    scored = [SCORES[c["shot"]][0] for c in story["timeline"] if "shot" in c and c["shot"] in SCORES]
    out += ["", f"Mean clip score {sum(scored) / len(scored):.1f} (v1's shots averaged about 5.5). Weakest: " + ", ".join(sorted({c["shot"] for c in story["timeline"] if "shot" in c and SCORES.get(c["shot"], (9,))[0] <= 6})) + ".", "",
            "### Why each clip scored as it did", "", "| Shot | Score | Reason |", "|---|---|---|"]
    seen = []
    for clip in story["timeline"]:
        if "shot" in clip and clip["shot"] not in seen:
            seen.append(clip["shot"])
            out.append(f"| `{clip['shot']}` | {SCORES[clip['shot']][0]} | {SCORES[clip['shot']][1]} |")
    out += ["", "## The three openings (the first 9.6 s; the rest of each cut is the primary cut)", ""]
    for name, title in [("v2_opening_a_combo", "A. A card combination (this is the primary cut's opening)"), ("v2_opening_b_explore", "B. Exploring into battle"), ("v2_opening_c_character", "C. A funny character into combat")]:
        out += [f"### {title}: `{name}.mp4`", ""] + cut_table(load(name), name.replace("v2_opening_", "open_"), 9.6) + [""]
    out += ["In C's cut the second boss at 59.2 s is Mortimer Grimsby, since Baron Quadzilla has already opened it.", "",
            "## The new Necrocrat scene: five candidates", "", "| Picture | Candidate | Verdict |", "|---|---|---|"]
    for shot, at, title, verdict in NECRO:
        out.append(f"| ![]({thumb(shot, at, 'necro_' + shot)}) | {title} (`{shot}`) | {verdict} |")
    out += ["", "A sixth, Become Useful at Work (one accountant becomes four Zombie Temps), could not be staged: the click on the unit to destroy did nothing in the trailer run. It is listed in `game_improvements.md`.", "",
            "To try another candidate in the gap: `python trailer/scripts/build_v2_edits.py --necro=ghosttown` (or `prudence`, `mortimer`), then render.", "",
            "## The teaser: `v2_teaser_30s.mp4`", ""]
    out += cut_table(load("v2_teaser_30s"), "teaser")
    out += ["", "## Music", "",
            "Two options, both on the same grid, both with a dead stop at 46.4 s and silence to 48.0 s for the stamp (17.6 to 19.2 s in the teaser). Full notes, the ranking of the game's 126 tracks and the cue sheet: `trailer/music/audition.md`, `trailer/music/cues.json`, `trailer/music/README.md`.", "",
            "| Option | File | What it is |", "|---|---|---|",
            "| A (primary) | `trailer/music/out/TRAILER-V2-A.ogg` | Written for this cut with the game's own music tools: a hit on every landmark, a two-bar colour for each Path, a key lift at 57.6 s, a final hit at 70.4 s. |",
            "| B (alternate) | `trailer/music/out/TRAILER-V2-B.ogg` | An edit of the game's `MUS-BEEF-DUN-BATTLE` (exactly 150 BPM): real game music, exciting from the first bar, one colour throughout. |", "",
            "The five best game tracks for a trailer, by measured tempo and drive: MUS-BEEF-DUN-BATTLE (150 BPM), MUS-PANDA-BATTLE (146), MUS-MINIGAME-REF (150), MUS-LAB-EXP (150), MUS-REF-BATTLE (144). v1's MUS-TOWN-BATTLE ranks 48th of 126.", "",
            "Nobody has listened to either option: they were judged by measurement (onsets a second, loudness, where the hits fall). Option A has 2.6 times v1's onsets a second.", ""]
    with open(os.path.join(DOCS, "shotlist_review_v2.md"), "w", encoding="utf8", newline="\n") as handle:
        handle.write("\n".join(out) + "\n")
    print(f"docs/trailer/shotlist_review_v2.md: {len(out)} lines")


if __name__ == "__main__":
    main()

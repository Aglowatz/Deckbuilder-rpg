"""Trailer v2 (Dec 18): writes the v2 edit files from one description of the cut.
   python trailer/scripts/build_v2_edits.py            ->  trailer/edits/v2_*.json

The six v2 cuts share most of their clips (three openings, two music options, a teaser), so they are built from one table here and the
edit files are its output: change the cut here, run this, then render the edits as usual (trailer/README.md).

Every clip sits on the music's grid: 150 BPM, a beat is 0.4 s (24 frames), a bar 1.6 s. A clip is (shot, start in the shot, beats).
Where a shot has a mark (`mark land` in its script), a start can be given from the mark: ("land", -0.8) = 0.8 s before it.
"""
import json
import os
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
BEAT = 0.4
CARDS = "330+"  # 335 collectible cards counted on Dec 18 (docs/trailer/v2_working_notes.md): rounded down, never up
STAMP = "assets/audio/sfx/necro/stamp_03.wav"


def marks(shot: str) -> dict:
    path = os.path.join(ROOT, "trailer", "_capture", "shots", f"{shot}.json")
    if not os.path.exists(path):
        return {}
    with open(path, encoding="utf8") as handle:
        return json.load(handle).get("marks", {})


def clip(shot: str, start, beats: float, **more) -> dict:
    """One clip: `start` is seconds into the shot, or (mark, offset)."""
    if isinstance(start, tuple):
        found = marks(shot).get(start[0])
        begin = (found if found is not None else start[2] if len(start) > 2 else 0.0) + start[1]
    else:
        begin = start
    begin = max(0.0, round(begin, 3))
    entry = {"shot": shot, "in": begin, "out": round(begin + beats * BEAT, 3)}
    entry.update(more)
    return entry


def cap(text: str, at: float, length: float, style: str = "big", position: str = "bottom", **more) -> dict:
    entry = {"text": text, "at": round(at, 3), "for": round(length, 3), "style": style, "position": position}
    entry.update(more)
    return entry


# ---- the three openings: 0.0 to 9.6 s (24 beats). Each ends on the same walk through Crosspath under the game's name. ----------------

TITLE_WALK = clip("v2_walk_town", 0.0, 8, note="Crosspath in daylight under the wordmark: a card game AND a place to walk round, inside ten seconds.")
TITLE = cap("A single-player deckbuilding RPG", 6.6, 2.9, style="title")

YEET = dict(note="The pay-off: Yeet throws the stolen 12/12 at its old owner. 12 HP to nothing, Victory.", volume=1.0)

OPENINGS = {
    "A": {
        "why": "A. A card combination: steal their best card, then throw it at them.",
        "clips": [
            clip("v2_hook_steal_yeet", ("steal", -2.1), 8, volume=1.0, note="The problem and the decision in one look: you are at 5 HP, they have a 12/12. Unconscionable Contract signs it over."),
            clip("v2_hook_steal_yeet", ("yeet", -0.1), 8, **YEET),
            TITLE_WALK,
        ],
        "captions": [cap("Steal their best card.", 0.5, 2.5), cap("Then throw it at them.", 3.5, 2.6), TITLE],
    },
    "B": {
        "why": "B. Exploring into battle: over the bridge into the Gainlands, the boss steps in, and the fight is won with his own card.",
        "clips": [
            clip("v2_walk_into_boss", 0.3, 5, note="First frame: the hero already walking into the Gainlands."),
            clip("v2_walk_into_boss", ("intro", 0.3), 5, focus=[0.4, 0.5], note="The game's own boss entrance."),
            clip("v2_hook_steal_yeet", ("yeet", 0.7), 6, **YEET),
            TITLE_WALK,
        ],
        "captions": [cap("Explore.", 0.3, 1.6), cap("Pick a fight.", 2.2, 1.7), cap("Win it with their own card.", 4.2, 2.1), TITLE],
    },
    "C": {
        "why": "C. A funny character into combat: Baron Quadzilla's entrance line, then the throw.",
        "clips": [
            clip("v2_boss_quadzilla", ("intro", 0.2), 8, focus=[0.35, 0.5], note="The Leg Press Lord, in the game's own boss entrance."),
            clip("v2_hook_steal_yeet", ("yeet", -0.1), 8, **YEET),
            TITLE_WALK,
        ],
        "captions": [cap("“Nobody. Skips. Leg day.”", 0.4, 2.7, style="story", position="bottom"), cap("So throw his champion at him.", 3.5, 2.6), TITLE],
    },
}

# ---- the body: 9.6 to 75.2 s. Times in the captions are trailer seconds. ---------------------------------------------------------------

def body(necro: str = "layoffs", second_boss: str = "v2_boss_quadzilla") -> tuple:
    necro_clips = {
        "layoffs": clip("v2_necro_layoffs", ("layoffs", 0.7), 4, volume=1.0, note="The music stops. Mass Layoffs: every unit on the table gets its pink slip."),
        "ghosttown": clip("v2_necro_ghosttown", ("stamp", -0.5), 4, volume=1.0, note="The music stops. A Ghost Town stamps out a Red Tape."),
        "prudence": clip("v2_necro_prudence", ("intro", 0.3), 4, volume=1.0, focus=[0.35, 0.5], note="The music stops. Prudence Pallor: your number is zero."),
        "mortimer": clip("v2_necro_mortimer", ("intro", 0.3), 4, volume=1.0, focus=[0.35, 0.5], note="The music stops. Mortimer Grimsby, CE-No."),
    }
    clips = [
        # the adventure: 9.6 - 22.4
        clip("still_wake", 2.0, 6, transition="crossfade", fade=0.3, push=0.04, volume=0.3, focus=[0.42, 0.4], note="The game's own first picture and caption: where the story starts."),
        clip("v2_talk_bertram", 1.3, 10, focus=[0.4, 0.6], note="A person worth meeting: Bertram's Security Protocol One. The hero stands beside him, one clean portrait."),
        clip("world_map", 1.6, 4, note="The country: four lands round Crosspath, the Capital above."),
        clip("capital_wheels", 1.2, 4, note="The Capital."),
        clip("v2_walk_into_boss", ("intro", 0.3), 4, focus=[0.4, 0.5], note="A boss steps in."),
        clip("boss_rotheart", ("intro", 0.3), 4, focus=[0.4, 0.5], note="And another."),
        # infrastructure and resources: 22.4 - 28.8
        clip("v2_infra_gourmand", 1.0, 4, focus=[0.45, 0.8], volume=1.0, note="The problem: Toro Toro cannot be played. The game says why."),
        clip("v2_infra_gourmand", ("infra", -0.3), 12, push=0.05, focus=[0.45, 0.8], volume=1.0,
             note="Infrastructure, energy and a Path resource in one play: Toro Toro needs 3 energy and 3 Ingredients, you have 2 and 2. The Feastforge gives both."),
        # the collection: 28.8 - 35.2
        clip("v2_pick", 2.0, 4, focus=[0.5, 0.5], volume=1.0, note="A beaten boss's pick: The Big Unit, kept."),
        clip("collection_book", 2.4, 3, note="The collection."),
        clip("v2_deck_add", 1.5, 3, focus=[0.3, 0.4], note="Found in the Deck Station and put in the deck."),
        clip("v2_big_unit", ("land", -1.0), 3, volume=1.0, note="The same card, played: 12/12 for one energy."),
        clip("v2_big_unit", ("attack", -0.2), 3, volume=1.0, note="And what it does."),
        # the four Paths: 35.2 - 48.0
        clip("v2_walk_buffet", 1.2, 3, note="The Endless Buffet."),
        clip("v2_gour_feast", ("carve", -0.9), 5, volume=1.0, note="The Cullinator carves a 12/12 into twelve Ingredients."),
        clip("v2_walk_gain", 1.0, 3, note="The Gainlands."),
        clip("v2_beef_bulk", ("pump", -0.9), 5, volume=1.0, note="GLP-100: a 1/1 Gym Bro becomes an 11/1."),
        clip("v2_walk_dump", 1.0, 3, note="The Verdant Dump."),
        clip("v2_ref_recycle", 0.6, 5, volume=1.0, note="The Possum Prowler eats five Garbage and grows with each."),
        clip("v2_walk_dna", 1.4, 4, note="The Department of Necrotic Affairs: the Lobby."),
        necro_clips[necro],
        # the finale: 48.0 - 70.4
        clip("v2_plague", ("plague", -1.2), 8, volume=1.0, note="A reversal with a two-Path card: Plague Season clears their side and leaves you the Rats."),
        clip("brewing", 2.4, 4, note="Auntie Alembic brews two-Path cards."),
        clip("draft_pick", 1.2, 4, note="A draft at Trey Pickett's table."),
        clip("v2_leviathan", ("land", -1.0), 8, volume=1.0, note="One card, a whole engine: a 7/7, two Garbage, two Rats, two Ingredients."),
        clip("gear_loadouts", 2.4, 4, note="Gear and the character page."),
        clip(second_boss, ("intro", 0.3), 4, focus=[0.35, 0.5], note="One more boss, for the smile."),
        clip("v2_talk_kestrel", 1.2, 5, focus=[0.4, 0.6], note="Kestrel: 'I'm a surprise.'"),
        clip("v2_ref_recycle", ("big", 2.7), 3, volume=1.0, note="The 12/12 Possum swings."),
        clip("v2_beef_bulk", ("attack", -0.6), 8, volume=1.0, note="The finish: the 12/1 Gym Bro swings for everything. Victory."),
        clip("zone_freed", 0.4, 8, volume=0.8, note="What winning is for: a land freed."),
        {"card": "end", "duration": 4.8, "note": "The name, what it is, where to find it. The music's last hit lands on the cut."},
    ]
    captions = [
        cap("A 15-20 hour story campaign", 16.2, 2.8),
        cap("Bosses with opinions", 19.4, 2.8),
        cap("Not enough energy...", 22.7, 1.9, style="story", position="top"),
        cap("Build infrastructure.", 24.9, 1.8, position="top"),
        cap("Spend Ingredients. Go big.", 26.9, 1.8, position="top"),
        cap("Earn a card.", 28.9, 1.4),
        cap(f"Collect {CARDS} cards", 30.5, 2.2),
        cap("Then play it.", 32.9, 2.2),
        cap("Gourmands - Feast.", 35.4, 2.9, style="path", color="gourmand", sub="The Endless Buffet"),
        cap("Beefcakes - Bulk up.", 38.6, 2.9, style="path", color="beefcake", sub="The Gainlands"),
        cap("Refusemancers - Recycle.", 41.8, 2.9, style="path", color="refusemancer", sub="The Verdant Dump"),
        cap("Necrocrats -", 45.0, 1.4, style="path", color="necrocrat", sub="The Department of Necrotic Affairs"),
        cap("File paperwork.", 47.2, 0.8, style="stamp", color="necrocrat"),
        cap("Mix the Paths.", 48.3, 2.7),
        cap("Brew. Draft. Experiment.", 51.4, 2.8),
        cap("One card. A whole engine.", 54.7, 2.7),
        cap("Keep every card you earn.", 57.8, 1.3),
        cap("Free the four lands.", 67.5, 2.6),
    ]
    return clips, captions


END_CARD = {"recap": f"Single-player · {CARDS} cards to keep · No microtransactions", "call_to_action": "Coming to Steam", "alternate_call_to_action": "Wishlist now",
            "note": "to switch, put the alternate wording in call_to_action"}

MUSIC = {
    "A": {"file": "trailer/music/out/TRAILER-V2-A.ogg", "why": "Option A, written for this cut (trailer/music/trailer_v2.py): 150 BPM, a hit on every landmark, a dead stop at 46.4 s for the stamp."},
    "B": {"file": "trailer/music/out/TRAILER-V2-B.ogg", "why": "Option B, an edit of the game's own MUS-BEEF-DUN-BATTLE (trailer/music/build_option_b.py): the same grid and the same stop."},
    "A_TEASER": {"file": "trailer/music/out/TRAILER-V2-A-TEASER.ogg", "why": "Option A's teaser cue, from the same score."},
}


def edit(name: str, notes: str, music: str, timeline: list, captions: list, stamp_at: float) -> dict:
    return {
        "name": name,
        "notes": notes,
        "fps": 60,
        "shots": "trailer/shots/shots.json",
        "out": f"builds/trailers/v2/{name}",
        "loudness": -14,
        "music": {**MUSIC[music], "start": 0, "bpm": 150, "beat_offset": 0, "volume": 0.9, "fade_in": 0, "fade_out": 0},
        "snap": False,
        "sfx": {"volume": 0.7},
        "sounds": [{"file": STAMP, "at": stamp_at, "volume": 1.0, "gain_db": 14, "note": "the Necrocrats' own rubber stamp, alone in the music's gap"}],
        "captions": sorted(captions, key=lambda entry: entry["at"]),
        "end_card": END_CARD,
        "timeline": timeline,
    }


def story(name: str, opening: str, music: str, necro: str = "layoffs") -> dict:
    start = OPENINGS[opening]
    clips, captions = body(necro, "v2_boss_quadzilla" if opening != "C" else "v2_necro_mortimer")
    return edit(name, f"Trailer v2, 75.2 s. Opening {start['why']} Music: {MUSIC[music]['why']}", music, start["clips"] + clips, start["captions"] + captions, 47.2)


def teaser(necro: str = "layoffs") -> dict:
    clips, captions = body(necro)
    first = next(index for index, entry in enumerate(clips) if entry.get("shot") == "v2_walk_buffet")
    paths = clips[first:first + 8]
    shift = 35.2 - 6.4
    timeline = [
        clip("v2_hook_steal_yeet", ("steal", -2.1), 8, volume=1.0, note="Steal their best card."),
        clip("v2_hook_steal_yeet", ("yeet", -0.1), 8, **YEET),
        *paths,
        clip("v2_plague", ("plague", -1.2), 6, volume=1.0, note="A reversal with a two-Path card."),
        clip("v2_pick", 2.0, 4, volume=1.0, note="A new card, kept."),
        clip("v2_beef_bulk", ("attack", -0.6), 6, volume=1.0, note="The finish. Victory."),
        {"card": "end", "duration": 4.8, "note": "The name and where to find it."},
    ]
    caps = [cap("Steal their best card.", 0.5, 2.5), cap("Then throw it at them.", 3.5, 2.6)]
    for entry in captions:
        if 35.2 <= entry["at"] < 48.0:
            caps.append({**entry, "at": round(entry["at"] - shift, 3)})
    caps += [cap("Mix the Paths.", 19.4, 2.0), cap(f"Collect {CARDS} cards", 21.7, 1.5), cap("A single-player deckbuilding RPG", 23.4, 2.1)]
    return edit("v2_teaser_30s", "Trailer v2, the 30.4 s teaser: the hook, the four Paths with the stamp, a reversal, a new card, a win.", "A_TEASER", timeline, caps, 18.4)


def main() -> None:
    necro = "layoffs"
    for argument in sys.argv[1:]:
        if argument.startswith("--necro="):
            necro = argument.split("=", 1)[1]
    edits = [
        story("v2_story_75s", "A", "A", necro),
        story("v2_story_75s_alt_music", "A", "B", necro),
        story("v2_opening_a_combo", "A", "A", necro),
        story("v2_opening_b_explore", "B", "A", necro),
        story("v2_opening_c_character", "C", "A", necro),
        teaser(necro),
    ]
    for entry in edits:
        seconds = sum((part["out"] - part["in"]) if "shot" in part else part["duration"] for part in entry["timeline"])
        target = os.path.join(ROOT, "trailer", "edits", f"{entry['name']}.json")
        with open(target, "w", encoding="utf8", newline="\n") as handle:
            json.dump(entry, handle, indent=2, ensure_ascii=False)
            handle.write("\n")
        print(f"{entry['name']}: {len(entry['timeline'])} clips, {seconds:.1f} s")


if __name__ == "__main__":
    main()

"""Trailer v2b (Dec 30): v2 with the two faults of the Dec 28 review fixed and the fastest cuts slowed.
   python trailer/scripts/build_v2b_edits.py            ->  trailer/edits/v2b_*.json   (films go to builds/trailers/v2b/)

v2 stays as it is (build_v2_edits.py, trailer/edits/v2_*.json, builds/trailers/v2/). This file reuses v2's openings, music, end card
and grid and replaces only the body:

1. 17.6 s, the blown-out shot: `capital_wheels` was filmed with the camera inside a wall of the Transit Yards (white, stippled by
   the occlusion fade). Replaced by `v2b_walk_capital`: the Gate Plaza with its fountain and statues, filmed Dec 30.
2. 22.4 s, the error message: the clip showed the game's "Not enough energy: it needs 3 and you have 2" hint over a card that
   could not be played yet, under the caption "Not enough energy...". The hint is correct in the game; in a trailer it reads as
   an error. `v2b_infra_gourmand` is the same play filmed without that hover, as one unbroken 6.4 s clip, and the caption is gone.
3. The fastest cuts (1.2 s, three beats) are now 1.6 s or longer: the four walks into the lands, the collection run and the
   Possum's swing. The Deck Station clip (1.2 s) is dropped to make the room. No clip in the film is shorter than 1.6 s.

Every clip still sits on the music's grid and every landmark of the score is where it was: 9.6, 22.4, 28.8, 35.2, the stop at
46.4 with the stamp at 47.2, 48.0, 64.0, 70.4, 75.2 s.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_v2_edits as v2  # noqa: E402

clip, cap, BEAT, CARDS = v2.clip, v2.cap, v2.BEAT, v2.CARDS
MIN_BEATS = 4


def body(necro: str = "layoffs", second_boss: str = "v2_boss_quadzilla") -> tuple:
    necro_clips = {
        "layoffs": clip("v2_necro_layoffs", ("layoffs", 0.7), 4, volume=1.0, note="The music stops. Mass Layoffs: every unit on the table gets its pink slip."),
        "mortimer": clip("v2_necro_mortimer", ("intro", 0.3), 4, volume=1.0, focus=[0.35, 0.5], note="The music stops. Mortimer Grimsby, CE-No."),
    }
    clips = [
        # the adventure: 9.6 - 22.4 (32 beats)
        clip("still_wake", 2.0, 5, transition="crossfade", fade=0.3, push=0.04, volume=0.3, focus=[0.42, 0.4], note="The game's own first picture and caption: where the story starts."),
        clip("v2_talk_bertram", 1.3, 9, focus=[0.4, 0.6], note="A person worth meeting: Bertram's Security Protocol One."),
        clip("world_map", 1.4, 5, note="The country: four lands round Crosspath, the Capital above. (2.0 s, was 1.6)"),
        clip("v2b_walk_capital", 1.8, 5, note="The Capital: the Gate Plaza, its fountain and statues. (v2: capital_wheels, filmed from inside a wall)"),
        clip("v2_walk_into_boss", ("intro", 0.3), 4, focus=[0.4, 0.5], note="A boss steps in."),
        clip("boss_rotheart", ("intro", 0.3), 4, focus=[0.4, 0.5], note="And another."),
        # infrastructure and resources: 22.4 - 28.8 (16 beats, one unbroken clip)
        clip("v2b_infra_gourmand", ("infra", -1.1), 16, push=0.05, focus=[0.45, 0.8], volume=1.0,
             note="Infrastructure, energy and a Path resource in one play: the Feastforge is laid, then Toro Toro (3 energy, 3 Ingredients) can be played. No 'cannot play' hint on screen."),
        # the collection: 28.8 - 35.2 (16 beats; the 1.2 s Deck Station clip is gone, every clip is 1.6 s)
        clip("v2_pick", 2.0, 4, focus=[0.5, 0.5], volume=1.0, note="A beaten boss's pick: The Big Unit, kept."),
        clip("collection_book", 2.2, 4, note="The collection."),
        clip("v2_big_unit", ("land", -1.2), 4, volume=1.0, note="The same card, played: 12/12 for one energy."),
        clip("v2_big_unit", ("attack", -0.4), 4, volume=1.0, note="And what it does."),
        # the four Paths: 35.2 - 48.0 (32 beats; each walk 1.6 s, was 1.2)
        clip("v2_walk_buffet", 1.2, 4, note="The Endless Buffet."),
        clip("v2_gour_feast", ("carve", -0.6), 4, volume=1.0, note="The Cullinator carves a 12/12 into twelve Ingredients."),
        clip("v2_walk_gain", 1.0, 4, note="The Gainlands."),
        clip("v2_beef_bulk", ("pump", -0.6), 4, volume=1.0, note="GLP-100: a 1/1 Gym Bro becomes an 11/1."),
        clip("v2_walk_dump", 1.0, 4, note="The Verdant Dump."),
        clip("v2_ref_recycle", 0.8, 4, volume=1.0, note="The Possum Prowler eats five Garbage and grows with each."),
        clip("v2_walk_dna", 1.4, 4, note="The Department of Necrotic Affairs: the Lobby."),
        necro_clips[necro],
        # the finale: 48.0 - 70.4 (56 beats; the Possum's swing 1.6 s, was 1.2)
        clip("v2_plague", ("plague", -1.2), 8, volume=1.0, note="A reversal with a two-Path card: Plague Season clears their side and leaves you the Rats."),
        clip("brewing", 2.4, 4, note="Auntie Alembic brews two-Path cards."),
        clip("draft_pick", 1.2, 4, note="A draft at Trey Pickett's table."),
        clip("v2_leviathan", ("land", -1.0), 8, volume=1.0, note="One card, a whole engine: a 7/7, two Garbage, two Rats, two Ingredients."),
        clip("gear_loadouts", 2.4, 4, note="Gear and the character page."),
        clip(second_boss, ("intro", 0.3), 4, focus=[0.35, 0.5], note="One more boss, for the smile."),
        clip("v2_talk_kestrel", 1.2, 4, focus=[0.4, 0.6], note="Kestrel: 'I'm a surprise.'"),
        clip("v2_ref_recycle", ("big", 2.5), 4, volume=1.0, note="The 12/12 Possum swings."),
        clip("v2_beef_bulk", ("attack", -0.6), 8, volume=1.0, note="The finish: the 12/1 Gym Bro swings for everything. Victory."),
        clip("zone_freed", 0.4, 8, volume=0.8, note="What winning is for: a land freed."),
        {"card": "end", "duration": 4.8, "note": "The name, what it is, where to find it. The music's last hit lands on the cut."},
    ]
    captions = [
        cap("A 15-20 hour story campaign", 15.4, 3.6),
        cap("Bosses with opinions", 19.4, 2.8),
        cap("Build infrastructure.", 22.6, 2.6, position="top"),
        cap("Spend Ingredients. Go big.", 25.9, 2.7, position="top"),
        cap("Earn a card.", 28.9, 1.4),
        cap(f"Collect {CARDS} cards", 30.5, 1.4),
        cap("Then play it.", 32.1, 2.9),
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


def renamed(entry: dict, name: str, wishlist: bool = False) -> dict:
    entry = dict(entry)
    entry["name"] = name
    entry["out"] = f"builds/trailers/v2b/{name}"
    entry["notes"] = entry["notes"].replace("Trailer v2,", "Trailer v2b (Dec 30: the Capital shot and the 'Not enough energy' clip replaced, the fastest cuts slowed),", 1)
    if wishlist:
        entry["end_card"] = {**entry["end_card"], "call_to_action": "Wishlist now on Steam", "alternate_call_to_action": "Coming to Steam"}
    return entry


def film_seconds(shot: str) -> float:
    path = os.path.join(v2.ROOT, "trailer", "_capture", "shots", f"{shot}.json")
    with open(path, encoding="utf8") as handle:
        return float(json.load(handle)["duration"])


def check(entry: dict) -> list:
    """Every clip inside its film, none shorter than 1.6 s, the landmarks where the music has them."""
    problems = []
    at = 0.0
    starts = {}
    for part in entry["timeline"]:
        if "shot" in part:
            length = part["out"] - part["in"]
            if part["out"] > film_seconds(part["shot"]) + 0.001:
                problems.append(f"{part['shot']}: out {part['out']} is past its film ({film_seconds(part['shot'])} s)")
            if length < MIN_BEATS * BEAT - 0.001:
                problems.append(f"{part['shot']} at {at:.1f} s: {length:.1f} s is shorter than {MIN_BEATS * BEAT:.1f} s")
            if abs(round(at / BEAT) * BEAT - at) > 0.002:
                problems.append(f"{part['shot']} at {at:.3f} s is off the beat")
            starts.setdefault(part["shot"], []).append(round(at, 3))
        else:
            length = part["duration"]
        at += length
    for name in ("capital_wheels", "v2_infra_gourmand", "v2_deck_add"):
        if name in starts:
            problems.append(f"{name} is still in the cut")
    if any("energy" in caption["text"].lower() for caption in entry["captions"]):
        problems.append("a caption still says 'Not enough energy'")
    return problems


def main() -> None:
    v2.body = body  # v2's story() and teaser() build from this body
    made = [
        renamed(v2.story("v2_story_75s", "A", "A"), "v2b_story_75s"),
        renamed(v2.story("v2_story_75s", "A", "A"), "v2b_story_75s_wishlist", wishlist=True),
        renamed(v2.story("v2_story_75s_alt_music", "A", "B"), "v2b_story_75s_alt_music"),
        renamed(v2.story("v2_opening_b_explore", "B", "A"), "v2b_opening_b_explore"),
        renamed(v2.story("v2_opening_c_character", "C", "A"), "v2b_opening_c_character"),
        renamed(v2.teaser(), "v2b_teaser_30s"),
        renamed(v2.teaser(), "v2b_teaser_30s_wishlist", wishlist=True),
    ]
    bad = 0
    for entry in made:
        seconds = sum((part["out"] - part["in"]) if "shot" in part else part["duration"] for part in entry["timeline"])
        shortest = min(part["out"] - part["in"] for part in entry["timeline"] if "shot" in part)
        target = os.path.join(v2.ROOT, "trailer", "edits", f"{entry['name']}.json")
        with open(target, "w", encoding="utf8", newline="\n") as handle:
            json.dump(entry, handle, indent=2, ensure_ascii=False)
            handle.write("\n")
        problems = check(entry)
        bad += len(problems)
        print(f"{entry['name']}: {len(entry['timeline'])} clips, {seconds:.1f} s, shortest clip {shortest:.1f} s" + ("" if not problems else "  PROBLEMS: " + "; ".join(problems)))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()

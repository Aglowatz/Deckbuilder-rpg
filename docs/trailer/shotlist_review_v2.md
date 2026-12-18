# Trailer v2: the shot list for review (Dec 18)

Every clip of the v2 cuts with a picture, what is on screen and why. The files are in `builds/trailers/v2/`. Written by `python trailer/scripts/review_v2.py` from the edit files; the cut itself is described once in `trailer/scripts/build_v2_edits.py`.

All cuts are on one grid: 150 BPM, a beat is 0.4 s. Each is 75.2 s (the teaser 30.4 s), 1920x1080 at 60 fps.

## The audit of v1

Each v1 shot scored 1 to 10 against the director's questions, and what became of it.

| v1 shot | Score | Verdict |
|---|---|---|
| hook_big_turn (two clips) | 5 | A late-game board with eleven Infrastructure and three unexplained plays. Half a second of it was a frozen picture. Replaced by the steal-and-throw. |
| title card | 6 | Three seconds without the game. Replaced by the wordmark over a walk through Crosspath. |
| still_wake | 8 | Kept. |
| walk_forest | 3 | Nearly black, and the walk changed direction in two snaps. Dropped. |
| talk_elowen | 5 | The portrait swap was caught half-way: two portraits through each other. The game was fixed; Bertram's line is funnier and is used instead. |
| walk_crosspath | 4 | The hero walked into the fountain and stood for two seconds. Replaced by a smooth loop. |
| still_memory1 | 6 | A second storybook picture inside twenty seconds. Dropped: one is enough. |
| four zone walks | 6 | Good places, jerky walks (three key-held legs). Re-filmed on smooth paths. |
| beef_play / gour_play / ref_play / necro_play | 6 | One card each with no problem and no result. Replaced by plays with a visible before and after. |
| boss_clench, boss_rotheart | 8 | Kept (Clench re-filmed as a walk into the boss). |
| zone_freed | 7 | Kept. |
| late_big_turn | 3 | Filmed in the Hall of Mirrors, where the second spell is refused: the shot did not show what its caption said. Dropped. |
| draft_pick, pack_open, brewing | 6 | Draft and brewing kept, shorter. The pack is replaced by a boss's card pick, which is how a card is earned. |
| collection_book, deck_station, gear_loadouts | 6 | Kept as the middle of a story now: earn, collect, build, play. |
| talk_kestrel, talk_bertram | 4 | The hero stood on the person he was talking to. The game was fixed and both were re-filmed. |
| puzzle, trials, quest_log, world_map, capital_walk | 5 | Menus and a grey road. Only the map is kept. |
| end card | 7 | Kept, with the claims the game can back. |

## The primary cut: `v2_story_75s.mp4`

Music: Option A, written for this cut (trailer/music/trailer_v2.py): 150 BPM, a hit on every landmark, a dead stop at 46.4 s for the stamp. The alternate-music version, `v2_story_75s_alt_music.mp4`, is the same picture.

| Time | Picture | Shot | On screen | Why it is there | Score |
|---|---|---|---|---|---|
| 0.0-3.2 | ![](thumbs_v2/story_00.jpg) | `v2_hook_steal_yeet` 1.13-4.33 | Steal their best card. | The problem and the decision in one look: you are at 5 HP, they have a 12/12. Unconscionable Contract signs it over. | 9 |
| 3.2-6.4 | ![](thumbs_v2/story_01.jpg) | `v2_hook_steal_yeet` 9.92-13.12 | Then throw it at them. | The pay-off: Yeet throws the stolen 12/12 at its old owner. 12 HP to nothing, Victory. | 9 |
| 6.4-9.6 | ![](thumbs_v2/story_02.jpg) | `v2_walk_town` 0.00-3.20 | A single-player deckbuilding RPG | Crosspath in daylight under the wordmark: a card game AND a place to walk round, inside ten seconds. | 8 |
| 9.6-12.0 | ![](thumbs_v2/story_03.jpg) | `still_wake` 2.00-4.40 |  | The game's own first picture and caption: where the story starts. | 8 |
| 12.0-16.0 | ![](thumbs_v2/story_04.jpg) | `v2_talk_bertram` 1.30-5.30 |  | A person worth meeting: Bertram's Security Protocol One. The hero stands beside him, one clean portrait. | 7 |
| 16.0-17.6 | ![](thumbs_v2/story_05.jpg) | `world_map` 1.60-3.20 | A 15-20 hour story campaign | The country: four lands round Crosspath, the Capital above. | 6 |
| 17.6-19.2 | ![](thumbs_v2/story_06.jpg) | `capital_wheels` 1.20-2.80 |  | The Capital. | 6 |
| 19.2-20.8 | ![](thumbs_v2/story_07.jpg) | `v2_walk_into_boss` 7.05-8.65 | Bosses with opinions | A boss steps in. | 8 |
| 20.8-22.4 | ![](thumbs_v2/story_08.jpg) | `boss_rotheart` 4.63-6.23 |  | And another. | 8 |
| 22.4-24.0 | ![](thumbs_v2/story_09.jpg) | `v2_infra_gourmand` 1.00-2.60 | Not enough energy... | The problem: Toro Toro cannot be played. The game says why. | 7 |
| 24.0-28.8 | ![](thumbs_v2/story_10.jpg) | `v2_infra_gourmand` 3.72-8.52 | Build infrastructure. / Spend Ingredients. Go big. | Infrastructure, energy and a Path resource in one play: Toro Toro needs 3 energy and 3 Ingredients, you have 2 and 2. The Feastforge gives both. | 7 |
| 28.8-30.4 | ![](thumbs_v2/story_11.jpg) | `v2_pick` 2.00-3.60 | Earn a card. | A beaten boss's pick: The Big Unit, kept. | 8 |
| 30.4-31.6 | ![](thumbs_v2/story_12.jpg) | `collection_book` 2.40-3.60 | Collect 330+ cards | The collection. | 7 |
| 31.6-32.8 | ![](thumbs_v2/story_13.jpg) | `v2_deck_add` 1.50-2.70 |  | Found in the Deck Station and put in the deck. | 6 |
| 32.8-34.0 | ![](thumbs_v2/story_14.jpg) | `v2_big_unit` 3.47-4.67 | Then play it. | The same card, played: 12/12 for one energy. | 9 |
| 34.0-35.2 | ![](thumbs_v2/story_15.jpg) | `v2_big_unit` 9.47-10.67 |  | And what it does. | 9 |
| 35.2-36.4 | ![](thumbs_v2/story_16.jpg) | `v2_walk_buffet` 1.20-2.40 | Gourmands - Feast. | The Endless Buffet. | 8 |
| 36.4-38.4 | ![](thumbs_v2/story_17.jpg) | `v2_gour_feast` 2.25-4.25 |  | The Cullinator carves a 12/12 into twelve Ingredients. | 7 |
| 38.4-39.6 | ![](thumbs_v2/story_18.jpg) | `v2_walk_gain` 1.00-2.20 | Beefcakes - Bulk up. | The Gainlands. | 8 |
| 39.6-41.6 | ![](thumbs_v2/story_19.jpg) | `v2_beef_bulk` 1.57-3.57 |  | GLP-100: a 1/1 Gym Bro becomes an 11/1. | 9 |
| 41.6-42.8 | ![](thumbs_v2/story_20.jpg) | `v2_walk_dump` 1.00-2.20 | Refusemancers - Recycle. | The Verdant Dump. | 8 |
| 42.8-44.8 | ![](thumbs_v2/story_21.jpg) | `v2_ref_recycle` 0.60-2.60 |  | The Possum Prowler eats five Garbage and grows with each. | 7 |
| 44.8-46.4 | ![](thumbs_v2/story_22.jpg) | `v2_walk_dna` 1.40-3.00 | Necrocrats - | The Department of Necrotic Affairs: the Lobby. | 6 |
| 46.4-48.0 | ![](thumbs_v2/story_23.jpg) | `v2_necro_layoffs` 2.98-4.58 | File paperwork. | The music stops. Mass Layoffs: every unit on the table gets its pink slip. | 8 |
| 48.0-51.2 | ![](thumbs_v2/story_24.jpg) | `v2_plague` 1.08-4.28 | Mix the Paths. | A reversal with a two-Path card: Plague Season clears their side and leaves you the Rats. | 8 |
| 51.2-52.8 | ![](thumbs_v2/story_25.jpg) | `brewing` 2.40-4.00 | Brew. Draft. Experiment. | Auntie Alembic brews two-Path cards. | 6 |
| 52.8-54.4 | ![](thumbs_v2/story_26.jpg) | `draft_pick` 1.20-2.80 |  | A draft at Trey Pickett's table. | 7 |
| 54.4-57.6 | ![](thumbs_v2/story_27.jpg) | `v2_leviathan` 1.28-4.48 | One card. A whole engine. | One card, a whole engine: a 7/7, two Garbage, two Rats, two Ingredients. | 8 |
| 57.6-59.2 | ![](thumbs_v2/story_28.jpg) | `gear_loadouts` 2.40-4.00 | Keep every card you earn. | Gear and the character page. | 5 |
| 59.2-60.8 | ![](thumbs_v2/story_29.jpg) | `v2_boss_quadzilla` 4.63-6.23 |  | One more boss, for the smile. | 9 |
| 60.8-62.8 | ![](thumbs_v2/story_30.jpg) | `v2_talk_kestrel` 1.20-3.20 |  | Kestrel: 'I'm a surprise.' | 7 |
| 62.8-64.0 | ![](thumbs_v2/story_31.jpg) | `v2_ref_recycle` 6.93-8.13 |  | The 12/12 Possum swings. | 7 |
| 64.0-67.2 | ![](thumbs_v2/story_32.jpg) | `v2_beef_bulk` 5.45-8.65 |  | The finish: the 12/1 Gym Bro swings for everything. Victory. | 9 |
| 67.2-70.4 | ![](thumbs_v2/story_33.jpg) | `zone_freed` 0.40-3.60 | Free the four lands. | What winning is for: a land freed. | 7 |
| 70.4-75.2 | (end card) | the wordmark on the title art | Single-player · 330+ cards to keep · No microtransactions / Coming to Steam | The name, what it is, where to find it. The music's last hit lands on the cut. | 7 |

Mean clip score 7.5 (v1's shots averaged about 5.5). Weakest: brewing, capital_wheels, gear_loadouts, v2_deck_add, v2_walk_dna, world_map.

### Why each clip scored as it did

| Shot | Score | Reason |
|---|---|---|
| `v2_hook_steal_yeet` | 9 | Two cards, one joke, a win: readable with no rules knowledge. The first second is a hand hovering over a card, not yet a pay-off. |
| `v2_walk_town` | 8 | Smooth, busy, sunlit; the hero is small in frame. |
| `still_wake` | 8 | The game's best single picture; one line of story. |
| `v2_talk_bertram` | 7 | A funny line and a clean portrait; the type is small for a phone. |
| `world_map` | 6 | Says 'a country to cross' in one look; it is a menu. |
| `capital_wheels` | 6 | A different place, but pale; kept short. |
| `v2_walk_into_boss` | 8 | The game's own boss entrance; big readable character art. |
| `boss_rotheart` | 8 | A second boss in a different key. |
| `v2_infra_gourmand` | 7 | The whole energy-and-resource idea in two plays, and the game itself says 'not enough energy'. The counters are small. |
| `v2_pick` | 8 | Victory, three cards, one kept: the reward reads at once. |
| `collection_book` | 7 | A wall of card art under the number. |
| `v2_deck_add` | 6 | The same card found by search; short and plain. |
| `v2_big_unit` | 9 | The earned card lands as a 12/12 and the whole row swings: 21 damage, lethal. |
| `v2_walk_buffet` | 8 | Pink bridge, the Grand Pantry banner. |
| `v2_gour_feast` | 7 | A 12/12 carved up; the twelve Ingredients arrive as small coins. |
| `v2_walk_gain` | 8 | Sandstone gym town, banners. |
| `v2_beef_bulk` | 9 | A 1/1 becomes an 11/1 on screen; the funniest card in the cut. |
| `v2_walk_dump` | 8 | Compost Commons in autumn colours. |
| `v2_ref_recycle` | 7 | The Possum grows with each click; the numbers are small. |
| `v2_walk_dna` | 6 | The Lobby is dark; it reads as 'office' but not at a glance. |
| `v2_necro_layoffs` | 8 | The music stops, the stamp lands, the table is fired unit by unit. |
| `v2_plague` | 8 | Four attackers die at once and four Rats take their place. |
| `brewing` | 6 | A handsome screen that does not move. |
| `draft_pick` | 7 | Three cards, one picked: drafting in two seconds. |
| `v2_leviathan` | 8 | One card fills the board. |
| `gear_loadouts` | 5 | Proof that gear exists; a static page. |
| `v2_boss_quadzilla` | 9 | The best character art in the game and its funniest line. |
| `v2_talk_kestrel` | 7 | 'I'm a surprise.' Hero beside her, both readable. |
| `zone_freed` | 7 | What the campaign is for, in the game's own words. |

## The three openings (the first 9.6 s; the rest of each cut is the primary cut)

### A. A card combination (this is the primary cut's opening): `v2_opening_a_combo.mp4`

| Time | Picture | Shot | On screen | Why it is there | Score |
|---|---|---|---|---|---|
| 0.0-3.2 | ![](thumbs_v2/open_a_combo_00.jpg) | `v2_hook_steal_yeet` 1.13-4.33 | Steal their best card. | The problem and the decision in one look: you are at 5 HP, they have a 12/12. Unconscionable Contract signs it over. | 9 |
| 3.2-6.4 | ![](thumbs_v2/open_a_combo_01.jpg) | `v2_hook_steal_yeet` 9.92-13.12 | Then throw it at them. | The pay-off: Yeet throws the stolen 12/12 at its old owner. 12 HP to nothing, Victory. | 9 |
| 6.4-9.6 | ![](thumbs_v2/open_a_combo_02.jpg) | `v2_walk_town` 0.00-3.20 | A single-player deckbuilding RPG | Crosspath in daylight under the wordmark: a card game AND a place to walk round, inside ten seconds. | 8 |

### B. Exploring into battle: `v2_opening_b_explore.mp4`

| Time | Picture | Shot | On screen | Why it is there | Score |
|---|---|---|---|---|---|
| 0.0-2.0 | ![](thumbs_v2/open_b_explore_00.jpg) | `v2_walk_into_boss` 0.30-2.30 | Explore. | First frame: the hero already walking into the Gainlands. | 8 |
| 2.0-4.0 | ![](thumbs_v2/open_b_explore_01.jpg) | `v2_walk_into_boss` 7.05-9.05 | Pick a fight. | The game's own boss entrance. | 8 |
| 4.0-6.4 | ![](thumbs_v2/open_b_explore_02.jpg) | `v2_hook_steal_yeet` 10.72-13.12 | Win it with their own card. | The pay-off: Yeet throws the stolen 12/12 at its old owner. 12 HP to nothing, Victory. | 9 |
| 6.4-9.6 | ![](thumbs_v2/open_b_explore_03.jpg) | `v2_walk_town` 0.00-3.20 | A single-player deckbuilding RPG | Crosspath in daylight under the wordmark: a card game AND a place to walk round, inside ten seconds. | 8 |

### C. A funny character into combat: `v2_opening_c_character.mp4`

| Time | Picture | Shot | On screen | Why it is there | Score |
|---|---|---|---|---|---|
| 0.0-3.2 | ![](thumbs_v2/open_c_character_00.jpg) | `v2_boss_quadzilla` 4.53-7.73 | “Nobody. Skips. Leg day.” | The Leg Press Lord, in the game's own boss entrance. | 9 |
| 3.2-6.4 | ![](thumbs_v2/open_c_character_01.jpg) | `v2_hook_steal_yeet` 9.92-13.12 | So throw his champion at him. | The pay-off: Yeet throws the stolen 12/12 at its old owner. 12 HP to nothing, Victory. | 9 |
| 6.4-9.6 | ![](thumbs_v2/open_c_character_02.jpg) | `v2_walk_town` 0.00-3.20 | A single-player deckbuilding RPG | Crosspath in daylight under the wordmark: a card game AND a place to walk round, inside ten seconds. | 8 |

In C's cut the second boss at 59.2 s is Mortimer Grimsby, since Baron Quadzilla has already opened it.

## The new Necrocrat scene: five candidates

| Picture | Candidate | Verdict |
|---|---|---|
| ![](thumbs_v2/necro_v2_necro_layoffs.jpg) | Board: Mass Layoffs (`v2_necro_layoffs`) | **Chosen.** The card's art is a rubber stamp; it fires every unit on the table one at a time, each with the game's own stamp-and-rip sound, which carries the silence. |
| ![](thumbs_v2/necro_v2_necro_ghosttown.jpg) | Board: Ghost Town and a Requisition Form (`v2_necro_ghosttown`) | The truest 'file paperwork' (a form is filed and two cards are drawn), but small on screen: one coin and two cards. |
| ![](thumbs_v2/necro_v2_necro_prudence.jpg) | Gatekeeper: Prudence Pallor (`v2_necro_prudence`) | 'Your number is zero, as it always is. Please hold.' The funniest line; too small to read in 1.6 seconds. |
| ![](thumbs_v2/necro_v2_necro_mortimer.jpg) | Boss: Mortimer Grimsby, CE-No (`v2_necro_mortimer`) | 'The answer is no.' Strong art; used in opening C's cut in place of the second boss. |
| ![](thumbs_v2/necro_v2_walk_dna.jpg) | Zone: the Lobby of the D.N.A. (`v2_walk_dna`) | Used as the lead-in to the stamp, under 'NECROCRATS -'. |

A sixth, Become Useful at Work (one accountant becomes four Zombie Temps), could not be staged: the click on the unit to destroy did nothing in the trailer run. It is listed in `game_improvements.md`.

To try another candidate in the gap: `python trailer/scripts/build_v2_edits.py --necro=ghosttown` (or `prudence`, `mortimer`), then render.

## The teaser: `v2_teaser_30s.mp4`

| Time | Picture | Shot | On screen | Why it is there | Score |
|---|---|---|---|---|---|
| 0.0-3.2 | ![](thumbs_v2/teaser_00.jpg) | `v2_hook_steal_yeet` 1.13-4.33 | Steal their best card. | Steal their best card. | 9 |
| 3.2-6.4 | ![](thumbs_v2/teaser_01.jpg) | `v2_hook_steal_yeet` 9.92-13.12 | Then throw it at them. | The pay-off: Yeet throws the stolen 12/12 at its old owner. 12 HP to nothing, Victory. | 9 |
| 6.4-7.6 | ![](thumbs_v2/teaser_02.jpg) | `v2_walk_buffet` 1.20-2.40 | Gourmands - Feast. | The Endless Buffet. | 8 |
| 7.6-9.6 | ![](thumbs_v2/teaser_03.jpg) | `v2_gour_feast` 2.25-4.25 |  | The Cullinator carves a 12/12 into twelve Ingredients. | 7 |
| 9.6-10.8 | ![](thumbs_v2/teaser_04.jpg) | `v2_walk_gain` 1.00-2.20 | Beefcakes - Bulk up. | The Gainlands. | 8 |
| 10.8-12.8 | ![](thumbs_v2/teaser_05.jpg) | `v2_beef_bulk` 1.57-3.57 |  | GLP-100: a 1/1 Gym Bro becomes an 11/1. | 9 |
| 12.8-14.0 | ![](thumbs_v2/teaser_06.jpg) | `v2_walk_dump` 1.00-2.20 | Refusemancers - Recycle. | The Verdant Dump. | 8 |
| 14.0-16.0 | ![](thumbs_v2/teaser_07.jpg) | `v2_ref_recycle` 0.60-2.60 |  | The Possum Prowler eats five Garbage and grows with each. | 7 |
| 16.0-17.6 | ![](thumbs_v2/teaser_08.jpg) | `v2_walk_dna` 1.40-3.00 | Necrocrats - | The Department of Necrotic Affairs: the Lobby. | 6 |
| 17.6-19.2 | ![](thumbs_v2/teaser_09.jpg) | `v2_necro_layoffs` 2.98-4.58 | File paperwork. | The music stops. Mass Layoffs: every unit on the table gets its pink slip. | 8 |
| 19.2-21.6 | ![](thumbs_v2/teaser_10.jpg) | `v2_plague` 1.08-3.48 | Mix the Paths. | A reversal with a two-Path card. | 8 |
| 21.6-23.2 | ![](thumbs_v2/teaser_11.jpg) | `v2_pick` 2.00-3.60 | Collect 330+ cards | A new card, kept. | 8 |
| 23.2-25.6 | ![](thumbs_v2/teaser_12.jpg) | `v2_beef_bulk` 5.45-7.85 | A single-player deckbuilding RPG | The finish. Victory. | 9 |
| 25.6-30.4 | (end card) | the wordmark on the title art | Single-player · 330+ cards to keep · No microtransactions / Coming to Steam | The name and where to find it. | 7 |

## Music

Two options, both on the same grid, both with a dead stop at 46.4 s and silence to 48.0 s for the stamp (17.6 to 19.2 s in the teaser). Full notes, the ranking of the game's 126 tracks and the cue sheet: `trailer/music/audition.md`, `trailer/music/cues.json`, `trailer/music/README.md`.

| Option | File | What it is |
|---|---|---|
| A (primary) | `trailer/music/out/TRAILER-V2-A.ogg` | Written for this cut with the game's own music tools: a hit on every landmark, a two-bar colour for each Path, a key lift at 57.6 s, a final hit at 70.4 s. |
| B (alternate) | `trailer/music/out/TRAILER-V2-B.ogg` | An edit of the game's `MUS-BEEF-DUN-BATTLE` (exactly 150 BPM): real game music, exciting from the first bar, one colour throughout. |

The five best game tracks for a trailer, by measured tempo and drive: MUS-BEEF-DUN-BATTLE (150 BPM), MUS-PANDA-BATTLE (146), MUS-MINIGAME-REF (150), MUS-LAB-EXP (150), MUS-REF-BATTLE (144). v1's MUS-TOWN-BATTLE ranks 48th of 126.

Nobody has listened to either option: they were judged by measurement (onsets a second, loudness, where the hits fall). Option A has 2.6 times v1's onsets a second.


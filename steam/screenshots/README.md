# Store screenshots (Dec 31 set: real play)

Eight pictures, 1920x1080, from today's game. **Every battle is a real game**: the game's own encounter started from a campaign save, a fixed seed, a deck that passes the deck rules, normal draws, costs and enemy turns. The turns before the picture were played by the game's own AI in the player's seat (the rule Trailer V4 follows, `trailer/V4.md`). Nothing was put on the table, no HP was edited. Upload them in the numbered order: Steam shows the first four most.

| # | File | What it shows | Why here |
|---|---|---|---|
| 1 | `01_battle_gourmand_turn6.jpg` | Gourmand, turn 6 against a Gelatin Sentinel: four units a side, three Feastforges built, Ingredients and energy showing, a hand of four | a readable mid-game board on the brightest table in the game |
| 2 | `02_walk_endless_buffet.jpg` | walking into the Grand Pantry of the Endless Buffet: a cook talking, "Ladle some soup", the quest box and minimap | there is a world to walk, and it is silly |
| 3 | `03_battle_big_unit_attacks.jpg` | Beefcake, turn 11: The Big Unit (12/12) and two more attack, the preview says "21 HP if unblocked: LETHAL" | the payoff: a big card, attack lines, a win |
| 4 | `04_talk_bertram.jpg` | Bertram Beetsworth: "Assistant TO the Regional Merchant. The TO is load-bearing." | the humour and the portraits |
| 5 | `05_boss_clench_rules.jpg` | Chancellor Clench's boss fight, turn 5, with "Rules of this fight" listed under his portrait | bosses have rules, shown on the board |
| 6 | `06_draft_table.jpg` | a draft at Trey Pickett's table, pick 1 of 25, a large readable card | the draft mode |
| 7 | `07_battle_mass_layoffs.jpg` | Necrocrat, turn 10: Mass Layoffs in hand against a full row, nine Infrastructure a side | a second table and a late board; cards do big things |
| 8 | `08_deck_station_yeet.jpg` | the Deck Station: Yeet, the card won from the elite before, found by search and zoomed | deck building with a card that was earned |

`alternates/` holds eight more (16 candidates in all): a two-Path board on turn 10, turn-6 boards for Refusemancer and Necrocrat, a turn-5 Beefcake board, the reward pick after an elite, and walks in Crosspath, the Gainlands and the Verdant Dump.

Notes:
- **What the eight do not cover:** a Refusemancer board is only in the alternates (`alt_09`, `alt_10`); swap one in for 7 if you want all four Paths in the main set.
- No picture shows the ending, the Capital's story or a late boss. Number 3 is fought on the Rift Fields outside the Capital against a plain soldier; nothing in it names the place. Number 5 names Chancellor Clench, the first land's boss, who is in the trailers already.
- No picture has an error tooltip, a "Not enough energy" note or a pop-up box. (One boss candidate did have a "Not enough energy" note on it and was dropped.)
- Mark all of them "suitable for all ages" when you upload (Steam needs at least four).
- `check_600x338.jpg` shows all sixteen at the small size Steam uses in the page's strip. Read at that size: 1, 3, 4 and 6 are clear at a glance; 2 reads as "a bright town"; 5 and 7 read as "a card battle", their small text does not; 8 is the busiest and is last for that reason.
- Lossless PNG copies are in `png/` on this PC (not in git). The JPGs are quality 93.
- The Dec 23 set (boards laid out by a dev command) is kept in `_dec23/`.

How they were made, to repeat it:

```
node trailer/scripts/capture.mjs --list=steam/screenshots/steam_shots_dec31.json --preview=600 --fullscreen --only=<shot> --frames=<frame> --out=steam/_work/dec31b
python steam/tools/make_screenshots_dec31.py
```

`steam_shots_dec31.json` holds every take (seed, encounter, turn); `make_screenshots_dec31.py` names the frame each picture is. `--fullscreen` matters: in a window the picture comes out 1886x1061 on a 1920x1080 screen. Each run uses its own save folder and reports "real saves unchanged". The boss fight is started by the new `bossfight <zone>` command (the dungeon's own boss room, so the fight has its real rules).

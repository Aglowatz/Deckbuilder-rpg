# Store screenshots

Eight pictures, 1920x1080, taken from today's game by its own trailer camera (the real game with the HUD on; where a board was laid out by a dev command, the play is still the game's own). Upload them in the numbered order: Steam shows the first four most.

| # | File | What it shows | Why here |
|---|---|---|---|
| 1 | `01_battle_big_attack.jpg` | a full board swinging in, attack lines drawn, in the Gainlands arena | the game in one picture: a card battle on a real board |
| 2 | `02_crosspath_town.jpg` | walking through Crosspath, the "Talk to Sable" prompt, the quest tracker and minimap | says "there is a world to walk", which most card games cannot |
| 3 | `03_dungeon_house_of_gains_rules.jpg` | the House of Gains dungeon map with its rules sheet open | the boss's dungeon and its special rules, shown before you fight |
| 4 | `04_draft_table.jpg` | picking a card at the Draft Table | the draft mode, with a large readable card |
| 5 | `05_talk_bertram.jpg` | Bertram Beetsworth mid-sentence | the humour and the dialogue portraits |
| 6 | `06_battle_mass_layoffs.jpg` | Mass Layoffs about to clear a full table on the D.N.A. board | a second Path and a second board; cards do big things |
| 7 | `07_collection_book.jpg` | the Collection Book | 330+ cards, kept |
| 8 | `08_deck_station.jpg` | the Deck Station with a card zoomed | deck building, filters and the deck list |

`alternates/` holds four more at the same size, if you want to swap: an opened pack, the Verdant Dump, the Gainlands, and Chancellor Clench's boss introduction.

Notes:
- No picture shows the ending, the Capital's late story, or a late boss.
- Mark all of them "suitable for all ages" when you upload (Steam needs at least four).
- `check_600x338.jpg` shows each at the small size Steam uses in the page's strip. Read at that size: 1, 3, 4, 5 and 7 are clear at a glance; 2 and 6 read as "a town" and "a battle" without their small text; 8 is the busiest and is last for that reason.
- Lossless PNG copies are in `png/` on this PC (not in git). Steam takes JPG or PNG; the JPGs are quality 93.

How they were made, to repeat it:

```
node trailer/scripts/capture.mjs --list=trailer/shots/shots.json --preview=600 --fullscreen --only=<shot> --frames=<frame> --out=steam/_work/frames_fs
```

`--fullscreen` matters: in a window the picture comes out 1886x1061 on a 1920x1080 screen. Number 3 uses `steam_shots.json` in this folder (the dungeon rules sheet); the rest use the trailer's own shot list. Each run uses its own save folder and reports "real saves unchanged".

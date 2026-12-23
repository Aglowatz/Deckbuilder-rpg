# Achievements draft for The Wayward Path

**Nothing here is built.** The Steam SDK is not in the game. The store page must not claim achievements until they work. You decide whether they ship at launch.

The game already has 50 Feats (pause menu > Feats) with names the game already uses and triggers it already tracks. This draft takes 30 of them as they are and adds 1 for the Puzzle Tables, so each achievement is one line of glue: when the Feat is earned, tell Steam. The table is written by `steam/tools/make_achievements_draft.py` from `data/feats/feats.json`, so the names and conditions cannot drift from the game.

Steam needs for each: an API name, a display name, a description, whether it is hidden, and two 256x256 JPG icons (earned and not earned). No icons are made yet: no AI art was created in this run, and these would be new pictures. Icon ideas are in the last column; they could be cut from existing card art and Path icons, or go in an art batch.

| # | API name | Name | Description | Hidden | Tracked by | Icon idea |
|---|---|---|---|---|---|---|
| 1 | `FEAT_LEAVES_IN_YOUR_HAIR` | Leaves in Your Hair | Choose your Path in the prologue. | no | Feat `leaves_in_your_hair` (Story) | the hooded wanderer with leaves in the hood (from STORY-WAKE) |
| 2 | `FEAT_OLD_STONE_COLD_NIGHTS` | Old Stone, Cold Nights | Clear the Forgotten Cave. | no | Feat `old_stone_cold_nights` (Story) | the Forgotten Cave's mouth with a lantern |
| 3 | `FEAT_FIRST_GATE` | The Spotter Is Spotted | Free your first gatekeeper. | no | Feat `first_gate` (Story) | an open gate with the four Path colours behind it |
| 4 | `FEAT_HOLD_MY_COAT` | Hold My Coat | Free the Gainlands. | no | Feat `hold_my_coat` (Zones) | the Beefcake icon (flexed arm) on a gold banner |
| 5 | `FEAT_CHEF_ALWAYS_TASTES` | Chef Always Tastes | Free the Endless Buffet. | no | Feat `chef_always_tastes` (Zones) | the Gourmand icon (chef's hat) with a tasting spoon |
| 6 | `FEAT_TAKE_A_NUMBER_MORTIMER` | Take a Number, Mortimer | Free the D.N.A. | no | Feat `take_a_number_mortimer` (Zones) | the Necrocrat icon (skull) and a queue ticket |
| 7 | `FEAT_THE_TWELFTH_TREE` | The Twelfth Tree | Free the Verdant Dump. | no | Feat `the_twelfth_tree` (Zones) | the Refusemancer icon (leaf and arrows) on a sapling |
| 8 | `FEAT_FOUR_PATHS_ONE_KINGDOM` | Four Paths, One Kingdom | Free all four zones. | no | Feat `four_paths_one_kingdom` (Zones) | the app icon's crossroads emblem, all four Paths lit |
| 9 | `FEAT_SORRY_ABOUT_THE_HATS` | Sorry About the Numbers | Defeat Primm. | yes | Feat `sorry_about_the_hats` (Story) | a cracked white-and-gold mirror |
| 10 | `FEAT_TOOK_YOU_LONG_ENOUGH` | Took You Long Enough | Clear the Path-ology Lab. | yes | Feat `took_you_long_enough` (Story) | a laboratory door ajar, light behind it |
| 11 | `FEAT_GOLD_SAND` | Gold Sand | Clear every Undercroft encounter, the Marshal included. | no | Feat `gold_sand` (Challenges) | a gold laurel over the arena's sand |
| 12 | `FEAT_FOUR_SEALS` | The Hardest Duel | Pass all four of the Warden's trials. | no | Feat `four_seals` (Challenges) | four wax seals in the Path colours |
| 13 | `FEAT_THE_OLDEST_TRICK` | The Oldest Trick | Beat Shiro Swindle at the first chest. | yes | Feat `the_oldest_trick` (Challenges) | a treasure chest with a ninja's eyes in the lid |
| 14 | `FEAT_THE_WELL_KNOWS_YOU` | The Well Knows You | Answer the Old Well. | yes | Feat `the_well_knows_you` (Challenges) | the old well with a glow from below |
| 15 | `FEAT_ONE_MORE_REP` | One More Rep | Climb Mount Swolympus. | yes | Feat `one_more_rep` (Side dungeons) | a mountain peak with a dumbbell planted on it |
| 16 | `FEAT_SHELF_ESTEEM` | Shelf Esteem | Collect a quarter of the cards. | no | Feat `shelf_esteem` (Collection) | a bookshelf a quarter full of cards |
| 17 | `FEAT_FOIL` | Foil! | Collect half of the cards. | no | Feat `foil` (Collection) | a foil card catching the light |
| 18 | `FEAT_COMPLETE_FILE` | Complete File | Collect every card. | no | Feat `complete_file` (Collection) | the Collection Book closed with a gold ribbon |
| 19 | `FEAT_MIXED_PROPERLY` | Mixed Properly | Craft a card at Auntie Alembic's. | no | Feat `mixed_properly` (Collection) | Auntie Alembic's cauldron, two colours swirling |
| 20 | `FEAT_FRESH_FOIL` | Fresh Foil | Open ten packs. | no | Feat `fresh_foil` (Collection) | a torn-open card pack |
| 21 | `FEAT_OVERHEAD` | Overhead | Raise one of your units to 10 attack. | no | Feat `overhead` (Beefcake) | a barbell bent by the weight on it |
| 22 | `FEAT_THREE_GOLEMS` | Three Golems, One Kitchen | Control three Golems at once. | no | Feat `three_golems` (Gourmand) | three food golems in one doorway |
| 23 | `FEAT_PROPERLY_FILED` | Properly Filed | Hold five Red Tape at once. | no | Feat `properly_filed` (Necrocrat) | five loops of red tape round a folder |
| 24 | `FEAT_NOTHING_IS_WASTED` | Nothing Is Wasted | Eat garbage four times in one turn. | no | Feat `nothing_is_wasted` (Refusemancer) | a raccoon in a bin, thumbs up |
| 25 | `FEAT_RESTRUCTURING` | Restructuring | Destroy four or more enemy units with one card. | yes | Feat `restructuring` (Necrocrat) | a rubber stamp over four toppled chairs |
| 26 | `FEAT_FLAWLESS` | Flawless | Win a boss battle without losing life. | no | Feat `flawless` (Challenges) | a full heart with a crown |
| 27 | `FEAT_BY_A_THREAD` | By a Thread | Win a battle at 1 life. | yes | Feat `by_a_thread` (Challenges) | a heart with one sliver left |
| 28 | `FEAT_DRAFT_FIRST` | Pick It, Pick It, PICK IT! | Finish a draft at Trey Pickett's cart or the Shuffle House. | no | Feat `draft_first` (Challenges) | three cards fanned, one lifted |
| 29 | `FEAT_DRAFT_FLAWLESS` | Three and Oh | Win three draft fights in a row without a loss. | no | Feat `draft_flawless` (Challenges) | three ticks on a scorecard |
| 30 | `FEAT_DRAFT_DAILY` | Today's Special | Win the Draft of the Day. | no | Feat `draft_daily` (Challenges) | a chalkboard reading the day's special, with a card |
| 31 | `PUZZLE_TABLES` | Table for One | Solve all five of Octavia's puzzles. | no | the five first-win flags the game sets for Octavia's Puzzle Tables | a puzzle piece on a green card table |

Hidden ones show as "Hidden achievement" on Steam until earned. They are the ones whose name or condition gives away a story turn or a secret, and the ones the game itself hides.

"Table for One" is a new name of mine for the puzzle achievement; change it freely.

## Feats left out (20)

Left out to keep the list near 30 and free of spoilers. Any of them can be added: they are tracked the same way.

| Feat | Earned by | Why left out |
|---|---|---|
| Right Up to My Door | Meet Elder Maren in Crosspath. | very early; three opening achievements are enough |
| A Name | Learn who you are. | story spoiler in the name |
| Home | See Isla come home. | ending spoiler |
| Carry Them Gently | Attend the royal funeral. | ending spoiler |
| Number 4,000,212 | Clear the Waiting Room of Eternity. | one side dungeon each: seven more of the same kind |
| We Sampled It | Clear the Trash Panda Throne. | one side dungeon each: seven more of the same kind |
| One Perfect Word | Clear the Raw Deal. | one side dungeon each: seven more of the same kind |
| The Older Way | Clear the Old Service Tunnels. | one side dungeon each: seven more of the same kind |
| Four Banners | Clear the Forgotten Vault under the Old Well. | one side dungeon each: seven more of the same kind |
| Never Skip Leg Day | Clear the Iron Cave. | one side dungeon each: seven more of the same kind |
| ...Yes, Chef. | Clear the Paste Works. | one side dungeon each: seven more of the same kind |
| Through the Glass | Clear the Shattered Gallery. | postgame spoiler |
| Mixed Signals | Win a battle with a two-Path deck. | nearly everyone gets it by playing |
| The Paths Unbound | Win a battle with a three-Path deck. | postgame |
| Four Carts, Four Paths | Win Trey Pickett's draft in all four zones. | covered by the draft set |
| Six of One | Win a Classic or High Rollers Draft with each of the six pairs of Paths. | long grind |
| High Roller | Win a High Rollers Draft at the Shuffle House. | covered by the draft set |
| The House Always Deals | Clear the Shuffled Halls. | covered by the draft set |
| Borrowed Deck, Real Dungeon | Clear a dungeon with a drafted deck. | covered by the draft set |
| Every Table in the House | Win a Classic or High Rollers Draft with every pair of Paths, every set of three, and all four. | very long grind |

<!-- plan -->
## The plan for building them (not done in this run)

**What to use: GodotSteam, the GDExtension plug-in.** Version 4.24 (November 2026, Steamworks SDK 1.65) is labelled "Godot 4.4+" and works with the stock Godot 4.7.2 editor and export templates the project uses now. The other form of GodotSteam is a replacement editor and export templates; that would replace the tested 4.7.2 binaries and the slim template, so the plug-in is the safer choice. Do not mix the two forms.

**Files it touches**

| File | Change |
|---|---|
| `addons/godotsteam/` (new) | the plug-in: `godotsteam.gdextension` and the Windows libraries, with `steam_api64.dll` |
| `app/steam_link.gd` (new) | one small script, the only place that talks to Steam: start-up, `unlock(api_name)`, and a "not on Steam" mode in which every call does nothing |
| `project.godot` | one new autoload, `SteamLink` |
| `app/game_session.gd`, `_feats_earned()` | one line: for each Feat just earned, `SteamLink.unlock("FEAT_" + id.to_upper())` |
| the place the fifth Puzzle Table flag is set | one line for the puzzle achievement |
| `export_presets.cfg` | nothing to add for the plug-in (the export copies its DLLs beside the exe); `steam_appid.txt` must **not** be exported |
| `tools/export_windows.sh` | check that `steam_api64.dll` and the GodotSteam DLL are in the build folder |
| `steam/steampipe/` | nothing: the depot script already takes every file in the build folder |

**Keeping the non-Steam build working**

- `SteamLink` asks `Engine.has_singleton("Steam")` (or `ClassDB.class_exists("Steam")`) first. Without the plug-in, or when Steam is not running, it logs one line and every call returns at once. The itch build and the test runs behave exactly as today.
- A test run (`SaveGuard.test_mode()`) never starts Steam, so bots and GUT cannot earn real achievements on your account.
- Feats stay the game's own record. Steam is told as an extra. On start-up `SteamLink` also sends every Feat already in `feats_account.json`, so a player who earned Feats before achievements existed (or while offline) gets them.
- The export without the plug-in folder stays possible: leave `addons/godotsteam/*` out with the preset's exclude filter for an itch build.

**Test plan**

1. Unit tests with a fake Steam object: a Feat earned calls `unlock` once with the right API name; no call in test mode; no error when the singleton is missing; the start-up catch-up sends what the account file holds.
2. A test that every API name in this file has a Feat (or the puzzle flag) behind it, and the other way round, so the Steamworks list and the game cannot drift.
3. All test shards, the audits and the smokes, to show nothing else moved.
4. Both exports through the exported smoke and the three play checks, **without** Steam running: the game must start and play as before.
5. With your App ID: run from Steam, earn "Leaves in Your Hair" on a new game, see the pop-up; reset it with `steam://open/console` > `achievement_clear <APPID> FEAT_LEAVES_IN_YOUR_HAIR`.
6. On a second PC or account: an old save with Feats gets its achievements on the first start.

**In Steamworks** (Stats & Achievements): enter each row of the table (API name, name, description, hidden), upload two icons each, and publish. Then, and only then, tick "Steam Achievements" on the store page.

**Size of the job:** about half a day of code and tests, plus 31 pairs of icons.

**Decision for you:** ship achievements at launch, or add them in the first update? Recommendation: at launch if the icons can be made in time. Players notice a missing achievement list on a collection game, and the work is small because the Feats already exist.

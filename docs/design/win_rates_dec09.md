# Win rates before and after the Caught Unprepared rework (Dec 9, Part B; finishes Dec 8, Part A6)

**No number was changed.** This only measures. The decisions are yours (the end of this page).

**The two rules compared.**
- **Before (until Dec 8):** every fight of a zone (gatekeeper, roamers, side dungeon, main dungeon) was eased by how many places earlier
  than a fixed order the zone was met (the Gainlands 1, the D.N.A. 2, the Buffet 3, the Dump 4), a little more for the very first zone.
- **After (Dec 8):** only a zone's **gatekeeper and main dungeon** are eased, and only **until the first zone is freed**, by the same
  numbers. **Roamers and side dungeons always fight at full strength.** After the first freed zone nothing is eased.

So the rule changed the strength of exactly these fights; everything else is the same before and after:
- **roamers and side dungeons of a first zone** in all four zones (they lost the first-zone ease);
- **the Buffet as a second zone** (was 95% HP, -1 attack) and **the Dump as a second or third zone** (was 94 to 95% HP, -1 attack): every
  fight there is at full strength now.

**How it was measured.** `bash tools/run_dec09_zone_fights.sh` (`tools/dec09_zone_fights_tool.gd`): headless, one Godot per batch, 20
minutes at most, the same seeds before and after, under the save guard (your saves hashed the same before and after). The heroes are the
progression model's reference player of each Path (deck, gear, items) at these levels, played by the planning AI:

| The zone is your | Gatekeeper | Roamers, side dungeon | Main dungeon |
|---|---:|---:|---:|
| first | L5 | L6 | L8 |
| second | L9 | L10 | L11 |
| third | L12 | L13 | L14 |
| fourth | L15 | L16 | L17 |

A gatekeeper or a roamer is one fight at full HP, 40 games (10 per Path). A dungeon is **one HP pool through all its fights with no
retry**, 32 runs (8 per Path): the main dungeon's route A with its +5 heal room, the side dungeon's three fights in order. **Read the
dungeon numbers as "cleared in one go", and mostly as a difference.** The model leaves out what a player has in a real run (event boons,
treasure, card picks, the rescued ally, buying items between tries, and trying again), so its whole-run numbers are low for every zone and
were low before too (the House of Gains read 7 to 14% in the Nov 26 runs; the first-hour bot clears it with a retry or two).
Two batches ran past 20 minutes and were measured again with fewer games: Colonel Casserole as a first-zone roamer (16 games) and the
Dump's side dungeon as a first zone (12 runs). All rows: `docs/design/sim/dec09/zone_fights.md`.

## What changed, largest first

| Zone | As your | Fight | Heroes | Before | After | Change |
|---|---|---|---:|---:|---:|---:|
| The Verdant Dump | first | roamer: Hungry Scarecrow | L6 | 98% (65%, -2) | 57% (full) | **-40** |
| The Endless Buffet | second | main dungeon D-TTK: 6 fights | L11 | 72% (95%, -1) | 38% (full) | **-34** |
| The Verdant Dump | first | roamer: Mossy Trash Golem | L6 | 100% (65%, -2) | 68% (full) | **-32** |
| The Endless Buffet | first | roamer: Colonel Casserole | L6 | 63% (80%, -1) | 31% (full) | **-31** |
| The Endless Buffet | first | side dungeon S-GOUR: 3 fights | L6 | 28% (80%, -1) | 6% (full) | **-22** |
| The Endless Buffet | second | side dungeon S-GOUR: 3 fights | L10 | 88% (95%, -1) | 69% (full) | **-19** |
| The Verdant Dump | second | side dungeon S-REF: 3 fights | L10 | 25% (94%, -1) | 6% (full) | **-19** |
| The Verdant Dump | third | side dungeon S-REF: 3 fights | L13 | 38% (95%, -1) | 19% (full) | **-19** |
| The Endless Buffet | second | gatekeeper: Chef Fennel Gravois | L9 | 95% (95%, -1) | 78% (full) | **-17** |
| The Endless Buffet | first | roamer: Gelatin Sentinel | L6 | 85% (80%, -1) | 68% (full) | **-17** |
| The Verdant Dump | first | side dungeon S-REF: 3 fights | L6 | 17% (65%, -2) | 0% (full) | **-17** |
| The D.N.A. | first | roamer: Shambling Middle Manager | L6 | 95% (81%, -1) | 83% (full) | **-13** |
| The Endless Buffet | first | roamer: Meatloaf Golem | L6 | 83% (80%, -1) | 73% (full) | **-10** |
| The Verdant Dump | second | roamer: Hungry Scarecrow | L10 | 98% (94%, -1) | 88% (full) | **-10** |
| The Endless Buffet | second | roamer: Colonel Casserole | L10 | 98% (95%, -1) | 90% (full) | **-7** |
| The D.N.A. | first | side dungeon S-NECRO: 3 fights | L6 | 13% (81%, -1) | 6% (full) | **-6** |
| The Endless Buffet | second | roamer: Meatloaf Golem | L10 | 100% (95%, -1) | 95% (full) | **-5** |
| The Endless Buffet | second | roamer: Gelatin Sentinel | L10 | 98% (95%, -1) | 93% (full) | **-5** |
| The Verdant Dump | third | roamer: Hungry Scarecrow | L13 | 100% (95%, -1) | 95% (full) | **-5** |

Changes of under 5 points (inside the noise of 32 to 40 games) are left out of this table; they are in the tables below.

## Flags: what reads as a wall now

1. **The Test Kitchen (the Buffet's main dungeon) as a second zone: 72% -> 38% cleared in one go.** The largest single drop on a main
   path. A Gourmand never meets it (their Buffet is first and eased); it is the Buffet as anyone's second zone at about level 11. As a
   third zone at level 14 it reads 41%, so the second-zone visit is now as hard as the third, where before it was clearly the easier.
2. **Chef Fennel Gravois (the Buffet's gatekeeper) as a second zone: 95% -> 78%.** Not a wall, but he is the only gatekeeper the rule
   moves, and he is also the hardest gatekeeper as a first zone (78% while eased; the other three read 98%).
3. **Roamers of a first zone at full strength:** the Dump's (Hungry Scarecrow 98% -> 57%, Mossy Trash Golem 100% -> 68%) and the Buffet's
   (Colonel Casserole 63% -> 31%, Gelatin Sentinel 85% -> 68%, Meatloaf Golem 83% -> 73%). A Refusemancer or a Gourmand walking into their
   own zone at level 6 now loses a roamer fight one time in three (Casserole two in three). The D.N.A.'s Middle Manager goes 95% -> 83%;
   the Gainlands' roamers do not move (93%).
4. **Side dungeons early were hard before and are closed now:** as a first zone the Raw Deal (S-GOUR) 28% -> 6%, the Waiting Room
   (S-NECRO) 13% -> 6%, the landfill (S-REF) 17% -> 0%; the Dump's stays shut as a second (25% -> 6%) and third zone (38% -> 19%), and
   the Raw Deal as a second zone goes 88% -> 69%. The Iron Cave is unchanged (about 45% as a first zone). The first-hour bots show the
   same thing in real play (below): three Paths in four go from their gatekeeper into their side dungeon at level 5 to 6 and lose its
   third fight.
5. **Not a change, but visible in the same tables:** the Rotheart (the Dump's main dungeon) reads 3%, 6%, 13% and 53% as a first to
   fourth zone, and the Hall of Final Approvals 6%, 19%, 38%, 72%. Both were about the same before (the Rotheart 9% and 16% as a second
   and third zone). With the model's caveat above, the Dump remains the hardest zone at every place.

Nothing got easier. No fight that a player must win to go on (a gatekeeper or a main dungeon of a FIRST zone) changed at all.

## Gatekeepers

| Zone | As your | Fight | Heroes | Games | Before: foe HP, attack | Before: won | After: foe HP, attack | After: won | Change | Per fight after (won / reached) |
|---|---|---|---:|---:|---|---:|---|---:|---:|---|
| The Gainlands | first | Brick Bronson | L5 | 40 | 85%, 0 | same | 85%, 0 | **98%** | - |  |
| The Gainlands | second | Brick Bronson | L9 | 40 | full | same | full | **100%** | - |  |
| The Gainlands | third | Brick Bronson | L12 | 40 | full | same | full | **100%** | - |  |
| The Gainlands | fourth | Brick Bronson | L15 | 40 | full | same | full | **100%** | - |  |
| The D.N.A. | first | Prudence Pallor | L5 | 40 | 81%, -1 | same | 81%, -1 | **98%** | - |  |
| The D.N.A. | second | Prudence Pallor | L9 | 40 | full | same | full | **95%** | - |  |
| The D.N.A. | third | Prudence Pallor | L12 | 40 | full | same | full | **100%** | - |  |
| The D.N.A. | fourth | Prudence Pallor | L15 | 40 | full | same | full | **100%** | - |  |
| The Endless Buffet | first | Chef Fennel Gravois | L5 | 40 | 80%, -1 | same | 80%, -1 | **78%** | - |  |
| The Endless Buffet | second | Chef Fennel Gravois | L9 | 40 | 95%, -1 | 95% | full | **78%** | -17 |  |
| The Endless Buffet | third | Chef Fennel Gravois | L12 | 40 | full | same | full | **100%** | - |  |
| The Endless Buffet | fourth | Chef Fennel Gravois | L15 | 40 | full | same | full | **100%** | - |  |
| The Verdant Dump | first | Moss Mulligan | L5 | 40 | 65%, -2 | same | 65%, -2 | **98%** | - |  |
| The Verdant Dump | second | Moss Mulligan | L9 | 40 | 94%, -1 | 100% | full | **100%** | +0 |  |
| The Verdant Dump | third | Moss Mulligan | L12 | 40 | 95%, -1 | 100% | full | **100%** | +0 |  |
| The Verdant Dump | fourth | Moss Mulligan | L15 | 40 | full | same | full | **100%** | - |  |

## Roamers

| Zone | As your | Fight | Heroes | Games | Before: foe HP, attack | Before: won | After: foe HP, attack | After: won | Change | Per fight after (won / reached) |
|---|---|---|---:|---:|---|---:|---|---:|---:|---|
| The Gainlands | first | Protein Shake Golem | L6 | 40 | 85%, 0 | 93% | full | **93%** | +0 |  |
| The Gainlands | second | Protein Shake Golem | L10 | 40 | full | same | full | **98%** | - |  |
| The Gainlands | third | Protein Shake Golem | L13 | 40 | full | same | full | **98%** | - |  |
| The Gainlands | fourth | Protein Shake Golem | L16 | 40 | full | same | full | **100%** | - |  |
| The Gainlands | first | Quota Spotter | L6 | 40 | 85%, 0 | 93% | full | **93%** | +0 |  |
| The Gainlands | second | Quota Spotter | L10 | 40 | full | same | full | **98%** | - |  |
| The Gainlands | third | Quota Spotter | L13 | 40 | full | same | full | **98%** | - |  |
| The Gainlands | fourth | Quota Spotter | L16 | 40 | full | same | full | **100%** | - |  |
| The D.N.A. | first | Shambling Middle Manager | L6 | 40 | 81%, -1 | 95% | full | **83%** | -13 |  |
| The D.N.A. | second | Shambling Middle Manager | L10 | 40 | full | same | full | **98%** | - |  |
| The D.N.A. | third | Shambling Middle Manager | L13 | 40 | full | same | full | **98%** | - |  |
| The D.N.A. | fourth | Shambling Middle Manager | L16 | 40 | full | same | full | **100%** | - |  |
| The D.N.A. | first | Unpaid Intern | L6 | 40 | 81%, -1 | 100% | full | **100%** | +0 |  |
| The D.N.A. | second | Unpaid Intern | L10 | 40 | full | same | full | **100%** | - |  |
| The D.N.A. | third | Unpaid Intern | L13 | 40 | full | same | full | **100%** | - |  |
| The D.N.A. | fourth | Unpaid Intern | L16 | 40 | full | same | full | **100%** | - |  |
| The Endless Buffet | first | Colonel Casserole | L6 | 16 | 80%, -1 | 63% | full | **31%** | -31 |  |
| The Endless Buffet | second | Colonel Casserole | L10 | 40 | 95%, -1 | 98% | full | **90%** | -7 |  |
| The Endless Buffet | third | Colonel Casserole | L13 | 40 | full | same | full | **93%** | - |  |
| The Endless Buffet | fourth | Colonel Casserole | L16 | 40 | full | same | full | **100%** | - |  |
| The Endless Buffet | first | Gelatin Sentinel | L6 | 40 | 80%, -1 | 85% | full | **68%** | -17 |  |
| The Endless Buffet | second | Gelatin Sentinel | L10 | 40 | 95%, -1 | 98% | full | **93%** | -5 |  |
| The Endless Buffet | third | Gelatin Sentinel | L13 | 40 | full | same | full | **95%** | - |  |
| The Endless Buffet | fourth | Gelatin Sentinel | L16 | 40 | full | same | full | **100%** | - |  |
| The Endless Buffet | first | Meatloaf Golem | L6 | 40 | 80%, -1 | 83% | full | **73%** | -10 |  |
| The Endless Buffet | second | Meatloaf Golem | L10 | 40 | 95%, -1 | 100% | full | **95%** | -5 |  |
| The Endless Buffet | third | Meatloaf Golem | L13 | 40 | full | same | full | **98%** | - |  |
| The Endless Buffet | fourth | Meatloaf Golem | L16 | 40 | full | same | full | **100%** | - |  |
| The Verdant Dump | first | Hungry Scarecrow | L6 | 40 | 65%, -2 | 98% | full | **57%** | -40 |  |
| The Verdant Dump | second | Hungry Scarecrow | L10 | 40 | 94%, -1 | 98% | full | **88%** | -10 |  |
| The Verdant Dump | third | Hungry Scarecrow | L13 | 40 | 95%, -1 | 100% | full | **95%** | -5 |  |
| The Verdant Dump | fourth | Hungry Scarecrow | L16 | 40 | full | same | full | **100%** | - |  |
| The Verdant Dump | first | Mossy Trash Golem | L6 | 40 | 65%, -2 | 100% | full | **68%** | -32 |  |
| The Verdant Dump | second | Mossy Trash Golem | L10 | 40 | 94%, -1 | 98% | full | **98%** | +0 |  |
| The Verdant Dump | third | Mossy Trash Golem | L13 | 40 | 95%, -1 | 98% | full | **100%** | +3 |  |
| The Verdant Dump | fourth | Mossy Trash Golem | L16 | 40 | full | same | full | **100%** | - |  |

## Side dungeons (three fights, one HP pool)

| Zone | As your | Fight | Heroes | Games | Before: foe HP, attack | Before: won | After: foe HP, attack | After: won | Change | Per fight after (won / reached) |
|---|---|---|---:|---:|---|---:|---|---:|---:|---|
| The Gainlands | first | side dungeon S-IRON: 3 fights | L6 | 32 | 85%, 0 | 44% | full | **47%** | +3 | Calf Raise Crusher 30/32; Squat Rack Squatter 25/30; Baron Quadzilla 15/25 |
| The Gainlands | second | side dungeon S-IRON: 3 fights | L10 | 32 | full | same | full | **91%** | - | Calf Raise Crusher 32/32; Squat Rack Squatter 32/32; Baron Quadzilla 29/32 |
| The Gainlands | third | side dungeon S-IRON: 3 fights | L13 | 32 | full | same | full | **94%** | - | Calf Raise Crusher 32/32; Squat Rack Squatter 32/32; Baron Quadzilla 30/32 |
| The Gainlands | fourth | side dungeon S-IRON: 3 fights | L16 | 32 | full | same | full | **100%** | - | Calf Raise Crusher 32/32; Squat Rack Squatter 32/32; Baron Quadzilla 32/32 |
| The D.N.A. | first | side dungeon S-NECRO: 3 fights | L6 | 32 | 81%, -1 | 13% | full | **6%** | -6 | Receptionist of Number One 29/32; The Eternal Queue 23/29; Betty Bones 2/23 |
| The D.N.A. | second | side dungeon S-NECRO: 3 fights | L10 | 32 | full | same | full | **44%** | - | Receptionist of Number One 31/32; The Eternal Queue 30/31; Betty Bones 14/30 |
| The D.N.A. | third | side dungeon S-NECRO: 3 fights | L13 | 32 | full | same | full | **56%** | - | Receptionist of Number One 31/32; The Eternal Queue 31/31; Betty Bones 18/31 |
| The D.N.A. | fourth | side dungeon S-NECRO: 3 fights | L16 | 32 | full | same | full | **84%** | - | Receptionist of Number One 32/32; The Eternal Queue 32/32; Betty Bones 27/32 |
| The Endless Buffet | first | side dungeon S-GOUR: 3 fights | L6 | 32 | 80%, -1 | 28% | full | **6%** | -22 | Apprentice Itamae 22/32; Conveyor Belt Sushi Chef 14/22; The Itamae Supreme 2/14 |
| The Endless Buffet | second | side dungeon S-GOUR: 3 fights | L10 | 32 | 95%, -1 | 88% | full | **69%** | -19 | Apprentice Itamae 31/32; Conveyor Belt Sushi Chef 31/31; The Itamae Supreme 22/31 |
| The Endless Buffet | third | side dungeon S-GOUR: 3 fights | L13 | 32 | full | same | full | **69%** | - | Apprentice Itamae 31/32; Conveyor Belt Sushi Chef 31/31; The Itamae Supreme 22/31 |
| The Endless Buffet | fourth | side dungeon S-GOUR: 3 fights | L16 | 32 | full | same | full | **91%** | - | Apprentice Itamae 31/32; Conveyor Belt Sushi Chef 31/31; The Itamae Supreme 29/31 |
| The Verdant Dump | first | side dungeon S-REF: 3 fights | L6 | 12 | 65%, -2 | 17% | full | **0%** | -17 | Alley Gate Raccoon 7/12; Pizza Crust Courtier 6/7; His Majesty the Raccoon 0/6 |
| The Verdant Dump | second | side dungeon S-REF: 3 fights | L10 | 32 | 94%, -1 | 25% | full | **6%** | -19 | Alley Gate Raccoon 28/32; Pizza Crust Courtier 26/28; His Majesty the Raccoon 2/26 |
| The Verdant Dump | third | side dungeon S-REF: 3 fights | L13 | 32 | 95%, -1 | 38% | full | **19%** | -19 | Alley Gate Raccoon 30/32; Pizza Crust Courtier 29/30; His Majesty the Raccoon 6/29 |
| The Verdant Dump | fourth | side dungeon S-REF: 3 fights | L16 | 32 | full | same | full | **75%** | - | Alley Gate Raccoon 32/32; Pizza Crust Courtier 32/32; His Majesty the Raccoon 24/32 |

## Main dungeons (route A, one HP pool)

| Zone | As your | Fight | Heroes | Games | Before: foe HP, attack | Before: won | After: foe HP, attack | After: won | Change | Per fight after (won / reached) |
|---|---|---|---:|---:|---|---:|---|---:|---:|---|
| The Gainlands | first | main dungeon D-HOG (route A): 5 fights | L8 | 32 | 85%, 0 | same | 85%, 0 | **13%** | - | Treadmill Sprinter 31/32; Vivienne Quota 18/31; Cell Block Brawler 16/18; Trophy Hall Honor Guard 9/16; Chancellor Clench 4/9 |
| The Gainlands | second | main dungeon D-HOG (route A): 5 fights | L11 | 32 | full | same | full | **59%** | - | Treadmill Sprinter 32/32; Vivienne Quota 32/32; Cell Block Brawler 31/32; Trophy Hall Honor Guard 24/31; Chancellor Clench 19/24 |
| The Gainlands | third | main dungeon D-HOG (route A): 5 fights | L14 | 32 | full | same | full | **53%** | - | Treadmill Sprinter 32/32; Vivienne Quota 28/32; Cell Block Brawler 27/28; Trophy Hall Honor Guard 23/27; Chancellor Clench 17/23 |
| The Gainlands | fourth | main dungeon D-HOG (route A): 5 fights | L17 | 32 | full | same | full | **88%** | - | Treadmill Sprinter 32/32; Vivienne Quota 31/32; Cell Block Brawler 29/31; Trophy Hall Honor Guard 29/29; Chancellor Clench 28/29 |
| The D.N.A. | first | main dungeon D-HFA (route A): 6 fights | L8 | 32 | 81%, -1 | same | 81%, -1 | **6%** | - | Intake Clerk 32/32; Notary Wraith 21/32; Resurrection Permits Zombie 19/21; Undersecretary Vellum 10/19; Executive Elevator Operator 10/10; Mortimer Grimsby 2/10 |
| The D.N.A. | second | main dungeon D-HFA (route A): 6 fights | L11 | 32 | full | same | full | **19%** | - | Intake Clerk 31/32; Notary Wraith 25/31; Resurrection Permits Zombie 22/25; Undersecretary Vellum 15/22; Executive Elevator Operator 15/15; Mortimer Grimsby 6/15 |
| The D.N.A. | third | main dungeon D-HFA (route A): 6 fights | L14 | 32 | full | same | full | **38%** | - | Intake Clerk 32/32; Notary Wraith 25/32; Resurrection Permits Zombie 24/25; Undersecretary Vellum 18/24; Executive Elevator Operator 18/18; Mortimer Grimsby 12/18 |
| The D.N.A. | fourth | main dungeon D-HFA (route A): 6 fights | L17 | 32 | full | same | full | **72%** | - | Intake Clerk 32/32; Notary Wraith 30/32; Resurrection Permits Zombie 29/30; Undersecretary Vellum 28/29; Executive Elevator Operator 28/28; Mortimer Grimsby 23/28 |
| The Endless Buffet | first | main dungeon D-TTK (route A): 6 fights | L8 | 32 | 80%, -1 | same | 80%, -1 | **34%** | - | Prep Station Sous-Chef 24/32; Unfinished War Machine 22/24; Assembly Line Golem 18/22; Cannon-Blender Gunner 16/18; Expediter of the Pass 15/16; The Doppelganger 11/15 |
| The Endless Buffet | second | main dungeon D-TTK (route A): 6 fights | L11 | 32 | 95%, -1 | 72% | full | **38%** | -34 | Prep Station Sous-Chef 31/32; Unfinished War Machine 28/31; Assembly Line Golem 26/28; Cannon-Blender Gunner 23/26; Expediter of the Pass 21/23; The Doppelganger 12/21 |
| The Endless Buffet | third | main dungeon D-TTK (route A): 6 fights | L14 | 32 | full | same | full | **41%** | - | Prep Station Sous-Chef 31/32; Unfinished War Machine 26/31; Assembly Line Golem 24/26; Cannon-Blender Gunner 22/24; Expediter of the Pass 22/22; The Doppelganger 13/22 |
| The Endless Buffet | fourth | main dungeon D-TTK (route A): 6 fights | L17 | 32 | full | same | full | **94%** | - | Prep Station Sous-Chef 32/32; Unfinished War Machine 32/32; Assembly Line Golem 32/32; Cannon-Blender Gunner 32/32; Expediter of the Pass 32/32; The Doppelganger 30/32 |
| The Verdant Dump | first | main dungeon D-ROT (route A): 5 fights | L8 | 32 | 65%, -2 | same | 65%, -2 | **3%** | - | Overgrown Scarecrow 30/32; Hortensia Clipwell 19/30; Thorn Maze Stalker 19/19; Hive of Mutant Bees 10/19; Compostella 1/10 |
| The Verdant Dump | second | main dungeon D-ROT (route A): 5 fights | L11 | 32 | 94%, -1 | 9% | full | **6%** | -3 | Overgrown Scarecrow 30/32; Hortensia Clipwell 21/30; Thorn Maze Stalker 18/21; Hive of Mutant Bees 16/18; Compostella 2/16 |
| The Verdant Dump | third | main dungeon D-ROT (route A): 5 fights | L14 | 32 | 95%, -1 | 16% | full | **13%** | -3 | Overgrown Scarecrow 31/32; Hortensia Clipwell 27/31; Thorn Maze Stalker 26/27; Hive of Mutant Bees 17/26; Compostella 4/17 |
| The Verdant Dump | fourth | main dungeon D-ROT (route A): 5 fights | L17 | 32 | full | same | full | **53%** | - | Overgrown Scarecrow 32/32; Hortensia Clipwell 28/32; Thorn Maze Stalker 27/28; Hive of Mutant Bees 27/27; Compostella 17/27 |

## The first hour, one bot per Path (as in `first_hour_dec05n.md`)

`WAYWARD_TEST_SAVES=1 bash tools/run_strict_playthrough.sh <path> 720`: a new game, every walk by real keys, every fight by the planning
AI, a lost fight retried, 12 minutes of real time each. Logs `_logs/dec09/first_hour_<path>.log`.

| | Beefcake | Gourmand | Necrocrat | Refusemancer |
|---|---|---|---|---|
| Before (Dec 5 night): fights | 13 started, 11 won, 1 lost | 12 started, 10 won, 2 lost | 12 started, 9 won, 2 lost | 11 started, 10 won, 1 lost |
| After (Dec 9): fights | 13 started, 11 won, 2 lost | 11 started, 9 won, 2 lost | 12 started, 8 won, 3 lost | 12 started, 10 won, 2 lost |
| The forest and the cave | L3, 520 gold (the same) | the same | the same | the same |
| Crosspath to the armory fight | L5, 584 gold, 2 gear (the same; 25 gold less than Dec 5 for Beefcake) | the same | the same | the same |
| First gatekeeper (Caught Unprepared) | won first try at L5 | won first try at L5 | won first try at L5 | won first try at L5 |
| Then, before | the House of Gains freed at 6.0 min, one loss | the Raw Deal: third fight lost twice | the Waiting Room: lost its first fight once, its third once | the landfill: third fight lost once |
| Then, after | the House of Gains at L5 to 6: lost its second fight, then its third; on its third try at 12 min, **not freed in the time** | the Raw Deal: lost its second fight, then its third | the Waiting Room: lost its third fight, then **its first fight twice** (44 gold left) | one roamer fight lost and won on the retry; the landfill: third fight lost |

**In words.** Nothing changed before the first gatekeeper, and all four gatekeepers are still won first time. After it, the three Paths
whose zone leads the bot into a side dungeon lose there about as before, a little more often (those fights are at full strength now), and
the Refusemancer run lost one roamer fight it used to win. **The Beefcake run is the one to look at:** the House of Gains is eased exactly
as it was (the rule did not touch it), yet the bot lost twice and had not freed the zone at 12 minutes, where on Dec 5 it had at 6. One
run is one run, and the House of Gains reads 13% in one go in the model either way, so this may be nothing more than the draw. I did not
find a cause; other things changed for a level-5 hero between the two runs (Bertram's smaller shelf on Dec 8 among them), so it is worth
a second look by hand.

**The interrupted Dec 8 run agrees.** Its two finished rows before the shutdown (`docs/design/sim/dec08/zone_runs.md`, 60 runs each) read
the Test Kitchen as a second zone at 75% before and 45% after; today's 32 runs read 72% and 38%.

"Got lost" lines: the armory walk, the run wheel and the side-dungeon doors are the bot's four-key walker (the walk smokes are the check
for those); two "no marker on the side dungeon door" lines are the same as on Dec 5 (the tracked quest is the main one).

## Decisions these numbers ask for (nothing applied)

1. **Roamers of a first zone.** Recommendation: **give roamers the first-zone ease back** (only until the first zone is freed, the same
   rule as the gatekeeper). They are the first thing a new player meets inside their zone, and the Dump's and the Buffet's now beat a
   level-6 deck a third of the time or more.
2. **Side dungeons before the first freed zone.** Recommendation: **leave them at full strength but say so**: a line on the door ("meant
   for later: about level N") or no quest pointing new players in. They were not winnable early before either.
3. **The Buffet as a second zone** (the Test Kitchen 72% -> 38%, Gravois 95% -> 78%). Recommendation: **leave it for a playtest**; if it
   reads as a wall there, the lightest fix is the old -1 attack on the Test Kitchen until two zones are free.

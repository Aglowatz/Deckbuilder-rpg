# Win rates measured on Dec 12: Compostella at -10% HP, and High Alert on the fourth zone

Rows: `docs/design/sim/dec12/compostella.md` and `docs/design/sim/dec12/high_alert.md` (18 batches, none stopped by the
20-minute limit, 0 script errors; log `_logs/dec12/sims.log`). Tool: `bash tools/run_dec12_sims.sh compost` and
`bash tools/run_dec12_sims.sh alert "gate main"`. Heroes, levels, seeds and counts are those of the Dec 9 sims: the model's
reference player of each Path, played by the planning AI, at level 11 (a second zone's main dungeon), 15 (a fourth zone's
gatekeeper) and 17 (a fourth zone's main dungeon). A dungeon number is "cleared in one go, no retry, none of a real run's
boons", so read it as a comparison, not as the chance a player gets through.

## Compostella, as a second zone (Part B5)

80 runs of the Rotheart, route A, 20 per Path, the same seeds both times.

| | Heroes who reach her | Who win | Share | The Rotheart in one go |
|---|---:|---:|---:|---:|
| 26 HP (before) | 30 | 6 | 20% | 8% |
| 23 HP (-10%) | 30 | 9 | **30%** | 11% |

The owner's test was "about 30% of the heroes who reach her": it reads 30%, so **-10% HP is applied** (26 to 23, in
`data/dungeons/dungeon_content.json`). Her HP is one number for every place; the other places were not re-measured.

Where the other 50 runs end: Hortensia Clipwell stops 31 of the 75 who reach her (41%), the Thorn Maze Stalker 8 of 44, the
Hive of Mutant Bees 6 of 36, the Overgrown Scarecrow 5 of 80. Clipwell, not Compostella, is where most second-zone runs end.

## High Alert: each zone as the fourth zone (Part C)

Enemy units +1/+1 on the gatekeeper and on every fight of the main dungeon. Gatekeepers: 40 games. Main dungeons: 32 runs of
route A. "Before" is the game without the rule; nothing else differs.

| Zone | Gatekeeper before | after | Main dungeon before | after | Change |
|---|---:|---:|---:|---:|---:|
| The Gainlands (House of Gains) | 100% | 100% | 88% | 72% | -16 |
| The D.N.A. (Hall of Final Audits) | 100% | 98% | 72% | 47% | -25 |
| The Endless Buffet (Test Kitchen) | 100% | 95% | 94% | 44% | -50 |
| The Verdant Dump (Rotheart) | 100% | 95% | 63% | 22% | -41 |

Fight by fight, won of reached, before then after:

| Dungeon | Fight | Before | After |
|---|---|---:|---:|
| House of Gains | Treadmill Sprinter | 32/32 | 32/32 |
| | Vivienne Quota | 31/32 | 29/32 |
| | Cell Block Brawler | 29/31 | 27/29 |
| | Trophy Hall Honor Guard | 29/29 | 25/27 |
| | Chancellor Clench | 28/29 (97%) | 23/25 (92%) |
| Hall of Final Audits | Intake Clerk | 32/32 | 29/32 |
| | Notary Wraith | 30/32 | 26/29 |
| | Resurrection Permits Zombie | 29/30 | 23/26 |
| | Undersecretary Vellum | 28/29 | 20/23 |
| | Executive Elevator Operator | 28/28 | 20/20 |
| | Mortimer Grimsby | 23/28 (82%) | 15/20 (75%) |
| Test Kitchen | Prep Station Sous-Chef | 32/32 | 32/32 |
| | Unfinished War Machine | 32/32 | 29/32 |
| | Assembly Line Golem | 32/32 | 29/29 |
| | Cannon-Blender Gunner | 32/32 | 28/29 |
| | Expediter of the Pass | 32/32 | 26/28 |
| | **The Doppelganger** | 30/32 (94%) | **14/26 (54%)** |
| Rotheart | Overgrown Scarecrow | 32/32 | 29/32 |
| | Hortensia Clipwell | 28/32 | 25/29 |
| | Thorn Maze Stalker | 27/28 | 23/25 |
| | Hive of Mutant Bees | 27/27 | 19/23 |
| | **Archdruid Compostella** (23 HP) | 20/27 (74%) | **7/19 (37%)** |

## What to make of it

- **Gatekeepers do not notice.** A level-15 hero loses at most 2 games in 40.
- **No single fight becomes a wall in the strict sense** (under a third of the heroes who reach it win). Two come close
  enough to flag:
  - **Archdruid Compostella: 74% to 37%.** With the fights before her each a little harder too, the Rotheart in one go falls
    to 22%: as a fourth zone it is now about as hard as it is as a third zone without the rule (13% on Dec 9, before her -10%).
  - **The Doppelganger: 94% to 54%.** The biggest drop of any fight; why this fight feels the +1/+1 most was not looked
    into. The Test Kitchen as fourth zone drops from the easiest of the four (94%) to 44%.
- **The House of Gains and the Hall of Final Audits take it as meant:** harder throughout, no fight under 75%.
- The order of the zones as fourth zone was Kitchen, Gains, Audits, Rotheart (94, 88, 72, 63). It is now Gains, Audits,
  Kitchen, Rotheart (72, 47, 44, 22).

No other number was changed. If the Dump or the Kitchen feels like a wall in play, the two lightest changes would be
High Alert as +1/+0 in those two dungeons, or leaving their bosses' tokens at their stated size; neither was simulated.

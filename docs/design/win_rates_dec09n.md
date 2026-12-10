# Win rates as second and third zone (Dec 9 night, Part A3)

Every row: `docs/design/sim/dec09n/zone_fights.md` (32 batches, 0 stopped by the time limit, 0 script errors; log
`_logs/dec09n/zone_fights.log`). Tool: `bash tools/run_dec09n_zone_fights.sh`. Heroes are the model's reference player of
each Path at level 9 to 11 (second zone) and 12 to 14 (third). Gatekeepers and roamers 40 games, dungeons 32 runs.
Dungeon numbers are "cleared in one go, no retry, none of a real run's boons": a real player retries a lost fight and
keeps going, so read them as a comparison between zones, not as the chance a player gets through.

## What changed tonight, measured

| Rule | Before | After |
|---|---:|---:|
| The Test Kitchen (Buffet main dungeon) as **second** zone: enemy units -1 attack until two zones are free | 38% | **72%** (+34) |
| The Test Kitchen as third zone (two zones free: full strength) | 41% | 41% |
| Roamers and gatekeepers as second or third zone (tonight's roamer rule ends with the first freed zone) | same | same |

The Kitchen as second zone now sits beside the House of Gains (59%) and no longer drops below what it is as first zone (34%).

## Where each zone stands (after)

| Zone | Gatekeeper 2nd / 3rd | Roamers 2nd / 3rd | Side dungeon 2nd / 3rd | Main dungeon 2nd / 3rd | Where runs end |
|---|---:|---:|---:|---:|---|
| The Gainlands | 100 / 100 | 98 / 98 | 91 / 94 | 59 / 53 | Chancellor Clench 19 of 24, 17 of 23; Honor Guard 24 of 31 |
| The D.N.A. | 95 / 100 | 98 to 100 | 44 / 56 | 19 / 38 | Mortimer Grimsby 6 of 15, 12 of 18; Vellum 15 of 22; Notary Wraith 25 of 31. Side: Betty Bones 14 of 30, 18 of 31 |
| The Endless Buffet | 78 / 100 | 90 to 95 / 93 to 98 | 69 / 69 | 72 / 41 | The Doppelganger 23 of 25 (eased), 13 of 22 (full). Side: Itamae Supreme 22 of 31 |
| The Verdant Dump | 100 / 100 | 88 to 98 / 95 to 100 | 6 / 19 | 6 / 13 | Compostella 2 of 16, 4 of 17; Hive of Mutant Bees 17 of 26. Side: His Majesty the Raccoon 2 of 26, 6 of 29 |

## Proposals (none applied; none of them simulated yet)

In order of how much they matter. Each is small, keeps the zone's grade order (the Dump hardest) and touches one fight.

1. **Compostella (the Dump's boss) is a wall at every place: 2 of 16, 4 of 17, and 1 of 10 as first zone.** Every other
   boss is beaten by a third to four fifths of the heroes who reach it. Proposal: her HP -10% at all places (a number in
   her encounter, not a new rule). Aim: about 30% of those who reach her as second zone. If one step does not reach it,
   her opening hand one card smaller rather than more HP off.
2. **His Majesty the Raccoon (the Dump's side dungeon): 2 of 26, 6 of 29**, and the side dungeon now says "meant for
   later" (tonight, A2). As fourth zone it is 24 of 32, so it is tuned for the end of the game. Proposal: leave the fight,
   and make the "meant for later" line on this door name the level ("best at level 15 or more"). No number changes.
3. **Mortimer Grimsby as second zone: 6 of 15** (12 of 18 as third, 23 of 28 as fourth). Proposal: the Kitchen's rule for
   the Hall of Final Audits too: enemy units -1 attack until two zones are free, final boss excluded from nothing.
   Expected from the Kitchen's result (+34 points): the Hall from 19% to roughly 40 to 50%.
4. **The Test Kitchen as third zone drops from 72% back to 41%.** The step is steep because the ease ends at once.
   Proposal: nothing now; if testers feel it, keep the -1 only on the Doppelganger's units until three zones are free.
5. **Chef Fennel Gravois as second zone: 78%**, the only gatekeeper under 95%. Fine for a gate; no change proposed.
6. **The Gainlands and the roamers need nothing.**

To measure a proposal: add it as an "after" rule in `tools/dec09n_zone_fights_tool.gd` and run
`bash tools/run_dec09n_zone_fights.sh "main" "2 3"` (about 8 minutes a zone and place).

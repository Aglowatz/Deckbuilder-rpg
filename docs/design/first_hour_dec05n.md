# The first hour, one run per Path (Dec 5 night, Part D3)

**How it was played.** The strict playthrough bot (`bash tools/run_strict_playthrough.sh <path> 720`, the Nov 17 bot): a new game with
each starting Path, every walk with real keys along the quest arrow's route, every step done by walking to its place and pressing E,
every fight played by the game's own planning AI in the hero's seat, a lost fight retried (never decreed), no debug state. Each run was
stopped after 12 minutes of real time. The bot plays fights at speed and skips the side content a person would linger on, so **its
12 minutes cover what a new player does in roughly the first hour**: the opening forest and the Forgotten Cave, Crosspath's errands
(Maren, the shops, the store room, Bertram's armory fight), the first gatekeeper, and the first zone (the Beefcake run freed its zone;
the other three spent the rest on their zone's side dungeon). Logs: `_logs/dec05n/first_hour_<path>.log`; summaries by
`python tools/first_hour_summary.py <log>`. Under the save guard: your saves hashed the same before and after.

**Not recorded tonight: the HP left after each fight** - the bot did not log it. It does now (`fight won for real: ... (level N, H HP
left)`), for the next run.

## Per Path

| | Beefcake | Gourmand | Necrocrat | Refusemancer |
|---|---|---|---|---|
| The forest and the Forgotten Cave | 1.5 min (bot), L3, 520 gold | 1.7 min, L3, 520 gold | 1.7 min, L3, 520 gold | 1.9 min, L3, 520 gold |
| Crosspath, settling in (to the armory fight) | 3.0 min, L5, 609 gold, 2 gear | 2.7 min, L5, 584 gold | 2.6 min, L5, 584 gold | 2.8 min, L5, 584 gold |
| First gatekeeper | won first try (L5) | won first try (L5) | won first try (L5) | won first try (L5) |
| Then | the House of Gains, freed at 6.0 min (L8, 1,314 gold, 7 gear); one loss on its third fight, won on the retry | the Raw Deal side dungeon (S-GOUR) at L5-6: its third fight lost twice | the Waiting Room side dungeon (S-NECRO) at L5: lost its first fight once and its third fight once | the landfill side dungeon (S-REF) at L5-6: its third fight lost once |
| Fights | 13 started, 11 won, 1 lost | 12 started, 10 won, 2 lost | 12 started, 9 won, 2 lost | 11 started, 10 won, 1 lost |
| Got lost (no marker where it went) | none | the arrow pointed at the Gainlands (fixed) | the arrow pointed at the Gainlands (fixed) | the arrow pointed at the Gainlands (fixed) |

**In words.**
- **Beefcake** has the smoothest first hour: its own zone is the first the quest arrow names, and the House of Gains was cleared at
  level 6 with one retry.
- **Gourmand, Necrocrat and Refusemancer** all reach their gatekeeper with the same level and gold and win it first time. All three then
  met the same thing the Beefcake run did not: a **side dungeon at level 5 to 6 whose third fight beats a fresh deck** (a proposal below).
- The **Crosspath part is the same length for every Path** (about 1 minute of bot time after the cave: the same errands, the same two
  fights), and nobody lost a fight before the gatekeeper.

## Fixed tonight (a bug or a missing hint)

**"Free the Four Zones" pointed every new player at the Gainlands.** After the armory errand the tracked main quest is Gatekeeper
Brannoch's "Free the Four Zones", and its arrow went to its first step, the Gainlands, whatever the Path. Elder Maren and the HUD's
"Your Path" line send a Gourmand down the Buffet road, a Necrocrat down the D.N.A. road and a Refusemancer down the Dump road, so three
Paths in four got two directions at once. The quest now points at the hero's own Path zone first (the zone Maren names), then at the
others in the usual order; nothing about which zones you may enter changed. `core/quests/quest_log.gd` (`current_index`),
`UnlockState.first_zone`; test `tests/core/quests/test_dec05n_first_zone_arrow.gd` (3).

## Found, and not a game fault

- **"TRAPPED" walks** (the bot's walker could not follow the arrow's route and was moved; 1 to 4 a run): the same spots appear in every
  strict run since November (the side dungeon doors up on the zones' plateaus, the walk from the west lane to Bertram's smithy). Tonight's
  Crosspath walk smoke walked to all seven shop doors, Bertram's included, and the zone walk smokes reach the doors: the bot steers with
  four keys and no path-finding round props. Listed for the next critic pass with a person at the keys.
- **"No marker" on a side dungeon door** while the tracked quest is the zone's main line: the arrow follows the tracked quest, as
  designed; the door has its own map pin.
- **Stretches with nothing to do, tutorial moments, screens without explanation:** a bot cannot judge these. No screen opened without
  its first-time tip; no step waited on something the game had not offered (no BLOCKER lines).

## Balance findings (proposals only; no number was changed)

1. **The three side dungeons a non-Beefcake hero meets first are a wall at level 5 to 6** (their third fight: S-GOUR lost twice, S-NECRO
   and S-REF once each). They are optional and a person would usually do the zone's main line or a favour first, but the bot shows a
   new player can walk into them right after the gatekeeper. *Proposal:* keep them, and have the side dungeon's door say its level the way
   the main dungeons' doors do (a hint, not a number change); or lower the third fight's enemy level by one.
2. **Beefcake's first hour is easier than the others'** (11 of 13 fights won and its zone freed, against 9 to 10 won and no zone freed in
   the same time). Mostly the route (its zone comes first in the old arrow order and its side dungeon is postgame) rather than the cards.
   *Proposal:* re-run tomorrow with the arrow fix (the others now go to their main line first) before reading anything into it.

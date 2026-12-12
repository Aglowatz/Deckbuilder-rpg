# Dec 12: the owner's answers, Grandmaster Flex's buffs, and High Alert for the last zone

Repo: C:\Dev\Deckbuilder-rpg. Work without stopping to ask. Log questions under "Dec 12" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Dec 10");
- the "Dec 9 night" section;
- `core/zone/zone_order_ease.gd`.

Run `git status` and tag `pre-dec12`.

House rules are as in `docs/prompts/fable_dec09_night.md`:
- headless Godot;
- STOP_OVERNIGHT, one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push in small steps, no public upload;
- the owner constraints;
- a test for every change;
- the audits stay green;
- SaveGuard.

New or changed lines go in `docs/dialogue/dec12_lines.csv` with `_ids.txt`. List every card or token change for the owner's Google Sheet.

## Part A — Grandmaster Flex: no equipment buffs, 3/5 with the Beefcake buff
The owner saw Flex much stronger than 3/5. **He was probably buffed by the player's equipment and the Beefcake zone bonus.**
1. **Find every way Flex (the token T-15, the castle ally and any other Flex unit) gets buffed** in play: player equipment that buffs "your units", zone or dungeon bonuses (the Beefcake one), allies' auras, Path bonuses. Reproduce what the owner likely saw and write down the numbers.
2. **The player's equipment buffs never apply to Flex.** Mark him as exempt from equipment effects (show "Not affected by equipment" in his tooltip if there's a natural place).
3. **With the Beefcake buff he ends up a 3/5.** Set his base stats so that **his total with the Beefcake zone bonus is 3/5**. If the bonus is +1/+1, his base becomes 2/4. Wherever there's no Beefcake bonus he shows the lower base; say what you chose and why if the bonus varies.
4. Other buffs during play (cards that buff "your units") still work normally, unless that makes no sense; say so.
5. Card and gear audit expectations, tests and the sheet list (T-15).

## Part B — The owner's answers to "Dec 10" and "Dec 9 night"
1. **Old Meatloaf after his quest** gets the mended look (open eyes, no sparks) and the name "Old Meatloaf". Check his art set has a fitting frame; if not, make the best mended look from existing art and add a Batch 24 row.
2. **Reward-locked cards in drafts** stay playable in a draft but not keepable: keep.
3. **The Forgotten Vault pays 20 essence of each Path** (was 18).
4. Loadout names stay at 12 letters, and "last valid deck" stays the first full deck in slot order: keep both.
5. **Compostella -10% HP:** run one confirming sim (batched) for her as a second zone. If about 30% of heroes who reach her win (roughly as predicted), **apply -10% HP.** If the sim says otherwise, report it and don't apply.
6. **The Fog trap keeps the name and art "Tripwire".**
7. **The Fedora** keeps "the first card you play each duel costs 2 less".
8. **UI scale 1.25 on the Steam Deck:** hold, no change.
9. **"Not in stock yet"** everywhere a shop shows an item that isn't for sale yet (Bertram's "Coming soon" included).
10. **The build to ship is the normal one.** Keep exporting both, with the normal one first in the report.

## Part C — High Alert: the last zone braces itself
The mirror image of Caught Unprepared. **Once three zones have been freed, the remaining zone is on High Alert:**
- **its gatekeeper** (if not yet beaten) **and every fight in its main dungeon** get **enemy units +1/+1**;
- roaming enemies and side dungeons are unaffected (the same scope rule as Caught Unprepared);
- it ends when that zone is freed (there's then nothing left to apply it to). Primm's Castle and the postgame are unaffected.

**The badge** (in the style of Caught Unprepared, with a fitting colour, for example amber or red rather than green), on separate lines:
> High Alert
> Your exploits have the last zone on high alert.
> Enemy units: +1/+1.

Show it in the battle's rule badge and tooltip and on the "Before the fight" card.

**A one-time notice** when the third zone is freed, in Plume's PR voice or as a fitting character line, matching the Primm-on-alert broadcast: Primm orders the last zone to full readiness. It goes in the dialogue CSV.

Old saves with three zones freed get it from their current state. Tests: the scope, the start and end, the badge text, old saves.

**Sim (batched):** each zone as the fourth zone, before and after +1/+1 (the gatekeeper and main dungeon, at the usual level band). Report the win rates and flag any fight that becomes a wall. Don't change other numbers.

## Part D — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the audits, the draft smoke, the walk smokes, `gamepad_smoke` and the probes;
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
   - Also check the Gear Loadouts box at a true 1280x720 window (open from last time).
2. **Export 1.0.0, both builds** (normal first, then `-slim`), each with the exported smoke, the three `play_exported.sh` checks and a test bug report. Godot must be closed; if the owner's is open, skip and say so.
3. **`docs/overnight_report.md`,** at the top, under "Dec 12":
   - each part done or not, with shots;
   - what was buffing Flex and his new numbers;
   - the Compostella sim and whether -10% was applied;
   - High Alert, its text and its win rates;
   - every changed line;
   - the card and token changes for the sheet (including T-15 and C-16 Tripwire if not yet listed);
   - what's left;
   - the zips;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push. No public upload.

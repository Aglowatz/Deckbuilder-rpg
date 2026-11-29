# Nov 29: the Endless Buffet's flags, bakery and ground; puzzle and draft rewards; the owner's balance decisions

Repo: C:\Dev\Deckbuilder-rpg. This run is on Opus. Work without stopping to ask. Log questions under "Nov 29" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Nov 28");
- the owner's screenshots in `docs/overnight_shots/nov29/ref_*.png`:
  - `ref_buffet_flags.png`: bunting not joined up;
  - `ref_buffet_bakery_riverbank.png`;
  - `ref_buffet_ground_dip.png`: the ground dips at the back left and the player's feet show under the barrier;
  - `ref_puzzle_prizes.png`;
  - `ref_draft_of_day_portraits.png`: heads cut off.

Run `git status` and tag `pre-nov29`.

House rules are as in `docs/prompts/opus_nov26_day.md`:
- STOP_OVERNIGHT;
- one Godot at a time, `--min-free=1200`;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push after each part, no public upload;
- the owner constraints;
- a test for every change.

**Saves:** the SaveGuard rules stand; check the owner's real save folder before and after every bot or script run.

Shots go in `docs/overnight_shots/nov29/`, new lines in `docs/dialogue/nov29_lines.csv` with `_ids.txt`, and new art rows in `docs/art/batch22.csv`.

## The owner's decisions (apply all of these)
- **Every decision in the Nov 28 report** (1–6) is approved as recommended:
  1. the marker sits on the head with the name above it;
  2. the scripted bright bubbles stay;
  3. the Buffet keeps 30% of its oppressed look;
  4. the bakery placement is replaced by Part A2 below;
  5. Royal Audit at 3, for enemies too;
  6. the Raccoon re-measure note.
- **From the Nov 26 night proposals:**
  1. **The Puzzle Tables stay in the Shuffle House arena line.**
  2. **Table 5 is reworked** (Part B3).
  3. **The two postgame walls are approved:** the Ancient Spotter's Ancient Form goes from +5/+4 to **+3/+3**, and **the Echo of the Rotheart loses its "heals 2 at the start of each of its turns"**. Re-run their fights (batched) and report the new win rates.
  4. **The Raccoon costs 1** (keep it at 1 or set it to 1). **En Garde-Manger becomes 3/4.** No change to the Zombie or Escoffina.
  5. **Classic Draft replays give full rewards,** the same as the first time (not +50%).
  6. **Puzzles pay their prize once** (keep).
- **Draft of the Day:** it pays its rewards **once per day**. They're **significantly better than a standard Classic Draft:** about **+50% gold and XP plus one extra pack**. Show "Today's prize claimed" after it's been paid, and let the player still play it afterwards for no prize. Test the daily reset with the game's day logic and clock, and make sure changing the system clock can't farm it (use the same guard as any other daily system in the game, or the safest simple rule).
- Re-run the draft economy sim (batched) for Classic replays and Draft of the Day, and report gold and XP per hour against replaying the main dungeons.

## Part A — The Endless Buffet
1. **The bunting:** every string of flags runs from one pole to the next, attached at both ends, with the same sag and spacing. No string stops short, floats or runs past a pole. Check every bunting string in the Buffet, then the same system in the other zones and Crosspath. A probe or test confirming both ends of each string meet a pole would be ideal.
2. **The bakery on the river bank looks out of place.** Find out whether it's used by any quest, NPC, shop, event or script.
   - **If it's purely decorative: remove it.**
   - **If it's used:** make it smaller and move it onto the cheese plateau, making the plateau bigger to fit it and a clear path to its door. Keep its quest or interaction working.
   - Say in the report which case it was. Shots before and after.
3. **The ground dip at the back left:** the ground drops before the barrier, so the player's feet show under it. Fix it the easier way, either by raising the ground or by extending the barrier down to meet it. Check the Buffet's other edges for the same gap. A walk-smoke check that the player's feet never go below the visible ground would be ideal.
4. Walk smokes, the fade probe and the NPC probe stay green.

## Part B — The Shuffle House
1. **The Puzzle Tables' prizes:** remove "your Path's Pack". Players choose a Path only for their starting deck, and it shouldn't affect anything else. **Table 2 gives one pack of each Path** (four packs). Review all five prizes so they feel good for the effort (gold, XP and packs rising with each table, table 5 the best), and keep them in line with the economy sim. Also look for "your Path" rewards anywhere else in the game and replace them with something Path-neutral; list what you found.
2. **"Who might sit down" portraits** (Draft of the Day and anywhere else that shows NPC icons): the heads are cut off. Frame every small portrait on the face and head, like a portrait, using a per-NPC crop or offset in data where needed. Make a contact sheet of every NPC icon to check none is cut off.
3. **Table 5, All In ("Honest" Hal Lowball), reworked:**
   - **remove the "Hal folds at seven units" win condition;**
   - **replace "2 damage to each of your units each turn" with "on his turn, Hal destroys a random non-Infrastructure card you control"** (units, tools, wonders and so on);
   - keep his 3/4 Bulldoze Pit Boss each turn, unless the sims say otherwise.

   It must still be deterministic: use a fixed, seeded choice so the same deck and plays give the same result every time, and the "Before the fight" panel says how it picks.

   Re-design the intended exploits (for example cheap, wide boards that can afford losses, Infrastructure-based value, recursion, or ending it fast). Re-run the puzzle sim:
   - at least two early exploit decks win;
   - a late brute-force deck wins;
   - the reference decks mostly lose.

   Update the hint, the panel text, the design doc, the recorded winning line and the tests.

## Part C — Left from Nov 28
1. **The Mutant Bee token** shows mushroom art. Give it the best stand-in from existing art (a bee or insect), and make sure it has a Batch 22 row.
2. **The build is 911 MB unpacked,** over the 750 MB budget. Find the biggest wins that don't lower visible quality: unused or duplicate assets, oversized textures for how they're shown, music and voice compression settings, and leftover test or shot files in the export. Apply the safe ones and report the before and after. Don't touch the look of anything on screen.

## Part D — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the draft smoke, the walk smokes and the probes;
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`, then the exported smoke and the three `play_exported.sh` checks. Godot must be closed. If the owner's Godot is open, skip the export and say so.
3. **`docs/overnight_report.md`,** at the top, under "Nov 29":
   - each part done or not, with shots;
   - the bakery verdict;
   - the new puzzle prizes and Table 5's sims;
   - the postgame walls' new win rates;
   - the draft economy numbers;
   - the build size before and after;
   - what's left;
   - the zip;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push. No public upload.

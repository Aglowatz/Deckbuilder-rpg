# Dec 9: the Caught Unprepared wording, and finishing the Dec 8 run (the PC shut down overnight)

Repo: C:\Dev\Deckbuilder-rpg. The owner's PC shut down during the Dec 8 run. Work without stopping to ask. Log questions under "Dec 9" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- `docs/prompts/fable_dec08.md` (the brief that was cut short).

**What's already committed from Dec 8:** Parts A–E, the last commit at 22:31: "the quest audit accepts a deliberate search step; the defeat-line test follows the place-aware line". **Not done:** Part A6 (the win-rate check) and all of Part F (the full checks, the export and the report; `docs/overnight_report.md` still starts with "Dec 6").

1. **Run `git status` first.** The shutdown may have left uncommitted or half-written files, or a broken `.godot` cache or lock files. Check each changed file: finish and test it, or discard it if half-done, and say which.
2. If Godot's import cache looks damaged, re-import headless before testing.
3. Tag `pre-dec09`.

House rules are as in `docs/prompts/fable_dec05_night.md`:
- headless Godot for every script;
- STOP_OVERNIGHT, one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push after each part (smaller commits are welcome, since the PC may shut down again), no public upload;
- the owner constraints;
- a test for every change;
- SaveGuard (hash the owner's save folder before and after, and check it now in case the shutdown happened mid-save).

**Don't apply the "Dec 6" decisions.** They wait for the owner.

## Part A — The Caught Unprepared wording
The owner doesn't like "They weren't expecting you this soon": the enemies weren't expecting anything at all, and simply aren't ready to be attacked. The name stays **"Caught Unprepared"**. The badge text becomes:

> The enemies are caught off guard.
> Enemy HP: about NN% lower. Enemy units: -N attack.
> Lasts until you free your first zone; then Primm is on alert.

(NN and N from the formulas; leave out a line that doesn't apply.)

Update it everywhere it shows: the battle's rule badge and its tooltip, the "Before the fight" card (all three lines), the dungeon map or rule list if it appears there, the Collection Book or help or glossary if it's described, tests and docs. Check the Primm-on-alert broadcast still reads naturally next to it. Shots of the badge, its tooltip and the "Before the fight" card.

## Part B — Finish Dec 8, Part A6: the win rates
With roamers and side dungeons at full strength and no ease after the first freed zone, measure (batched, with the Dec 8 sim runner):
- **the first-hour bot for each Path** (as in `docs/design/first_hour_dec05n.md`);
- **the zone sims** for each zone's gatekeeper, main dungeon, roamers and side dungeon, as a first, second, third and fourth zone, at sensible player levels.

Report the win rates before and after, and flag any zone or fight that becomes a wall. **Change no numbers.** The owner decides.

## Part C — Finish Dec 8, Part F: checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the audits, the draft smoke, the walk smokes, `gamepad_smoke` and the probes;
   - the four story bots, one after another (they must pass the new well-key and Forgotten Vault quest flow);
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`, then the exported smoke, the three `play_exported.sh` checks and a test bug report.
3. **`docs/overnight_report.md`,** at the top, under **"Dec 8 + Dec 9"** (one section covering both):
   - each Dec 8 part and today's parts, done or not, with shots;
   - what the shutdown left behind and what you did with it;
   - the new Caught Unprepared rule and wording, and the win rates before and after;
   - the Primm-on-alert line;
   - the well-chest quest flow and the chest's new spot;
   - the hidden vault reward;
   - Bertram's unlock schedule (12 at the start, 5 after the first freed zone, 3 after the second, the advanced rack at level 13);
   - every changed line (the dialogue CSV);
   - what's left;
   - the zip;
   - decisions needed (at most 6, each with a recommendation).
4. Update the release checklist and the release notes. Commit and push. No public upload.

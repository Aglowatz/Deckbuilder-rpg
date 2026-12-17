# Dec 16 night: the owner's answers to "Dec 16", Seasoning Station, the draft smoke hang, Primm by Path

Repo: C:\Dev\Deckbuilder-rpg. Work without stopping to ask. Log questions under "Dec 16 night" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Dec 16"), especially "Decisions for you", "Sims" and the draft smoke warning;
- `docs/design/sim/dec16/`.

Run `git status` and tag `pre-dec16-night`. Report uncommitted changes and don't touch them.

House rules are as in `docs/prompts/fable_dec09_night.md`:
- headless Godot;
- STOP_OVERNIGHT, one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push in small steps, no public upload;
- the owner constraints;
- a test for every change;
- the audits stay green;
- SaveGuard.

New or changed lines go in `docs/dialogue/dec16_night_lines.csv` with `_ids.txt`. List every card, token or rule-text change for the owner's Google Sheet.

## Part A — The owner's answers to the "Dec 16" decisions
1. **The Pantry Mimic** copies **the first two units the player plays each game** (not one), and **gets more HP.** Aim for about a 70% player win rate at level 21.
   - Sim batched: first with two copies and today's HP, then two or three HP steps.
   - Pick the step closest to 70%, apply it, and report every step.
   - Update the Mimicry rule text ("The first two units you play each game are copied for the Mimic.") and the Gilded Pantry's blurb.
2. **Grandmaster Flex's hidden per-turn buff stays removed.** Nothing to do; make sure a test guards it.
3. **The scene before File Complete:** you read it correctly. Keep it.
4. **"I am sorry about the numbers"** and the feat "Sorry About the Numbers": keep.
5. **The four Pathwork names** (the owner didn't answer). Apply your recommendation:
   - keep the Pathwork Throne, Waistcoat and Cloak;
   - rename the level 30 title to **"Legend of Pathordia"**, with saves that already hold it showing the new name.
   - Flag it at the top of the report as applied by default, revertible in one commit.
6. **Kestrel's "The Older Way"** (no answer): keep as is, per your recommendation. Flag it the same way.

## Part B — Seasoning Station (G-14)
- The text "Golem tokens you control get +1/+1." becomes **"Tokens you control get +1/+1."**
- It applies to **every token** the player controls, including those created later, and stops when it leaves play, exactly as it works for Golems now.
- Check how it combines with token-heavy cards and Paths (Refusemancer Garbage and Raccoons, Necrocrat tokens, Gourmand Golems).
- Run the card audit, and a short batched sim of the decks that use it most, before and after. If it becomes clearly too strong (for example a deck's win rate jumps by more than 10 points), report it with a recommendation, but **apply the owner's change anyway.**
- Leave the flavour text as it is, unless it now reads wrong; if so, suggest new flavour text in the report and leave the old.
- Add G-14 to the sheet list.

## Part C — The draft smoke hang
The draft smoke hung for 40 minutes once on Dec 16 and couldn't be reproduced. A real player could hit an endless loop in a fight. **Hunt it down.**
1. Add a **turn and action cap** to every fight the smokes and sims run. When a fight passes, say, 60 turns or 5,000 actions, dump its state (the seed, both boards and hands, the last 50 log lines and the active rules) to `_logs/dec16_night/hang_*.txt` and end it as a failure.
2. Run the draft smoke **many times with different seeds** (batched within the time limit, for example 20 to 40 runs), plus a long sim of random draft fights, especially those with the Pantry Mimic, copied units, Flex, Seasoning Station and tokens.
3. If a hang is caught: find the cause, fix it, and add a test with that seed.
4. **In the game itself**, add a safety net: if one action resolves more than a large number of triggers in a chain (a loop), stop the chain, log it and let play continue. The player must never be frozen. Make the limit generous enough that no legal play ever hits it, and say what it is.
5. Report what you found, even if nothing.

## Part D — Primm by Path
The Dec 16 sim had Beefcake winning 1 of 8 against Primm and Necrocrat 8 of 8. **Find out if it's real.**
- Re-run Primm (three phases, the usual allies and boons, level 22) with **at least 30 games per Path**, batched.
- If one Path is under 30% or over 85%, find why: which phase stops it, and which Primm rules (Standardization 3/3, etc.) hit it hardest.
- Propose at most two small fixes for that Path's side (for example, a boon or ally for that Path, or a phase rule that hits all Paths evenly), each with a sim.
- **Don't apply them; report them as decisions.** No difficulty settings and no changes to combat pacing.

## Part E — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the audits, the draft smoke (several runs, with the new cap), the walk smokes, `gamepad_smoke` and the probes;
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0, both builds** (normal first, then `-slim`), each with the exported smoke, the three `play_exported.sh` checks and a test bug report. Godot must be closed; if the owner's is open, skip and say so.
3. **`docs/overnight_report.md`,** at the top, under "Dec 16 night":
   - each part done or not;
   - the Mimic HP steps and what was chosen;
   - Seasoning Station before and after;
   - the hang hunt and the in-game loop limit;
   - Primm by Path, with the proposed fixes;
   - every changed line;
   - the changes for the sheet;
   - what's left;
   - the zips;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push. No public upload.

# Dec 17: Beefcake Alarm Clock, the stuck draft dialogue, Flex's robes, copy counts on prize picks

Repo: C:\Dev\Deckbuilder-rpg. Work without stopping to ask. Log questions under "Dec 17" in `docs/overnight_inbox.md` and take the safest choice.

**This run comes after `docs/prompts/fable_dec16_night.md`.** If that run's report section ("Dec 16 night") isn't at the top of `docs/overnight_report.md`, or its parts aren't all committed, finish it first as Part 0. The owner has since confirmed its decisions 5 and 6: "Legend of Pathordia", and "The Older Way" kept as is. Remove the "applied by default" flag for those two.

Read first:
- the top of `docs/overnight_report.md`;
- the dungeon draft's champion-prize flow (the Draft Table, "A champion's prize: take one of three") and the post-battle dialogue that plays before it;
- the scene where Grandmaster Flex is first freed;
- every screen where the player picks a card as a prize.

Run `git status` and tag `pre-dec17`. Report uncommitted changes and don't touch them.

House rules are as in `docs/prompts/fable_dec09_night.md`:
- headless Godot;
- STOP_OVERNIGHT, one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push in small steps, no public upload;
- the owner constraints;
- a test for every change;
- the audits stay green;
- SaveGuard.

New or changed lines go in `docs/dialogue/dec17_lines.csv` with `_ids.txt`. List every card change for the owner's Google Sheet.

## Part A — The Beefcake Alarm Clock (B-22)
- Rename **"Alarm-ish Clock"** to **"Beefcake Alarm Clock"** (keep the id B-22 and the art).
- **New text:**
  > Exhaust, pay 1: attach to target unit you control.
  > At the beginning of combat on your turn, flip a coin. Heads: attached unit gets +3/+0, Hustle and Bulldoze until the end of your turn. Tails: attached unit becomes exhausted.
- Change the effect to match: Heads gives +3/+0, Hustle and Bulldoze; Tails exhausts the unit.
- Show the keyword tooltips, and make sure the coin-flip readout says which side came up.
- Update the card audit and the AI's valuation.
- Save migration: owned copies, decks and loadouts keep working under the new name.
- Keep the flavour text, unless it reads wrong now; if so, suggest a line in the report.
- Run a short batched sim of a Beefcake deck with it, before and after; report it.
- Add it to the sheet list.

## Part B — Vivienne Quota's post-battle dialogue stuck over the prize picks
In the Beefcake dungeon draft (the House of Gains), after beating Vivienne Quota, her dialogue box and portrait ("Ninety-four seconds...") **stayed on screen over the Draft Table's "take one of three"** screen. It covered the cards and swallowed the clicks. The owner could only click through it on the next screen.
1. **Reproduce it** with a bot, and find the cause: for example the prize screen opening while the dialogue is still up, two layers fighting over input, a dialogue not freed, or a "seen before" skip path.
2. **Fix it** so the post-battle dialogue always finishes (or is skipped) and closes **before** the prize screen takes input. The prize screen must never open under a live dialogue.
3. **Check every dungeon draft's boss and champion, and every fight that has a post-battle line followed by a reward or pick screen**, both with and without "seen before" skips, and with mouse, keyboard (E, Space, Esc) and pad.
4. Add a test, and a smoke check that fails if a dialogue box is visible while a pick screen is open.

## Part C — Grandmaster Flex keeps his robes when first freed
When the player first frees Flex he talks to them already shirtless (NPC-FLEX_REVEAL). He should still be **in his ragged robes** at that point.
- Use the robed portrait (NPC-FLEX) for every line until the moment in the story where he tears off his robes (the throne room, "Stand back a little, son...").
- Use NPC-FLEX_REVEAL only from that moment on: after the reveal, on the map, and in the postgame.
- Check every place that picks his portrait (dialogue, map lines, castle ally, codex) against the story flags, including old saves on either side of the reveal.
- Add a test, and shots before and after.

## Part D — Copy counts when picking prize cards
When the player picks a card as a prize, they need to see how many copies they already own. This covers:
- a draft's champion prize and the keep-one screen at the end of a draft;
- fight rewards;
- Auntie Alembic's brews;
- quest rewards;
- packs, if a pick is offered;
- any other "choose a card" reward.

**When a card is hovered and enlarges, show "You own 1/3"** (owned out of the deck limit for that card, using the real limit, for example legendaries) **just below the enlarged card**, styled like the game's small labels.
- Also show it for keyboard and pad focus, not just the mouse.
- If the player owns the maximum, show it in a warm amber colour (for example "You own 3/3: max") so they know an extra copy is wasted. Say what happens to extra copies now (essence? nothing?) and add that to the label if there's a rule.
- Draft-only picks (cards that join only the draft deck) show the collection count too, labelled the same way.

Tests: the count for owned, unowned and maxed cards, and the focus paths. Shots: the champion prize, the keep-one screen and a fight reward.

## Part E — Art for the morning
Batch 24 is set up in the owner's sheet (tab "Batch 24 Dec 17").
- Its rows are NPC-AGNES-GHOST, AGNES-SPRITE-GHOST, STORY-GRAVESIDE, **STORY-CLENCH-THRONE** (a redo: Clench a big man but not a giant, his soldiers beefcake humans and animal folk in tight uniforms matching his), UI-PACK-LOCKED-P, BUFF-NPC-OLD-MEATLOAF-BROKEN and -MENDED, and CAP-WHEEL-RUNNER (optional).
- Add STORY-CLENCH-THRONE to `docs/art_requests/batch24.csv`, and note that the Meatloaf row is now two IDs.
- **Don't import anything**; the images will be made tomorrow.
- Make sure each slot's import path is ready: the ghost tint on Agnes switches off when NPC-AGNES-GHOST and AGNES-SPRITE-GHOST are present.

## Part F — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the audits, the draft smoke (several runs, with the new dialogue check), the walk smokes, `gamepad_smoke` and the probes;
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0, both builds** (normal first, then `-slim`), each with the exported smoke, the three `play_exported.sh` checks and a test bug report. Godot must be closed; if the owner's is open, skip and say so.
3. **`docs/overnight_report.md`,** at the top, under "Dec 17":
   - each part done or not, with shots;
   - the stuck-dialogue cause and fix;
   - the Alarm Clock sim;
   - every changed line;
   - the changes for the sheet;
   - what's left;
   - the zips;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push. No public upload.

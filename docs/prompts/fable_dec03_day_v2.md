# Dec 3 day: the Nov 29 night decisions, tokens defined, "any amount" costs with a picker, the audit extended to equipment and encounters, release readiness

Repo: C:\Dev\Deckbuilder-rpg. This is a daytime run of a few hours. The owner plays later today, so **finish with a fresh export.** If his Godot is open, run only what fits, and skip the export if it's still open at the end. Work without stopping to ask. Log questions under "Dec 3" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Nov 29 night");
- `docs/design/card_audit.md`.

Run `git status` and tag `pre-dec03`.

House rules are as in `docs/prompts/opus_nov26_day.md`:
- STOP_OVERNIGHT;
- one Godot at a time, `--min-free=1200`, and never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push after each part, no public upload;
- the owner constraints;
- a test for every change.

**Saves:** SaveGuard; hash the owner's save folder before and after every run.

Shots go in `docs/overnight_shots/dec03/`.

## Part A — The owner's answers to "Nov 29 night"
1. **Traps can spring on either player's turn whenever their condition is met.** Keep the behaviour. The glossary and any trap text that says "on your opponent's turn" say "when its condition is met" instead (unless a trap is meant to be opponent's-turn only; list any such trap).
2. **Emergency Rations and Back From the Heap** keep saving the player from a lethal hit (that's part of the point).
3. **What a token is.** The owner's rule: **everything on the table that isn't a resource or a card is a token.** That includes unit tokens and **Contracts**, plus any other such marker (for example Clause tokens, Garbage-like counters that aren't resources: check each).
   - Make the engine, the glossary and the card text agree. Every "token" check (costs, "destroy a token", "use a token", "count your tokens", and so on) accepts every kind of token and never a resource or a card.
   - **Waste Manager's "use a token"** is then paid with tokens only, never resources.
   - Audit every card that mentions tokens with the harness, before and after. List every card whose behaviour changes because Contracts and other markers now count as tokens.
   - **If this causes a problem** (a combo that breaks, an infinite loop, a card that becomes much stronger or useless, or something that can't be made consistent), don't force it: keep the old behaviour for that case, explain it, and log it as a decision.
4. **The `necro_control` enemy deck:** swap its two Processing Delays for Pink Slip. **Also make the AI able to play Processing cards and Resting In Peace Clause** where it reasonably can; if that's not quick, at least keep them out of AI decks.
5. **The Forgotten Cave's first three picks** stay as they are.
6. **The Buffet's silver and white props** (the cloche, the cake stands, the pots, the flour sacks) are exempt from the zone's green tree tint, like the cutlery. **The Heap of Rubbish** text becomes "Pay 1 to throw it away." (matching what it does).

Tests for each. Shots before and after for item 6.

## Part A2 — "Any amount" costs: accurate text and a real choice
Cards that say "use any amount of" a resource (for example Iron, Garbage or Ingredients), or something similar, today spend **all** available resources of that type automatically. The owner wants both kinds to exist and every card to say exactly what it does.

1. **Find every such card:** "any amount", "any number", "X", "as many as", "spend ... resources", and so on. Also check items, equipment and encounter effects with the same wording. List them with their current text and behaviour.
2. **Two behaviours, each with matching text:**
   - **The player chooses how many:** the text says so, for example "Use any number of Iron. Deal that much damage." When played, **an in-game picker** lets the player choose 0 (or 1, if the card needs at least one) up to the maximum available. It's a clear, small pop-up in the game's UI style with − and + buttons, a slider or number, the effect preview updating ("Deal 3 damage"), Confirm and Cancel, and mouse, keyboard and controller support. Escape cancels the whole play and refunds everything, like target cancel.
   - **It uses all automatically:** the text says so, for example "Use all your Iron. Deal that much damage."
3. **Which behaviour each card gets:**
   - cards whose text says "any amount" or "any number" (or implies a choice) get the **picker** by default;
   - change a card to "use all" only where a choice makes no sense (the effect is only ever better with more and has no drawback). Even then, prefer the picker if holding resources back for later turns could matter.
   - List each card's result.
4. **The AI chooses an amount sensibly:** usually all, but keep resources back when it has something better to spend them on that turn. Auto-play and the sim player use the same logic.
5. **The display:** the card text, the glossary, hover and preview text, and the battle log say the chosen amount.
6. **Tests:**
   - the picker's range (0 or 1 to max, with 0, 1 and many available);
   - Cancel refunds;
   - the effect scales with the chosen amount;
   - "use all" cards spend all;
   - the AI's choice;
   - a controller path.

   Add these cards to the card audit harness with both behaviours checked.
7. **Shots** of the picker on two or three cards, at 1280x720 and 1920x1080.
8. **Change no balance numbers.** If making a card "choose" or "all" clearly changes its power, log it as a decision.

## Part B — Extend the audit to equipment and encounter rules
The Nov 29 night card audit covered every card but not equipment (other than the Extra Pocket) or encounter rules.

1. **Every piece of equipment** in the game (main game and draft pool, all slots): equip it, play a short scripted fight, and check its effect against its text, for timing, numbers, once-per-turn and once-per-fight limits, stacking with other gear, and draft versus main-game behaviour. Use the existing harness (`tools/card_audit/`).
2. **Every encounter rule set** (the "Before the fight" rules: zone dungeon fights, postgame fights, the Shuffled Halls, the Puzzle Tables, curses, boons, Silver Reserve boons, event effects): check that each rule does what its panel says, that its icon stays on screen, and that it ends when the fight or run ends (run-only shreds restore the real deck).
3. **Same fixing rule as Nov 29 night:** fix the code when the text is clearly the intent, fix the text when the behaviour is clearly the design, and log anything unclear or balance-changing as a decision. Change no balance numbers.
4. Add the results to `docs/design/card_audit.md` (an equipment section and an encounter section) and the harness to the tests if it runs quickly.

## Part C — Release readiness (preparation only; the owner uploads to itch himself)
1. **`docs/release/RELEASE_CHECKLIST.md`:** everything to check before 1.0.0 goes public, marking what's already done (tests, story bots, soak, export checks) and what needs the owner (his playtest of the postgame and Table 5, the itch page, the upload).
2. **Release notes:** `builds/RELEASE_NOTES_v1.0.0.md` in player-friendly language (what the game is, the main features: the four Paths, zones, drafting and the Shuffle House, the postgame, the puzzles), plus known issues.
3. **Credits and licences:** make sure the game has an in-game credits screen naming Alex Glowatz as creator. List every third-party asset and tool and its licence (the Godot engine and its licence notice, the FluidR3 soundfont used for the music, fonts, any libraries) in `docs/release/THIRD_PARTY_LICENSES.md`, and ship the required notices inside the build. Flag anything whose licence is unclear.
4. **Old saves:** load saves made by earlier builds (keep or make a copy of saves from older tags, never the owner's own folder) and confirm they load and play on: no crash, no lost progress, the new rewards and rules applied sensibly.
5. **Settings and first-run:** check the options menu (volume sliders, window and fullscreen, resolution, keybinds or controller if present) saves and applies. Check a fresh install's first launch (no save folder) goes cleanly to the title. Fix small issues.
6. **Performance spot check:** frame time and memory in the busiest scenes (the Capital, Crosspath, a big battle, the Shuffle House) at 1920x1080, compared with the Oct 25 performance pass. Report any regression; fix only cheap, safe wins.

## Part D — Small polish
1. **The two D.N.A. signs** the sign walkway probe flags as floating: ground them, so the probe passes.
2. **Update the card wordings in the card CSV** if not already done, and list the three changed wordings (Requisition Form, Membership Cancellation, Recipe for Disaster) plus every wording changed today (the trap texts, the token cards, the "any amount" cards, Heap of Rubbish), so the owner's Google Sheet can be updated.

## Part E — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the card audit;
   - the draft smoke, the walk smokes and the probes;
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`, then the exported smoke and the three `play_exported.sh` checks. Godot must be closed.
3. **`docs/overnight_report.md`,** at the top, under "Dec 3":
   - each part done or not;
   - the token rule (every card affected, any problems);
   - the "any amount" cards (each one's behaviour and new text);
   - the equipment and encounter audit summary (worst bugs);
   - the release checklist status;
   - licence flags;
   - the old-save results;
   - performance;
   - what's left;
   - the zip;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push. No public upload.

If time runs short: A, then A2, then B (equipment first), then C1–C4, then the rest.

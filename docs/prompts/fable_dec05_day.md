# Dec 5: a trap tuning pass and two trap boots, Unstable Rift, hover fixes, the Gainlands wheels and Gary, Batch 23 completed

Repo: C:\Dev\Deckbuilder-rpg. The owner may be playtesting. If his Godot is open, run only what fits; skip the export if it's still open at the end. Work without stopping to ask. Log questions under "Dec 5" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Dec 4");
- `docs/design/card_audit.md`;
- the owner's screenshots in `docs/overnight_shots/dec05/ref_*.png`:
  - `ref_loading_hamsters_legs.png`: a loading screen whose background hamsters have too many legs;
  - `ref_draft_hover_stuck.png`: draft pick cards stuck enlarged after hover;
  - `ref_draft_deck_edge_cutoff.png`: the draft deck screen, with edge cards cut off when enlarged.

Run `git status` and tag `pre-dec05`.

House rules are as in `docs/prompts/opus_nov26_day.md`:
- STOP_OVERNIGHT;
- one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push after each part, no public upload;
- the owner constraints;
- a test for every change; the card, gear and encounter audits stay green (update expectations where the owner changed a rule).

**Saves:** SaveGuard; hash the owner's save folder before and after every run.

Shots go in `docs/overnight_shots/dec05/`, new lines in `docs/dialogue/dec05_lines.csv` with `_ids.txt`, and new art rows in `docs/art/batch23.csv`.

## The owner's answers to "Dec 4" (apply all)
1. **Dr. Ambrose without Elowen stays very hard.** It's meant to be the ultimate challenge. No change.
2. **The Break Room's fixed card effects** (the costliest card copied, the cheapest left behind): keep.
3. **Elder Maren** still sends a new player to their own Path's zone first: keep (it's story guidance, not a reward).
4. **Crosspath's signposts built from boards:** keep.
5. **The Stopwatch's extra resource** is spent on the first Infrastructure even if it makes nothing: keep.

## Part A — Traps: a tuning pass and two new trap boots
**The owner's view:** traps are too weak. They can be played around, so they should hit harder than a spell of the same cost. **A 4-cost trap should essentially kill a unit when it springs.** For example, Trash Can Lid Slam costs 4 and deals only 3 damage today.

1. **Audit every trap** (all Paths, Pathless, draft cards, tokens that are traps) with the card audit data and sim pick and win data.
2. **Tune them up,** following the owner's rule of thumb. Compare each with spells and units of the same cost: a trap should do noticeably more than a spell of its cost (more damage, a bigger debuff, a second effect, or a lower cost). Rough scale for damage traps: 1–2 cost about 3–4 damage, 3 cost about 4–5, 4+ cost about 6 or "destroy", adjusted for any rider. Don't make any trap a must-play in every deck. Use your judgement per card.
3. **Check the trap rules too:** the trap limit (3 set), how visible a set trap is, and whether the AI sets and plays around traps sensibly. Small AI improvements are fine.
4. **Sim (batched):** before and after for the trap cards, trap-heavy decks against standard decks, and draft trap picks. Report win rates. A trap deck should be a real option without warping the game.
5. **List every trap changed** (old and new cost and text) in `docs/design/trap_tuning_dec05.md`. Update the card CSV and the card audit expectations, and add a section listing exactly the Google Sheet cells to update.
6. **Two new trap boots** (Boots is the thinnest slot):
   - design two trap-themed boots, for example "the first trap you set each duel costs 1 less" or "when one of your traps springs, draw a card" or "you can set one extra trap". Modest to medium power, battle-only;
   - **one is sold by the zone vendor whose zone uses the most traps** (check which), at a fitting price;
   - **the other is a reward** for a fitting quest, minigame or challenge that doesn't already give equipment (pick one, wire it in, and update its reward text);
   - both join the draft equipment pool if they fit its rules;
   - stand-in icons now, plus Batch 23 art rows (`ICON-EQ-<NAME>` in the style of the other equipment icons, references copied to `G:\My Drive\Card Game Art\Batch 23 Refs`);
   - gear audit expectations and tests.

## Part B — Cards
1. **Unstable Rift** deals **4 damage** instead of 2 (it should open up decks that play few units, so the opponent's own units get hit). Update the text, tests and audit.
2. **Gym Rat:** "use a Garbage" becomes **"eat a Garbage"**, matching the game's term. Check the behaviour matches "eat", and check every other card for "use a Garbage" where "eat" is meant (list them). Add the Google Sheet cells to the list.

## Part C — Hover and zoom bugs
1. **Cards stay enlarged after hover** in the draft pick screen (`ref_draft_hover_stuck.png`), and the refuse pile does the same in battles. Find the cause: probably hover-exit lost when a card moves or the mouse leaves fast, a tween that doesn't reset, or z-order and scale left set. Fix it at the source in the shared hover and zoom code, so every screen that zooms cards is covered: the draft picks, the draft deck, the deck builder, rewards, the refuse pile view, hand and board. Add tests (fast enter and exit, the card moving under the mouse, clicking while zoomed) and a probe that no card stays scaled after the mouse leaves.
2. **The draft deck screen** (`ref_draft_deck_edge_cutoff.png`): cards on the outer edges are cut off by the screen edge or the deck panel when enlarged. Find why (zoom anchored at the centre, clipping by the scroll container) and fix it. Clamp the zoomed card inside the visible area, or show the zoom in a fixed preview spot. Check every card grid with hover zoom at 1280x720 and 1920x1080.

## Part D — The world
1. **The Gainlands' giant hamster wheels:** replace the ball-like things running in them with the **area's own enemy sprites:** the hamster and the jacked mountain goat. Animate them running if they have walk frames, scaled to fit the wheels.
2. **Gary,** once his Gainlands quest is done: his sprite still turns to follow the player. **Gary is stuck on a bench: his sprite stays static at all times** (no turning, before or after the quest). Check other seated or stuck NPCs for the same problem.

## Part E — Art requests (complete Batch 23)
1. **The loading screen with the hamsters in the background** (find its ID): add a Batch 23 row to **redo the image.** Keep the same composition, characters and style, with the hamsters drawn correctly (four legs each, anatomically normal), and copy the current image as a reference.
2. **The two trap boots' icons** (Part A6).
3. **Check `docs/art/batch23.csv` is complete:** the 16 sleeves, the 3 tokens, the loading screen and the 2 boot icons. Every row needs a full description, size, layout, references (all present as small JPGs in `G:\My Drive\Card Game Art\Batch 23 Refs`) and where it goes.

## Part F — Small leftovers
1. **The three older smokes** (`e2e_demo`, `town_interact_smoke`, `gamepad_smoke`) still click the item shop's old yes/no "Buy". Update them to the "how many?" picker and run them.

## Part G — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the card, gear and encounter audits;
   - the draft smoke, the walk smokes and the probes (including the new hover probe);
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`, then the exported smoke and the three `play_exported.sh` checks. Godot must be closed. If the owner's is open, skip the export and say so.
3. **`docs/overnight_report.md`,** at the top, under "Dec 5":
   - each part done or not, with shots;
   - the trap table and sims;
   - the two boots and where they're found;
   - the hover root cause;
   - the Google Sheet cells to update;
   - the Batch 23 list;
   - what's left;
   - the zip;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push. No public upload.

If time runs short: C (the hover bugs), then A, B, D, E, F.

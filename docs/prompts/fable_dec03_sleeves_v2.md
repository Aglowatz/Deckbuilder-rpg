# Dec 3 evening: the owner's Dec 3 answers, and card sleeves you choose for each deck

Repo: C:\Dev\Deckbuilder-rpg. Work without stopping to ask. Log questions under "Dec 3 sleeves" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Dec 3").

Run `git status` and tag `pre-dec03-sleeves`.

House rules are as in `docs/prompts/opus_nov26_day.md`:
- STOP_OVERNIGHT;
- one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- commit and push after each part, no public upload;
- the owner constraints;
- a test for every change.

**Saves:** SaveGuard; hash the owner's save folder before and after every run.

Shots go in `docs/overnight_shots/dec03s/`.


## Part 0 — The owner's answers to "Dec 3" (apply all)
1. **Littering Citation:** keep it as it is now.
2. **Something Out of Nothing:** keep both (Contracts are copied; only unit tokens become copies; resources aren't doubled).
3. **New equipment effects:**
   - **The Dealer's Visor:** "You can see the top card of your deck." Show it face up on top of your draw pile (or as a small reveal by the pile) during battles, updating whenever the top card changes. It replaces the HP text.
   - **The Fair-Play Badge:** "Draw an extra card on your third turn." It replaces the HP.

   Update the text, the glossary or tooltips, the gear audit expectations (`tools/card_audit/gear.json`) and tests. Check they work in drafts and the main game, and that the AI's use or handling of them is sensible.
4. **The Pantry Apron** keeps starting with 3 Ingredients.
5. **The "Start every duel with N extra HP" pieces** (all five; it did nothing inside dungeons): change them so they **increase the player's max HP**, and where it suits the piece, also **restore HP at the start of a duel**, so they work everywhere, dungeons included.
   - Pick per piece, keeping each about as strong as its text intended. For example, "+N extra HP for a duel" becomes "Max HP +N", or "Max HP +N, and restore N HP at the start of each duel" where the piece is about recovery.
   - Respect the zone rules (for example "no healing after battles" zones: a start-of-duel restore is the piece's own effect, so say whether it applies there and keep it consistent).
   - List each piece's old and new text in the report. Update the text, the audit expectations and tests, including a dungeon run showing it works.
6. **The draw-call budgets:** raise the three budgets in `docs/perf/budgets.json` to today's numbers.

## Part A — The sleeve system
1. **What a sleeve is:** the card back the player's cards show wherever the back of one of the player's cards is seen:
   - the draw pile and the discard pile when face down;
   - cards being drawn or shuffled;
   - the opponent's view of the player's hand, if shown;
   - deck boxes and deck tiles in the deck builder;
   - anywhere else the player's card backs appear.

   The opponent's cards keep their own backs.
2. **Choosing one:** in the **deck builder**, each saved deck has a **Sleeve** choice:
   - a button showing the current sleeve that opens a picker: a grid of sleeves, locked ones greyed out with how to unlock them, and hover for name and source;
   - the choice is stored per deck in the save;
   - the draft deck builder gets the same choice for the draft deck, defaulting to the player's last pick;
   - mouse, keyboard and controller.
3. **The sleeves:**
   - **every card back already in the game,** available from the start: the Beefcake, Gourmand, Refusemancer and Necrocrat backs, the Pathless/General back, Dex's back, and any other painted back found;
   - **one for each of the four zone leaders** (Flex for Beefcake, the Gourmand leader, Agnes, Compostella; use their real in-game names and check which leader belongs to which zone). Each **unlocks when that leader's zone is freed** (when the leader is freed);
   - **the arena** (the Grand Clashatorium): unlocks when the arena is cleared (its last challenge or quest step; define "cleared" and say so);
   - **the Shuffle House:** unlocks when the Shuffled Halls are cleared (beating Octavia; the side quest);
   - **the default** for existing and new decks is the deck's main Path back (or whatever the game shows today), so nothing changes until the player picks.
4. **Unlocks:** show a short "New card sleeve unlocked: …" notice, like other unlocks, and list it in the unlock or collection screen if there is one. **Old saves** that already meet a condition unlock it on load. Tests for each unlock and for old saves.
5. **Temporary art for the new sleeves:** build each from existing art until the painted ones arrive. For example, a tasteful card-back frame in the right colours with the leader's portrait, or the Clashatorium's or Shuffle House's emblem, in a medallion. It must read clearly as a card back at small size.
6. **Art requests:** add rows to `docs/art/batch23.csv` for the six new painted sleeves:
   - `UI-SLEEVE-FLEX`, `UI-SLEEVE-<GOURMAND-LEADER>`, `UI-SLEEVE-AGNES`, `UI-SLEEVE-COMPOSTELLA`, `UI-SLEEVE-CLASHATORIUM` and `UI-SLEEVE-SHUFFLEHOUSE`;
   - each with a full painted description (the same size and layout as the existing UI-CARDBACK-* backs, symmetrical, a central emblem or portrait medallion, the right colours, no text);
   - the references to use (the existing card back for layout and size, the leader's portrait or the location's art), copied as small JPGs (under 1 MB each) into `G:\My Drive\Card Game Art\Batch 23 Refs`;
   - where in the game it goes.
7. **Tests:**
   - per-deck storage;
   - each deck's sleeve shows in battle;
   - locked sleeves can't be chosen;
   - each unlock condition;
   - old saves;
   - a draft deck's sleeve.

   Shots: the picker, two decks with different sleeves in battle, a locked sleeve, the unlock notice.

## Part B — One small fix
- **Escape closes "Choose a campaign"** on the title screen, the same as its Back button. Add a test.

## Part C — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the card audit;
   - the draft smoke, the walk smokes and the probes;
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`, then the exported smoke and the three `play_exported.sh` checks. Godot must be closed. If the owner's Godot is open, skip the export and say so.
3. **`docs/overnight_report.md`,** at the top, under "Dec 3 sleeves":
   - Part 0 (each answer applied, with the five HP pieces' old and new text);
   - what was built, with shots;
   - the list of sleeves and how each unlocks;
   - the Batch 23 rows;
   - what's left;
   - the zip;
   - decisions needed (at most 4, each with a recommendation).
4. Commit and push. No public upload.

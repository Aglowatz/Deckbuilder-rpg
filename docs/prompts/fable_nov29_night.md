# Nov 29 night: import Batch 22, card rewards by zone, the owner's decisions, and a full card and mechanics bug playtest

Repo: C:\Dev\Deckbuilder-rpg (Godot 4.7.2, "The Wayward Path"). The owner is asleep. Work without stopping to ask. Log questions under "Nov 29 night" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Nov 29");
- `docs/art/batch22.csv`.

Run `git status` and tag `pre-nov29-night`.

House rules are as in `docs/prompts/opus_nov26_day.md`:
- STOP_OVERNIGHT;
- one Godot at a time, `--min-free=1200`, and **never edit code while a Godot or sim is running**;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push after each part, no public upload;
- the owner constraints;
- a test for every change.

**Saves:** the SaveGuard rules stand. Check the owner's real save folder before and after every bot or script run.

Shots go in `docs/overnight_shots/nov29n/`, and new lines in `docs/dialogue/nov29n_lines.csv` with `_ids.txt`.

## Part A — Import Batch 22 (all approved)
- **The source:** 14 PNGs in `G:\My Drive\Card Game Art\Pending Review\Batch 22`, named by ID. `docs/art/batch22.csv` says where each goes; the sheet tab is "Batch 22 Nov 29". NPC-OCTAVIA-FULL wasn't made: leave it Optional.
- **Copy and convert** them the way earlier batches were. Check that the cutouts (the mirror, the cutlery) have real transparency, and clean any fringe.
- **Where each one goes:**
  - **cards:** B-39 Cool-Down Stretch, N-39 Soul Collector, R-38 Compost Tea, G-36 Bone Broth Cook and C-41 Field Bandages replace their temporary art (cards, thumbnails, every face);
  - **CAP-PROP-CRACKED-MIRROR** replaces the 3D stand-in mirror at the top of Grave Row: the same spot, about 4 m tall, on its plinth, with a soft glow from the cracks;
  - **tokens:** TOK-TEASPROUT, TOK-PAINTEDPONY, TOK-PITBOSS, TOK-CROW and TOK-MUTANTBEE replace their stand-ins;
  - **UI-DRAFT-BG-CLEAN** replaces the script-cleaned draft table (the cards keep drawing their own places);
  - **BUFF-SKY-CANDY** becomes the Endless Buffet's sky. Check the seam where it wraps, then set the panorama mix so it reads bright, keeping the Buffet's 30% oppressed look before it's freed;
  - **BUFF-PROP-CUTLERY** (silver) replaces the bronze cutlery, keeping its twinkles.
- **Copy each approved file** to its approved folder in the CSV and mark Batch 22 imported.
- **Shots before and after** of each, and a contact sheet of the cards and tokens.

## Part B — The owner's decisions
1. **Echo of the Rotheart:** keep it as it is for now.
2. **Draft of the Day:** the big daily prize (150% gold and XP plus the extra Gilded Pack) **is paid only on a winning run** (three wins). A losing run keeps whatever it earned during the run, doesn't claim the day, and the player can try again that day until they win. The once-a-day guard against clock changes stays. Update the menu text and the tests.
3. **Build size:** 790 MB is fine for now. No change.
4. **Card rewards by where you are** (the owner wants players to collect cards for other decks and explore other Paths):
   - **in drafts,** every card offer (picks after fights, dungeon draft rewards, "take one of three") comes **only from the Paths in the player's current draft deck** (plus Pathless);
   - **in every other encounter,** the card choice after a fight comes from **the enemy being fought:** mostly that enemy's Paths, the zone's Path in a zone (in the Beefcake zone, mostly Beefcake cards), with some Pathless. For mixed-Path enemies, the Capital and the postgame, use the enemy deck's Paths;
   - **Sable's bonus cards and any other offer** that leaned toward the starting Path follow the same rule (the enemy's or zone's Paths, or the draft deck in drafts);
   - **the starting Path only decides the starting deck.** Remove any other place it still steers what the player gets, and list them;
   - write down the exact weights you use (for example 70% the enemy's Paths, 20% Pathless, 10% any), with tests in a zone, the Capital, the postgame and a draft.
5. **The level track:** Path Packs stay General Packs, and **every pack reward above level 17 is a Gilded General Pack.** Update the level track display and add a test.
6. **High Rollers' three-win prize rises to 600 gold and 300 XP.** Update the menu and the economy note. (The owner wants to be generous so players have fun and try every card; rebalance later if needed.)

## Part C — The card and mechanics bug playtest (the big part)
**Goal:** every card and mechanic does exactly what its text says, for the player and the AI, with no crashes or exploits.

1. **Build a card test harness** (`tools/card_audit/`) that, for each card, sets up a small board and state where the card can be played, plays it (and for the AI, has the AI play it), and checks the result against the card's text. The checks cover:
   - cost paid (energy and pips, any extra costs) and the correct targets offered (only legal ones);
   - the effect's numbers (damage, buffs, draws, tokens, Nourish or healing) and its duration ("this turn" ends, "for the rest of the fight" lasts);
   - triggers firing (enters, dies, start or end of turn, attack, Exhaust and so on), and firing the right number of times;
   - keywords behaving as the glossary says (Hustle, Overtime, Bulldoze, Flying, Defender and the rest);
   - nothing broken afterwards: no stuck targeting, no negative resources, no softlock, no script errors.

   Write the expected result from the card text in data (one entry per card), so mismatches are visible. Do every card in the game, tokens and draft-only cards included.
2. **The interaction pass:** test risky combinations, for example:
   - "free" and cost changes (the Raccoon, Agnes, Extra Pocket items);
   - copy and repeat effects with triggers;
   - board wipes against "when dies";
   - sacrifice and recursion;
   - Garbage and other resources at 0;
   - full hands, empty decks and full boards;
   - Exhaust tools, attach and detach;
   - effects on the opponent's turn.

   Look for loops and infinite combos (like the old Raccoon bug) using a step cap.
3. **The text pass:** every card's text matches the glossary wording, the keyword colours and the display rules. Flag text that's ambiguous or unclear.
4. **Fixing:**
   - **when the behaviour is wrong and the text is clearly the intent,** fix the code, with a test;
   - **when the text is wrong but the behaviour is clearly the design** (or the text is unclear), fix the wording;
   - **when it's unclear which is intended, or the fix would change balance,** don't guess: log it as a decision with your recommendation.

   Change no balance numbers.
5. **Write `docs/design/card_audit.md`:**
   - every card's result (pass, fixed in code, fixed in text, or a decision);
   - the interactions tested;
   - loops found;
   - anything left.

   Keep the harness so it can be rerun before release, and add it to the test suite if it runs in reasonable time.

## Part D — Small items left from Nov 29
1. **Measure each other zone's walking height** against its drawn ground, the way the Buffet's was fixed (feet within a few cm while walking). Fix any big gaps and add the check to each walk smoke.
2. **Take a shot of "Today's prize claimed"** on the Draft of the Day.
3. **The soak bot's false alarm:** browsing the Shuffle House's mode tiles for many steps shouldn't count as stuck when every click is answered.

## Part E — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the draft smoke, the walk smokes and the probes;
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`, then the exported smoke and the three `play_exported.sh` checks.
3. **`docs/overnight_report.md`,** at the top, under "Nov 29 night":
   - each part done or not, with shots;
   - the reward weights;
   - the card audit summary (how many cards passed, were fixed in code or text, or need a decision; the worst bugs found);
   - what's left;
   - the zip;
   - decisions needed (at most 6, each with a recommendation; card audit decisions can be grouped in `card_audit.md` and summarised).
4. Commit and push. No public upload.

If time runs short, finish the part in hand, commit and write the report. Order of value: A, B, C, D. For C, do the most-played cards and every keyword first, then the rest.

# Dec 10: the owner's playtest list (deck minimum, Grandmaster Flex, the draft keep rule, gear loadouts, essence)

Repo: C:\Dev\Deckbuilder-rpg. The owner is playtesting today. If his Godot is open, run only what fits; skip the export if it's still open at the end. Work without stopping to ask. Log questions under "Dec 10" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Dec 9 night").

Run `git status` and tag `pre-dec10`. Last night's second full test run stopped at 41 of 57 shards for the owner's editor: finish it first and fix anything red.

House rules are as in `docs/prompts/fable_dec09_night.md`:
- headless Godot;
- STOP_OVERNIGHT, one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push in small steps, no public upload;
- the owner constraints;
- a test for every change;
- the audits stay green;
- SaveGuard.

New or changed lines go in `docs/dialogue/dec10_lines.csv` with `_ids.txt`. **List every card text or stat change** for the owner's Google Sheet. **Don't apply the "Dec 9 night" decisions;** they wait for the owner.

## Part A — Decks need at least 45 cards
- Today decks with fewer than 45 cards can be saved and used. **A deck can't be saved or set as the active deck until it has at least 45 cards** (counting Infrastructure, the game's existing minimum).
- The deck builder shows the count and the rule clearly ("45 cards needed: 38 / 45"), and the Save button explains why it's disabled.
- **Existing saves** that hold a deck under 45: keep the deck, but mark it "Needs 45 cards" so it can't be taken into a fight until fixed. If the player's active deck is under 45, keep the last valid deck active, or the starter deck if there's none, and tell the player once.
- **Drafts** keep their own rules (the draft minimum of 35). The tutorial deck is exempt if it's scripted smaller; say what you found.
- Tests.

## Part B — Grandmaster Flex
1. **His card becomes a 3/5** (find its current stats and cost; change only the stats unless his text also needs a matching tweak; say so). Update the card audit expectations and the sheet list.
2. **His descriptions** in some places call him wiry and thin, but his art shows him jacked. **Change every description to say he is worn out and tired, dressed in bulky robes.** That covers card flavour text, image descriptions, the Bestiary or NPC entries, dialogue, quest text, docs and art notes. Keep it in the game's voice. List every changed line.

## Part C — The D.N.A.: Trey Pickett
Trey stands on top of the Rip station. **Move him into the break room on the left,** clear of the station, visible and reachable. The NPC probe stays green; add the rift-station clearance to the probe if it isn't there.

## Part D — Drafts
1. **The Dungeon Draft's dungeon selection screen:** **show every dungeon slot.** Dungeons not unlocked yet appear **visibly locked** (darkened, a lock icon, and how to unlock them, like "Clear the Test Kitchen once") and can't be chosen. The Random option picks only from unlocked ones.
2. **The "keep a card" rule is too strict** (last night's B3): too many cards show "Not unlocked yet". **Only cards that are unlocked through quests or by defeating dungeons and bosses** (the reward-locked cards: zone bosses, mini-dungeon signature cards, Trey, the Wanderer, Bellows, the four-Path legendary and the like) are "Not unlocked yet" until the player earns the first copy.
   - **Cards available from packs or from alchemy (Auntie Alembic) that the player simply hasn't collected yet can be kept.** The owner wants players to grow their multi-Path collection this way.
   - Use the card availability data (general, reward-locked, enemy-only) to decide. Respect the Primm rule for three- and four-Path cards (sealed until Primm is defeated: show the existing sealed reason).
   - Update the keep screen, the tests and the shots.

## Part E — Quests
1. **"Lost in the Halls":** the "Defeat Primm" step ends with "(a card of all four paths stays sealed until then)". **Remove the parentheses and the text inside them.**
2. **Old Meatloaf** still shows a quest mark after his quest is done, with no quest to give or hand in. **Confirm the cause** (a marker left set after completion, a later quest whose conditions aren't met, or a repeatable flag) **and fix it** so the mark shows only when there's really something to do. Check every NPC with completed quests for the same problem (extend the quest audit or marker probe), and fix any others.

## Part F — Gear loadouts on the character screen
- **Under the character silhouette** where the gear is equipped, add a **Loadouts** box with **up to 5 saved sets.**
- Each set **stores all five equipment slots** (items too, if the item slots are on the same screen; say what you chose) and **has a name the player types** (a default like "Loadout 1", renameable).
- **Actions:** **Save current gear** to a slot (with an overwrite confirm), **Equip** a set in one click, **Rename**, **Clear**.
- If a saved piece is no longer owned or can't be equipped, equip the rest and say which is missing.
- Saved in the save file, with old saves starting empty. Mouse, keyboard and controller (it must pass the pad smoke). It fits the stained-glass style guide, at 1280x720, 1280x800 and 1920x1080.
- Tests and shots.

## Part G — Essence (Auntie Alembic)
- **Each Path can hold up to 35 essence** (was 18).
- **Brewing costs 5 essence of each Path used** (was 6).
- Update every place this shows: Alembic's screen, tooltips, the glossary or help, quest text that mentions the numbers, any essence-cap messages, the economy notes and the tests.
- Re-run the economy sim for essence (batched) and report how much faster multi-Path cards can be brewed.

## Part H — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the audits, the draft smoke, the walk smokes, `gamepad_smoke` and the probes;
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0, both builds** (stock and `-slim`), each with the exported smoke, the three `play_exported.sh` checks and a test bug report. Godot must be closed; if the owner's is open, skip and say so.
3. **`docs/overnight_report.md`,** at the top, under "Dec 10":
   - each part done or not, with shots;
   - Flex's old and new stats and every changed description;
   - the keep rule's new list (which cards are reward-locked);
   - the Meatloaf cause;
   - the loadouts;
   - the essence numbers;
   - card changes for the sheet;
   - what's left;
   - the zips;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push. No public upload.

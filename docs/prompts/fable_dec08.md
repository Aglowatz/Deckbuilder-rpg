# Dec 8: Caught Unprepared reworked, early-game and Crosspath fixes, tips, Bertram, the well chest and the vault, draft gear

Repo: C:\Dev\Deckbuilder-rpg. Work without stopping to ask. Log questions under "Dec 8" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Dec 6");
- `core/zone/zone_order_ease.gd`.

Run `git status` and tag `pre-dec08`.

House rules are as in `docs/prompts/fable_dec05_night.md`:
- headless Godot for every script;
- STOP_OVERNIGHT, one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push after each part, no public upload;
- the owner constraints;
- a test for every change;
- SaveGuard.

New or changed lines go in `docs/dialogue/dec08_lines.csv` with `_ids.txt`. The voice rules hold: Maren keeps her voice; main quests clear and warm; humour in side quests. Shots go in `docs/overnight_shots/dec08/`. **Don't apply the "Dec 6" decisions.** They wait for the owner.

## Part A — Caught Unprepared, reworked
**The owner's rule:** there's no "intended order" in the story, but **keep the current numbers** (the HP factors, the floor, the first-zone factor and the attack ease by zone), because they make a natural difficulty curve.

1. **Where it applies:** **only the zones' gatekeeper fights and main-dungeon fights.** **Roaming enemies and side dungeons always fight at full strength.**
2. **When it ends:** **every gatekeeper and main dungeon is Caught Unprepared until the player clears their first main zone dungeon** (frees their first zone). **After that, Primm is on alert, and no zone's gatekeeper or dungeon is Caught Unprepared any more.**
   - Use the existing formulas while it applies; it simply stops after the first zone is freed.
   - Old saves follow the same rule from their current state.
3. **Primm on alert:** when the first zone is freed, show a short notice with a line or two of story flavour, in a character voice that fits the moment: Maren, or a Primm or Plume broadcast in Plume's PR voice. For example, Primm has heard what happened and the other zones are now on guard. Add it to the dialogue CSV.
4. **The badge text** (name stays **"Caught Unprepared"**), on separate lines so it's clear what's reduced:
   > They weren't expecting you this soon.
   > Enemy HP: about NN% lower. Enemy units: -N attack.
   > Lasts until you free your first zone; then Primm is on alert.

   NN and N come from the formulas. Leave out a line that doesn't apply (for example, no attack line when it's 0).
5. **Update the code comments** that describe a designed order, so they describe the rule as it is now.
6. **Check the effect:** re-run the first-hour bot for each Path (`docs/design/first_hour_dec05n.md`) and the zone sims for the second, third and fourth zones (batched). Those zones are now at full strength for later visits, so report the win rates before and after, and flag any zone that becomes a wall. Change no numbers; the owner decides.
7. Tests: the badge appears only in gatekeeper and main-dungeon fights and only until the first zone is freed; roamers and side dungeons are never eased; the text matches.

## Part B — Text and dialogue fixes
1. **The Garbage description** says the Raccoon makes eating it free. **Remove the Raccoon part** everywhere it appears: the glossary or keyword text, tooltips, the opening tutorial and intros, hints, and the Collection Book.
2. **Maren's first meeting:** she calls the hero a "half-drowned stray", but nothing involves water before that. **Remove "half-drowned"** and keep the line natural in her voice (for example "this stray"). Check her other early lines for the same.
3. **Bertram:** **remove his dialogue line and the notification about all five equipment slots being unlocked ("You may now use equipment").**
4. **Losing a fight in Crosspath:** the notice says you "come to in the forest clearing", but the player restarts in Crosspath's town square. **Make the respawn notice name the place the player actually wakes up** in every zone and town (check each), so it's never wrong.
5. **Brother Bramble's first meeting:** he tells the player to close the door, but they're outside. **Rewrite the line to fit an outdoor meeting** (his voice, the same meaning and humour).

## Part C — UI
1. **The quest arrow shows during dialogue.** Hide the quest location arrow (and any other world-space guide markers) **while a conversation or cutscene is open**, and bring it back after. Check every dialogue type (NPC talk, quest hand-in, story scenes, shop greetings).
2. **Clickable tips:** when a tip appears that the player can click, **show it first in the centre of the screen** (large enough to read, for about 2–3 seconds, or until the player moves or clicks). Then **animate it smoothly down to its usual spot at the bottom**, where it stays clickable. Don't show it in the centre during battles or dialogue (queue it until they end). Add a Settings option or reuse "hints" to turn this off. Tests and shots.

## Part D — Crosspath's early game: the well chest, the vault and Bertram
1. **The door under the well and its chest key:**
   - Maren currently tells the player exactly where the chest key is. Instead, **she doesn't know where it is and asks the player to find it**, in her voice, as part of the quest;
   - **move the chest to the other side of Crosspath's map** (somewhere reachable and fair to find, off the main path but not hidden behind anything confusing);
   - **don't highlight it** as part of the quest: no quest marker or arrow on the chest. The quest step reads like "Find the key to the door under the well";
   - **when the player hands the key to Maren, she gives the Forgotten Vault quest** (a new quest step, or a new quest, pointing to the Forgotten Vault, with a fitting line). Check the vault's existing quest chain doesn't duplicate this.
2. **The lever in Crosspath:** using it says **"The hidden vault unlocks."** (or a short line that says the same clearly). The hidden vault **rewards a random Epic card from the player's starting Path.** This is the one exception to the starting-Path rule, because it's a tutorial-stage reward the owner asked for. Make sure it's given once, shown on a reward pop-up, and saved. Old saves that already opened the vault aren't paid again.
3. **Bertram's stock:** at the start, **only 2 or 3 pieces of equipment per slot** are for sale. The rest unlock as the game goes on (for example per zone freed, or by level). Choose a clear, even schedule, show locked items as "Coming soon"-style entries with the unlock condition (like the card shop's level warnings), and list the schedule in the report. Keep the early pieces sensible for a new player.

## Part E — World and draft
1. **Trey Pickett in the Verdant Dump** stands too close to the Rip station. Move him a comfortable distance away, still near the starting area and visible. The NPC probe stays green.
2. **The equipment that draws a card whenever you take damage** (find its exact name) is too strong for normal drafts. **Offer it only at the High Rollers table** (the player's picks and the opponents'), like the Hover Boots. Add a test.

## Part F — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the audits, the draft smoke, the walk smokes, `gamepad_smoke` and the probes;
   - the four story bots, one after another (the quest changes in Part D must pass them);
   - the first-hour bots for each Path;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`, then the exported smoke, the three `play_exported.sh` checks and a test bug report.
3. **`docs/overnight_report.md`,** at the top, under "Dec 8":
   - each part done or not, with shots;
   - the new Caught Unprepared rule and its win rates before and after;
   - the Primm-on-alert line;
   - the well-chest quest flow and the chest's new spot;
   - the hidden vault reward;
   - Bertram's unlock schedule;
   - every changed line;
   - what's left;
   - the zip;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push. No public upload.

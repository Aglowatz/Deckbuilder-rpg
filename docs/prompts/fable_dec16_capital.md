# Dec 16: the Capital's fixes, the castle entrance, Primm's fight and ending, Pathordia naming

Repo: C:\Dev\Deckbuilder-rpg. Work without stopping to ask. Log questions under "Dec 16" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` (the latest section, and "Dec 13" if present);
- `docs/prompts/fable_dec13_warden.md`. If its parts aren't all done (check the report and `git log`), finish them first as Part 0;
- the Capital zone scripts (`core/zone/capital_zone.gd`, the Capital scenes), Kestrel's quest, the Crease, Primm's fight and ending, Elowen's castle-entrance scene.

Run `git status` and tag `pre-dec16`. Report uncommitted changes and don't touch them (the owner edits in Godot; if a file looks accidentally changed, as with the stray "5" on Dec 13, say so).

House rules are as in `docs/prompts/fable_dec09_night.md`:
- headless Godot;
- STOP_OVERNIGHT, one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push in small steps, no public upload;
- the owner constraints;
- a test for every change;
- the audits stay green;
- SaveGuard.

New or changed lines go in `docs/dialogue/dec16_lines.csv` with `_ids.txt`. List every card, item or rule-text change for the owner's Google Sheet.

## Part A — The Capital map and its people
1. **The camera flips at the southern edge.** Near where you meet Kestrel, the camera turns and shows the view from underground. The owner thinks the ground slanting uphill off the south edge of the map causes it. **Flatten the southern edge**: no raised or sloping ground there. Then check that the camera never clips under the ground anywhere along the Capital's edges, by walking the bot along all four edges and taking shots at the trouble spot.
2. **The Old Service Tunnel mini dungeon is open from the very start.**
   - It isn't highlighted (no marker, no glow, no quest arrow) until Kestrel tells the player about it.
   - Kestrel tells the player about it once they've beaten her three roamers: she gives them word of an old service tunnel used to sneak around. Write that line in her voice.
   - From then on, highlight it. It's always enterable either way. Saves already past that point get the highlight.
3. **"Crawl out through the tunnel to the Outskirts"** from the Crease puts the player **next to the Old Service Tunnel's entrance**, facing away from it, on open ground.
4. **The compost heaps in the Capital:** rewrite their description as a plain compost heap. Drop the part that says it's alive.
5. **The wheels with no one in them:** the wheel crews are talked to, but there's nobody to see.
   - Make the wheels bigger.
   - Put people running in them, animated (looping run frames or a bob, with the wheel turning), using existing citizen or worker sprites.
   - Keep their talk spots working and the paths around them clear.
   - If no fitting sprite exists, use the best placeholder and add a row to `docs/art_requests/batch24.csv` (make it if needed: ID, Description, Prompt-ready text, Size, Style ref).
6. **Rollo Spokes** says his crew has pedalled **16 hours a day for 10 years.** Update every line that gives other numbers.
7. **The pop-up "perfectly ordinary citizens":** inside the walls, walking through some spots makes several "perfectly ordinary citizen" models pop up around you with fanfare. **Remove that** (the triggers, the spawns and the fanfare). Any quest or count that relied on it must still work; say what changed.

## Part B — Items, rules and fights
1. **Bag of Rubbish** gives **2 Garbage** (whatever it gives now). Update its text, tests and the sheet list.
2. **The Rift Wretch's "Rift-Empowered" rule:**
   - **its HP bonus goes from 3 to 5;**
   - the description becomes: **"This foe stood beside an open rift: its units get +1/+1 and it has 5 more HP."** Drop the sentence about sealing the rift.
   - Rift sealing itself still works as before (only the text changes). Check every Rift-Empowered foe and the Before the Fight card.
3. **The Pantry Mimic is too hard.** It now copies **only the first unit the player plays each game** (not every unit). Update its rule text to match. Run a batched sim before and after, and report the win rates.
4. **Primm's fight buffs the player's units too much.**
   - The owner, with Compostella and Stolen Seasoning, saw **"+4/+1"** on his units. He expected **+2/+1**. In phase 2 his units also gained a buff **every turn**.
   - **Find every source** of buffs on the player's units in that fight: zone rewards, Compostella, Stolen Seasoning, Caught Unprepared or High Alert leaking into the player's side, phase 2 rules, gear and allies.
   - Reproduce it and write down the numbers.
   - **Fix it:** each source applies once. Nothing stacks twice, and no "enemy only" rule touches the player's side.
   - If the per-turn buff in phase 2 is meant to be the player's, it's a bug unless a rule clearly says so; if it's a bug, remove it. If it's intended, report it and how the badge explains it.
   - Make the badge or tooltip show the breakdown (for example "Compostella +1/+0, Stolen Seasoning +1/+1").
   - Sim Primm before and after; report the win rates.

## Part C — Story and dialogue
1. **Entering Primm's castle (Elowen's scene):**
   - Elowen no longer talks to Tessar (with enemies all around, that would give her away). She only **looks at Tessar and shakes her head**: a short beat, using a head-shake animation or a two-frame swap, or failing that a stage line such as "*Elowen catches your eye and gives the smallest shake of her head.*".
   - Then the narration (adapt as needed): **"You duck behind a statue and watch them bring her through a side door. Nobody at the gate has looked your way yet. Now is your chance to sneak into the castle while the guards are distracted."**
   - Update Tessar's lines in the scene to match; he doesn't answer her aloud.
2. **Primm and hats:** remove **every** mention of hats from Primm's lines, including the jokes, the asides, the after-fight lines and any quest or tooltip text quoting him. Grep "hat" across his dialogue.
3. **After you beat Primm**, change "Tell the Wrinkles..." to **"Tell the Citizens..."** (keep the rest of the line).
4. **After the Primm win**, several messages repeat. **Remove the scene before the "File Complete" scene**, which repeats what File Complete says. Check that nothing important said only in it is lost; if a line is, move it into File Complete and say so.
5. **Names across the whole game:**
   - **Pathordia** is the country.
   - **Pathwork** is the use of the Paths.
   - **Path-ology** is the study of Pathwork.

   Update all dialogue, quest text, tooltips, the codex, item and card text, and docs to match. Most "Pathwork" mentions that mean the land or kingdom become "Pathordia". List every changed line in the CSV and flag any you weren't sure about. Add a check (an audit or a test) that flags "kingdom of Pathwork" or similar wrong uses.
6. **The city gathering quest** tells the player to **talk to Old Hob at the end of Grave Row** (the objective text and the marker).

## Part D — The final scene's art, and Agnes Overdue as a ghost
1. **Agnes Overdue is a ghost, consistently**: in her dialogue, in how others talk about her, and in her portrait and sprite treatment. Do it with a ghost shader or tint (translucent, pale glow, like the parents' ghosts in the final scene) on her existing art wherever she appears, and say where. Check her lines and others' for anything that treats her as living, and fix those.
2. **The final scene with Tessar's parents' ghosts needs new art**, with Agnes drawn as a ghost too.
   - Add rows to `docs/art_requests/batch24.csv` with ChatGPT-ready prompts in the game's painted style.
   - The final graveside scene: Old Hob, Agnes (as a ghost), the turtle elder, Tessar from behind, the parents' ghosts, at sunset.
   - Also any Agnes portrait or sprite frames that need a ghost redraw.
   - Until the art arrives, use the shader version.
3. List the rows in the report so the owner can run the batch.

## Part E — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the audits (with the new naming check), the draft smoke, the walk smokes (with the Capital edges), `gamepad_smoke` and the probes;
   - the four story bots, one after another (through the castle entrance and the Primm ending);
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0, both builds** (normal first, then `-slim`), each with the exported smoke, the three `play_exported.sh` checks and a test bug report. Godot must be closed; if the owner's is open, skip and say so.
3. **`docs/overnight_report.md`,** at the top, under "Dec 16":
   - each part done or not, with shots (the south edge, the wheels with runners, the tunnel highlight, the Elowen beat, Primm's buff breakdown, Agnes as a ghost);
   - what was buffing the player in the Primm fight and what changed;
   - the Mimic and Primm sims;
   - every changed line, with the naming changes grouped;
   - the art rows for Batch 24;
   - the changes for the sheet;
   - what's left;
   - the zips;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push. No public upload.

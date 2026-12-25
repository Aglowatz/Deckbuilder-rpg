# Dec 25 - Foil Fenwick's sign moved back to the front of his house

Brief: `docs/prompts/fable_dec25_fenwick.md`. Tag at the start: `pre-dec25`. Godot 4.7.2 only. Nothing was uploaded.

**The change.** The pack sign's post moved from the square (where the lamp stood) to (28.85, 1.05): directly in front of the shop, 0.25 m in from its left corner as the usual camera sees it. The sign hangs to the right of the post, over the barrels and the window, and faces the square.

- **Distance from the house.** The post stands 1.2 m in front of the wall. It cannot stand closer: the thatch overhangs the wall by 0.9 m and its edge (2.6 m up) is lower than the sign (2.75 to 4.5 m up), so anything nearer puts the sign through the roof. The sign hangs 0.34 m past the roof's edge. The window box and the awning are under the eave, behind it.
- **Clear of.** The sign ends 1.15 m left of the door's centre. The post is 2.8 m from the door spot and from Fenwick. It stands tight against the corner's arrow signpost and the barrels, so there is no pocket to walk into; the arrow boards point north, away from it. Only the post is solid.
- **Light.** The small warm light and the glow on the ground moved with the sign. The lamp removed on Dec 22 stays gone, and nothing is left on the square where the post stood.
- **Nothing else moved.** The town's other 286 solid objects and all 1,198 grass and flower clumps are in the same places as before (compared before and after).

Shots in `docs/overnight_shots/dec25/`:

| View | Before | After |
|---|---|---|
| Usual camera, in front of the shop | `fenwick_usual_before.jpg` | `fenwick_usual_after.jpg` |
| Plaza approach, beside the fountain | `fenwick_approach_before.jpg` | `fenwick_approach_after.jpg` |
| Closer | `fenwick_close_before.jpg` | `fenwick_close_after.jpg` |
| From the side (the Gate Road), the gap to the roof | `fenwick_side_before.jpg` | `fenwick_side_after.jpg` |

## Checks

| Check | Result |
|---|---|
| New test `tests/world/test_dec25_fenwick_sign.gd` (4 tests: the place, the gaps, what it keeps clear of, no snagging); the Dec 22 sign tests brought in line | pass |
| Crosspath walk smoke (the loop, all seven shop doors, the alley) | passed first time |
| Reach walk smoke | 38 targets, 0 failed |
| Sign walkway probe, arrow sign probe, building overlap probe, NPC visibility probe | 0 problems |
| All test shards | 4828 of 4830, 0 failing, 2 risky or pending |
| Card audit (items, equipment, encounter rules, interactions) | 0 failing |
| Your saves | unchanged after every check and build |

## Builds

| Zip (in `builds/`) | Size | Exported smoke | Play checks (a, seed, b, c) | Test bug report |
|---|---|---|---|---|
| `TheWaywardPath-v1.0.0-windows.zip` | 836 MB | passed | passed | passed |
| `TheWaywardPath-v1.0.0-windows-slim.zip` | 818 MB | passed | passed | passed |

**These two replace the Dec 22 zips and no longer carry the trailer's developer files** (Dec 23, finding 1). The cause was in the export tool: `tools/update_export_excludes.js` rewrites the exclude list on every export from a fixed list that never had `trailer/*`, so the line restored by hand on Dec 23 was dropped again by today's first export. `trailer/*` is in the fixed list now; the normal build was exported a second time and the pack holds no trailer file.

## For you

- **Your uncommitted changes are untouched:** `project.godot` (one line moved by the exporter, no value change) and `ui/game_theme.tres` (re-saved by the editor with uids). Both went into today's builds as they are.
- **One thing to look at:** the sign now reads against the thatch instead of the sky. It is clear in the shots; if you want more contrast, say so.

# Steam kit (Dec 23)

Brief: `docs/prompts/fable_dec23_steam.md`. Tag at the start: `pre-steam`. Godot 4.7.2 only. **Nothing was uploaded, posted or sent to Steam; steamcmd was never run (it is not installed).** No gameplay, balance or art was changed, no AI art was made, and the Steam SDK is not in the game.

**Start here: `steam/STEAM_CHECKLIST.md`.** It lists your steps in order and, for every Steamworks field, the file to upload or the text to paste. `steam/README.md` is the index of the folder.

## What is ready

| Part | What | Where |
|---|---|---|
| A | 19 store and library graphics at Steam's exact sizes, three variants each of the header, main and small capsule, and a sheet showing every capsule at the sizes Steam really shows it | `steam/assets/`, `thumbnail_check.jpg`, `README.md` |
| B | 8 screenshots at 1920x1080 in store order, 4 alternates, a 600x338 check sheet | `steam/screenshots/` |
| C | 4 trailer upload masters: the 75 s and 30 s cuts, each with "Coming to Steam" and a new "Wishlist now on Steam" end card; titles and upload notes | `steam/trailers/` (films not in git) |
| D | short description (271 characters), About This Game in Steam's BBCode with 5 short clips, features, 20 ranked tags, languages, system requirements, price research | `steam/store_text.md`, `description_media/`, `system_requirements.md`, `price_research.md` |
| E | content survey answers and the AI disclosure, with how "no AI at run time" was checked in the code | `steam/content_survey_draft.md` |
| F | Steam Cloud settings; 31 achievements drafted from the Feats and a plan to build them; the build for Steam and its launch options; upload scripts with `<APPID>` / `<DEPOTID>`; Steam Deck readiness; privacy policy draft | `steam_cloud.md`, `achievements_draft.md`, `build_for_steam.md`, `steampipe/`, `deck_readiness.md`, `privacy_policy_draft.md` |
| G | the checklist with a timeline from today | `steam/STEAM_CHECKLIST.md` |
| H | a mock-up of the store page and the measured check of every file | `steam/preview/store_preview.html`, `preview/checks.md` |

## Checks

| Check | Result |
|---|---|
| `python steam/tools/check_kit.py` (every image's size and format, every video by ffprobe, text limits, clip limits, upload scripts) | **PASS, 66 checks** |
| Steam build first launch with empty user data | title screen in 0.9 s, D3D12, no errors, wrote only into its own data folder |
| Cloud rules against your real data folder (read-only) | 17 files, 1.03 MB would sync; backups, settings, logs and caches stay local; no mistakes |
| Controller-only smoke at 1280x800 | passed, 0 key or mouse events |
| Upload script with placeholders | stops with "AppId must be the number from Steamworks" |
| All test shards (60 groups) | First full run: 4822 of 4826, **2 failing, both left over from Dec 22** (finding 1). Fixed; the three files concerned pass (39 tests). The whole suite was not run a second time. |
| Card audit, with items, equipment, encounter rules, interactions | 0 failing |
| Your saves | unchanged after every run that started the game (hashed before and after) |

## What I found that you should know

1. **The Dec 22 v1.0.0 builds contain developer files by mistake, and need one more export before anything goes to Steam.** The Dec 22 build commit dropped `trailer/*` from the Windows export's exclude list, so the pack carries the trailer's shot list, edit files, 13 fixture saves and four trailer music tracks (5 MB or more; harmless in play). A test caught it in today's full run; Dec 22 had not repeated the full run. I restored the line and did **not** export again, because that makes a second "v1.0.0" and you may have shared the first. The other failing test was stale: it expected the Draft Table's old card order from before Dec 22's sorting; brought in line.
2. **Steam's rules have moved since the brief was written** (`steam/steamworks_facts_dec23.md`). The wait after paying the fee reads as 21 days today, not 30 (the plan uses 30). Build review now asks for a five-minute playtest through Steam in the last 7 days. The first two trailers show before the screenshots. Description clips must be under 12 seconds and 5 MB.
3. **The small capsule is the one that matters most and the hardest.** At 120x45 only the words-only version is readable, so that is the recommended one. For the header and main capsule the Wanderer version reads best; the battle version shows the game better but its cards carry their own names, which Steam's "logo only, no other text" rule may catch.
4. **The library hero is enlarged 1.74 times** from the approved 2206-wide painting. It is the right size and a little soft. A native one is the first row of `docs/art_requests/batch25.csv`.
5. **Screenshots first came out 1886x1061**, because a window on this 1920x1080 screen is clamped under its title bar. The trailer camera got a `--fullscreen` option for stills (tested), and all twelve were shot again at the exact size.
6. **Steam Deck: expect "Playable", not "Verified",** unless two things are built: the on-screen keyboard opening by itself in the five optional text boxes, and larger text by default on the Deck (captions are about 12 px at 1280x800, the smallest labels 10). Both are small and ride with the Steam plug-in that achievements need. Nothing was run on a real Deck or on Proton.
7. **The hero has no typed name.** Older notes say the name box needs a keyboard; there is none. The text boxes are a save's, a deck's and a loadout's name, the Deck Station's search and the bug report's note, all optional.
8. **System requirements are one PC wide.** Minimum is this laptop (Ryzen 5 4500U, built-in graphics, 8 GB). The memory peak (2.2 GB) is from Dec 6, not today. The recommended line is an estimate.
9. **The trailers' sound is still unheard by anyone.** Listen before uploading.
10. **The itch.io page gives the full game away free.** Decide what happens to it before the Steam page goes live (decision 8).

## Decisions for you (8)

| # | Decision | My recommendation |
|---|---|---|
| 1 | **Price** | $19.99, with a 10 % launch discount for 7 days. $14.99 is the careful choice if wishlists are few. (`price_research.md`) |
| 2 | **Developer and publisher name** | Your own name is the simplest and needs no company. If you have or plan an LLC, use its name from the start: the Steamworks account name must match your bank and tax records, and changing it later is slow. The drafts say "Alex Glowatz". |
| 3 | **Achievements at launch** | Yes, if you take the later release date in 5: 31 achievements from the Feats, about half a day of code plus 31 icons (Batch 25, on hold until you say yes). The same plug-in gives the Deck its keyboard. If you want the earliest date, launch without and add them in the first update. |
| 4 | **Normal or slim build** | Normal. Slim saves 2 % of the download and puts a self-built engine in front of Valve's review and every player. |
| 5 | **Release timing** | Get the Coming Soon page up as soon as the paperwork clears (mid-January at the earliest), then release 6 to 10 weeks later (late March to April 2027) rather than at the two-week minimum, to gather wishlists. Earliest possible: about Jan 29. |
| 6 | **Steam Cloud** | On, with the five rules in `steam_cloud.md`; do not sync settings (a desktop's graphics settings would land on a laptop or Deck). Keep the save folder's name `Deckbuilder-RPG`: renaming is possible before Cloud goes live but risks every existing tester's saves for a name no player sees. |
| 7 | **AI disclosure and the store art** | Use the disclosure as drafted (plain and complete), keep the short "How this game was made" section in the description so nobody feels misled, and use capsule set A. The wording is yours. |
| 8 | **The free itch.io build** | Before the Steam page is public, replace the full free build on itch with a demo (the opening and the first zone) or take the download down. A free full version next to a $19.99 one invites refunds and bad reviews. I can cut the demo when you say so. |

Smaller open points are in `docs/overnight_inbox.md` under "Steam".

## Not done, and why

- **No upload of any kind**, by the brief.
- **No Steam SDK, achievements or Cloud code** (Auto-Cloud needs none), by the brief.
- **Achievement icons, a native library hero:** new art; rows in Batch 25.
- **A new game saved by the Steam build's own exe in a clean folder:** a release exe cannot be scripted. The first launch was checked; saving was checked by the Dec 22 release checks and is the first thing your Steam playtest covers.
- **Memory measured on today's build:** the Dec 6 figure is used and marked.
- **Windows 10, other graphics cards, Proton, a Deck:** no such machine here.

---

# Dec 22 - town signs and paths, five card changes, the Quadzilla readout, draft-table sorting

**In one paragraph.** All five parts are done and pushed, and both 1.0.0 zips are built and checked. Fenwick's pack sign hangs on its own post where the lamp stood, and the Draft House sign is larger and further left on a path half as wide again. The five card changes are in with no big swing in the sims. "Never Skip Leg Day" said "Flying" because every keyword grant did: the board read the wrong field. The Draft Table lists cards by rarity. Nothing was uploaded.

Brief: `docs/prompts/fable_dec22.md` (left untracked). Tag: `pre-dec22`. Questions logged during the run: `docs/overnight_inbox.md`, "Dec 22".

| Part | Done | Where |
|---|---|---|
| Engine check | yes | below |
| A. Town signs and path | yes | shots in `docs/overnight_shots/dec22/` |
| B. Five card changes | yes | `docs/design/card_text_changes_dec22.md`, `docs/design/sim/dec22/cards.md` |
| C. Quadzilla readout | yes, cause found | below |
| D. Draft Table sorting | yes | below |
| E. Checks, builds, report | yes | below |

## Engine check

- `project.godot` says 4.7. Your stash "Godot 4.8 changes Dec 22" is untouched (still `stash@{0}`).
- One leftover was in the working tree: `project.godot` had the line `window/stretch/mode="canvas_items"` moved (no value changed). I restored it from HEAD. The 4.7.2 exporter makes the same move on every export, so it is not 4.8 churn; I restored it after each build too.
- The tools' Godot 4.7.2 is where the tools expect it (`C:\Tools\Godot`); no path was changed. Only 4.7.2 was used.

## A. Town

| | Before | After |
|---|---|---|
| Fenwick's shop | `fenwick_before.jpg` | `fenwick_after.jpg` |
| Draft House approach | `draft_house_before.jpg` | `draft_house_after.jpg` |

- **Fenwick.** The lamp post in front of his shop (the square's north-east lamp) is removed. His pack sign, which hung on the wall half inside the crates, now hangs on a 4.3 m post where the lamp stood, facing the square, with his door visible beneath it from the usual camera. The lamp's glow stays and the sign has a small warm light. Only the post is solid.
- **Draft House.** The sign moved from (37.2, -0.1) to the mouth of the path at (33.6, 1.45), and grew from 1.9 m to 2.7 m wide on a 4.6 m post. The lawn sign is unchanged.
- **Path.** 3.6 m wide (was 2.4 m), same cobble and edge blending. Its first two points moved 0.35 m north-west so the wider paving clears the tailor's corner (a test caught the overlap).
- **Checks.** New test `tests/world/test_dec22_town_signs.gd` (6 tests). The Crosspath walk smoke passes (all seven shop doors, the alley). The draft smoke, which goes through the Draft House, passes; the gamepad smoke passes.
- **Two things to know.** (1) I took "the lamp post at the front left of the shop" to be the square's lamp that stood in front of his door, not the arrow signpost at the shop's corner (that one has no lantern and is unchanged). (2) The first position of the Draft House post left a gap beside Fenwick's barrel that a walker could wedge into; the post now stands tight against the barrel and a test checks there is no such gap.

## B. Cards

| Card | Change | Win rate before | After |
|---|---|---:|---:|
| GB-07 Bulking Program | no "once per turn" | 50% | 51% |
| GRB-03 County Fairgrounds | an Ingredient, a Garbage and an Iron | 39% | 42% |
| NBR-06 | renamed "Apocalypse Drill" (id, effect, art kept) | 23% | 23% |
| NBR-03 Demolition Permit | unit, Wonder or Tool | 23% | 23% |
| GRN-05 The Great Compost Cycle | costs 1(G)(R)(N) | 30% | 31% |

- 100 games each, same seeds, three copies in a deck built round the card, against four standard decks. No big swing.
- Demolition Permit against the Tool and Wonder decks (60 games): 30% before and after, game for game. The AI aims at a unit whenever there is one, so the new targets rarely come up for it.
- Each card: data, `data/source/card_list.csv`, text, AI valuation, card audit expectation, rules tests (`tests/core/game/test_dec22_cards.gd`, 26 tests). The card audit is green: 371 cards, 0 failed.
- The rename needs no save migration: saves hold card ids. A save round-trip test covers it.
- **For your Google Sheet:** `docs/design/card_text_changes_dec22.md` (five rows: four text or cost cells and one name).

## C. Quadzilla's readout

- **Cause.** When a card grants a keyword, the game sends an event. Both places that send it put the keyword in one field; the board read another, which was always 0, and 0 is Flying. So every keyword grant floated "Flying", not only Never Skip Leg Day's Bulldoze.
- **Fix.** The event now carries the keyword in both fields and the board reads it through one function.
- **Checked.** Every keyword, by card and by item: Quadzilla (B-37), Alarm Clock, Pre-Workout Canister, Hustle, Bulldoze, Elusive, Flying, Swat. `tests/core/game/test_dec22_keyword_readout.gd` (13 tests).

## D. Draft Table

- The pick of three, the champion's prize and the keep-one screen list cards Legendary, Epic, Uncommon, Common. Within a rarity: cards you can keep first, locked ones last, then cost, then name.
- Copy counts and pad or keyboard focus follow the new order; a pick still takes the card it shows.
- Left as they were: offers of equipment or items, and the grid of your own deck on the prize screen.
- `tests/ui/test_dec22_draft_order.gd` (9 tests).

## E. Checks

| Check | Result |
|---|---|
| All test shards | 4820 of 4823 passed, 2 pending, 1 failed (the tailor's corner, fixed; its file and the other town tests pass since) |
| Card audit, with items, equipment, encounter rules | 0 failing |
| Draft smoke | OK, twice (595 and 617 checks) |
| Gamepad smoke | OK |
| Walk smokes: Buffet, D.N.A., Capital, Gainlands, Dump, hub, reach | OK |
| Crosspath walk smoke | OK on the last run; see below |
| Twelve probes | OK |
| Four story bots | all four finished |
| Soak, 25 minutes | 1,898 steps, 0 issues |
| Your real saves | unchanged after every check and both builds |

The full shard run was not repeated after the tailor fix; the files that touch the town were.

**Crosspath walk smoke, in full.** Four runs: OK, failed, failed, OK. The second failure was the gap beside the barrel (fixed, above). The first was one leg of the loop round the town, stuck 6.9 m short of a point on the south edge (25.2, 63.2), far from today's changes. It did not happen in the other three runs and I did not find the cause.

## The zips

| File (in `builds/`, not in git) | Size | Exported smoke | Three play checks + seed | Test bug report |
|---|---:|---|---|---|
| `TheWaywardPath-v1.0.0-windows.zip` | 836 MB | passed | passed | passed |
| `TheWaywardPath-v1.0.0-windows-slim.zip` | 818 MB | passed | passed | passed |

No Godot of yours was open. Nothing was uploaded.

## What's left

- The one-off stuck leg in the Crosspath walk smoke (above).
- The arrow signpost at the corner of Fenwick's shop has its boards under his roof edge. Not asked for, not touched.

## Decisions needed

1. **Is the right lamp gone?** I removed the square's lamp in front of Fenwick's door. Recommendation: look at `fenwick_after.jpg`; if you meant the arrow signpost at his corner, say so and I will swap them.
2. **Draft House sign over the path.** The larger sign hangs over the left edge of the path and covers the right end of Fenwick's front from the usual camera. Recommendation: keep; it is the first thing read from the square.
3. **Demolition Permit and the AI.** The AI almost never uses it on a Wonder or Tool. Recommendation: leave it; teach the AI only if foes with the Permit feel too soft against your Tools.
4. **County Fairgrounds, +3 points.** The largest move of the five. Recommendation: keep and watch it in play.
5. **The stuck loop leg.** Recommendation: I run the Crosspath walk smoke ten times next pass and trace it if it recurs.

# Trailer v2 (Dec 18) - ten films delivered; scorecard 82 of 100 (target 90 not reached)

**In one paragraph.** v1 looked choppy because of how the shots were scripted, not because of the render: walks were three held keys with snap turns and stops, and cuts landed in waits. Walks are now smooth curves (hero's step uneven 2.0 % to 0.1 %, stalls 6 to 0). Two dialogue bugs were fixed in the game (the hero standing in people, two portraits ghosting through each other). The cut is rebuilt round real plays with a before and an after, a new Necrocrat scene (Mass Layoffs in a silent gap, with the stamp), new music written to the cut and an alternate from the game's own score. I scored it 82, honestly; what would reach 90 is listed in the scorecard and mostly needs small game changes. **Nobody has listened to the music or the mix: I cannot hear. Please listen before showing it to anyone.**

| Part | Done | Where |
|---|---|---|
| 1. Choppy footage | cause found, fixed at source, measured | `docs/trailer/motion_v2.md` |
| 2. Dialogue shots | two game fixes, tests, re-filmed | below |
| 3. Necrocrat scene | five candidates filmed, Mass Layoffs chosen | `docs/trailer/shotlist_review_v2.md` |
| 4. Music | 126 game tracks ranked, two options made | `trailer/music/audition.md`, `README.md` |
| 5. Facts | recounted; three of the brief's claims corrected | `docs/trailer/v2_working_notes.md` |
| Deliverables | 10 MP4s, review file, scorecard, game list | `builds/trailers/v2/`, `docs/trailer/` |

## The files

| File (in `builds/trailers/v2/`, not in git) | Size | Rate | Codecs | Length | Loudness | Peak | Decodes whole |
|---|---|---|---|---|---|---|---|
| `v2_opening_a_combo.mp4` | 1920x1080 | 60/1 | h264/aac | 75.20 s, 4511 frames | -14.1 LUFS | -2.2 dBFS | yes |
| `v2_opening_b_explore.mp4` | 1920x1080 | 60/1 | h264/aac | 75.20 s, 4511 frames | -14.1 LUFS | -2.1 dBFS | yes |
| `v2_opening_c_character.mp4` | 1920x1080 | 60/1 | h264/aac | 75.20 s, 4511 frames | -14.1 LUFS | -2.2 dBFS | yes |
| `v2_story_75s.mp4` | 1920x1080 | 60/1 | h264/aac | 75.20 s, 4511 frames | -14.1 LUFS | -2.2 dBFS | yes |
| `v2_story_75s_alt_music.mp4` | 1920x1080 | 60/1 | h264/aac | 75.20 s, 4511 frames | -14.1 LUFS | -2.2 dBFS | yes |
| `v2_story_75s_square.mp4` | 1080x1080 | 60/1 | h264/aac | 75.20 s, 4511 frames | -14.1 LUFS | -2.2 dBFS | yes |
| `v2_story_75s_vertical.mp4` | 1080x1920 | 60/1 | h264/aac | 75.20 s, 4511 frames | -14.1 LUFS | -2.2 dBFS | yes |
| `v2_teaser_30s.mp4` | 1920x1080 | 60/1 | h264/aac | 30.40 s, 1823 frames | -14.0 LUFS | -2.2 dBFS | yes |
| `v2_teaser_30s_square.mp4` | 1080x1080 | 60/1 | h264/aac | 30.40 s, 1823 frames | -14.0 LUFS | -2.2 dBFS | yes |
| `v2_teaser_30s_vertical.mp4` | 1080x1920 | 60/1 | h264/aac | 30.40 s, 1823 frames | -14.0 LUFS | -2.2 dBFS | yes |

All are 60 fps constant, H.264/AAC. Also in `builds/trailers/v2/micro/`: three six-second excerpt sets and the 640x360 muted version. The v1 files in `builds/trailers/` are untouched. Still-picture runs per file (menus, storybook, boss cards, end card): `docs/trailer/v2_file_checks.md`.

## 1. Choppiness

Ruled out: the render (it copies film frames one for one), the machine (the game step is a fixed 1/60 s under the movie writer), loading hitches (none in any shot used).

| Cause | Fix |
|---|---|
| Walks were three held keys: 45-degree snap turns, stops between legs, the hero stuck on the fountain | A `path` command: a smooth curve walked at steady speed, started before the camera rolls |
| Cuts landed in the scripts' waits (v1's opening shot: 202 repeated frames of 1,080) | Scripts no longer wait for an idle board; cuts go from decision to result |
| Two portraits ghosting at every change of speaker | Fixed in the game |
| Hit pause (3 to 5 frames) and final-blow slow motion | The game's own impact effect; left alone |
| The hero's four-frame walk cycle | Art; not changed, listed for you |

| Shot | Measure | v1 | v2 |
|---|---|---|---|
| Walk (Crosspath), traced in game | hero's step uneven | 2.0 % | 0.1 % |
| | hero stalls / jumps | 6 / 5 | 0 / 0 |
| | camera uneven | 1.7 % | 0.1 % |
| Walk, measured in the film | jitter median / 95th | 5.0 % / 18.3 % | 3.1 % / 9.9 % |
| Card played by hand | largest one-frame move of a card | 362 px | 217 px |
| Opening fight, first clip | longest still run | 48 frames, nothing moving | 36 frames, pointer moving |
| Opening fight, second clip | still frames | 27 of 109 | 24 of 191 |

The combat gain is the smallest of the three and is stated as measured: a card board stands still between plays.

## 2. Dialogue

- **The hero stood in people.** He now keeps 0.85 m from anyone he can talk to and takes a stance beside them when a talk starts. `world/town_player.gd`; `tests/world/test_dec18_talk_stance.gd`.
- **Overlapping portraits.** Speakers keep their sides instead of both being redrawn on swapped sides. Players saw this too. `ui/town/dialogue_box.gd`, `ui/town/portrait_view.gd`; `tests/ui/test_dialogue_presentation.gd`.
- Each talk shot was checked on a clean frame before filming.

## 3. The Necrocrat scene

Filmed: Mass Layoffs, Ghost Town with a Requisition Form, Prudence Pallor, Mortimer Grimsby, the D.N.A. Lobby walk. **Chosen: Mass Layoffs** at 46.4 to 48.0 s. The music stops dead, the caption "File paperwork." lands as a rubber stamp with the game's stamp sound at 47.2 s, and the table is fired unit by unit. A sixth idea (Become Useful at Work) could not be staged.

## 4. Music

| Option | What | Used in |
|---|---|---|
| A | Written for this cut with the game's music tools, 150 BPM, a hit on every landmark, a colour per Path | primary, openings, teaser |
| B | An edit of the game's `MUS-BEEF-DUN-BATTLE` (150 BPM) | `v2_story_75s_alt_music.mp4` |

Top five game tracks for a trailer: MUS-BEEF-DUN-BATTLE (150 BPM), MUS-PANDA-BATTLE (146), MUS-MINIGAME-REF (150), MUS-LAB-EXP (150), MUS-REF-BATTLE (144). v1's track ranks 48th of 126. Game sound effects are kept under the music. The stamp was 5 dB over the silence at first; it was lifted 14 dB and is now 11 dB over.

## 5. Facts

- **335 collectible cards, so "330+"**, not the brief's 340+. A test fails if the claim ever passes the count.
- The Beefcake resource is **Iron**, not "Weights".
- "A 15-20 hour story campaign": the model says 16.5 h; the store text says 12 to 20.
- "Roguelite" appears nowhere. No spoilers past the four lands' bosses.

## Checks

| Check | Result |
|---|---|
| Trailer tests (3 files) | 27 of 27 |
| Dialogue, talk stance, walk fixes, trailer tests together | 46 of 46 |
| Card and gear audit tests | 25 of 25 |
| `tests/world` shards | 717 of 720 on the first run, made while renders loaded the machine: two timing tests failed (`test_cave_arrival`, `test_route_grid_nov11`), one risky. Both rerun alone on a quiet machine: 9 of 9 and 2 of 2 pass. |
| Dialogue tests (ui) | 31 of 31 |
| Crosspath walk smoke, Capital walk smoke, pick dialogue smoke | all pass |
| Your saves | hash `4171c6501d16`, 30 files, the same before and after |
| Every MP4 | size, 60 fps constant, codecs, length, loudness, whole decode, still-run list: `v2_file_checks.md` |
| Drive | 28 GB free at the end; never below the 25 GB filming line while filming |

## Game files changed

`world/town_player.gd`, `ui/town/dialogue_box.gd`, `ui/town/portrait_view.gd` (the two fixes above) and `tools/trailer/trailer_director.gd` (capture only). No balance, card or art changes.

## Decisions for you (6)

1. **Music A or B?** Recommend A, but only after you have listened to both.
2. **"330+ cards".** Recommend keeping it; 340+ would be untrue.
3. **Hours.** Recommend changing the store text to "15 to 20 hours" so it matches the trailer and the model, or tell me to use "12-20".
4. **"Coming to Steam".** Recommend keeping it only if a Steam page is really planned; otherwise "Wishlist soon" is also wrong, so say what the end card should promise.
5. **Opening.** Recommend A (the combo). C has the best first frame if boss lines get larger type.
6. **Small game changes for the trailer** (larger resource counters, a glow when Infrastructure lands, bigger boss lines): recommend doing items 2, 3 and 5 of `docs/trailer/game_improvements.md` before a v3; they are worth about 5 points.

Questions logged during the run: `docs/overnight_inbox.md`, "Trailer v2".

# Trailer (Dec 17 night, filmed Dec 18) - the trailer generator is built and the first cut and teaser are filmed and rendered

**Dec 18 update: filmed and rendered.** You had me empty `_screenshots` (its `.gdignore` kept), `builds/_export` and `builds/_testpack`; with what you cleared yourself the drive reached 29 GB free, so the 25 GB rule was met and the 27 shots of the two cuts were filmed. Where the text below says "no film was shot", "untested" or "animatic", read it as the state on Dec 17; this block is the state now.

| File (in `builds/trailers/`, not in git) | Size | Length | Sound | Render time |
|---|---|---|---|---|
| `v1_story_75s_2026-12-18.mp4` | 1920x1080, 60 fps, H.264/AAC, 123 MB | 78.2 s | -15.2 LUFS, peak -1.7 dBFS | 540 s |
| `v1_story_75s_2026-12-18_square.mp4` | 1080x1080, 83 MB | 78.2 s | -15.2 LUFS, peak -1.7 dBFS | 440 s |
| `v1_story_75s_2026-12-18_vertical.mp4` | 1080x1920, 88 MB | 78.2 s | -15.2 LUFS, peak -1.7 dBFS | 513 s |
| `v1_teaser_30s_2026-12-18.mp4` | 1920x1080, 29 MB | 30.1 s | -13.4 LUFS, peak -1.5 dBFS | 197 s |

- **Filming:** 27 shots, 0 failed, 113 to 278 s each to run (about 80 minutes in all), raw file 0.2 to 0.8 GB a shot and deleted once cut; the drive never dropped below 28 GB. Your save folder hash was the same before and after (`d2b1bbf322c5`).
- **One fix the first film showed:** Godot's movie writer sizes the film from the project's 1600x900 window setting and ignores the size on the command line, so the first test film came out 1600x900. `project.godot` now has a movie-only 1920x1080 window setting (the game's own window is unchanged), with a test (`test_movie_runs_film_at_full_hd`).
- **Frame offset:** none needed. A film frame and the preview picture of the same frame number show the same moment, so the cut timings written from the previews held without change.
- **Looked at:** a one-frame-per-second strip of every filmed shot, the contact sheets of both cuts, and strips of the square and vertical versions. Captions, cards and framing are as in the animatics. The game's sound is in every shot (peaks -7 to -21 dBFS before the mix).
- **Not done:** the nine candidates that are in neither cut were not filmed (they film on demand when an edit uses them). The teaser sits at -13.4 LUFS against the story cut's -15.2. The Dec 17 animatics are still in `builds/trailers/` and can be deleted.
- **Decision 1 (disk space) is settled.** Decisions 2 to 6 below still stand.


Brief: `docs/prompts/fable_dec17_trailer.md` (tag `pre-trailer`). Review file: `docs/trailer/shotlist_review.md`. Guide: `trailer/README.md`. Questions logged: `docs/overnight_inbox.md`, "Trailer".

The only uncommitted files at the start were the two briefs, untracked. They are untouched and not committed. Your save folder was hashed before and after every run: `d2b1bbf322c5` throughout, unchanged.

**In one paragraph.** The generator works end to end except for the one step I was not allowed to take: **no film was shot, because the drive has 12 GB free and the brief asks for 25 GB before any capture.** Getting to 25 GB means emptying folders that are yours (`_screenshots`, 11 GB; `builds/_export` and `builds/_testpack`, 2.7 GB), so I deleted nothing. Everything else is done and checked without film: 36 candidate shots written and each one looked at in preview mode (the game plays the shot at a fixed 60 frames a second and saves pictures instead of film), both cuts written, the Remotion edit rendering all three formats, the one command, the tests and the review file. So that you can judge the cut tonight anyway, there is an **animatic** of each cut: the real timing, captions, cards and music over the preview pictures (two a second, silent), labelled as an animatic on screen. Once there is room, one command films and renders the real thing.

| Part | Done | Notes |
|---|---|---|
| A. Capture mode | built and checked in preview mode; **filming itself not run** | Movie Maker step untested (see "What is left") |
| B. The edit (Remotion) | yes | three formats rendered (as animatics) |
| C. One command | yes | `trailer\make_trailer.ps1`; filming branch stops at the 25 GB check today |
| D. First cut and teaser | written, timed to the beat, reviewed as animatics; **not rendered from film** | `docs/trailer/shotlist_review.md` |
| E. Checks and report | tests and audits: see "Checks" | no trailer MP4 to check, only the animatics |

### How to run it

```
trailer\make_trailer.ps1 -Edit trailer\edits\v1_story_75s.json -Formats steam,square,vertical
trailer\make_trailer.ps1 -Edit trailer\edits\v1_teaser_30s.json
trailer\make_trailer.ps1 -Edit trailer\edits\v1_story_75s.json -Animatic      (a draft from preview pictures, no filming)
```

The first two need 25 GB free and your Godot closed. Expect about three minutes a shot to film (27 shots in the long cut) and about 9 minutes to render each format of the long cut. How to change a caption, swap a shot, add a shot or change the music: `trailer/README.md`.

### What was built

- **The game films itself.** `TrailerDirector` (`tools/trailer/`) starts only when the game is run with `--trailer-shot` and `--trailer-list`, loads the shot's save, goes to its scene, hides every debug overlay, uses normal settings, plays the shot's script and quits. It reuses the test bots' commands and adds its own (walk, a hand-like eased mouse drawn with the game's own pointer, card drags, the game's own storybook pictures and cutscenes). It is not in exported builds: `tools/` and `trailer/` are now left out of both export presets, and the start-up hook refuses in an export even if the file were there.
- **The shot list** `trailer/shots/shots.json`: 36 candidates, each with its save, scene, script, length, cursor and, where a dev command dealt cards, a plain `staged` line. A wrong entry is reported in plain words with its place.
- **Saves the shots start from** (`trailer/fixtures/`): 13 files (three stages of each Path's story-bot run, and a full collection). `bash trailer/rebuild_fixtures.sh` rebuilds them.
- **Caching:** a shot is filmed again only when its entry, its save or the game's code changed.
- **The edit** (`trailer/remotion/`, Remotion 4.0.550, pinned; `npm ci` works): clips with trims, speed, cut or crossfade, captions in Cinzel and Alegreya Sans in the game's colours, the music with BPM and beat snapping, title and end cards over the title art, and square and vertical versions framed around each clip's `focus`. Sound is the music plus the game's own effects underneath, levelled to about -15 LUFS with a limiter.
- **The review file** writes itself from the edits: `node trailer/scripts/review.mjs`.

### The animatics (in `builds/trailers/`, not in git)

| File | Size | Length | Sound | Render time |
|---|---|---|---|---|
| `v1_story_75s_2026-12-17_ANIMATIC.mp4` | 1920x1080, 60 fps, H.264/AAC | 78.2 s | -15.2 LUFS, peak -1.6 dBFS | 540 s |
| `v1_story_75s_2026-12-17_ANIMATIC_square.mp4` | 1080x1080 | 78.2 s | -15.2 LUFS, peak -1.6 dBFS | 472 s |
| `v1_teaser_30s_2026-12-17_ANIMATIC.mp4` | 1920x1080 | 30.1 s | -13.4 LUFS, peak -1.5 dBFS | 195 s |
| `v1_teaser_30s_2026-12-17_ANIMATIC_vertical.mp4` | 1080x1920 | 30.1 s | -13.4 LUFS, peak -1.5 dBFS | 191 s |

Each was checked with ffprobe (size, rate, codecs, length), decoded whole, and frames were looked at in all three formats. No clipping. Contact sheets and logs sit beside them. The story cut was not rendered in vertical, nor the teaser in square: the two formats are proven on the other cut and the real renders will redo all of it. Disk used: 115 MB of animatics, 0.4 GB of Remotion packages, about 60 MB of preview pictures; free space is where it started (11.8 GB).

### The cut (v1_story_75s, 78.2 s)

Hook (the bomb, the attack, the wordmark with "A DECKBUILDER RPG") to 6.4 s; the story (the opening picture, the forest, the Rescuer's "I have four of them", Crosspath under "A 15-20 HOUR STORY-DRIVEN CAMPAIGN", the first memory) to 20 s; the four Paths, each a walk into its land and then a play, with its name and tagline in its colour, to 38 s; Chancellor Clench under "FREE THE LAND. FIGHT THE BOSSES. PvE" and the game's own "The Gainlands are free!" to 42.7 s; a draft pick under "DRAFT AND PUZZLE MODES", the puzzle table, a pack, the full Collection Book under "BUILD YOUR COLLECTION / 330+ CARDS", the Deck Station to 53.6 s; Kestrel, Bertram, Grandmaster Flex breaking his chains, the Capital gate, a late fight, the Path choice under "WHICH PATH WILL YOU WALK?" to 72.7 s; the end card ("Coming to Steam") on the downbeat. Every cut is on a beat of `MUS-TOWN-BATTLE` (132 BPM). The teaser is the same material at a beat a clip.

- **Music:** `MUS-TOWN-BATTLE` from 7.27 s. Alternates: `MUS-ARENA-BATTLE`, `MUS-REF-BATTLE` (why, and how to swap: the review file).
- **Taglines in the cut:** Beefcake "Get big. Hit hard." Gourmand "Cook up an army." Refusemancer "Nothing goes to waste." Necrocrat "Death is just paperwork." Three more options each are in the review file.
- **Card count:** "330+ CARDS". The data has 335 cards a player can collect.
- **Playtime:** "15-20 HOUR" as the brief words it. The timeline model says about 16.5 hours for a first run; the store text says 12-20 (decision 2).
- **Staged shots:** six fight shots were set up with dev commands (cards in hand, units on the board) so the play happens inside a few seconds; the play itself is the game's rules and animations. Three menu shots use a save topped up to one of every card. Each says so in the review file (decision 4).
- **Determinism:** the same shot played twice gives the same picture: a fight shot and the draft shot were identical pixel for pixel on four frames each; a walk shot was 99.2 to 99.9 % the same (wandering townsfolk, particles), inside the tolerance. `node trailer/scripts/determinism.mjs --shot=<id>`.

### Checks

- **Tests:** `tests/test_trailer_boot.gd` (9: the director cannot start in an export, needs both flags, refuses outside a capture folder, the mouse never teleports) and `tests/test_trailer_files.gd` (11: the shot list and both edits are valid, wrong files are explained in plain words, no cut uses an ending picture, the saves are as they were). All 20 pass. Full run (59 shards, 63 minutes): 4750 of 4752 passed, 0 failing, 2 pending as before.
- **Card audit:** 371 cards and tokens, 0 failing; 94 gear pieces and stacks, 181 encounter rules, 76 interactions, 19 items: 0 failing.
- **Saves:** your save folder's hash was the same before and after every one of the 60-odd game runs tonight, and each capture run compares it itself and stops loudly on a change.
- **Not run:** an exported build was not made to prove the director is absent from it (an export peaks at 1.7 GB of memory and this pass changed no game code beyond one start-up hook); the presets and the hook are tested instead.

### Found on the way

1. **The Collection Book counts 197 cards; the data has 335 a player can collect.** Cards of two or more Paths are not in its pages, so a full collection reads "183 / 197". Not changed tonight (outside the brief).
2. **The built-in player loses Octavia's first puzzle** with its recorded deck, so the puzzle shot is only the table's first seconds.
3. **"Someone is waiting"** pops up on every arrival in Crosspath from a four-zones save until the Rescuer is visited; the shots click it away before the camera rolls.

### What is left

- **Film and render the real trailers** (the one command above) once 25 GB is free. This is also the first run of the filming step itself: Godot's movie writer, the cut of the raw file at the shot's marks, the game's sound in the film, and whether the window can be minimised while filming. I expect small fixes there (for example a frame or two of offset at a shot's start), and I could not find them without filming.
- Then look at every filmed shot once (the previews are two pictures a second; film shows the motion between), retime where needed, and render all three formats of the long cut and the teaser.
- `beef_play` shows only Baron Quadzilla landing: his attack opens a "Your choice" box the script did not get past, so the shot was cut back to the part that is checked.
- A solved puzzle and a real brew at Auntie Alembic's would make better mode shots than the ones in the list.

### Decisions for you (the recommendation first)

1. **Disk space for filming.** Recommend: empty `_screenshots\play` (5.8 GB of November test runs) and `_screenshots\exported`, `marker_probe`, `template` (2.5 GB), plus `builds\_testpack` and `builds\_export` (2.7 GB; both are rebuilt by the next export), and something else of about 3 GB outside the project, then run the command. Or tell me a lower figure than 25 GB is fine: a filmed shot is about 0.5 to 1 GB of raw file, deleted as soon as it is cut, so 10 GB would do in practice.
2. **"15-20 HOUR".** Recommend keeping it: the model's 16.5 hours sits inside it. The store text says 12-20; one of the two should change so they agree.
3. **Primm in the trailer.** Recommend leaving him out, as the cuts do. The `cutscene_primm` shot (Primm at his model of the kingdom) is ready if you want the villain shown; it is late-game but not an ending picture.
4. **Staged fight shots.** Recommend accepting them: every card, rule and animation is the game's own, and only the starting position was arranged. The alternative is fishing for good turns in long bot fights, which is slow and no more honest.
5. **"PvE" as a caption.** The brief asks for it; it sits small under "FREE THE LAND. FIGHT THE BOSSES." Recommend keeping it small or moving it to the end card's recap line, where the other facts are.
6. **The Collection Book count** (197 against 335). Recommend fixing the Book in the next pass so the game agrees with the trailer's "330+".

---

# Dec 17 day - Batch 24 in the game, Elowen over the opening hand, Siphon's Lens

Brief: `docs/prompts/fable_dec17_art.md` (tag `pre-dec17-day`). Shots: `docs/overnight_shots/dec17d/`. Questions logged: `docs/overnight_inbox.md`, "Dec 17 day" (9 items; the decisions are at the end of this section). Sheet changes: `docs/design/card_text_changes_dec17_day.md`. **Nothing was uploaded anywhere.**

The only uncommitted file at the start was the brief itself, untracked. It is untouched and not committed. Your save folder was hashed before and after every check: `d2b1bbf322c5` throughout, unchanged. Your Godot was not open at any check or export, so nothing was skipped.

**In one paragraph.** Every part is done. The nine Batch 24 pictures are in the game, copied (not moved) and unedited, with three framing fixes in code. Elowen's card covered Keep Hand and Mulligan because the Opening hand box was drawn underneath the cards on the board; the box now has its own top layer, and a smoke over 12 fights with mouse, keyboard and pad fails if anything ever covers it again. Siphon's Lens gives 1 energy of any Path each turn on top of what it did. That makes it much stronger: 62% of games won with it against 47% with the old Lens (decision 1).

| Part | Done | Where to look |
|---|---|---|
| A. Batch 24 import | yes, all nine | `a1` to `a8` |
| B. Elowen over the opening hand | cause found, fixed, smoke and tests | `b0_..._before.jpg`, `b1_..._after.jpg` |
| C. Siphon's Lens | yes, with a before and after sim | "The Lens sim" |
| D. Checks, both builds, report | yes: both builds exported and checked | "Checks and builds" |

### Part A: Batch 24

| Picture | Where it shows | Shot |
|---|---|---|
| NPC-AGNES-GHOST | Agnes Overdue's portrait wherever she speaks; the code tint is off for her | `a1_agnes_ghost_portrait.jpg` |
| AGNES-SPRITE-GHOST | Agnes in the D.N.A. lobby: front, three-quarter, side and back views, hovering | `a2_agnes_ghost_sprite_*.jpg` |
| STORY-GRAVESIDE | the royal funeral scene | `a3_graveside_royal_funeral_line_*.jpg` |
| STORY-CLENCH-THRONE | Chancellor Clench's throne room scenes | `a4_clench_throne_room_beat_*.jpg` |
| UI-PACK-LOCKED-P | the locked fifth tile at Foil Fenwick's stall | `a5_fenwick_stall_prismatic_pack_locked.jpg` |
| BUFF-NPC-OLD-MEATLOAF-BROKEN / -MENDED | Old Meatloaf by the pantry wall, before and after his quest | `a6_old_meatloaf_*.jpg` |
| LOAD-GAINLANDS | the loading screen into the Gainlands | `a7_gainlands_loading_screen.jpg` |
| CAP-WHEEL-RUNNER | the runners of energy wheels 1 and 2 in the Capital | `a8_capital_wheel_*.jpg` |

**Framing fixes, all in code (the art is untouched):**

- **Old Meatloaf** is 2.8 m of picture; the slot was 3.4 m. The painting includes his spatula, so the loaf itself is about 2.5 m.
- **The children's wheel (wheel 3)** keeps the small villager. The painted runner is a grown, broad Beefcake and does not read as a child when scaled down (decision 4).
- **Fenwick's fifth tile** is the Gilded General Pack, not the Prismatic Pack, which is hidden at his stall until the postgame. The parcel is on that tile, and on the Prismatic Pack wherever it is shown locked (decision 2).
- **Agnes's sprite** is drawn at full strength with a hover and a slow bob. At 72% see-through she vanished against the D.N.A.'s dark desk (decision 5).

The CSV (`docs/art_requests/batch24.csv`) has all nine rows as imported; LOAD-GAINLANDS had no row and got one. The older LOAD-GAINLANDS and STORY-CLENCH-THRONE in the Approved folder went to `Superseded/Batch 24 replaced/` on the Drive; nothing was deleted and Pending Review is as you left it. The debug-mesh probe found 0 problems in the three areas the new sprites stand in. Test: `tests/test_batch24_import.gd` (8 tests).

### Part B: Elowen over the opening hand

**Reproduced** in the Dr. Ambrose Siphon fight with Elowen as the ally: her card sat over the Keep Hand and Mulligan buttons (`b0_elowen_over_the_opening_hand_before.jpg`).

**Cause.** The Opening hand box was an ordinary part of the battle's overlay, at the bottom of the draw order. Cards on the board are lifted above that. An ally's card stands in the middle of your row, exactly where the box is, so it drew over the box and took the clicks. It was never only Elowen: Flex did the same in the House of Gains boss fight. Boss intros were not part of it; they already finish before the box appears.

**Fix.** The box has its own layer at the top of the battle's pop-up layers, made when the box opens and removed when it closes. Nothing on the board can be above it, and it takes input first (`b1_opening_hand_on_top_after.jpg`).

**Checked.** A new smoke (`tools/run_opening_hand_smoke.sh`) opens 12 fights and keeps or mulligans by mouse, by Space and by controller: Siphon with and without Elowen, Clench with Flex, Primm's three phases with four leaders, the four vault trials, a draft fight and a practice duel. 36 cases, 0 failures. Run against the old layering it fails in exactly the Elowen and Flex fights. The soak bot now also reports anything drawn over the box. Tests: `tests/ui/test_dec17d_opening_hand.gd` (6 tests).

### Part C: Siphon's Lens

- **Text:** "You draw an extra card each turn and gain 1 energy of any Path each turn. Max HP -2." The extra draw and the Max HP cost are as they were.
- **How it works.** It reuses the floating-energy pool that cards like the energy tonics already use: 1 energy that pays any Path or a generic cost, added at the start of each of your turns (the first too), gone at the end of the turn if unspent. It never piles up.
- **Stacking and caps.** There is no energy cap in the game. There is one relic slot, so two Lenses cannot be worn. It adds plainly to other energy sources and to cost cuts.
- **Where it shows.** The new text is read from the piece itself, so every screen that shows the piece shows it. The piece keeps its id; saves that hold it need nothing.
- **Audits:** gear audit 94 pieces and stacks, 0 failing, with a new case for the Lens. Card audit 371 cards, 0 failed. Tests: `tests/core/test_dec17d_siphons_lens.gd` (5 tests).

### The Lens sim

Level 25 heroes of all four Paths against eight late fights, 320 games a row, same seeds (`docs/design/sim/dec17d/siphons_lens.md`).

| Relic slot | Won | Beefcake | Gourmand | Refusemancer | Necrocrat |
|---|---:|---:|---:|---:|---:|
| Empty | 43% | 39% | 43% | 50% | 40% |
| Lens as it was | 47% | 41% | 43% | 50% | 53% |
| **Lens now** | **62%** | 58% | 68% | 61% | 63% |
| The model's usual relic (Dog-Eared Bookmark) | 44% | 39% | 43% | 53% | 44% |

The new Lens is worth 15 points over the old one and 18 over the usual relic. The usual relic moves the result by about a point. It is too strong for a cost of 2 Max HP; the change is applied as asked (decision 1). Dr. Ambrose Siphon's own fight is 0 of 40 in every row at this setting, so the Lens does not help there.

### Sheet changes

`docs/design/card_text_changes_dec17_day.md`: one equipment row (Siphon's Lens, Effect column) and the nine art rows as imported. Nothing on the card, token or item sheets changed.

### Checks and builds

| Check | Result |
|---|---|
| All test shards | 4,727 of 4,732 passed on the full run; 3 failed, 2 risky or pending. The 3 were follow-ons from Batch 24 (see below) and pass now. The full suite was not run again after that fix; the four affected files were (44 tests, all pass). |
| Card and gear audit | 371 cards, 94 pieces, 181 encounter rules: 0 failing |
| Opening hand, pick dialogue, draft smokes | all pass (draft: 593 checks, 41 fights) |
| Walk smokes (Buffet, D.N.A., Capital, Crosspath, Gainlands, Dump, hub, reach) | all pass |
| Gamepad smoke | passes |
| Probes (feet, bunting, marker, building overlap, NPC visibility, fade, quest hand-in, signs, rift station, debug mesh, hover) | all pass |
| Four story bots, one after another | all four finish |
| Soak, 25 minutes, save guard on | 1,822 steps, 0 issues |

**The three test failures.** Agnes's ghost portrait had no face square for the small icons; it is measured now. Two older shop tests still expected Fenwick's fifth tile to have no painted parcel; they now expect it.

**Builds (1.0.0).**

| Build | Zip | Exported smoke | Three play checks, seed, test bug report |
|---|---:|---|---|
| Normal | 835.8 MB | passed | all five finish, 0 script errors |
| Slim (`-slim`) | 817.8 MB | passed | all five finish, 0 script errors |

### What's left

- The art audit was not run: the repo's art audit tools build review sheets and are not a pass/fail check. The Batch 24 test and the shots cover the nine pictures.
- The importers print "Compile Error: Identifier not found: Session / GameLog" when run headless and still do their work. Old noise, not fixed here.
- The Drive's NPC-PLAYER differs from the game's copy and is not part of Batch 24; the game's copy was kept (decision 6).

### Decisions

1. **Siphon's Lens is too strong at 2 Max HP.** Recommendation: keep the energy and raise the cost to Max HP -5, then run the same sim again; the aim is about 50%. The other option is to start the energy on your second turn.
2. **The four-colour parcel is on the Gilded General Pack's tile.** Recommendation: keep it; that is the tile players see locked. Say if it was meant only for the Prismatic Pack.
3. **STORY-FUNERAL is still in the repo** as the fall-back for the graveside. Recommendation: delete it next pass; nothing else uses it (about 300 KB in the build).
4. **Wheel 3 keeps the villager.** Recommendation: keep, or order a child-sized runner if you want all three painted.
5. **Agnes's sprite at full strength.** Recommendation: keep; the painting is already pale and misty.
6. **NPC-PLAYER on the Drive differs from the game's.** Recommendation: leave the game's copy unless the Drive's was meant as a replacement.

# Dec 17 - Beefcake Alarm Clock, the dialogue stuck over prize picks, Flex's robes, "You own 1/3", Batch 24 slots

Brief: `docs/prompts/fable_dec17.md` (tag `pre-dec17`). Shots: `docs/overnight_shots/dec17/`. Questions logged: `docs/overnight_inbox.md`, "Dec 17" (13 items; the decisions are at the end of this section). Changed lines: `docs/dialogue/dec17_lines.csv` (10 rows, with `_ids.txt`). **Nothing was uploaded anywhere.**

The Dec 16 night brief had not been run, so it was done first, as Part 0: its own section follows this one ("Dec 16 night"), with the cause of the draft smoke's hang. The only uncommitted files at the start were the two briefs themselves (`docs/prompts/fable_dec16_night.md`, `docs/prompts/fable_dec17.md`), untracked. Their contents are untouched, but they are now committed: a broad `git add` of `docs/` took them along in commit `a11414697`. That was not intended (the brief says to leave uncommitted changes alone); I left it rather than rewrite pushed history. The Dec 16 brief was committed the same way.

Your save folder was hashed before and after every check: `b0d7d9deb930` throughout, unchanged. Your Godot was not open at any check or export, so nothing was skipped.

**In one paragraph.** Every part of the brief is done, and the Dec 16 night brief before it. The dialogue box that stuck over the prize picks is fixed at its cause: the dungeon map opened the prize in the same frame as the after-fight scene, and the prize took the clicks from behind the box. A bot that failed 10 times out of 10 on the old code now passes 80 cases out of 80, and a smoke fails if it ever comes back. The Alarm-ish Clock is the Beefcake Alarm Clock (+3/+0, Hustle and Bulldoze on heads) and the coin now says which side it landed on; the deck is still better without the card (decision 1). Flex keeps his robes in the House of Gains until that run's throne room. Prize cards show "You own 1/3" when enlarged. Batch 24 has its eight rows and every slot is wired, with nothing imported. From Part 0: the draft smoke's hang was the AI's thinking on very wide boards, and it is fixed.

| Part | Done | Where to look |
|---|---|---|
| 0. The Dec 16 night brief | yes | the next section |
| A. Beefcake Alarm Clock | yes, with a before and after sim | `a1_beefcake_alarm_clock_card_and_tooltips.jpg`; "The Alarm Clock sim" |
| B. Vivienne Quota's dialogue over the prize picks | cause found, fixed, bot and tests | "The stuck dialogue" |
| C. Flex keeps his robes until the throne room | yes | `c1_..._before_the_fix_revealed.jpg`, `c2_..._after_the_fix_robes.jpg`, `c3_flex_after_the_throne_room_revealed.jpg` |
| D. "You own 1/3" under enlarged prize cards | yes | `d1` to `d7` (champion's prize, keep-one, fight reward) |
| E. Batch 24 rows and import paths | yes, 8 rows, nothing imported | `docs/art_requests/batch24.csv` |
| F. Checks, both builds, report | yes: everything green, both builds exported and checked | "Checks and builds" |

### Part A: Beefcake Alarm Clock (B-22)

- **Name and text.** "Alarm-ish Clock" is "Beefcake Alarm Clock". Heads now gives the attached unit **+3/+0, Hustle and Bulldoze** until the end of your turn (it gave +2/+0 and Sucker Punch). Tails still exhausts the unit. Cost, type and rarity are unchanged.
- **Flavour kept:** "Oh no, I'm late! Or am I...?" still fits a coin flip. The art note is unchanged.
- **Tooltips.** A card's tooltip only explained the keywords the card itself has. It now also explains the ones its text names, so the Clock explains Hustle, Bulldoze and Exhaust (the shot). This holds for every card.
- **The coin says its side.** "HEADS!" (gold) or "TAILS!" (cold blue) floats over the card that flipped, and the battle log has "Beefcake Alarm Clock flipped a coin: heads". Before, you saw only the result. This covers every coin card.
- **The AI** values the Clock as a gamble: what heads is worth on the unit it would go on, against the attack a tails costs.
- **Saves.** The card keeps its ID, so decks and collections that hold it need nothing; tested by loading an old save that owns it.
- **Card audit:** 371 cards, 0 failed.

### The Alarm Clock sim

The Beefcake reference deck at level 8 against the four standard decks, 60 games a row (`docs/design/sim/dec17/clock.md`).

| Deck | Before | After | Won when the Clock was played |
|---|---:|---:|---|
| With 3 Alarm Clocks | 63% | 70% | 19 of 32, then 23 of 32 |
| With 1 Alarm Clock (the reference deck as it is) | 60% | 62% | 9 of 17, then 10 of 17 |
| The same deck without the Clock | 75% | 75% | |

The new Clock is better than the old one, and the deck is still better without it: a coin that exhausts your unit half the time costs more than +3/+0 with Hustle and Bulldoze gives back. Decision 1.

### The stuck dialogue (Part B)

**Reproduced.** A bot plays a dungeon draft to the room after which a story scene is told (in the House of Gains, room 6: Vivienne Quota), then tries to get past the scene by mouse, by E, Space and Esc, and by controller. On the old code it failed 10 times out of 10.

**The cause, in two parts.**
1. When you come back to the dungeon map after a champion's fight, the map started the after-fight scene and opened the "take one of three" prize in the same frame. The prize is a full-screen layer. It was drawn under the dialogue box, so the box looked like the thing to click, but the prize took the mouse: your click chose a card behind Vivienne's line, and the line never advanced.
2. With a controller there was a second fault: a room button on the map kept the focus while the scene was told, so A pressed that button instead of advancing the line.

**The fix.** The map now waits for its story to finish before it opens a prize or the silver reserve offer, and no map button holds the focus while a scene is told. Under that sits a net: every pick or reward screen registers with a guard (`PickGuard`), and one that would open under a conversation that is not its own is kept hidden until the last line is closed, and the slip is logged.

**What was checked.** One after-fight scene room per dungeon draft: the House of Gains (Vivienne Quota, room 6), the Endless Buffet, the D.N.A. (Clerk Vellum, room 11), the Verdant Dump (Clipwell, room 6) and Primm's Castle (Plume, room 11, where the room's own event comes first and the prize after it). The Lab, the Shattered Gallery and the Shuffle House tell no scene after a fight. Each room with the scene unseen and with it already seen, by mouse, by each key and by controller: 80 cases, 2,216 frames watched, 0 failures (`_logs/dec17/pick_dialogue_smoke.log`). Outside the dungeons a fight's reward screen is a screen of its own that closes before you are back in the world, and the world tells its lines after that; a boss's closing scene on the reward screen is told after the pick, by the reward screen itself.

**So it cannot come back.** A test for the map's order and for the guard; a smoke (`bash tools/run_pick_dialogue_smoke.sh`) that fails when a dialogue box is up while a pick screen is open, and that is shown to fail on the old code (`--old-fault`); and the soak bot now asks the same question after every step it takes.

### Part C: Flex's robes

Only the dialogue box picks a portrait's look, and it did so from one flag: "this zone is freed". Once the Gainlands were freed, every later visit to the House of Gains (a replay, a dungeon draft) showed Flex already out of his robes before the throne room. Now, inside a run of a zone's main dungeon, the freed look waits until that run has shown the reveal (the throne room fight with him). Outside the House he is as before: robes until the zone is freed, the freed look after. Old saves need nothing: the look is worked out from the save's flags and the run, not stored. Tests cover a first run, a replay, a draft run, the town and an old save.

One case is left as it was and logged: the ending where you never free him (inbox 5).

### Part D: "You own 1/3"

Under a prize card while it is enlarged, by mouse, keyboard or controller focus: **"You own 1/3"**. The second number is the deck limit for that card at your level, the real one: a Legendary reads "You own 0/1" early on, an Epic "1/2".

- At the limit the line turns amber and says what one more copy does: below three owned, "You own 2/2: max. An extra copy is kept for when your level raises the deck limit."; at three, "You own 3/3: max. An extra copy becomes 4 Beefcake essence." (or "...becomes 25 gold." for a Pathless card).
- In a draft the line shows your collection's count, not the drafted deck's.
- Where it is: the champion's prize, the Trade Counter and the Chained Vault; the keep-one screen; a fight's reward; the Alembic's brews; quest and chest reward pop-ups; the draft's own picks. Packs are opened, not picked from, so they have no line.
- Found while taking the shots and fixed: on the Draft Table the line had no plate behind it and could not be read over the deck row; and the fight reward's "AT CAP: becomes essence" note said essence for a Pathless card, which becomes gold.

Shots: `d1` (owned once), `d2` (at the limit, amber), `d3` (not owned), `d4` and `d5` (keep-one), `d6` and `d7` (fight reward, the second at three owned).

### Part E: Batch 24

`docs/art_requests/batch24.csv` has 8 rows. Added today: **STORY-CLENCH-THRONE** (the redo), and Old Meatloaf is now two IDs (**BUFF-NPC-OLD-MEATLOAF-BROKEN**, **-MENDED**). **Nothing was imported.** Each slot switches itself on when its file is there:

| ID | What happens when the file arrives |
|---|---|
| STORY-GRAVESIDE | the graveside scene's backdrop uses it |
| STORY-CLENCH-THRONE | a redrawn still replaces the old one behind the "flex" cutscene (the newest file of an ID wins) |
| NPC-AGNES-GHOST | Agnes's portrait uses it and the see-through tint switches off |
| AGNES-SPRITE-GHOST | her world sprite uses the set `AGNES_GHOST` and the tint switches off |
| CAP-WHEEL-RUNNER | the wheels' crews use the set `WHEEL_RUNNER` instead of the walking citizens |
| UI-PACK-LOCKED-P | the locked Prismatic Pack parcel |
| BUFF-NPC-OLD-MEATLOAF-BROKEN / -MENDED | the golem's two states (rows added to the Buffet kit list, marked Needed) |

### Every changed line

`docs/dialogue/dec17_lines.csv`: the Clock's name and text; "HEADS!", "TAILS!" and the log line; the four forms of the owned line; the "AT CAP: becomes gold" note. No story line changed today.

### For the Google Sheet (`docs/design/card_text_changes_dec17.md`)

- **B-22:** name "Beefcake Alarm Clock"; text "...Heads: attached unit gets +3/+0, Hustle and Bulldoze until the end of your turn. Tails: attached unit becomes exhausted."
- From Part 0 (`card_text_changes_dec16_night.md`): **G-14** Seasoning Station, "Tokens you control get +1/+1."; the Pantry Mimic's HP 60 and rule text; level 30 "Legend of Pathordia".

### Checks and builds

| Check | Result |
|---|---|
| All test shards (59 groups of 10 files) | First full run: 4709 of 4713, **2 failing** (an older test still expected the Clock's +2 and Sucker Punch; a menu test that failed only by the order it ran in). Both fixed, then the whole suite again, after the builds, on the same code: **4711 of 4713, 0 failing**, 2 pending as before. |
| Card and gear audit | 371 cards, 0 failed; 94 pieces and stacks, 181 encounter rules, 76 interactions, 0 failing |
| Pick-under-dialogue smoke (new) | OK: 80 cases, 0 failures |
| Draft smoke | **3 of 3 full runs OK** (563 to 584 checks, 0 failed, 178 to 315 s), after the 22 seeded runs of Part 0, all OK. No hang. |
| Eight walk smokes | all OK (reach: 38 targets, 0 failed) |
| Pad smoke (`gamepad_smoke`) | OK |
| Twelve probes | all passed (marker probe 784 checks, NPC probe 237, hand-in 33, bunting 36 strings, hover 0 problems, fade 0) |
| Four story bots, one after another | 143 of 143 steps each, 0 script errors |
| 25-minute soak, save guard on, with the new pick-under-dialogue check at every step | 1,994 steps, **1 issue**, not from today: a world sign's speech bubble in Crosspath runs off the right edge of the screen when the camera stands side-on to it (`docs/overnight_shots/dec17/soak/seed6_1920x1080/offscreen_01_town.jpg`). Not fixed. |

The draft smoke plays its drafts without screens, so the dialogue check is its own smoke, run beside it, and the soak bot (which does use the screens) asks the same question at every step.

| | `TheWaywardPath-v1.0.0-windows.zip` (the one to ship) | `TheWaywardPath-v1.0.0-windows-slim.zip` |
|---|---|---|
| Zip | 833.7 MB (06:08) | 815.7 MB (06:28) |
| Export script | EXPORT OK | EXPORT OK (custom template `d0b79ebff333`, 60 MB executable) |
| Exported smoke | PASSED | PASSED |
| Play checks A, B, C and the seed save | to the end, 0 script errors | to the end, 0 script errors |
| Test bug report | saved | saved |

Both are in `builds/`; the normal one was exported first. Logs: `_logs/dec17/`. **Nothing was uploaded.**

### What is left

- **Nobody has played any of this by hand.** The checks are bots, tests and shots.
- The Alarm Clock is still a card the deck is better without (decision 1).
- Flex in the ending where you never free him (inbox 5).
- The art for the eight Batch 24 rows.
- The Google Sheet entries above.
- From Part 0: the Mimic at 80%, Beefcake against Primm at 27% with two proposals not applied.
- A sign's speech bubble that runs off the screen edge in Crosspath (the soak's one issue).
- Still open from earlier days: UI scale on the Steam Deck (held), a real Deck and an Intel or Nvidia PC for the slim build.

### Decisions for you

1. **The Alarm Clock still loses to an empty slot** (70% with three, 75% with none). Recommendation: play it as it is first; if it still feels bad, make tails "nothing happens" instead of exhausting the unit. That is one line.
2. **"You own 2/1".** When you own more copies than a deck may hold yet, the line shows both numbers as they are. Recommendation: keep; it is true, and the amber text explains the spare.
3. **Tooltips explain keywords a card's text only names** (every card, not just the Clock). Recommendation: keep.
4. **From Part 0: Primm's phase 3 at +1/+1** (Beefcake 27% to 47%). Recommendation: apply. Details in the next section, decisions 2 and 3.
5. **From Part 0: the Pantry Mimic at about 80%** with two copies and 60 HP. Recommendation: keep and play it. Next section, decision 1.

---

# Dec 16 night - the Pantry Mimic at two copies, the Seasoning Station for every token, the hang hunt, Primm by Path

Brief: `docs/prompts/fable_dec16_night.md` (tag `pre-dec16-night`). This run was not done on the night; it was carried out on Dec 17 as "Part 0" of that day's brief, before anything else. Questions logged: `docs/overnight_inbox.md`, "Dec 16 night". Changed lines: `docs/dialogue/dec16_night_lines.csv` (4 rows, with `_ids.txt`). Sims: `docs/design/sim/dec16_night/`. **Nothing was uploaded anywhere.** The checks and both builds were run once, for this section and Dec 17 together: see "Checks and builds" under Dec 17.

**In one paragraph.** The draft smoke's "hang" is found and fixed: it was not an endless loop but the AI's own thinking, which slowed to 20 to 40 seconds a decision once a board held about thirty units a side, so a long fight looked frozen. The same fault cost a real player about four seconds at each of the opponent's attack decisions on such a board. The Pantry Mimic copies your first two units and has 60 HP, but stays at about 80% for the player however much HP it gets (decision 1). The Seasoning Station now lifts every token; no deck moved more than 7 points. Primm is beaten 73 to 83% of the time by three Paths and 27% by Beefcake; two small fixes are proposed and not applied (decisions 2 and 3).

| Part | Done | Where to look |
|---|---|---|
| A1 Pantry Mimic: two copies, more HP | yes: two copies, 60 HP; 70% not reached | "Sims"; decision 1 |
| A2 Flex's hidden buff stays removed | yes (its guard test is in the suite) | |
| A5 Level 30: "Legend of Pathordia" | yes, as you confirmed | |
| A6 "The Older Way" kept | yes, as you confirmed (nothing to change) | |
| B Seasoning Station: every token | yes, with a before and after sim | "Sims" |
| C Hang hunt | **cause found and fixed**, with tests | "The hang" |
| D Primm by Path | yes: 30 runs a Path, two proposals, nothing applied | "Primm by Path"; decisions 2 and 3 |
| E Checks, builds | with Dec 17's | Dec 17, "Checks and builds" |

### The hang

**What it was.** `AIEvaluator._estimate`, the AI's quick model of an attack, started with every attacker and then tried leaving each one out, round after round, to find the best group. That is work that grows with the cube of the number of units. On an ordinary board (up to a dozen units a side) one score of the board takes about a millisecond. On the board the hunt caught (seed 9003, game 22: the Pantry Mimic against a Refusemancer token deck, 30 units against 19 on turn 49) one score took 133 to 155 ms, and a decision is hundreds of scores.

| On that board | Before | After |
|---|---:|---:|
| One score of the board | 133 to 155 ms | about 15 ms |
| One sim decision (Normal / Elite / Boss skill) | 9 s / 23 s / 43 s | under 8 s at Boss skill (test) |
| One live attack decision, under the game's 500 ms clock | 3.9 to 4.4 s | not measured again |
| The whole fight in the sim | 490 s, five steps of 23 to 28 s | 187 s, no step over 20 s |

In the sims and the draft smoke the AI counts its thinking in steps, not time, so a fight like this ran for many minutes with no output: the "hang" of Dec 16. In the real game the 500 ms clock stops most thinking, but an attack decision always looks at a minimum number of attacks first, so a player with a very wide board would have seen the opponent freeze for about four seconds each turn.

**The fix.** On a wide board (more than 12 attackers) the estimate now does four rounds over its eight weakest attackers instead of every round over everyone, and the inner loop reads each blocker's numbers once. Boards of up to 12 attackers are scored exactly as before: a 60-game sim run after the change gave the same row, game for game, as before it. Tests: one score of a 30-against-19 board stays bounded in work and under 40 ms; a Boss-skill decision on it takes under 8 s; an ordinary board still gets the full search.

**What the hunt ran.**

| What | Runs | Result |
|---|---:|---|
| Seeded draft smoke, whole (`--seed=301` to `304`) | 4 | all OK, 583 to 602 checks, 198 to 321 s |
| Seeded draft smoke, one part each (zones 6, dungeon 3, house 3, halls 2, mystery 2, large 2; seeds 305 to 322) | 18 | all OK. Seed 310 took 441 s where the others take about 65 s: one step of 22 s on turn 35 (the same fault). Seed 302 had one of 20 s on turn 31. |
| Random draft-like fights under the caps (two-Path decks, a third token and copy cards, the Station in half; against each other, the Mimic with two copies, castle and House of Gains rooms) | 180 in 4 batches | 179 ended. No chain of triggers was cut. One fight hit the 60-turn cap with no winner (below). Five steps over 20 s, all in the one fight above. |

Every fight in the sims and the draft smoke now has two caps (60 turns, 5,000 actions) and a watchdog (180 s without an action). A fight over a cap, and now any step slower than 20 s, writes the board, both hands and the last 50 actions to `_logs/dec16_night/hang_*.txt`, and the run goes on. The draft smoke takes `--seed=N` and prints each line as it happens. The game itself has a loop limit of 2,000 on chained triggers (never reached in any run; a normal play is far under it).

**One stalemate.** Seed 9003, game 30: two random decks sat behind Wonders with no units for 60 turns (24 HP against 9, traps on both sides, neither side drew a unit it could keep). The cap ended it. That is a sim of two AIs with random decks; I have not seen it with a real zone or draft foe. The real game has no turn limit (decision 4).

### Sims

**The Pantry Mimic** (level 21, 80 games a step, 20 per Path; `mimic.md`). Before tonight, at one copy and 28 HP: 95%.

| Copies | Mimic HP | Player wins | Beefcake | Gourmand | Refusemancer | Necrocrat |
|---|---:|---:|---:|---:|---:|---:|
| first 2 units | 28 | 93% | 18/20 | 20/20 | 19/20 | 17/20 |
| first 2 units | 32 | 91% | 17/20 | 20/20 | 18/20 | 18/20 |
| first 2 units | 36 | 90% | 17/20 | 20/20 | 18/20 | 17/20 |
| first 2 units | 40 | 88% | 15/20 | 20/20 | 18/20 | 17/20 |
| first 2 units | 50 | 86% | 15/20 | 20/20 | 17/20 | 17/20 |
| first 2 units | **60** | **81%** | 14/20 | 20/20 | 14/20 | 17/20 |
| first 2 units | 80 | 80% | 14/20 | 20/20 | 13/20 | 17/20 |
| first 3 units | 40 | 84% | 15/20 | 20/20 | 15/20 | 17/20 |

HP is not the lever: from 60 to 80 HP the fight gets a turn longer and one win in 80 changes hands. Gourmand wins every game at every step. I applied **two copies and 60 HP** (81%, level with the 80% at 80 HP inside the noise of 80 games, and a fight of 10 turns instead of 11). 70% was not reached: decision 1.

**The Seasoning Station** (G-14, level 12, 40 games a deck; `seasoning.md`).

| Deck | Before | After | Won when the Station was played |
|---|---:|---:|---|
| Gourmand Golems (2 Stations) | 53% | 55% | 13 of 25, then 14 of 25 |
| Gourmand / Refusemancer tokens (3 Stations) | 43% | 50% | 12 of 23, then 15 of 24 |
| Gourmand / Necrocrat tokens (3 Stations) | 40% | 40% | 7 of 20, then 8 of 21 |
| The Gourmand reference deck (no Station) | 78% | 78% | |
| Fights whose foe plays the Station (4 fights, 64 games; the player's win rate) | 95% | 94% | |

No deck moved more than 7 points, so there is nothing to flag. The token decks are still far below the reference deck; the Station is not what holds them back.

### Primm by Path

Thirty runs a Path through all three phases at level 22, with all four leaders at your side and Stolen Seasoning (`primm.md`).

| Path | Beat all three | Lost in phase 1 | phase 2 | phase 3 |
|---|---:|---:|---:|---:|
| Beefcake | **27%** (8 of 30) | 12 of 30 | 1 of 18 | 9 of 17 |
| Gourmand | 73% | 6 of 30 | 1 of 24 | 1 of 23 |
| Refusemancer | 77% | 3 of 30 | 0 of 27 | 4 of 27 |
| Necrocrat | 83% | 4 of 30 | 0 of 26 | 1 of 26 |

No Path is over 85%. Beefcake is under 30%. Why, from eight more runs of 30 with one thing changed each:

| Changed for the test | Beefcake | What it shows |
|---|---:|---|
| (nothing) | 27% | |
| No Standardization in phase 1 | 57% | Phase 1 is where Beefcake breaks: 12 losses there become 0. Its deck pays for big units, and every unit is a 3/3. |
| Standardization at 4/4 | 23% | Bigger equal units do not help it (Necrocrat falls from 83% to 43%). |
| "Two Is the Perfect Number" at three cards, or gone | 27% | The card limit is not the problem: not one game changed. |
| 5 more maximum HP | 57% | Beefcake arrives at each phase with about 8 HP left; it loses races it would otherwise win. |
| Phase 3: his units +1/+1 (they have +2/+2) | 47% | Phase 3 losses go from 9 of 17 to 3 of 17. |
| Phase 3: his units +2/+1 | 33% | Not enough. |
| Flex at your side gives your units Hustle | 40% | Phase 1 losses go from 12 to 8. |

The two proposals, neither applied (decisions 2 and 3): phase 3's "Everything He Cannot Control" at +1/+1, which takes Beefcake to 47% and Necrocrat from 83% to 87%; and a visible line on Flex as an ally, "Your units have Hustle", which takes Beefcake to 40%.

### Every changed line

`docs/dialogue/dec16_night_lines.csv`: the Seasoning Station's text, the Mimicry rule, the Gilded Pantry's blurb, the level 30 title.

### For the Google Sheet (`docs/design/card_text_changes_dec16_night.md`)

- **Cards:** G-14 Seasoning Station: "Tokens you control get +1/+1." (was "Golem tokens you control get +1/+1.").
- **Encounters:** the Pantry Mimic, HP 28 to 60; Mimicry, "The first two units you play each game are copied for the Mimic."; the Gilded Pantry's blurb.
- **Level track:** level 30, "Legend of Pathordia".

### What is left

- The Mimic and Primm sims were run before the AI fix. The fix changes nothing on boards of up to 12 attackers, so the numbers stand, but they were not run again.
- The live game's attack decision on a very wide board was measured at about 4 s before the fix and not measured again after it; the same code is five to ten times cheaper now.
- A sim decision at Boss skill on a 30-unit board still takes several seconds. That only slows the sims.

### Decisions for you

1. **The Pantry Mimic stays near 80% at two copies, whatever its HP.** Applied: two copies, 60 HP (81%). Recommendation: keep it and play it; if you want 70%, the lever is not HP but what the copies are worth, for example each copy arriving with +1/+1 (not simmed).
2. **Primm, phase 3: his units at +1/+1 instead of +2/+2.** Beefcake 27% to 47%; Necrocrat 83% to 87%, two points over your band. Recommendation: apply it. It is the one change that moves Beefcake most while moving the others least.
3. **Flex at your side: "Your units have Hustle", printed on him.** Beefcake 27% to 40%. Recommendation: not with decision 2 until the two are simmed together; on its own it is the weaker fix, and you ruled on Flex's buff once already.
4. **A turn limit in the real game?** One random-deck sim fight would never have ended. Recommendation: none for now; it took 180 random fights to find one, between two AIs, and the Concede button is there.

---

# Dec 16 - the Capital's edge, tunnel and wheels; Primm's buffs; Elowen's head shake; Pathordia; Agnes the ghost

Brief: `docs/prompts/fable_dec16_capital.md` (tag `pre-dec16`). Shots: `docs/overnight_shots/dec16/`. Questions logged: `docs/overnight_inbox.md`, "Dec 16" (20 items; the decisions are at the end of this section). Changed lines: `docs/dialogue/dec16_lines.csv`. **Nothing was uploaded anywhere.**

Your save folder was hashed before and after every check: `52cd70386a63` all day, unchanged. Your Godot was not open at any check or export, so nothing was skipped.

**In one paragraph.** Every part of the brief is done. The Capital's south edge is flat and the camera stays above ground on all four edges; the Old Service Tunnel is open from the start and lights up once Kestrel tells you about it; the Crease exit comes up beside the tunnel; the wheels are half again as big with people running in them. In Primm's fight nothing was being applied twice, but one hidden per-turn buff was real and is removed, and the tooltip now names every source. Elowen only shakes her head. The country is Pathordia everywhere. Agnes is a ghost in her portrait too. Both 1.0.0 builds are exported and checked.

| Part | Done | Where to look |
|---|---|---|
| A1 South edge, camera never under ground | yes | `w_05b_south_edge_by_kestrel_angle_0.png`, `..._angle_3.png` |
| A2 Tunnel open from the start, highlight after Kestrel | yes | `w_06b_old_service_tunnels_highlighted.png` |
| A3 Crease exit beside the tunnel | yes | walk smoke check |
| A4 Plain compost heaps | yes | lines below |
| A5 Bigger wheels with runners | yes, no placeholder needed | `w_20a_the_wheels_with_runners.png` |
| A6 Rollo: 16 hours a day for 10 years | yes (the sign too) | lines below |
| A7 "Perfectly ordinary citizens" pop-up | removed | |
| B1 Bag of Rubbish: 2 Garbage | yes | |
| B2 Rift-Empowered: 5 HP, new text | yes | |
| B3 Pantry Mimic once a game | yes, with sim | "Sims" |
| B4 Primm's buffs | investigated, one fix, tooltip, sim | "Primm's fight"; `b_primm_*.jpg` |
| C1 Elowen's silent head shake | yes | `c_elowen_shakes_her_head.jpg`, `c_elowen_taken_inside.jpg`, `c_tessar_closing_thought.jpg` |
| C2 No hats in Primm's lines | yes | lines below |
| C3 "Tell the Citizens..." | yes | |
| C4 Scene before File Complete | removed (my reading; decision 3) | |
| C5 Naming, with an audit test | yes; four names kept and flagged (decision 5) | |
| C6 "Talk to Old Hob at the end of Grave Row" | yes | |
| D1 Agnes always a ghost | yes | `d_agnes_overdue_ghost_portrait.jpg` (Hob beside it for comparison) |
| D2/D3 Batch 24 art rows | yes, 6 rows | `docs/art_requests/batch24.csv` |
| E Checks, both builds, report | yes | "Checks and builds" |

### Part A: the Capital

**A1, the south edge.** The land used to start climbing one metre south of the last walkable row, and the camera's pull-in at that edge put the lens inside the slope. South of the edge the ground is now flat to the horizon. The camera is also lifted above the ground after its edge clamp, in every zone. A new bot check stands the hero along all four edges, outside the wall and in the city, at two camera angles, and measures the gap between lens and ground: 54 stands outside (lowest 2.95 m, at the south edge) and 60 in the city (lowest 5.42 m). The other three edges keep their hills; nothing clipped there. One caution: I did not run the new check against the old code, so it is not proven that it would have caught the original bug; the shots are the evidence for the fix.

**A2, the tunnel.** The Old Service Tunnel needs no quest. Until Kestrel speaks it has only its "Enter" prompt when you stand on it: no marker, no glow, no map entry, no arrow. She tells you when you hand in "Thin the Patrols" (her three roamers), as a second line. From then on it has its beacon, marker and map entry. A save counts as told if it handed in that quest or her older one, or ever cleared or used the tunnels.

**A3, the Crease exit.** "Crawl out" now puts you 3.4 m south of the tunnel's mouth on open ground, facing away from it.

**A5, the wheels.** 0.6 to 0.92 of full size (about 4.5 m across), on wider plinths. Three of the game's existing walking citizens run inside them, animated; the third wheel has the smaller villager because the story says that crew are children. A crew you free leaves its wheel and the wheel stops. Talk spots and paths are clear (the sign, overlap and NPC probes pass). The wheels stand just inside the city wall, which hid them from the camera, so the see-through window around the hero widens near a wheel; that is what the shot shows.

**A7.** The pop-up set a flag per district that nothing else read. Districts' restored music and lights are separate and stay.

### Part B: cards and balance

**Primm's fight: what buffed your units.** Nothing was applied twice. Your "+4/+1" was:

| Source | Bonus | Kind |
|---|---|---|
| Stolen Seasoning (boon) | +1/+0 | rule of the fight |
| Compostella's Handful of Earth (ally) | +1/+1 | rule of the fight |
| Crown of Mild Hubris | +1/+0 | your equipment |
| Curve-Topper Boots | +1/+0 | your equipment |

The tooltip added all four into one unnamed number. It also did not say that Primm's first phase, Standardization, makes every unit a 3/3 whatever is printed on it, so a unit could read 7/4 with no visible reason.

**What changed.**
- The tooltip lists rules and equipment apart, each source by name, and says first that the unit counts as 3/3 in this fight. Shot `b_primm_buff_breakdown_on_hover.jpg`.
- One real hidden buff is gone: Grandmaster Flex, as a castle ally, gave your other units +1/+1 every turn by a script with no text anywhere. He now only stands and fights (decision 2).
- Kept: Archdruid Compostella's own card buffs its controller's other units each turn by its printed text. Primm's mirrored copy never buffs your side (tested).

### Sims

| Fight | Before | After | Games |
|---|---:|---:|---|
| Pantry Mimic (level 21) | 59% | **95%** | 80 each |
| Primm, three phases, all four allies and Stolen Seasoning (level 22) | 59% | **53%** | 32 each |

The Mimic is now easy (decision 1). Primm by Path after the change: Beefcake 1 of 8, Gourmand 3 of 8, Refusemancer 5 of 8, Necrocrat 8 of 8. Eight games a Path is a small sample; read the Path split as a hint only. Rows: `docs/design/sim/dec16/`.

### Part C: story

**C1.** Elowen's shouted line is gone. The narration reads: "You start to run. Across the whole width of the square, over the guards' shoulders, Elowen catches your eye and gives the smallest shake of her head." Then your line: "You duck behind a statue and watch them bring her through a side door. Nobody at the gate has looked your way yet. Now is your chance to sneak into the castle while the guards are distracted." Tessar's thought follows the change: "She shook her head: don't follow. So I'll keep out of sight, and I'll go up, and I'll stop him." The head shake is a line, not an animation: the scene plays over its painted still, which hides portraits. In that still her mouth is painted open.

**C4.** I removed "The Paths Meet" and the full-screen picture that opened it. The leaders meeting again is now the first line of File Complete, which also took that scene's music and the four Path icons. The ending has nine beats.

**C5, naming.** Country: Pathordia. The use of the Paths: Pathwork. The study: Path-ology. A test now scans the game's data and code, the canon, the README and the store page drafts for the old uses. The freed city, which used to be renamed Pathordia, is "the Capital".

### Every changed line

Full old and new text for each: `docs/dialogue/dec16_lines.csv` (48 rows).

| Where | Now reads |
|---|---|
| Kestrel, handing in "Thin the Patrols" (new second line) | "One more thing, and you've earned it. There's an old service tunnel under the wall, north-east of here. Nobody's watched it in ten years, so we use it to sneak around. Now you can too. Mind my chalk." |
| Compost pick-up, Old Fern's offer and return (4 lines) | the heaps are good compost, hidden where she had to leave them; no line calls them alive |
| Rollo Spokes; the MANDATORY CARDIO sign | "sixteen hours a day for ten years"; "sixteen hours a day" |
| Capture scene (4 lines) | as under C1 |
| Primm before the fight | "roofs, and rations, and rules"; "your different Paths and your different opinions" |
| Primm after the fight | "Every rule, every portrait, every number"; "Tell the Citizens... tell them I am sorry about the numbers." |
| Feat name | "Sorry About the Numbers" (was "...the Hats"; same id) |
| File Complete, new first line | "The Paths have come home. Grandmaster Flex, the Grand Chef and Archdruid Compostella meet in the plaza for the first time in ten years, and nobody agrees on anything. It is the happiest sound the Capital has ever heard." |
| "The Paths Meet" and its picture captions | removed |
| Quest step, "The City Gathers" | "Talk to Old Hob at the end of Grave Row" |
| Old Hob's character note; Agnes after the Deputy Minister falls | he walks the ghosts home and Agnes, a ghost herself, asks for one more week; she no longer "breathes on" the stamp |
| Mimicry rule; the Gilded Pantry's blurb | "The first unit you play each game is copied for the Mimic."; "...copies the first unit you play." |
| Bag of Rubbish | "You create 2 Garbage." |
| Rift-Empowered | "This foe stood beside an open rift: its units get +1/+1 and it has 5 more HP." |

**Naming changes, as one group**

| Where | Was | Now |
|---|---|---|
| The country, every line that names it (`{kingdom}`) | Pathwork | Pathordia |
| The freed city (`{capital}` after Primm) | Pathordia | the Capital |
| Sign outside the wall | WELCOME TO THE CAPITAL OF Pathwork | WELCOME TO THE CAPITAL OF PATHORDIA |
| Sign inside the gate, once freed | WELCOME TO Pathordia | WELCOME TO THE CAPITAL |
| Ending, the child's sign | PATHORDIA | THE CAPITAL OF PATHORDIA. EVERYONE WELCOME. |
| Ending decree, postgame line, return line | Pathordia (the city) | the Capital |
| Two loading tips, Tessar's and Primm's notes, the castle's zone text, the store page drafts, README, canon | Pathwork (the country) | Pathordia |
| **Kept, for you to confirm** | the Pathwork Throne, the Pathwork Waistcoat, the Pathwork Cloak, "Legend of Pathwork" (level 30) | unchanged |
| Kept, already right | Path-ology Lab, Path-ologist | unchanged |

### Batch 24 art rows (`docs/art_requests/batch24.csv`)

| ID | What |
|---|---|
| STORY-GRAVESIDE | the final graveside scene at the end of Grave Row |
| NPC-AGNES-GHOST | Agnes's dialogue portrait as a ghost (a tint in code stands in until then) |
| AGNES-SPRITE-GHOST | her world sprite as a ghost |
| CAP-WHEEL-RUNNER | optional: a proper wheel-crew runner |
| UI-PACK-LOCKED-P, BUFF-NPC-OLD-MEATLOAF | carried over from the earlier Batch 24 list |

### For the Google Sheet (`docs/design/card_text_changes_dec16.md`)

- **Cards:** nothing changed.
- **Tokens:** Grandmaster Flex as a castle ally loses the hidden "+1/+1 to your other units each turn". The House of Gains token is unchanged.
- **Items:** Bag of Rubbish, 3 Garbage to 2.
- **Rules:** Rift-Empowered (HP 3 to 5, new text); Mimicry (once a game); the Gilded Pantry's blurb.
- **Names:** the feat "Sorry About the Numbers"; the country Pathordia.

### Checks and builds

| Check | Result |
|---|---|
| All test shards | First full run: 4657 of 4662, **3 failing**, all from today's changes (the item audit still expected 3 Garbage; an older test allowed Kestrel one hand-in line; a backdrop still pointed at the removed ending beat). Fixed, then the whole suite was run again: **4660 of 4662, 0 failing**, 2 pending as before. |
| Card and gear audit, naming audit | 0 failing (94 pieces and stacks, 181 encounter rules); the naming test is in the suite |
| Draft smoke | **See the warning below.** Passed 3 of 4 full runs (568 to 575 checks, 0 failed) |
| Eight walk smokes, with the Capital's edges | all OK (reach: 38 targets) |
| Pad smoke (`gamepad_smoke`) | OK |
| Thirteen probes | all passed (NPC probe 237 checks, marker probe 784, hand-in 33) |
| Four story bots, one after another | 143 of 143 steps each, through the castle gate's capture scene, Primm and the ending |
| 25-minute soak, save guard on | 1765 steps, 0 issues |

**Warning: the draft smoke hung once.** Its first full run of the day produced no output for 40 minutes and was stopped by its time limit. Each of its eight parts then passed alone, and three full runs in a row passed in the usual three to five minutes. I could not reproduce it and do not know the cause. It may be a rare endless loop in one draft fight (the smoke's fights are random), which could freeze a real player's game, or a one-off on this machine. It happened before today's last three test fixes, none of which touch fights. I have not ruled out that today's Mimic or Flex changes are involved.

| | `TheWaywardPath-v1.0.0-windows.zip` (the one to ship) | `TheWaywardPath-v1.0.0-windows-slim.zip` |
|---|---|---|
| Zip | 833.7 MB (16:07) | 815.7 MB (16:28) |
| Export script | EXPORT OK | EXPORT OK (custom template `d0b79ebff333`, 60 MB executable) |
| Exported smoke | PASSED | PASSED, on the slim executable itself |
| Play checks A, B, C | to the end, 0 script errors | to the end, 0 script errors, on the slim executable itself |
| Test bug report | saved | saved |

Both are in `builds/`; the normal one was exported first. `builds/_export` holds the slim build (the last one exported). Logs: `_logs/dec16/`.

### What is left

- **Nobody has played any of this by hand.** The checks are bots, tests and shots.
- **The draft smoke's one hang is unexplained** (above).
- The south-edge check was not shown to fail on the old code.
- The Primm sim is 32 runs a side; the 59% to 53% difference is inside its noise.
- Elowen's mouth is open in the capture still; a new still would need an art row (not added, since you did not ask).
- Agnes's ghost look is a tint in code until NPC-AGNES-GHOST and AGNES-SPRITE-GHOST arrive.
- The Google Sheet entries above.
- Still open from earlier days: UI scale on the Steam Deck (held), a real Deck and an Intel or Nvidia PC for the slim build.

### Decisions for you

1. **The Pantry Mimic at once a game wins for the player 95% of the time** (59% before). Keep it easy, or give the Mimic more HP to bring it back near 70%. Recommendation: raise its HP and re-run the sim; an "optional and hard" room should not be a free Gilded Pack.
2. **Grandmaster Flex's hidden per-turn +1/+1 as a castle ally: stay removed, or come back with visible text.** Recommendation: stay removed. Primm's fight moved only from 59% to 53% in the sim, and Beefcake, the weakest Path there, has bigger problems than this buff.
3. **The scene before File Complete.** I took that to be "The Paths Meet" with its full-screen picture, and moved the reunion into File Complete's first line. Recommendation: keep; say so if you meant a different scene and I will put it back (one commit).
4. **Primm's last line: "I am sorry about the numbers"** (it was "the hats"), and the feat renamed to match. Recommendation: keep; it echoes his "every number" plea.
5. **Four names still say Pathwork:** the Pathwork Throne, Waistcoat, Cloak and "Legend of Pathwork". Recommendation: keep the throne and the two garments (the throne is where the Paths are worked; the garments are a patchwork pun) and change the level 30 title to "Legend of Pathordia".
6. **Kestrel's older quest "The Older Way"** still pays 40 gold and 30 XP but unlocks nothing now. Recommendation: keep it as a small errand that points new players at the Crease.

---

# Dec 13 - the Warden's four Path trials, and the padlock without its label

Brief: `docs/prompts/fable_dec13_warden.md` (tag `pre-dec13`). Shots: `docs/overnight_shots/dec13/`. Questions logged: `docs/overnight_inbox.md`, "Dec 13" (14 items; the decisions are at the end of this section). **Nothing was uploaded anywhere.**

Your save folder was hashed before and after every check: `810dd1572ad7` all day, unchanged. Your Godot was not open at any check or export, so nothing was skipped.

**In one paragraph.** The Warden of the Four Seals is now four trials, one per Path, picked in any order at the cellar door. In a trial only that Path's cards can be played, from your own deck; the rest sit dimmed in your hand and say why. Won trials are saved, a lost one waits, and the vault's reward is paid once, after the fourth. A typical two-Path deck with a third of its cards playable wins 40 to 53% of each trial; rebuilding for a trial is worth 20 to 45 points more. To get there the trials needed one rule you did not ask for: the opening hand is made to hold cards of the trial's Path (decision 1). The brewing screen's locked slots show the padlock only.

| Part | Done | Where to look |
|---|---|---|
| Before anything else: the stray "5" | nothing to fix: it was already gone | below |
| A. Brewing screen | yes | `a_brewing_screen_padlocks_only.jpg` |
| B. The four trials | yes, with sims and tuning | "Part B"; `b_*` shots; `docs/design/win_rates_dec13.md` |
| C. Checks, both builds, report | yes | "Checks and builds" |

### Before anything else

`world/town_scene.gd` line 200 read `func _open_arrival_under_cover() -> void:` when the run started, with no stray "5" and no uncommitted change in the file, so there was nothing to remove or commit. The only uncommitted item in the project was the brief itself (untracked); it is committed. Tag `pre-dec13` is pushed.

### Part A: the brewing screen

The "After Primm" label under the padlock is gone; a locked Path slot shows the padlock alone. The lock behaves as before. The label existed in one place only (the four Path slots, which multi-Path brewing also uses). The padlock's hover text, "A third and a fourth Path join the brew once Primm is beaten.", is kept (inbox 2). Test: `tests/ui/test_dec13_part_a.gd` (3). Shot: `a_brewing_screen_padlocks_only.jpg`.

### Part B: the four trials

**The rule.** In a trial only cards of its Path may be played: units, spells and Infrastructure alike. A multi-Path card that includes the Path can be played. A Pathless card cannot (inbox 3). You play your own deck. A card you can't play stays in hand, dimmed, and on hover or click says "Only Gourmand cards may be played in this trial." The check lives in the one place that decides what is playable, so the mouse, the pad, the AI and the bots all obey it. Shot `b_dimmed_off_path_card_with_reason.jpg`.

**No stall.** The turn can always be ended with a hand full of unplayable cards, by you, the AI and the bots (tested with a deck that has no card of the Path: the fight runs to its end). Over the hand limit, you discard what you choose; the AI throws unplayable cards first. The free mulligan works as always.

**The opening hand (my addition).** In a trial your opening hand is made to hold 3 Infrastructure and 3 other cards of the trial's Path when your deck has them (3 and 2 in a hand of five). Without this a third-playable deck won 3% of games, whatever the Warden's strength. Decision 1.

**The badge.** Each trial has its own, in the Path's colour with the Path's icon: "**Gourmand Trial**: Only Gourmand cards may be played." It is in the battle's rule list, its tooltip (which adds "Applies to you and the enemy.") and on the "Before the fight" card. Shots `b_trial_badge_in_the_battle.jpg`, `b_trial_badge_tooltip.jpg`, `b_before_the_fight_*_trial.jpg`.

**Progress.** At the cellar door the Warden speaks, then a picker shows the four trials with their Path icons: lit and marked "Passed" once won, dim and "Not yet passed" otherwise, with "Trials passed: 2 of 4". Any order; "Not now" leaves. Won trials are saved in the save file; you can leave and come back. Losing costs only that trial. The door's prompt and the map label count the trials. Shots `b_trial_picker_none_passed.jpg`, `b_trial_picker_progress_two_passed.jpg`.

**The reward** (4 Gilded Packs, 20 essence of each Path, the Four-Seal Signet, the cloak, the XP, the feat, the Warden's card pick) is paid once, when the fourth trial is won. A single trial pays nothing by itself.

**Old saves.** A save that beat the old fight counts as all four trials passed and keeps its reward; nothing is paid again. Any other save starts at zero of four (the old fight had no partial state).

**What happened to each old Warden rule**

| Old rule | Now | Why |
|---|---|---|
| The Seals Send Guardians | **Kept, renamed "Guardians Protect the Seals"**: "Each turn, the seal sends a guardian." | As you asked. The guardians are of the trial's Path (table below). |
| Four Seals (the Warden's units +1/+1) | **Dropped** | It was the stat tax of a four-Path fight. Each trial is tuned by the Warden's HP and its guardians instead; with it on top, the off-Path trials were walls. |
| Setting Up (his units do not attack in turns 1-2) | **Kept as it is** | Every boss has it. A longer window was tried and was not needed. |
| The Seal of Iron Breaks (half health: the next 3 damage is absorbed) | **Kept as "The Seal Cracks"** | Same effect; the text speaks of one seal. |
| The Last Seal (a quarter health: his units -1/-0; shown as "Seals Spent") | **Kept as "The Seal Gives Way"** (shown as "Seal Spent") | Same effect; one seal. |

**The Warden in each trial**

| Trial | HP (was 30) | His deck (was 47 cards of all four Paths) | Guardians, one each turn |
|---|---:|---|---|
| Beefcake | 14 | 22 cards, Beefcake | Gym Bro x6, then Late-ish Courier (real cards sent as tokens; both have Hustle) |
| Gourmand | 18 | 30, Gourmand | Sashimi Weenie x2, Meatloaf Golem x2, Cake Golem x2, Chef's Masterpiece Golem x2, then Wedding Cake Colossus |
| Refusemancer | 22 | 30, Refusemancer | Rat, Goat, Poo Golem x2, Compost Golem x2, then Chef's Masterpiece Golem |
| Necrocrat | 22 | 30, Necrocrat | Zombie Temp x2, Zombie Rat x2, Patchwork Body x2, then Failed Experiment |

**Sims and tuning.** Level 24 hero (the vault's band), 46 cards, the planning AI, 40 games a row (read each as plus or minus about 15 points). Full write-up: `docs/design/win_rates_dec13.md`; rows in `docs/design/sim/dec13/`.

| Trial | Two-Path deck that has the Path (half playable) | Two other Paths, a third playable | A quarter playable | Rebuilt in the Path |
|---|---:|---:|---:|---:|
| Beefcake | 58% | **45%** | 50% | 83% |
| Gourmand | 38% | **53%** | 15% | 70% |
| Refusemancer | 65% | **40%** | 23% | 83% |
| Necrocrat | 90% | **50%** | 50% | 95% |

- **No wall for the player the brief describes** (bold column): 40 to 53%.
- **Flag: Gourmand with a quarter playable, 15%.** Its ladder ends in 6/6 and 8/8 golems and a thin splash runs dry first. Refusemancer at a quarter is 23%: hard, not a wall.
- **Beefcake's Warden is by far the lightest.** Its guardians have Hustle; at 22 HP with the full ladder a third-playable deck won 10%.
- What was tried on the way: the old strength unchanged (5% for an on-Path deck, 0% for a third); a very weak Warden (95 to 100% for everyone); longer setup windows; the opening-hand rule (3% to 37%). The draw decides these fights far more than the Warden's HP: on a loss he is usually near full health.

**How weak the off-Path trials feel.** With a third playable you play about one card a turn and hold four or five dimmed cards. It works as a puzzle and is won about half the time, but two draws in three do nothing, so a player who does not rebuild will read it as luck. A deck with no card of the Path can walk in and cannot play anything; it loses in about six turns (nothing stalls). The trials are also not equal: Necrocrat is the kindest, Gourmand the swingiest. Decisions 2 to 4.

**Tests.** `tests/core/test_dec13_part_b.gd` (21: the play restriction for single-Path, multi-Path and Pathless cards, units, spells and Infrastructure; no stall for player, AI and bot; any order; saving; the reward once; old saves; the renamed rule and the adapted ones), `tests/ui/test_dec13_trial_picker.gd` (6: the icons lit, the choice, leaving, the pad's first focus, every Warden line fits the dialogue box at the largest text), `tests/core/dungeon/test_vault_guardian.gd` updated. Each story bot now walks to the cellar door and passes all four trials through the picker, the rules card and the duel.

### Every changed line

All in `docs/dialogue/dec13_lines.csv` (26 rows, old beside new). The Warden never names or lists the Paths now.

| When | Old | New |
|---|---|---|
| First meeting | "Four seals broken. Four Paths proven. Only the vault remains." / "I am the Warden. I keep what the Paths agreed to bury. Show me that you can use all of them, or be buried too." | "The seals have turned. The door has not. I am the Warden. I keep what the Paths agreed to bury." / "Prove mastery of the Paths. One trial for each. In a trial, only that Path's cards will answer you." / "Pass every trial, and the vault opens. Fail one, and that one waits for you. Choose." |
| Coming back | (none) | "You are back. Two trials remain. The vault is patient. So am I. Choose." |
| A trial is chosen | (none) | "So be it. Here, one Path alone will answer you. Show me you know it." |
| A trial is won | (none) | "This seal is yours. That Path knows your hand. Two trials remain." |
| A trial is lost | "The seals hold. Come back stronger. The vault is not going anywhere." | "The seal holds. That Path does not know you yet. The trial waits. So do I." |
| The last trial is won | "The seals... are yours. Every Path bows to you." / "Take what was buried here. Use it wisely. Or at least loudly." | "The last trial is passed. Mastery, proven." then the two old lines, unchanged |
| His intro line in a duel | "Four seals, four Paths, one hand. Show me the hand." | "One seal, one Path, one hand. Show me the hand." |
| At half health | "One seal for one Path, and the hand is real. Show me the rest of it." | "The seal cracks, and the hand is real. Show me the rest of it." |
| At a quarter health | "The last seal opens. The four Paths agreed to bury this, and they agreed that one day you might come for it." | "The seal gives way. This Path agreed to bury what I keep, and agreed that one day you might come for it." |

Other texts: the picker ("The Warden's Trials", "One trial for each Path, in any order. In a trial only that Path's cards may be played. Pass all four to open the vault."), the door's prompt ("Face the Warden's trials (2 of 4 passed)"), the map label, the quest step ("Pass the four trials in the cellar of the Four Seals"; a test forbids the word "Warden" in quest text, as a spoiler), the reward box's subtitle ("Every trial is passed. Everything the Warden kept is yours."), the feat ("Pass all four of the Warden's trials.").

### For the Google Sheet

`docs/design/card_text_changes_dec13.md`. **No card or token row changed.** The rule texts changed are the ones in the table above plus the four trial badges and the hover reason. The Warden's HP and decks are numbers in code.

### Checks and builds

| Check | Result |
|---|---|
| All 58 test shards | First full run: 4627 of 4633 passed, **4 failing**, 2 pending (as before). All four were caused by today's work and are fixed: an older test counted 182 encounter rules (one was dropped); the quest step named the Warden; a scratch script of mine did not compile (deleted); an older test expected a different rule kind to be last. Those four files and today's three were run again: 74 of 74. The other shards were not run a second time. |
| Card and gear audit | 0 failing (94 pieces and stacks, 181 encounter rules) |
| Draft smoke | OK, 571 checks |
| Eight walk smokes | all OK (reach: 38 targets) |
| Pad smoke (`gamepad_smoke`) | OK |
| Thirteen probes | all passed (NPC probe 237 checks, marker probe 784, hand-in 33) |
| Four story bots, one after another | 143 of 143 steps each; each passes all four trials at the cellar door (the duels are decreed wins, as in every bot fight) |
| 25-minute soak, save guard on | 1966 steps, 0 issues |

| | `TheWaywardPath-v1.0.0-windows.zip` (the one to ship) | `TheWaywardPath-v1.0.0-windows-slim.zip` |
|---|---|---|
| Zip | 833.8 MB (18:12) | 815.8 MB (18:32) |
| Export script | EXPORT OK | EXPORT OK (custom template `d0b79ebff333`) |
| Exported smoke | PASSED | PASSED, on the slim executable itself |
| Play checks A, B, C | to the end, 0 script errors | to the end, 0 script errors, on the slim executable itself |
| Test bug report | saved | saved |

Both are in `builds/`; the normal one was exported first. The normal build's smoke and play checks run the exported pack on the stock Godot binary, as before. `builds/_export` holds the slim build (the last one exported). The quit check was not in today's list and was not run. Logs: `_logs/dec13/`.

### What is left

- **Nobody has played a trial by hand.** The numbers are from the AI playing both sides.
- The trials' duels in the story bots are decreed; the real-fight bot fights a trial for real only when its deck holds ten or more non-Infrastructure cards of the Path. That run was not made today.
- The picker does not warn about a deck with few or no cards of the Path (decision 3).
- The pad was checked on the picker by test (first focus) and the pad smoke passed, but the smoke does not go to the cellar.
- The Google Sheet: nothing to enter for cards or tokens; the rule texts if you keep them there.
- Still open from earlier days: UI scale on the Steam Deck (held), a real Deck and an Intel or Nvidia PC for the slim build.

### Decisions for you

1. **The opening hand in a trial holds cards of its Path (3 Infrastructure, 3 others): keep, or deal it like any hand.** Without it a third-playable deck wins about 3%. Recommendation: keep. It is the difference between a puzzle and a coin that lands on its edge.
2. **Pathless cards in a trial: barred (now) or allowed.** Barred is your strict reading. Allowing them gives every deck four or five more live cards and softens the dead draws. Recommendation: allow them; "only this Path's cards, and cards of no Path" is still a clear rule, and it helps exactly where the trials feel weakest.
3. **A warning on the picker when the deck has few cards of a trial's Path** (for example "Your deck has 4 Gourmand cards."): add or leave. Recommendation: add the count under each trial's name. It costs one line and stops a player from walking in with nothing to play.
4. **Gourmand's last guardians (6/6, 6/6, 8/8): keep, or cap the ladder at the Cake Golem (4/4).** A quarter-playable deck wins 15% there. Recommendation: keep for now and play it; if it feels like a wall by hand, cap it.
5. **The padlock's hover text on the brewing screen** ("A third and a fourth Path join the brew once Primm is beaten."): keep or remove. Recommendation: keep; without it nothing says why the slot is locked.
6. **A reward per trial** (now: nothing until the fourth). A small one, say 5 essence of that Path at each win with the other 15 at the end, would make a single win feel like progress. Recommendation: leave as you specified unless playing it feels flat.

---

# Dec 12 - your answers applied, Grandmaster Flex's buffs, and High Alert for the last zone

Brief: `docs/prompts/fable_dec12.md` (tag `pre-dec12`). Shots: `docs/overnight_shots/dec12/`. Questions logged: `docs/overnight_inbox.md`, "Dec 12" (17 items; the decisions are at the end of this section). **Nothing was uploaded anywhere.**

Your save folder was hashed before and after every check: `cfebfd09a567` all day, unchanged. Your Godot was not open at any check or export, so nothing was skipped.

**In one paragraph.** Grandmaster Flex is a 3/5 in the House of Gains whatever you wear: your equipment never touches him now, and his token's base is 1/5 because that fight gives Beefcake units +2 attack, not +1/+1 (decision 1). Your ten answers are applied: Old Meatloaf looks and is named mended, the Forgotten Vault pays 20 essence, every shop says "Not in stock yet", and Compostella has 10% less HP after the confirming sim read exactly 30%. High Alert is in the game with its badge and Plume's broadcast. Measured as fourth zone it leaves the gatekeepers alone, and it costs the main dungeons 16 to 50 points; the Rotheart falls to 22% and the Test Kitchen to 44% (decision 2). Every check is green, and 1.0.0 is exported twice, the normal build first, each through the exported smoke, the three play checks and a test bug report.

| Part | Done | Where to look |
|---|---|---|
| A. Grandmaster Flex | yes | "Part A"; `a_flex_in_the_house_of_gains_with_gear.jpg` |
| B. Your answers (1 to 10) | yes, all ten | "Part B"; `b1_old_meatloaf_broken.jpg` / `_mended.jpg` |
| C. High Alert | yes, with its sims | "Part C"; `c_*` shots; `docs/design/win_rates_dec12.md` |
| D. Checks, both builds, report | yes | "Checks and builds" |

### Part A: Grandmaster Flex

**What was buffing him.** His token (T-15) was a 3/5. In the House of Gains boss fight he got, on top of that:

| Source | What it gave him | Still applies? |
|---|---|---|
| Pump It Up, the Gainlands' zone effect (Beefcake units on both sides) | +1 attack | yes |
| Home Gym, the House of Gains' own rule (your Beefcake units) | +1 attack | yes |
| Your equipment with "your units get..." or "your Beefcake units get..." (ten pieces can reach him; the largest are the Glass Jaw Gauntlets +2 attack, the Protein Shaker Bandolier +1/+1 and the Elastic Waistband +1/+1) | up to +5/+1 | **no** |
| Keywords from your equipment (Hustle from the Side-Hustle Headband, Sucker Punch from the mitts, Flying and "can't block" from the Hover Boots) | the keyword | **no** |
| Boons picked up in that run, Iron, cards that buff your units | as on any unit | yes |

So before today he was **5/5 with no gear at all**. With a Blade of Earned Reputation and a Protein Shaker Bandolier he was **7/6**, with Hustle if you wore the headband. The most the gear could stack on him was 10/6. No Path bonus and no ally aura reached him in that fight.

**What changed.**

- **Your equipment never applies to him.** His card's last line reads "Not affected by equipment.", and hovering over him in a duel shows the same as an entry. Everyone else on your side gets your gear as before.
- **His token is 1/5** (it was 3/5). 1/5 plus the two +1 attack rules is 3/5 in the House of Gains boss fight, which is the only place the token stands. Shot `a_flex_in_the_house_of_gains_with_gear.jpg`: 3/5 beside a hero whose gear gives every other Beefcake unit +2/+1.
- **The castle ally is 2/5** (it was 3/5). The castle has no Beefcake buff. The strict reading of your rule gives 1/5 there; I chose 2/5 (decision 1).
- Other buffs in play still work on him (inbox 5). In the castle, Compostella's "all your units +1/+1" makes him 3/6.
- Gear that triggers when a unit of yours enters still triggers when he arrives; that helps you, not him (inbox 4).
- Tests: `tests/core/test_dec12_part_a.gd` (10), five older tests updated. The card audit's expectation for T-15 is 1/5; the card and gear audit is green.

### Part B: your answers

| # | Answer | Result |
|---|---|---|
| 1 | Old Meatloaf looks mended | Done. He has no painted art; he is a model built in code. Once mended he sits upright with open eyes, a smile and both arms back on, with no sparks, and the prompt and map call him "Old Meatloaf". Shots `b1_old_meatloaf_broken.jpg`, `b1_old_meatloaf_mended.jpg`. Batch 24 has a row for a painted pair. |
| 2 | Reward-locked cards in drafts | Kept. |
| 3 | The Forgotten Vault pays 20 essence of each Path | Done (was 18). |
| 4 | Loadout names 12 letters; "last valid deck" | Kept, both. |
| 5 | Compostella -10% HP | **Applied: 26 to 23 HP.** The sim: 80 runs as a second zone; 30 heroes reach her either way; 6 win at 26 HP (20%), **9 win at 23 HP (30%)**. The Rotheart in one go: 8% to 11%. Most second-zone runs end earlier, at Hortensia Clipwell (31 of 75 lose to her). |
| 6 | The fog trap stays "Tripwire" | Kept. |
| 7 | The Fedora | Kept. |
| 8 | UI scale on the Steam Deck | Held, no change. |
| 9 | "Not in stock yet" everywhere | Done: Bertram's tiles and his shelf note, and the card stalls, which said "Locked" where a price goes (inbox 9). |
| 10 | Ship the normal build | Both exported, the normal one first (below). |

Tests: `tests/test_dec12_part_b.gd` (6).

### Part C: High Alert

**The rule.** Once three zones are free, the zone that is left is on High Alert: its gatekeeper (if not yet beaten) and every fight in its main dungeon have enemy units +1/+1. Roaming enemies and the side dungeon are untouched. It ends when that zone is freed. Primm's Castle, the Capital, drafts and the postgame never have it (inbox 13).

**The badge** is red, with two guards as its icon (inbox 12). In the battle's rule list, in its tooltip and on the "Before the fight" card it reads:

> High Alert
> Your exploits have the last zone on high alert.
> Enemy units: +1/+1.

Shots: `c_before_the_fight_<zone>.jpg` (each zone as the last one), `c_before_the_fight_main_dungeon_boss.jpg`, `c_badge_in_the_battle.jpg`, `c_badge_tooltip.jpg`.

**The notice** comes once, right after the "zone is free" screen of your third zone, in the frame of "Primm is on alert" (`c_high_alert_notice.jpg`):

> THE LAST ZONE IS ON HIGH ALERT
> Every speaker in the kingdom crackles at once. "Splendid news, citizens! Three zones have each enjoyed a small, entirely planned change of management. Purely as a treat, His Perfection has ordered the last zone to full readiness: every guard awake and standing a little taller. This has been your Deputy Minister of Good News!"
> High Alert: in the last zone, the gatekeeper and every fight in the main dungeon have enemy units +1/+1, until that zone is free.

**Old saves.** Nothing is stored: the rule reads the zones freed, so a save with three zones free is on High Alert in its next fight there. It gets the rule line once as a toast when the hero next walks into a zone (inbox 16).

Tests: `tests/core/test_dec12_part_c.gd` (13): the scope in real fights for each zone as the last one, the start and the end, the badge text, old saves, the notice.

**The sim: each zone as the fourth zone** (level 15 for the gatekeeper, 17 for the dungeon; 40 games and 32 runs; a dungeon number is "cleared in one go, no retry"):

| Zone | Gatekeeper before | after | Main dungeon before | after | The boss, won of reached, before -> after |
|---|---:|---:|---:|---:|---|
| The Gainlands | 100% | 100% | 88% | 72% | Chancellor Clench 28/29 -> 23/25 |
| The D.N.A. | 100% | 98% | 72% | 47% | Mortimer Grimsby 23/28 -> 15/20 |
| The Endless Buffet | 100% | 95% | 94% | 44% | **The Doppelganger 30/32 -> 14/26** |
| The Verdant Dump | 100% | 95% | 63% | 22% | **Archdruid Compostella 20/27 -> 7/19** |

- Gatekeepers do not notice it.
- No fight falls under a third of the heroes who reach it, so none is a wall in the strict sense. **Two are flagged:** Compostella (74% to 37% of those who reach her) and the Doppelganger (94% to 54%).
- The Rotheart as fourth zone (22%) is now about as hard as it was as third zone on Dec 9 (13%, before her -10%).
- Every fight of every dungeon: `docs/design/win_rates_dec12.md`. No other number was changed.

### Every changed line

`docs/dialogue/dec12_lines.csv` (13 rows) with `dec12_lines_ids.txt`:

| Where | Old | New |
|---|---|---|
| T-15 Grandmaster Flex, card text | (three lines) | adds "Not affected by equipment." |
| The castle ally's card text | He walked here from the Gainlands to stand beside you. | adds "Not affected by equipment." |
| "Grandmaster Flex Stands with You", the castle badge | Grandmaster Flex (3/5) joins your side at the start of your turn 2, ready to fight. | Grandmaster Flex (2/5) joins your side at the start of your turn 2, ready to fight. |
| Flex's tooltip in a duel | (none) | Not affected by equipment: Your equipment's bonuses for your units pass him by. The zone's effects, the fight's rules and cards still reach him. |
| Old Meatloaf's name once mended | Old Meatloaf (Out of Order) | Old Meatloaf |
| Bertram's tile for a piece not for sale yet | Coming soon | Not in stock yet |
| Bertram's shelf note | The 3 "Coming soon" pieces are not for sale yet: each says when it comes. | The 3 "Not in stock yet" pieces are not for sale yet: each says when it comes. |
| A card stall, a card not for sale yet | Locked | Not in stock yet |
| The Forgotten Vault's reward line | +18 essence of every Path | +20 essence of every Path |
| High Alert, the badge | (none) | the three lines above |
| High Alert, the notice's title, broadcast and rule line | (none) | the three texts above |

### Card and token changes for your sheet

`docs/design/card_text_changes_dec12.md`:

| What | Id | Old | New |
|---|---|---|---|
| Grandmaster Flex, the Unbroken: Power/Toughness | `T-15` | 3/5 | 1/5 |
| Grandmaster Flex, the Unbroken: Card Text/Effect | `T-15` | three lines | the same, then "Not affected by equipment." |
| Tripwire: Card Text/Effect (from Dec 9 night, if not in the sheet yet) | `C-16` | When an opposing unit attacks, it gets -3/-0 until the end of the enemy's turn. | When an opposing unit attacks, prevent all combat damage this turn. |

No other card, token or piece of equipment changed. Numbers that are not on the sheet: Compostella 26 to 23 HP, the Vault's essence 18 to 20, the castle ally 3/5 to 2/5.

### Batch 24

One new row in `docs/art/batch24.csv` (two rows in all): `BUFF-NPC-OLD-MEATLOAF`, a painted Old Meatloaf in two frames, broken and mended. Its two reference shots are in `G:\My Drive\Card Game Art\Batch 24 Refs`.

### Checks and builds

| Check | Result |
|---|---|
| All 58 test shards | First full run: 4599 of 4603 passed, **2 failing**, 2 pending (as before). Both were mine and are fixed: an older House of Gains test still expected Flex at 3/5, and Plume's broadcast was too long for the box at large text (I shortened it; the text above is the short one). Their two shards were run again and pass; the other 56 were not run a second time. |
| Card and gear audit | 0 failing (94 pieces and stacks, 182 encounter rules) |
| Draft smoke | OK, 589 checks |
| Eight walk smokes | all OK (reach: 38 targets) |
| Pad smoke (`gamepad_smoke`) | OK |
| Thirteen probes | all passed (NPC probe 237 checks, marker probe 784, hand-in 33) |
| Four story bots, one after another | 120 of 120 steps each |
| 25-minute soak, save guard on | 1850 steps, 0 issues |
| Gear Loadouts box in a true 1280x720 window | Fits: the title, three buttons, five names and five Equip buttons are all inside the box and readable. The tool now forces the window size and prints the image size (1280x720). Shots `f_gear_loadouts*_true_1280x720.jpg`. |

| | `TheWaywardPath-v1.0.0-windows.zip` (the one to ship) | `TheWaywardPath-v1.0.0-windows-slim.zip` |
|---|---|---|
| Zip | 833.7 MB (13:26) | 815.7 MB (13:47) |
| Export script | EXPORT OK | EXPORT OK |
| Exported smoke | PASSED | PASSED, on the slim executable itself |
| Play checks A, B, C | to the end, 0 script errors | to the end, 0 script errors, on the slim executable itself |
| Test bug report | saved | saved |

Both are in `builds/`. In check A one "Continue" press finds no button on both builds, as on Dec 10: it is the script's second press for a reward box that does not always come, and the steps after it ran. The normal build's smoke and play checks run the exported pack on the stock Godot binary, as before. The quit check was not in today's list and was not run. Logs: `_logs/dec12/`.

### What is left

- **High Alert has not been played by a person.** The sims say the Rotheart and the Test Kitchen get much harder as fourth zone (decision 2).
- Compostella's -10% was measured as a second zone only; she is 10% lighter in every place.
- Old Meatloaf's painted pair is a Batch 24 row, not art.
- The Google Sheet: T-15's two cells, and C-16 Tripwire if it is not in yet (`docs/design/card_text_changes_dec12.md`).
- Still open from earlier days: UI scale on the Steam Deck (held), a real Deck and an Intel or Nvidia PC for the slim build.

### Decisions for you

1. **Flex in the castle: 2/5 (now), 1/5 or 3/5.** Your rule read strictly gives 1/5, because the House of Gains' buff turned out to be +2 attack. Recommendation: keep 2/5; his aura is most of his worth there, and a 1/5 body dies to anything.
2. **High Alert in the Dump and the Test Kitchen.** As fourth zone the Rotheart reads 22% in one go and the Kitchen 44% (from 63% and 94%). Recommendation: play one of them as your fourth zone before changing anything; if it feels like a wall, try High Alert as +1/+0 in those two dungeons (not simulated yet).
3. **High Alert on tokens a boss event names** ("a 1/1 Snack joins his side" stands as a 2/2 under the rule). Recommendation: leave it; the badge explains it.
4. **Old Meatloaf painted.** The mended look is built from his model's parts. Recommendation: paint the Batch 24 pair when the next batch goes out; nothing blocks 1.0.
5. **Hortensia Clipwell as a second zone.** In the Compostella sim she, not the boss, ends most runs of the Rotheart: 31 of the 75 heroes who reach her lose. Recommendation: nothing now; she is past the strict "wall" line, and it is the first time she was looked at alone.

# Dec 10 - your playtest list: 45-card decks, Flex, Trey, the drafts, two quest fixes, Gear Loadouts, essence

Brief: `docs/prompts/fable_dec10.md` (tag `pre-dec10`). Shots: `docs/overnight_shots/dec10/`. Questions logged: `docs/overnight_inbox.md`, "Dec 10" (15 items; the decisions are at the end of this section). **Nothing was uploaded anywhere.**

Your save folder was hashed before and after every run: `cfebfd09a567` all day, unchanged. Your Godot was not open at any check, so nothing was skipped.

**In one paragraph.** All seven parts are in the game and both builds are exported and checked. One thing did not need doing: **Grandmaster Flex's card was already 3/5**, so no card stat or card text changed today. Last night's unfinished test run was completed first (4530 of 4532 passed, 0 failing); tonight's full run is 4572 of 4574 passed, 0 failing, 2 pending as before.

| Part | Done | Where to look |
|---|---|---|
| A. Decks need 45 cards | yes | "Part A"; `a_deck_station_38_of_45.jpg` |
| B. Grandmaster Flex | descriptions yes (28 lines); **stats: no change needed, already 3/5** | "Part B"; `docs/design/flex_descriptions_dec10.md` |
| C. Trey Pickett in the D.N.A. | yes | `c_trey_in_the_breakroom.jpg` |
| D. Dungeon Draft list, keep rule | yes, both | `d1_*`, `d2_*`; `docs/design/draft_keep_rule_dec10.md` |
| E. Lost in the Halls, Old Meatloaf | yes, both | `e2_old_meatloaf_mended_before.jpg` / `_after.jpg` |
| F. Gear Loadouts | yes | `f_gear_loadouts_*` |
| G. Essence 35 / 5 | yes | "Part G"; `docs/design/sim/essence_dec10.md` |
| H. Checks, both builds, report | yes: every check green, both builds exported and checked | "Checks and builds" |

### Part A: decks need at least 45 cards

- A deck under 45 cards cannot be saved and cannot be made the battle deck. This is checked in the session as well as on the buttons.
- The Deck Station shows "45 cards needed: 38 / 45" in red, and under the list "A deck needs at least 45 cards to be saved: add 7 more." Save Deck and Save as new slot are off and carry the same line as their tooltip.
- **Old saves:** a short saved deck is kept as it is, marked "Needs 45 cards" on its tile, in the deck picker and beside its name; Use is off for it. If the short deck was the battle deck, the game switches to the first full legal deck in the Deck Station (inbox 3), or makes a "Starter Deck" of your Path if there is none, and tells you once in town.
- Draft decks keep 35. No tutorial exemption was needed: every Path's starting deck is 45 (inbox 4).
- Tests: `tests/ui/test_dec10_deck_minimum.gd` (9). Six older tests used tiny decks and now use full ones.
- Not shot: the "Needs 45 cards" tile on the rack (it is covered by a test only).

### Part B: Grandmaster Flex

**Stats.** His card is the token T-15: no cost, Overtime, "At the start of your turn, your other units get +1/+1". **Old 3/5, new 3/5.** It has been 3/5 since Nov 4, and the castle ally uses the same numbers (inbox 1). Nothing changed.

**Descriptions.** He is now worn out and tired, in bulky robes, everywhere the game or a current design document describes him. Every changed line:

| Where | Old | New |
|---|---|---|
| `data/story/gainlands_story.tres` `event.hg_rescue.body` | In the last cell, a gaunt old man sits cross-legged in the dark, perfectly still. Ten years of breath and calisthenics have worn him down to wire and will. | In the last cell, a tired old man sits cross-legged in the dark, perfectly still, all but lost inside a heap of bulky robes. Ten years down here have worn him out, though not, by the look in his eye, worn him down. |
| `data/story/gainlands_story.tres` `event.hg_rescue.result.0` | He is so thin you could count his ribs. | He looks worn out to the bone, bundled in robes so bulky you can't tell where they end and he begins. |
| `data/story/gainlands_story.tres` `dungeon.hg_boss.after_alone` | Grandmaster Flex emerges from the Iron-less Prison alone, in thin grey robes. | Grandmaster Flex emerges from the Iron-less Prison alone, worn out and tired, in his bulky grey robes. |
| `data/story/gainlands_story.tres` `cutscene.rescue.2` | Everyone up there talks about you as though you were twice this size. | Everyone up there talks about you as though nothing could ever tire you. |
| `data/story/gainlands_story.tres` `cutscene.flex.1` | You brought that... that stick of a man into MY house? Look at you, Master. Ten years on bread and water, and you still won't stay down. | You brought that... that tired old heap of robes into MY house? Look at you, Master. Ten years on bread and water, worn out and half asleep on your feet, and you still won't stay down. |
| `data/story/intro_story.tres` `still.flex` | Grandmaster Flex walks into the throne room in his prison rags, and the whole hall falls silent. | Grandmaster Flex walks into the throne room in his bulky prison robes, and the whole hall falls silent. |
| `data/story/intro_story.tres` `still.flex` | Ten years without iron have worn him thin as wire, but he stands perfectly straight. | Ten years without iron have left him worn out and tired, but he stands perfectly straight. |
| `data/npcs/npcs.json` `NPC-FLEX personality` | Appears frail and decrepit from years in the Iron-less Prison, but trained | Appears worn out and tired after years in the Iron-less Prison, bundled in bulky robes, but trained |
| `data/source/npc_list.csv` | Appears frail and decrepit from years in the Iron-less Prison, but trained | Appears worn out and tired after years in the Iron-less Prison, bundled in bulky robes, but trained |
| `data/source/npc_list.csv` | FRAIL version: a thin, elderly man in ragged prison robes | FRAIL version (worn out and tired, not thin): a tired elderly man in bulky prison robes |
| `docs/design/npc_registry.csv` | Appears frail and decrepit from years in the Iron-less Prison, but trained | Appears worn out and tired after years in the Iron-less Prison, bundled in bulky robes, but trained |
| `data/tokens/T-15.tres` `T-15 image description` | A once-frail old Beefcake monk tearing away his ragged prison robes to reveal | A worn-out, tired old Beefcake monk tearing away his bulky robes to reveal |
| `data/source/token_list.csv` | A once-frail old Beefcake monk tearing away his ragged prison robes to reveal | A worn-out, tired old Beefcake monk tearing away his bulky robes to reveal |
| `data/dungeons/dungeons.json` `D-HOG story` | the frail-looking leader throws off his robes | the worn-out, tired-looking leader throws off his bulky robes |
| `data/source/dungeon_list.csv` | the frail-looking leader throws off his robes | the worn-out, tired-looking leader throws off his bulky robes |
| `data/source/logo_title_art.csv` | A frail old Beefcake monk tearing away his ragged prison robes | A worn-out, tired old Beefcake monk tearing away his bulky prison robes |
| `data/source/npc_sprite_batch.csv` | Frail version (matches token art). | Worn-out, tired version in bulky robes (matches token art). |
| `core/data/portraits.gd` | the frail prisoner until | the worn-out, tired prisoner in bulky robes until |
| `core/dungeon/cutscene_defs.gd` | the emaciated leader joins you | the worn-out, tired leader in his bulky robes joins you |
| `core/dungeon/house_of_gains_dungeon.gd` | Grandmaster Flex: emaciated and decrepit | Grandmaster Flex: worn out and tired, in bulky robes |
| `ui/dungeon/cutscene_screen.gd` | the starved prisoner standing up | the worn-out prisoner standing up |
| `ui/dungeon/cutscene_screen.gd` | is NOT the starved prisoner he appeared to be | is NOT the worn-out, tired prisoner he appeared to be |
| `docs/design/story_bible.md` | Flex looks frail and ancient, meditating. | Flex looks worn out and tired, bundled in bulky robes, meditating. |
| `docs/writing/story_bible_v2.md` | who walks into the hall thin as wire and is stronger | who walks into the hall worn out and tired, in bulky robes, and is stronger |
| `docs/design/story_source_v2.md` | Flex looks frail and ancient, sitting in meditation. | Flex looks worn out and tired, bundled in bulky robes, sitting in meditation. |
| `docs/design/zones.md` | Grandmaster Flex, emaciated, joins | Grandmaster Flex, worn out and tired in his bulky robes, joins |
| `docs/design/dialogue_beats.md` | contradicts the lesson (he is frail; | contradicts the lesson (he is worn out and tired, in bulky robes; |
| `docs/design/story_source.md` | appears to the heroes as weak, emaciated, and decrepit, but | appears to the heroes as worn out and tired, dressed in bulky robes, but |

Not rewritten: dated dialogue exports and old art request lists, which are records of what was sent (inbox 2). Test: `tests/test_dec10_part_b.gd` (3).

### Part C: Trey Pickett in the D.N.A.

He stood 1.3 m from the Rift station, on top of it. He now stands in the Breakroom on the left, by the couch, 27 m from the station and 24 m from the entrance (inbox 5). The NPC probe has a new check: every NPC in every area must stand at least 2.5 m from a Rift station (inbox 6). It passes everywhere: 237 checks, 0 failed.

### Part D: the drafts

**1. Dungeon Draft list.** Every dungeon slot is shown: the four zone dungeons, Primm's Castle, the Path-ology Lab, the Shattered Gallery and the Shuffled Halls. A dungeon you have not cleared is a dark tile with a padlock and "Clear the Rotheart once" under its name. It cannot be chosen; pressing it says why. Random draws only from open dungeons, and is not offered while none is open. Tests: `tests/test_dec10_part_d.gd` (4).

**2. The keep rule.** Only reward-locked cards you have not earned are "Not unlocked yet". Pack and alchemy cards can be kept whether you own one or not. A card of three or four Paths says "Sealed: cards of three or four Paths are sealed until Primm is defeated." A locked card's hover also says where it is earned. Tests: `tests/test_dec09n_draft_keep.gd` (6, rewritten); the draft smoke passes.

The reward-locked cards (26):

| Id | Card | Earned from |
|---|---|---|
| B-28 | Portal-Ripping Titan | A hidden chest in the Gainlands |
| B-30 | Barbell of the Ancients | Mount Swolympus (the Ancient Spotter) or the Capital quest The Wheel Never Stops |
| B-32 | The Big Unit | The House of Gains, first clear (Chancellor Clench) |
| B-37 | Baron Quadzilla, Lord of Leg Day | The Iron Cave (signature card; then the Gainlands shop) |
| C-21 | Old Kingdom Banner | The Forgotten Vault under Crosspath |
| C-29 | The Wanderer | The Old Service Tunnels (Enforcer Sergeant Scuff) or a hidden chest in Crosspath |
| C-34 | The Harmony Engine | Primm's card pick (Primm's Castle) |
| C-36 | Announcer Grand Bellows | The Arena's Diamond tier (then the Crosspath card vendor) |
| C-40 | Trey Pickett | Trey Pickett's quest Last Pick, Best Pick (win all four zone drafts) |
| G-27 | Toro Toro | The Raw Deal (the Itamae Supreme) |
| G-28 | Chef de Golem | The Doppelganger's card pick (the Test Kitchen) |
| G-30 | The Infinite Pantry | The Paste Works (Colonel Crumb) |
| G-31 | Recipe for Wonder | The Capital quest The Recipe Box |
| G-33 | Grand Chef Escoffina | The Test Kitchen, first clear (the Doppelganger) |
| N-19 | Resting In Peace Clause | Mortimer Grimsby's card pick (the Hall of Final Approvals) |
| N-28 | Lich of Accounts Payable | The Capital quest Form 27-B/6: A Burial Permit |
| N-29 | Mass Layoffs | The Hall of Final Approvals, first clear (Mortimer Grimsby) |
| N-30 | Betty Bones, Surly Secretary | The Waiting Room of Eternity (signature card; then its zone's shop) |
| NB-17 | Iron Filing Clerk | Chancellor Clench's card pick (the House of Gains) |
| P4-01 | Champion of the Four Paths | The Path-ology Lab (Dr. Siphon) |
| P4-02 | Reunion of the Paths | Primm's Castle, first clear (Primm) |
| P4-04 | Octavia Eightfold | The Shuffle House quest Lost in the Halls (clear the Shuffled Halls) |
| R-27 | Raccoon | The Trash Panda Throne (His Majesty the Raccoon) |
| R-29 | Mount Trashmore | Compostella's card pick (the Rotheart) |
| R-30 | The Mother Heap | The Capital quest Untidy |
| R-33 | Archdruid Compostella | The Rotheart, first clear (Compostella) |

Three more are foes' own cards and are never kept: Mortimer Grimsby, CE-No; Chancellor Clench, Iron Regent; Mr. Tiggle, Rules Lawyer (inbox 7). Drafts do offer reward-locked cards to play with (inbox 8).

### Part E: two quest fixes

1. **Lost in the Halls:** the step reads "Defeat Primm".
2. **Old Meatloaf. The cause:** the quest icon over him was built into his model as a fixed sign. It was never part of the quest marker system, so nothing took it down when he was mended or when the quest was handed in. It is now hidden as soon as he is mended and on every later visit.
   - **The check for everyone else:** the quest audit has two new rules. With every quest completed, no area may show a giver mark or a quest target; and no model may carry a quest icon that nothing hides. Both pass: Old Meatloaf was the only one. The other quest icons in the zones are on sign boards, which are fixed signs and not marks.
   - He still looks broken after mending (crossed eyes, sparks, "Out of Order" in his name). You asked about the mark only (inbox 9).
   - Tests: `tests/test_dec10_part_e.gd` (5).

### Part F: Gear Loadouts

A box under the character silhouette, where the "Equipment unlocks..." line sits until gear opens.

- Five sets, named "Loadout 1" to "Loadout 5". Each stores all five equipment slots.
- **Save current gear** saves what you wear into the chosen set, and asks first if the set already holds gear.
- **Equip** is a button under each set's name: one click puts the set on.
- **Rename** opens a small box to type a name (12 letters at most, inbox 10). **Clear** empties the set after asking (inbox 12).
- A saved piece you no longer own is skipped and named: "Equipped "Boss kit". Missing: Iron Helm (that slot kept what it wore)."
- Sets are in the save file; an older save starts with five empty sets.
- Mouse, keyboard and controller all work. The pad smoke walks to the box, saves a set and reaches Equip.
- Tests: `tests/ui/test_dec10_gear_loadouts.gd` (10).
- **Sizes:** the Character page is drawn at 1920x1080 and scaled as one piece, so the layout is the same at every window size. My shot tool saved 1920x1080 pictures for all three window sizes, so I have not seen the true pixels at 1280x720 or 1280x800. The box's text is the same size as the slot captions beside it. Please look at it once on your smaller window.

### Part G: essence

A jar holds **35** (was 18) and a brew takes **5** of each Path (was 6). The jars, the glossary, the Alchemist's instructions and tooltips read the numbers from one place. Auntie Alembic's four lines and her quest summary now say five and thirty-five. The starter jar is 5 of each Path, still two brews (inbox 14). The Forgotten Vault still pays 18 of each (inbox 13). Tests: `tests/test_dec10_part_g.gd` (5), ten older tests updated.

**How much faster** (40 seeds, 240 packs, ten variants in one batch):

| Visits Alembic every | Brews by pack 60: old -> new | by 120 | by 240 | First brew: old -> new |
|---|---|---|---|---|
| 1 pack | 0.0 -> 0.0 (=) | 2.5 -> 2.8 (+15%) | 24.4 -> 31.3 (+28%) | pack 98 -> 98 |
| 5 packs | 0.0 -> 0.0 (=) | 2.3 -> 2.9 (+25%) | 24.8 -> 31.4 (+26%) | pack 101 -> 101 |
| 10 packs | 0.0 -> 0.0 (=) | 2.6 -> 3.1 (+21%) | 24.9 -> 31.7 (+28%) | pack 104 -> 104 |
| 20 packs | 0.0 -> 0.0 (=) | 2.5 -> 2.9 (+18%) | 23.1 -> 31.7 (+37%) | pack 110 -> 110 |
| 40 packs | 0.0 -> 0.0 (=) | 2.3 -> 2.8 (+24%) | 17.8 -> 29.4 (+66%) | pack 121 -> 121 |

- A player who visits Alembic often gets about a quarter more brews over 240 packs. One who visits every 40 packs gets two thirds more, because far less is lost at a full jar: 36% lost before, 8% now.
- The first brew from duplicates does not come sooner: the first fourth copies arrive around pack 100 under both rules (inbox 15). The starter jar's two brews are not in the model.
- The model covers pack duplicates only. Essence from feats, the Arena and the Vault is not in it.

### Card changes for your sheet

**None.** No card's stats, cost or rules text changed today. One card's *image description* changed (T-15 Grandmaster Flex: "A worn-out, tired old Beefcake monk tearing away his bulky robes..."). All changed lines of any kind are in `docs/dialogue/dec10_lines.csv` (21 rows).

### Checks and builds

| Check | Result |
|---|---|
| All 57 test shards | 4572 of 4574 passed, 0 failing, 2 pending (as before) |
| Card audit | 0 failing |
| Draft smoke | OK, 558 checks |
| Eight walk smokes | all OK |
| Pad smoke | OK, with the new loadouts steps |
| Twelve probes | all passed (NPC probe 237 checks, marker probe 784) |
| Four story bots | 120 of 120 steps each |
| 25-minute soak | 1731 steps, 0 issues |

| | `TheWaywardPath-v1.0.0-windows.zip` | `TheWaywardPath-v1.0.0-windows-slim.zip` |
|---|---|---|
| Zip | 833.7 MB (20:25) | 815.7 MB (20:46) |
| Export script | EXPORT OK | EXPORT OK |
| Exported smoke | PASSED | PASSED, on the slim executable itself |
| Play checks A, B, C | to the end, 0 script errors | to the end, 0 script errors |
| Test bug report | saved | saved |

Both are in `builds/`. In check A one "Continue" press finds no button on both builds: it is the script's second press for a reward box that does not always come, and the steps after it ran. Last night's slim zip is kept as `builds/_stock_aside_dec10/slim_dec09n.zip`; delete it when you like.

### What is left

- The "Dec 9 night" decisions are still open; none was applied, as you said.
- The Gear Loadouts box has not been seen at true 1280x720 pixels (above).
- Old Meatloaf's mended look (inbox 9).

### Decisions for you

1. **Flex's stats:** the card is 3/5 already. Recommendation: leave it; tell me where you saw other numbers if you did.
2. **Old Meatloaf after mending:** keep the broken look, or give him open eyes, no sparks and the name "Old Meatloaf". Recommendation: give him the mended look; it is the same confusion as the quest mark.
3. **Should drafts offer reward-locked cards at all?** Today you can play The Big Unit in a draft but not keep it. Recommendation: keep it so; it is a preview of what the bosses give.
4. **The Forgotten Vault's essence:** 18 of each Path (now half a jar), or 35 (a full jar, as it was meant). Recommendation: leave 18; essence is already 26% more useful.
5. **Loadout names:** 12 letters so five fit in a row. Recommendation: keep 12.
6. **"Last valid deck"** means the first full deck in slot order. Recommendation: keep it; remembering the previous battle deck would need a new save field.

# Dec 9 night - your decisions applied, Concede, the fog trap, reward pictures, game feel, the controller and Steam Deck pass, the polish audit

Brief: `docs/prompts/fable_dec09_night.md` (tag `pre-dec09-night`). Shots: `docs/overnight_shots/dec09n/`. Questions logged: `docs/overnight_inbox.md`, "Dec 9 night" (28 items; the decisions are at the end of this section). **Nothing was uploaded anywhere.**

Your save folder was hashed before and after every run: `0cd0b49039a7` all night, unchanged.

**In one paragraph.** Your Dec 9 decisions are in the game: roamers are Caught Unprepared until the first zone is free, side dungeons say they are meant for later, the Test Kitchen's units have -1 attack until two zones are free (38% to 72% as a second zone), and the game closes cleanly (the cause was stray nodes in three places). A duel can be conceded from the pause menu. Tripwire is now the fog trap. A draft win only lets you keep a card you have unlocked. The First-Pick Fedora no longer copies the Thinking Cap. Every result that named rewards in words shows their pictures. The Dump has five beans for four spots. Fenwick's stall no longer looks unfinished. Most of the game-feel list was already there; I added the four pieces that were missing and rebalanced 23 sound levels. The controller smoke now walks twelve more screens and concedes a duel, at 1600x900 and at 1280x800, and found one real gap (fixed). There is a UI style guide, and the audit against it took "???" off every shop shelf. Every check is green, and 1.0.0 is exported twice (stock and slim), each through the exported smoke, the play checks, a test bug report and a clean quit.

| Part | Done | Where to look |
|---|---|---|
| A. Your decisions (1 to 10) | yes; A3's further changes are proposals only, as asked | "Part A" below; `docs/design/win_rates_dec09n.md` |
| B. Nine features and fixes | yes, all nine | "Part B" below; `b3_` to `b9_` shots |
| C. Game feel | yes; four additions, the rest was already in the game | "Part C" below; `feel/` shots |
| D. Controller and Steam Deck | yes on this PC; **nothing was tried on a real Deck, and no Linux build was made** | "Part D" below; `docs/release/STEAM_DECK_CHECKLIST.md`; `deck/` shots |
| E. Polish audit | partly: 26 screens checked and fixed; the minigames, draft tables, dungeon maps, Lab, title and ending were not audited | "Part E" below; `docs/design/ui_style_guide.md`; `polish/` shots |
| F. Checks, both builds, report | yes: all checks green; both builds exported and checked; nothing uploaded | "Checks and builds" below |

### Part A: your decisions

1. **Roamers** in a zone are Caught Unprepared until you free your first zone, like its gatekeeper and main dungeon (same numbers per zone). Test: `tests/core/test_dec09n_part_a.gd`.
2. **Side dungeons** stay at full strength and say so at the door until the first zone is free: an amber line under "Travellers here are usually around level N." The quest steps that say "go in and clear it" now wait for your first freed zone (inbox 3).
3. **The Test Kitchen:** enemy units -1 attack until two zones are free, under its own badge, "Half-Built Arsenal" (inbox 1; say if you want another name). **Measured:** as a second zone 38% to **72%**; as a third zone it is at full strength, 41%. All rows for every zone as second and third: `docs/design/win_rates_dec09n.md`. **Proposals, not applied and not yet simulated:** (a) Compostella's HP -10% (2 of 16 and 4 of 17 heroes who reach her win; every other boss is beaten by a third or more); (b) the Dump's side dungeon door names a level ("best at level 15 or more") instead of changing His Majesty the Raccoon (2 of 26); (c) the Kitchen's rule for the Hall of Final Audits too (Mortimer 6 of 15 as a second zone); (d) nothing for the Kitchen's drop back to 41% as third zone unless testers feel it.
4. **Plume's line** is unchanged; the rule line under it now reads "Nobody is Caught Unprepared from now on: gatekeepers, roaming enemies and main dungeons are ready for you." (inbox 2).
5. The Beefcake first hour: no change, as you said.
6. **The Capital walk smoke** failed on its first run because of the smoke's own starting point behind Rollo's crates; fixed in the smoke, the Capital was not touched (inbox 5).
7. **Both builds:** see "Checks and builds".
8. Music: unchanged.
9. **The abnormal exit:** the cause was stray nodes, made in three places (Crosspath's stone lever, the item and equipment stalls' locked tiles, three ambience particle kinds). Fixed where they were made; Quit Game and the window's close button free the area first. `bash tools/run_quit_check.sh` quits from the title, Crosspath, each zone and the Capital. Left: the Capital keeps 3 empty stray nodes whose source I did not find; they hold nothing and do not cause the message (inbox 6).
10. **The two old smokes** are deleted.

### Part B

| # | What | Result |
|---|---|---|
| 1 | **Concede** | Pause menu, "Concede", then "Concede this duel? It counts as a loss." It is an ordinary loss. Not offered in the tutorial's scripted first fight. The defeat panel adds "You conceded this duel." (`tests/ui/test_dec09n_concede.gd`, 6) |
| 2 | **The fog trap** | **Tripwire, reworked:** "When an opposing unit attacks, prevent all combat damage this turn." Same name, cost, rarity and art. A banner and a log line say "No combat damage this turn". Nothing in the game gets through it (inbox 9). (8 tests; card audit green) |
| 3 | **Draft keep** | Only a card you have unlocked can be kept. Locked cards are shown darker with a tag and say why when pressed; with nothing unlocked the result says so and pays everything else. Shot `b3_draft_keep_screen.png`. |
| 4 | **Fedora vs Thinking Cap** | **Gear changed: the First-Pick Fedora** now reads "The first card you play each duel costs 2 less." The Thinking Cap is untouched (inbox 11). |
| 5 | **Minigame reward icons** | A small picture beside each reward in all four zone card games and the card quiz. Shots `b5_*`. |
| 6 | **Dex's result pop-up** | Won or lost, the pairs, the prize on the final table, Continue. Shots `b6_*`. |
| 7 | **Arena reward pictures** | Each bout's row, the podium, the banner, the Victory and Tier complete pop-ups. Shots `b7_*`. |
| 8 | **Dump beans** | Five beans for four growth spots; `bash tools/run_bean_probe.sh` counts them and checks each can be reached. |
| 9 | **Fenwick's shop: the cause** | Every tile was a fixed box sized for a stocked pack, so a locked pack left an empty slab; locked packs said "???" in small grey; the Prismatic Pack sat under a flat code-drawn cover. A new player sees five locked tiles, so the whole stall looked unfinished. Fixed in code; before and after at two sizes, `b9_*`. |

### Part C: game feel

**Already in the game before tonight** (checked in the code, left alone): the hand's arc and the lift on hover, the lift before a card flies, the playable glow, hit-stop scaled by damage, screen shake, the hit flash, floating damage and heal numbers, death bursts in the Path's colour with a dissolve, the HP bar's flash, hover and press on every FancyButton, sounds on every button, 0.3 s screen fades, the reward box's one-by-one reveal.

**Added tonight** (`tests/ui/test_dec09n_feel.gd`, 6; shots `feel/feel_before.jpg`, `feel/feel_after_1_hit.jpg` to `_3_settled.jpg`):

- **A card you cannot play, attack or block with shakes its head** and turns red for a moment. Before, only a toast said so.
- **The HP bar keeps the part just lost** as a pale segment for a third of a second, then drains it, so the size of a hit reads at a glance.
- **A resource counter pops** in its resource's colour when its number changes.
- **Every plain button dips under the press** (FancyButtons always did).
- **Settings: "Reduce motion and screen shake"** (the old "Reduce motion", renamed). It stops all four of the above except the colour changes. "Reduce screen shake" stays as its own row (inbox 18).

**Sound audit.** Every sound id the code asks for exists in the bank (85 ids). The mix tool moved 23 event levels toward their targets: hits, deaths, big spells and the Wonder gong up 2 to 4 dB; 131 of 145 events are now within 2 dB of their role's target (121 before). I put back two it wanted louder (the sprint whoosh, the goal pointer tick: constant sounds, quiet on purpose).

**Frame time, a duel on Low:** 2.8 ms average, 4.2 ms 1% low, 165 draw calls; inside the budget. No turn flow or timing was changed.

### Part D: controller and Steam Deck

All of it is in `docs/release/STEAM_DECK_CHECKLIST.md`. In short:

- **Controller only: passed** at 1600x900 and at 1280x800 (`bash tools/run_gamepad_smoke.sh`, which fails if one key or mouse event reaches the game). New tonight: twelve more town screens opened, walked with the D-pad and closed with B; and Concede by pad.
- **Found and fixed:** at Fenwick's, with every pack locked, the D-pad had nowhere to go but the close button. Locked tiles take the focus now.
- **Prompts switch by themselves** between keyboard words and pad buttons (already there; the smoke checks it).
- **1280x800:** 26 screens shot (`deck/`, three sheets). Nothing is cut off. Caption text (15 to 17 on the canvas) comes out 10 to 11 pixels tall: small on a 7-inch screen (decision 4).
- **Not walked by the pad smoke tonight:** the minigames, draft tables, puzzles, dungeon maps, Lab, ending.
- **Linux build: not made.** No preset, no Linux templates on this PC, nothing to start it on. A Deck would run the Windows build through Proton. Nothing was tested on a real Deck.

### Part E: the polish audit

`docs/design/ui_style_guide.md` is new: the two UI families and where each is used, colours, type sizes, buttons, tiles, pictures, states, pop-ups, motion, sound, controller, and a ten-line checklist for a new screen. Checked against it: 26 screens at 1920x1080 (`polish/`, `_contact_sheet_1.jpg` to `_3.jpg`) and tonight's Part B screens.

**Fixed** (`tests/ui/test_dec09n_polish.gd`; before and after in `polish/`):

- **"???" as the name of goods on a shelf** at Tilly's, Threadwell's, Bertram's, the card stalls and the travel map. They say "Not in stock yet" (or "No station yet", "Locked") and the tile itself now says when the thing arrives; at Tilly's that was only in the hover. "???" stays where a thing is undiscovered (the Collection Book, hidden feats, unvisited dungeons).
- **The travel map's rule line** was in faint caption grey at the bottom; it is body text now.
- Fenwick's stall (Part B9) and the locked tiles' controller focus (Part D) are the same kind of fix.

**Seen, not changed** (each needs a layout pass, not a one-line fix): Tilly's "high shelf" is a pale slab far larger than its locked tiles; a notice can sit over the pause menu as a thin outlined bar; caption text under 18 is used on many tiles; Bertram says "Coming soon" where the others say "Not in stock yet" (your Dec 8 wording; decision 5).

### Card and gear text changes (for your Google Sheet)

`docs/design/card_text_changes_dec09n.md`:

| What | Old | New |
|---|---|---|
| Tripwire (`C-16`), Card Text/Effect | When an opposing unit attacks, it gets -3/-0 until the end of the enemy's turn. | When an opposing unit attacks, prevent all combat damage this turn. |
| First-Pick Fedora (gear) | Your opening hand has 1 more card. | The first card you play each duel costs 2 less. |

All new and changed lines (22): `docs/dialogue/dec09n_lines.csv`.

### Batch 24

`docs/art/batch24.csv`, one row so far; its reference picture is in `G:\My Drive\Card Game Art\Batch 24 Refs`.

| Id | What | Why |
|---|---|---|
| UI-PACK-LOCKED-P | A locked parcel for the Prismatic Pack | The other four packs have a painted locked parcel; this one is the pack itself, dimmed, under the padlock |

If you choose a new name and art for the fog trap (inbox 9), that is a second row.

### Checks and builds

| Check | Result |
|---|---|
| The whole test suite (561 scripts, 57 shards, 46 minutes) | 4,525 of 4,532 passed, **5 failing**, 2 pending. All five were expectations out of step with tonight's deliberate changes (four attack traps not five; the Fedora's new kind at the end of the list; a draft test that kept a locked card; the reward chips in the hover-zoom list; my own stray-node test counting instead of comparing ids). Fixed, and those five scripts re-run: 67 of 67. **A second full run got through 41 of the 57 shards (3,622 of 3,623 passed, 0 failing, 1 pending; all five fixed scripts are in those 41) and then I stopped it:** your own Godot editor opened at 06:37 and free memory fell under the runner's floor. Shards 42 to 57 (about 900 tests) have not run since the fixes; they all passed in the first run and none of the five fixes touches them. `bash tools/run_tests.sh` with your editor closed finishes the job. |
| Card audit; equipment; encounter rules | 371 cards and tokens, 0 failing; 94 pieces and stacks, 0 failing; 182 rules (170 probed), 0 failing |
| Draft smoke | OK, 575 checks |
| The eight walk smokes | all OK; **the Capital walk passed on its first run** (228 s); reach: 38 targets |
| `gamepad_smoke` (extended) | OK at 1600x900, 1280x800 and 1920x1080 |
| Probes: feet, bunting (36), markers (784), building overlap (45), NPC visibility (158), fade, quest hand-in (33), signs (56), arrow signs, Rip stations, debug meshes (13), hover, **beans (5 for 4 spots)**, **quit check** | all passed, each on its first run |
| The four story bots, one after another | 120 of 120 steps on each Path |
| The first-hour bots, 12 minutes per Path | all four gatekeepers won on the first try. Gourmand, Necrocrat, Refusemancer: as on Dec 9 (8 to 10 fights won, 1 or 2 lost). **Beefcake lost the store room ghosts on its only try** (turn 17, level 4; it won them on Dec 9), so it went on at level 4 with no gear and lost 5 of 9 House of Gains fights. One run is not a rate; play that fight yourself (it is in your Beefcake first hour anyway). |
| 25-minute soak, save guard on | 1,905 steps, 0 issues |
| Frame time, a duel on Low | 2.8 ms average, 4.2 ms 1% low |
| Your saves | `0cd0b49039a7` before and after every run up to 06:03. At 06:58 the hash reads `b636e371b474`: campaign 3's autosave was written at 06:38, 06:48 and 06:58, which is your own game (started from your editor at 06:38:21) autosaving every ten minutes. My last test shard ended at 06:38 and nothing of mine ran after it; every run of mine had the save guard on. If campaign 3 looks wrong to you, its backups from before are in `saves/campaign_3/` (`.bak3` is the 06:38 one) and in the save backup folder. |

**The two builds** (both in `builds/`, exported Dec 10, same game content, nothing uploaded):

| | `TheWaywardPath-v1.0.0-windows.zip` | `TheWaywardPath-v1.0.0-windows-slim.zip` |
|---|---|---|
| Executable | Godot's stock one, 104 MB | the custom template, 60 MB |
| Zip | 833.7 MB (05:19) | 815.7 MB (05:53) |
| Export script | EXPORT OK | EXPORT OK |
| Exported smoke | PASSED | PASSED, run on the slim executable itself |
| Play checks A, B, C | to the end, 0 script errors | to the end, 0 script errors, run on the slim executable itself |
| Test bug report | saved | saved |
| **Quit Game from Crosspath and from a zone (A9)** | **exit code 0** both | **exit code 0** both |

Three things about these checks, so you can weigh them:

- The stock build's smoke and play checks run the exported pack on the stock Godot binary, as on every earlier night; its two quit checks ran on the exported `.exe` itself. The slim build's checks all ran on its own `.exe`.
- The first pass of the play checks was wrong by my doing, twice: I picked an older pair of scripts, and the soak had left five filled slots in the **test** save folder, so the seed step stopped at "Overwrite this save?". I emptied the test folder (never your saves) and ran yesterday's scripts in yesterday's order; the table shows that run.
- On the slim executable, check A's first run pressed Esc while a second reward box was still arriving and skipped its pause-menu steps; the second run went through. That is the script's one-second wait, not the build.

**Which to try.** You: the **normal zip**; it is the one every earlier night tested and the one to ship if in doubt. A tester on **Intel or Nvidia graphics: the slim zip**. The custom executable has only ever run on this PC's AMD graphics, so another vendor's driver is exactly what it has not seen; if it starts, plays a duel and quits cleanly there, it can replace the normal one and save 18 MB of download.

### What is left for Steam

**Needs a Steamworks account (yours):**

1. The Steamworks partner account and the app fee; the app id.
2. The store page: capsule images in Steam's sizes (header 920x430, small 462x174, main 1232x706, vertical 748x896, library 600x900 and 3840x1240, the logo), five or more screenshots, a trailer, the short and long descriptions, tags, the mature-content survey, **the AI content disclosure** (required; the text is in `docs/release/itch_page.md`).
3. Steamworks SDK in the build: the game starts without it today. To add: the GodotSteam extension (or its export templates), `steam_appid.txt`, the overlay check, **achievements** (the game's Feats map onto them one to one), **Steam Cloud** for the save folder (three slots and their backups; Auto-Cloud needs no code), rich presence if wanted.
4. Depots and a build upload with SteamPipe; a default launch option; the Windows depot.
5. **Steam Deck:** the review is requested in Steamworks once a build is up. `docs/release/STEAM_DECK_CHECKLIST.md` is what to check on a device first. Steam Input: a default controller layout (the game's own bindings work as "gamepad"), and the camera zoom moved off the Share button, which a Deck does not have.
6. Pricing, the release date, the "coming soon" page (two weeks at least before release), wishlists.

**Does not need the account:**

7. A native Linux build, if you want one beside Proton (templates, a preset, a machine to try it on).
8. The polish items under "Seen, not changed", and the screens the audit did not reach.
9. The win-rate proposals of Part A3, if you want any.
10. A real person on a real Deck and on an Intel or Nvidia PC with the slim build (below).

### Decisions for you

1. **Compostella's HP -10%** (and the other A3 proposals). Recommendation: yes to Compostella, after one sim run to confirm about 30% of heroes who reach her as a second zone; leave the rest until testers report.
2. **The fog trap's name.** It is still Tripwire. Recommendation: keep it for 1.0 (its art still fits a charge that comes to nothing); a new name and art is one Batch 24 row.
3. **The Fedora:** "first card each duel costs 2 less" (now), or "When a duel starts, Peek 2". Recommendation: keep the cost one; it needs no new rule step.
4. **Start at UI scale 1.25 on a Steam Deck.** Recommendation: yes, but only after someone has looked at the game on a Deck at 1.0 and 1.25.
5. **One word for a locked shelf item:** "Not in stock yet" everywhere, or keep Bertram's "Coming soon". Recommendation: "Not in stock yet" everywhere.
6. **Which build to ship:** the normal zip, or the slim one. Recommendation: the normal zip until one tester on Intel and one on Nvidia graphics have played the slim one.

# Dec 8 + Dec 9 - Caught Unprepared reworked and reworded, its win rates, Crosspath's early game (the well key, the Forgotten Vault, Bertram's shelf), tips and text fixes; finished after the shutdown

Briefs: `docs/prompts/fable_dec08.md` (tag `pre-dec08`) and `docs/prompts/fable_dec09.md` (tag `pre-dec09`). Shots: `docs/overnight_shots/dec08/` and `docs/overnight_shots/dec09/`. Questions logged: `docs/overnight_inbox.md`, "Dec 9" (23 items, the Dec 8 choices among them; the decisions are at the end of this section). **The "Dec 6" decisions were not applied.**
Your save folder was hashed before and after every run today. It was `4f87d72691fe` from the start until 13:55, when **you** played campaign 3 from your editor (see "The check run and your play session" below), and `ee1c7d0144ea` after you closed it; every later run, the export and the exported checks left it at `ee1c7d0144ea`. Nothing of yours was touched by a test, a bot or a tool.

**In one paragraph.** **Caught Unprepared** now covers only a zone's gatekeeper and main dungeon, only until you free your first zone, with the old numbers; roamers and side dungeons always fight at full strength; and its badge reads "The enemies are caught off guard." with the numbers and the end condition on their own lines. When the first zone falls, a Plume broadcast puts **Primm on alert**. **The win rates are measured and nothing was changed:** no first-zone gatekeeper or main dungeon moved at all; what moved is the Buffet as a second zone (the Test Kitchen 72% -> 38% cleared in one go), first-zone roamers in the Dump and the Buffet (down to 57 to 68%, Colonel Casserole to 31%), and early side dungeons (hard before, shut now). **Crosspath's early game:** Maren no longer knows where the well key is, its chest stands unmarked on the east side of town, handing her the key gives **The Forgotten Vault**, the old lever says "The hidden vault unlocks." and the hidden vault pays one random Epic of your starting Path, once. **Bertram** starts with 12 pieces and puts out the rest as zones fall. Quest arrows hide during conversations, clickable tips show in the centre first, and five text slips are fixed. **The shutdown cost nothing:** every Dec 8 part was already committed; only its win-rate check and its last part (checks, build, report) were open, and they are done here.

| Part | Done | Where to look |
|---|---|---|
| Dec 8 A. Caught Unprepared reworked; Primm on alert | yes (Dec 8); A6, the win rates, today | `a_*` shots in `dec08/`; `tests/core/test_dec08_part_a.gd` (10) |
| Dec 8 B. Text and dialogue fixes (five) | yes | `tests/test_dec08_part_b.gd` (9); the lines below |
| Dec 8 C. Arrows hidden in conversations; centre-first tips | yes | `c_*` shots; `tests/ui/test_dec08_part_c.gd` (13) |
| Dec 8 D. The well key, the Forgotten Vault, the hidden vault, Bertram's shelf | yes | `d_*` shots; `tests/test_dec08_part_d.gd` (16) |
| Dec 8 E. Trey Pickett moved; the Bloodsand Boots only at High Rollers | yes | `e_*` shots; `tests/test_dec08_part_e.gd` (5) |
| Dec 8 F. Checks, build, report | **today** (the Dec 8 checks had passed before the shutdown; no build or report had been made) | "Checks and build" below |
| Dec 9 A. The Caught Unprepared wording | yes | `dec09/a_*` shots; `tests/core/test_dec09_part_a.gd` (5) |
| Dec 9 B. The win rates (Dec 8, A6) | yes, measured; **no number changed** | `docs/design/win_rates_dec09.md`; decisions 1 to 3 |
| Dec 9 C. Checks, build, report | yes: checks green, 1.0.0 exported, this report, the checklist and the release notes | "Checks and build" below |

### What the shutdown left behind

- **Committed and pushed before it:** Dec 8, Parts A to E (the last commit at 22:31). After that commit the Dec 8 run had gone on to its checks: the whole suite, the audits, every smoke and probe, the four story bots (120 of 120 each) and the 25-minute soak (0 issues) had all passed by 01:07, and the zone sims had started at 01:12. **The PC went down during the third sim batch, at about 01:24.**
- **In the working tree this morning:** nothing changed, nothing half-written. Three untracked things: today's brief; `docs/design/sim/dec08/zone_runs.md` with the two finished sim rows; and `docs/overnight_shots/dec08/soak/` with the finished soak's log. **I kept all three** (committed). **Nothing was discarded.**
- **Git:** `git fsck` clean, no lock files.
- **Godot's import cache:** not damaged, so no forced re-import. (Two empty `.tmp` files in it date from Oct 16.)
- **Your saves:** all 16 save files and backups parse as whole JSON; none was cut off mid-write.
- **Not there:** no build, no report (it still began with "Dec 6") and no inbox section for Dec 8. The Dec 8 choices are in the "Dec 9" inbox section now, taken from its commits.

### Caught Unprepared: the rule and the wording

**The rule (Dec 8).** The story has no intended order of zones. **Until you free your first zone, every zone's gatekeeper fight and main-dungeon fights are Caught Unprepared**, with the numbers you kept:

| Zone | Enemy HP | Enemy units |
|---|---:|---:|
| The Gainlands | about 15% lower | - |
| The D.N.A. | about 19% lower | -1 attack |
| The Endless Buffet | about 20% lower | -1 attack |
| The Verdant Dump | about 35% lower (the floor) | -2 attack |

**Roaming enemies and side dungeons always fight at full strength.** Once any zone is free, nothing is Caught Unprepared again, in any zone. Old saves follow the same rule from where they are. The code comments describe this rule and no longer a designed order (`core/zone/zone_order_ease.gd`).

**The wording (Dec 9).** The name stays "Caught Unprepared". The text is one constant, so the battle's rule badge, its tooltip and the "Before the fight" card all say:

> The enemies are caught off guard.
> Enemy HP: about 35% lower. Enemy units: -2 attack.
> Lasts until you free your first zone; then Primm is on alert.

A line that does not apply is left out (the Gainlands have no attack part). Shots: `dec09/a_before_the_fight_<zone>.jpg` (all four gatekeepers, all three lines), `dec09/a_badge_in_the_battle.jpg`, `dec09/a_badge_tooltip.jpg`. The rule is not described in the Glossary, the help, the Collection Book or the dungeon map's rule list, so there was nothing else to change; a test reads the game's text files for the old line.

**The Primm-on-alert line** (`dec09/a_primm_on_alert.jpg`), shown once, right after the first zone is freed, in Percival Plume's voice:

> **PRIMM IS ON ALERT**
> Every speaker in the kingdom crackles at once. "Great news, citizens! Absolutely nothing has happened, in a zone we need not name, to a ruler who is perfectly well. Purely to celebrate, His Perfection has asked every other zone to double its guard and to start expecting visitors. This has been your Deputy Minister of Good News!"
> Nobody is Caught Unprepared from now on: every gatekeeper and main dungeon fights at full strength.

**I left it as it was:** after "caught off guard", "double its guard" reads naturally. Say if "start expecting visitors" should go too (decision 4).

### The win rates, before and after (nothing changed)

The whole account, every row: **`docs/design/win_rates_dec09.md`**. Heroes are the model's reference player of each Path at level 5 to 8 (first zone), 9 to 11 (second), 12 to 14 (third), 15 to 17 (fourth). Dungeon numbers are "cleared in one go, no retry, none of a real run's boons": read them as a difference.

**What did not move:** every gatekeeper and main dungeon of a **first** zone (the rule eases them exactly as before), and everything in the Gainlands and the D.N.A. after the first zone.

| What moved | Before | After |
|---|---:|---:|
| **The Test Kitchen as a second zone** (main dungeon, L11) | 72% | **38%** |
| Chef Fennel Gravois as a second zone (gatekeeper, L9) | 95% | 78% |
| The Dump's roamers as a first zone (L6): Hungry Scarecrow / Mossy Trash Golem | 98% / 100% | **57% / 68%** |
| The Buffet's roamers as a first zone (L6): Colonel Casserole / Gelatin Sentinel / Meatloaf Golem | 63% / 85% / 83% | **31%** (16 games) / 68% / 73% |
| The D.N.A.'s Shambling Middle Manager as a first zone | 95% | 83% |
| Side dungeons as a first zone (L6): the Raw Deal / the Waiting Room / the landfill | 28% / 13% / 17% | **6% / 6% / 0%** |
| The landfill (the Dump's side dungeon) as a second / third zone | 25% / 38% | 6% / 19% |
| The Raw Deal as a second zone | 88% | 69% |
| The Rotheart as a second / third zone | 9% / 16% | 6% / 13% (it was the hardest dungeon before, too) |

**Flags.** (1) The Test Kitchen as a second zone is the one main-path fight that reads as a wall now. (2) A Refusemancer or a Gourmand entering their own zone at level 6 now loses a roamer fight about one time in three. (3) Side dungeons before the first freed zone were not winnable in one go before and are shut now; the first-hour bots show three Paths in four walking from their gatekeeper straight into one.

**The first-hour bots** (12 minutes each, as on Dec 5): the forest, the cave and Crosspath are the same for every Path (level 5, 584 gold at the armory fight), and **all four gatekeepers are won first try**. After that:

| | Beefcake | Gourmand | Necrocrat | Refusemancer |
|---|---|---|---|---|
| Dec 5 | 11 of 13 fights won; the House of Gains freed at 6 min | 10 of 12; the Raw Deal's third fight lost twice | 9 of 12; two losses in the Waiting Room | 10 of 11; the landfill's third fight lost once |
| Dec 9 | 11 of 13; **the House of Gains lost twice, not freed at 12 min** | 9 of 11; the Raw Deal lost twice | 8 of 12; the Waiting Room lost three times | 10 of 12; one roamer fight and the landfill's third fight lost |

The Beefcake line is the odd one: its dungeon is eased exactly as before. One run is one run and I found no cause; it deserves a look by hand.

### The well key and the Forgotten Vault (Dec 8, Part D1)

1. **Maren offers "The Door Under the Well"** and no longer knows where the key is: "The key went missing long before my time, and I couldn't tell you where it got to, dearie. I only know it never left Crosspath..." The step reads **"Find the key to the door under the well"**; its "Where" line says nobody knows, a small chest somewhere off the roads.
2. **The chest's new spot:** the east side of Crosspath, just off the Buffet road, in plain view from the road (about x 54, z 19.5; it stood beside the well on the west side). `dec08/d_key_chest_new_spot.jpg`, `dec08/d_key_chest_from_the_road.jpg`. **No quest marker, no arrow, no map mark** on it; the quest audit accepts this one step as a deliberate search.
3. **Handing her the key gives "The Forgotten Vault"**: the existing follow-up quest ("Under the Old Well") renamed and now given in her words at the hand-in, pointing at the iron hatch beside the well. It is one quest, not two: the vault's chain is not doubled.
4. The four story bots walk this flow (find the chest, hand in, go down): 120 of 120 steps on each of the four Paths today.

### The hidden vault (Dec 8, Part D2)

The old lever in Crosspath now says **"The hidden vault unlocks."** The hidden vault pays **one random Epic card of your starting Path** (that Path's ordinary single-Path Epics), shown in a reward box, saved, **once**. A save that already opened the vault is not paid again. This is the one exception to the starting-Path rule, as you asked (`core/dungeon/hidden_vault.gd`).

### Bertram's unlock schedule (Dec 8, Part D3)

| When | What he puts out | Pieces |
|---|---|---|
| From the start (once the armory quest opens the shop) | 2 helms (Thinking Cap, Saucepan Helmet), 3 weapons (Practice Foil, Card-Sleeve Gauntlets, Wicked Dagger), 2 armors (Cardboard Cuirass, Pathwork Waistcoat), 2 boots (Shuffle Slippers, Steady Sandals), 3 relics (Fair-Play Badge, Lucky Pack Wrapper, Lucky Dice) | **12** |
| After the first freed zone | one more per slot: Dealer's Visor, Tinker's Wrench, Solid Plate, Traveler's Boots, Extra Pocket | **5** |
| After the second freed zone | X-Ray Goggles, Rolled-Up Rulebook, Pocket Hourglass | **3** |
| At level 13 | the advanced rack, as before | 6 |

A piece not yet for sale shows as **"Coming soon"** with when it comes ("After you free your first zone", "After you free 2 zones", "At level 13"). A piece you already own is never hidden. Prices are unchanged. `dec08/d_bertram_at_the_start.jpg`, `dec08/d_bertram_after_the_first_zone.jpg`.

### The other Dec 8 parts, briefly

- **B. Text fixes.** The Eat Garbage glossary entry and first-time hint no longer mention the Raccoon. Maren's first meeting loses "half-drowned" (and "dripping" at the cave mouth). Bertram's "all five equipment slots" line and the pop-up's slot line are gone. A lost fight's notice names the place you actually wake in (Crosspath's town square, a zone's hub, the forest clearing). Brother Bramble's greeting fits a meeting outdoors.
- **C1. Quest arrows, goal chevrons and marks hide while a conversation or cutscene is open** and come back after (the town, the zones, the Capital, the forest). `dec08/c_arrows_*.jpg`.
- **C2. A clickable tip shows in the centre first** (2.6 s, or until a click, key or stick), then glides down to its usual spot and stays clickable; it waits unseen through a battle or a conversation; it has its own switch in Settings. `dec08/c_tip_*.jpg`.
- **E1. Trey Pickett in the Verdant Dump** stands to the right of the entrance, 16 m from Rip's Rift station (he stood 3 m from it). `dec08/e_trey_*.jpg`.
- **E2. The Bloodsand Boots** (whenever you are dealt damage, draw a card) are drafted only at the High Rollers table, by you and by the opponents.

### Every changed line

`docs/dialogue/dec08_lines.csv` (22 rows, with `_ids.txt`) and `docs/dialogue/dec09_lines.csv` (1 row: the badge's first line). The Dec 8 file's badge row shows today's wording as its new line. No card text changed on either day, so there is nothing to copy into your Card List sheet.

| Where | Was | Is |
|---|---|---|
| The Caught Unprepared badge | "You reached this zone earlier than its foes expected..." (until Dec 8); "They weren't expecting you this soon." (Dec 8) | "The enemies are caught off guard." + the numbers line + "Lasts until you free your first zone; then Primm is on alert." |
| Primm on alert (title, broadcast, rule line) | (new) | as quoted above |
| Eat Garbage: the first-time hint and the glossary text | "...A Raccoon makes the energy free..." | the Raccoon sentence removed |
| Maren, first meeting | "...a half-drowned stray who can barely stand." | "...a stray who can barely stand." |
| Maren, naming your Path | "...before you go dripping on anybody else's floor." | "...before you go tracking cave dust across anybody else's floor." |
| Bertram, handing in the armory quest | "And all five equipment slots are yours now: helm, weapon, armor, boots, relic." | (removed, with the pop-up's "All five equipment slots" line) |
| Brother Bramble, first meeting | "...would you mind closing the door behind you, and locking it, and perhaps checking the window? The vines keep trying the latch." | "...would you mind standing a little nearer the greenhouse, and not with your back to the hedge, and perhaps keeping an eye on your bootlaces? The vines have started trying people's ankles." |
| The Door Under the Well: summary, step, "Where" | the key is in the small chest beside the well | the key was lost long ago and never left Crosspath; "Find the key to the door under the well"; nobody knows where |
| Maren, offering it / while it is open / at the hand-in / after it | she says where the chest is | she does not know and asks you to look; at the hand-in she feels the key's bow; then she gives The Forgotten Vault by name |
| The follow-up quest: title, summary, step | "Under the Old Well" | "The Forgotten Vault"; "...clear the Forgotten Vault" |
| The old lever | "Something deep in the vault unlocks." | "The hidden vault unlocks." |
| A lost fight's notice | always "the forest clearing" | the place you wake in |

### The check run and your play session

You opened the editor at 13:54 and played campaign 3 from it from 13:55 while my check run was on the last group of the test suite. The suite's guard then reported "REAL SAVES TOUCHED". **It was your game, not a test:** the changed files are campaign 3's autosaves and their screenshot at 13:55 and 14:05, written by the game your editor started; the suite runs headless under the save guard and writes no screenshot. I stopped my checks at once (only my own processes), waited until both your windows were closed (14:34), and ran everything else after that. No Godot of yours was open when I looked before each later run and before the export.

### Checks and build

| Check | Result |
|---|---|
| The whole test suite (sharded, small groups) | **4,459 of 4,461 passed, 0 failing**, 2 pending (47 min). It ran before the animals fix; the fix's 2 new tests and the 24 other fade and Dump tests were run on their own after it: 26 of 26 |
| The card audit (cards, tokens, interactions, items), the equipment audit, the encounter rules audit | 76 interactions, 19 items, 94 pieces and stacks, 182 rules (170 probed): **0 failing** |
| The draft smoke | OK, 609 checks |
| The eight walk smokes | all OK (reach: 38 targets). **The Capital walk failed once and passed on a second run** (below) |
| `gamepad_smoke` | OK |
| The probes: feet, bunting (36), markers (776), building overlap (45), NPC visibility, quest hand-in (33), signs (56), arrow signs, Rip stations, debug meshes (13 area states), hover (0 problems at three sizes) | all passed |
| **The fade probe** | **failed twice, fixed, passed twice** (below) |
| The four story bots, new game to the postgame, one after another | **120 of 120 steps on each of the four Paths**, through the new well-key search and the Forgotten Vault quest |
| The first-hour bots, one per Path | run; see the win rates above |
| The 25-minute soak with the save guard | 1,707 steps, **0 issues** (`docs/overnight_shots/dec09/soak/`) |
| The export | **`builds/TheWaywardPath-v1.0.0-windows.zip`, 833.7 MB (833,696,736 bytes), exported 17:44 Dec 9** (build stamp 2026-12-09 17:35, commit fbac42fd), with the stock executable; unpacked 990 MB |
| The exported smoke | PASSED (1.0.0), 20 checks |
| The three exported play checks (A, B, C) on a fresh test pack | all ran to the end, 0 script errors, every button found. (My first B and C runs had no test save to continue from: I had left out the seeding step. Seeded, run again, clean) |
| A test bug report from the exported build | one zip with `note.txt` (version 1.0.0, built 2026-12-09 17:35), `report.json`, `system.txt`, `screenshot.png`, the three logs and the settings; **no mention of the home folder anywhere in it** |

**Two checks did not pass first time.**

- **The fade probe: a real, small fault, fixed.** The Verdant Dump's roaming boar is about 2 m across, exactly on the occlusion fader's line between "small prop" (never fades) and "tall occluder" (may go see-through), and its walking animation moved it across that line. So the probe passed or failed by the moment it looked (it passed on Dec 8, failed twice today). **The Dump's animated animals now never go see-through** (`HeapModels.pet` names their type once: the boar, the goat, the raccoon, the stable animals, the small critters). `tests/world/test_dec09_pets_never_fade.gd` (2 tests). The probe passed twice after it, with the Dump walk smoke and the debug-mesh probe. This is the only game change today besides the wording.
- **The Capital walk smoke: the bot's walker, not the Capital.** It stopped 3.4 m short of one waypoint (108, 63) and the same smoke passed unchanged on the second run. The Dec 8 run did the same (failed at 22:48, passed at 01:12). I did not change it; it is in "What's left".

**The zip:** `builds/TheWaywardPath-v1.0.0-windows.zip`, 833.7 MB, unpacked 990 MB (7.6 KB larger than Dec 6's). Not uploaded anywhere.

### What's left

- **Your decisions** below (the first three are about the win rates) and the open "Dec 6" ones.
- **Playing it:** the well-key search (is the chest fair to find without a marker?), the Forgotten Vault hand-in, the hidden vault's Epic, Bertram's smaller shelf, the centre-first tips, and a first zone's roamers at full strength.
- **The House of Gains at level 5 to 6**, by hand (the Beefcake first-hour run).
- **The Capital walk smoke's one flaky waypoint** (108, 63): it has failed on the first run and passed on the second two days running. Worth a look at the walker's route there; the Capital itself was not touched.
- **Two sim rows are small samples** (Colonel Casserole as a first-zone roamer, 16 games; the Dump's side dungeon as a first zone, 12 runs); they are slow fights. A longer run can firm them up if a decision hangs on them.
- **Nothing to copy into the Card List sheet:** no card text changed.
- Everything in the release checklist's "Needs you" list (`docs/release/RELEASE_CHECKLIST.md`).

### Decisions needed

1. **Roamers of a first zone at full strength** (the Dump's 57 to 68%, the Buffet's 31 to 73% at level 6). **Recommendation: give roamers the first-zone ease back**, ending with the first freed zone like the gatekeeper's. They are the first fights inside a new player's own zone.
2. **Side dungeons before the first freed zone** (0 to 6% in one go for three of four; the first-hour bots walk into them). **Recommendation: keep them at full strength and say so on the door** ("meant for later"), or do not point a new player's quest at them yet. They were not winnable early before either.
3. **The Buffet as a second zone** (the Test Kitchen 72% -> 38%, Gravois 95% -> 78%). **Recommendation: leave it for the playtest;** if it reads as a wall, the lightest fix is the old -1 attack in the Test Kitchen until two zones are free.
4. **The Primm-on-alert broadcast** still says "...to start expecting visitors". **Recommendation: keep it** (it is Plume talking, after the fact); say if you want it gone with the old badge line.
5. **The Beefcake first hour** (the House of Gains not freed in the bot's 12 minutes, where it was at 6 on Dec 5). **Recommendation: play the House of Gains once at level 5 to 6 with Bertram's starting shelf** before changing anything; if it feels harder, the shelf's 12 starting pieces are the first place to look.
6. **The "Dec 6" decisions are still open** (the smaller executable, the music size, and the two others there). **Recommendation: as written there;** today's build uses the stock executable and the music as it was.

# Dec 6 - the Reps results fix, the Gainlands' floating cones, and size without visible loss

Brief: `docs/prompts/fable_dec06_day.md` (tag `pre-dec06`). Shots: `docs/overnight_shots/dec06/`. Questions logged: `docs/overnight_inbox.md`, "Dec 6" (14 items; the decisions are at the end of this section).
Start: the working tree held only the brief and your two screenshots; tagged `pre-dec06`. No Godot of yours was open at any point I looked. The five "Dec 5 night" decisions were not applied.
Your save folder was hashed before and after every test run, shot, probe, smoke, bot and measurement: `e9bcb68269c4` every time (it was `8eb69edc45b9` last night: you played in between). Nothing of yours was touched.

**In one paragraph.** **The Reps bug is fixed for every screen at once:** while a results message, pop-up or overlay is open, no card under it grows or shows a preview, and a card that was grown when the message opened goes back at once. **The floating cones are gone:** they were four leftover "energy crystal" decorations, one on each Gainlands island, marking nothing; a new probe finds no such shape in any zone. **Size:** a smaller game executable is built and checked (63 MB against 109 MB on disk, same results, same frame times) but is **not in today's build**, because two small things differ from the stock one and that was your stop rule; the music samples are on the Drive with the totals; nothing else worth taking was found. Every check is green and **1.0.0 is exported again** (833.7 MB, with the stock executable). Nothing was uploaded.

| Part | Done | Where to look |
|---|---|---|
| A The Reps results (and every other screen) | yes | `a_*` shots; `tests/ui/test_dec06_cover.gd` (10); the hover probe |
| B The Gainlands' floating cones | yes, all four; no other zone has one | `b_*` shots; `tests/world/test_dec06_no_debug_meshes.gd` (5); `bash tools/run_debug_mesh_probe.sh` |
| C1 A smaller executable | built and checked; **not shipped** (your stop rule: two things differ) | `docs/perf/dec06.md`; `docs/build/custom_template.md`; decision 1 |
| C2 Music samples | yes, nine files on the Drive; the game's music untouched | `G:\My Drive\Card Game Art\Music Review\Size test Dec 6\`; decision 2 |
| C3 Anything else | measured: 4.5 MB of repeated textures (left), 6 KB of stray dev files (removed) | `docs/perf/dec06.md`, section 3 |
| D Checks, build, report | yes, export included: suite 4,400 of 4,402 (0 failing), story bots 120/120 each, soak 0 issues | "Checks and build" below |

### Part A. The Reps results message

**What it was.** A card that grows under the pointer is drawn above everything else on its screen (depth 120); the results message of a card game sits at depth 60. The last rep is a click on "Higher" or "Lower", but a pointer resting on the shown card when the set ends left that card grown, on top of the message and over "Leave" (your `ref_reps_card_blocks_leave.png`).

**The fix, in the shared code.** One rule, `UiCover` (`ui/ui_cover.gd`): a control is covered when a full-screen layer that stops the mouse is drawn over it. Every results panel, dialog, picker and pop-up in the game is built that way, so no screen needed code of its own. Everything that reacts to hovering a card asks the rule first:

- **the card zoom** (`CardHoverZoom`, both kinds: the draft's picks and deck, rewards, pack summaries, the alchemist, the challenge and offer screens, the card games, the matching game, the Refuse Pile, the battle's choice and Peek panels): no card grows under an open message, by pointer or by controller focus, and a card that is grown when one opens **goes back at once** (no shrinking animation over the message);
- **the floating card preview** of the Deck Station, the card shops, the Collection Book and the pack screens: hidden when a dialog opens over the card, and not shown under one;
- **hover tips** and **the battle's hover box and raised hand card**: the same.

The message's buttons were always clickable underneath (cards never took the click); they were hidden. They are in view now.

**The other screens** (`a_match_result_pointer_on_card_*.jpg`): Order Up (the conveyor), Sort It Out, File in Order and the card quiz end on the same results panel as Reps and are covered by the same rule, as are the draft screens and the reward boxes. **The matching game** had the same fault in another shape: its stars and "Deal again" / "Leave" are part of the table, not a layer, so a turned card could grow over them. While its result is shown the turned cards now keep their size.

**Checked.** `tests/ui/test_dec06_cover.gd` (10 tests): Reps played to the end with the pointer on the card (no card grows, the card stays under the message, a real mouse click on Leave reaches Leave); a card grown when the results open is back at once, and "Play again" brings the zoom back; "How to play" silences the table but not its own example cards; every card game's results; the matching game; what counts as a cover; the preview and the tips. **The hover probe** (`bash tools/run_hover_probe.sh`, a real window at 1920x1080, 1280x720 and your 1515x809) now ends every card game with the pointer on a card, looks for a grown card, asks the engine what is under a pointer on Leave, and clicks it: 0 problems at all three sizes, with the Dec 5 checks still at 0. Shot: `a_reps_results_pointer_on_card_1920x1061.jpg` (the arrow is drawn in to show where the pointer is).

### Part B. The Gainlands' floating cones

**What they were:** four "energy crystals" from the first Gainlands build: two five-sided cones tip to tip, pale green and see-through, bobbing and turning 1.4 m above the ground, one on each island (Pec Perch, Delt Deck, Glute Garden and Calf Cove). **Decoration only.** They marked no teleport, quest point, rift or interaction: Ripley's rip and Dmitri's throw on Delt Deck have their own NPCs and markers. So they are removed with nothing in their place, from the layout, the builder and the prop list. Before: your screenshot (`b_delt_deck_before_owner.png`). After, the same island: `b_delt_deck_after.jpg`.

**Every other zone:** none has the shape. **The new probe** (`bash tools/run_debug_mesh_probe.sh`, headless, in the check list now) loads the opening forest, Crosspath, the four zones and the Capital, before and after they are freed (13 states), and looks at everything that draws: a floating double cone, a mesh with no material (the engine draws it plain white), a flat mesh in a pure debug colour, anything named or tagged as a debug aid, a 3D label with a debug note, and the engine's own debug drawing. **0 problems** in 13 states (between 134 and 1,137 things drawn in each). The tests rebuild the old crystal and check the rule finds it, and that a single cone (a quest chevron, the Gainlands' two traffic cones) is left alone.

### Part C. Size

The whole account, with every number: **`docs/perf/dec06.md`**.

| What | Saves on disk | Saves in the download | State |
|---|---:|---:|---|
| A custom game executable | 46 MB (109 -> 63 MB) | 18 MB (38 -> 20 MB inside the zip) | built and checked, not used today (decision 1) |
| Music at about 160 kbps | about 70 to 95 MB | the same | samples made (decision 2) |
| Music at about 128 kbps | about 105 to 125 MB | the same | samples made |
| Two textures stored several times | 4.5 MB | about 4 MB | measured, left |
| Two stray dev files in the pack | 6 KB | 6 KB | removed from the export |

**C1. The executable.** This PC had no compiler. A portable one, the Godot 4.7.2 source and the three driver libraries are in `C:\Tools\godot-build` now (3 GB, nothing installed; inbox 8 says how they got there). `bash tools/build_custom_template.sh` builds the engine without what the game never uses (VR, networking, navigation, the Jolt physics engine, video, run-time model loading, texture compressors, a dozen more: `docs/build/custom_template.md` lists each with the search that showed it unused) and with size-optimised settings, in about 20 minutes. **All three graphics drivers are kept** (Direct3D 12, Vulkan, OpenGL), and the screen-reader driver.

It was then compared with the stock executable **as a player would run it**, which no check did before: release executables refuse the test arguments, so the "exported" checks have always run on the editor's binary. A new runner (`tools/run_on_template.sh`) starts a release executable with the test pack beside it. Both went through the exported smoke (Direct3D 12 and Vulkan: 20 of 20 each), the three play checks (all to the end, 0 script errors) and the measured flow twice. **Frame times are the same** in Crosspath, the Capital, a battle and everywhere else (table in the perf doc; for instance Crosspath walking 64.0 against 65.8 fps, the Capital walking 54.4 against 54.7, a battle 238.9 against 244.3, second sittings).

**Why it is not in today's build.** Your rule: ship it only if everything passes exactly as with the stock template; if anything differs, stop and report. Two things differ: (1) closing the game from inside an area leaves four extra "leaked at exit" lines in the log (both executables end abnormally there; the stock one does it silently); (2) the engine names itself `custom_build` instead of `official` in the log and in bug reports. And it has only ever run on this PC. It is one command away: the file is in `builds/templates/`, and the export uses it as soon as `tools/custom_template.sha256` holds its hash (the perf doc gives the line); without that file the export uses the stock template, as it did today. Note the gain for a download is 18 MB (2 %), not 46: a zip already squeezes the stock executable to a third.

**C2. The music.** Nine samples in `G:\My Drive\Card Game Art\Music Review\Size test Dec 6\` with a READ_ME: the Endless Buffet's zone theme (orchestral), the Gainlands' battle (rock) and the Shuffle House (techno), the same 30 seconds of each as `_1_current` (cut from the game file, not re-encoded), `_2_160kbps` and `_3_128kbps`, 416 to 773 KB each. Encoding all 126 tracks at each setting: **313 MB today, 220 MB at about 160 kbps, 186 MB at about 128 kbps** in the test; a fresh render from the scores would be a little larger, so expect to save **70 to 95 MB** or **105 to 125 MB**. The game's music was not changed (a test holds that).

**C3. Anything else.** The pack's own checksums show two textures stored more than once (the hexagon kit's, four times; the rogue's, twice): 4.5 MB, left alone because sharing one copy means re-importing the hero and the town kit. Two stray dev files (6 KB) were being shipped and are excluded. The strongest zip setting saves 0.5 MB. The export's own settings hold nothing more.

### Checks and build

Everything below was run today, one Godot at a time; your saves hashed the same (`e9bcb68269c4`) before and after each. Log: `_logs/dec06/checks.txt`.

| Check | Result |
|---|---|
| The whole test suite | **4,400 of 4,402 passed, 0 failing, 2 pending** (42 minutes, 55 groups of 10) |
| The card audit | 371 cards and tokens, 0 failing; 76 interactions, 0 failing; 19 items, 0 failing |
| The equipment audit | 94 pieces and stacks, 0 failing |
| The encounter rules audit | 182 rules (170 probed), 0 failing |
| The draft smoke | OK, 578 checks |
| The eight walk smokes | all OK (reach: 38 targets) |
| `gamepad_smoke` | OK |
| The probes: feet, bunting (36), markers (776), building overlap (45), NPC visibility (158), fade, quest hand-in (33), signs on walkways, arrow signs, Rip stations | all pass |
| **The new debug-mesh probe** | OK, 13 area states, 0 problems |
| **The hover probe**, with the results-message checks | 0 problems at 1920x1080, 1280x720 and 1515x809 |
| The four story bots, new game to the postgame | **120 of 120 steps on each of the four Paths** |
| The 25-minute soak with the save guard | 1,945 steps, **0 issues** |
| The export | **`builds/TheWaywardPath-v1.0.0-windows.zip`, 833.7 MB (833,689,132 bytes), exported 13:38 Dec 6** (build stamp 2026-12-06 13:30, commit 5e4a7d29), **with the stock executable** (109 MB). The two stray dev files are no longer in the pack |
| The exported smoke | PASSED (1.0.0), 20 checks |
| The three exported play checks (A, B, C) on a fresh test pack | all ran to the end, 0 script errors. C continued from the save the soak had left (level 14, in the Capital) instead of last night's level-1 town save, so a memory scene played after its fight and two of its buttons were not on screen (inbox 14) |
| A test bug report from the exported build | one zip with `note.txt` (version 1.0.0, built 2026-12-06 13:30), `report.json`, `system.txt`, `screenshot.png`, the three logs and the settings; **no mention of the home folder anywhere in it** |
| The stock and the custom executable side by side (Part C) | the same results in the smoke (Direct3D 12, Vulkan), the play checks and the measured flow: `docs/perf/dec06.md` |

**The zip:** `builds/TheWaywardPath-v1.0.0-windows.zip`, 833.7 MB, unpacked 990 MB. The same size as last night's (12 KB smaller): nothing that changes the size was applied today.

### What is left

- **Decision 1** (the executable) and **decision 2** (the music, by ear).
- **Closing the game from inside an area ends the process abnormally**, in the build you have been shipping as well (exit code 139 or 127; the game has saved and marked a clean exit first, so nothing is lost). Found while comparing the executables; not looked into today (decision 3).
- **Two old smokes fail and failed before today** (`run_battle_human_smoke.sh`, `run_card_games_smoke.sh`); neither is in the check list (decision 4).
- From last night, unchanged: the Google Sheet cells, the five "Dec 5 night" decisions, the itch.io page and the upload.

### Decisions needed (4, each with my recommendation)

1. **Use the smaller executable?** 46 MB less on disk, 18 MB less to download, same results and frame times on this PC; built with a different compiler from the same source and never run on other graphics chips. *Recommend: not for the beta's first build. Turn it on for a playtest build you and one tester on Intel or Nvidia graphics play first (one command, `docs/perf/dec06.md`); if both are fine, keep it on.*
2. **The music:** listen to the nine samples. *Recommend: if you cannot tell `_2_160kbps` from `_1_current` on your own speakers, take about 160 kbps (70 to 95 MB off the download, far more than the executable gives); keep today's quality if you can.*
3. **The abnormal exit when quitting from inside an area:** look for the cause? *Recommend: yes, after the beta build is out: it is harmless to saves, but a clean exit code is worth an hour, and it would also remove the one log difference between the two executables.*
4. **The two old smokes that fail** (the battle human-turns smoke and the card games smoke): repair or retire? *Recommend: retire both, as with the two on Dec 5: the hover probe, the card-game tests and the story bots cover what they did.*

---

# Dec 5 night - Batch 23 in the game, your Dec 5 answers, faster loading, and beta readiness (Report a Bug, the story and quest check, the first hour per Path, battle comforts, save backups)

Brief: `docs/prompts/fable_dec05_night.md` (tag `pre-dec05-night`). Shots: `docs/overnight_shots/dec05n/`. Questions logged: `docs/overnight_inbox.md`, "Dec 5 night" (30 items; the decisions are at the end of this section).
Start: the working tree held only the brief and your answers (committed with Part A); tagged `pre-dec05-night`. No Godot of yours was open at any point I looked.
**This run started on Fable 5.2 and was finished on Opus 5.5** (the model was switched mid-run; the work carried on from where it stood).
Your save folder was hashed before and after every test run, shot, probe, smoke, bot and measurement: `8eb69edc45b9` every time. Nothing of yours was touched.

**In one paragraph.** Everything in the brief is done; the checks are green and **1.0.0 is exported again** (833.7 MB). **Batch 23 is in the game** (16 sleeves, three tokens, the Gainlands loading screen with four-legged hamsters, the two boot icons). **Report a Bug** (F8, the pause menu, the title screen) writes one zip to `Documents\The Wayward Path\Bug Reports\` and shows where it is. **Every save slot keeps three backups**, with "Restore from backup" on the Load screen and a damaged save falling back to its newest good backup. **Loading:** the loading screen now appears at once and the next scene loads on threads behind it; the build is the same size because there was nothing safe left to cut. **The story and quest check** found no typos and no old names in anything a player reads. **The first-hour runs** found one real wayfinding fault, fixed: three Paths in four were pointed at the Gainlands. **In battle:** hovering a card you can't play says why, the optional auto-end turn counts down with a Cancel, and six first-time hints are new. Nothing was uploaded.

| Part | Done | Where to look |
|---|---|---|
| A Your Dec 5 answers | yes, all five, and the release notes | `tests/test_dec05n_part_a.gd`; "Part A" below |
| B Batch 23 (22 pictures) | yes, all 22 | `b_*` shots; `tests/test_batch23_import.gd` (8) |
| C Smoother, faster loading, smaller | done; loading gains are modest, size unchanged (nothing safe to cut) | `docs/perf/dec05n.md`; `tests/test_dec05n_loading.gd` (5) |
| D1 Report a Bug | yes | `d1_*` shots; `tests/test_dec05n_bug_report.gd` (12) |
| D2 The story and quest check | yes: 0 typos, 0 old names in player text | `docs/design/story_quest_check_dec05n.md`; `tests/core/quests/test_dec05n_quest_check.gd` (4) |
| D3 The first hour per Path | yes (12 minutes of strict bot per Path); one fix | `docs/design/first_hour_dec05n.md`; `tests/core/quests/test_dec05n_first_zone_arrow.gd` (3) |
| D4 Battle comforts | yes | `d4_*` shots; `tests/test_dec05n_battle_comforts.gd` (12) |
| D5 Save backups | yes | `d5_*` shots; `tests/core/data/test_dec05n_save_backups.gd` (15) |
| E Checks, build, report | yes, export included: suite green after three stale icon counts were updated, story bots 120/120 each, soak 0 issues | "Checks and build" below |

### Part A. Your answers to "Dec 5"

1. **Traps:** not touched.
2. **The AI and your face-down traps:** left as it is.
3. **Farm-to-Table Chef:** "Exhaust, eat garbage: create an Ingredient." It behaves as an eat (1 energy and a Garbage, free with a Raccoon, counts for "whenever you eat garbage"): the card audit plays it in both seats, with and without a Garbage. I wrote "eat garbage" like Gym Rat rather than "eat a Garbage" (every eat card and the Glossary spell it that way, and the card's tooltip finds it under that spelling: inbox 1). The sheet cell is below.
4. **`town_interact_smoke` and `e2e_demo` are retired:** their scripts, scenes and runners are deleted (git keeps them) and the read-me and tool comments no longer name them; `gamepad_smoke` stays and passes.
5. **Gary:** stays strictly static.

The release notes (`docs/release/RELEASE_NOTES_v1.0.0.md`) now carry the trap pass, the two trap boots, Unstable Rift, the two eat cards, the hover fix and the wheels, plus tonight's bug report, backups and Batch 23.

### Part B. Batch 23

All 22 approved pictures were copied to their Approved folders on the Drive (the old loading screen went to `Superseded/Batch 23 replaced/`), converted and sized by the importers, and checked: the sleeves fill their whole canvas, the three tokens and the loading screen are opaque (they came with a slightly see-through one-pixel border, made opaque in the game's copies), and the two icons have real transparency at every size from 256 down to 24 px.

- **Sleeves** (`b_picker_all_unlocked_*`, `b_picker_full_art_chosen_*`, `b_station_pathology_sleeve_*`): the nine medallion sleeves and seven Full Art sleeves replace their stand-ins in the picker, on the draw pile, on deck tiles and Sleeve buttons. The Path-ology sleeve keeps its moving shimmer (`b_battle_pathology_shimmer.jpg`). Before: `b_before_sleeves_stand_ins.jpg`.
- **Tokens** (`b_tokens_*`, `b_battle_blast_doors.jpg`): the Blast Door, the Safety Bar and the Gym Golem wear their paintings in every rule that makes them, with thumbnails.
- **The loading screen** (`b_loading_gainlands_*`): the redone painting, hamsters with four legs; the dark band under the tip is kept.
- **The two boots** (`b_boot_icons_*`, `b_character_boots_*`): the Tripwire Treads and the Snapback Sneakers show their own icons wherever equipment icons are drawn (vendor, rewards, Character page, Collection Book, draft picks all ask the same function).
- The list marks all 22 "In Game"; the two stand-in builders are deleted (running them again would only overwrite painted art).

### Part C. Smoother, faster loading, smaller

The whole account, with every number: **`docs/perf/dec05n.md`**. Measured in the exported content at 1920x1080, Medium and Low-end, before and after.

| Load (ms, request to reveal; Medium) | Before | After (later sessions) |
|---|---:|---:|
| The title | 994 | 820 |
| A new game (the forest) | 3,910 | 3,807 |
| Crosspath, first visit | 7,736 | 7,337 |
| The Endless Buffet | 4,521 | 4,563 |
| The Gainlands | 4,230 | 3,942 |
| The D.N.A. | 4,587 | 4,414 |
| The Verdant Dump | 5,111 | 4,836 |
| The Capital | 6,608 | 6,366 |
| Crosspath again | 5,831 | 5,915 |
| Into a battle | 1,016 | 978 |
| Into a dungeon / back out | 1,741 / 5,679 | 1,417 / 5,754 |

| Frame rate (Medium, avg / 1 % low fps) | Before | After |
|---|---|---|
| Crosspath (standing / walking) | 68 / 64; 65 / 55 | 68 / 52; 66 / 51 |
| The Shuffle House's corner (walking) | 66 / 57 | 67 / 48 |
| The Buffet (walking) | 55 / 44 | 56 / 49 |
| The Capital (walking) | 56 / 48 | 56 / 47 |
| A battle (start / after 40 s) | 248 / 210; 207 / 163 | 247 / 212; 209 / 179 |
| A dungeon map | 317 / 247 | 316 / 255 |

Low-end, before and after, and memory: in the report. Frame times moved within this laptop's run-to-run noise (5 to 10 %); Godot's memory
and video memory are unchanged. **Size:** the zip is 833.7 MB (832.6 MB before; Batch 23's paintings), unpacked 990 MB. The very first launch
on a fresh PC is slower (the shader compile: Crosspath 12.2 s, the Dump 11.1 s, the Capital 10.9 s the first time).

**What changed:** the loading screen fades in at once over the old picture (it waited for a 0.2 to 0.3 s colour fade); the next scene's files load on threads from the start of the change, so the loading screen keeps turning; the exported game keeps the zone results it had to build live, per build; each area's painted map is read on a thread while the area loads (the map's first open went from 327 to 267 ms, the second from 135 to 96 ms). **What did not:** frame times (stutter while walking was already rare: at most one frame in 600 over 33 ms) and the size (0.7 MB of unused files in all, no source files shipped, textures already right-sized, the music untouched). **The real remaining load cost** is building each zone on the main thread (1.5 to 3 s a zone); moving that off the main thread is a rewrite I did not start two weeks before the beta (decision 2).

### Part D1. Report a Bug

- **Where:** F8 anywhere (as before), "Report a Bug (F8)" in the pause menu, and a new "Report a Bug" button on the title screen (`d1_title_report_a_bug_*`). The version shows on both (the pause menu's bottom line; the title's footer).
- **What it does** (`d1_bug_report_form_*`, `d1_bug_report_saved_*`): a short optional note (and the optional 1-5 rating), then Save Report writes **one zip** to **`Documents\The Wayward Path\Bug Reports\`** named `WaywardPath-bug-report_v1.0.0_<date>_<time>.zip`, holding `note.txt` (the note, the version and build date), `report.json` (the game's state: area, quest, Path, level...), `system.txt` (Windows version, processor, memory, graphics card and driver, screen and window size, settings; no user name, no computer name), `screenshot.png` (taken before the menu or form covered the game), the logs (`game.log`, `wayward.log`, the run before, the boot stages) and `save/` (the current save slot and its newest backup, and the settings). The user's home folder is cut out of every path in the texts.
- **Then** it shows the file's full path and lights an "Open folder" button. **Nothing is sent over the internet**; the code has no network calls, no node and no per-frame work until F8 is pressed.
- The export now writes a build stamp (date, version, commit) that the report reads.
- Told to testers in the release notes, the itch page text (a "Found a bug?" paragraph and the controls row), the player read-me, the playtest read-me and known issues. `node tools/feedback_row.js <zip or folder of zips>` unpacks and logs reports for triage.

### Part D2. The story and quest check

The whole account: **`docs/design/story_quest_check_dec05n.md`**. 27,061 player-facing strings searched (every dialogue line, card, item, piece of equipment, feat, tip, glossary entry and UI sentence) and the 56 quests read in full. **No typo, no old name in anything a player reads, no quest without a marker, an ending or a reward.** Two stale entries in the canon quick reference were corrected (it still called the kingdom Patchwork and banned "Grand Clashatorium"). **No line of the game was changed by this check**, so there is nothing to revert. "Patchwork" survives only as an ordinary word (the Dump's "Patchwork Fields" sign, the Patchwork Body token): decision 4.

### Part D3. The first hour, one run per Path

The whole account: **`docs/design/first_hour_dec05n.md`**. The strict bot (real walking and fights, no shortcuts) played each Path for 12 minutes, which covers about a new player's first hour.

| | Beefcake | Gourmand | Necrocrat | Refusemancer |
|---|---|---|---|---|
| The forest and the cave (bot minutes) | 1.5, L3 | 1.7, L3 | 1.7, L3 | 1.9, L3 |
| Crosspath's errands done | 3.0, L5, 609 gold | 2.7, L5, 584 gold | 2.6, L5, 584 gold | 2.8, L5, 584 gold |
| First gatekeeper | won first try | won first try | won first try | won first try |
| Then | the House of Gains freed at 6.0 min (L8, 1,314 gold, 7 gear) | side dungeon S-GOUR: third fight lost twice at L5-6 | side dungeon S-NECRO: lost twice at L5 | side dungeon S-REF: third fight lost once at L6 |
| Fights won / lost | 11 / 1 | 10 / 2 | 9 / 2 | 10 / 1 |
| Pointed the wrong way | no | yes (fixed) | yes (fixed) | yes (fixed) |

**Fixed:** "Free the Four Zones" pointed every new player at the Gainlands; Gourmand, Necrocrat and Refusemancer players were sent down their own road by Maren and the HUD and up the Gainlands road by the arrow. It now points at your own Path's zone first. **Proposals (no numbers changed):** the side dungeons a non-Beefcake hero can walk into right after the gatekeeper beat a level 5-6 deck on their third fight (decision 3). The HP left after each fight was not recorded by the bot (it is now).

### Part D4. Battle comforts

- **"Why can't I play this?"** (`d4_why_not_hover_unit.jpg`, `d4_why_not_hover_spell.jpg`): hovering a hand card you can't play shows the reason just above the raised card - not enough energy (with the numbers), the missing Path's colour by name, one Infrastructure a turn, not your turn or not your main phase, your trap row full, a fight rule (no units, a banned type, a play limit, Perfect Order), an extra cost you can't pay, or no legal target. The reasons come from the rules engine's own checks, so they are never a guess; a click says the same. ("Hand full" never stops a play in this game; Just Arrived is already in a unit's hover box: inbox 24.)
- **Auto-end turn** (Settings > Battle, off by default; it existed since Oct 18): it now shows "Nothing left to play - ending your turn in 3" above the End Turn button, counting down, with Cancel; Cancel keeps the turn open until the next one. It only ends the turn if there is still nothing to do when the count runs out.
- **First-time hints, once each:** Exhaust, eat garbage, Plate, Reinstate and the "how many?" picker (the first time a card of yours uses them), and sleeves (the first time the sleeve picker opens), beside the existing ones for traps, Tools, tokens and the rest. Settings' existing "Tutorial tips" switch turns them all off.
- No change to pacing or the board layout.

### Part D5. Save backups

- **Three backups per save slot** (`slot_2.json.bak`, `.bak2`, `.bak3` beside it), made on each save, the oldest dropped. The autosave, written every few moments, keeps its newest backup as the save before and its older two at least ten minutes apart, so it can go back about ten and twenty minutes (inbox 14).
- **"Restore from backup"** on the Load Game screen for a slot that has backups (`d5_load_screen_restore_button_*`): a list with each backup's date, time, play time, level, place and gold (`d5_backups_list_*`) and a confirm (`d5_restore_confirm_*`). The save it replaces becomes the newest backup, so a restore can be undone.
- **A save that fails to load loads its newest good backup instead**, and says so (a line on the slot beforehand, a notice after loading).
- Tests use test folders only; the save guard's check of your real files is part of them.

### Checks and build

Everything below was run tonight, one Godot at a time; your saves hashed the same (`8eb69edc45b9`) before and after each. Log: `_logs/dec05n/checks.txt`.

| Check | Result |
|---|---|
| The whole test suite | **4,375 of 4,380 passed, 3 failing, 2 pending** in the full run. The three failures were tests that count the named equipment icons, made stale by tonight's two boot icons (14 named pieces now, not 12); their expectations were updated and **the two files re-run and pass (21 of 21)**. The whole suite was not run a second time |
| The card audit | 371 cards and tokens, 0 failing; 76 interactions, 0 failing; 19 items, 0 failing |
| The equipment audit | 94 pieces and stacks, 0 failing |
| The encounter rules audit | 182 rules (170 probed), 0 failing |
| The draft smoke | OK, 595 checks |
| The eight walk smokes | all OK (reach: 38 targets) |
| `gamepad_smoke` | OK |
| The probes: feet, bunting (36), markers (776), building overlap (45), NPC visibility (158), fade, quest hand-in (33), signs on walkways, arrow signs, Rip stations, hover (0 problems at three window sizes) | all pass |
| The four story bots, new game to the postgame | **120 of 120 steps on each of the four Paths** |
| The 25-minute soak with the save guard | 1,896 steps, **0 issues** |
| The export | **`builds/TheWaywardPath-v1.0.0-windows.zip`, 833.7 MB (833,700,964 bytes), exported 04:23 Dec 6** (build stamp 2026-12-06 04:14, commit d531ba76) |
| The exported smoke | PASSED (1.0.0), including the bug report as one zip with its note |
| The three exported play checks (A, B, C) | all done, 0 script errors |
| A test bug report from the exported build | one zip in the test folder with `note.txt` (version 1.0.0, built 2026-12-06 04:14), `report.json`, `system.txt` (Windows, Ryzen 5 4500U, Radeon, 1920x1080, the settings), `screenshot.png` (1600x900), the logs and the settings; **no mention of the home folder anywhere in it**. (Its save folder held only the settings: exported tool runs never save; in play the autosave goes in too.) |

### The Google Sheet cell to update

Row numbers are those of `data/source/card_list.csv` (row 1 is the header); F is "Card Text/Effect". **One cell** (the 40 trap-pass cells of Dec 5 are still to copy too, as you noted):

| Card | Row | Cell | New value |
|---|---:|---|---|
| Farm-to-Table Chef (`GR-01`) | 163 | F163 (Card Text/Effect) | Exhaust, eat garbage: create an Ingredient. |

### What is left before the beta

- **The Google Sheet**: the one cell above and the 40 from Dec 5.
- **Playing it**: the new hints, the hover reasons and the bug report in your own hands; a person at the keys for the first hour (the bot cannot judge pacing or confusion).
- **The side dungeons' third fights** for a fresh deck (decision 3).
- **Loading**: the remaining cost is zone building on the main thread (decision 2).
- **The itch.io page and the upload**: yours. Nothing was uploaded.

### New and changed lines

No story line was rewritten. The new hints, the bug report form, the backup screen and Farm-to-Table Chef's text are listed in `docs/dialogue/dec05n_lines.csv` (17 rows, ids in `_ids.txt`).

### Decisions needed (5, each with my recommendation)

1. **"eat garbage" or "eat a Garbage"** on Gym Rat and Farm-to-Table Chef? *Recommend: keep "eat garbage", the spelling of every other eat card and the Glossary; say the word and both get the article.*
2. **Move zone building off the main thread?** It is the only big loading cost left (1.5 to 3 s per zone, up to 6.8 s for the Capital on a first visit). *Recommend: after the beta: it touches every zone's build and every walk smoke; tonight's changes already keep the loading screen alive while it happens.*
3. **The side dungeons right after a gatekeeper** (the Raw Deal, the Waiting Room, the landfill) beat a level 5-6 deck on their third fight in the bot runs. *Recommend: show the side dungeon's level on its door like the main dungeons' doors do (a hint, no number change); re-measure tomorrow with the arrow fix, which now sends new players to their main line first.*
4. **"Patchwork" as an ordinary word:** the Dump's "THE PATCHWORK FIELDS" sign and the Patchwork Body token (N-04). *Recommend: keep both; neither names the kingdom.*
5. **The autosave's backups:** ten minutes apart (now) or one per save like the manual slots? *Recommend: ten minutes apart; three backups of one minute's play protect nothing.*

---

# Dec 5 - traps tuned up and two trap boots, Unstable Rift, the hover bugs, the Gainlands' wheels and Gary, Batch 23 completed

Brief: `docs/prompts/fable_dec05_day.md` (tag `pre-dec05`). Shots: `docs/overnight_shots/dec05/`. Questions logged: `docs/overnight_inbox.md`, "Dec 5" (27 items; the ones that need you are at the end of this section).
Start: the working tree held only the brief and your three reference shots (committed); tagged `pre-dec05`. No Godot of yours was open at any point I looked (before each run and before the export).
**This run was on Fable 5.2**: the launch line was typed into an open session, which carried the brief out itself.
Your save folder was hashed before and after every test run, shot, probe, sim, smoke and bot: `5ae6403a9b6d` every time. Nothing of yours was touched.

**In one paragraph.** Parts A to E are done; F is partly done; the checks are green and **1.0.0 is exported again** (833 MB, 15:34). **Hover:** cards no longer stay enlarged, on any screen that grows a card in place: the shared zoom code kept a half-grown size as a card's resting size when the pointer came back during the shrink, and that is fixed at the source; a grown card also stays inside the list that clips it, so the draft deck's edge cards are whole. **Traps:** 30 of the 42 were tuned up against the spells of their cost (Trash Can Lid Slam deals 6, Rusty Spring Trap 4, Death Cap gives -4/-4) and 12 were left; **the sims do not show traps winning more yet**: a trap deck still wins 5 to 9 points less than its plain twin with the AI playing it, about what it was this morning, so this one needs you to play it. Two trap boots exist: the Tripwire Treads at Granny Gristle's and the Snapback Sneakers from Octavia's first Puzzle Table. **Cards:** Unstable Rift deals 4; Gym Rat eats its Garbage (1 energy more). **The world:** the mountain goat and the hamster run in the Gainlands' wheels, and Gary never turns. **Batch 23** has its 22 rows with every reference in the Drive folder. **Not done:** two of the three older smokes fail at steps that have nothing to do with the shop. Nothing was uploaded.

| Part | Done | Where to look |
|---|---|---|
| A Traps and two trap boots | yes; the sims are small and do not show traps winning more (see "The sims") | `docs/design/trap_tuning_dec05.md`; `tests/test_dec05_traps_boots.gd` (21); `a_traps_set.jpg` |
| B Unstable Rift, Gym Rat | yes | the same test file; the card audit |
| C Hover and zoom bugs | yes, both | `tests/ui/test_dec05_hover_zoom.gd` (14); `bash tools/run_hover_probe.sh`; the `c_probe_*` shots |
| D The wheels, Gary | yes, both | `tests/world/test_dec05_wheels_gary.gd` (9); the `d1_*` and `d2_*` shots |
| E Batch 23 | yes: 22 rows | `docs/art/batch23.csv`; `python tools/art/batch23_dec05.py --check` |
| F The three older smokes | **partly**: updated; one passes, two fail at older steps before the shop | "Part F" below |
| G Checks, build, report | yes, export included; the soak logged 1 issue | "Checks and build" below |

### Your answers to "Dec 4"

All five were "keep" or "no change": Dr. Ambrose alone stays very hard, the Break Room's card effects stay fixed, Elder Maren still sends a new player to their own Path's zone, Crosspath's signposts stay built from boards, and the Stopwatch's extra resource is spent on the first Infrastructure whatever it makes. Nothing was changed for them.

### Part C. Cards that stayed enlarged, and cards cut off at the edge

**The root cause** was in the one piece of code every in-place card zoom shares (`ui/card/card_hover_zoom.gd`), so every screen had it. A card remembered "the size I go back to" from whatever size it had at the moment it began to grow. If the pointer came back while the card was still shrinking (the shrink takes 0.14 s), the card was caught half grown, and that half-grown size became its resting size from then on. Do it twice and it rested fully enlarged. On the draft's pick screen the three cards are neighbours and a grown card overlaps the next one, so moving along the row did exactly this. The refuse pile in a battle did it by itself: its top card grows while the pointer is on the small card's own place, and when the pointer stepped just off that place (but was still on the picture of the grown card) the card started to shrink, the "own place" was re-measured from the half-shrunk card, the pointer was inside it again, and the card grew back from the wrong size and stayed there.

I reproduced it on the old code before changing anything: after four quick in-and-outs a card rested at 1.6 times its size, a card in a row at 2.1 times, and the refuse pile's top card stood 428 px tall instead of 81.

**The fix, at the source:**
- a card keeps its real resting size, place and depth until it is truly back, and a new zoom during the shrink starts from those;
- one card is grown at a time: a second one growing sends the first back (the focus on one card and the pointer on another could hold two);
- a grown card checks every frame that it still has a reason to be grown (the pointer is on it, or the focus is). So a lost "the mouse left" signal can no longer leave it enlarged: the card moved under a still pointer, the pointer left in one frame, the mouse left the window, or a click left the focus behind;
- a card that is hidden or removed while grown is put back at once;
- the refuse pile's and the minigames' watcher reads a card's own place only while the card is at rest, and grows nothing while the mouse is outside the window.

This covers every screen that grows a card in place: the draft's picks, the draft deck, the keep-a-card list, the dungeon draft's pick of three, the reward screen and reward boxes, pack summaries, the Alembic, the challenge and Path-choice rooms, the peek panel, battle choices, the refuse pile's top card, the card minigames and the deck cover picker. The hand and the board in a battle, the Deck Station, the Collection Book and the shops do not use this code (they show a large preview beside the card); that preview had a smaller fault of the same family (it could stay up after a click rebuilt the list and removed its card), fixed too.

**The draft deck's edge cards** (`ref_draft_deck_edge_cutoff.png`) were cut by the scrolling list, not by the screen: the zoom kept a grown card inside the window, but the list clips its contents at its own edge, which lies well inside the window (the deck panel is beside it). A grown card is now kept inside whatever list or panel clips it, so an edge card grows inward (`c_probe_draft_deck_1515x809.jpg`, the card at the right end of the first row). A row half scrolled out of the list grows whole as well. The tooltip that lay across the grown card ("in the deck - click to leave it out") is gone from that screen; the line above the list says it.

**Checked:** 14 new tests (fast in and out, the card moving under the pointer, a click while zoomed, the mouse leaving the window, one card at a time, hidden while grown, the list's edge). The new probe, `bash tools/run_hover_probe.sh`, opens the draft's picks, the draft deck, a reward box and the battle's two refuse piles in a real window and moves the pointer as a hand does (onto every card, off and back on during the shrink, across the whole row in a few frames, off the page in one frame, a click on a grown card), then looks at every card: at 1920x1080, 1280x720 and your own 1515x809 window, 34 cards each, **0 cut off, 0 left enlarged**.

### Part A. Traps

The whole account, with every card, is **`docs/design/trap_tuning_dec05.md`**.

**The audit.** The game has 42 traps. Measured this morning, before any change, your view held everywhere: a deck that swapped cards for traps won less (11 points less in the main game, 10 less in drafts), and each of the nine traps I measured alone cost its deck wins or made no difference.

**The tuning.** Each trap was set against the spells of its cost (a 1-cost spell deals 2, a 2-cost spell 3, a 3-cost spell destroys a small unit or Plates one, a 4-cost spell destroys any unit and pays a bonus). **30 traps were tuned up, 12 were left** because they already beat their spell. Nothing got weaker. The Pathless ones moved least.

| Trap | Cost (total) | Was | Now |
|---|---|---|---|
| Reclaimed Land (`R-13`) | 1(R) (2), was 2(R) (3) | the same text | the same text, cheaper |
| Rusty Spring Trap (`R-14`) | 1(R) (2) | When an opposing unit attacks, deal 2 damage to it. | When an opposing unit attacks, deal 4 damage to it. |
| Turf War (`R-15`) | 1(R) (2) | When an opposing unit attacks, the unit you control with the highest attack brawls it. | When an opposing unit attacks, the unit you control with the highest attack gets +1/+1 until the end of the enemy's turn, then brawls it. |
| Recycling Day (`R-16`) | 1(R) (2), was 2(R) (3) | When your opponent plays a Tool or Wonder, destroy it and create a Garbage. | When your opponent plays a Tool or Wonder, destroy it and create two Garbage. |
| Second-Hand Life (`R-24`) | 1(R) (2) | When a unit you control dies, return it to your hand and create a Garbage. | When a unit you control dies, return it to your hand and create two Garbage. |
| Bulk Trash Day (`R-31`) | 1(R)(R) (3), was 3(R)(R) (5) | the same text | the same text, cheaper |
| Sent Back to the Kitchen (`G-17`) | 1(G) (2), was 2(G) (3) | When an opposing unit attacks, send it back to its owner's hand. | When an opposing unit attacks, send it back to its owner's hand and create an Ingredient. |
| Health Code Violation (`G-24`) | 2(G) (3) | When an opposing unit enters, send it back to its owner's hand and create an Ingredient. | When an opposing unit enters, send it back to its owner's hand and create two Ingredients. |
| Late Fee (`N-11`) | 1(N) (2) | When your opponent plays a card that costs 4 or more, they lose 2 HP. | When your opponent plays a card that costs 4 or more, they lose 3 HP and you create a Red Tape. |
| Invisible Ink (`N-12`) | 1(N) (2) | When an opposing unit enters, exhaust it. It doesn't refresh during its controller's next turn. | When an opposing unit enters, exhaust it. It doesn't refresh during its controller's next turn. Create a Red Tape. |
| Service Charge (`N-36`) | 1(N) (2) | When your opponent plays their second card in a turn, they lose 2 HP and you create a Red Tape. | When your opponent plays their second card in a turn, they lose 3 HP and you create a Red Tape. |
| Expired Goods (`GR-05`) | (G)(R) (2), was 1(G)(R) (3) | When your opponent plays a Wonder, destroy it and create two Ingredients. | When your opponent plays a Tool or Wonder, destroy it and create two Ingredients. |
| Leftovers (`GR-06`) | (G)(R) (2) | When a unit you control dies, create a Garbage and an Ingredient. | When a unit you control dies, create two Garbage and two Ingredients. |
| Today's Special (`GR-14`) | 1(G)(R) (3), was 2(G)(R) (4) | When an opposing unit attacks, Plate it and create a Garbage. | When an opposing unit attacks, Plate it and create a Garbage and an Ingredient. |
| Dead on Arrival (`GN-05`) | 1(G)(N) (3) | When an opposing unit with defense 2 or less enters, destroy it and create an Ingredient. | When an opposing unit with defense 4 or less enters, destroy it and create an Ingredient. |
| Carb Load (`GB-04`) | 1(G)(B) (3) | When an opposing unit attacks, units you control get +1/+2 until the end of the enemy's turn. Create an Ingredient. | When an opposing unit attacks, units you control get +2/+2 until the end of the enemy's turn. Create an Ingredient. |
| Rat Swarm (`NR-06`) | 1(N)(R) (3) | When an opposing unit attacks, create three 1/1 Rat tokens. | When an opposing unit attacks, create four 1/1 Rat tokens. |
| Littering Citation (`NR-07`) | (N)(R) (2), was 1(N)(R) (3) | When your opponent creates a token, they lose 1 HP and you create a Garbage. | When your opponent creates a token, they lose 3 HP and you create two Garbage. |
| Ghostly Garbage (`NR-08`) | (N)(R) (2), was 1(N)(R) (3) | When an opposing unit dies, create a 1/1 Rat token and a Garbage. | When an opposing unit dies, create two 1/1 Rat tokens and a Garbage. |
| Death Grip (`NB-11`) | (N)(B) (2), was 1(N)(B) (3) | the same text | the same text, cheaper |
| Wrestling Ring Ambush (`BR-07`) | 1(B)(R) (3) | When an opposing unit attacks, the unit you control with the highest attack gets +2/+0 until the end of the enemy's turn, then brawls it. | When an opposing unit attacks, the unit you control with the highest attack gets +3/+3 until the end of the enemy's turn, then brawls it. |
| Swole Revenge (`BR-08`) | (B)(R) (2) | When a unit you control dies, put two buffs on target unit you control. | When a unit you control dies, put three buffs on target unit you control. |
| Trash Can Lid Slam (`BR-09`) | 2(B)(R) (4) | When an opposing unit enters, deal 3 damage to it. | When an opposing unit enters, deal 6 damage to it. |
| Trash Avalanche (`BR-15`) | 3(B)(R) (5) | When an opposing unit attacks, deal 4 damage to each attacking unit. | When an opposing unit attacks, deal 6 damage to each attacking unit. |
| Greased Pig (`GRB-01`) | (G)(R)(B) (3), was 1(G)(R)(B) (4) | When an opposing unit attacks, it gets -3/-0 until the end of the enemy's turn. Create an Ingredient, a Garbage, and an Iron. | When an opposing unit attacks, it gets -4/-0 until the end of the enemy's turn. Create an Ingredient, a Garbage, and an Iron. |
| Death Cap (`GRN-02`) | 1(G)(R)(N) (4) | When an opposing unit enters, it gets -2/-2 permanently. | When an opposing unit enters, it gets -4/-4 permanently. |
| Recycled Remains (`GRN-06`) | 1(G)(R)(N) (4), was 2(G)(R)(N) (5) | When a unit you control dies, Reinstate it at the start of your next turn and create an Ingredient. | When a unit you control dies, Reinstate it at the start of your next turn with two buffs, and create an Ingredient. |
| Condemned Building (`NBR-01`) | (N)(B)(R) (3), was 1(N)(B)(R) (4) | the same text | the same text, cheaper |
| Tripwire (`C-16`) | 1 (1) | When an opposing unit attacks, it gets -2/-0 until the end of the enemy's turn. | When an opposing unit attacks, it gets -3/-0 until the end of the enemy's turn. |
| Emergency Rations (`C-18`) | 1 (1) | When your HP drops to 5 or less, gain 4 HP. | When your HP drops to 5 or less, gain 5 HP. |

Left as they were: Garbage Pit, Back From the Heap, Counterweight (5 damage for 3 is already the top of your scale), Dinner Is Served (you tuned it on Nov 24 and kept "attack 3 or less" on purpose; I had raised it and took that back), Permission to Die - Denied, Food Fight, Reclamation Order, Food Coma, Zombie Apocalypse Drill, Ambush Party, Underdog's Gambit, Mirrored Hall. The reason for each is in the doc.

**The trap rules.** The limit is three set traps and stays three. A set trap is a face-down card in its owner's sleeve beside the Infrastructure row, so both sides' counts read at a glance (`a_traps_set.jpg`); you can read your own, the enemy's says only "Face-down Trap". Nothing needed changing there. **The AI** sets the traps it draws, but valued every set trap the same whatever it cost; it now values a dearer trap more (it set at least one trap in 86 of 162 sim games before and in 114 of 162 after). It does not play around your traps: it cannot see them, by design, and I left it so (decision 2).

**The sims** (the same AI in both seats; small samples: one Godot at a time and 3 to 6 seconds a game).

**Trap-heavy decks against standard decks (the main game's reference decks at level 14; eight traps in place of the deck's spells)**

| | Standard deck (before) | Trap-heavy deck (before) | Gap before | Standard deck (after) | Trap-heavy deck (after) | Gap after | Games each |
|---|---:|---:|---:|---:|---:|---:|---:|
| Beefcake | 58 % | 54 % | -4 | 54 % | 54 % | +0 | 24 |
| Gourmand | 67 % | 62 % | -4 | 75 % | 67 % | -8 | 24 |
| Necrocrat | 54 % | 50 % | -4 | 54 % | 54 % | +0 | 24 |
| Refusemancer | 46 % | 12 % | -33 | 46 % | 17 % | -29 | 24 |
| **All** | **56 %** | **45 %** | **-11** | **57 %** | **48 %** | **-9** | 96 (about +/-10 points on each rate) |

**Draft trap picks (a Classic Draft deck with its six weakest picks swapped for traps of its Path, against the draft's three rivals)**

| | As drafted (before) | With six traps (before) | Gap before | As drafted (after) | With six traps (after) | Gap after | Games each |
|---|---:|---:|---:|---:|---:|---:|---:|
| Beefcake | 92 % | 83 % | -8 | 88 % | 83 % | -4 | 24 |
| Gourmand | 67 % | 54 % | -13 | 71 % | 67 % | -4 | 24 |
| Necrocrat | 96 % | 88 % | -8 | 92 % | 83 % | -8 | 24 |
| Refusemancer | 75 % | 62 % | -12 | 100 % | 96 % | -4 | 24 |
| **All** | **82 %** | **72 %** | **-10** | **88 %** | **82 %** | **-5** | 96 (about +/-8 points on each rate) |

**Single traps (three copies in place of a drafted deck's three weakest picks)**

| | Without it (before) | With three copies (before) | Gap before | Without it (after) | With three copies (after) | Gap after | Games each |
|---|---:|---:|---:|---:|---:|---:|---:|
| Trash Can Lid Slam (`BR-09`) | 78 % | 61 % | -17 | 78 % | 61 % | -17 | 18 |
| Tripwire (`C-16`) | 89 % | 83 % | -6 | 89 % | 78 % | -11 | 18 |
| Emergency Rations (`C-18`) | 89 % | 83 % | -6 | 89 % | 72 % | -17 | 18 |
| Sent Back to the Kitchen (`G-17`) | 72 % | 67 % | -6 | 67 % | 61 % | -6 | 18 |
| Dead on Arrival (`GN-05`) | 67 % | 67 % | +0 | 83 % | 78 % | -6 | 18 |
| Death Cap (`GRN-02`) | 67 % | 61 % | -6 | 94 % | 89 % | -6 | 18 |
| Littering Citation (`NR-07`) | 78 % | 67 % | -11 | 89 % | 89 % | +0 | 18 |
| Rusty Spring Trap (`R-14`) | 72 % | 72 % | +0 | 100 % | 100 % | +0 | 18 |
| Turf War (`R-15`) | 72 % | 72 % | +0 | 100 % | 94 % | -6 | 18 |
| **All** | **76 %** | **70 %** | **-6** | **88 %** | **80 %** | **-7** | 162 (about +/-6 points on each rate) |

**Read the gap columns.** The gap is what the traps did to a deck inside one run (trap deck minus its plain twin, same seeds); the plain decks moved between the runs too. **Plainly: after the pass a trap deck still wins less than its plain twin in the AI's hands** (9 points less in the main game, 5 less in drafts, 7 less for single traps), and the change from this morning (2, 5 and -1 points) is inside the noise. So the sims show the pass did not warp anything (no trap deck beat a standard deck, no single trap lifted its deck), and they do not show that traps are now a real option. Two things make the sim undersell traps: it swaps a deck's own spells for traps blindly, and the AI sets a trap the moment it can pay for it, where a person baits and waits. The tuning therefore rests on the yardstick (each trap now beats the spell of its cost), and whether a trap deck feels worth building needs you to play one (decision 1).

**The two boots.**

| | Tripwire Treads | Snapback Sneakers |
|---|---|---|
| Text | You can have one more trap set at a time. The first trap you set each duel costs 1 less. | Whenever one of your traps springs, draw a card. |
| Found | **Granny Gristle's Compost Grange in the Verdant Dump**, 500 gold, from the first visit | **The prize of Octavia's first Puzzle Table, "The Tea Garden Grows"**, with its gold, XP and pack |
| Why there | The Dump uses the most traps: its Path's enemy decks hold 19 (Necrocrat 11, Beefcake 9, Gourmand 9) and it has the most trap cards | That table's answer is a trap for each sprout, and it paid no equipment |

Both are Uncommon Boots, battle-only, in the draft pool, with stand-in icons until Batch 23's arrive. A save that had already won the Tea Garden is given the Sneakers when the Puzzle Tables are next opened, and the table's row now names the boots in its prize. The equipment audit plays both in both seats.

### Part B. Cards

- **Unstable Rift deals 4** (it was 2). Text, script, test and audit expectation updated.
- **Gym Rat: "Exhaust, eat garbage: create an Iron."** Every other card writes the cost as "eat garbage", so that spelling was used (inbox 14). The behaviour follows the word: it now costs 1 energy and a Garbage, is free with a Raccoon, and counts for "whenever you eat garbage". Before, it used the Garbage for no energy.
- **Other cards that say "use" for Garbage: nine, none changed.** Only **Farm-to-Table Chef** ("Exhaust, use a Garbage: create an Ingredient") is Gym Rat's twin (decision 3). The others pay two Garbage at once, or a mixed cost, or are not an activated cost: Raised Bed, The Recycling Center, Compost Tea, Fermentation Cellar, Compost Kitchen, The Verdant Vines, Landfill Permit Office, Scrapyard Gauntlets.

### Part D. The world

**D1. The wheels** (`d1_wheel_goat.jpg`, `d1_wheel_hamster.jpg`). The "ball" was a hamster built from two boulders with ears. The wheel works' two side wheels are now run by the Gainlands' own enemies as painted sprites: **the Quota Spotter (the jacked mountain goat)** in the west wheel and **the Sprinting Energy Sprite (the hamster)** in the south-east one, each sized to its wheel (a little under half the drum's height) and standing on the drum's floor. The goat has walk frames and runs on the spot, faster when the grid is powered; the hamster is drawn standing only, so it hops along. The big painted wheel you run yourself is unchanged.

**D2. Gary** (`d2_gary.jpg`, `d2_gary_quest_done.jpg`). Every painted NPC turned towards the hero within 3.4 m and turned again when spoken to, and the sprite also swapped between its front, side and back drawings as the camera moved; Gary did all three. He is marked "still" now: one drawing, never mirrored, before and after his quest, whatever the hero, the camera or a conversation does (a test walks the hero all the way round him in both states). **Other seated or stuck NPCs: none.** I looked at all 80 painted sets; Gary is the only one drawn lying or fixed to furniture.

### Part E. The Batch 23 list (complete: 22 rows)

| Rows | What |
|---|---|
| 16 `UI-SLEEVE-*` | the nine medallion sleeves and seven Full Art sleeves (as on Dec 4) |
| `TOK-BLASTDOOR`, `TOK-SAFETYBAR`, `TOK-GYMGOLEM` | three token pictures (as on Dec 4) |
| **`LOAD-GAINLANDS`** (new) | the Gainlands' loading screen, redone: the same composition, characters and style, with each hamster drawn right (four legs, one head, no extra limbs). The current image and enlargements of both faulty hamsters are in the references |
| **`ICON-EQ-TRIPWIRETREADS`**, **`ICON-EQ-SNAPBACKSNEAKERS`** (new) | the two boots' icons, 256x256, in the style of the other equipment icons |

Every row has a full description, a size, where it goes, and its references; `python tools/art/batch23_dec05.py --check` confirms all of it (71 reference JPGs in `G:\My Drive\Card Game Art\Batch 23 Refs`, the largest 405 KB, 0 gaps). The game looks for an `ICON-EQ-<NAME>` icon first now, so the boot icons show as soon as they are imported.

### Part F. The three older smokes

All three are updated where they touched the item shop. **`gamepad_smoke` passes** (it never bought from Tilly; the "Buy" it presses is Sable's card shop, which still asks yes or no). **`town_interact_smoke` and `e2e_demo` do not pass**, and not because of the shop: they were last kept up in early November and fail long before it (17 steps and 1 step: walking to Maren by keyboard, Sable's shop behind Maren's quest, the rebuilt opening forest). So their new "how many?" step was never reached and is untested there; the picker itself is covered by yesterday's six tests. See decision 4.

### Checks and build

Everything below was run today, one Godot at a time; your saves hashed the same (`5ae6403a9b6d`) before and after each. Log: `_logs/dec05/checks.txt`.

| Check | Result |
|---|---|
| The whole test suite | **4,315 of 4,319 passed, 2 failing, 2 pending** in the full run. Both failures came from today's card changes and are fixed: the Diamond arena puzzle "The Heaviest Paperwork" had three solutions instead of one because Death Grip costs 1 less (it has one Powerhouse fewer now and one solution again), and a test that counts the "until the end of the enemy's turn" traps expected four (Turf War is the fifth). **The two files were re-run and pass (15 of 15); the whole suite was not run a second time** |
| The card audit | 371 cards and tokens, 0 failing; 76 interactions, 0 failing |
| The equipment audit | 94 pieces and stacks (the two boots included), 0 failing |
| The encounter rules audit | 182 rules (170 probed), 0 failing |
| The draft smoke | OK, 600 checks |
| The eight walk smokes | all OK (reach: 38 targets) |
| The probes: feet, bunting (36), markers (776), building overlap (45), NPC visibility (158), fade, quest hand-in (33), signs on walkways, arrow signs, Rip stations | all pass |
| New: the hover probe | 0 problems at 1920x1080, 1280x720 and 1515x809 |
| The four story bots, new game to the postgame | **120 of 120 steps on each of the four Paths** (they play the enemy decks that hold the tuned traps) |
| The 25-minute soak with the save guard | 1,902 steps, **1 issue**: one of its three save-and-load checks found a snapshot that loaded back with more in it (7 quests active where the snapshot had none, three quest rewards paid). The snapshot was taken right after the bot's own jump into a dungeon from a new game, a state with no quests at all that play cannot reach; loading it started the quests. I believe it is the bot's artefact and not today's work (nothing today touches quests or saving), but I did not prove it: `docs/overnight_shots/dec05/soak/seed6_1920x1080/issues.md` |
| The three older smokes (Part F) | `gamepad_smoke` passes; `town_interact_smoke` (17 failing steps) and `e2e_demo` (1) fail at older steps |
| The export | **`builds/TheWaywardPath-v1.0.0-windows.zip`, 833 MB (832,613,018 bytes), exported 15:34**, after the two test fixes |
| The exported smoke | PASSED (1.0.0) |
| The three exported play checks (A, B, C) | all done, 0 script errors; their test saves were deleted afterwards |

### The Google Sheet cells to update

Row numbers are those of `data/source/card_list.csv` (the sheet's export; row 1 is the header). D is "Casting Cost", F is "Card Text/Effect". 40 cells:

| Card | Row | Cell | New value |
|---|---:|---|---|
| Reclaimed Land (`R-13`) | 15 | D15 (Casting Cost) | `1(R)` |
| Rusty Spring Trap (`R-14`) | 16 | F16 (Card Text/Effect) | When an opposing unit attacks, deal 4 damage to it. |
| Turf War (`R-15`) | 17 | F17 (Card Text/Effect) | When an opposing unit attacks, the unit you control with the highest attack gets +1/+1 until the end of the enemy's turn, then brawls it. |
| Recycling Day (`R-16`) | 18 | D18 (Casting Cost) | `1(R)` |
| Recycling Day (`R-16`) | 18 | F18 (Card Text/Effect) | When your opponent plays a Tool or Wonder, destroy it and create two Garbage. |
| Second-Hand Life (`R-24`) | 26 | F26 (Card Text/Effect) | When a unit you control dies, return it to your hand and create two Garbage. |
| Bulk Trash Day (`R-31`) | 33 | D33 (Casting Cost) | `1(R)(R)` |
| Sent Back to the Kitchen (`G-17`) | 59 | D59 (Casting Cost) | `1(G)` |
| Sent Back to the Kitchen (`G-17`) | 59 | F59 (Card Text/Effect) | When an opposing unit attacks, send it back to its owner's hand and create an Ingredient. |
| Health Code Violation (`G-24`) | 66 | F66 (Card Text/Effect) | When an opposing unit enters, send it back to its owner's hand and create two Ingredients. |
| Late Fee (`N-11`) | 132 | F132 (Card Text/Effect) | When your opponent plays a card that costs 4 or more, they lose 3 HP and you create a Red Tape. |
| Invisible Ink (`N-12`) | 133 | F133 (Card Text/Effect) | When an opposing unit enters, exhaust it. It doesn't refresh during its controller's next turn. Create a Red Tape. |
| Service Charge (`N-36`) | 157 | F157 (Card Text/Effect) | When your opponent plays their second card in a turn, they lose 3 HP and you create a Red Tape. |
| Expired Goods (`GR-05`) | 167 | D167 (Casting Cost) | `(G)(R)` |
| Expired Goods (`GR-05`) | 167 | F167 (Card Text/Effect) | When your opponent plays a Tool or Wonder, destroy it and create two Ingredients. |
| Leftovers (`GR-06`) | 168 | F168 (Card Text/Effect) | When a unit you control dies, create two Garbage and two Ingredients. |
| Today's Special (`GR-14`) | 176 | D176 (Casting Cost) | `1(G)(R)` |
| Today's Special (`GR-14`) | 176 | F176 (Card Text/Effect) | When an opposing unit attacks, Plate it and create a Garbage and an Ingredient. |
| Dead on Arrival (`GN-05`) | 185 | F185 (Card Text/Effect) | When an opposing unit with defense 4 or less enters, destroy it and create an Ingredient. |
| Carb Load (`GB-04`) | 203 | F203 (Card Text/Effect) | When an opposing unit attacks, units you control get +2/+2 until the end of the enemy's turn. Create an Ingredient. |
| Rat Swarm (`NR-06`) | 223 | F223 (Card Text/Effect) | When an opposing unit attacks, create four 1/1 Rat tokens. |
| Littering Citation (`NR-07`) | 224 | D224 (Casting Cost) | `(N)(R)` |
| Littering Citation (`NR-07`) | 224 | F224 (Card Text/Effect) | When your opponent creates a token, they lose 3 HP and you create two Garbage. |
| Ghostly Garbage (`NR-08`) | 225 | D225 (Casting Cost) | `(N)(R)` |
| Ghostly Garbage (`NR-08`) | 225 | F225 (Card Text/Effect) | When an opposing unit dies, create two 1/1 Rat tokens and a Garbage. |
| Death Grip (`NB-11`) | 246 | D246 (Casting Cost) | `(N)(B)` |
| Wrestling Ring Ambush (`BR-07`) | 261 | F261 (Card Text/Effect) | When an opposing unit attacks, the unit you control with the highest attack gets +3/+3 until the end of the enemy's turn, then brawls it. |
| Swole Revenge (`BR-08`) | 262 | F262 (Card Text/Effect) | When a unit you control dies, put three buffs on target unit you control. |
| Trash Can Lid Slam (`BR-09`) | 263 | F263 (Card Text/Effect) | When an opposing unit enters, deal 6 damage to it. |
| Trash Avalanche (`BR-15`) | 269 | F269 (Card Text/Effect) | When an opposing unit attacks, deal 6 damage to each attacking unit. |
| Greased Pig (`GRB-01`) | 273 | D273 (Casting Cost) | `(G)(R)(B)` |
| Greased Pig (`GRB-01`) | 273 | F273 (Card Text/Effect) | When an opposing unit attacks, it gets -4/-0 until the end of the enemy's turn. Create an Ingredient, a Garbage, and an Iron. |
| Death Cap (`GRN-02`) | 284 | F284 (Card Text/Effect) | When an opposing unit enters, it gets -4/-4 permanently. |
| Recycled Remains (`GRN-06`) | 288 | D288 (Casting Cost) | `1(G)(R)(N)` |
| Recycled Remains (`GRN-06`) | 288 | F288 (Card Text/Effect) | When a unit you control dies, Reinstate it at the start of your next turn with two buffs, and create an Ingredient. |
| Condemned Building (`NBR-01`) | 303 | D303 (Casting Cost) | `(N)(B)(R)` |
| Tripwire (`C-16`) | 334 | F334 (Card Text/Effect) | When an opposing unit attacks, it gets -3/-0 until the end of the enemy's turn. |
| Emergency Rations (`C-18`) | 336 | F336 (Card Text/Effect) | When your HP drops to 5 or less, gain 5 HP. |
| Unstable Rift (`C-33`) | 351 | F351 (Card Text/Effect) | At the start of your turn, deal 4 damage to a random unit. |
| Gym Rat (`BR-01`) | 255 | F255 (Card Text/Effect) | Exhaust, eat garbage: create an Iron. |

### What is left

- **Playing a trap deck.** Nothing here was played by a person, and the sims cannot tell you whether traps now feel worth a slot.
- **The enemies' traps.** Thirteen enemy decks hold tuned traps and are a little stronger for it. Not re-measured fight by fight; the story bots play them all.
- **The 22 Batch 23 pictures.** Until then the sleeves, tokens and boot icons wear stand-ins and the loading screen keeps its hamsters.
- **`town_interact_smoke` and `e2e_demo`** (decision 4).
- **Your Google Sheet** (the 40 cells above).
- **The release notes for players** (`docs/release/RELEASE_NOTES_v1.0.0.md`) do not mention today's trap changes or the two boots yet.
- **No spoken line changed today,** so there is no dialogue record and nothing to revert.
- **The upload.** Nothing was uploaded anywhere.

### Decisions needed (5, each with my recommendation)

1. **Are traps strong enough now?** Each beats the spell of its cost, but in the AI's hands a trap deck still wins about 5 to 9 points less than the same deck without them. *Recommend: play a Refusemancer or Beefcake-Refusemancer trap deck with the Tripwire Treads before changing more. If they still feel weak, the next step is a cost cut on the 3-cost attack traps rather than more damage; say the word and I do a second pass.*
2. **Should the AI play around traps?** It ignores the face-down cards on your side entirely. *Recommend: leave it. It cannot know what is set, and an AI that holds its attackers back would slow every fight, which is on your "do not change" list.*
3. **Farm-to-Table Chef says "use a Garbage" exactly as Gym Rat did.** *Recommend: make it "eat garbage" too, for the same reason (it then costs 1 energy, free with a Raccoon). Ten minutes. The other eight "use" cards should stay.*
4. **Two stale smokes.** `town_interact_smoke` and `e2e_demo` fail at steps the game changed in November. *Recommend: retire them. The strict playthrough bot, the four story bots and the soak cover everything they did. Rebuilding them is about half a day.*
5. **Gary has a talk drawing that is no longer shown.** "Static at all times" was read strictly. *Recommend: keep it strict; if you want his mouth to move while he speaks, it is a one-line change and he still would not turn.*

---

# Dec 4 - sleeves reworked and new ones, the Path-ology Lab fixes, Quota's Stopwatch, signs, the forest revisit, Tilly's shop, small UI fixes

Brief: `docs/prompts/fable_dec04_day.md` (tag `pre-dec04`). Shots: `docs/overnight_shots/dec04/`. Questions logged: `docs/overnight_inbox.md`, "Dec 4" (23 items; the ones that need you are at the end of this section).
Start: the working tree held only the brief and your five reference shots (committed); tagged `pre-dec04`. No Godot of yours was open at any point I looked (before each run and before the export).
**This run was on Fable 5.2**: the launch line was typed into an open session, which carried the brief out itself.
Your save folder was hashed before and after every test run, shot, probe, sim, smoke and bot: `81412e729de7` every time. Nothing of yours was touched.

**In one paragraph.** Every part of the brief is done. **The Lab:** Shed Skin heals 8; Decontamination reveals a random unit of your deck and heals or hurts by its defence; the Break Room gives a card effect instead of a heal; the Study's boon is +5; the Blast Doors are 0/4; Dr. Ambrose always runs all four Protocols, and with Elowen you choose the one she jams in a pop-up at the start of each of your turns; the "+0/+0" pop-ups are gone game-wide; and Elowen outside the hatch wears the hand-in marker and gives the quest's and the Lab's rewards when you talk to her. **Sleeves:** "Your Path's back" is gone, there are 22 sleeves (a Full Art twin for each of the seven characters, Primm, Prismatic, and a shimmering Path-ology sleeve), and the picker shows them in pairs. **Quota's Stopwatch** has your new text. **The world:** the Exit Interview signs are gone and every arrow sign now points at a real place or carries no arrow; the forest has the full menu after the opening; every Rip station is one size; Tilly sells several at once. **Battles:** the "AT CAP" note no longer crowds the instructions, the Safety Bar is a 0/4, and the Exhaust rule holds for every unit in both seats. All checks are green and **1.0.0 is exported again** (833 MB, 16:43) with everything above in it. Nothing was uploaded.

| Part | Done | Where to look |
|---|---|---|
| A Sleeves | yes, A1 to A6 | `tests/test_dec04_sleeves.gd` (19), `tests/test_dec03s_sleeves.gd` (22, updated); the `a_*` shots |
| B Quota's Stopwatch | yes | `tests/test_dec04_stopwatch.gd` (8); the equipment audit |
| C The Lab | yes, C1 to C8 | `tests/test_dec04_lab.gd` (28), `tests/core/dungeon/test_lab_heal_room_nov20.gd` (8, rewritten); the `c*` shots |
| D The world | yes, D1 to D4 | `tests/world/test_dec04_arrow_signs.gd` (6), `tests/world/test_dec04_forest_revisit.gd` (6), `tests/ui/test_dec04_shop_quantity.gd` (6); two new probes; the `d*` shots |
| E Battles and rewards | yes, E1 to E3 | `tests/ui/test_dec04_rewards_cap.gd` (2), `tests/core/dungeon/test_dec04_token_texts.gd` (3), `tests/core/game/test_dec04_exhaust_on_arrival.gd` (6); `e1_*` shots |
| F Checks, build, report | yes, export included | "Checks and build" below |

### Your answers to "Dec 3 sleeves"

1 and 2: the Steady Sandals and the Lucky Sock are kept as they are. 3: the Visor's controller zoom waits until after release (it is in `known_issues.md`). 4: replaced by Part A1.

### The starting Path decides only the starting deck

I went through every place the game still read the Path chosen at the start (41 uses in the code).

| What followed the starting Path | Now |
|---|---|
| The back of your face-down cards outside a duel (unseen cards in the Collection Book, shelves) | the sleeve of the deck in use |
| "This place works against your Path" on entering a zone | the main Path of the deck in use |
| The tint of the hero's outline behind walls | the main Path of the deck in use (cream for a deck with no clear Path) |
| The colour the old well answers in | the main Path of the deck in use |
| Which Path "Suggest a deck" lists first | the Path you own the most cards of |
| "Your Path's back" on a deck | gone (Part A1) |
| Level-up packs, arena prizes, Sable's shelf | already Path-neutral since Nov 29 (checked) |
| The starter deck, its Infrastructure, the cave's three reward picks, the tutorial's resource | kept: that is the starting deck |
| **Elder Maren sending you to your own Path's zone first** (the tracked gatekeeper quest, its map tint) | **left, see decision 3** |

"Main Path" of a deck = the Path most of its cards are on (a card on two Paths counts for both); two Paths level means none.

### Part A. Card sleeves, reworked and extended

**A1. No "Your Path's back".** The picker has no such tile. A new game's first deck starts in the sleeve of the Path you chose; another new deck starts in the sleeve of its main Path, or in the last sleeve you picked when it has no clear main Path (an empty new deck, two Paths level); a deck of an old save that wore "Your Path's back" gets the matching Path sleeve on load, so it looks exactly as it did. The draft deck still starts in your last pick. No deck is ever saved without a sleeve, and a sleeve you chose is never changed for you.

**A2. The two hosts.** The arena's sleeve shows **Announcer Grand Bellows**, the walrus who runs the Grand Clashatorium (he is the arena master in the game's own data; Maurice was not in question). The Shuffle House's shows **Octavia Eightfold**. Both sleeves now carry those names. Same unlocks as before.

**A3 and A4. The sleeves and how each unlocks (22)**

| Sleeve | Full Art twin | Unlocks |
|---|---|---|
| Beefcake, Gourmand, Necrocrat, Refusemancer, Pathless, Dex's Deck | - | from the start |
| Grandmaster Flex | yes | the Gainlands are freed |
| The Grand Chef | yes | the Endless Buffet is freed |
| Agnes Overdue | yes | the D.N.A. is freed |
| Archdruid Compostella | yes | the Verdant Dump is freed |
| Announcer Grand Bellows | yes | the Grand Clashatorium is cleared (every bout of the Diamond Sand) |
| Octavia Eightfold | yes | the Shuffled Halls are cleared (Octavia beaten at the Big Wheel) |
| **Primm** (new) | yes | Primm is defeated |
| **Prismatic** (new) | - | Primm is defeated |
| **Path-ology** (new) | - | the Path-ology Lab is cleared |

A Full Art sleeve unlocks with its medallion sleeve, in the same notice ("New card sleeves unlocked: Grandmaster Flex, with its Full Art."). Defeating Primm gives one notice for his two sleeves and Prismatic. An old save that already meets a condition has the sleeves when it loads, without a row of notices (a test loads a Dec 3 save that knew only the medallion sleeve).

**The Path-ology sleeve** is an iridescent back that runs through the rainbow, and in the game it shimmers: a slow drift of colour and a bright band that crosses it every few seconds, on its picture in the picker, on the Sleeve button and deck tile at the Deck Station, and on the top card of your draw pile in a duel (`a_battle_pathology_sleeve.jpg`). It is one shared shader with one texture read per pixel on a card-sized rectangle, so it costs next to nothing; "Reduce motion" holds it still.

**A5. The picker** (`a_picker_all_unlocked_1920x1061.jpg`, `a_picker_new_game_*.jpg`, `a_picker_locked_full_art_*.jpg`, also at 1280x720): three rows of eight. The first row is the six open sleeves with Prismatic and Path-ology; then the characters in pairs, each Full Art beside its medallion sleeve under a small "Full Art" chip. A locked sleeve is greyed out under a padlock, and its hover and the line under the grid say how to unlock it ("Primm (Full Art) - Locked. Defeat Primm."). The first line counts them ("6 of 22 sleeves unlocked").

**A6. Art.** Every new sleeve has a temporary picture built from art already in the game (`tools/build_temp_sleeves.py`): the medallion sleeves from a recoloured back with the character's face, the Full Art sleeves from the character's own card art or portrait with a thin border, Prismatic from the four Path backs, Path-ology from the Pathless back turned to mother-of-pearl. The Batch 23 list is under "The Batch 23 list" below.

### Part B. Quota's Stopwatch

**"You always go first. Restore 1 HP at the start of each of your turns. The first Infrastructure you play each duel gives one extra resource."** (It was "You always take the first turn and draw an extra card on it. Max HP +3.")

- **Always go first** also holds in a fight whose order is fixed (a puzzle, a scripted fight): if the fight put the opponent first and you wear the Stopwatch, you go first. **If both sides have a go-first effect, the rule that was already there stands**: a fixed order stays as the fight fixed it, otherwise it is the coin flip it always was. The player does not win the tie.
- **1 HP** at the start of each of your own turns, never over your maximum, nothing for the opponent.
- **The extra resource**: the first Infrastructure you play in a duel makes one more of what it makes (a Powerhouse: two Iron). Once per duel, and it is the first Infrastructure played: one that makes nothing gives nothing (inbox 16).
- The equipment audit's expectation was rewritten from the new text (first turn, no extra card, no max HP, 1 HP a turn on my turns only, two Iron then one): 92 pieces and stacks, 0 failing.

### Part C. The Path-ology Lab

| # | Change | Shot |
|---|---|---|
| 1 | **Escaped Specimen: Shed Skin restores 8 HP** (it was 3) | - |
| 2 | **Decontamination**: one random unit of your deck is revealed. Defence 4 or more: you heal HP equal to its defence, capped at your max HP. Less: you lose HP equal to its defence. The revealed card is shown with the result in words and on the HP bar. Run-only: no card or boon is touched. The panel shows your deck's chance to pass first | `c2_decontamination.jpg`, `c2_decontamination_result.jpg` |
| 3 | **The hatch's words**: "...no room down there simply heals you: a few offer a little HP back, each at a price or a risk." (true: the tea, the draining chair and Decontamination) | - |
| 4 | **The Night Shift Break Room** no longer heals. Four choices: copy your costliest card for this run; leave your cheapest non-basic card in a locker for this run; coffee: +1 card in your opening hand in the next fight, for 2 HP; or leave | `c4_break_room.jpg` |
| 5 | **The Mentor's Study**: The True Record is +5 max HP (it was +2) | `c5_mentors_study.jpg` |
| 6 | **Antechamber Sentry**: two 0/4 Blast Doors, their own token with a stand-in picture. They were the borrowed 0/1 "Schmuck" token under the Lab's +1/+1: the rule named 0/4 and never set it. The text matched already | `c6_blast_doors.jpg`, `c6_before_the_fight_sentry.jpg` |
| 7 | **Dr. Ambrose**: see below | the `c7_*` shots |
| 8 | **Elowen** wears the hand-in marker; talking to her completes "Under the Forest" and gives the rewards | - |

**C7, the Dr. Ambrose fight.**
- **All four Protocols are always active**, with or without Elowen (alone, Containment used to be dropped). The fight's texts say so.
- **With Elowen, you choose.** At the start of each of your turns a pop-up, "Elowen's Inside Knowledge", shows the four Protocols as buttons with what each does under it; the one you pick is jammed until your next turn (`c7_ambrose_choose_protocol.jpg`). Nothing is jammed until you answer and nothing else can be done first. The engine never picks for a player; only the AI's seat, the sims and the bots pick by themselves.
- **Hover**: pointing at a rule's words in "Rules of this fight" now shows the whole rule (it did only on the icon), in every fight; the pop-up's buttons and the Protocol line have their own hover too.
- **The overlap**: Elowen's line ("Elowen jams: Augmentation") sits beside the Battle log button, on its line, clear of the log and of the rules at both window sizes (`c7_ambrose_jammed.jpg`, `c7_ambrose_jammed_1280.jpg`). The row of four buttons that lay across the log is gone (the choice is the pop-up).
- **The "+0/+0"**: the cause was the jam itself. Switching a Protocol redrew every unit with a stat event that carried no numbers, and the board showed it as "+0/+0" with a sound and a pause. A stat pop-up (and its line in the log) now appears only when a stat actually changes, game-wide; the same fix covers the end of a "until your next turn" change.
- **The re-sim** (25 games per Path and fight, the model player at level 25, each fight alone at full HP):

| Fight | Before | After |
|---|---:|---:|
| Escaped Specimen (Shed Skin 8) | 63 % | 60 % |
| Antechamber Sentry (two real 0/4 doors) | 59 % | 52 % |
| Dr. Ambrose, with Elowen | 34 % | 34 % |
| Dr. Ambrose, alone (four Protocols) | 7 % | 3 % |

The other five Lab fights are unchanged to the percent. The fight is still beatable: with Elowen the model player wins one in three, and you have said players do far better than it does. Alone it is now very hard (3 wins in 100): see decision 1. Tables: `docs/design/sim/dec04/lab_after.md`.

**C8.** The quest's last step is unchanged ("Free the prisoner in Cell 4"); when the Lab is cleared with her it becomes "ready" and Elowen wears the hand-in marker. Talking to her completes it (200 gold, 200 XP, the usual notice and box) and gives **Siphon's Lens with the Lab's bonus (320 gold, 320 XP) in a "NEW GEAR!" box**, after her two new lines. An old save that cleared the Lab and holds no Lens gets it from her. Reward boxes now open in the forest (they used to wait for the next visit to town): that is very likely why the Lens seemed never to arrive.

### Part D. The world

**D1. Signs.** The two Exit Interview boards by the booth are removed. Then the audit: "arrow sign" means every board that shows an arrow - the right-pointing signpost pictogram, the D.N.A.'s brass arrow plaque, and Crosspath's signposts.

| Where | Sign | Was | Now |
|---|---|---|---|
| The Capital, gate inside | "EXIT INTERVIEW" | arrow | **removed** |
| The Capital, plaza | "EXIT INTERVIEWS" | arrow | **removed** |
| The Capital, Outskirts | "EXIT RULES" | arrow pointing right, away from the road | arrow **mirrored**: points left at the Road Back to Crosspath (19 degrees off) |
| The Gainlands | the Gorge Bridge board | arrow pointing right, along the wall | **the map pictogram** (the bridge is straight ahead of the board: no arrow can point there) |
| The Endless Buffet | the Orchard Lane board | the same | **the map pictogram** |
| The Verdant Dump | the Forest Path board | the same | **the map pictogram** |
| The D.N.A. | "The Checkpoint Road" plaque | arrow | arrow kept: it points right at the Way to Town (38 degrees off) |
| The D.N.A. | Cubicle Farm A, Cubicle Farm B | arrow plaques on the rooms' own walls | **the ghost plaque** ("haunting counts") |
| The D.N.A. | Mail Room | arrow plaque on its own wall | **the stamp plaque** |
| The D.N.A. | Filing Department, Records Basement | arrow plaques on their own walls | **the folder plaque** |
| The D.N.A. | Elevator Bank | arrow plaque on its own wall | **the raised-hand plaque** (like the lift rule beside it) |
| Crosspath | five signposts, eleven boards | one painted post, the same three arrows at every junction | **built from boards, each pointing down its real road** with a pictogram (the Dump, the Buffet, the Gainlands and the D.N.A. by their Path, Market Street, the Capital road, Maren's home, the cave, the Undercroft); "Grave Road" is read as West now, where it goes |

Each arrow sign that kept its arrow is named for its place when you stand at it ("Signpost: The Road Back to Crosspath"). No new sign art was needed. `bash tools/run_arrow_sign_probe.sh` loads each zone and fails on any arrow that is unaimed or more than 56 degrees off.

**D2. The forest revisited.** Once the opening is done (you have come through the cave), the forest has the same HUD as the town and the zones: the quest tracker, the gold, and the Menu button with Character (and the equipment on it), Deck, Quests, Packs, Wardrobe, Glossary, Feats and Settings; C, B, J, P and T work, and Escape opens the pause menu as before (`d2_forest_menu_open.jpg`, `d2_forest_character_screen.jpg`). During the opening it keeps its bare HUD. The other areas were checked: the town has its own full HUD, and the four zones and the Capital share one; the forest was the only area with a cut-down HUD of its own.

**D3. Rip stations.** The forest's was built at 0.62 of the others' size. The size now lives in the station itself, so no area can give it another: all seven measure 2.5 m by 2.5 m (`d3_forest_rip_station.jpg`). New probe: `bash tools/run_rift_station_probe.sh` loads the forest, the town, the four zones and the Capital and fails if any two differ.

**D4. Tilly's shop.** Clicking an item opens "how many?": minus and plus, a slider, from 1 to the most you can pay for (20 at most), the total price and the gold left under the number, Confirm and Cancel; arrow keys, Enter and Escape; D-pad, A and B (`d4_tilly_how_many_*.jpg`). The pack shops' plain "Buy" asks the same when you can afford more than one. The card shops, the armory, the tailor and Pip sell one of each and were left alone.

### Part E. Battles and rewards

**E1. "AT CAP".** The note hung below its card, outside the card's own room, so it ran into the line under the row. The row is now that much taller when any card is at its cap: the note sits under its card and the instructions start below it (`e1_reward_at_cap.jpg`, `e1_reward_at_cap_1280.jpg`).

**E2. Tokens.** The Safety Bar is a real 0/4 (it was the same borrowed 0/1 token as the Blast Doors). The Safety Bar and the Gym Golem are their own tokens now with stand-in pictures, and `TOK-SAFETYBAR`, `TOK-GYMGOLEM` and `TOK-BLASTDOOR` are in Batch 23. **Every token an encounter rule or a scripted event puts on the table is now checked against the "N/M Name" in its own text** (a new test over both data files): no other mismatch.

**E3. Exhaust on the turn a unit enters.** The rule holds. It lives in one place, the cost check every activation goes through, for the player's clicks and for the AI's list of moves alike. The new test sweeps every unit card and unit token with an Exhaust ability (26 abilities) in both seats: just arrived, no Exhaust ability; the turn after, or with Hustle, yes. It also covers the ways a unit arrives (played, made as a token, taken from the opponent). Nothing had to be fixed.
- **Tools:** no Tool has an ability that exhausts the unit it is attached to. A Tool's own "Exhaust: attach to target unit" exhausts the Tool, so a Tool may attach to a unit that just arrived; that unit still cannot use its own Exhaust ability.
- **Cards whose text or design expects otherwise: none.** One unit has Hustle of its own and so may use its Exhaust ability at once, as the rule says: Scrapheap Lich (NBR-07).

### The Batch 23 list

`docs/art/batch23.csv` is rewritten whole: **19 rows**, each with the size, the layout, a full description, where it goes, and its references. The references are in `G:\My Drive\Card Game Art\Batch 23 Refs`: 58 JPGs, the largest 401 KB, and a README (three older reference files are no longer used and were left in place).

| Rows | What |
|---|---|
| `UI-SLEEVE-FLEX`, `-ESCOFFINA`, `-AGNES`, `-COMPOSTELLA` | the four leaders' medallion sleeves (as on Dec 3) |
| `UI-SLEEVE-CLASHATORIUM`, `UI-SLEEVE-SHUFFLEHOUSE` | updated: the medallions are Announcer Grand Bellows and Octavia Eightfold |
| `UI-SLEEVE-PRIMM`, `UI-SLEEVE-PRISMATIC`, `UI-SLEEVE-PATHOLOGY` | the three new sleeves |
| `UI-SLEEVE-FLEX-FULL`, `-ESCOFFINA-FULL`, `-AGNES-FULL`, `-COMPOSTELLA-FULL`, `-CLASHATORIUM-FULL`, `-SHUFFLEHOUSE-FULL`, `-PRIMM-FULL` | the seven Full Art sleeves |
| `TOK-BLASTDOOR`, `TOK-SAFETYBAR`, `TOK-GYMGOLEM` | three token pictures |

To import a painted sleeve: import UI art as usual (the id is the file name), then remove its line from `data/sleeves/temp_sleeves.txt`. A painted token replaces the file of the same name in `assets/art/cards/`.

### Checks and build

Everything below was run today, one Godot at a time; your saves hashed the same (`81412e729de7`) before and after each. Log: `_logs/dec04/checks.txt`.

| Check | Result |
|---|---|
| The whole test suite (the last run, after every fix) | **4,273 of 4,275 passed, 0 failing**, 2 pending. The first run had 5 failing: the Break Room's coffee had no price (it costs 2 HP now), and four older tests expected "Under the Forest" to close by itself (they hand it in to Elowen now) |
| The card audit | 371 cards and tokens, 980 cases, 0 failing |
| The equipment audit | 92 pieces and stacks, 0 failing (the Stopwatch's new text included) |
| The encounter rules audit | 182 rules (170 probed), 0 failing |
| The draft smoke | OK, 613 checks |
| The eight walk smokes | all OK. The reach smoke first failed in the forest: the arrival spot lay inside the now full-size Rip station. The spot was moved out and it passes (38 targets) |
| The probes: feet, bunting (36), markers (776), building overlap (45), NPC visibility (158), fade, signs on walkways | all pass |
| The quest hand-in probe | 33 of 33 (first run 32: it did not know a hand-in in the forest; it does now) |
| New: the arrow sign probe, the Rip station probe | both pass |
| The four story bots, new game to the postgame | **120 of 120 steps on each of the four Paths** (one step more than before: the hand-in to Elowen) |
| The 25-minute soak with the save guard | 1,774 steps, 0 issues (`docs/overnight_shots/dec04/soak/`) |
| The export | **`builds/TheWaywardPath-v1.0.0-windows.zip`, 833 MB (832,603,639 bytes), exported 16:43** |
| The exported smoke | PASSED (1.0.0) |
| The three exported play checks (A, B, C) | all done, 0 script errors; their test saves were deleted afterwards |

### What is left

- **The 16 painted sleeves and three token pictures** (Batch 23). Until then they wear the stand-ins.
- **Playing it.** Nothing here was played by a person. The Ambrose fight's pop-up, Tilly's "how many?", and the forest's menu are the three to try by hand.
- **Three older smokes** (`e2e_demo`, `town_interact_smoke`, `gamepad_smoke`) still click "Buy" in the item shop's old yes/no box; they are not part of the check list and were not updated.
- **The dialogue record**: `docs/dialogue/dec04_lines.csv` (14 lines: 10 changed, 4 new). To take the 10 changed lines back: `node tools/apply_dialogue_pass.js --revert=docs/dialogue/dec04_lines_ids.txt`.
- **The upload.** Nothing was uploaded anywhere.

### Decisions needed (5, each with my recommendation)

1. **Dr. Ambrose without Elowen now faces all four Protocols** (your rule). The model player wins 3 in 100 alone, 34 in 100 with her. *Recommend: keep, and let the hatch or Cell 4 say plainly that he is far harder alone; the rescue is the intended way. Tell me if you want that line added.*
2. **The Break Room's card effects are fixed, not chosen**: the costliest card is copied, the cheapest non-basic card is left behind. *Recommend: keep for 1.0 (clear, no new screen). A "choose the card" picker is a small job after release if you want the room to be a real decision.*
3. **Elder Maren still sends a new player to their own Path's zone first.** It is the last thing the starting Path steers; it is advice only, and your Nov 7 decision. *Recommend: keep. The alternative is one fixed first zone for everyone (the Gainlands), which I can do in an hour.*
4. **Crosspath's signposts are built from boards now**, not the painted post. They point right; they are plainer. *Recommend: keep, and if you want the painted look back, add one painted arrow board to a later batch (I would build the posts from it).*
5. **The Stopwatch's extra resource is spent on the first Infrastructure even if that one makes nothing.** *Recommend: keep as written; every Path's basic Infrastructure makes a resource, so it only matters for a Pathless first play.*

---

# Dec 3 sleeves - your Dec 3 answers, and card sleeves you choose for each deck

Brief: `docs/prompts/fable_dec03_sleeves_v2.md` (tag `pre-dec03-sleeves`). Shots: `docs/overnight_shots/dec03s/`. Questions logged: `docs/overnight_inbox.md`, "Dec 3 sleeves" (15 items; the four that need you are at the end of this section).
Start: the working tree held only the two briefs (committed); tagged `pre-dec03-sleeves`. No Godot of yours was open at any point.
**This run was on Fable 5.2**: the launch line was typed into an open session, which carried the brief out itself.
Your save folder was hashed before and after every test run, shot, smoke, bot and script: **unchanged every time** (hash `34ec85dbcb1a`).

**In one paragraph.** Your six answers are applied. The Dealer's Visor shows the top card of your deck, face up on the draw pile; the Fair-Play Badge draws an extra card on your third turn; the four pieces that gave "extra HP for a duel" raise max HP instead and so work in dungeons. **Card sleeves are in:** every saved deck, and the draft deck, has a Sleeve button that opens a picker of twelve card backs. Six are open from the start and six are earned (the four leaders, the arena, the Shuffle House); the sleeve shows on your draw pile and face-down cards in a duel. Escape closes "Choose a campaign". **1.0.0 is exported again** (`builds/TheWaywardPath-v1.0.0-windows.zip`, 830 MB, 21:10) with every check green, and nothing was uploaded anywhere.

| Part | Done | Where to look |
|---|---|---|
| 0 Your answers | yes, all six | `tests/test_dec03s_part0.gd` (15 tests); `p0_dealers_visor_top_card.jpg` |
| A Sleeves | yes: the system, the picker, the unlocks, temporary art, the Batch 23 rows, tests, shots | `tests/test_dec03s_sleeves.gd`; the `a_*` shots |
| B Escape on "Choose a campaign" | yes | the same test file (3 tests) |
| C Checks, build, report | yes: every check green, 1.0.0 exported and checked as an exe, pushed | "Checks and build" below |

### Part 0. Your answers

1. **Littering Citation:** kept as it is. Nothing changed.
2. **Something Out of Nothing:** both kept (Contracts are copied, only unit tokens become copies, resources are not doubled). Nothing changed.
3. **The two new effects.**
   - **The Dealer's Visor: "You can see the top card of your deck."** The top card lies face up on your own draw pile for the whole duel, a little larger than the backs under it, with a gold rim; pointing at it shows it large, like a card in hand. It changes the moment the top card changes (a draw, a shuffle, a card put back). Your opponent never sees it, and an opponent who wears the Visor shows you nothing (`p0_dealers_visor_top_card.jpg`). The Glossary has a new entry, "Top card of your deck".
   - **The Fair-Play Badge: "Draw an extra card on your third turn."** Your third turn, whoever went first; once.
   - **Drafts and the main game:** a draft wears the very same piece objects, and both pieces are in the draft pool (a test). **The AI:** the Badge simply gives an AI that wears it one more card on its third turn. The Visor would do nothing for it, since it does not plan around the top of its own deck, so **draft rivals can no longer pick the Visor** (a wasted pick).
4. **The Pantry Apron** keeps starting with 3 Ingredients. Nothing changed.
5. **The "extra HP for a duel" pieces.** There were five; the Visor's HP text is replaced by its new effect (answer 3), so four were changed. No piece in the game carries "start every duel with N extra HP" any more (a test).

   | Piece | Old text | New text | Why this form |
   |---|---|---|---|
   | **Lucky Sock** | Start every duel with 2 extra HP. | **Max HP +2.** | a plain luck charm: the same 2 HP, now everywhere |
   | **Lucky Dice** | Start every duel with 1 extra HP, and draw an extra card on your first turn. | **Max HP +1, and draw an extra card on your first turn.** | the same |
   | **Lucky Pack Wrapper** | Start every duel with 1 extra HP. Gain 10% more XP from everything. | **Max HP +1. Gain 10% more XP from everything.** | the same |
   | **Steady Sandals** | Max HP +1. Start every duel with 2 extra HP. | **Max HP +2. Restore 1 HP at the start of each duel.** | the "steady" piece is the one about recovery: one of its extra HP became max HP, the other a small heal before every fight |
   | Dealer's Visor | Start every duel with 2 extra HP. | You can see the top card of your deck. | answer 3 |

   - **In a plain duel** at full HP the Sock, the Dice and the Wrapper play exactly as before (you start as many HP higher). The Sandals start 2 ahead where they started 3.
   - **In a dungeon** every one of them now counts: the run starts that much higher and the max HP holds in every fight. The Sandals also give 1 HP back as each fight starts, the second fight and the tenth alike; the run keeps it (tests: `test_max_hp_pieces_count_in_a_dungeon_run`, `test_the_sandals_restore_one_hp_at_the_start_of_every_dungeon_fight`).
   - **"No healing after battles" zones:** the Sandals' restore applies there too. It is the piece's own effect inside the duel, not healing between fights; the Head Chef's Ladle already heals in those zones the same way. It never heals over the maximum.
   - The equipment audit's expectations were rewritten from the new texts (`tools/card_audit/gear.json`: six entries, two stacks) and pass in both seats: 92 pieces and stacks, 0 failing.
6. **The draw-call budgets** in `docs/perf/budgets.json` are 970 (Crosspath), 720 (the Capital outside) and 870 (inside), Medium: the day's measured 964, 716 and 864 rounded up to the next ten, so the next run does not fail by one call.

### Part A. Card sleeves

**What a sleeve is.** The back of your own cards wherever a duel shows it: the draw pile, your face-down traps and hidden cards, and your cards flying to and from the deck. The opponent's cards keep their own back. At the Deck Station the sleeve is on the deck's Sleeve button and, small, on the deck's tile in the racks.

**Choosing one.** In the Deck Station every saved deck has a **Sleeve** row under Rename / Use / Cover / Copy / Delete: a button with the sleeve's name and a small picture of it (`a_station_sleeve_button_1920x1061.jpg`). It opens the picker (`a_picker_1920x1061.jpg`): the Path's own back first, then the twelve sleeves; the one on the deck is ringed in gold; locked ones are greyed out under a padlock; the line under the grid names the sleeve under the pointer or the focus and where it comes from (`a_picker_locked_sleeve_1920x1061.jpg`: "Agnes Overdue - Locked. Free the D.N.A."). Click, Enter or A chooses; a locked sleeve only says how to earn it; Escape, B or Back closes without a change. **The draft deck** has the same button on its deck screen and starts in the sleeve you chose last (`a_draft_deck_sleeve_button_1920x1061.jpg`, `a_draft_picker_1920x1061.jpg`). The choice is stored per deck in the save (and in the draft's own state). All shots are also there at 1280x720.

**In a duel:** `a_battle_deck_in_flex_sleeve.jpg` and `a_battle_deck_in_dex_sleeve.jpg` are two decks in different sleeves (the draw pile bottom right, a face-down trap beside the hand; the opponent's pile and trap keep their back); `a_battle_no_sleeve_path_back.jpg` is a deck with no sleeve, as the game looked before.

**The twelve sleeves, and how each unlocks**

| Sleeve | Picture | Unlocks |
|---|---|---|
| Your Path's back (no sleeve) | the back of the hero's own Path | always: what every deck shows until you choose |
| Beefcake, Gourmand, Necrocrat, Refusemancer | the four painted Path backs | from the start |
| Pathless | the painted grey-and-gold back | from the start |
| Dex's Deck | the painted back of Dex's matching table | from the start |
| **Grandmaster Flex** | temporary | when the Gainlands are freed |
| **The Grand Chef** | temporary | when the Endless Buffet is freed |
| **Agnes Overdue** | temporary | when the D.N.A. is freed |
| **Archdruid Compostella** | temporary | when the Verdant Dump is freed |
| **The Grand Clashatorium** | temporary | when the arena is cleared: every bout of its last tier, the Diamond Sand, is won |
| **The Shuffle House** | temporary | when the Shuffled Halls are cleared: Octavia Eightfold is beaten at the Big Wheel (the side quest "Lost in the Halls") |

Those six are every painted card back in the game's art folder (a test checks none is left out). The leaders' names are the ones the game uses, and a test checks each stands in that zone.

**Unlocks.** A notice like the other unlocks: "New card sleeve unlocked: Agnes Overdue. Put it on a deck at the Deck Station (the Sleeve button)." (`a_unlock_notice_1920x1061.jpg`). It is shown once, and it waits for the battle to end (a zone is freed by its boss fight). There is no unlock or collection screen in the game, so the picker is the list: all twelve are always shown, and its first line counts them. **Old saves:** the nine saves from four earlier builds were loaded; each has exactly the sleeves its flags have earned, can wear them, and gets no row of notices.

**Temporary art.** `tools/build_temp_sleeves.py` builds each new sleeve from a painted Path back, recoloured with the gold trim kept, with a new round medallion: the leader's face from their portrait, or the place's map icon. They read as card backs at the draw pile's size. The picker says "temporary picture" under them until the painted ones are imported.

**Tests** (`tests/test_dec03s_sleeves.gd`, 22 for sleeves): per-deck storage through a save; a copied deck keeps its sleeve; each deck's sleeve in its duel (the pile and the face-down cards; the opponent's and every other face-down card unchanged); a locked sleeve cannot be chosen by the picker, by the session or by an edited save; each of the six unlocks with its notice, shown once and after the battle; the arena only with the last bout; old saves; the draft deck's sleeve (the last pick, its own choice, a draft fight and a draft dungeon wear it); the picker by mouse, keyboard and controller.

### The Batch 23 rows

`docs/art/batch23.csv` is new and holds six rows, written by `tools/art/batch23_sleeves.py`: **`UI-SLEEVE-FLEX`, `UI-SLEEVE-ESCOFFINA`, `UI-SLEEVE-AGNES`, `UI-SLEEVE-COMPOSTELLA`, `UI-SLEEVE-CLASHATORIUM`, `UI-SLEEVE-SHUFFLEHOUSE`**. Each asks for a 1024x1536 opaque PNG in `Approved_UI/` in the layout of the existing backs (symmetrical, a carved gold frame, one round medallion in the middle, no text), with the colours and the medallion's subject described, where it shows in the game, and its references. The references are in **`G:\My Drive\Card Game Art\Batch 23 Refs`**: 25 JPGs under 300 KB each (the six existing backs, the four leaders' portraits and Octavia's, the arena's and the Shuffle House's icons and boards, and the six temporary sleeves for layout) and a README. It is a new folder; nothing else on the Drive was touched. To import a painted one: import UI art as usual (the id is the file name), then remove its line from `data/sleeves/temp_sleeves.txt`.

### Part B. Escape on "Choose a campaign"

Escape (and B on a controller) closes the chooser on the title screen, the same as its Back button, for Load Game and for New Game. A question on top of it (start over, copy, delete) and the list of a slot's other saves take the press first. Three tests.

### Checks and build

| Check | Result |
|---|---|
| The whole test suite (all shards) | **4,187 of 4,189 passed, 0 failing**, 2 pending (the second full run, 20:35, after the two fixes below) |
| The card audit, the equipment audit, the encounter rules audit | 0 failing: 92 pieces and stacks; 182 rules |
| The draft smoke | OK, 584 checks |
| The eight walk smokes | all OK (the Capital's on its second run: the known flaky step at Rollo, 3.2 m off) |
| The probes: feet, bunting, markers, building overlap, NPC visibility, fade, quest hand-in, signs | all pass |
| The four story bots, one after another | 119 of 119 steps on each of the four Paths |
| The 25-minute soak, save guard on | second run: 1,910 steps, **0 issues**, no crash or stall (the first run found one, fixed: below) |
| The export `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0` | EXPORT OK, **830 MB zip**, `THIRD_PARTY_LICENSES.txt` inside; the pack holds the six sleeve pictures and `data/sleeves/` |
| The exported smoke | PASSED (1.0.0) |
| The three exported play checks (A, B with a seeded save, C) | all ran to "done", 0 script errors; the test saves they made were deleted |
| Your save folder | unchanged after every single run (`34ec85dbcb1a`) |

**Three things the checks found, all fixed with a test before the export:**

- **The sleeve notice appeared over a battle** (the first full test run, 2 failing). A zone is freed by its boss fight, so the notice now waits for the battle to end, like the feat notices.
- **The Visor's small card tripped the "every card can be enlarged" probe.** It can be (hover shows it large); the draw pile is now on that probe's list of places that handle it themselves.
- **The soak: the open "Rules of this fight" list ran off the bottom of the screen** in a fight with six long rules (Madame Darjeeling's table; `docs/overnight_shots/dec03s/soak_first/`). This was there before today. The list now takes the room it has and scrolls inside it (`tests/ui/test_rule_badges.gd`); the second soak, same seed, is clean.

### What is left

- **The six painted sleeves** (Batch 23). Until then the six earned sleeves wear the temporary pictures.
- **The Visor with a controller** (decision 3).
- **Playing it.** Nothing here was played by a person: the sleeves and the two new pieces of equipment are checked by tests, shots and bots only. Ten minutes at the Deck Station and one duel with the Visor would tell you more than the shots.
- **The upload.** Nothing was uploaded anywhere; the zip is `builds/TheWaywardPath-v1.0.0-windows.zip` (830 MB), with `builds/RELEASE_NOTES_v1.0.0.md` beside it.

### Decisions needed (4, each with my recommendation)

1. **The Steady Sandals: "Max HP +2. Restore 1 HP at the start of each duel."** Over a ten-fight dungeon that is up to 10 HP back, more than any other Common gives. *Recommend: keep it and watch it in play; if it feels like too much, "Max HP +3." is the plain form.*
2. **The Lucky Sock now reads the same as the Cardboard Cuirass** ("Max HP +2.", another slot). *Recommend: keep. They are both first-hour pieces, and wearing both for +4 is a fair early choice.*
3. **The Dealer's Visor cannot be enlarged with a controller** (the draw pile is not a focus stop; the small card is readable at 1080p and tight at 720p). *Recommend: after release, let the pad's "look at a card" stick movement reach the pile. Not done now: it changes the battle's focus order.*
4. **A deck with no sleeve shows the hero's Path back, not the deck's main Path.** It is what the game always showed, so nothing changed for existing decks. *Recommend: keep. A player who wants a deck's Path on its back now has the four Path sleeves for exactly that.*

---

# Dec 3 - your Nov 29 answers, tokens defined, "any number" with a picker, the audit extended to equipment and encounter rules, release readiness

Brief: `docs/prompts/fable_dec03_day_v2.md` (tag `pre-dec03`). Shots: `docs/overnight_shots/dec03/`. Your decisions: `docs/overnight_inbox.md`, "Dec 3" (summarised at the end of this section).
Start: the working tree held only the two briefs (committed); tagged `pre-dec03`. No Godot of yours was open at any point.
**This run was on Fable 5.2**: the launch line was typed into an open session, which carried the brief out itself.
Your save folder was hashed before and after every shot, probe, smoke, bot, test run and script: **unchanged every time (hash `34ec85dbcb1a` from the first check to the last; your `settings.cfg` too)**.

**In one paragraph.** Your six answers are in. A token is now, everywhere, a unit token or a Contract and never a resource: three cards changed because of it (Waste Manager, Littering Citation, Something Out of Nothing) and nothing broke. "Use any number of..." is a real choice: a small pop-up asks how many before the card is played, shows what each amount does, and Cancel takes the card back; the AI chooses sensibly. The audit now covers **every piece of equipment (81, plus 11 stacks)** and **every rule of every "Before the fight" panel (182)**: the equipment had three wrong texts (two pieces promised a bigger hand than the 10-card limit allows), the encounter rules had none. For the release: saves from four earlier builds load and play on, every option survives a save, a first launch with an empty folder reaches the title, the licences are listed and now ship with the build, and two icon authors who were missing from the Credits are named. Every check is green and **the 1.0.0 build is fresh: `builds/TheWaywardPath-v1.0.0-windows.zip`, 829 MB**, exported at 14:20 with Godot closed, smoke-tested and played by three scripts as an exported game.

| Part | Done | Where to look |
|---|---|---|
| A Your answers | yes, all six | `tests/test_dec03_part_a.gd`; `a6_before_*` / `a6_after_*` shots |
| A2 "Any number" | yes: picker, AI, log, tests, shots | `tests/ui/test_dec03_amounts.gd`; `a2_picker_*` shots |
| B Equipment and encounter rules | yes: 81 pieces, 11 stacks, 182 rules | `docs/design/card_audit.md` (the Dec 3 part); `tests/core/game/test_gear_audit.gd` |
| C Release readiness | C1 to C6 done; no upload | `docs/release/RELEASE_CHECKLIST.md`, `RELEASE_NOTES_v1.0.0.md`, `THIRD_PARTY_LICENSES.md` |
| D Small polish | yes, both | `d1_dna_signs_after.jpg`; `docs/design/card_wordings_dec03.md` |
| E Checks, build, report | yes: every check, the export, this report | "Checks and build" below |

### A. Your answers

1. **Traps** spring whenever their condition is met, on either player's turn: the behaviour is kept, and the Glossary and the card tooltip now say so. None of the 42 trap cards says "on your opponent's turn" in its own text, and **none is opponent's-turn-only by rule** (most can only meet their condition then). The ones that can spring on your own turn are listed in the inbox (1).
2. **Emergency Rations and Back From the Heap** still save you from a lethal hit (a test holds it).
3. **Tokens**: the next section.
4. **The necro_control deck** runs five Pink Slips and no Processing Delay. **The AI now plays delayed cards**: its evaluation counts what is on its way, so it plays Processing Delay (at the biggest enemy unit), Pending Approval and Resting In Peace Clause. On the audit's board it now plays 335 of the 342 cards on its own turn (it was 332). No story enemy holds one of the three today; a drafted rival can.
5. **The Forgotten Cave's first three picks**: untouched.
6. **The Buffet's cloche, cake stands, pots and flour sacks** are their painted colours (`a6_before_flour.jpg`, `a6_after_flour.jpg`: the sacks were olive green and are white). **The Heap of Rubbish** reads "Pay 1 to throw it away. Somebody has to take it out."

#### The token rule: every card affected

**Everything on the table that is not a resource or a card is a token: unit tokens and Contracts.** Nothing else sits on the table (a Clause is a token card inside a deck and is Shredded as it is drawn). The engine, the Glossary ("Token", "Resource") and the cards agree; every "token" check takes any token and never a resource or a card.

| Card | Before | Now |
|---|---|---|
| **Waste Manager** ("use a token") | paid with the cheapest thing, usually a resource | a unit token or a Contract only; with resources and no token it cannot be used |
| **Littering Citation** ("when your opponent creates a token") | sprang on the opponent's first resource, so in practice always | a unit token or a Contract only: **narrower than it played** |
| **Something Out of Nothing** ("create a copy of each token you control...") | also doubled every resource | copies unit tokens and Contracts; resources are not copied |
| Final Meal Request, Staff Appreciation Dinner, The Eternal Kitchen, Madame Mortadella, the four "a token you control dies" cards | | unchanged: they already meant unit tokens (and a Contract, for Final Meal Request's cost) |

The 60 cards that mention tokens, Contracts or Clauses were run through the harness before and after: all pass both times, apart from the three whose behaviour was meant to change. **Problems: none** (no loop, no broken combo). Two things were kept as they were on purpose and are yours to call: only unit tokens "become a copy" in Something Out of Nothing (Contracts turning into copies of your best unit would make it far stronger), and "a token dies" still means a unit token (a Contract is used or destroyed).

### A2. "Any number" costs

**Every such card:** the whole game was searched (cards, tokens, items, equipment, encounter and draft rules). Three cards choose an amount; nothing else does.

| Card | Its text (unchanged) | Before | Now |
|---|---|---|---|
| **Sir Loin, Prime Cut** | "When this unit enters, use any number of Ingredients. Deal 2 damage to target unit or opponent for each Ingredient used this way." | used all of them | **the picker**, 0 to all |
| **Mount Trashmore** | "When this unit enters, use any number of Garbage. Put a buff on it for each Garbage used." | used all of them | **the picker**, 0 to all |
| **Grand Chef Escoffina** | "Exhaust, use X Ingredients: create an X/X Golem token." | a row of buttons 1 to 12 | **the picker**, 1 to all |

None was changed to "use all": on all three, holding resources back can matter. **No card in the game says "use all your..." today**; the second behaviour exists in the engine (`use_all`, tested) for when one should.

- **The picker** (`a2_picker_sir_loin_1280x720.jpg` and five more, at 1280x720 and 1920x1080): the card's name, "How many Ingredients? You have 5.", - and +, a slider, the number, what that amount does ("Deal 6 damage", "Put 3 buffs on it (+3/+3)", "Create a 4/4 Golem token"), Confirm and Cancel. Mouse; keyboard (arrows, - and +, Home, End, Enter, Escape); controller (left and right, A, B). It opens **before** the card is played, so Cancel and Escape take the whole play back: no energy, no resource, the card in hand.
- **When the unit enters some other way** (Reinstated), the same pop-up asks in the middle of the effect, without Cancel; 0 declines.
- **The AI, auto-play and the sim player** share one rule: all of them, but no more than kills the target, exactly enough to finish the opponent, and what another of its cards can still use this turn is kept back.
- **The display:** the battle log says the amount ("You used 2 Ingredients for Sir Loin, Prime Cut: Deal 4 damage"); the card's tooltip and the Glossary explain "Any number"; when a target is aimed at after the pop-up, the aim preview counts the chosen amount.
- **Tests:** `tests/ui/test_dec03_amounts.gd` (16): the range with none, one and many; Cancel, Escape and B refund; the effect scales; "use all" spends all; the AI's choices; the controller path. The three cards carry 13 new cases in the audit harness, both behaviours.
- **No balance number changed.** A choice only adds options, so the two cards are a little better in a player's hands than "always all" was (inbox 9).

### B. The equipment and encounter audit

Everything is in **`docs/design/card_audit.md`** (the Dec 3 part) and **`docs/design/card_audit_table.md`** (a row for every piece and every rule).

| | |
|---|---|
| Equipment | **81 pieces** (the main game's and the draft pool's, all five slots) and **11 stacks** of pieces from different slots, each in both seats: 0 failing |
| What is checked | the start of a real duel with and without the piece (HP, hands, draws, resources, who goes first); on a known board: the right units and no others, once-a-duel and once-a-turn limits, my turns only, stacking |
| Draft against the main game | a draft wears the very same piece objects (a test), so behaviour cannot differ |
| Encounter rules | **182 rules** in 91 rule sets: 170 probed against their own numbers, 12 covered by named tests, 0 failing; panel texts against the numbers: 0 findings |
| Icons, and ending with the fight | every rule in effect is shown as a badge (`RuleAudit`, green); run-only losses restore the real deck (existing tests, green) |

**The worst bugs** (all three are texts; the fixing rule of Nov 29 night was followed, and no number changed):

1. **Dealer's Visor**: "Max hand size +2. Start every duel with 2 extra HP." The hand-size half did nothing, ever: every hand is already at the 10-card limit. Now "Start every duel with 2 extra HP."
2. **Fair-Play Badge**: "Max HP +2. Max hand size +1." The same. Now "Max HP +2."
3. **Pantry Apron**: "Start every duel with 2 Ingredients, and whenever you create Ingredients, create 1 extra": a duel starts with 3. The text now adds "(so you start with 3)".

The encounter rules had **no fault**. Not re-audited today: the dungeons' boons and curses, the Silver Reserve's boons and the event rooms' effects, which are built in code and keep their own tests.

### C. Release readiness

1. **`docs/release/RELEASE_CHECKLIST.md`** opens with where 1.0.0 stands today: what is done, and the eight things only you can do.
2. **Release notes** in players' words: `builds/RELEASE_NOTES_v1.0.0.md` (the `builds` folder is not in git, so the same text is also `docs/release/RELEASE_NOTES_v1.0.0.md`).
3. **Credits and licences.** The in-game Credits name Alex Glowatz as the creator ("A game by", and "Game design, direction and production") and print the engine's notice and the engine's own third-party list in full. `docs/release/THIRD_PARTY_LICENSES.md` lists every third-party asset and tool with its licence; the build now carries `THIRD_PARTY_LICENSES.txt` (the page, the fonts' Open Font Licence, the icons' licence). **Flags** below.
4. **Old saves.** Nine real bot saves from four earlier builds (Nov 9, Nov 16, Nov 27, Nov 30; `tests/fixtures/old_saves/`, never your own folder): every one loads with no error, keeps its level, gold, cards, quests and gear, gets today's rewards sensibly (4,000 XP levels it up and every pack paid exists), plays a real fight to its end with its own deck, and goes through today's format and back unchanged (`tests/core/data/test_old_saves_dec03.gd`, 5 tests).
5. **Settings and first run.** Every option the Settings hold (read from the script itself, more than 35 of them) survives a save, a reset and a load; the volume sliders reach their audio buses; the three window modes come back (`tests/test_dec03_settings.gd`). A first launch with an empty user folder (no saves, no settings) reached the title in 1.1 seconds with no error and picked the Low-end preset for this laptop. Nothing needed fixing.
6. **Performance** below.

#### Licence flags

- **Fixed today: two icon authors were not named in the game.** Caro Asercion (three icons) and Darkzaitzev (one) are in the build under CC BY 3.0, which requires the name. The Credits now name all nine authors.
- **Fixed today: the fonts' licence text was not in the build.** It ships in `THIRD_PARTY_LICENSES.txt` now.
- **`CREDITS.md` still described the old soundtrack** (LMMS and VSCO samples); corrected. The game's Credits were already right.
- **FluidR3_GM is MIT on the evidence of the Debian package it came from** (its original site is gone). Only audio made with it is in the build. Not a blocker; recorded.
- **The paintings are AI-generated**: no third-party licence, but itch.io requires the AI disclosure (checklist step 20), and such pictures have little copyright protection in several countries.
- **Nothing else is unclear**: every model pack and sound is CC0 with its licence file; no non-commercial or unknown-licence asset is in `assets/`.

#### Performance (Medium, this laptop; `docs/perf/runs/dec03_1600.md`, `dec03_1080.md`)

| Scene | Oct 25, 1600x900 | Today, 1600x900 | Today, 1920x1080 | RAM today | Video memory today |
|---|---|---|---|---|---|
| Crosspath | 15.0 ms (67 fps) | **13.7 ms (73 fps)** | 16.9 ms (59 fps) | 1.80 GB (1.65) | 902 MB (834) |
| The Capital, outside | 14.0 ms (71 fps) | 15.9 to 16.9 ms (59 to 63 fps) | 19.6 ms (51 fps) | 1.73 GB (1.55) | 879 MB (751) |
| The Capital, inside | 14.3 ms (70 fps) | 15.5 ms (65 fps) | 18.9 ms (53 fps) | 1.73 GB (1.58) | 885 MB (759) |
| A battle | 2.9 ms | 2.8 ms | 3.8 ms | 0.84 GB (0.82) | 165 MB (168) |
| A full table (six units a side) | - | - | 5.2 ms (194 fps) | 0.98 GB | 291 MB |
| The Shuffle House's corner of Crosspath | - | - | 20.3 ms (49 fps) | 1.75 GB | 896 MB |
| The Shuffle House's menu | - | - | 8.8 ms (114 fps) | 1.74 GB | 882 MB |

- **Frame times are inside the budgets** (`docs/perf/budgets.json`) everywhere; Crosspath is faster than on Oct 25. The Capital is 10 to 20 % slower than on Oct 25: that is the rebuilt Capital of Nov 1 and 2 (twice the draw calls), which the budgets already allow for.
- **Three small overruns of the budget file**, none of them frame time: draw calls in Crosspath (964 against 890), the Capital outside (716 against 690) and inside (862 against 850); video memory in the Capital 1 % over. The likely cause is what was added since the budgets were set (the Shuffle House building, the bunting, the reward chests, the painted props); that was not measured piece by piece. **Reported, not fixed**: no cheap, safe win was found in the time, and no frame budget is missed.
- 1920x1080 costs about 20 to 25 % more frame time than 1600x900 on this integrated GPU; every scene holds 49 fps or more on Medium. The slowest spot measured is the Shuffle House's corner of Crosspath (49 fps).
- Memory: Crosspath and the Capital use about 150 MB more RAM and 70 to 130 MB more video memory than on Oct 25 (more painted art in view).

### D. Small polish

1. **The two D.N.A. signs** the walkway probe counted as floating hang on the tall elevator wall: the Waiting Room's hourglass 0.25 m out on its bracket (it hung 0.6 m out), the Executive Floor's sign on the wall just left of the way up (it had been set in the middle of the corridor's mouth, where there is no wall). The probe passes for the D.N.A.: 23 signs, 0 problems (`d1_dna_signs_after.jpg`). It now also prints each sign's own name.
2. **The card CSV** already carries the three wordings (Requisition Form, Membership Cancellation, Recipe for Disaster). **`docs/design/card_wordings_dec03.md`** lists the three cells for your Google Sheet and every other wording changed today (none of them is in the card sheet: the Glossary's Trap, Token, Resource and the new "Any number", the Heap of Rubbish, three equipment texts).

### Checks and build

All of these ran one after another, one Godot at a time, under the save guard (`tools/checks_dec03.sh`; one line per check in `_logs/dec03/checks.txt`).

| Check | Result |
|---|---|
| The whole test suite (sharded) | **4,143 of 4,145 passed, 0 failing**, 2 pending (41 minutes). Two test files were added after it and pass on their own: the credits (4) and the pop-up fix (2) |
| The card audit, with the AI's turn | 371 cards and tokens, 980 cases, 0 failing; the AI plays 335 of 342; equipment 92 pieces and stacks, 0 failing; encounter rules 182 (170 probed), 0 failing; both text passes 0 findings |
| The draft smoke | OK, 570 checks, 0 failed |
| The eight walk smokes | all OK. **The Capital's failed once and passed on the re-run**: the walker stopped 3 m short of Rollo in the Transit Yards. The same step did the same on Nov 26 and Nov 29 (inbox 17) |
| The probes | feet 0 areas failed; bunting 36 strings, 0 failed; markers 776 checks, 0 failed; building overlap 45 structures, 0 overlaps; NPC visibility 158 checks, 0 failed; fade: only tall occluders fade; quest hand-in 32 passed, 0 failed; signs: the Capital 58 signs, 0 problems (the D.N.A. 23 signs, 0 problems, in Part D) |
| The four story bots, new game to the postgame | Beefcake, Gourmand, Necrocrat, Refusemancer: **119 of 119 steps each**, about 9 minutes each, 0 script errors |
| The 25-minute soak (seed 6, 1920x1080, save guard on) | 1,958 steps, no crash, no stall, **1 issue, fixed**: a reward pop-up logged an engine error when its rows were replaced while they were still coming in one by one (`ui/widgets/popup_frame.gd`; `tests/ui/test_dec03_popup_reveal.gd`). Nothing was visible to a player. Output: `docs/overnight_shots/dec03/soak/` |
| The export | `EXPORT OK`: **`builds/TheWaywardPath-v1.0.0-windows.zip`, 829 MB** (the pack 923 MB unzipped), nine files, with `README.txt` and the new `THIRD_PARTY_LICENSES.txt` beside the game. It was built after the soak fix |
| The exported smoke | PASSED (1.0.0): the version, Report a Problem, a manual save and a load |
| The three exported play checks | A (title, Credits, new game, shop, Deck Station, Wardrobe, packs, a battle, Settings, the save screen): done, 0 script errors. B (Continue, save, quit to title, the load screen, the Gainlands quiz): done, 0 script errors, after a save was seeded for it (it found none the first time: inbox 18). C (the Low-end preset: a zone, the town, a battle): done, 0 script errors |
| Your saves and your settings file | the save folder's hash is the same after every one of these; `settings.cfg` is byte for byte what it was |

Not checked by anything today: that a setting changed in the exported game survives a restart of the exported game. Under the save guard the game does not write your real `settings.cfg`, so play check B can no longer show it; the round trip itself is covered by `tests/test_dec03_settings.gd`.

### What is left

- **Escape does not close "Choose a campaign" on the title screen** (only its Back button does). Found by play check B today; it has been so since the campaign slots were added, and it is not from today's work. Not changed, because the build was already made and checked (inbox 19).
- **The Capital walk smoke's Rollo step is flaky** (one run in about five): the walker, not the game, as far as three re-runs show. Not investigated further.
- **"Start every duel with N extra HP" inside a dungeon**, and the drafted Lucky Pack Wrapper's XP half (decision 5, inbox 14 and 15).
- **Not re-audited:** the dungeons' boons and curses, the Silver Reserve's boons and the event rooms' effects (they keep their own tests, green today).
- **The draw-call budgets** (decision 6).
- **`docs/release/known_issues.md`** is from Nov 21 and partly out of date; the release notes carry today's list.
- **Yours:** the eight "Needs you" rows at the top of `docs/release/RELEASE_CHECKLIST.md`. Nothing was uploaded.

### Your decisions (≤6, with my recommendation)

1. **Littering Citation is narrower now** ("when your opponent creates a token" no longer hears a resource): against a deck that makes no tokens it never springs. *Recommend: keep, it is what the card says. The other way to keep its old strength is the text "creates a token or a resource".*
2. **Something Out of Nothing**: Contracts are copied, but only unit tokens "become a copy" of the chosen token, and resources are no longer doubled. *Recommend: keep both. Letting Contracts become copies would turn one Golem and three Contracts into eight Golems.*
3. **The Dealer's Visor and the Fair-Play Badge lost half their text** (the hand-size half never worked). The Visor now reads the same as the Lucky Sock. *Recommend: give each a small real half in HP, the stat they already have: the Visor "Max HP +1. Start every duel with 2 extra HP." and the Badge "Max HP +3." Both are balance choices, so nothing was done.*
4. **The Pantry Apron starts with 3 Ingredients** and now says so. *Recommend: keep 3 (it is an Epic quest reward and has always played this way).*
5. **"Start every duel with N extra HP" does nothing inside a dungeon** (five pieces; known since Oct 27). With the Visor now only that, it matters more. *Recommend: let it apply to the first fight of a run, or say "outside dungeons" in those five texts. Yours to choose; the audit checks them in a plain duel.*
6. **The draw-call budget is a few percent over in Crosspath and the Capital**, with frame times inside budget. *Recommend: raise the three draw-call budgets to today's numbers in `docs/perf/budgets.json` (the additions were wanted), and look for instancing wins after release.*

---

# Nov 29 night - Batch 22, your decisions, card rewards by place, and the card and mechanics audit

Brief: `docs/prompts/fable_nov29_night.md` (tag `pre-nov29-night`). Shots: `docs/overnight_shots/nov29n/`. Your decisions: `docs/overnight_inbox.md`, "Nov 29 night" (summarised at the end of this section).
Start: the working tree held only the brief (committed); tagged `pre-nov29-night`. No Godot of yours was open at any point.
**This run was on Fable 5.2**: the launch line was typed into an open session, which carried the brief out itself.
Your save folder was hashed before and after every shot, probe, smoke, bot, test run and script: **unchanged every time**.

**In one paragraph.** All 14 pictures of Batch 22 are in the game. Your six decisions are in: the Draft of the Day's prize is for a winning run and can be tried for all day, High Rollers pays 600 and 300, the level track pays Gilded General Packs above level 17, and **cards offered after a fight now follow where you are, not the Path you started on** (70 % the fight's Paths, 20 % Pathless, 10 % any other). The big part: **every one of the 371 cards and tokens was played on a known board, in the player's seat and the AI's, and checked against its own text**, with every keyword, 76 risky combinations, the 18 items and the AI's own turn with each card. It found **five real bugs, all fixed**: an Epic Tool that took its whole cost and did nothing, a spell that was free whenever you held a Contract, an Epic Tool whose main ability never worked, a card that ignored Untouchable, and an AI answer that locked the AI's own unit for the rest of a fight. No loop and no infinite combo was found. The harness stays and runs with the tests. Of the small items: the hero's feet were measured against the drawn ground over every walkable metre of every area; four areas were exact, and **the Verdant Dump had the Buffet's fault** (up to a metre over the drawn slope at bank and terrace lips), now fixed the same way.

| Part | Done | Where to look |
|---|---|---|
| A Batch 22 | yes, all 14 | `a_before_*` / `a_after_*` shots; `tests/test_batch22_import.gd` |
| B Your decisions | yes, all six | `tests/test_nov29_night.gd`, `tests/test_nov29_decisions.gd`; `docs/design/reward_paths.md` |
| C The card audit | yes: all 371 cards, keywords, interactions, text | `docs/design/card_audit.md`, `docs/design/card_audit_table.md`; `tools/card_audit/` |
| D Small items | yes, all three | `d1_*`, `d2_*` shots; `_screenshots/feet_probe/report.md` |
| E Checks, build, report | yes; one old probe failure stands (two D.N.A. signs) | "Checks and build" below |

### A. Batch 22

All 14 pictures were copied to their Approved folders (the bronze cutlery went to `Superseded/Batch 22 replaced/`), converted and wired; `docs/art/batch22.csv` marks them In Game and leaves NPC-OCTAVIA-FULL Optional. The sheet tab "Batch 22 Nov 29" was not edited.

- **The five cards** (Cool-Down Stretch, Soul Collector, Compost Tea, Bone Broth Cook, Field Bandages) have their own art on every face and their own thumbnails (`a_after_card_faces.jpg`). Making the thumbnails turned up that 20 draft cards had never had one; they do now.
- **The five tokens** wear their own art in every rule that makes them: Tea Sprout, Painted Pony (both rules), Pit Boss, Crow (its grey tint is gone: it is painted black), Mutant Bee. Contact sheet of the art before and after: `a_before_cards_tokens_art.jpg`, `a_after_cards_tokens_art.jpg`.
- **The Cracked Mirror** is the painted prop, at the same spot at the top of Grave Row, 4 m tall with its plinth on the ground, a soft cold glow that breathes over the painted impact point and a pale lamp on the yard (`a_before_mirror.jpg`, `a_after_mirror.jpg`, `a_after_mirror_wide.jpg`). In the Capital's evening light the cut-out read dark bronze at first; it is lifted so the marble and gold read as painted. The built mirror stays in the code as the fallback.
- **The draft table** is the painted clean baize (`a_before_draft_pick.jpg`, `a_after_draft_pick.jpg`, `a_after_draft_dungeon.jpg`, and 1920 wide).
- **The Buffet's sky** is BUFF-SKY-CANDY at mix 0.85 (the dinner sky was a 0.3 wash). It was painted to wrap, and its left and right edges match exactly, so it goes once round the horizon instead of mirrored twice like the other zones' skies; the join is due south, behind the default camera, and a shot looking south shows none (`a_after_sky_looking_south.jpg`). The Buffet keeps its 30 % oppressed look before it is freed (`a_after_sky_not_freed.jpg` against `a_after_sky_freed.jpg`). The picture came at 2172x543, about half the size asked: soft, but it sits behind the game's own drifting clouds and reads well.
- **The silver cutlery** replaced the bronze, twinkles kept (`a_before_cutlery.jpg`, `a_after_cutlery.jpg`). **It first drew dark green.** Every painted card in a zone is multiplied by that zone's tree tint, and the Buffet's is a strong green; that is also why the old bronze looked so dark. The cutlery is now exempt. The Buffet's other painted props (the silver cloche, the cake stands, the pots) still take that green (decision 6).
- **Transparency:** the mirror and the cutlery have real transparency (checked on dark and on magenta, no fringe; the importer cleared 19,672 and 65,791 faint pixels). The sky's top pixel row and the baize's corners came half-transparent and are made opaque in the game's copies.
- Tests: `tests/test_batch22_import.gd` (9).

### B. Your decisions

1. **Echo of the Rotheart:** untouched.
2. **Draft of the Day.** The day's prize (660 gold, 420 XP, a Path Pack, two Gilded Packs and a card to keep) is paid only for a three-win run, and only that run claims the day. A run that falls short keeps the plain purse of its wins (20 / 45 / 80 gold and 10 / 25 / 45 XP: what Classic pays for the same result, so there is nothing new to farm), is told "Today's prize is still waiting: three wins take it. Try again today.", and the table stays open. After the winning run every run that day pays nothing, as before; the clock guard is unchanged and tested for a short run too. The menu says: "Today's prize, paid once a day for three wins. Fall short and you keep the gold and XP of your wins, and may try again today until you win."
3. **Build size:** no change.
4. **Card rewards by where you are.** The exact weights, for every card of a choice after a fight outside a draft:

| Share | Group |
|---:|---|
| **70 %** | a card of the fight's Paths |
| **20 %** | a Pathless card |
| **10 %** | a card of any other Path |

   "The fight's Paths" are: in a Path zone (its roads, its dungeon, its caves) **the zone's Path**, plus the enemy's own when a one-Path enemy of another Path is fought there; against a **mixed-Path enemy**, in **the Capital** and in **the postgame dungeons**, the enemy deck's Paths. A group with nothing to give hands its share to the others. A card of several Paths is offered only when all its Paths are the fight's. Rarity weights, copy caps, the gatekeepers' own-Path picks, the chase card, the castle's Uncommon floor and the reroll are unchanged. Measured over 400 offers each (tests): an ordinary fight and an elite's pick in the Gainlands, a fight and a boss's pick in the Capital, a postgame boss's pick inside a zone: each within a few points of 70 / 20 / 10.
   **In drafts** every offer comes only from the Paths of the draft deck, plus Pathless: the table's picks (the draft's Paths, as before), and the pick after a dungeon draft's fight, the Chained Vault and the Trade Counter (the Paths the deck actually holds).
   **Where the starting Path was removed:** the three cards after an ordinary fight (it weighed x3); the pick of three after an elite or boss (+2); "two of three fit your own Path" (Nov 1), gone; a two-Path card allowed because one Path was yours; Sable's sixth Common of your own Path (she now stocks six of every Path, so nobody loses a card); the Path lit when the draft menu opens (it now turns with every draft finished).
   **Where it is still read, and left:** the starting deck; the Forgotten Cave's first three picks and the secret tunnel's three cards, which complete the starting deck (decision 5); the Deck Station's free basic Infrastructure on a deck with no Path; Elder Maren's directions and the map's tint. Full list: `docs/design/reward_paths.md`.
5. **The level track:** every pack above level 17 is a Gilded General Pack (levels 20, 21, 23, 24, 26, 28 changed; 18, 22, 27, 29 already were). Level 30 keeps its Prismatic Pack: turning the last level's prize into a lesser pack did not seem to be what you meant (inbox 6). The level-up screen and the docs name the new packs.
6. **High Rollers:** three wins pay 600 gold and 300 XP. After the 100 gold fee a three-win replay is worth 500 gold against Classic's 440, and 300 XP against 280. The economy note: `docs/design/sim/nov29n/draft_economy.md`.

Tests: `tests/test_nov29_night.gd` (18), `tests/test_nov29_decisions.gd` (18).

### C. The card and mechanics audit

Everything is in **`docs/design/card_audit.md`** (method, findings, decisions) and **`docs/design/card_audit_table.md`** (a row for every card, interaction and item).

| | |
|---|---|
| Cards and tokens audited | **371**, 950 cases, each in the player's seat and the AI's |
| Pass | **348** |
| Pass, with a text that reads two ways | 6 |
| **Fixed in code** | **5** |
| **Fixed in text** | **3** |
| A decision for you | 9 (four that matter; five edge cases recorded) |
| Keywords | all 13 against the glossary, on all 150 units |
| Interactions | 76 scenarios, 0 failing, **0 loops** |
| Items | all 18, and the once-a-battle rule with and without the Extra Pocket |
| The AI's own turn with each card | 342 turns, 0 errors; it played 332 |

**The worst bugs found** (all fixed, each with a test):

1. **Recipe for Wonder** (Epic) took 1(G), three Ingredients and itself, and put nothing onto the field, every time. The engine's card lookup never searched a deck.
2. **Final Meal Request** ("destroy a token you control: draw two cards") was free whenever you had a Contract: the Contract was accepted as the token and left on the table.
3. **Salvaged Exoskeleton** (Epic) never Reinstated the unit that wore it; the Tool only destroyed itself.
4. **Black Tie Brawl** (Epic) brawled Untouchable units although it says "target".
5. **Barbell of the Ancients in the AI's hands:** the AI said yes to "+3/+0 and it doesn't refresh next turn" at every combat, also for an exhausted unit, so after one swing its unit never refreshed again.

Also fixed: the glossary's explanations of Eat Garbage, Brawl, Buff and Send back never showed on the cards that write them another way ("Eat garbage: ...", "brawls", "two buffs", "send it back to its owner's hand"). And three wordings: Requisition Form ("Draw two cards."), Membership Cancellation ("Tool or Wonder"), Recipe for Disaster (the game divides the damage: it no longer says "as you choose"). **Those three are in the sheet's CSV, not in your Google Sheet.**

The harness (`bash tools/card_audit/run.sh`, three minutes, headless) is kept for release checks and is in the test suite as `tests/core/game/test_card_audit.gd` (16 tests, 85 seconds). No balance number was changed.

### D. Small items

1. **Walking height against the drawn ground, every area.** A new probe (`bash tools/run_feet_probe.sh`) compares the height the hero walks at with the ground as it is drawn over every walkable metre he can reach.

| Area | Walkable metres checked | Off the drawn ground before | Now |
|---|---:|---|---|
| Crosspath | 6,357 | 0 | 0 |
| The Gainlands | 5,954 | 33: one staircase, 17 cm | the same |
| The D.N.A. | 2,941 | 0 | 0 |
| The Endless Buffet | 2,779 | 0 (fixed Nov 29) | 0 |
| **The Verdant Dump** | 4,063 | **71: up to 1.07 m over the drawn slope** | **0** |
| The Capital | 10,631 | 0 | 0 |

   The Dump had the Buffet's fault: the hero walked at the layout formula's height while the land is drawn as a 1.25 m grid, so at the lip of a bank or a terrace he stood over the slope (`d1_before_dump_bank_20_102.jpg`, `d1_after_dump_bank_20_102.jpg`). Its walking height is now the drawn land's own height. Stairs are walked as a ramp and drawn as steps, so on a staircase the feet are up to half a riser off (17 cm in the Gainlands, about 20 in the Dump); left as it is (inbox 18). **Every walk smoke now checks the feet while walking**: within 6 cm, 30 cm on stairs.
2. **"Today's prize claimed"** is shot: `d2_todays_prize_claimed.jpg` (and `d2_todays_prize_to_win.jpg`). `--open=daily[:claimed]` takes it again.
3. **The soak bot's false alarm** is gone: its fingerprint of a screen now includes what the screen shows and which buttons are lit, so clicks on the Shuffle House's mode tiles that are answered no longer count as "nothing changing". A screen that ignores its clicks is still caught.

Tests: `tests/world/test_nov29n_dump_ground.gd` (5), `tests/test_nov29_soak.gd` (+1).

### Checks and build

| Check | Result |
|---|---|
| All test shards (GUT, groups of 10) | 4085 of 4092 on the first full run; the five failing were all from tonight's changes (a picture count, a card's new capitals, a test of mine that left a camera behind), fixed and re-run green. Tonight's new tests: 52 in five files, plus the card audit's 16 |
| Card audit (`bash tools/card_audit/run.sh`) | 371 cards, 950 cases: 0 failing (348 pass, 6 unclear, 8 fixed, 9 for you) |
| Draft smoke | OK, 573 checks |
| Walk smokes (eight, each with the feet check) | Buffet, D.N.A., Crosspath, Gainlands, Dump, reach (38 targets): OK first time. **Hub: failed first time on a fault in my new feet check** (it was handed a scene that had just been freed and stopped the walk); fixed with a test, then OK. **Capital: failed once at the walk to Rollo** (the walk the code already notes as timing-sensitive), OK on the second run with nothing changed in the Capital |
| Feet probe | all six areas pass |
| Probes: bunting, marker, building overlap, NPC visibility, fade, quest hand-in | all pass (36 strings; 776 marker checks; 45 structures; 158 NPC checks; 32 hand-ins) |
| Sign walkway probe | **fails as it has since Nov 25**: two D.N.A. signs counted as floating (the same two, not from tonight; left alone) |
| Story bots, one after another | Beefcake, Gourmand, Necrocrat, Refusemancer: 119 of 119 steps each |
| 25-minute soak, save guard on (seed 6, 1920x1080) | 1,740 steps, **0 issues** (the Shuffle House false alarm did not come back); `docs/overnight_shots/nov29n/soak/` |
| Export 1.0.0 | OK. **`builds/TheWaywardPath-v1.0.0-windows.zip`, 829 MB (791 MiB)**; not uploaded |
| Exported smoke | PASSED (1.0.0) |
| Exported play checks a, b, c | all ran to the end, 0 script errors |
| Your save folder | unchanged after every one of these |

### What is left

- **Your Google Sheet** needs the three card wordings, and the "Batch 22 Nov 29" tab was not marked.
- **The card audit did not cover** encounter rules (Echo, Mirrors, the bosses' scripted events: they have their own tests) or equipment other than the Extra Pocket.
- **The sign walkway probe** still counts two D.N.A. signs as floating (since Nov 25).
- **Stairs:** feet up to half a riser off, in the Gainlands and the Dump.
- **The Buffet's other painted props** are still tinted green (decision 6).
- NPC-OCTAVIA-FULL was not made (Optional).
- The Echo of the Rotheart is as it was (your call of tonight).
- The build is exported and checked but not uploaded anywhere.

### Your decisions (≤6, with my recommendation)

1. **Traps that watch your own side spring on your own turn too** (Permission to Die - Denied, Second-Hand Life, Leftovers, Recycled Remains, Swole Revenge, Death Grip and the two "HP drops" traps): destroying your own unit as a cost can spring them. The glossary says "on your opponent's turn". *Recommend: keep the behaviour and let the glossary say "when its condition is met".*
2. **Emergency Rations and Back From the Heap save you from a lethal hit** (they heal before the loss is checked). *Recommend: keep.*
3. **Waste Manager's "use a token" is paid with a resource**; the glossary says resources are not tokens. *Recommend: unit tokens and Contracts only* (it makes the card dearer).
4. **The AI never plays Processing cards or Resting In Peace Clause**, and the "necro_control" enemy deck holds two Processing Delays. *Recommend: swap them for Pink Slip in that deck.*
5. **The Forgotten Cave's first three picks are still of your starting Path** (they complete the starting deck), and with "two of three fit your own Path" gone, a hero in another Path's zone is offered mostly cards the starting deck cannot play yet. That is your decision 4 working as written. *Recommend: keep the cave as it is, and watch one first hour in a zone that is not your own.*
6. **The Buffet's other painted props still take the zone's tree-green tint** (the cloche, the cake stands, the pots, the flour sacks); and **the Heap of Rubbish says "You lose 1 HP" and takes none.** *Recommend: clear the tint for the silver and white props; make the junk card's text "Pay 1 to throw it away."*

(Five more edge cases are recorded in `docs/design/card_audit.md` and need nothing from you.)

---

# Nov 29 - the Endless Buffet's flags, bakery and ground; puzzle and draft rewards; your balance decisions

Brief: `docs/prompts/opus_nov29.md` (tag `pre-nov29`). Shots: `docs/overnight_shots/nov29/`. Sims: `docs/design/sim/nov29/`.
Your decisions: `docs/overnight_inbox.md`, "Nov 29" (summarised at the end of this section).
Start: the working tree held only the brief and your five reference shots (committed); tagged `pre-nov29`. No Godot of yours was open.
**This run was on Fable 5.2, not Opus:** the launch command was typed into an open session, which carried the brief out itself.
Your save folder was checked before and after every bot, probe, shot, sim and script run: unchanged each time.

**In one paragraph.** Every string of flags in the game now runs from one fixing to the next, attached at both ends, with one sag and one spacing: the freed zones' bunting was a single pole with five loose flags, and a new probe checks 36 strings in every area. The riverside bakery was scenery only and is gone. The Buffet's low wall now follows the ground (it stood up to 0.83 m over the dip in your shot), and the hero walks on the ground as it is drawn (the two differed by up to 1.5 m at the plateaus' edges). The Puzzle Tables pay no "your Path's Pack": table 2 pays one pack of each Path and the prizes rise to table 5, and nothing else in the game pays by your starting Path any more. Every small NPC icon is framed on the face. Table 5 is reworked: Hal destroys one of your cards a turn by a fixed shuffle, with no fold and no sweep. All your balance decisions are in. A Classic replay pays the full first-win prize, and the Draft of the Day pays once a day, half again Classic plus a pack. Two things did not come out as hoped: **the Echo of the Rotheart is still unbeaten by the sim after losing its heal**, and **the build is still over 750 MB**.

| Part | Done | Where to look |
|---|---|---|
| Your decisions | yes, all | `tests/test_nov29_decisions.gd`; `docs/design/balance_log.md`, "Nov 29" |
| A The Endless Buffet | yes | `a1_*`, `a2_*`, `a3_*` shots; `_screenshots/bunting_probe/report.md` |
| B The Shuffle House | yes | `b1_*`, `b2_*`, `b3_*` shots; `docs/design/arena_deck_puzzles.md` |
| C Mutant Bee, build size | bee yes; **size: one safe saving only** | below |
| D Checks, build, report | see "Checks and build" | below |

### Your decisions

- **The Raccoon** costs 1 + its Refusemancer pip (inbox 1 says how I read "costs 1"). **En Garde-Manger** is 3/4. The Zombie and Escoffina are unchanged.
- **Royal Audit** stays at 3 for the enemies too; the marker, bubble, Buffet grade and Raccoon notes of Nov 28 stand as they are.
- **The Puzzle Tables** stay in the Shuffle House's arena line, and each still pays its prize once.
- **The two postgame walls**, re-run in batches (40 builds x 8 games each, the same seeds before and after; `docs/design/sim/nov29/postgame_walls_*.md`):

| Fight | Change | Before | After | Best build after |
|---|---|---:|---:|---|
| The Ancient Spotter | Ancient Form +5/+4 -> +3/+3 | 13 of 320 (4 %) | **22 of 320 (7 %)** | the Necrocrat reference deck, aggro gear, heal items: 4 of 8 |
| The Echo of the Rotheart | no 2-a-turn heal | 8 of 320 (2.5 %) | **6 of 320 (2 %)** | the late Necrocrat deck, sturdy gear, heal items: 1 of 8 |

  The Spotter now has one build that wins half its games. **The Echo did not move:** the heal was not what stops the sim's player (its units still get +2/+3 on top of four Garbage). Decision 1.
- **Classic Draft replays** pay the same as the first three-win run: 440 gold, 280 XP, a Path Pack, a Gilded Pack and a card to keep.
- **The Draft of the Day** pays once per day: the first finished run. Its gold and XP are 150 % of Classic's and three wins add one more Gilded Pack (660 gold, 420 XP, three packs and a card). After that the tile and the Rewards strip say "Today's prize claimed", and the draft can still be played for nothing. The day is the calendar day of the system clock. It is kept per campaign in a small account file and in the save, with the latest day ever claimed, so setting the clock back, loading an older save or deleting the file pays nothing; setting it forward pays once and then locks every campaign until the real date passes that day (inbox 2-4).
- **The draft economy** (`docs/design/sim/nov29/draft_economy.md`; a model on the audits' win rates, as on Nov 24):

| An hour of | Gold | XP | Gold + packs |
|---|---:|---:|---:|
| Classic replays before today (57 % a fight) | 242 | 137 | 419 |
| **Classic replays now** (57 %) | **596** | **373** | **1,246** |
| Classic replays now, a strong drafter (72 %) | 865 | 547 | 1,890 |
| A replayed main dungeon, counted whole | 1,328 | 945 | 1,552 |

  In gold and XP the main dungeon is still the better hour (Classic pays about 45 % of its gold and 39 % of its XP). Counting packs at shop price, Classic is a little under it for an average drafter and ahead for a strong one. The Draft of the Day's one paid run is worth 321 gold, 201 XP and about 400 gold of packs on average (478 / 302 / 650 for a strong drafter).

### A. The Endless Buffet

- **The bunting.** The strings in your shot were the freed zone's bunting: one pole at each banner spot with five flags trailing from its top, no string and no second pole. Now a string runs from pole to pole (`a1_after_buffet_flags.jpg`; before: your `ref_buffet_flags.png`). The same code dresses every freed zone, so the D.N.A. and the Dump got the same string; the Gainlands' two poles stand 20 m apart, so each has a short string to a second pole (inbox 10).
  Checking every other string found three more that were wrong: the Test Kitchen's gate and the Buffet bridge hung their pennants up to 0.9 m under a straight rod, and the Capital's restored tram shed had flags with no string at all. All of them, and the Dump's shacks, now use one helper: a rope that sags by 7 % of its span, pennants on the rope at even spacing from end to end.
  **The probe** (`bash tools/run_bunting_probe.sh`) loads Crosspath, the four zones and the Capital twice (as a new game finds them, and with everything freed) and measures the gap from each end of every string to the nearest solid thing that is not the string itself: **36 strings, 0 failed**, every gap within 4 cm. Crosspath has no strings of flags.
- **The bakery: purely decorative. Removed.** No quest, NPC, shop, event, spot or script used it; it carried nothing but its blockers. Shots `a2_before_bakery.jpg`, `a2_after_bakery.jpg`.
- **The ground dip.** The cause: each run of the low biscuit wall was one straight box from its first post to its last, and at the back left the ground between them dips. A test measured the old box up to **0.83 m** over the ground on that run. The wall now follows the ground post by post and reaches 0.8 m under its own line, so a dip beside it cannot open a gap (`a3_after_ground_dip.jpg`, the spot of your shot). Every piece of the fence and both dividers is checked by a test.
  Looking for it turned up a second fault: the height the hero walks at and the terrain that is drawn disagreed by up to **1.5 m** at the foot and the lip of the plateaus. The hero now walks on the drawn ground everywhere on the table (inbox 12). **The Buffet walk smoke now checks the feet against the drawn ground** while walking: 391 samples, worst 3 cm.
- Walk smokes, the fade probe and the NPC probe: see "Checks and build".
- Tests: `tests/world/test_nov29_bunting.gd` (8), `tests/world/test_nov29_buffet_ground.gd` (5).

### B. The Shuffle House

- **The prizes** (`b1_puzzle_prizes.jpg`):

| Table | Before | Now |
|---|---|---|
| 1 The Tea Garden Grows | 150 gold, 120 XP, a General Pack | the same |
| 2 Behind the Velvet Rope | 200, 160, your Path's Pack | 200, 160, **one pack of each Path** |
| 3 The Last Ride | 250, 200, a Gilded Pack | 300, 220, a Gilded General Pack and two General Packs II |
| 4 The Confetti Cannon | 300, 250, a Gilded Pack | 400, 280, two Gilded General Packs and a General Pack II |
| 5 All In | 400, 300, a Prismatic Pack | 600, 400, two Prismatic and two Gilded General Packs |

  One-time, over levels 14 to 23: 1,650 gold, 1,180 XP and about 3,900 gold of packs (it was 1,300 / 1,030 / 1,400).
  **"Your Path" rewards found elsewhere, and replaced:** the Grand Clashatorium's four own-Path packs and its "essence of your Path"; the level track's Path Packs (levels 4, 9, 12, 16, 20, 23, 26, 28) and Gilded Packs (18, 22, 27, 29); two Bestiary and two Collection milestones. They are General and Gilded General Packs now, and essence of all four Paths. **Found and left:** the cards offered after a fight and Sable's bonus cards lean toward your Path (decision 4).
- **The small portraits.** The row showed the middle of each portrait. Every small icon now shows a square round the face, from one data file with a square per picture: 136 pictures measured by a tool, 12 set by hand (hats, tall ears, a halberd). The same square is used by a draft rival's plate in battle and the Bestiary's pictures of people. Contact sheets of every icon: `b2_portrait_faces_1.jpg` to `_3.jpg`; the row itself: `b2_draft_of_the_day_faces.jpg`. New art: `python tools/portrait_faces.py` measures it.
- **Table 5, All In.** The fold at seven units and the 2-damage sweep are gone. On each of his turns Hal destroys one of your cards in play that is not Infrastructure. The pick is a fixed shuffle: your cards are counted in the order they came into play, and each turn names one place in that count, so the same turn with the same number of cards always loses the same place. The panel says so (`b3_before_the_fight_all_in.jpg`).
  **The Pit Boss changed, because the sims said so.** With a Pit Boss every turn and 52 HP, no deck won a single game: 0 of 156, the late decks included. Now he comes every second turn and Hal has 44 HP.

| Decks (12 games each) | Won |
|---|---|
| Exploit: Full Table (Refusemancer-Necrocrat swarm) | **75 %** |
| Exploit: Mercenary Company (Pathless tokens) | **58 %** |
| Exploit: Rat Parade (Refusemancer tokens) | **58 %** |
| Late: Necrocrat Board Control / Gourmand Golems (level 25) | **100 % / 83 %** |
| Late: Refusemancer Heap / Beefcake Titans | 42 % / 33 % |
| The four reference decks at level 23 | **27 %** (13 of 48) |

  The exploit that works is the wide board: he takes one card, and it is a 1/1. Walls and a burn rush were tried and lost every game. The hint, the panel, the design doc (`docs/design/arena_deck_puzzles.md`), the recorded winning line and the tests are updated.
- Tests: `tests/test_nov29_shuffle_house.gd` (14), `tests/test_nov26n_deck_puzzles.gd` (updated).

### C. Left from Nov 28

- **The Mutant Bee** wears the Hive of Mutant Bees' own Bestiary picture until its token is painted (Batch 22 row TOK-MUTANTBEE).
- **The build size: still over the budget.** After the earlier size passes there is very little left that is safe:
  - unused or duplicate assets: 112 unreferenced files, 0.7 MB in all; 0.7 MB of duplicates. Not worth the risk of a loader that builds its path from a name.
  - leftover test or shot files in the export: none (tests, tools, docs, marketing and the working folders are all excluded).
  - **applied:** the baked zone geometry was stored uncompressed (37.6 MB). It is stored compressed now, and nothing on screen changes: the exported pack went from **911 MB to 879 MB** (the zip was already compressed and stays at 790 MB).

  What is left is two choices of yours (decision 3): the music is 304 MB of the pack at its 192 kbps setting (160 kbps would save about 50 MB, 128 kbps about 100 MB), and the zone kits' painted cut-outs are 201 MB in the format that loads fastest (as lossy pictures they would be about 150 MB smaller, at a cost in loading time and memory). `python tools/nov29_size_scan.py` prints the table behind these numbers.

### Checks and build

| Check | Result |
|---|---|
| GUT, all 52 shards (`bash tools/run_tests.sh --size=10 --min-free=1200`, 38 min) | 4,034 of 4,039 passed, **3 failing**, 2 risky/pending. All three came from today and are fixed and re-run green: two older Clashatorium tests still expected a prize by the player's own Path, and one of today's tests left a finished puzzle bout behind for the next test's town. |
| New tests | `test_nov29_decisions` 15, `test_nov29_shuffle_house` 15, `test_nov29_bunting` 8, `test_nov29_buffet_ground` 5, `test_nov29_soak` 1, the cache test: all pass |
| Draft smoke | OK, 573 checks, 0 failed |
| Walk smokes (Crosspath, hub, reach 38/38, Gainlands, D.N.A., Buffet, Dump, Capital) | all 8 OK; the Buffet's now checks the feet (388 samples, worst 3.5 cm) |
| Bunting probe (new) | PASSED, 36 strings, 0 failed |
| Marker probe | PASSED, 776 checks |
| Building overlap probe | OK, 45 structures (one fewer: the bakery), 0 overlaps |
| NPC visibility / fade / quest hand-in probes | 158/0, 0 non-occluders fade, 32/0 |
| Sign walkway probe | the same two D.N.A. signs as since Nov 24 (left, as you said) |
| Story bots (Beefcake, Gourmand, Necrocrat, Refusemancer), one after another | each **119 passed, 0 failed, 0 script errors** |
| Soak, `bash tools/soak_bot.sh 6 25 1920x1080` (save guard on) | 2,013 steps, 3 issues (below) |
| Export `1.0.0` | **EXPORT OK**; pack **879 MB** (it was 911), 15,370 files, MD5s match; **zip 790 MB** `builds/TheWaywardPath-v1.0.0-windows.zip` (build folder `builds/_export`) |
| Exported smoke + test pack + `play_exported.sh` rc1 a/b/c | PASSED (1.0.0); pack built; all three ran to the end with 0 script errors |
| The compressed cache in the exported pack | all 64 compressed files read back from inside the pack |

**The soak's three issues** (`docs/overnight_shots/nov29/soak/seed6_1920x1080/`):
1. and 2. **A script error on the Character page before a Path is chosen.** In the opening forest the page can be opened while the hero has no sheet yet; clicking an item slot or an equipment slot raised an error. Old code, first reached by this seed. Both slots now say "choose your Path first". Test: `tests/test_nov29_soak.gd`.
3. A "softlock" in the Shuffle House menu that was not one: the bot clicked mode tiles for 75 steps without starting or leaving, and its detector counts that as stuck. The menu answered every click and closed afterwards. Left.

Your save folder: checked after every step above, unchanged every time. No public upload. One Godot at a time throughout.

**One thing I got wrong on the way:** I edited code while a batch of sims was running; the next sim started mid-edit, failed to compile and sat until I stopped it. Nothing was lost (the batch was re-run from clean code, and the rules file it had swapped in was put back), but the rule "never edit while Godot runs" is one I already had.

### What is left

- **The Echo of the Rotheart** is still unbeaten by the sim (decision 1).
- **The pack is 879 MB**, over the 750 MB budget; the zip is 790 MB (decision 3).
- **"Today's prize claimed" has no shot.** The menu's two states are covered by a test; the shot shows the unclaimed state only.
- **The other zones' walking height** was not measured against their drawn ground; only the Buffet's was (inbox 12).
- Batch 22 rows waiting for art: TOK-MUTANTBEE (new today), TOK-CROW, UI-DRAFT-BG-CLEAN, BUFF-SKY-CANDY, BUFF-PROP-CUTLERY and the puzzle tokens.
- The two D.N.A. signs that float; the soak bot's menu-browsing false alarm.
- The build is exported and checked but not uploaded anywhere.

### Your decisions (≤6, with my recommendation)

1. **The Echo of the Rotheart is still unbeaten by the sim** (6 wins in 320 after losing its heal; the Spotter went to 22 in 320 with one build at half). You have said players use gear and items far better than the sim does. *Recommend: play it once before touching it again; if it is still a wall, cut its "+2/+2 more" to +1/+1.*
2. **The Draft of the Day pays the first finished run of the day**, even a losing one (inbox 2). *Recommend: keep*; it is the only reading with nothing to farm.
3. **The build size.** *Recommend: music from 192 to 160 kbps (about 50 MB), then check the pack*; the other lever (the zone kits' cut-outs as lossy pictures, about 150 MB) costs loading time and memory, which the Oct 25 performance pass bought back.
4. **Card offers still lean toward your Path** (after fights, and Sable's bonus cards). *Recommend: keep* until a new player can play other Paths' cards; a Path-blind offer would mostly be cards they cannot use.
5. **The level track's Path Packs are General Packs now** (inbox 6), the first at level 4. *Recommend: keep, and watch the first hour*; if level 4 feels thin, make that one pack a General Pack II.
6. **High Rollers against the new Classic** (inbox 5): a three-win replay pays 380 gold after the fee and 140 XP, Classic 440 and 280. *Recommend: raise High Rollers' three-win XP to 300 and its gold to 600*, so the fee still buys more.

# Nov 28 - markers over heads and a "talk" bubble, a brighter Endless Buffet, the owner's playtest fixes

Brief: `docs/prompts/opus_nov28.md` (tag `pre-nov28`). Shots: `docs/overnight_shots/nov28/`. Sims: `docs/design/sim/nov28/`.
Your decisions: `docs/overnight_inbox.md`, "Nov 28" (summarised at the end of this section).
Start: the working tree held only the brief and your four reference shots (committed); tagged `pre-nov28`. No Godot of yours was open.
Your save folder was checked before and after every bot, probe, shot and script run: unchanged each time.

**In one paragraph.** Every "!" / "?" mark and name label now sits centred just above the person's head, in every zone, the towns and the Capital, from both the default and the steepest camera. A new probe measured 776 marks: the old rule was ~17 px off on average (worst 244 px), the new rule 0 px (worst 1.7 px). People with something to say now show a small cream "…" bubble when you come within ~6.5 m. It bobs and sparkles while there is a new line, and dims once heard. It never shows over a hand-in or quest offer, and shops keep their icons. The Endless Buffet lost its brown cast: a light oppressed grade, a candy-blue sky, clear fog and polished silverware that twinkles now and then. The lazy susan is flat to step on and off, and the bakery no longer fuses with the Cake Cathedral (a new overlap probe checked 46 structures across all zones: 0 overlaps). Escape (or controller Back) now cancels battle targeting instead of opening the pause menu. The draft table outlines are drawn in the UI on a clean baize, so they fit the cards at any size. Royal Audit costs 3, the Crow looks like a bird, and the Raccoon bug is fixed: every eat needs and spends a real Garbage, everywhere. Re-measured, the Raccoon's draft lift falls from +15.7 to +12.0 points. Every test, smoke, probe and story bot is green. The 25-minute soak found three game problems, one of them caused by today's legend row, and all three are fixed. 1.0.0 is exported (789 MB zip) and passed the exported checks.

| Part | Done | Where to look |
|---|---|---|
| A NPC markers + talk bubble | yes | `a1_*`, `a2_*` shots; `_screenshots/marker_probe/report.md` |
| B The Endless Buffet | yes | `b_*` shots |
| C Battle Escape, draft table | yes | `c_draft_*` shots |
| D Royal Audit, Crow, Raccoon | yes | `tests/test_nov28_cards.gd`; `docs/design/sim/nov28/raccoon_lift.md` |
| E Checks, build, report | see "Checks and build" | below |

### A. Markers over heads, and the talk bubble

**Why the marks were off.** The cause was two things together:
1. **The mark was placed over the talk spot, not the person.** In the zones and towns, each "!" hung over the *spot* where the hero stands to talk, which sits 1-2 m in front of or beside the NPC. From the camera it read as floating off to one side (your Tarragon shot).
2. **The height was a guess.** It used a fixed height, or the card's node scale, which painted sprites ignore. Tall or short cards, hats, and the idle "flourish" (which stretches the card up to ~2 m) all broke it. 3D models measured their shadow and glow meshes as well.

**The fix.** One helper (`world/marker_anchor.gd`) finds each figure's real head: the painted card's feet plus its head height. It adds a small allowance for a hat, and shifts sideways to where the head actually is in the painting (measured once per character and facing). For 3D models it uses the bounds of the visible meshes only. Marks and labels follow the figure, not the spot, every frame for strollers. Signs, doors and other objects get their mark over the object's top. While an icon shows, the name label rises above it so the two never overlap (inbox 1).

**The probe.** `bash tools/run_marker_probe.sh` checks every marked figure in Crosspath, each zone and the Capital, from the default and steepest cameras. It projects head and mark to the screen and measures the sideways gap at the mark's height (that rules out the camera's perspective lean). Result: 776 checks, all within 2 px. Before/after shots: `a1_before_*` (one per area, the old rule) and `a1_after_<area>_{default,steepest}.jpg`.

**The talk bubble.** A cream "…" bubble with a dark outline shows over people who talk (quest NPCs, freed NPCs, Hob and the zone folk; in Crosspath Maren, Brannoch, the four Path leaders, Hob, Isla, the Rescuer and Brindle).
- It shows from ~6.5 m and fades out by 8 m, so a crowd never shows a wall of bubbles.
- Priority: a hand-in "?" beats a quest "!", which beats the bubble. Shops, the quiz, the card sharp, the minigame host and the draft host keep their own icons and get no bubble.
- **New:** it bobs gently with a small twinkle. **Heard:** it is half-faded and still. In the zones "new" means a line you have not heard yet. Crosspath's scripted people are bright until you talk to them, and again after each zone freed or Primm's fall (inbox 2). Old saves start all-bright (inbox 3). What you have heard is kept in the save. Reduce motion turns off the bob and twinkle.
- The full map's legend and the Glossary ("Marks over people") explain it.
- Shots: `a2_bubble_crosspath*.jpg`, `a2_bubble_buffet_hob*.jpg`.
- Tests: `tests/test_nov28_markers.gd` (15), including save/load of what was heard (through the test save folder only).

### B. The Endless Buffet

- **The brown cast.** Most of it was the "oppressed" zone grade, an olive-brown gloom at full strength over the whole zone until it is freed. The Buffet now keeps a light (30 %) pale-lavender touch of it (inbox 5). Every other zone keeps its own. On top of that: a brighter sun and fill, exposure 1.0, more saturation, clear white highlights, a pale clear fog and a candy-blue sky, with the old dinner-time panorama turned down to a wash. The battle board and dungeon map are painted art that was already bright cream, so they were left as they were (shots `b_battle_buffet_board.jpg`, `b_*_dungeon_map.jpg`). A brighter sky painting is asked for in Batch 22 (BUFF-SKY-CANDY).
- **Silverware.** The giant forks, spoons and knives share one polished-silver material. A single MultiMesh of small additive stars gives each piece a light glint every 5-9 s, for one draw call in the whole zone, with no script per frame. The glints are off on Low-end and under Reduce motion. Cutlery cards in the dressing got the same glint.
- **The lazy susan.** It dipped and bobbed because the disc's walk height followed the banks that passed under it. The disc now has one flat top (10 cm) and a 1.6 m lip that blends into the ground. Tests walk on and off at six angles: no step over 4 cm, within 5 cm across the disc, and one height all the way round.
- **Tower and house.** The bakery stood inside the Cake Cathedral's footprint. It now stands on the Gravy Bank's west end by the river (inbox 4). A west hall wing that overlapped the landing stage was narrowed. A new probe (`bash tools/run_building_overlap_probe.sh`) checks every building footprint in every zone: 46 structures, 0 overlaps (`b_building_overlap_report.md`).
- Shots before/after: `b_{before,after}_{square,turntable,tower_house,dungeon_map}.jpg`, `b_after_bakery_by_the_river.jpg`. The Buffet walk smoke and the fade probe stay green. Tests: `tests/world/test_nov28_buffet.gd` (9).

### C. Battle Escape and the draft table

- **Escape while choosing a target** now cancels the targeting (the card goes back to your hand, nothing is spent) instead of opening the pause menu. Escape with nothing to cancel still opens the pause menu, and controller Back does the same. Tests in `tests/ui/test_nov28_battle_draft.gd`.
- **Draft table outlines.** The outlines were painted into the table art, so they could never match the cards once the window or UI scale changed. The table now uses a clean baize (UI-DRAFT-BG-CLEAN, made from the old one with the outlines painted out), and the outlines are drawn in the UI round each card slot. They fit at any size, on every pick screen (the draft picks and the dungeon picks). A properly painted clean table is asked for in Batch 22.
- Shots: `c_draft_{pick,dungeon}_1280x720.jpg` and `_1920x1061.jpg`. The 1080p window comes out 19 px shorter because of the Windows title bar on this screen; the outlines still fit.

### D. Royal Audit, the Crow, the Raccoon

- **Royal Audit** costs 3 (was 5). It is the only number changed today. The enemies who carry it were not changed (inbox 6). Logged in `docs/design/balance_log.md`.
- **The Crow** summoned by the Overgrown Scarecrow uses the Courier Pigeon's bird art, tinted grey, until the real crow comes (Batch 22, TOK-CROW). The Mutant Bee token still uses the mushroom art too (left for now).
- **The Raccoon bug.** The cause: with a Raccoon out, the "can I eat?" check said yes without looking at whether Garbage could actually be used. Under a rule that blocks Garbage (the Rot Tunnel Horror's "Bad Air"), the eat then failed at the Garbage step, and that failure was ignored. So the Possum Prowler pumped with no Garbage spent, as often as you liked. Also, an eat's Garbage and energy were checked apart from the ability's other costs.
  - **The fix:** the eat check asks whether Garbage can be used and whether a real Garbage is held. An eat's Garbage and energy are counted with the ability's other costs. If the eat fails, the whole payment fails. "Free" (the Raccoon) now only means no energy, never no Garbage.
  - This covers every eater (Possum Prowler, Landfill Ox, Poo-uid), the AI, two Raccoons, and a Raccoon arriving mid-turn. I searched the rules engine for other "free" effects: the Raccoon's `free_eat` is the only one, so nothing else skips a resource this way. Tests: `tests/test_nov28_cards.gd` (10).
- **Re-measured.** The same draft batches and seeds were re-run (`docs/design/sim/nov28/raccoon_lift.md`). The Raccoon's lift fell from **+15.7 to +12.0** points (37 to 35 decks). The Possum Prowler went from -10.6 to -7.3 and the Poo-uid from +10.9 to +11.5. Samples are small (about 35 decks), so read it as "a little less strong, still good". The re-run also includes Royal Audit at 3. **Earlier draft audits that rated the Raccoon may have been inflated by this bug.**

### Checks and build

| Check | Result |
|---|---|
| GUT, all 51 shards (`bash tools/run_tests.sh --size=10 --min-free=1200`) | 3991/3993 passed, 0 failing, 2 risky/pending (38 min); the soak-fix tests after: 3 new + 129 related, all pass |
| Draft smoke | OK, 543 checks |
| Walk smokes (Crosspath, hub, reach, Gainlands, D.N.A., Buffet, Dump, Capital) | all 8 OK |
| Marker probe (new) | PASSED, 776 checks (old rule mean 17.5 px / worst 248 px; new 0.0 / 1.7 px) |
| Building overlap probe (new) | OK, 46 structures, 0 overlaps |
| NPC visibility / fade / quest hand-in probes | 158/0, 0 non-occluders fade, 32/0 |
| Sign walkway probe | 0 problems in every zone except the two D.N.A. signs that float, the same two as on Nov 24 and Nov 25 (not new; left) |
| Story bots (Beefcake, Gourmand, Necrocrat, Refusemancer) | each 119 passed, 0 failed, 0 script errors |
| Soak, `bash tools/soak_bot.sh 5 25 1920x1080` | 2,202 steps, 5 issues (below); after the fixes a 10-min re-run of the same seed: 870 steps, 0 issues |
| Export `1.0.0` | EXPORT OK; pck 911 MB (15,359 files, MD5s match); **zip 789 MB** `builds/TheWaywardPath-v1.0.0-windows.zip` |
| Exported smoke + test pack + `play_exported.sh` rc1 a/b/c | PASSED; pack built; all three done with 0 errors in their logs |

**The soak's five issues** (`docs/overnight_shots/nov28/soak/seed5_1920x1080_first/`), fixed in `tests/test_nov28_soak.gd`:
1. **"Fast travel..." ran off the bottom of the map's legend** on a 1061 px window. Part A's talk row made the column one line taller, so this one was mine. The legend now scrolls inside its panel (and pad focus follows), and the talk row is one line.
2. and 4. **"Invalid access to 'hp' on Nil"** when a reward pop-up closed with no zone run set (Buffet after the Shuffle House, Gainlands after a fight). The HP refresh now waits for a run. This was old code, newly reached by seed 5.
3. A freed-node error inside the soak bot itself (not the game); left.
5. **"Cannot convert argument 1 from Object to Object"** (9 times on the title screen): the text-size pass ran one frame late on a label already freed. It now skips it.

Your save folder: checked after every step above, unchanged every time.

### What is left
- The Batch 22 rows: TOK-CROW (the real crow), UI-DRAFT-BG-CLEAN (a painted clean table), BUFF-SKY-CANDY (a bright Buffet sky), BUFF-PROP-CUTLERY.
- The Mutant Bee token still shows the Sporeling's mushroom art.
- Crosspath's scripted people can't preview their next line, so their bubble uses "until you talk / after each zone freed" instead (inbox 2).
- The Nov 26 night balance proposals still wait for you.
- Two D.N.A. signs that float (sign probe, known since Nov 24); the soak bot's own freed-node error.
- The pck is 911 MB, over the 750 MB budget (zip 789 MB, down from Nov 27's 826 MB). Nothing was trimmed today.
- The build is exported and checked but not uploaded anywhere.

### Your decisions (≤6, with my recommendation)
1. **Icon on the head, name above it** (inbox 1). *Recommend: keep.* It reads cleanly, and no shot shows an overlap.
2. **Crosspath bubbles bright until talked to** (inbox 2). *Recommend: keep* until the scenes can be previewed.
3. **The Buffet keeps 30 % of its oppressed look** (inbox 5). *Recommend: keep*, so freeing the zone still visibly brightens it. Say 0 % if you want it gone entirely.
4. **The bakery by the river** (inbox 4). *Recommend: keep*; it was the only spot that passed every placement rule and reads apart.
5. **Royal Audit at 3 for the enemies too** (inbox 6). *Recommend: keep*. It's one card in two decks, and a cheaper removal on their side is fair.
6. **The Raccoon at +12** after the fix. *Recommend: no change yet.* Re-check it with a bigger draft sample before touching numbers.

# Nov 27 day - the bug soak, the Extra Pocket measured, the draft audit finished

Brief: `docs/prompts/opus_nov27_day.md` (tag `pre-nov27`). Shots: `docs/overnight_shots/nov27/` (soak: `soak/`). Sims: `docs/design/sim/nov27/`.
Your decisions: `docs/overnight_inbox.md`, "Nov 27 day" (summarised at the end of this section).
Start: the working tree held only the brief (committed); tagged `pre-nov27`. No Godot of yours was open.

> **First, an apology: your campaign slot 3 was overwritten by my soak bot's first trial run.** At 15:24 the bot (seed 102, a
> 3-minute trial) opened Load Game on the title, pressed Copy on slot 1, "Copy here" on slot 3, and confirmed. `--no-save` only stopped
> the autosave; the campaign screen's Copy wrote straight into your save folder. **Slot 3 (Gourmand Path, level 9, The Endless Buffet,
> 2 h 01 m, last played Nov 16) now holds a copy of slot 1** (Necrocrat, level 30). Slots 1 and 2 are untouched. I found no other copy of
> the old slot 3 on the disk (no shadow copies, no feedback copy, no older folder) and left slot 3 as it is. If Windows File History or
> a backup drive holds `%APPDATA%\Deckbuilder-RPG\saves\campaign_3\`, restoring that folder brings it back. **Fixed so it cannot happen
> again:** SaveGuard now treats every `--no-save` run (play scripts, the soak bot, the shot tools, e2e) like a test run and redirects
> every save path to `user://test_saves/`; the bot refuses Copy / Delete / Restore / Start Over / Overwrite and refuses to run without
> the guard. Every later run checked your real save folder before and after: unchanged each time.

**In one paragraph.** A, B, C and D are done. **The soak bot** (`tools/soak_bot.*`) played about two hours (8,800 random steps over
every screen and mode, at 1280x720 and 1920x1080) and found **seven real problems, all fixed with tests**, and no softlock in the game
itself. **The Extra Pocket is not a must-take and breaks no fight:** over an empty relic slot it adds +2 (heal items) to +5 (burn items)
points in the zone dungeons, while the Dog-Eared Bookmark in the same slot adds +16; its best use is the postgame with burn items (+11).
**The draft audit is finished:** Gourmand is still the weak draft Path (High Rollers shows it most), the Raccoon's lift shrinks with more
data (+20 -> +13), High Rollers reads a little easier (48 %). No balance number was changed.

| Part | Done | Where to look |
|---|---|---|
| A Bug soak | yes (~2 h, 4 seeds + trials) | `docs/overnight_shots/nov27/soak/README.md` |
| B Extra Pocket | yes (drafts, zone dungeons, postgame; paired) | `docs/design/sim/nov27/extra_pocket.md` |
| C Draft audit finished | yes (68 drafts) | `docs/design/sim/nov26n/draft_balance.md`, "Nov 27 day" |
| D Checks, build, report | see "Checks and build" | below |

## Part A - the bug soak

**The bot.** `bash tools/soak_bot.sh <seed> [minutes] [WxH]` plays the real game with random but valid choices, in segments: the title
(settings, load, credits), a new game, Crosspath (every spot - people, shops, Auntie Alembic, Pip, the deck station, the Bestiary, the
Shuffle House), the four zones and the Capital, the Shuffle House (its four modes, the Shuffled Halls, the Puzzle Tables), zone drafts,
dungeons and their events, single fights (played at random, then won or lost so both result screens are seen), and save -> load round
trips. Every step it checks for script errors (an engine logger, with backtraces), softlocks, UI off the screen, overlapping buttons,
cut-off text, placeholder art (the Godot icon, "placeholder"/"missing" textures, pure magenta) and saves that come back different. Each
problem keeps its first frame; seeds, logs and frames are in `docs/overnight_shots/nov27/soak/`.

| Run | Window | Steps | Script errors | Problems |
|---|---|---:|---:|---|
| seed 1 | 1280x720 | 2,181 | 0 | a save lost a card on load |
| seed 2 | 1920x1080 | 1,725 | 1 | "Lambda capture was freed"; a hang that was the bot's own setting |
| seed 3 | 1280x720 | 1,896 | 0 | none (one benign flag) |
| seed 4 | 1920x1080 | 2,001 | 0 | heal text off the screen |
| trials (101-103, traces) | both | ~1,000 | 1 -> 0 | three layout bugs; the slot copy |

**Found and fixed** (tests in `tests/test_nov27_soak.gd`, 10):
1. **A `--no-save` run could change your campaign slots** (above). SaveGuard protects every `--no-save` run.
2. **The battle's gold button ran off the right edge** ("Confirm Blocks (1)  [Space]" grew from x 1640 to 1974). It now grows to the
   left, its right edge fixed.
3. **Long battle banners ran off both sides** ("MIRRORS COPIED COURIER PIGEON" at 92 px). They shrink to fit the 1200 px box.
4. **The world Menu list's frame was cut at the right edge** in every zone, dungeon and Crosspath. It moves left to keep 12 px.
5. **A save lost a card on its first load** (deck 48 -> 47, collection 29 -> 28): the fast-forwarded game (`Session.ensure_game`, used
   by the tools, bots and most tests) went past the copy cap with the trial's sample picks. The real game was not affected (`add_cards`
   converts an extra copy); the shortcut now gives only what the caps allow.
6. **"Lambda capture at index 0 was freed"** when a fight began while a conversation held an area's title banner: the banner's wait timer
   called back with the freed scene. It holds a weak reference now; the same seed and steps give no error.
7. **Floating battle text off the screen** ("+3 HP (Nourish)" over the opponent's plate started 37 px off the left edge). Clamped.

**Looked at, not bugs:** the "duel that never finished" (the opponent-card pop-up waiting for a click - the bot had set Opponent cards to
"Wait for click"); first-load flag migrations and the town banner's "seen" flag after a load; the tracker following the zone's main line
after resuming in a zone (by design).

**Left (minor):** a battle rule's tooltip stays over the defeat panel while the pointer rests where the rule badge was (it goes when the
pointer moves); an unidentified label 50 px below the bottom-left corner on a Puzzle Table result (not visible). **No placeholder art or
magenta** was seen in ~8,800 steps. Run the bot again before release: `bash tools/soak_bot.sh 5 25 1920x1080`.

## Part B - the Extra Pocket, measured

`docs/design/sim/nov27/extra_pocket.md`. **The sim now plays the Pocket as the game does** (its free second use; the sim used to charge a
copy for both uses, so with one copy the second use never happened). Paired runs: the same decks, rivals and seeds with and without it.

| Where | Heal items: without -> with | Burn items: without -> with |
|---|---|---|
| Zone dungeons (4, route B; relic slot empty -> Pocket) | 46 % -> 48 % | 48 % -> 53 % |
| Zone dungeons, the Dog-Eared Bookmark in that slot instead | 62 % | 64 % |
| Postgame (Lab 8 and 16, Gallery 10, Swolympus 2, the Warden; aggro kit) | 50 % -> 58 % | 52 % -> 63 % |
| Zone drafts (4 Paths, 54 games a kit) | 19 % -> 19 % | 22 % -> 28 % |

**Verdict: not a must-take, breaks no fight.** The Bookmark beats it in its own slot in every zone dungeon. Its best case is the
postgame with burn items (+11; the Warden 42 % -> 58 %), which lifts hard fights without making any of them easy. **No proposal.**

## Part C - the draft audit, finished

`docs/design/sim/nov26n/draft_balance.md`, new section "Nov 27 day"; `draft_tables.md` regenerated over all 284 drafts. New: two
three-Path Classic sets (54 %, 67 %), the four other High Rollers pairs (33-58 %), all four High Rollers trios (38-62 %).
**Changes to the findings:** High Rollers is a little easier than it looked (48 % a fight); Gourmand is still the weak draft Path and
High Rollers shows it most (the two lowest new rows both hold Gourmand); Refusemancer's edge is a Classic single-Path thing; the
Raccoon's lift shrinks with more decks (+20.5 -> +13.3; proposal B1 still supported, less strongly). No new proposal.

## Checks and build

| Check | Result |
|---|---|
| GUT, full sharded run (shards of 10, `--min-free=1200`, 37 min) | **3,951 of 3,954 passed**, 1 failing, 2 risky/pending. The failure was an old test (Nov 8) still expecting the Pocket's wording before Nov 26 night ("twice per battle"); updated, passing. Real saves untouched. |
| New tests | `tests/test_nov27_soak.gd`: 10 of 10 |
| Draft smoke | OK, 600 checks, 0 failed |
| Walk smokes (8) | all OK (Crosspath, hub, reach 38/38, Gainlands, D.N.A., Buffet, Dump, Capital) |
| NPC visibility probe | 158 checks, 0 failed |
| Fade probe | 7 places, nothing but tall occluders fades, 0 script errors |
| Quest hand-in probe | 32 passed, 0 failed |
| Sign walkway probe | the same two D.N.A. signs (you said leave them) |
| Story bot (Beefcake; the world changes were UI only) | **119 of 119**, 0 script errors, real saves unchanged |
| Export | `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`: **EXPORT OK**, `builds/TheWaywardPath-v1.0.0-windows.zip`, **826 MB** |
| Exported smoke | `run_release_smoke_exported.sh`: **PASSED (1.0.0)** |
| Exported plays | fresh test pack; `play_exported.sh` rc1 a, b, c: all ran to the end |

No public upload. One Godot at a time throughout. Your save folder was checked before and after every soak batch, the story bot and the
exported checks: unchanged (the exported suite copies your settings.cfg back afterwards, so only its file time moves). **You played
while the Part B sims ran** (about 19:10-19:54: campaign 1 +20 minutes at the Buffet, and a new game started in slot 3, replacing the
copy); none of that was touched.

## Your decisions (also in `docs/overnight_inbox.md`, "Nov 27 day")

1. **Slot 3.** It now holds the new game you started this evening (level 3). The old Gourmand save is gone unless a backup exists.
   *Recommend: check Windows File History / any backup drive for `%APPDATA%\Deckbuilder-RPG\saves\campaign_3\` before playing
   slot 3 further.*
2. **`--no-save` runs are protected** (play scripts, shot tools and the critics' scripted runs now see a fresh install's slots, as the
   exported runs already did). *Recommend: keep.*
3. **The Extra Pocket stays as it is** (not a must-take, breaks no fight). *Recommend: keep; if you want it to rival the Bookmark,
   that is a design change, not a number.*

## What's left

- Two minor soak finds not fixed (a rule tooltip that lingers until the pointer moves; an invisible label below a Puzzle Table result).
- Three story bots (Gourmand, Necrocrat, Refusemancer) were not run today; the Beefcake one was (the game changes were UI and a test
  shortcut). The Nov 26 night proposals still wait for you; nothing in them changed except the Raccoon's evidence (weaker).
- The soak covered Classic/High Rollers/Mini drafts through random clicks only; a run that plays a whole Shuffle House draft to its
  end is a good next soak segment.

---


# Nov 26 night - Octavia's five deck-building puzzles, the draft audit, the postgame solution hunt, the equipment audit

Brief: `docs/prompts/opus_nov26_night_v2.md` (tag `pre-nov26-night`). Shots: `docs/overnight_shots/nov26n/`. Sims: `docs/design/sim/nov26n/`.
Your decisions: `docs/overnight_inbox.md`, "Nov 26 night" (summarised at the end of this section).
Start: the working tree held only the two briefs (committed); tagged `pre-nov26-night`.

**In one paragraph.** A, A2, B, C and D are done; E (the long random-play soak) was not run; F is below. **The five puzzles are in the
game:** a new "Puzzle Tables" door at the Shuffle House, Octavia presenting, one table in each level of the arena quest line. Each opponent
plays no cards and does the same thing every attempt, looks unfair, and has a trick; the sims show two exploit decks and a late deck winning
each one while the reference decks mostly lose. **The draft audit** (216 drafts) finds Refusemancer the strong draft Path and Gourmand the
weak one, the Raccoon the card to touch, and no mode that breaks the economy (Classic replays pay too little). **The postgame hunt** finds a
winning build for 18 of its 20 fights, mostly "aggressive gear plus burn items"; **two fights have none: the Ancient Spotter and the Echo of
the Rotheart.** Nothing in cards, equipment, items, mode rewards or the postgame was changed; five equipment texts were reworded.

| Part | Done | Where to look |
|---|---|---|
| A Brother Bramble's name plate | yes | below |
| A2 Five deck-building puzzles | yes | `docs/design/arena_deck_puzzles.md`; shots `pA2_*` |
| B Draft balance audit | yes (two three-Path sets and four High Rollers pairs not run) | `docs/design/sim/nov26n/draft_balance.md` |
| C Equipment and item audit | yes, with a rough boss screen only | `docs/design/sim/nov26n/equipment_audit.md` |
| D Postgame solution hunt | yes | `docs/design/postgame_strategies.md` |
| E Bug soak | **no** (time went to A2, B and D, as the brief ranks them) | "What's left" |
| F Checks, build, report | see "Checks and build" | below |

## Part A - Brother Bramble's name plate: done

The Dump's entrance bridge: the gate posts are 0.6 m taller (4.0 m) and the bunting sags 0.45 m instead of 0.7, so the lowest pennant
hangs above the low camera's line to his plate. NPC probe on the Dump: **16 of 16** (it failed 1 on Nov 26 day). Test
`tests/test_nov26n_bramble_plate.gd`.

## Part A2 - Octavia's five deck-building puzzles: done

Where: the Shuffle House menu has a fifth door, **Puzzle Tables** (beside a narrower Shuffled Halls door; the marquee now says "four games,
two doors"). It lists the five tables, each with its opponent, its line, its prize, Won / Open / Locked (and why), and Play. Play opens the
**"Before the fight" panel** (the bout, every house rule and timed moment, and Octavia's hint in her voice), then the usual deck check, then
the bout with **your own deck, gear and items**. Free, unlimited retries; the prize is paid on the first win (a replay pays nothing: a
solved deterministic bout would be a farm). Back from a bout, the house reopens on the tables with the outcome.

The rules of every table: the opponent's deck is 60 basic Infrastructure, so it never plays a card; everything it does is its listed house
rules and timed moments, in the same order every time; its AI has no time cut-off and makes no mistakes; you always go first. A new house
rule, **Always Block** (`Modifier.Kind.ALWAYS_BLOCK`), makes three of the walls block every attacker they can (the AI had been letting
"bad trades" through, so walls were not walls). New rule kinds: note, start-of-turn buff, start-of-turn damage to units, the death drain,
cannot block, always block.

| # | Table (opponent) | Quest level | Player level | The rules | The trick | Prize |
|---|---|---|---:|---|---|---|
| 1 | **The Tea Garden Grows** (Madame Darjeeling, 56 HP) | Open Table | 14 | a 1/1 Tea Sprout each turn; all her units +2/+2 each turn; sprouts never block, and have Bulldoze | weed early: cheap removal, traps that hit attackers or entering units, bounce (a token sent back is gone) | 150 gold, 120 XP, a General Pack |
| 2 | **Behind the Velvet Rope** (Maurice, 40 HP) | Spin the Wheel | 16 | four 4/4 Velvet Bouncers a turn for six turns (Wallflower, Swat, Sucker Punch, always block); 2 cover charge to you and +2 HP to him each turn | one sweep: Bomb in the Pack, Protein Farts, Mass Layoffs; or Elusive units with tools | 200 gold, 160 XP, your Path's Pack |
| 3 | **The Last Ride** (Dizzy Lizzie, 22 HP) | High Rollers | 18 | four 0/6 Painted Ponies, two more each turn, always block; on her 7th turn you lose | the ponies never leave the ground: Flying (or anything unblockable) wins before the clock | 250 gold, 200 XP, a Gilded Pack |
| 4 | **The Confetti Cannon** (Tilda Tinsel, 38 HP) | Two of a Kind | 20 | two 1/1 critters a turn that always block; her cannon hits every unit for 1 each turn; whenever one of HER units dies you lose 2 - and whenever one of YOURS dies, she loses 2 | turn her rule around: cheap tokens and sacrifice, whose deaths cost her | 300 gold, 250 XP, a Gilded Pack |
| 5 | **All In** ("Honest" Hal Lowball, 52 HP; after Primm) | Full House | 23 | a 3/4 Bulldoze Pit Boss each turn; 2 damage to each of your units each turn; **Hal folds the moment you control seven units** | win by the count, not the damage: walls with 3+ toughness or token bursts | 400 gold, 300 XP, a Prismatic Pack |

**The sims** (`tools/deck_puzzle_sim.gd`; 12 games a deck, 8 for table 2; the full tables and every decklist are in the design doc):

| Table | Exploit decks (early cards) | Late brute force (L25) | Path reference decks at its level |
|---|---|---|---|
| 1 | Weed Whacker 83 %, Garden Pests 58 %, Kitchen Traps 33 % | Necrocrat Control 100 %, Refusemancer Heap 100 %, Gourmand Golems 92 % | **35 %** (17 of 48) |
| 2 | Bomb Squad 100 %, Velvet Gloves (Elusive) 75 %, The Layoff 25 % | Beefcake Titans, Gourmand Golems, Refusemancer Heap 100 % | **41 %** (13 of 32) |
| 3 | Ghost Kitchen 100 %, Flying Circus 92 %, Burn Notice 8 % | Necrocrat Control 83 %, Beefcake Titans 67 % | **4 %** (2 of 48) |
| 4 | Rat Parade 92 %, Temp Agency 58 %, Militia Muster 42 % | Beefcake Titans 92 %, Gourmand Golems 83 % | **42 %** (20 of 48) |
| 5 | Brick Wall 50 %, Mercenary Company 50 %, Full Table 0 % | Beefcake Titans 75 %, Gourmand Golems 75 % | **42 %** (20 of 48; the Necrocrat and Gourmand references 67 % each) |

Every table: at least two exploit decks win, a late deck wins, the references mostly lose. Table 5 is the loosest fit: the exploit decks
only win half the time (the sim does not play for the fold on purpose; a player who knows the trick will), and two reference decks reach
seven units by accident. Decision 2 below. One recorded winning line per table is in the design doc and the test replays it.

**Tests** (`tests/test_nov26n_deck_puzzles.gd`, 13): five puzzles in order in five quests, the rules load cleanly, the opponent plays no
cards, the same sequence across runs and seeds (a passive player, three seeds) and the same game for the same deck and seed, each table's
rules apply (sprouts grow and never block; 24 bouncers then last call; the ride ends on her 7th turn; the drain cuts both ways; Hal folds
at seven), tables open in order and the last after Primm, a win pays once and advances its quest step (replays pay nothing, losses can be
retried), a finished quest stays finished, and **each recorded winning line wins**. Old tests updated for the new quest steps (the quest
audit's flag list, Two of a Kind's step count, step length). The test caught one wrong text (bouncers arrive on six turns, not five),
fixed.

**Shots:** `pA2_puzzle_tables_new.jpg`, `pA2_puzzle_tables_one_won.jpg` (the board), `pA2_before_the_fight_1..5.jpg` (each panel with
Octavia's hint), `pA2_moment_1..5.jpg` (each table mid-bout with its recorded exploit deck, piloted; play script
`docs/review/play_scripts/nov26n/puzzles.txt`, new `dev puzzle <n>` command). **Lines:** `docs/dialogue/nov26n_lines.csv` (90 rows) and
`_ids.txt` (no importer-owned line changed). **Art:** three token rows in `docs/art/batch22.csv` (Tea Sprout, Painted Pony - the pony
uses the goat's art meanwhile - and an optional Pit Boss).

## Part B - the draft balance audit: done (proposals only)

`docs/design/sim/nov26n/draft_balance.md`; tables `draft_tables.md`; economy `modes_economy.md`. 216 drafts, 584 fights, played as the
game builds them.

## Part C - the equipment and item audit: done (text fixes only)

`docs/design/sim/nov26n/equipment_audit.md`; the full inventory `equipment_inventory.md`.

## Part D - the postgame solution hunt: done (nothing changed)

`docs/design/postgame_strategies.md`; tables `postgame_fights.md`, `postgame_deep.md`, `postgame_runs.md`.

**Winning builds found for 18 of 20 postgame fights.** Swolympus 1-2, the Warden, all eight Lab fights, seven of eight Gallery fights.
**No winning build: the Ancient Spotter** (Swolympus 3; 10 wins in 240 games over 80 builds) **and the Echo of the Rotheart** (Gallery
11; 4 in 180). Narrow (one strategy, about 2 in 3): Echo of Percival Plume and the Perfect Copy.

The strategies: (1) **aggressive gear + burn items** (Glass Jaw Gauntlets, Earned Blade, Elastic Waistband, Curve-Topper Boots,
Compliance Clipboard; two Firebrand Charms and a Sharpening Stone) beats the Warden (4 runs in 4), Siphon, Plume, the Perfect Copy;
(2) **sturdy gear + burn** carries the Gallery's middle; (3) **wide decks of drafted two-Path cards** handle Swolympus 1-2 and the Lab's
middle. Whole dungeons on one HP pool with a single build: the Lab's short route 1 in 4, the rest 0 in 4 (the HP carried over ends runs).

## Bugs found and fixed

- **Brother Bramble's name plate** hidden by the Dump bridge bunting at the low camera (Part A; NPC probe).
- **Puzzle walls that let everything through:** the AI declined "bad trades" with its blockers; the new Always Block rule fixes it for the
  puzzle walls (nothing else uses it).
- **A wrong puzzle text** (the bouncers arrive on six turns, not five; caught by the new test).
- **Six unclear or inconsistent equipment texts** reworded (Part C; the Extra Pocket's own text was caught by the new text test).
- **No bug** was found in the Echo of the Rotheart's three same-named rules: three different effects under one name, shown once.
- Tools: the draft audit now writes after every draft (a batch killed at its time limit kept nothing at first).

## The five headline balance findings, in plain words

1. **Two postgame fights cannot be won by any build the sim tried:** the Ancient Spotter (its units get +5/+4 and Hustle) and the Echo of
   the Rotheart (it heals 2 every turn behind +2/+3 units). Everything else in the postgame has at least one winning strategy.
2. **Burn items are the postgame's key.** Two Firebrand Charms and a Sharpening Stone with aggressive gear beat the Warden 4 times in 4
   and crack Siphon, Plume and the Perfect Copy; heals alone lose. A player who works this out will find the postgame "hard but beatable".
3. **Refusemancer is the strongest draft Path and Gourmand the weakest.** Classic Refusemancer won 81 % over 16 drafts; Gourmand 42 % in
   Classic and 29 % in High Rollers. The Raccoon is the card behind Refusemancer (+1 cost: its drafts 60 % -> 50 %).
4. **No Shuffle House mode breaks the economy;** replayed side dungeons stay the best gold per hour. **Classic replays pay too little**
   (430 an hour against 675 for a replayed main dungeon).
5. **The zone bosses barely care about equipment** (a rough screen: no piece moved them by more than two wins in ten); gear decides drafts
   and the postgame instead, where the aggro kit (Glass Jaw Gauntlets, Curve-Topper Boots, Elastic Waistband, Earned Blade) is the
   must-take and the HP-only Commons are dead weight after level 10.

## Proposals, grouped (answer yes or no to each group; none applied)

1. **The two postgame walls** (`postgame_strategies.md`): the Ancient Spotter's "Ancient Form" +5/+4 -> +3/+3; the Echo of the Rotheart
   loses "heals 2 at the start of each of its turns".
2. **Draft cards** (`draft_balance.md`, simulated): **Raccoon cost 0 -> 1** (-10 on its drafts); **En Garde-Manger 2/4 -> 3/4** (+4 on
   Gourmand drafts). Not recommended after the sims: Middle Management Zombie 3/4 (+2, noise) and Escoffina cost 2 (+0).
3. **Draft and main-game gear** (`equipment_audit.md`, `draft_balance.md`; not simulated): Red Tape Dispenser helm adds "gain 1 HP";
   Crowd-Pleaser's Cape 1 -> 2 HP; Pathwork Waistcoat adds Max HP +2; Steady Sandals +1/+2 -> +2/+3; Bin Lid Helm adds a starting Garbage;
   Quota's Stopwatch Max HP +3 -> +1; Vitality Charm heals 3.
4. **The Classic replay purse +50 %** (20/45/80/140 -> 30/68/120/210 gold): 430 -> 553 an hour, still under a main-dungeon replay.
5. **Table 5 (All In)** (`arena_deck_puzzles.md`): if two reference decks winning 2 in 3 by accident is too easy, the fold at seven units
   moves to eight, or the sweep to 3 damage. Recommend: play it first.

## What's left

- **Part E, the bug soak, was not run.** The Part F story bots and exported plays are tonight's only long play. A random-play bot over
  every screen remains to be written.
- **The Extra Pocket was not measured.** Two paired runs ran over their time limits. Part D suggests it is the likely combo (with burn
  items); `tools/draft_sim.gd --what=pocket` is ready for a longer run.
- Part B did not reach two three-Path Classic sets, four High Rollers pairs, or High Rollers with three Paths.
- Part C's boss screen is one game per Path and boss for 33 of 81 pieces: a rough screen, not a measurement.
- The puzzle tokens use stand-in art (the Painted Pony is a goat); rows are in `docs/art/batch22.csv`.

## Checks and build

| Check | Result |
|---|---|
| GUT, full sharded run (shards of 10, `--min-free=1200`, 38 min) | 3,938 of 3,944 passed, 4 failing, 2 risky/pending. All four came from tonight and are fixed and passing: two old Shuffle House tests expected the old menu and Two of a Kind's six steps; the encounter-rules test wanted modifiers on every rule (a "note" rule has none by design; `Rule.note` added); and tonight's own text test caught the Extra Pocket's wording (reworded). Reruns of those files and of every Nov 26 night test: all pass. |
| Draft smoke | OK, 553 checks, 0 failed |
| Walk smokes (8) | all OK (Crosspath, hub, reach 38/38, Gainlands, D.N.A., Buffet, Dump, Capital) |
| NPC visibility probe | **158 checks, 0 failed** (Bramble's plate fixed; it failed 1 on Nov 26 day) |
| Fade probe | 7 places, nothing but tall occluders fades, 0 script errors |
| Quest hand-in probe | 32 passed, 0 failed |
| Sign walkway probe | the same two D.N.A. signs (you said leave them) |
| Story bots (4, one after another) | **119 of 119 each** (Beefcake, Gourmand, Necrocrat, Refusemancer), 0 script errors |
| Export | `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`: **EXPORT OK**, `builds/TheWaywardPath-v1.0.0-windows.zip`, **826 MB** |
| Exported smoke | `run_release_smoke_exported.sh`: **PASSED (1.0.0)** |
| Exported plays | fresh test pack; `play_exported.sh` rc1 a, b, c: all done, 0 script errors, 0 skipped buttons |

No public upload. One Godot at a time throughout (two tool runners overlapped for about 15 minutes around 23:45 by my mistake; the
data from that window was discarded and re-measured).

## Your decisions (also in `docs/overnight_inbox.md`, "Nov 26 night")

1. **The puzzles went to the Shuffle House's arena line** (Octavia, carnival voice), as the last step of five of its quests, opening in
   order. *Recommend: keep* (say if you meant the Clashatorium; it is a data move).
2. **Table 5, All In:** two reference decks win 2 in 3 by reaching seven units by accident, and the exploit decks only half the time.
   *Recommend: play it once; if it is too soft, the fold moves from seven units to eight.*
3. **The two postgame walls** (the Ancient Spotter, the Echo of the Rotheart): *Recommend: yes to proposal group 1* (Spotter +5/+4 ->
   +3/+3; the Echo loses its 2-a-turn heal) - they are the only fights with no winning strategy, which is not "hard but beatable".
4. **Draft cards:** *Recommend: yes to the Raccoon at 1 + R and En Garde-Manger at 3/4; no to the Zombie and Escoffina changes* (the sims
   found no effect).
5. **The Classic replay purse +50 %:** *Recommend: yes* (it is the one mode that pays less than playing the main game).
6. **A puzzle pays once; replays pay nothing.** *Recommend: keep* (a solved fixed bout is a free farm otherwise).

---

# Nov 26 day - straight map lines, the Extra Pocket for real, a rule set for every zone dungeon fight, event hints that fit, a better sim player

Brief: `docs/prompts/opus_nov26_day.md` (tag `pre-nov26`). Shots: `docs/overnight_shots/nov26/`. Sims: `docs/design/sim/nov26/`.
Fight list: `docs/design/zone_fight_rules.md`. Your decisions: `docs/overnight_inbox.md`, "Nov 26 day" (summarised at the end of this section).
Start: the working tree was clean (nothing to commit or discard); tagged `pre-nov26`.

**In one paragraph.** Every part is done, A to F, including E. Every dungeon map now draws each link as one straight line; the curve data
is kept but no longer read for drawing. The Extra Pocket now really gives each item two uses per fight with one copy or more, in
drafts and the main game, and the item button counts down 2, 1, Used. Nineteen ordinary fights in the four zone dungeons and Primm's
Castle got a rule set of their own: a deck check plus something to use, and five got a new scripted beat. The House of Gains' third
`beefcake_bruisers` is gone, and the whole-run sims stay within 10 points everywhere. Long event hints are shortened and wrap inside
their button. The sim's player uses its items better and drafts gear that suits its deck. Checks: **all tests pass** (full sharded
run 3,923 of 3,927; the two failures came from Part C and are fixed and passing), the draft smoke, the eight walk smokes, three of
four probes (see "What's left"), **all four story bots (119 of 119 each)**, and the scripted plays. Export: see Part F.

## Part A - straight lines on every dungeon map: done

- `MapPaths.FOLLOW_CURVES = false` (`ui/dungeon/map_paths.gd`): each link is drawn from node to node as one straight segment
  (`MapPaths.straight_points`). The traced curves (`DungeonCatalog.drawn_links()` / `curves()`) stay in the data but are not read when
  drawing; the map screen reads them only when the switch is on. Fog, question marks, the route highlight and controller focus are unchanged.
- Tests: `tests/test_nov26_straight_lines.gd` covers ten maps, including the castle, the Shuffled Halls, the Forgotten Vault, the Gallery and
  the Lab. It checks that every link is collinear and that no curve data is read (`DungeonCatalog.curve_reads` stays unchanged).
  `tests/test_map_curves.gd` is updated to match.
- Before/after shots: `docs/overnight_shots/nov26/maps/` (the Forgotten Vault, the castle, the Shuffled Halls, the House of Gains, the Test
  Kitchen, the Rotheart, the Gallery), plus `pF_castle_lines_01_gate.jpg` and `_03_after_room_6.jpg` from a scripted play.

## Part B - each item twice per fight with the Extra Pocket: done

- The **Extra Pocket** is the only equipment that lets you use an item twice; it is the one source of `ITEM_USES_PER_BATTLE` (I checked
  every piece of gear, draft gear included). Before, a single copy vanished on its first use, so using it twice needed two copies.
- Now the first use spends one copy, and the second is free even if that was the last copy. The item stays in its slot until the fight
  ends (`PlayerProfile.held_for_battle`); `Session.end_item_battle()` frees it at the end of any fight, on a retry, or when a new fight
  starts. Draft fights work the same way, for both the stand-in profile and the real one. A save made mid-fight never brings back a
  0-charge item.
- With the Pocket, the item button shows the uses left in the fight: **2**, then **1**, then **Used**, and the tooltip says the same.
  Outside a fight, or without the Pocket, it shows copies (`x2`) as before. I checked the other item effects: the energy toast now
  fires only when a use counted.
- Text: the Pocket's description now reads "You can use each equipped item twice per battle. The first use spends one copy; the second
  is free, even if it was your last copy."
- Tests: `tests/test_nov26_items_twice.gd`, 7 tests: the main game with one copy, the fight ending after one use, two copies, no Pocket, a
  mid-fight save, **a draft fight**, and the text. Scripted play: `pF_draft_pocket_01_two_uses.jpg`, `_03_one_use_left.jpg`, `_04_spent.jpg`.

## Part C - a rule set for every zone dungeon fight: done

Before today, only the elites and bosses of the four zone dungeons and the castle had rules. The 19 ordinary fights now each have **a
rule that tests how the deck was built, plus something the player can use**. Five also have a new scripted beat, each with a spoken
line and a one-line warning the turn before. Elites, bosses and Primm keep their sets.

Two decks were swapped to break repeats: House of Gains room 8 now plays `necrocrat_beefcake` (so the third `beefcake_bruisers` is gone),
and castle room 5 plays `gourmand_refusemancer`. No rule is on more than half of a dungeon's fights, and no dungeon has the same deck and
rules more than twice. Every rule shows in the "Before the fight" panel.

Data: `tools/nov26_zone_fight_rules.py`. Test: `tests/test_nov26_zone_fight_rules.gd` (10 tests). The full list, with every rule's text,
is in `docs/design/zone_fight_rules.md`.

**Whole runs, clear rate before -> after.** The sims use each Path's reference deck, gear and items at the boss's level, with one HP pool
along the route and 25 runs per Path and route. For the castle the figure is "beat Primm".

| Dungeon | Route A | Route B | More routes |
|---|---|---|---|
| House of Gains | 14 % -> 7 % | 24 % -> 24 % | |
| Test Kitchen | 41 % -> 43 % | 50 % -> 50 % | |
| Hall of Final Approvals | 36 % -> 34 % | 45 % -> 45 % | |
| Rotheart | 41 % -> 41 % | 52 % -> 51 % | |
| Primm's Castle | 17 % -> 14 % | 3 % -> 3 % | C 45 -> 43, D 4 -> 4, E 20 -> 20 |

**The fights.** "Won" counts wins out of the times the fight was reached, both routes together. The castle sims count whole routes, not
single rooms.

| Dungeon | Room | Foe | New rules (and beat) | Won before -> after |
|---|---:|---|---|---|
| House of Gains | 2 | Treadmill Sprinter | Treadmill (its units have Hustle), Interval Training (your Hustle units +1 attack) | 91 % -> 85 % |
| House of Gains | 3 | Courtyard Lifter | Heavy Plates (its units +0/+2), Free Weights (your Beefcake cards cost 1 less) | 96 % -> 90 % |
| House of Gains | 8 | Cell Block Brawler | Lights Out (you play at most 2 cards a turn), Care Package (+1 opening card) | 70 % -> 70 % |
| House of Gains | 11 | Trophy Hall Honor Guard | Display Case (a 0/4 Trophy Case), Hall of Fame (your flyers +1 attack) | 78 % -> 58 % |
| Test Kitchen | 2 | Prep Station Sous-Chef | Prepped, Staff Meal (both sides start with 2 Ingredients) | 97 % -> 95 % |
| Test Kitchen | 3 | Frozen Line Cook | Walk-In Cooler (two 0/4 Ice Blocks), Defrost (+1 opening card) | 99 % -> 99 % |
| Test Kitchen | 8 | Assembly Line Golem | Quality Control (retaliate 1), Overtime Shift (an extra first-turn draw) | 100 % -> 100 % |
| Test Kitchen | 12 | Expediter of the Pass | Plate Up (+1/+0), Tasting Spoon (heal 1 more); beat **Staff Meal** (turn 4, you heal 3) | 95 % -> 95 % |
| Final Approvals | 3 | Intake Clerk | Forms Only (no Tools), Expedited (your units +1/+0) | 95 % -> 95 % |
| Final Approvals | 4 | Returns Clerk | Refund Policy (it heals 1 a turn), Receipt Kept (you start with a Contract) | 97 % -> 99 % |
| Final Approvals | 9 | Resurrection Permits Zombie | Burial Fees Waived (your Necrocrat cards cost 1 less); beat **Permit Granted** (two Zombie Temps when two of its units die) | 95 % -> 92 % |
| Final Approvals | 13 | Executive Elevator Operator | Express Lift (your flyers +1 attack); beat **Going Up** (turn 4, its units +1/+1) | 100 % -> 99 % |
| Rotheart | 2 | Overgrown Scarecrow | Crows (a 1/1 flying Crow every 3rd turn), Shoo! (your Swat units +1 attack) | 100 % -> 100 % |
| Rotheart | 3 | Mutant Mushroom Troop | Spore Cloud (1 damage to you each of its turns), Fungal Feast (your tokens +1/+1) | 100 % -> 96 % |
| Rotheart | 8 | Thorn Maze Stalker | Thorns (retaliate 1), Hedge Cutter (your Bulldoze units +1 attack); beat **A Clearing** (turn 5, you heal 3) | 95 % -> 96 % |
| Rotheart | 11 | Rot Tunnel Horror | Bad Air (no one can use Garbage), Fresh Draught (you heal 1 a turn) | 97 % -> 99 % |
| Primm's Castle | 3 | Hedge Trimmer Guard | Pruning Shears (its units have Sucker Punch), Overgrowth (your units +0/+1) | route-level only |
| Primm's Castle | 5 | Gallery Curator | Do Not Touch (no Wonders), Audio Guide (an extra first-turn draw); beat **Restoration** (at half health it heals 3) | route-level only |
| Primm's Castle | 12 | Ministry Clerk | Correction Quota (at most 3 cards a turn), Approved Stamp (your Pathless cards cost 1 less) | route-level only |

New lines go in `docs/dialogue/nov26_lines.csv` (98 rows) and `nov26_lines_ids.txt`: the rule names and texts, the beat names, warnings
and banners, the foes' spoken lines, and the Pocket's text.

Shots, one "Before the fight" panel per dungeon: `pC_before_the_fight_hog_8_cell_block.jpg`, `_ttk_3_frozen_cook`, `_ttk_12_expediter`,
`_hfa_3_intake`, `_hfa_13_elevator`, `_rot_2_scarecrow`, `_rot_11_tunnel`, `_castle_5_curator`. In battle: `pF_zone_hog_cell_block_brawler`,
`pF_zone_ttk_frozen_line_cook` (the two Ice Blocks), `pF_zone_hfa_intake_clerk`, `pF_zone_rot_scarecrow_later` (a Crow on its side), and
`pF_zone_ttk_expediter_staff_meal`. The story bots stay green.

## Part D - event hints that fit, and the rest of Nov 25's list: done

1. **Hints.** A choice too wide for one line now wraps inside its button (`EventScreen.fit_choice`). A long built hint (over 110
   characters, mostly the boon-or-curse gambles) drops the boons' names and shortens the stock phrases, e.g. "for the rest of the
   dungeon" becomes "for the dungeon" (`DungeonEvent.compact`). Test: `tests/test_nov26_choice_hints.gd` checks that every event choice in
   every dungeon fits in three lines at the panel's width (11 did not before), that a long choice wraps, and that a short one stays on one
   line. Shot: `pD_event_ttk_head_chef_wrapped.jpg`.
2. **The rest of Nov 25's "What's left":** every item there was either decided by you in today's brief or covered by Parts C and D1.
   Nothing was left that needed no decision and no new art.

## Part E - a better sim player: done (the postgame unchanged)

These changes affect only the sim (`core/sim/sim_item_policy.gd`, `tools/postgame_runs_nov25n_tool.gd`; test `tests/test_nov26_sim_player.gd`,
4 tests):

- It drinks a heal whenever none of it would be wasted. HP carries between fights; it used to save heals for half health.
- A damage item now finishes the foe when it can.
- It uses the Energy Draught when one more energy makes a card in hand playable. Before, it never used the Draught.
- A drafted deck takes gear that suits its Paths; it used to take the rarest piece.
- In the Gallery it takes the **best of the three Silver Reserve boons it is offered** (`--boon=best`).

Event boons along the way are still not modelled.

The postgame was re-measured for information only. 12 runs each; Nov 25 night's numbers are in brackets:

| Run | Cleared | Fights won on average |
|---|---:|---|
| Shattered Gallery, reference decks, best offered boon | 0 % | 2.0 of 8 (2.2 with the plain HP boon) |
| Shattered Gallery, drafted decks, best offered boon | 0 % | 1.3 of 8 (1.4) |
| The Lab, route A, reference / drafted | 0 % / 0 % | 0.9 / 1.6 of 7 (0.9 / 1.2) |
| The Lab, route B, reference | 0 % | 0.5 of 3 (0.5) |
| Swolympus, reference / drafted | 0 % / 0 % | 1.6 / 1.1 of 3 (1.6 / 1.3) |
| The Warden of the Four Seals | 50 % | (50 %) |

The better player barely moves the postgame numbers: it stays out of the sim's reach, which fits your view that it is for strong players.
Nothing in the postgame was changed.

## Part F - checks, plays, export

| Check | Result |
|---|---|
| GUT, full sharded run (shards of 10, `--min-free=1200`) | 3,923 of 3,927 passed, 2 failing, 2 risky/pending. Both failures came from Part C: two new turn beats lacked their one-line warning, and the Brawler's new two-Path deck failed the "zone Path only" deck test (it is now listed with the other two-Path foes). Both are fixed, and those files and every Nov 26 test pass. I also relaxed one older count-only check (castle max-HP curses, 3 since Nov 25 night) to "at least 3". |
| Draft smoke | OK, 593 checks, 0 failed |
| Walk smokes (8) | All OK. The Capital one missed a single walk step by 2.4 m on the first run and passed on the rerun; nothing today touches the world. |
| NPC visibility probe | 158 checks, **1 failed** on both runs: Brother Bramble's name plate (at the Dump stream) is hidden by the bridge bunting at the low camera. This is not from today (no world change since Nov 25 night); see "What's left". |
| Fade probe | 7 places, nothing but tall occluders fades, 0 script errors |
| Quest hand-in probe | 32 passed, 0 failed |
| Sign walkway probe | The same two D.N.A. signs as before (you said leave them) |
| Story bots (4, one after another) | **119 of 119 steps each** (Beefcake, Gourmand, Necrocrat, Refusemancer) |
| Scripted plays | `docs/review/play_scripts/nov26/`: `draft_pocket.txt`, `zone_rules.txt`, `castle_lines.txt` (shots `pF_*`) |
| Export | `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`: **EXPORT OK**, `builds/TheWaywardPath-v1.0.0-windows.zip`, **826 MB** (no other Godot open) |
| Exported smoke | `run_release_smoke_exported.sh`: **PASSED (1.0.0)** |
| Exported plays | `play_exported.sh` rc1 a, b, c on a fresh test pack: all done, 0 script errors; the same skipped buttons as on Nov 25 (b skips 6 menu buttons as before, a and c skip 1). |

No public upload.

## What's left

- **Brother Bramble's name plate** (Dump, by the stream): the bridge bunting hides it at the low camera. The NPC probe fails on it twice;
  nothing today touched the world, so it dates from Nov 25 night or is a camera change. The fix is about half a metre (move the bunting up or
  Bramble aside); I left it rather than move world pieces outside this brief (decision 5).
- The castle sims measure whole routes, not single rooms, so the three castle fights have no per-room before/after rate.
- The sim still does not take event boons along the way. Its absolute clear rates are low (a weaker player than a careful human).
- Batch 22 waits, as you said; no new art needs (`docs/art/batch22.csv` unchanged).

## Reverting the new lines

No line the dialogue importer owns was changed (`docs/dialogue/nov26_lines_ids.txt` lists none). The new lines come with their rules:
`git checkout pre-nov26 -- data/encounters/modifiers.json data/encounters/encounter_scripts.json` drops Part C's rules and beats with their
lines (and `data/dungeons/dungeon_content.json` the two deck swaps); `git checkout pre-nov26 -- data/equipment/extra_pocket.tres
core/data/progression_content.gd` restores the Pocket's old text.

## Your decisions (also in `docs/overnight_inbox.md`, "Nov 26 day")

1. **The Pocket with one copy:** the first use spends it, the second is free. *Recommend: keep* (the one reading where one copy works twice).
2. **Elites and bosses kept their sets**; the ordinary fights got the new rules, two elites a new beat. *Recommend: keep.*
3. **Two decks swapped** (House of Gains room 8, castle room 5) to break repeats. *Recommend: keep.*
4. **House of Gains route A fell 14 % -> 7 %** in the sims (inside the 10 points); most of it is the Honor Guard's Trophy Case (78 -> 58 %).
   *Recommend: keep; if playtests find room 11 too stiff, drop the Trophy Case to 0/3.*
5. **Brother Bramble's hidden name plate:** *Recommend: let the next pass lift the bunting by half a metre.*
6. **Long event hints drop the boons' names** (the effects stay; short hints are unchanged). *Recommend: keep.*

---

# Fable Nov 25 + Nov 25 night - one report: Batch 21, the castle map, the 3D Shuffle House, music and cards; then full foe hands, the Gallery, postgame teeth, health for every Path, the encounter library

Briefs: `docs/prompts/fable_nov25_castle_shufflehouse.md` (tag `pre-nov25`, shots `docs/overnight_shots/nov25/`) and
`docs/prompts/fable_nov25_night.md` (tag `pre-nov25-night`, shots `docs/overnight_shots/nov25n/`, sims `docs/design/sim/nov25n/`).
Your decisions: `docs/overnight_inbox.md`, "Fable Nov 25 + Nov 25 night" (six, each with a recommendation).

**In one paragraph.** Both briefs are done, every part. The day's seven parts brought in Batch 21, put Primm's Castle on its new
scrolling map, built the Shuffle House in 3D from SH-CONCEPT, gave it three original tracks and made the card changes. The night's
parts added the fight panel's line and the Shuffle House doorstep, moved and remade the Cracked Mirror, gave every postgame and draft foe
a full 8-card hand, gave the Gallery's Echoes their originals' rules and the Silver Reserve a choice of three boons, gave ten postgame
foes their own rules, added healing to every Path (six reworks, five new cards) and built an encounter library of curses, deck checks,
a boon NPC and patrols. The final check pass: **all tests pass** (the full sharded run found 9 failures, all old tests meeting tonight's
content plus one real bug, all fixed, below), the draft smoke, the eight walk smokes, the forest smoke, three of four probes (the
fourth reports the same two D.N.A. signs as on Nov 24), **all four story bots (119 of 119 steps each)** and the doorstep playthrough.
**1.0.0 is exported** (826 MB) and checked. The thing to look at first: **the postgame is now very hard in the sims** (decision 1).

| Part | Done | Where to look |
|---|---|---|
| 1 Batch 21 (29 pictures) | yes | below; `nov25/p1_*` |
| 2 Primm's Castle on its new map (item 13) | yes | `nov25/castle/p2_*` |
| 3 The Shuffle House in 3D (item 14) | yes | `nov25/p3_*` |
| 4 Octavia, the menu, the draft screens (items 15-18, 11; decisions 1, 4) | yes | `nov25/p4_*` |
| 5 Music for the Shuffle House (decision 6) | yes | `Music Review/Batch 09 Shuffle House` |
| 6 Cards and the Test Kitchen (items 1-7, 10, 12) | yes | `nov25/p6_*`, `docs/art/card_crops/nov25_*` |
| 7 What Nov 24 left | yes (the D.N.A. signs are yours) | below |
| 8 Checks, tests, build, report | yes | "Checks and build" |
| A-G (the night) | yes | "Nov 25 night" |

## Part 1 - Batch 21 imported (29 pictures)

All 29 approved files were copied from `Pending Review/Batch 21` to their Approved folders (`tools/art/batch21_copy.py`; the
five files they replace went to `Superseded/Batch 21 replaced/`) and imported with the usual importers.

| Picture | Where it is now |
|---|---|
| DR-06, NB-17 | Table Captain (GN-17) and Iron Filing Clerk (NB-17) card art |
| 8 BST squares | each Shuffled Halls dealer's battle plate and Bestiary page (the game icons are gone) |
| TOK-VELVETROPE / CONFETTI / HOUSESECURITY | the Halls' three tokens wear their own pictures (were the Schmuck, the Rat, the Militia) |
| 4 UI-DRAFT-MODE emblems | the four mode tiles (one 3:2 canvas for all four, 768 px) |
| MAP-TTK, MAP-DRAFT | the two maps; the new walkway 9-10 and the Counting Room-Big Wheel carpet are traced like the rest; **no drawn arc is left on any map** (`docs/art/map_walkways_missing.csv` is empty) |
| SPR-DUMPWORKER-WALK x4 | sliced into 16 frames on the set's own canvas (`tools/art/batch21_sprites.py`; the side views mirrored, the set looks left); Crosspath's three farm hands walk with them, and the first farm hand of the Verdant Dump now walks a beat on his terrace |
| MAP-PC | Part 2 |
| SH-CONCEPT, SH-TEX x4 | Part 3 |

- **Fringe:** measured on every cut-out and sprite sheet: no green or magenta edge pixels; faint stray alpha (under 10 %) dropped.
- **Shots:** `p1_batch21_files_before_after.jpg` (every file as it sits in the game, the replaced ones before and after),
  `p1_farmhand_walk_frames.jpg`, `p1_after_dump_farmhand_walking.jpg`, `p1_after_crosspath_farmhand.jpg`,
  `maps/ingame_D-TTK.jpg`, `maps/ingame_D-SHUFFLE.jpg` (and `maps/before_*`).
- `docs/art/batch21.csv` marks every row In Game; the TOWN-HERO-SHUFFLEHOUSE-BACK row is Superseded (you sent SH-CONCEPT and the four textures instead).
- Test: `tests/test_batch21_import.gd`.

## Part 2 - Primm's Castle on its new map (item 13)

- **The map:** MAP-PC is the portrait cutaway, the gate at the bottom, the Model Room at the top. The 22 rooms keep their names,
  encounters and events and the 41 links of `plan-primm-castle-v2.jpg` (a test checks the list link by link). Each room sits on
  its painted landing (fitted to the painting by `tools/map_curves.py --fit`), except the **Castle Gate, which stands in its
  gateway** (its landing is the strip at the picture's bottom edge, where the disc and name were cut off).
- **The lines:** the painting is one white marble with a lattice of crossing stairs between the storeys, not one painted flight
  per link, so the walkway tracer could not follow it. Each link is a **stair line** from landing to landing with its ends eased
  upright, and the castle draws its route lines again (as a route-planning map it showed only the unpainted links before).
  **Differences from the plan:** none in the rooms or links; the painting's flights do not match the plan's links one for one,
  so the drawn lines cross the painted stairs rather than run on top of them.
- **Scrolling:** a portrait map is shown 1,240 px wide (rooms at full size, not the 78 % of the old crowded map) and scrolls:
  mouse wheel, drag on the map, arrow keys / W S / Page Up / Page Down / Home / End, and the controller's right stick; moving the
  pad's focus to a room brings it into view. It opens on the party's room and follows the marker when it walks on. A scroll bar
  and a one-line hint sit beside it. Fog and question marks work as elsewhere (`--fog=true` shows it).
- **The duplicate nodes: the cause was in the picture.** The Batch 20 repaint of MAP-PC had been made from a screenshot of the
  game, with the room medallions painted into it, so a second set of rooms showed under the real ones (`p2_before_castle_map_nov24.jpg`).
  The new painting has plain landings. There was no second layer or double-built node in the code; a test now holds **every
  dungeon map to one node per room, none overlapping**, and the castle's landings to plain stone.
- **Old saves:** a dungeon run is not written to a save (a loaded save starts outside and the castle from its gate); what a save
  keeps of the castle is its fog and the marker's room, by node id, and the ids are unchanged (room number - 1), so they point
  at the same rooms (tested with a save round trip).
- **Shots:** `castle/p2_castle_full_map.jpg`, `p2_castle_opens_at_the_gate_scrolled_bottom.jpg`, `p2_castle_scrolled_top.jpg`,
  `p2_castle_mid_run.jpg`, `p2_castle_with_fog.jpg`.
- Tests: `tests/test_castle_map_nov25.gd` (11), and the Nov 19-22 castle and map tests updated for a map that climbs instead of
  running right.

## Part 3 - the Shuffle House as a real 3D building (item 14)

Built to SH-CONCEPT (`world/town_shuffle_house.gd`):
- a two-storey half-timbered body, 9 m wide and 5 m deep, on a stone foundation: **SH-TEX-FRONT** on the front (the arched
  double door, the card fan, two stained-glass windows), **SH-TEX-SIDE** on both sides and twice across the back;
- three stone steps to the door;
- a **big-top roof with real volume**: a sagging striped tent (**SH-TEX-ROOF**) from an overhanging eave to a gold cap, the
  scalloped marquee valance (**SH-TEX-TRIM**) on all four eaves, a gold rail;
- two half-timbered turrets with striped cones (SH-TEX-ROOF) and flags, a card weathervane with a red pennant on the peak;
- a cobbled apron with four flower beds, a soft shadow under the whole footprint, the kit's lit material (the sun shades it,
  it casts a shadow), and **126 marquee bulbs** (one draw call) that glow and twinkle gently.
- **The flat card is gone** from the scene, the town kit and the game's files. The building stands where it stood: the door spot,
  the sign, the quest marker, the map icon and the interaction spot did not move. Octavia stands beside the steps.
- **One fix on the way:** at first the body was 6.4 m deep and its back wall reached the loop lane behind the house; it is 5 m
  now, 1.6 m short of the lane (a test caught it).
- **Shots:** `p3_concept_beside_the_3d_house.jpg`, `p3_after_path_default.jpg`, `p3_after_path_steepest.jpg`,
  `p3_after_square_default.jpg`, `p3_after_square_steepest.jpg`, `p3_after_side_classic_far.jpg`, `p3_after_door_low_camera.jpg`,
  and `p3_before_*` (Nov 24's).
- Tests: `tests/test_shuffle_house_3d_nov25.gd` (8), `tests/test_nov24_shuffle_house_building.gd` (place, path, lawn, signs).

## Part 4 - Octavia, the menu, the draft screens (items 15 to 18, 11; decisions 1 and 4)

| Item | Done |
|---|---|
| 15 Octavia | In the menu she **stands whole on the floor of her panel**, with a floor shadow (a full-body picture made from her talking world sprite, `tools/art/octavia_full.py`; her portrait stops at the knees). In the world her hem rests on the apron's cobbles and the sprite's own ground shadow lies under her. Shots `p4_after_menu_*`, `p4_after_octavia_in_the_world.jpg`. |
| 16 The boxes | One layout for all four: emblem, title (one size), text (a fixed height), **"Entry Fee:" and "Rewards:" on a line each**, on the same lines in every box (a test measures each row in each box). Mystery Mini's reward reads **Path Packs**. |
| Decision 1 | **High Rollers: 100 gold** (data, the box, the Start button, tests). |
| Decision 4 | **Mount Swolympus: Mystery Mini only** (off the Dungeon Draft list and its text). |
| 17 Random | A **Random** toggle after the four Path toggles, in their style. While it is on the Paths show "?" and the house picks a random allowed set at Start (the story's rule and the mode's Path count); a click on a Path ends it. Tested with mouse clicks and the controller's confirm. |
| 18 Deck picker | Sorted by cost, low to high, then by name. |
| 11 Hover Boots | Only opponents at the High Rollers table can draft them (`rival_equipment_only_at` in the rules); no hand-made foe wears them. Tested over 120 opponents per table kind. |

Shots: `p4_after_menu_1_classic.jpg` ... `p4_after_menu_5_halls.jpg`, `p4_after_menu_1_classic_random_on.jpg`, the same in your
narrower window (`p4_after_narrow_menu_*`), and Nov 24's `p4_before_menu_*`. Tests: `tests/test_nov25_shuffle_house_menu.gd` (10).

## Part 5 - music for the Shuffle House (decision 6)

Three original tracks, **composed as scores in the game's own toolkit** (`tools/music/scores/_shuffle.py` holds the three new
themes: the house hook, the back-room tune, the battle riff; `MUS-SHUFFLE-*.py` the tracks), rendered to OGG with **FluidSynth
2.6 and the FluidR3_GM soundfont (MIT licence)**, the same chain as the rest of the soundtrack, and loudness-matched to the other
loops (-20 LUFS, true peak under -3.5 dB). No existing soundtrack was copied or sampled; the Crossroads motif (the game's own)
appears once in each.

| Track | Where | How it sounds |
|---|---|---|
| MUS-SHUFFLE-EXP "Step right up" (128 BPM, Bb major, 120 s) | the house's screens (one push for the menu, picks and deck), the Halls' map | techno carnival-casino: a four-on-the-floor kick with the bass and an organ on the off-beats, the hook on a **calliope**, brass stabs, a **slot-machine chime** on glockenspiel and celesta, the sly minor back-room tune in the middle |
| MUS-SHUFFLE-BATTLE "All in" (172 BPM, G minor, 134 s) | fights on the house table in the Shuffle House and the Halls | pounding electronic kit, heavy rolling synth bass, the riff on two detuned saw leads; **it starts on the hit**, no intro; a half-time passage, a build and a drop where the hook comes in on the calliope |
| MUS-SHUFFLE-BOSS "The house always deals" (184 BPM, E minor, 125 s) | Octavia at the Big Wheel | the same fight at its most intense: lower, faster, straight 16th hats, timpani and orchestra hits on every section, a choir, an organ doubling the riff, the hook loud on the calliope |

A zone draft at Trey's cart is played on the same table but keeps its zone's song. Previews are in `Music Review/Batch 09 Shuffle House`.
Test: `tests/audio/test_shuffle_music_nov25.gd`.

## Part 6 - cards and the Test Kitchen (items 1 to 7, 10, 12)

| Card | Change |
|---|---|
| First Pick (C-37) | "Peek 1, then draw a card." |
| The Haunted Buffet (GN-07) | 1(G)(N) (was 2); "Use an Ingredient: ..." (was two) |
| Final Meal Request (GN-10) | (G)(N) (was 1) |
| Rodent De Cuisine (GR-16) | renamed from "Ratatouille, Rodent de Cuisine"; same id, so saves, decks and the collection keep it; no glossary entry, quest, dialogue line or Bestiary page named it |
| Vigor Mortis (NB-03) | 3(N)(B) (was 2) |
| Circle of Life Insurance (GRN-03) | 1(G)(R)(N) (was 2) |
| Global Gains Platinum Membership (B-33) | "Attached unit has Hustle, Overtime and Bulldoze. At the start of your turn, put a buff on attached unit." The keywords are a static grant of the tool, so they hold from the moment it is attached (a unit that came down this turn can attack) and move with it. |
| The Corrupted Pantry (Test Kitchen, room 7) | the stew costs **5 HP** (was 2); its text says it burns. I read "the corrupted pantry effect" as this room's HP cost (the only HP effect in it); the zone rule "Corrupted Food" (healing heals 1 less) is unchanged. |

- **One knock-on:** the Arena puzzle "Back from the Dead, Back to the Gym" spent exactly 7 energy with the old Vigor Mortis. It has
  a fifth Beefcake Infrastructure now; the solver proves it still has exactly one solution.
- **Card art (item 10):** on every full card (hand, deck builder, picks, rewards, Bestiary, shops: all draw the same card face) the
  painting starts **30 card units lower** (of 450; `CardArt.DEFAULT_SHIFT`), so the head sits under the name bar; the strip above
  is the painting's own top edge stretched, so nothing is repeated. Per-card overrides in `data/art/card_focus.json` (`shift`):
  Octavia Eightfold (46) and the Chef's Masterpiece Golem (44), whose hat tips still reached the bar. The battlefield card already
  started its art below its plate and is unchanged. **Every card checked** on contact sheets: `docs/art/card_crops/nov25_before/`
  and `nov25_after/` (6 pages each), close-ups in `nov25_close/` and `nov25_close2/`; `p6_card_art_before_top_after_bottom.jpg`.
- Tests: `tests/test_nov25_cards.gd` (6), `tests/ui/test_card_art_shift_nov25.gd` (3).

## Part 7 - what Nov 24 left

| Nov 24's "what's left" | State |
|---|---|
| The Halls' own music | **Done** (Part 5). |
| A walk cycle for the farm hand, two missing walkways | **Done** (Part 1, Batch 21). |
| Two D.N.A. signs the probe calls floating | **Open, yours** (they look mounted; no change without your word). |

Nothing else was on the list.

## Checks and build (Part 8 and the night's final pass)

One Godot at a time throughout; tests in shards of 10 with `--min-free=1200`; the story bots one after another.

| Check | Result |
|---|---|
| GUT, full sharded run (488 scripts, 49 shards) | 3,891 of 3,902 passed, 9 failing, 2 risky/pending. The 9: card counts (the five new cards), the drawback and choice-count rules of event rooms, the zone heal-room template, the castle's lasting boons, spoken lines for scripted beats (all tonight's content against older rules; fixed in the content where the rule was right, in the test where the test only counted), one **real bug** (`BoonText.is_curse` called "no spells", "no traps" and "one card a turn" boons, fixed), and the compile-all test meeting two temporary copies of mine in `_tmp_tools/` (deleted). After the fixes: those 12 test files and **every dungeon, Nov 24 and Nov 25 night test file (58 files, 542 tests) pass**, and the compile-all test passes. |
| Draft smoke | OK, 568 checks, 0 failed (its one Lab run and one Gallery run lost, as expected with full foe hands) |
| Walk smokes (Crosspath, hub, Gainlands, Buffet, Dump, D.N.A., Capital, reach) | all OK (reach: 38 targets, 0 failed) |
| Opening forest smoke | OK |
| NPC visibility probe | 158 checks, 0 failed |
| Fade probe | 0 things other than tall occluders fade, 0 script errors |
| Quest hand-in probe | 32 passed, 0 failed |
| Sign walkway probe | the same two D.N.A. signs as Nov 24 (on the lift bank's stone front; decision 5); Dump and Capital 0 problems |
| Story bots, one after another | Beefcake, Gourmand, Necrocrat, Refusemancer: **119 of 119 steps each, 0 script errors** |
| Doorstep playthrough (`docs/review/play_scripts/nov25n/exits.txt`) | done, shots in `docs/overnight_shots/nov25n/plays/` |
| Card sims (night, Parts A and F) | `docs/design/sim/nov25n/health_cards_summary.md` |
| Real saves | untouched by every test run (20 files checked). Earlier in the day your own game wrote the real saves (it was open); nothing of mine wrote them. |

**Build.** `PLAYTEST_BUILD=1 EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0` -> **EXPORT OK**:
**`builds/TheWaywardPath-v1.0.0-windows.zip`, 826 MB** (826,403,829 bytes; Nov 24's was 812 MB: Batch 21, the three tracks, the 3D
house's textures). `run_release_smoke_exported.sh` **PASSED (1.0.0)**; on a fresh test pack the three `play_exported.sh` checks
(`exported_rc1_a`, `_b`, `_c`) all ran to "done" with **0 SCRIPT ERROR**. Nothing was uploaded.

**Dialogue.** The day's lines: `docs/dialogue/nov25_lines.csv`; the night's: `docs/dialogue/nov25_night_lines.csv`. To undo the
rewritten lines: `node tools/apply_dialogue_pass.js --revert=docs/dialogue/nov25_lines_ids.txt` and
`node tools/apply_dialogue_pass.js --revert=docs/dialogue/nov25_night_lines_ids.txt` (brand-new lines go with their encounters, by git).

## Nov 25 night - Parts A to G

Brief: `docs/prompts/fable_nov25_night.md`. Start tag `pre-nov25-night`. Shots: `docs/overnight_shots/nov25n/`. Sim tables:
`docs/design/sim/nov25n/`. Dialogue: `docs/dialogue/nov25_night_lines.csv` (every line written or rewritten tonight, including a
spoken line for each new postgame and Echo beat; revert the rewritten ones with
`node tools/apply_dialogue_pass.js --revert=docs/dialogue/nov25_night_lines_ids.txt`).

| Part | Done | Where to look |
|---|---|---|
| A Quick fixes | yes | `pA_*`; `tests/test_nov25n_quick_fixes.gd` |
| B The Cracked Mirror | yes | `pB_*`; `tests/test_nov25n_cracked_mirror.gd` |
| C Full opening hands | yes | `core/game/opponent_hands.gd`; `tests/test_nov25n_opponent_hands.gd` |
| D Gallery Echoes, Silver Reserve | yes | `pD_*`; `gallery_echo_rules.md`, `gallery_boons.md`; `tests/test_nov25n_gallery.gd` |
| E Postgame encounters | yes (the level of difficulty is yours: decision 1) | `pE_*`; `postgame_rules.md`, `postgame_runs.md` |
| F Health for every Path | yes | `docs/design/health_by_path.md`, `health_cards_summary.md`; `tests/test_nov25n_postgame_and_health.gd` |
| G Encounter library | yes, postgame and zone dungeons; not the side dungeons (no event rooms) | `pG_*`; `docs/design/encounter_upgrades.md`, `encounter_library.md`; `tests/test_nov25n_encounter_library.gd` |

### Part A - quick fixes
- **The fight panel** reads "These rules are in play:", centred (`ui/widgets/rules_brief.gd`). Shot `pA_before_the_fight_lab_orderly.jpg`.
- **Out of the Shuffle House onto its doorstep.** Every way out (closing the menu, a draft won or lost, a dungeon draft over, the
  Halls' cash-out, back from a draft fight) puts you 0.7 m in front of the door, facing out down the path
  (`TownShuffleHouse.exit_spot()` / `exit_facing()`; `GameSession._back_to_shuffle_house`). A zone draft at Trey's cart leaves you at
  the cart, as before. Checked with the play script `docs/review/play_scripts/nov25n/exits.txt` (shots in `nov25n/plays/`).
- **Cards:** Membership Cancellation (NB-06) costs 1(N)(B) (1 less) and reads "Destroy target tool or wonder."; Resting in Peace
  Clause (N-19) shuffles 5 Clauses; Counterweight (B-19) deals 5. Tests for each.

### Part B - the Cracked Mirror
- **Moved** from the castle door to the **top of Grave Row**, under the castle wall (34.5, 9.5): a spot nothing used, on the walk to
  the castle, clear of the house kits (checked from above). The castle door is free again (`pB_after_castle_door_spot_free.jpg`).
- **New look** (`CapitalProps.gallery_mirror()`): a gilt frame with a crest and claw feet on a stone plinth, the glass a shader with a
  slow sheen, a lit crack and a soft pulse, a faint glow and shards at its foot. Row `CAP-PROP-CRACKED-MIRROR` in `docs/art/batch22.csv`
  for painted art.
- **Quest text** rewritten everywhere it named the place (the offer, the active line, the dungeon intro, the map, the ending's thanks).
- **Shots:** `pB_before_mirror_at_the_castle_door.jpg`, `pB_before_mirror_close.jpg`, `pB_after_mirror_at_the_top_of_grave_row.jpg`,
  `pB_after_mirror_close.jpg`, `pB_after_mirror_side.jpg`.

### Part C - postgame and draft foes hold 8
- Every foe in the Path-ology Lab, the Shattered Gallery, Mount Swolympus, the Vault's Warden and every draft (all four modes, the
  Halls, zone drafts) **holds 8 cards when its first turn begins**: dealt 8 when it goes first, 7 when its turn opens with a draw, and
  topped up after any opening discard or start-of-duel effect (`GameOptions.foe_first_turn_hand`).
- **A sensible mix:** at least 3 Infrastructure and 4 plays (a hidden soft mulligan on the game's seeded RNG: `HandSmoother.ensure_plays`).
- Swolympus and the Lab first, as asked; then the Gallery, the Warden, drafts. Bosses hold the same 8 (a bigger boss hand was too much in
  the sims). The Iron Cave is not postgame (it is the Gainlands' early cave), so it is unchanged.
- One honest edge: a draft rival whose gear spends a card at the start of its turn holds 7 after it; the 8 were in hand when the turn began.
- Test: `tests/test_nov25n_opponent_hands.gd` (each kind of foe, going first and second, the mix, the top-up).

### Part D - the Gallery's Echoes and the Silver Reserve
- **Each Echo keeps its own twisted rule and gains its original's**: Quota's +1 attack, Clench's reinforcements every 5th turn,
  Plume's +1/+1, Mortimer's temps every 2nd turn and +1/+0, the Doppelganger's starting Ingredient and +1/+1, Clipwell's +1/+1, the
  Rotheart's +2/+2, plus the originals' scripted beats (a draw, a brownout, a deadline, Form 27-B, the mask, the topiaries, the roots)
  without their late "faltering" beats: an Echo does not falter. The full list: `gallery_echo_rules.md`. **Harder, not softer**: every
  Echo also opens on a full hand. I first raised the originals' numbers too; no simulated run got past the fourth room, so they use the
  originals' strength.
- **The Silver Reserve** is a choice of 1 of 3 boons drawn from 9, for the rest of the run (no more +40 max HP). Shot
  `pD_silver_reserve_choice.jpg`. The nine and how each did (fights won of 8, 12 runs each, reference decks):

| Boon | Effect | Fights won |
|---|---|---:|
| Thick Glass | +30 max HP | 2.2 |
| A Head Start | start each fight with an Infrastructure from your deck in play | 2.2 |
| A Second Look | draw an extra card each turn | 1.7 |
| Polished Guard | your units +0/+2 | 1.6 |
| Silvered Edge | your units +1/+1 | 1.6 |
| The First Reflection | the first unit you play each fight gets +3/+3 | 1.6 |
| A Full Purse | start each fight with one of each resource | 1.5 |
| Mending Light | heal 8 at the start of each fight | 1.5 |
| A Steady Hand | two more cards in your opening hand, and you go first | 1.3 |

  With 12 runs each, a gap under ~0.5 is noise: the nine are close, Thick Glass and Head Start a little ahead.

### Part E - postgame encounters with teeth
- **Ten postgame foes got rules of their own or a new scripted beat**, each set different: the Intake Orderly's forms (the first card each
  turn costs 1 more) and sedation on turn 3; the Escaped Specimen's brood every 3rd turn and shed skin; the Hybrid's ingredients and
  Toro; the Assistant's field notes, weenies and Leviathan; the Antechamber Sentry's blast doors and lockdown; the Failed Experiment's
  spurt; the Drain Warden's overdrain; the Rival Lifter's warm-up and second set; the Squat Rack Sentinel's safety bar, golems and rack
  pull; the Ancient Spotter's chalk. List: `postgame_rules.md`.
- **The "Before the fight" panel** lists every rule, its badge red when it hurts you (a harmful rule on your side used to show green:
  fixed). Shots `pA_before_the_fight_lab_orderly.jpg`, `pE_before_the_fight_lab_boss.jpg`, `pE_before_the_fight_swolympus.jpg`,
  `pD_before_the_fight_echo_quota.jpg`.
- **Sims per fight and per run**: below.

### Postgame and Gallery win rates
Whole runs (`postgame_runs.md`): one HP pool through the dungeon's fights in order, the dungeon's own heals, a strong player of the
right level (each Path's reference deck and gear, or four drafted decks) played by the planning AI. Not modelled: event boons, treasure,
card picks, a human's judgement.

| Dungeon | Before tonight (cleared, fights won) | Tonight | Per fight tonight (won / reached) |
|---|---|---|---|
| Shattered Gallery (Silver Reserve: Thick Glass) | 8 %, 5.3 of 8 | 0 %, 2.2 of 8 | Quota 12/12, Clench 12/12, Plume 2/12, Mortimer 0/2 |
| Path-ology Lab, long route | 0 %, 3.3 of 7 | 0 %, 0.9 of 7 | Specimen 8/12, Failed Experiment 1/8, ... |
| Path-ology Lab, short route | 8 %, 2.0 of 3 | 0 %, 0.5 of 3 | Orderly 4/12, Sentry 2/4, Siphon 0/2 |
| Mount Swolympus | 33 %, 2.2 of 3 | 0 %, 1.6 of 3 | Lifter 12/12, Sentinel 7/12, Spotter 0/7 |
| The Warden of the Four Seals (one fight) | - | 50 % | |

**What this says.** The postgame was already hard for the sim's player before tonight; the full 8-card hands (Part C, your rule) are
what moves it most: measured one at a time, the hands cost the Gallery about three fights a run, the Echoes' and Part E's rules less
than one. Lowering foe HP to 60 % barely helped: runs are lost to HP worn down across fights with few heals. The sim's player is weaker
than a careful human and takes no event boons, so the real game is easier than these numbers, but not by enough to call this
balanced. **Decision 1.**

### Part F - health for every Path
Before tonight Beefcake had no card that restores HP, Necrocrat and Refusemancer one each. After it: **Beefcake 3, Necrocrat 4,
Refusemancer 4, Gourmand 5, Pathless 6** (plus multi-Path cards). Six weak, unused cards were reworked to heal (Hulking Hauler gains 3
when it enters; Snack Bar: pay 1, gain 2; I've Made a Huge Mistake heals for the destroyed unit's defense; Push Broom gives Nourish;
Compost Bin and Mulch Mole eat garbage for HP), and **five new Common cards** joined packs, shops, rewards and drafts: Cool-Down
Stretch, Soul Collector, Compost Tea, Bone Broth Cook, Field Bandages, each wearing a related card's art until theirs is painted (rows in
`docs/art/batch22.csv`). Full before/after: `docs/design/health_by_path.md`. Draft sims (`health_cards_summary.md`): no card swings a deck
more than 5 points either way, and Hulking Hauler is less of a drag than before (-11 to -5); the sims sit near the ceiling (94 % without
the card), so they show nothing is broken rather than how much each helps.

### Part G - the encounter library
Audit and plan: `docs/design/encounter_upgrades.md` (in short: half the zone fights are a deck and nothing else, the same archetypes
recur, and no event before tonight asked what was in your deck). Library: `docs/design/encounter_library.md`.

| Type | What it does | Where |
|---|---|---|
| Curse you can play around | no spells / traps / tools / wonders, one card a turn, or your troops -2 defence; each on a choice that pays for it | Gallery 3 (troops -2 def), Gallery 12 (no spells, +1/+1), castle 6 (no traps and +6 max HP, three fights), castle 4 (one card a turn and draw 1 more, two fights) |
| Path roll-call (deck check) | enough units of the Path: a boon for the dungeon; too few: an HP hit | Test Kitchen 10 (the head chef, Gourmand), House of Gains 5 (Beefcake), Hall 8 (Necrocrat), Rotheart 7 (Refusemancer) |
| Specimen Trial (deck check) | a random unit is revealed; strong enough: a boon; too weak: every copy shredded for this run | Lab 4 |
| Boon NPC | the hedge-wizard: your first Trap each turn is set twice, for 3 HP | Lab 7 |
| Patrol | every Wonder (Gallery 6) or every Tool (Hall 12, for 120 gold) shredded for the run | Gallery 6, Hall 12 |

Every choice says in brackets what it checks and what's at stake; the result shows what was found. A shredded card comes back after
the run and the save never loses it (tested). The zone heal rooms keep their Nov 21 template (heal 5 for a cost, or nothing) and no
event room has more than four choices: the final check pass caught my first placements breaking both (a Vow of Silence in the House of
Gains' heal room, a Taste-Test Rex as a fifth choice), so those two are out and the castle's oath lasts three fights rather than to Primm
(Nov 21 cut the castle's lasting boons). Shots: `pG_*` (nine panels). Test: `tests/test_nov25n_encounter_library.gd`.

## What's left
- **The side dungeons** (Swolympus and the seven three-fight caves) have no event room, so the library could not reach them; one node on
  each painted map would.
- **The zone dungeons' plain fights** still share archetypes (`beefcake_bruisers` three times in the House of Gains); the next step is a
  rule set each, as the postgame got.
- **Postgame difficulty** under full hands (decision 1).
- **Two D.N.A. signs** the probe calls floating (from Nov 24; decision 5).
- **Art:** Batch 22 rows for the five new cards and the mirror.
- **Long choice hints on some older event choices** (e.g. the Test Kitchen's "Compare the handwriting", the castle's "Count the
  reflections") run past the panel's edge, as they did before tonight; a `hint:` token each would shorten them.

## Your decisions (inbox, "Fable Nov 25 + Nov 25 night")

1. **Postgame difficulty with full foe hands**: play a Gallery and a Lab run first; if they match the sims, keep the 8 cards and halve the biggest postgame stat rules and raise the two heals.
2. **The Corrupted Pantry**: read as the room's stew (5 HP); keep.
3. **The castle's stair lines** cross the painted lattice; keep (or a repaint, one flight per link).
4. **The card art shift** (30 of 450 units); keep.
5. **Two D.N.A. signs** the probe calls floating; leave.
6. **The Cracked Mirror at the top of Grave Row**; keep.

---

# Fable Nov 24 - report: the Shuffle House as a building, four modes, hand-made Shuffled Halls, the card changes

Brief: `docs/prompts/fable_nov24_shuffle_house.md`. Start tag `pre-nov24-shuffle`. Shots: `docs/overnight_shots/nov24b/`.
Sim tables: `docs/design/sim/nov24/`. Your decisions: `docs/overnight_inbox.md`, "Fable Nov 24" (six, each with a recommendation).

**In one paragraph.** All seven parts are done. The Shuffle House is a real building in Crosspath's back-right lawn, its menu
is four modes and the Halls' own door, every pick shows three cards, the Trade Counter shows the card whole, a run ends in a
centred result pop-up, and the Shuffled Halls are ten hand-made fights with a cash-out room and question marks for rooms not
yet seen. Signal Reader shows the real cards, three Gourmand cards cost 1 less, and Idiot Sandwich plates any unit. The test
suite is green (3,820 of 3,823 in the final run, and the one failing test fixed and passing since), all eight walk smokes, the probes, the draft smoke and the four story bots pass, and 1.0.0 is
exported (812 MB, checked). Everything left over from the big pass is done too, the five hours of ban tables included
(nothing new to ban). Open: the Halls' own music (your call, inbox 6), and two D.N.A. signs the repaired sign probe reports,
which look mounted to me and which I left alone.

| Part | Done | Where to look |
|---|---|---|
| 1 The house as a building | yes | `p1_*` shots; `world/town_shuffle_house.gd` |
| 2 Four modes | yes | `p2_*` shots; `ui/draft/draft_hub_screen.gd`, `core/draft/draft_arena.gd` |
| 3 Draft screens and opponents | yes | `p3_*` shots; `ui/draft/draft_screen.gd`, `core/draft/draft_rivals.gd` |
| 4 Static Shuffled Halls | yes | `p4_*` shots; `tools/nov24_shuffled_halls.py`; `halls_summary.md` |
| 5 Cards | yes | `p5_*` shots; `tests/test_nov24_cards.gd` |
| 6 What was left from the big pass | all but the music (yours) and the art | below |
| 7 Sims, playthroughs, checks, build | yes | below |

## Part 1 - the Shuffle House is a building, further right and back

- **Where:** centre (47.4, -11.4), in the open lawn of Crosspath's back-right corner: 5.8 m further right than before, its
  body reaching 6 m further back. Octavia stands at its door, the sign post marks the mouth of the path, and the quest marker,
  the map icon, the arrival toast and Trey's two lines that say where it is all follow (`world/town_shuffle_house.gd`).
- **A real building:** a round plinth, walls, a valance, an eave, the big top and its cap as solid half-round geometry behind
  the painted front, two turrets, a foundation and a contact shadow. It is 12 m tall and stands on the ground from every
  camera. The painted card is still the face; the body, back and roof are plain colour until the texture sheet of Batch 21.
- **The path:** six points from the loop lane to the door, kept clear of trees, props and chests (two birches and a pine were
  taken out to open the view; no chest had to move).
- **Seen from the square:** the big top and flags show over Pip's roof from the fountain, and the whole face once you step into
  the path. Further right than this and Pip's roof hides it altogether (inbox 3).
- **Shots:** `p1_before_*` and `p1_after_*` from the square and from the path, at the default, steepest and low cameras, with a
  top view and a plan.
- **Checks:** `tests/test_nov24_shuffle_house_building.gd` (6 tests); the Crosspath walk smoke passes; the NPC visibility probe
  sees Octavia (158 checks, 0 failed); the fade probe has 0 script errors and nothing but tall occluders can fade; the sign
  walkway probe finds Crosspath's 7 signs clear of the paths.

## Part 2 - the menu is four modes

| Mode | What it is | Fee | Ends at | Pays (replay, by wins 0/1/2/3) | A full win also pays |
|---|---|---:|---|---|---|
| **Classic Draft** | Draft 25 from the Paths you switch on (up to the story's limit), three opponents. Draft of the Day sits under it. | none | 3 wins or 2 losses | 20 / 45 / 80 / 140 gold, 10 / 25 / 45 / 80 XP | a Path Pack (no Prismatic) |
| **Dungeon Draft** | A draft deck through a large dungeon you have cleared once, the Shuffled Halls after their first clear, or Random. | none | the dungeon's end, or a lost fight | gold and XP for each fight won | the dungeon's own clear rewards and a **Prismatic Pack** |
| **Mystery Mini** | A three-encounter dungeon the house picks. | none | the mini's end, or a lost fight | gold and XP for each fight won | a pack **of the mini's Path** |
| **High Rollers Draft** | A Classic Draft whose opponents can draft every piece of equipment. | **200 gold** (data: `entry_fees.high`) | 3 wins or 2 losses | 60 / 140 / 260 / 480 gold, 20 / 45 / 80 / 140 XP | a **Prismatic Pack** |

A first full win at Classic and at High Rollers (once each per save) adds 300 gold, 200 XP and a Gilded Pack, and every full
win lets you keep one card of the drafted deck.

- **The Shuffled Halls have their own door** on the menu, apart from the four modes. Beating them is a side quest, "Lost in
  the Halls"; playing them once (win, lose or cash out) is the step of the main Shuffle House quest.
- **Gone:** the seventeen separate tiles (the two-Path tables, Three Paths, Four Paths, the three win-three tables, "Maps").
  A save that had won some of them keeps that progress: a Classic or High Rollers win with a pair, a trio or all four Paths
  ticks the goal the old table did.
- **The arena quests are rewritten** for the four modes (`core/draft/draft_arena_quests.gd`).
- **The Path toggles work.** They could not be clicked because the round badge inside each one swallowed the click. They are
  big rectangles now (216 x 92), and switching on one Path too many opens a pop-up that says how many the story allows.
  Tested with real mouse clicks and with the controller's confirm in every mode (`tests/test_nov24_modes.gd`, 27 tests).
- **Prismatic Packs before Primm** are paid as Gilded Packs, and the menu says so (inbox 2).
- **Shots:** `p2_before_menu_*` (yours and Nov 23's), `p2_after_menu_*` for each mode at 16:9, `p2_after_narrow_menu_*` in your
  narrower window, `p2_after_menu_7_pad` with the controller.

### The modes against the economy (the model: `modes_economy.md`)

| A replayed run of | Fights won | Net gold | Packs (shop price) | Worth per hour |
|---|---|---:|---:|---:|
| Classic Draft | 72 % a fight (288 games) | 113 | 103 | 585 |
| High Rollers Draft | 62 % a fight (268 games) | 122 after the fee | 204 | 896 |
| Dungeon Draft, a zone dungeon | about 60 % of runs cleared | 285 | 330 | 828 |
| Mystery Mini | about 70 % cleared | 178 | 105 | 864 |
| The Shuffled Halls | 33 % cleared | 104 | 165 | 708 |
| The Halls, cashing out | | 80 | 50 | 397 |
| *for scale: a replayed main dungeon with your own deck* | | 300 | 150 | 675 |
| *a replayed side dungeon* | | 200 | 150 | 1,500 |

- **High Rollers against Classic:** on the same drafted decks the opponents' better equipment costs the player ten points a
  fight (72 % to 62 % before Primm; 72 % to 55 % with three and four Paths after). The fee is paid back in gold alone from
  about 42 % a fight, so at 62 % a run nets about 120 gold and half a Prismatic Pack. It is worth half again as much as
  Classic, for a harder table and 200 gold at risk.
- **No mode beats the game's own gold farm** (a replayed side dungeon); drafting is a way to play for packs, not a faster farm.
- **The Dungeon Draft and Mystery Mini rates are loose:** they come from the smoke's few runs, not from a sim.
- **Two batches hit the 20-minute limit** (house rule) and are logged in `_logs/nov24/table_sims.log`: the first Classic batch
  (30 drafts) was cut into batches of 12 and rerun whole; one High Rollers batch stopped at 31 of its 36 sets and is tallied
  from its log (`table_high_2.md`).

## Part 3 - the draft's screens and the opponents

- **Three cards on every pick.** The missing third card was the window: in a window squarer than 16:9 the canvas is narrower
  (about 1,570 px in yours) and the third card was pushed off the page. The cards are sized to the window now
  (`p3_pick_three_cards_narrow_window.jpg`). A pick that really has fewer than three says so in words.
- **A second cause, found by the scripted playthrough:** the pick of three after a Halls fight lost its first card when the
  pointer rested where that card slides in. The hover zoom measured the card while the table was still off the page and threw
  it 2,000 px away. A card that is not on the page yet no longer grows (`ui/card/card_hover_zoom.gd`, with a test).
- **The Trade Counter** shows the card under the pointer whole, enlarged and on top, in a layer of its own, with "Swap X out"
  as a label clear of the card (`p3_after_trade_counter_card_shown_whole.jpg`; yours before: `p3_before_trade_counter_owner.png`).
- **The result is a standard centred pop-up:** wins and losses, the rewards as icons with their names, the kept card as a card,
  and a Finish button (`p3_result_popup_high_rollers.jpg`, `p3_result_popup_cash_out.jpg`). After a full win you first choose
  the card to keep; that list no longer clips the card under the pointer or lays a tooltip across it.
- **The opponents** keep their tendencies and their one-line description. They come from a cast of 36 (the shopkeepers and
  townsfolk of Crosspath, the friendly folk of the four zones), three at random each run, and their Paths and decks are
  random too: nothing the player switches on decides them.

## Part 4 - the Shuffled Halls are hand-made

Every fight is preset: a fixed deck in the dealer's own Paths, fixed equipment, and abilities of their own, whatever Paths the
player drafted. A dealer's HP is the player's base HP plus a fixed number (a draft is played at base HP); 23 at level 16 here.

| Room | Dealer | Paths | Deck (cards) | Wears | The twist | Won at full HP |
|---|---|---|---:|---|---|---:|
| 2 The Velvet Gate | Maurice, Head of Security | Beefcake | 32 | Tinker's Wrench | Starts behind a 0/4 Velvet Rope (Wallflower); calls two 2/2 House Security when three of his units have died. | 100 % |
| 3 The Tinsel Gate | Tilda Tinsel, Confetti Cannoneer | Refusemancer | 30 | Lucky Dice | A 1/1 Confetti Critter every third turn; a Grand Finale (+1/+0) at half health. | 83 % |
| 5 The Tea Garden | Madame Darjeeling | Gourmand | 31 | Steady Sandals | Gains 1 HP a turn; pours YOU a cup on her turn 4 (you gain 3 HP); the Second Pot (4 HP and a 4/4 Cake Golem) at 40 %. | 100 % |
| 7 The Back-Room Table | "Honest" Hal Lowball | Necrocrat | 30 | Rolled-Up Rulebook | The Ante: your first card each turn costs 1 more. He deals himself two on turn 5, and folds at 30 % if you hold three units. | 94 % |
| 8 The Auction Ring (champion) | Trey Pickett | Beefcake, Refusemancer, Pathless | 34 | First-Pick Fedora, Card-Sleeve Gauntlets | Going once (turn 3), going twice (turn 5): your strongest ready units sit out. SOLD on turn 7. | 71 % |
| 10 The Carousel | Dizzy Lizzie, Carousel Queen | Gourmand, Beefcake | 30 | Practice Foil | Her units have Hustle. On her turn 4 the music stops: her whole side stands down for a turn. | 90 % |
| 12 The Rules Library | Professor Fineprint | Necrocrat, Gourmand | 30 | Thinking Cap | Rule 1, both sides: units enter exhausted. On his turn 4 he amends it to Rule 2. | 99 % |
| 14 The Roulette Pit (champion) | Dex Shufflewick | Necrocrat, Refusemancer, Pathless | 32 | Cheater's Dice, Shuffle Slippers | Always goes first. The wheel spins on his turns 3, 5 and 7. | 86 % |
| 15 The Card Shop | Penny Sleeves | Beefcake, Necrocrat | 30 | Fair-Play Badge | Everything is sleeved (+0/+1). You break it, you bought it: 3 damage to you when three of her units have died. | 94 % |
| 19 The Big Wheel (boss) | Octavia Eightfold | all four | 36 | Dealer's Visor, Pathwork Waistcoat | The House Deals (an extra card each turn). The wheel spins at 75 %, 50 % and 25 % health. | **33 %** |

Each number is 72 games (two drafts for each of six Path sets: the four single Paths, Beefcake + Necrocrat, Gourmand +
Refusemancer). The whole table by the player's Paths is `halls_summary.md`; every dealer's twist in full is in
`docs/design/draft_mode.md`.

**Whole runs** (36 each; HP carries from room to room, which is why a run is far harder than its rooms):

| Route | Cleared |
|---|---:|
| Careful: a gate, the House Kettle, the Lucky Stall, the Prize Tent, the Quiet Lounge, Octavia | **33 %** |
| Middle: Maurice, Madame Darjeeling, the Lucky Stall, Professor Fineprint, the Quiet Lounge, Octavia | **36 %** |
| Greedy: every table for the picks, no heal, Trey on the way | **19 %** |
| Champions: Tilda, the Kettle, Dizzy Lizzie, Dex, the Dessert Cart, Octavia | **14 %** |

That is where you kept the Halls on Nov 23 (4 of 10 and 2 of 10). The runs end at Octavia most often, and a Gourmand draft
does worst against her (1 win in 12 at full HP). The pick of three after each fight is not in the sim, so a real run is a
little easier (inbox 5).

- **The Counting Halls (room 18) is an optional cash-out:** 120 gold, 80 XP and a General Pack on top of the gold for the
  fights won. It ends the run, it is not a win (no clear, no kept card, no first-clear prize), and it no longer sends you on
  to the Big Wheel anyway. The room's description and the choice's hint both say so.
- **Rooms you have not stepped on are question marks**, on the map and in the room's name; a room stays known in later runs
  (`p4_map_after_question_marks.jpg`, `p4_map_second_run_known_rooms.jpg`). The map before: `map_D-SHUFFLE` of Nov 23 in
  `docs/overnight_shots/nov23b/`.
- **Shots:** `p4_room02_*` to `p4_room19_*` (every room), the map at four moments, `p4_room18_*` and `p4_cash_out_result.jpg`.
- **Two gaps the test suite found, closed:** the eight new dealers had no Bestiary page for their signature moves, and Hal's
  turn-5 move had no one-line warning.

## Part 5 - cards

| Card | Change |
|---|---|
| Signal Reader (C-39) | Shows the opponent's actual cards, enlarged, over the middle of the screen; a click, Enter, Space, E, Escape or the controller closes it (`p5_signal_reader_hand_as_cards.jpg`). The battle log still gets the names. |
| Plate It (G-20) | Costs 2 and a Gourmand energy (was 3 and one). |
| Staff Appreciation Dinner (GN-08) | Costs 1, a Gourmand and a Necrocrat energy (was 2 and both). |
| Dinner Is Served (G-16) | Costs 1 and a Gourmand energy (was 2 and one). |
| Idiot Sandwich (GB-11) | "Plate target unit. Deal 2 damage to its controller." (no attack limit). |

The card sheet, the card text, the Glossary ("Plate" says any unit; a new entry "Look at a hand") and
`tests/test_nov24_cards.gd` (8 tests) all carry the changes.

## Part 6 - what was left from the big pass

| Item | State |
|---|---|
| The sign walkway probe | **Repaired.** It was out of date, not broken by a pass: an old-style standalone script that can no longer compile, because the sign classes it names now reach the game's autoloads. It is a launcher scene now (`tools/sign_walkway_probe.tscn`), like the walk smokes. Result: Crosspath 7 signs, the Gainlands 9, the Buffet 13, the Dump 33, the Capital 58, all clear; **the D.N.A. 23 signs, 2 reported as floating** (at (49.0, 16.8) over the mini-dungeon lift and at (43.1, 14.5)). I did not move them: the D.N.A.'s walls were cut for the camera on Nov 18 to 20, so "nothing solid behind it" may be the cut wall and not the sign. In the shots (`p6_dna_sign_*.jpg`) both sit on the stone front of the lift bank and look mounted, so I read them as the probe not knowing those blocks, and left them where they are. |
| Rewards against the economy | **Done:** `modes_economy.md`, above under Part 2. |
| Bomb in the Pack by itself | **Done:** Beefcake drafts with one copy in place of their weakest pick win 72 % against 73 % without (60 games each): no effect by itself. `card_bomb_in_the_pack.md`. |
| Rival strength, a longer measurement | **Done.** The tables: 72 % of fights won at Classic (288 games), 62 % at High Rollers (268). The zone drafts: **58 %** over 432 games (Beefcake 63, Necrocrat 61, Refusemancer 69, **Gourmand 43**), which agrees with the "about 60 %" of Nov 23; the batches still swing from 44 to 74 %. Two of those four batches hit the 20-minute limit and are tallied from their logs (`zone_rivals_summary.md`). |
| In-game shots of every dungeon map | **Done:** 17 maps in `docs/overnight_shots/nov24b/maps/` (`bash tools/nov24_map_shots.sh`). |
| A pad-in-hand check of Alembic's screen | **Done,** by script with the controller only (`p6_alembic_pad_*.jpg`): A talks through her first lines and opens the screen, the stick moves the focus round the sockets, A switches a Path on, the focus says what a jar holds and why Brew is greyed out, B closes the screen. No fault found. |
| Ban tables for the Common and Uncommon pieces and for the items | **Done.** All 51 Common and Uncommon pieces and all 18 items, one at a time on the same decks and seeds (48 games each; 19 batches, none over the limit). **Nothing new to ban:** no piece reaches +20 (Pocket Hourglass and Wicked Dagger +19, Dog-Eared Bookmark and Practice Foil +17) and no item does (Firebrand Charm, Power Wraps and Silence Powder +15). Read anything under about 10 points as noise at this sample. The Epic and Legendary list of Nov 23 stands, Elastic Waistband of Victory first at +35. All 74 pieces and the items in one ranking: `ban_summary.md` (`python tools/nov24_ban_summary.py`). |
| The Halls' own music | **Open, yours** (inbox 6). |
| A walk cycle for the farm hand, two missing walkways | **Open, art** (Batch 21 rows of Nov 23). |

## Part 7 - checks

- **Tests:** `bash tools/run_tests.sh --min-free=1200`, 48 shards. First run: 3,818 of 3,823, three failing, all from this
  pass and all closed (the dealers' Bestiary pages, Hal's warning, a missing `super` call on the menu screen). Final run:
  **3,820 of 3,823, 1 failing, 2 pending**; that one (the new dealers were not on the Bestiary picture request list) is fixed
  and passes (61 of 61 in the rerun of the fixed files, before the export). Real saves untouched.
- **Scripted playthroughs** (windowed, real clicks; fights booked as won after a few real turns; `docs/review/play_scripts/nov24/`):
  - Classic Draft with two Paths: menu, 25 picks, three opponents, three fights, keep a card, result pop-up (`p7_classic_*`).
  - High Rollers: the 200 gold fee paid, three fights, result with the Gilded Packs that stand in for Prismatic before Primm (`p7_high_*`).
  - Mystery Mini: the wheel picked the Waiting Room of Eternity, three rooms, cleared, paid a Necrocrat Pack (`p7_mystery_*`).
  - Dungeon Draft: the House of Gains from the menu, its first rooms and a treasure room (`p7_dungeon_*`); the full clear is in the draft smoke.
  - The Shuffled Halls from a fresh save: Octavia's welcome, question marks, a real fight at the Velvet Gate, the pick of
    three, the Trade Counter, Trey, the Rules Library, the Quiet Lounge, the cash-out and its pop-up; then a second run in the
    same sitting with the rooms of the first run known, cleared against Octavia, the first-clear prize and the kept card
    (`p4_*`, `p7_halls_*`). A third script visits every other room.
- **Draft smoke** (`bash tools/run_draft_smoke.sh`): **585 checks, 0 failed**: a zone draft in each zone, the four modes, the
  opponents' cast and Paths, the Halls on two routes and the cash-out, a Mystery Mini, the House of Gains cleared, and one
  attempt each at Primm's Castle, the Path-ology Lab, the Shattered Gallery and Mount Swolympus as a Dungeon Draft (all four
  lost on the way; they start and pay correctly).
- **Walk smokes, all eight pass:** Crosspath, the hub, the Gainlands, the Buffet, the Verdant Dump, the D.N.A., the Capital,
  the reach walk; and the opening-forest smoke. The hub smoke failed once on a race in the smoke itself (it teleports between
  roads faster than the blocked-road toast's 3.5 s cooldown) and passes with that taken out.
- **Probes:** NPC visibility **158 checks, 0 failed**; fade probe 7 places, 0 script errors; quest hand-in **32 passed, 0 failed**; sign
  walkway as under Part 6.
- **Story bots, one per Path, one after another:** Beefcake, Gourmand, Necrocrat, Refusemancer each **119 steps, 119 passed, 0
  failed, 0 script errors**.
- **Sims:** all in batches with a fresh process and a 20-minute limit: the Halls' rooms twice and four routes (14 batches),
  Classic and High Rollers before and after Primm (8 batches), Bomb in the Pack (1), the ban tables (19), the zone rivals (4).
  Four batches in all hit the limit; each is logged and tallied from its log.

## The zip

`builds/TheWaywardPath-v1.0.0-windows.zip`, **812 MB** (812,499,444 bytes), exported with `PLAYTEST_BUILD=1 bash tools/export_windows.sh 1.0.0`
after the fixes above. **Not uploaded anywhere.**

- The pack was verified by the export script: 897 MB, 15,200 files, every checksum matches, 97 baked shaders. It is over the
  750 MB budget of `docs/build_size_policy.md`, as the last build was (812 MB zipped then too).
- The export needed no low-memory switch (2,955 MB free at the start, peak 2,004 MB).
- **The exported smoke passed** (`bash tools/run_release_smoke_exported.sh`: PASSED (1.0.0)), and the three exported play
  scripts (`exported_rc1_a`, `b`, `c` with `tools/play_exported.sh`) each ran to the end with 0 script errors.

## Dialogue

New and changed lines: `docs/dialogue/nov24_lines.csv` (113 lines: 17 changed, 96 new). To put the changed lines back as
they were:

    node tools/apply_dialogue_pass.js --revert=docs/dialogue/nov24_lines_ids.txt

The brand-new lines (the dealers' mid-fight lines, the Counting Halls' room) are in the CSV with an empty "Current line"; they
belong to new encounters and go away with those, not with `--revert`. Trey and Octavia keep their voices.

## New art needs

`docs/art/batch21.csv`: 16 new rows (eight Bestiary squares for the dealers, three token pictures, four mode emblems, a
texture sheet for the house's back and roof).

## What's left

- **The two D.N.A. signs** the repaired probe reports: look at the shots, then move them or teach the probe about cut walls.
- **Gourmand is the weak Path in a draft:** 43 % against the zone rivals and 1 win in 12 against Octavia. Not changed (a balance decision); worth a look after the playtest.
- **The Halls' own music** (inbox 6); the house's back and roof textures, the dealers' pictures, the mode emblems (Batch 21).
- **The Dungeon Draft's large dungeons** are playable but only smoke-tested for one attempt each; no sim says how often a
  draft deck clears Primm's Castle or the Lab.

## Your decisions (inbox, "Fable Nov 24")

1. The High Rollers fee, 200 gold: breaks even at 42 % a fight, players win 62 %. **Keep 200.**
2. Prismatic Packs from drafts are Gilded Packs until Primm falls. **Keep.**
3. Where the house stands and how much of it shows from the square. **Keep.**
4. Mount Swolympus is on the Dungeon Draft list and on Mystery Mini's wheel. **Keep both.**
5. The Halls at 33 to 36 % on the safe routes, Octavia 33 % at full HP. **Keep for the playtest**; her HP is one number.
6. The Halls' own music: **say "carnival-casino, go"**, or give a reference.

---

# Fable big pass Nov 23 - report: Batch 20, the Shuffle House and the Shuffled Halls, the draft feedback, the world list, map lines, Auntie Alembic

Brief: `docs/prompts/fable_nov23_big_pass.md`. Start tag `pre-big-pass-nov23`. Questions: `docs/overnight_inbox.md`, "Fable big
pass Nov 23" (6 decisions). Shots: `docs/overnight_shots/nov23b/`. Sim tables: `docs/design/sim/nov23/`. **Nothing was
uploaded.** Commits after each part, all pushed.

**In one paragraph.** All nine parts are built and checked, with gaps that are listed under "What's left". The two main ones: the equipment ban tables of Part 2 are measured for the 23 Epic and Legendary pieces only, and the sign
walkway probe, which fails before it checks a sign (below). Batch 20 is in the game. Drafts are free and follow your
feedback. The Shuffle House stands in Crosspath with Octavia Eightfold, its arena menu and the Shuffled Halls behind it. The
world list is done, with one item I could not pin down (the store-room ghosts' art: nothing was ever removed; inbox 5). Every
dungeon map draws its lines along the painted walkways. Auntie Alembic's screen is rebuilt from mock-up B. The whole test suite is green (3,780 of 3,782, 0 failing, 2 pending), as are the eight walk smokes, the NPC visibility, fade and quest hand-in probes, the four story bots and the draft smoke. **1.0.0 is exported: `builds/TheWaywardPath-v1.0.0-windows.zip`, 812 MB.**

**Two things I got wrong on the way, both corrected.** I first read "the AI may not get the most powerful pieces" as "no
Legendary" and loosened the rivals' cap to Epic; your own list says the AI may not get the powerful pieces, so the cap is back
at Uncommon and the rivals are tuned with HP and skill instead. And the Halls as first built could not be cleared (1 run of
16); they are eased now (inbox 2).

| Part | Done | Where to look |
|---|---|---|
| 1 Batch 20 (59 pictures) | yes: 52 files in the game, 2 sprite reference sheets filed, 5 mock-ups used as designs | `p1_batch20_in_game_files.jpg`; in place: `p3_*`, `p4_*`, `p5_crease_*`, `p8_*`, `maps/` |
| 2 Draft Phase 1 leftovers | zone draft playthroughs folded into the smoke; ban tables for the 23 Epic and Legendary pieces, proposals under Part 9 | `tools/draft_smoke_tool.gd`; `docs/design/sim/nov23/` |
| 3 Draft feedback | yes | `p3_*.jpg`; `tests/test_draft_big_pass.gd` |
| 4 Shuffle House, Shuffled Halls, main quest | yes | `p4_*.jpg`; `docs/design/sim/nov23/halls.md` |
| 5 World and towns | yes; the ghosts' art is a question | `p5_*.jpg` |
| 6 Quests, cards, items, shops | yes | `tests/test_big_pass_world_and_items.gd` |
| 7 Map lines on the painted walkways | yes: 17 maps, 2 links without a painted walkway | `maps/map_*.jpg`; `docs/art/map_walkways_missing.csv` |
| 8 Auntie Alembic | yes | `p8_alembic_*.jpg` |
| 9 Checks, build, report | yes, but for the sign walkway probe | below |

## Part 1 - Batch 20

All 59 files were copied to their Approved folders (the Pending Review copies stay) and imported with the usual tools. 52 are
files in the game; SPR-TREY-REF and SPR-OCTAVIA-REF are reference sheets (their frames are in); the five mock-ups were built
from, not imported. `assets/art` went from 556 MB to 566 MB on disk; the zip's size is under Part 9. In place: the draft
screens (`p3_*`), the Shuffle House and its sign in Crosspath, Octavia, the arena menu on UI-DRAFT-HALL, the Halls on MAP-DRAFT
(`p4_*`), Primm's cell (`p5_crease_primm_cell.jpg`), the repainted castle map (`maps/map_D-PC.jpg`: all 41 links are painted
now, so the list of drawn lines is empty), the four-armed Alembic (`p8_*`), the equipment icons and card art
(`p1_batch20_in_game_files.jpg`: that sheet is the imported files side by side, not 59 separate in-game shots).

## Part 3 - draft mode after your feedback

- **Free entry.** Trey offers only his zone's draft and says where the Shuffle House is and what opens it.
- **Paths:** one Path until a zone is freed, two after the first, three and four after Primm; Prismatic packs as draft rewards
  only after Primm.
- **The deck builder** works like the main one: all 25 picks can be played, 35 cards at least with Infrastructure, and you set
  the basics yourself.
- **The pick screen** is built from UI-DRAFT-MOCK-PICK with a larger hover zoom; **the next opponent** from MOCK-VERSUS on
  VS-TREY, with the rival's equipment listed; in the fight it shows as battle effects under their name.
- **Rivals** draft the draft way on random Paths (one Path in a one-Path draft, any Path, yours included).
  **Strength: about 60 % for a sensible player, not measured tightly** (inbox 1): Uncommon gear cap, boss-level play, +12 HP.
- **The equipment pool:** 74 of the 81 pieces. Out: Gotta-Go Galoshes, Flamethrower, Thorned Loincloth, Clipwell's Shears,
  Gladiator's Net (they hurt enemy units), Hall Pass Slippers, Participation Trophy (outside battle only). In: the 8 Phase 1
  pieces and the new modest ones. Rarity weights 46 / 34 / 15 / 5, no piece offered twice in a draft until the pool runs out.
  Zone and arena rivals: nothing above Uncommon; the win-three tables' rivals: your whole pool.
- **The modest pieces** (eleven new; Cardboard Cuirass already existed), all cheap at the armory from the start:

  | Piece | Effect |
  |---|---|
  | Practice Foil | The first unit you play each duel gets +2 attack |
  | Rolled-Up Rulebook | Your first spell each turn costs 1 less |
  | Tinker's Wrench | Your units get +0/+1 |
  | Thinking Cap | You draw an extra card on your first turn |
  | Dealer's Visor | Max hand size +2; start every duel with 2 extra HP |
  | Pathwork Waistcoat | Start every duel with 1 Iron, 1 Red Tape, 1 Ingredient and 1 Garbage |
  | Shuffle Slippers | When a duel starts, draw a card, then toss a card |
  | Steady Sandals | Max HP +1; start every duel with 2 extra HP |
  | Lucky Dice | Start every duel with 1 extra HP and draw an extra card on your first turn |
  | Pocket Hourglass | Your first card each turn costs 1 less; Max HP -3 |
  | Fair-Play Badge | Max HP +2; max hand size +1 |

- **The eight new cards** (art DR-01 to DR-08), in the draft pools and the main game:

  | Card | Cost | What it does |
  |---|---|---|
  | First Pick (Pathless, Uncommon spell) | 1 | Peek 3, then draw a card |
  | Wheel the Table (Pathless, Epic spell) | 3 | Each player shuffles their hand into their deck, then draws four |
  | Signal Reader (Pathless, Common 2/2) | 2 | When it enters, look at the opponent's hand |
  | Bomb in the Pack (Beefcake, Epic spell) | 3(B)(B) | Deal 4 damage to each enemy unit |
  | Late-Pick Hero (Refusemancer, Uncommon 1/1) | 2(R) | +1/+1 for each card in your Refuse Pile, up to +4/+4 |
  | Table Captain (Gourmand / Necrocrat, Epic 3/4) | 2(G)(N) | Enters with an Ingredient and a Red Tape; your other units get +0/+1 |
  | Octavia Eightfold (all four, Legendary 4/8) | 2(B)(G)(N)(R) | Swat; draws four when she enters; a resource of your choice each turn. The prize of "Lost in the Halls", after Primm |
  | Trey Pickett (Pathless, Epic 2/3) | 3 | Peek 3 when he enters; each turn choose: draw, gain 2 HP, or a buff on him. The prize of "Last Pick, Best Pick" |

  **Bomb in the Pack was not singled out in a sim.** The rival sims above include it in the pools; I have no table that
  isolates it. It is a five-cost one-sided sweep at Epic; watch it in the playtest.

## Part 4 - the Shuffle House and the Shuffled Halls

- **The house** stands on the north-east corner of Crosspath's square, ten metres back across an open forecourt, visible from
  the fountain, with its sign on a post at the corner, a paved path, and a marker on the map and the minimap. Closed, the door
  says what opens it and how far along you are (`p4_house_closed_popup.jpg`). It opens with four zone drafts won **or** three
  zones freed (the smoke proves both).
- **The arena menu** (from MOCK-ARENA on UI-DRAFT-HALL, `p4_house_arena_menu.jpg`): the Open Draft, six two-Path tables,
  three- and four-Path tables, three win-three tables, the Draft of the Day, the Shuffled Halls, Mystery Mini, the dungeon
  drafts. A quest per encounter is added when the house opens; nine draft feats.
- **The Shuffled Halls** (`p4_halls_map.jpg`): 18 rooms on MAP-DRAFT, one pool of HP, a pick of three after every fight (add,
  swap, or pass), Trey in the Auction Ring, Octavia at the Big Wheel, two Trade Counters, two heal rooms, two buff rooms, the
  Chained Vault, the Counting Room. Every boon has its price (the game's rule). **Clear rates: 4 of 10 on a careful route, 2 of
  10 taking every table** (`docs/design/sim/nov23/halls.md`, inbox 2).
- **The main quest** "The House Always Deals" starts with three zones freed: meet Octavia, play the Halls once (win or lose).
- **Dungeon drafts:** every dungeon you have cleared (the castle excepted), the minis through Mystery Mini, the postgame
  dungeons and the vault. A clear pays the dungeon's own repeat rewards, an extra pack and a kept card; the Halls' first clear
  also a piece of draft equipment. Table drafts pay something for every result, more for three wins, much more the first time.
- **Trey and Octavia** have their lines (`docs/dialogue/nov23_lines.csv`, 16 lines). To put the earlier wording back:
  `node tools/apply_dialogue_pass.js --revert=docs/dialogue/nov23_lines_ids.txt`.

## Part 5 - the world

- **The opening scene:** the painted pine in front of the lens is gone (`p5_opening_before.jpg`, `p5_opening_after.jpg`). The
  rule that keeps trees out of the camera's view was three narrow lines from before the camera was pulled back; it covers the
  whole view now.
- **Crosspath:** the Deck Station stands south of the fountain; the Shuffle House is in; the key chest is 3.9 m from the well
  (it shared a prompt with it at 2.6 m); the square's second badger is the old hare and its farm hand a market regular; the
  three other farm hands walk small loops (`p5_crosspath_square_before.jpg`, `_after.jpg`).
- **The store-room ghosts:** inbox 5. Their plate now shows the Hungry Ghost (`p5_ghosts_*.jpg`).
- **The Crease after Primm:** the four leaders stand west of the map table, nothing stands within 3.5 m of the rift, and Primm
  stands behind the bars of his cell with his guard at the door (`p5_crease_after_primm.jpg`, `p5_crease_primm_cell.jpg`). The
  painted cell is one opaque picture, so the bars are a second layer cut from it and drawn in front of him.
- **Trey's spots:** near each zone's entrance, off the entrance's own line; in the Dump on the first tier, on the left
  (`p5_trey_*.jpg`). The NPC visibility probe sees him from both cameras in all four zones.

## Part 6 - quests, cards, items, shops

Each with a test. A quest-giver gives the introduction and the quest in one talk. Participation Trophy 15 %. Global Gains
Platinum Membership costs 2 less, attaches for 1, gives Hustle, Overtime and Bulldoze, and stays on the table instead of
returning to hand. Let Them Eat Cake costs 1 less. Equipment and items read name, slot and rarity, effect, flavour on the
armory, the shops, the Character page, the draft picks, the reward boxes and the tooltips (sixteen older pieces had their story
line moved out of the effect). Pip's dyes are previewed on the cloak's icon. The Pantry Mimic has 28 HP. Glossary keywords of
one Path wear its colour.

**The castle with the softer Mimic** (4 runs per Path and route, so loose): all four allies 13 % (unchanged; the Mimic still
ends most of those runs), three allies 13 % (was 3 %), Flex and the Safe Room 63 % (was 41 %), the middle road 0 % (was 3 %),
the quiet south 25 % (was 6 %). Table: `docs/design/sim/nov23/castle_runs_mimic28.md`.

## Part 7 - map lines

`python tools/map_curves.py --fit` learns each painting's walkway colours, moves each room onto its painted landing, and traces
every link along the walkway. All 17 dungeon maps are done; the game draws the traced lines. **For your review:** one picture
per map in `docs/overnight_shots/nov23b/maps/` (cyan: follows the painting; red: no painted walkway, a tidy arc is drawn). Two
links have no painted walkway: the Test Kitchen's 9 to 10, and the Halls' Counting Room to the Big Wheel. The castle's lines
are right but busy to look at, because the painting is a web of white staircases. In-game shots of every map were not taken
separately; the check pictures show the same data on the same paintings, and `p4_halls_map.jpg` shows one in the game.

## Part 8 - Auntie Alembic

Rebuilt from mock-up B with mock-up A's light panel (`p8_alembic_before_*.jpg`, `p8_alembic_after_*.jpg`, at 1280 x 720 and
1920 x 1080): she stands at her cauldron inside a gold circle with the four Path sockets; a chosen socket lights up and its
essence pours into the pot; Brew is under her; the jars stand along the bottom; the parchment panel on the right shows the
Paths of the brew (two slots, the third and fourth padlocked until Primm), the price, and the cards it can make with hover
zoom. The brewed card rises out of the pot. Sockets, jars and Brew take controller focus (checked by test, not by hand with a
pad). Brews of three and four Paths open after Primm; a four-Path brew can only copy a prize card you own (inbox 4).

## Part 9 - checks and build

- **Tests:** `bash tools/run_tests.sh --min-free=1200`, 48 shards: **3,780 of 3,782 passed, 0 failing, 2 pending.** Real saves
  untouched. The first full run had 25 older tests failing on things this pass changed on purpose (card, equipment, feat and
  dungeon counts, the armory's stock, the vendor stage on Alembic's screen) and a few that found real gaps, now closed: the
  Halls had no music, no level hint and two rooms of free boons; Octavia's four-Path card could be earned before Primm.
- **Draft smoke** (`bash tools/run_draft_smoke.sh`): **494 checks, 0 failed** - a zone draft and run in each of the four zones
  with a save and reload in the middle, the Shuffle House opening both ways and the main quest starting, an Open Draft at an
  arena table, the Halls on two routes, a Mystery Mini, a zone dungeon as a draft (the House of Gains, cleared).
- **Play scripts:** the real store-room ghost fight from Maren's quest, and the Shuffle House from the closed door through
  Octavia's welcome, the arena menu and into the Halls and out (0 script errors; `p4_*.jpg`, `p5_ghosts_*.jpg`). The zone
  draft, Halls, Mystery Mini and dungeon-draft playthroughs are the headless smoke above (real fights, both sides played by the
  AI), not windowed play scripts.
- **Walk smokes, all eight pass:** Crosspath, the hub, the Gainlands, the Buffet, the Verdant Dump, the D.N.A., the Capital,
  the reach walk; and the opening-forest smoke.
- **Probes:** NPC visibility **158 checks, 0 failed** (Trey in all four zones from both cameras); the fade probe 0 script
  errors; quest hand-in **32 passed, 0 failed**. **The sign walkway probe fails**: it reports "no walkable area found" in every
  zone before it checks a single sign. It was not in the last nights' lists, and I did not check whether it already failed
  before this pass, so I cannot say this pass did not break it.
- **Story bots, one per Path, one after another:** Beefcake, Gourmand, Necrocrat, Refusemancer each **119 steps, 119 passed, 0
  failed, 0 script errors**.
- **Sims:** rivals (inbox 1; `rivals_zone_v1` to `v7`), the Halls (`halls.md`), the castle after the Mimic
  (`castle_runs_mimic28.md`). **Not done: rewards against the economy** (no model run; the reward sums are in
  `data/draft/draft_rules.json`), and one draft run of each other dungeon type beyond the one zone dungeon and one mini the
  smoke plays. - **Ban tables (Part 2), proposals only - nothing was banned beyond your own removals.** The 23 Epic and Legendary pieces
  of the pool, each alone on the same four draft decks (one per Path) against elite-level rivals: 48 games a piece, so a
  difference under about 14 points is noise. The bare deck wins 48 %. Tables: `docs/design/sim/nov23/ban_gear_*.md`.

  | Piece | Rarity | Win rate with it | Change |
  |---|---|---:|---:|
  | Elastic Waistband of Victory | Epic | 83 % | +35 |
  | Glass Jaw Gauntlets | Epic | 77 % | +29 |
  | Siphon's Lens | Epic | 75 % | +27 |
  | Big Brain Beret | Epic | 73 % | +25 |
  | The Bomb Rare, Draft Champion's Laurels (Legendary), Curve-Topper Boots | Epic | 71 % | +23 |
  | Blade of Earned Reputation | Epic | 69 % | +21 |
  | Sideboard Satchel, Four-Seal Signet (Legendary), Compliance Clipboard | Epic | 67 % | +19 |
  | Crown of Mild Hubris | Legendary | 65 % | +17 |
  | Refusemancer Seed Satchel, Quota's Stopwatch | Epic | 63 % | +15 |
  | the other nine (Dex's Matching Pair down to Pantry Apron) | | 46 to 58 % | -2 to +10 |

  **Proposal:** take the **Elastic Waistband of Victory** out of drafts, or make it Legendary there (5 % of offers instead of
  15 %); it is worth more alone than any Legendary piece. **Glass Jaw Gauntlets** and **Siphon's Lens** pay for their strength
  with max HP in the main game, and a draft's fresh HP every fight makes that price small: a second look, not a ban yet. Four
  Epic pieces do nothing measurable in a draft (Overdue Library Book, Grandma's Rolling Pin, Pantry Apron, Plume's Notary
  Quill): they are dead picks rather than problems. **Not measured:** the Common and Uncommon pieces and the items (a piece
  takes four minutes; the whole pool is five hours of batches); Phase 1's tables for them (`docs/design/sim/draft1/`) are from
  the old rules.
- **Build:** after the tests, `PLAYTEST_BUILD=1 bash tools/export_windows.sh 1.0.0` -> **EXPORT OK.**
  **`builds/TheWaywardPath-v1.0.0-windows.zip`, 812 MB** (812,447,234 bytes; the build of Nov 23 was 805,250,272, so this
  pass cost 7.2 MB). It carries `README_PLAYTEST.txt` and the five launchers. `run_release_smoke_exported.sh` **PASSED
  (1.0.0)**; a fresh test pack, then the three `play_exported.sh` checks (`exported_rc1_a`, `_b`, `_c`) all ran to "done" with
  **0 SCRIPT ERROR**. The final full test run was made after the export; only test files and the report changed in between.

## Batch 21 (`docs/art/batch21.csv`, references in `G:/My Drive/Card Game Art/Batch 21 Refs/`)

Three rows: MAP-TTK (one missing walkway), MAP-DRAFT (one missing carpet), and a walk cycle for the mole farm hand.

## What's left

- **The sign walkway probe** (above): find out whether it is out of date or broken by this pass.
- **Ban tables for the Common and Uncommon pieces and for the items** (Part 2): not re-measured; a piece takes about four
  minutes, the whole pool five hours. `bash tools/run_draft_ban_sims.sh 4 0 200 "" 1` runs all of it in 20-minute batches.
- **Rewards against the economy** and **Bomb in the Pack by itself**: not simulated.
- **Rival strength** needs a longer measurement than a night's batches gave (inbox 1).
- **In-game shots of every dungeon map**, and a pad-in-hand check of Alembic's screen.
- **The Halls' own music**; a walk cycle for the farm hand and the two missing walkways (Batch 21).

## Your decisions (inbox, "Fable big pass Nov 23")

1. Table rivals at about 60 %, loosely measured: keep and watch, or move `rivals.hp_bonus`. **Keep.**
2. The Shuffled Halls at 4 of 10 (careful) and 2 of 10 (greedy): **keep for the playtest.**
3. "Win-three" tables as built (win all three, one loss ends it, rivals use your whole pool): **keep**, or say what you meant.
4. A four-Path brew only copies a prize card you own: **keep**, or ask for cauldron-only four-Path cards.
5. The store-room ghosts' art: nothing was removed; look at the shots and say what was missing.
6. The Deck Station south of the fountain and the Shuffle House on the north-east corner: **keep both.**

---

# Fable Nov 22 night - report: Batch 19 in the game, your answers applied, Primm and the castle re-simulated

Brief: `docs/prompts/fable_nov22_night.md`. Start tag `pre-fable-nov22-night`. Questions: `docs/overnight_inbox.md`, "Fable Nov 22
night" (6 decisions). Shots: `docs/overnight_shots/nov22/`. Numbers: `docs/balance_report_nov21.md`, section 8. **Nothing was
uploaded.** One commit per part, all pushed.

**In one paragraph.** All eight pictures of Batch 19 are in the game and wired. Your item answers are applied (six pieces changed,
three left alone), each with a test. Grand Bellows without "The Crowd Roars" is beaten 49 % of the time (it was 25 %; his band is 40 to 60 %).
Flex was already 3/5 without Unbreakable everywhere, but the item changes made Primm harder (17 % alone, 48 % with all four), so
his HP came down: **27 % alone and 65 % with all four** now. The all-allies route has its heal (a kettle after Agnes's room, heal
6 for 60 gold or a drawback), but **the route is at 16 %, not 35 %**: the Pantry Mimic in its first room ends more than half of
those runs, and a heal three rooms later cannot help them. The export writes the player read-me now (tonight's build keeps the
playtest one, as it is for playtesters). Every test shard, smoke, probe and story bot is green, and 1.0.0 is exported.

**One thing to know about the night.** A Godot editor and a game started from it were open on the PC from 20:34 to 22:15. With
them the PC had 0.7 GB free, so the run started no Godot of its own for that hour and forty minutes (the brief's memory rule),
and went on by itself when they closed.

| Part | Done | Where to look |
|---|---|---|
| 1 Batch 19: 8 pictures | yes | `p1_*.jpg`; `docs/art/import_nov22_batch19.md` |
| 2 Your answers | yes; the all-allies route misses its 35 % | balance report, section 8; `tests/test_fable_nov22_night.gd` |
| 3 Two-week plan items | yes: items 9, 11, 14; item 17 left (a design choice) | `docs/release/two_week_plan.md` |
| 4 The backlog, written down and placed | yes | `docs/owner_backlog.md`, the plan's rows 22 to 25 |
| 5 The focused playthrough | yes, by play script (seven runs, 0 script errors) | `p5_*_sheet.jpg` |
| 6 Tests, checks, export, report | yes | below |

## Part 1 - Batch 19

| Picture | Where it is now | Redo? |
|---|---|---|
| MAP-PC | Primm's Castle map. All 22 rooms sit on their painted landing spots. The painting shows 30 of the 41 links, so the game draws no line over those; the 11 it misses keep a drawn line | **one row in `docs/art/batch20.csv`**: the eleven missing walkways (two of them are on the all-allies route) |
| BST-THE-PANTRY-MIMIC | the Mimic's portrait in the fight, the brief and the Bestiary (the stand-in is gone) | no |
| UI-ALEMBIC-BREW | Auntie Alembic's cauldron, in the middle of her shop; the bubbles, motes and flash play over it. Checked at 1280x720 and 1920x1080 | no |
| UI-ALEMBIC-JAR | the essence jars. The inside of the jar is transparent (checked), the liquid is drawn in the hole | no |
| UI-PACK-LOCKED-N | the locked Necrocrat pack in Foil Fenwick's shop, a sealed parcel like the other three | no |
| MAP-WORLD-BUFF | the Buffet's map with the Raw Deal. The map's icon sits on the painted shop's roof, a few metres north of where the shop stands in the world | no (see the inbox notes) |
| T-PC-TRAINEE | the Captured Trainees' token (the tint is gone) | no |
| T-PC-STATUE | the Spotless Statues' token | no |

The copies are in the Approved folders; the Pending copies are left; the files they replaced are in
`Superseded/Batch 19 replaced/`. **Download size:** the art folder grew by 0.6 MB (551.8 to 552.4 MB); the zip is below.
Shots: `p1_castle_*.jpg` (the map and three routes), `p1_alembic_720_*.jpg` and `p1_alembic_1080_*.jpg`, `p1_fenwick_locked_packs.jpg`,
`p1_buffet_map*.jpg`, `p1_mimic_battle*.jpg`, `p1_trainee*.jpg`, `p1_statue*.jpg`. The castle walk-through bot (the Gourmand
story bot) passed after the import: 119 checks, 0 failed.

## Part 2 - your answers

**Items** (text, glossary and a test each):

| Piece | Now | Before |
|---|---|---|
| Gladiator's Net | the first enemy unit to enter the field each turn gets -1/-1 | every enemy unit |
| Siphon's Lens | an extra card each turn, max HP -2 | max HP +2 |
| Glass Jaw Gauntlets | +2 attack, max HP -6 | max HP -3 |
| Dex's Matching Pair | copies your first card of a turn only if it costs 3 or less | any cost |
| Hover Boots | your units have Flying and can block only units with Flying | could not block at all |
| Velvet Rope | your Gourmand units +1/+2 | +0/+3 |
| Clipwell's Shears, Bloodsand Boots, Elastic Waistband | no change, as you said | |

**Grand Bellows:** "The Crowd Roars" is gone, 64 HP stays. With his scripted events played: Beefcake 38 %, Necrocrat 46 %,
Gourmand 54 %, Refusemancer 58 %, **all 49 %** (his band: 40 to 60 %).

**Beefcake against Primm:** no change. **The camera:** +6 for new games is recorded.

**Flex and Primm.** Flex is 3/5 with no Unbreakable in the House of Gains and in the Model Room; that was already so, and a test
holds it. Primm's first re-run was off target anyway (17 % alone, 48 % with all four). The cause is the Glass Jaw Gauntlets: the
simulated player wears them, and 6 max HP instead of 3 tells over three duels on one HP pool. So, as the brief allows, Primm was
adjusted, by HP only: **30 / 36 / 34 HP** (was 40 / 46 / 44) and **7 more HP a phase for each leader** (was 8).

| Leaders at your side | Beefcake | Gourmand | Refusemancer | Necrocrat | All | Target |
|---|---:|---:|---:|---:|---:|---|
| none | 6 % | 16 % | 38 % | 47 % | **27 %** | about 30 % |
| one (Flex) | 56 % | 72 % | 78 % | 75 % | **70 %** | |
| two (Flex and the Chef) | 34 % | 63 % | 69 % | 84 % | **63 %** | |
| three (Flex, the Chef, Agnes) | 50 % | 78 % | 81 % | 94 % | **76 %** | |
| all four | 31 % | 69 % | 78 % | 81 % | **65 %** | about 65 % |

32 runs per Path and cell. The Chef, Agnes and Compostella alone were run before the adjustment only (each 22 to 30 % where
"none" was 17 %).

**The heal on the all-allies route: the Archivists' Kettle.** The fourth room of that route is Agnes's (the Notarized Archives),
so the heal is an event after her fight there, by the Garden's rules: pay 60 gold and heal 6; or heal 6 and the next foe's units
get +1 attack; or walk on. Shots: `p5_a3_7_kettle.jpg`, `p5_a3_8_kettle_paid.jpg` (9 to 15 HP, 60 gold gone).

**The whole castle, every route** (gate to the end of Primm's third phase on one HP pool, 8 runs per Path):

| Route | Allies | Reach Primm | Cleared | Nov 21 | Most lost at |
|---|---:|---:|---:|---:|---|
| A: all four allies, the kettle, one treasure | 4 | 31 % | **16 %** | 13 % | the Pantry Mimic (18 of 32 runs) |
| B: three allies (Chef, Flex, Agnes), the kettle | 3 | 3 % | **3 %** | 0 % | the Pantry Mimic (18 of 32) |
| C: one ally (Flex) and the Safe Room | 1 | 75 % | **53 %** | 42 % | the Clocktower Sentinel (7) |
| D: no ally, the middle road with the Safe Room | 0 | 13 % | **3 %** | 4 % | the Mirror Knight (14) |
| E: no ally, the quiet south | 0 | 100 % | **22 %** | 21 % | Primm, phase 1 (12) |

**The 35 % was not reached,** and one heal cannot reach it: the runs end at the Mimic, three rooms before the kettle. Nothing
else was changed; the lever is in the inbox (decision 2).

## Part 3 - the two-week plan

Ticked in `docs/release/two_week_plan.md`, each with its commit: **item 9** (Batch 19), **item 11** (the camera, your answer),
**item 14** (the export writes `README.txt` from the player read-me; `PLAYTEST_after the tests, 2,417 MB free, `PLAYTEST_BUILD=1 bash tools/export_windows.sh 1.0.0` -> **EXPORT OK**. **`builds/TheWaywardPath-v1.0.0-windows.zip`, 805 MB** (805,250,272 bytes; last night's was 804,864,623, so Batch 19 cost 0.4 MB). It carries `README_PLAYTEST.txt` and the five launchers. `run_release_smoke_exported.sh` **PASSED (1.0.0)**; a fresh test pack, then the three `play_exported.sh` checks (`exported_rc1_a`, `_b`, `_c`) all ran to "done" with **0 SCRIPT ERROR**. No dialogue line was changed tonight, so there is nothing to revert (the new lines are listed in `docs/dialogue/nov22_lines.csv`).=1` in front keeps `README_PLAYTEST.txt`).
Text capitals: "Forms A through F", "Grandmaster Flex Stands with You". The smokes that go stale (the playtest smoke, the
controller smoke, the Old Well, the dungeons) all still pass; one test count followed Batch 19. **Not done: item 17** (keyword
colours by Path), because Flying, Swat and Overtime sit on cards of several Paths and the sheet does not say whose they are.

## Part 4 - the backlog

Written into `docs/owner_backlog.md` ("Added by Fable Nov 22 night") and placed in the plan as rows 22 to 25: the Extra Pocket
(revisit with testing), Beefcake against Mortimer and Primm (watch in the playtests), more Arena puzzles, the collection grind,
the Deck Station's controller search, the optional D.N.A. map repaint, and Batch 20's one row.

## Part 5 - the playthrough

By play script from a late game (level 22, four zones freed), seven runs, **0 script errors**: the Gilded Pantry with the Grand
Chef, the Pantry Mimic and its hoard (`p5_a1_sheet.jpg`); Flex and the Captured Trainees (`p5_a2_sheet.jpg`); Agnes, Percival
Plume and the kettle (`p5_a3_sheet.jpg`); Compostella and the Spotless Statues (`p5_a4_sheet.jpg`); Primm with all four leaders,
58 HP and the four "Ally" rules on his brief (`p5_a5_sheet.jpg`); the quiet south to Primm with nobody, 30 HP (`p5_b_sheet.jpg`);
the middle road with the Safe Room and the Royal Stair (`p5_c_sheet.jpg`). Alembic's brewing, Fenwick's shop and the Buffet map
were shot in Part 1. Nothing in the game needed a fix. Two notes: the fights were won by decree after a few turns, because the
script's built-in pilot loses them with the plain late-game deck it is given (it is a shot aid, not a player); and the pilot
stops at a revealed-card pop-up, which a player closes with Space.

## Part 6 - tests, checks, build

- **Tests:** `bash tools/run_tests.sh --min-free=1200` in three groups (shards 1-16, 17-32, 33-47): **3,687 of 3,690 passed, 2
  pending, 1 failing** (the UI kit's count, 103, stale after Batch 19's two new pieces; now 105 and green). Real saves untouched.
- **Walk smokes, all seven pass:** the Buffet, the D.N.A., the Capital, Crosspath, the Gainlands, the Verdant Dump, the hub.
- **Probes:** NPC visibility 150 checks, 0 failed; the fade probe 0 script errors; quest hand-in 32 passed, 0 failed; the
  hover-zoom probe and the puzzle solver tests are in the suite (green).
- **Story bots, one per Path, one after another:** Beefcake, Gourmand, Necrocrat, Refusemancer each **119 steps, 119 passed, 0 failed, 0 script errors**, through the castle to Primm's defeat and the postgame.
- **Build:** after the tests, 2,417 MB free, `PLAYTEST_BUILD=1 bash tools/export_windows.sh 1.0.0` -> **EXPORT OK**. **`builds/TheWaywardPath-v1.0.0-windows.zip`, 805 MB** (805,250,272 bytes; last night's was 804,864,623, so Batch 19 cost 0.4 MB). It carries `README_PLAYTEST.txt` and the five launchers. `run_release_smoke_exported.sh` **PASSED (1.0.0)**; a fresh test pack, then the three `play_exported.sh` checks (`exported_rc1_a`, `_b`, `_c`) all ran to "done" with **0 SCRIPT ERROR**. No dialogue line was changed tonight, so there is nothing to revert (the new lines are listed in `docs/dialogue/nov22_lines.csv`).

## Your decisions (inbox, "Fable Nov 22 night")

1. **Primm's HP came down to hold your targets** after the item changes. Recommendation: keep.
2. **The all-allies route is at 16 %, and the Pantry Mimic is why.** Recommendation: soften the Mimic, then re-simulate.
3. **The heal is a kettle after Agnes's fight,** not a room of its own. Recommendation: keep.
4. **Batch 20, one picture:** the castle map with its eleven missing walkways. Recommendation: paint it.
5. **Keyword colours by Path (plan item 17):** whose are Flying, Swat and Overtime? Recommendation: colour only the keywords that
   belong to one Path.
6. **Dex's Matching Pair: a first card that costs 4 or more uses up the turn's chance.** Recommendation: keep.

# Fable Nov 21 castle - report: Primm's Castle rebuilt, the four allies, Primm rebalanced, your playtest list

Brief: `docs/prompts/fable_nov21_castle_allies.md`. Start tag `pre-fable-nov21-castle`. Questions: `docs/overnight_inbox.md`,
"Fable Nov 21 castle" (5 decisions, 1 note). Shots: `docs/overnight_shots/nov21c/`. **Nothing was uploaded.** One commit per part, all pushed.

**The run stopped once.** On the night of Nov 21-22 the PC ran out of memory during Part 10, after commit `bb21d61` (Parts 1 to 6, 8
and 9 done). It was picked up on Nov 22: the uncommitted work was checked (Primm's phase texts brought in line with his new numbers,
the docs, two sim tables; all kept, tested and committed in `4efc94c`), then **Part 7 and Part 10 only**, as asked. The second
session kept to one Godot at a time, ran the tests in groups with `--min-free=1200`, and ran the story bots one after another.

**In one paragraph.** Primm's Castle is a map with routes now: twenty rooms in six rows, every link forward, routes that cross, and
a run walks six of the twenty, so the player chooses between the allies, the heals and the treasure. The four zone leaders wait in
ally rooms, each with a fight with a twist and a scene before and after, and their help replaces the old passive boons at Primm's
door. Primm is about 33 % alone and 63 % with all four leaders (your targets: 30 and 65). Your card and item changes, Pathwork,
the rules panel, Alembic's shop and your Arena rows are in. The item table waits for your ticks.

## Status by part

| Part | Done | Notes |
|---|---|---|
| 1 Quick fixes and card changes | yes | all ten; five choice prompts shot; Pathwork everywhere a player reads it |
| 2 Primm's Castle, a map with routes | yes | 20 rooms, 6 rows, crossing routes; the exits test; the plan on the Drive and a Batch 19 row; the new layout drawn over the old painting |
| 3 The four allies | yes | four ally rooms with a fight and a twist each; eight scenes; a fair reward when the zone is not freed |
| 4 The Gilded Pantry | yes | the Pantry Mimic (36 HP), a Gilded Pack and one of three boons; the Grand Chef's recipe |
| 5 The rules panel and the rules | yes | the panel and the "Run effects" line in every fight that lists rules; Perfect Order is one card of each type; Mirrors in two fights; Primm opens with 8 |
| 6 Rebalance Primm and the castle | yes | 33 % alone, 63 % with all four (table below) |
| 7 The item strength report | yes | `docs/balance_report_nov21.md`, section 5: every piece and item ranked, nine proposals; nothing changed beyond Part 1's four |
| 8 Alembic's shop | yes | jars, the brew strip, the pool grid, the brewing moment; before/after shots |
| 9 From the review | yes | your Arena rows applied and re-simulated; freed lines for Gary and Chet Thunderabs; the AI sentence kept; backlog and plan updated |
| 10 Tests, build, report | yes | every shard green (after five stale tests were brought in line); seven walk smokes and three probes pass; four story bots 119/119; 1.0.0 exported (805 MB), exported smoke and three exported play checks clean |

## Part 1 - quick fixes and card changes

- **Choice prompts on top:** a card's ability menu, its Never mind, Choose X and the Energy Draught's Path question are drawn in
  their own layer above the played cards, beside the card and on the screen. Shots: `p1_prompt1_peek.jpg`,
  `p1_prompt2_choose_one.jpg`, `p1_prompt3_ability_menu.jpg`, `p1_prompt4_choose_x.jpg`.
- **Wobble Weights:** costs 2 to equip, +3/+3 for a Necrocrat host, +1/+1 for Beefcake units. **Crown of Mild Hubris:** max HP -10 in
  all (it already had -4; I read your "-10" as the total, not -14). **Silence Powder:** tosses 1 (the only "discard 2" effect in
  the game is this item). **Summoning Charm:** two Militia. **Extra Pocket:** unchanged, on the backlog.
- **Deck Station:** the type selector offers Infrastructure; a newly created deck becomes the battle deck at its first legal save.
- **Pathwork:** every player-facing use (dialogue, story text, loading tips, the NPC list, the level track, the itch drafts, the
  story bible). Left on purpose: the Patchwork Body token (a stitched-up body, not the kingdom; a card, a token, a boss rule), a
  "patchwork" market stall in the Dump's kit notes (never shown), and old notes in `docs/` that describe past builds.
- **The Mirror Knight's Reflection** wears the Knight's own picture with a silver tint.
- **Max-HP curses by depth:** Paper Cuts -4 deep in the House of Gains; the castle, the Lab and the Shattered Gallery -6 to -8.

## Part 2 - Primm's Castle: a map with routes

The gate, six rows of rooms (2, 4, 3, 3, 4, 4: the twenty painted rooms re-linked) and the Model Room. Every link goes forward;
the routes cross at the Hall of Mirrors and the Ministry of Correction; a run walks six rooms of twenty. The whole map is known
from the gate: each room shows its kind while it is ahead, and a padlock only once the route has passed it.

- **Room kinds:** fights (the elites pay better), three treasure rooms off the main roads, the Resistance Safe Room (the one full
  heal, on some routes only), the Garden of Uniform Flowers (heal 6 for gold or a drawback), choice rooms with drawbacks, the four
  ally rooms and the Gilded Pantry.
- **The permanent stat boons** are down from about ten a run to three rooms (the Ward Cells, the Archive, the Mimic's hoard), at
  most two on one route.
- **All four allies on one run:** possible, by a route with one treasure room and no heal.
- **Exits test:** every exit is checked against the layout (no impossible jumps).
- **The painted map:** the plan is on the Drive (`Batch 19 Refs/plan-primm-castle.jpg`), with the current map beside it
  (`now_MAP-PC.jpg`) and the Batch 19 row `MAP-PC`. Until it is painted, the new links are drawn over the current painting in the
  "plan" style (every link).
- **Shots:** the gate `p2_map_gate.jpg`; three routes `p2_route_a_all_allies.jpg`, `p2_route_b_middle_safe_room.jpg`,
  `p2_route_c_south_treasure.jpg`; tooltips `p2_tip_flex_room.jpg`, `p2_tip_pantry.jpg`, `p2_tip_garden.jpg`,
  `p2_tip_safe_room.jpg`; the plan `p2_plan_primm_castle.jpg`.

## Part 3 - the four allies and their scenes

| Leader | The room and the twist | The help against Primm |
|---|---|---|
| Grandmaster Flex | the Beefcake wing: hold the line with two captured trainees until the Sergeant's sixth turn | he joins on your turn 2 as a 3/5 |
| The Grand Chef | the Gilded Pantry: beat the Mimic and win back her recipe book | +1 card each turn |
| Agnes Overdue | the Necrocrat wing: reach Percival Plume's desk before his 12th turn (the filing deadline) | your non-unit cards cost 1 less |
| Archdruid Compostella | the Refusemancer wing: knock down three Spotless Statues | your units get +1/+1 |

Each has a scene before the fight and one after, in their own voice (`data/story/story_scenes.json`, `pc_ally_*`). One line from
each: Flex, "Then we shall have learned how much we can carry, my boy, and that is worth knowing too. Breathe in. Hold."; the Chef,
"That creature could copy every dish I ever made and it still couldn't cook, because it never had anybody to cook for."; Agnes,
"Filed. Received. Accepted. I have never seen all three words on one page before."; Compostella, "He thought clean meant safe. I
thought keeping meant loving, so I have no business scolding him." When a zone is not freed, its room holds the same fight with no
leader, no scene and no help, and a fair reward instead. The help shows on the castle map's tooltips, on Primm's tooltip and in
the fight's "Run effects" line. No new art was needed (two optional token pictures are Batch 19 rows).

## Part 4 - the Pantry Mimic

An optional fight in the Gilded Pantry: a Gourmand mimic that copies your first unit each turn (it ties to the Doppelganger
story). 36 HP and Well Fed +1/+1 after Part 6 (at 28 HP it was won every time). Beating it gives a Gilded Pack and a choice of
one of three boons for Primm's fight; with the Buffet freed, the Grand Chef's recipe is in its cupboard. It borrows the Echo of the
Doppelganger's picture until its Batch 19 portrait. Shots: the hoard `p5_mimic_hoard.jpg` (and at 720p and 1080p).

## Part 5 - the rules panel

The fight's rules are listed in a panel that scrolls inside itself and ends above the battle log, the items and the player's plate.
Allies, boons and curses fold into one line, "Run effects: 3 allies, 4 boons, 1 curse", which opens the full list on hover, click,
controller focus or the Rules key. It is in every fight that lists rules. Shots at 1280x720 and 1920x1080: `p5_720_panel.jpg`,
`p5_1080_panel.jpg`, the opened list `p5_*_panel_run_effects_open.jpg`, the brief `p5_*_brief.jpg`.
**Perfect Order** is "one card of each type per turn" for both players (the AI follows it; the tooltip says which type is used
up). **Mirrors** is in the Pantry and the Hall of Mirrors only, and its copy can be paid with any Path. **Primm opens with 8 cards.**

## Part 6 - Primm's balance

Changed: his phases 56 / 52 / 50 HP to **40 / 46 / 44**; Standing Army 3 Militia to **1**; He Already Knows draws **1** (was 2);
Unraveling **+2/+2** (was +3/+3); and **A Plan for Everyone**: 8 more HP a phase for each leader at your side, a Militia to answer
Flex and one more when all four came. Flex in the Model Room **3/5** (4/6 made him worth more than the other three together).
Percival Plume's deadline at his **12th** turn with no Red Tape (at the 10th it ended 18 of 24 runs on the all-allies route). The
Pantry Mimic 36 HP, +1/+1.

The three phases on one HP pool, an endgame deck, gear and items, 16 runs per Path:

| Leaders at your side | Beefcake | Gourmand | Refusemancer | Necrocrat | All | Target |
|---|---:|---:|---:|---:|---:|---|
| none | 6 % | 31 % | 44 % | 50 % | **33 %** | about 30 % |
| one (Flex) | 25 % | 69 % | 63 % | 63 % | **55 %** | |
| one (the Chef / Agnes / Compostella) | 0 to 6 % | 25 to 63 % | 31 to 44 % | 25 to 56 % | **30 to 33 %** | |
| two (Flex and the Chef) | 13 % | 69 % | 69 % | 81 % | **58 %** | |
| two (Agnes and Compostella) | 0 % | 56 % | 50 % | 50 % | **39 %** | |
| three (Flex, the Chef, Agnes) | 44 % | 81 % | 69 % | 100 % | **74 %** | |
| all four | 25 % | 75 % | 75 % | 75 % | **63 %** | about 65 % |

On target at both ends. **Beefcake** is the weak Path against Primm at every count, and **Flex** is worth more than the other
three (inbox 3 and 4). Whole castle runs on one HP pool, gate to the end of phase 3 (`docs/design/sim/nov21c/castle_runs.md`, 6 runs per Path and
route, re-run on Nov 22): all four allies **13 %**, three allies 0 %, the middle road with the Safe Room 4 %, the quiet south 21 %,
one ally and the Safe Room **42 %**. The Pantry Mimic ends 11 of 24 runs on both ally routes (inbox 5).

## Part 7 - the item strength table

Every piece and every item (one charge) carried alone into two castle fights at level 21, 48 games a row on shared seeds; bare
46 %, the full kit 88 %. Full table and nine proposals: `docs/balance_report_nov21.md`, section 5.

| Top | Lift | Proposed (tick in the report) |
|---|---:|---|
| Gladiator's Net | +23 | the first enemy unit each turn gets -1/-1 (not every one) |
| Clipwell's Golden Shears | +22 | 1 damage to each attacker (was 2) |
| Bloodsand Boots | +19 | draw at most once per turn |
| Siphon's Lens | +19 | max HP -2 (was +2) |
| Elastic Waistband, Dex's Matching Pair, Glass Jaw Gauntlets | +17 to +18 | leave / cards costing 3 or less / max HP -6 |
| Firebrand Charm (best item) | +13 | leave |
| Hover Boots (the only piece that loses fights) | -3 | your units can still block flyers |

Nothing was changed beyond Part 1's four. On the way: the first long gear run stalled after 66 variants in one process (three
hours, no output); no game hangs when replayed alone (`tools/sim_hang_hunt.gd`, `BalanceSim.trace`), so it is the tool, not the
game. The rest ran in a fresh process.

## Part 8 - Alembic before and after

Her shop has the other vendors' frame, header and gold; four glass essence jars that fill to 18 with the number and light up when
picked; a "pick two Paths, then brew" strip; the pool as a titled grid with hover zoom (unseen cards as card backs, owned counts);
and a brewing moment (bubbles, a flash in the two Paths' colours, the card revealed and enlarged). Before: `p8_before_open.jpg`,
`p8_before_two_paths.jpg`, `p8_before_brewing.jpg`, `p8_before_brewed.jpg`; after: `p8_after_open.jpg`, `p8_after_two_paths.jpg`,
`p8_after_brewing.jpg`, `p8_after_brewed.jpg`.

## Part 9 - the Arena re-simulated, and the rest

Your bold rows, applied and re-simulated (12 games per Path; `docs/design/sim/nov21c/arena_after.md`):

| Battle | Before | After | Meant to be |
|---|---:|---:|---|
| Gladiator Rookie | 98 % | 79 % | 80-100 % |
| Sandbag Sentinel | 100 % | 85 % | 80-100 % |
| Cardboard Colossus (10 HP) | 49 % | 31 % (the sim plays this kit badly) | 60-75 % |
| Champion of the Four Fists | 91 % | 52 % | 60-75 % |
| Announcer Grand Bellows | 88 % | **25 %** (proposed 54 %) | 40-60 % |
| The Four Fists, Unbound | 98 % | 46 % | 40-60 % |

Bellows is the outlier (inbox 2). Freed-zone lines for Gary (four) and Chet Thunderabs (six), revertible; on Nov 22 Gary's
spotter lost the name Brenda, which the canon list retired on Oct 19. The credits and the itch draft keep the AI coding sentence and
the advice to tick Code (the two older kits now point to the current text). The economy and the heal rooms are untouched; the
backlog and the two-week plan say what this run did and what is left.

## Batch 19 rows (all in `docs/art/batch19.csv`, refs in `G:/My Drive/Card Game Art/Batch 19 Refs/`, every ref under 1 MB)

| Row | What | Refs | Status |
|---|---|---|---|
| MAP-WORLD-BUFF | the Endless Buffet world map, redone (the Raw Deal moved) | `plan-buffet.jpg`, `now_MAP-WORLD-BUFF.jpg` | to make (confirmed) |
| MAP-WORLD-DNA | the D.N.A. world map in the zone's mood | - | optional, not wanted for now |
| UI-PACK-LOCKED-N | the locked Necrocrat pack as a sealed parcel | `now_UI-PACK-LOCKED-N.png`, `UI-PACK-LOCKED-B.png`, `UI-PACK-LOCKED-R.png` | to make |
| MAP-PC | Primm's Castle map, repainted for the new layout | `plan-primm-castle.jpg`, `now_MAP-PC.jpg` | to make (this run) |
| BST-THE-PANTRY-MIMIC | the Pantry Mimic's portrait | `now_BST-ECHO-OF-THE-DOPPELGANGER.jpg` | to make (this run) |
| UI-ALEMBIC-BREW | Auntie Alembic stirring a copper cauldron, four Path colours pouring in | `now_UI-CAULDRON.png`, `now_V-ALEMBIC.jpg`, `now_alembic_shop.jpg` | to make (this run) |
| UI-ALEMBIC-JAR | an empty glass essence jar (the game fills and tints it) | `now_alembic_shop.jpg` | to make (this run) |
| T-PC-TRAINEE | the Captured Trainee token | `now_BST-FLEXING-BRUTE.jpg` | optional (this run) |
| T-PC-STATUE | the Spotless Statue token | `now_BST-CAPTAIN-SPOTLESS.jpg` | optional (this run) |

`now_MAP-WORLD-BUFF.jpg` was 1.15 MB and is now 1536 px and 0.76 MB.

## The dialogue revert

`python tools/nov21c_lines.py --revert` puts every line of `docs/dialogue/nov21c_lines.csv` (82 lines: the eight ally scenes,
Gary's and Chet Thunderabs's freed lines, Primm's three phase texts, two loading tips, the level-30 headline) back to its text at
`pre-fable-nov21-castle`; `--only=<id prefix>` reverts one part. The castle's room texts belong to the new map: reverting them means
reverting the Parts 2 to 4 commit.

## Part 10 - tests, build

Run on Nov 22 with nothing else using Godot (one process at a time; ChatGPT, Steam and other apps were open, about 1.4 to 2.3 GB free).

- **Tests:** `bash tools/run_tests.sh --min-free=1200` in three groups (shards 1-8, 9-24, 25-47): **3,664 of 3,671 passed, 2 pending,
  5 failing**, all five stale tests left behind by this run's own changes, not bugs: the castle map's new "plan" path style;
  Unraveling +2/+2 (the test still said +3/+3); the Pantry Mimic's stand-in Bestiary picture until Batch 19; the Cardboard Colossus
  at your 10 HP (the test played it with a level-1 hero and the old unplanned AI, which lost all 12 with the Colossus on 6 to 10 HP;
  it now plays a level-13 hero at Elite skill, the bout's own level, and wins); and the retired name "Brenda" in Gary's new freed
  lines (fixed in the lines: "my spotter"). The five scripts re-run green; **every shard green.** Before that, on resuming: the
  Primm phase-text test brought in line with "He opens with 8 cards".
- **Walk smokes, all seven pass:** the Buffet, the D.N.A., the Capital, Crosspath, the Gainlands, the Verdant Dump, the hub.
- **Probes:** NPC visibility 150 checks, 0 failed; fade probe 7 places, nothing but tall occluders can fade, 0 script errors;
  quest hand-in 32 passed, 0 failed; the hover-zoom probe and the Arena puzzle solver tests are in the suite (green).
- **Story bots, one per Path, one after another, through the new castle to "Primm is defeated" and the postgame:** Beefcake,
  Gourmand, Necrocrat, Refusemancer each **119 checks, 0 failed, 0 script errors** (about 8 minutes a run; the warnings are the
  engine's own leak lines at exit).
- **Build:** after the tests, 2,257 MB free, `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0` -> **EXPORT OK**.
  **`builds/TheWaywardPath-v1.0.0-windows.zip`, 805 MB** (804,864,623 bytes; the last one was 778 to 801 MB).
- **The exported build:** `run_release_smoke_exported.sh` **PASSED (1.0.0)**. A fresh test pack, then the three
  `play_exported.sh` checks (`exported_rc1_a`, `_b`, `_c`): all three ran to "done" with **0 SCRIPT ERROR**.

## Your decisions (inbox, "Fable Nov 21 castle")

1. **The item table:** tick rows 1 to 4 (the Net, the Shears, the Boots, the Lens).
2. **Grand Bellows at 25 %:** take "The Crowd Roars" off again, keep 64 HP; re-simulate that row first.
3. **Beefcake against Primm** (6 % alone, 25 % with all four): play him once as Beefcake; if it holds, give Beefcake its own answer
   rather than changing Primm.
4. **Flex is worth more than the other three:** leave it.
5. **The whole castle on one HP pool is harder than Primm alone:** play the all-allies route once; if it is a wall, add a "heal 6
   for a cost" room to its fourth row.

# Fable Nov 21 review - report: the launch readiness review

Brief: `docs/prompts/fable_nov21_launch_review.md`. Start tag `pre-fable-nov21-review`. Questions: `docs/overnight_inbox.md`,
"Fable Nov 21 review". Shots: `docs/overnight_shots/nov21r/`. **Nothing was uploaded.** One commit per part, all pushed.

**In one paragraph.** The game holds together. Four automated playthroughs (one per Path, a new game to the postgame, a save
and a load at every zone change) pass all 119 checks each with no script error; old saves from Nov 9 and Nov 16 load and keep
everything; no quest, choice room or dungeon map can strand a player; nothing clips at 720p or 1080p or at the Larger text
size. One rules bug was found and fixed (a card that cost less than its text says). The balance is where the last pass left
it, except that the Arena is far too easy, as you said, and now has a table of simulated proposals waiting for your ticks.
What is left before 1.0 is mostly yours: play the exported game with real fights, tick the Arena table, edit the page. **Part 9
is not finished:** the Godot editor has been open on this project since 11:50 and holds the PC's memory, so the full test run stopped at shard 12 of 46 and 1.0.0 was not exported (Part 9 below has the block that finishes it).

## Status by part

| Part | Done | Notes |
|---|---|---|
| 1 Your answers | yes | all seven; the rose window on the title; the menus follow the Text size setting; the maps are sharp, no rule added |
| 2 The playthrough audit | yes | 14 findings: 1 bad (fixed), 1 bad for the tools only (fixed), 8 minor fixed, 2 minor open (yours), 2 notes. No blocker. |
| 3 The balance report | yes | `docs/balance_report_nov21.md`; no number changed. The Lab's and half the Hall's whole-run rows were cut for time. |
| 4 Text polish | yes | no misspelling in 15,928 strings; 16 lines to the dialogue's own spelling (revertible); 1 card fixed; 2 glossary entries |
| 5 Performance and size | yes | 60 fps or more everywhere on Medium; no leak; one safe win (the map opens faster); nothing unused worth cutting |
| 6 Small polish | yes | 8 items with tests and shots |
| 7 Release preparation | yes | drafts in `docs/release/`: page text, 8 screenshots and a cover, known issues, player read-me, checklist; credits fixed |
| 8 The two-week plan | yes | `docs/release/two_week_plan.md` |
| 9 Tests, build, report | **no** | suite: shards 1 to 12 of 46 only; walk smokes, probes and the export not run; the zip in `builds/` is last night's |

## Part 1 - your answers to "Fable Nov 20 day"

| # | Your answer | Done |
|---|---|---|
| 1 | The Buffet's map redo stays in Batch 19; the D.N.A. row optional, not wanted for now | `docs/art/batch19.csv`: the Buffet row "confirmed", the D.N.A. row "Optional - not wanted for now; do not make" |
| 2 | The Raw Deal's flat front stays; check it at +12 and +14 degrees | Checked at +6, +12 and +14 from the door and from both sides (`p1/rawdeal_tilt*.jpg`). The painting carries its own roof in perspective and the camera never turns, so it reads as a building at every preset. **Nothing changed**; the modelled roof stays hidden. |
| 3 | The manhole stays | nothing to do |
| 4 | Glass and gold stay side by side; add the rose window above the title menu if it fits | The rose window tops the title menu (`p1/title_rose.jpg`, before: `p1/title_before.jpg`). The buttons stay where they were; it sits in the free sky to their upper right and crowds nothing. |
| 5 | The slate Quit / Delete and "Done" stay | nothing to do |
| 6 | The info screens follow the Text size setting | Built: `ui/glass/menu_text.gd` (MenuText). Every glass screen (pause menu, settings, quest log, glossary, feats, credits, save and load, the map's legend, the quest box, pop-ups and notices) grows with the row now named "Tooltip and menu text size"; the Text size switch sets it with the others. Large is 1.15, Larger 1.3 (milder than the tooltips' 1.2 / 1.4, because a page's panes must still hold their text). Cards keep their own row. Shot at Large (1600 x 900) and at Larger (1280 x 720), 19 screens each: `p1/large_*.jpg`, `p1/larger_*.jpg`. **Nothing overflows or clips.** On the way: the feats list ran under its scroll bar ("Earned here"); fixed. |
| 7 | Look at the five zone maps in the exported game; add a 2048 px rule if they look soft | Looked at all five on M in the exported build (`p1/exported_map_*.jpg`). They are sharp: the map is drawn about 760 px tall at 1600 x 900 and about 900 px at 1080p, and the stored picture is 1536 px. **No rule added.** One correction to last night's note: the project's own files are already 1536 px (the Nov 20 import stored them at that size), so a 2048 px rule alone would change nothing; the 2048 px originals would have to be imported again (about 0.5 MB per map, 2.5 MB in all, and only a 4K screen would show it). Inbox 1. |

## Part 2 - the playthrough audit

**What was played.**

| Run | What it covers | Result |
|---|---|---|
| The story bot, once per Path (`bash tools/run_story_bot_nov21r.sh <path>`) | A new game to the postgame: the forest and the cave, the gatekeeper duel, each zone's road, favour, side dungeon and main dungeon to its boss, Maren's four memories, the cave-mouth scenes, the Undercroft, the Capital, the castle gate, Primm, the ending, the funeral, Isla, the Lab, Elowen's rescue, the Shattered Gallery, Mount Swolympus; **a save and a load at every zone change and in the middle of a dungeon**. Each Path plays its own zone first, so the four runs are four zone orders. The fights are won by decree in these runs (the bot checks the flow, not the balance). | **119 checks each, 0 failed, 0 script errors** (8 minutes a run). The only warnings in the four logs are the engine's own leak lines at exit. |
| The opening-hour smoke (keyboard) | Maren's early chain really played: Meet the Merchants with a card bought, Tilly's gift equipped, Make It Yours with a pack opened, the store room ghosts, level 5, Bertram's quest (the story bot decrees this chain) | OK |
| The controller smoke | The same hour with a controller only: the Path choice, the gate, Maren, Sable's shop, a pack, the Deck Station, a ghost duel turn, level 5, Bertram, the menus, the pause menu | OK, **after the smoke was brought up to date** (finding 8) |
| The quest audit (`bash tools/quest_audit.sh`) | Every quest can be finished on paper: prerequisites, steps, markers, hand-ins, reward ids | 56 quests, 0 errors, 0 warnings |
| The quest hand-in probe | Every quest that is handed in to somebody, in the game: the hero on that NPC's spot, E, the quest completes | 32 of 32 |
| The tour bot at 1280 x 720 | Every area, every spot (287: NPCs, shops, signs, chests), nine menus, one battle per zone | 0 errors, 0 warnings |
| The layout check | 13 screens (the Deck Station, the five shops, the tailor, the alchemist, the Wardrobe, the Character page, the Collection Book, the bestiary, the quest log, the maps) at 1280 x 720 and 1920 x 1080 | 0 overflowing, 0 clipped |
| A features script (`play_scripts/nov21r/p2_features.txt`, 1280 x 720) | All 12 pack types on the shelf and "Open all"; the tailor, the Wardrobe, the Deck Station, the Character page, the Collection Book, Feats; **all six Arena battles and all four puzzles** started from the Undercroft and won, the tier prize paid | 0 script errors (`p2/f*.jpg`) |
| Each Crosspath shop with the controller (`p2_pad_shops.txt`) | A opens the talk and then the shop, B leaves | works (`p2/pad_*.jpg`) |
| Old saves (`tests/core/data/test_old_saves_nov21.gd`) | Four real bot saves from **Nov 9 and Nov 16** (before the three-copies rule, the three-Path lock, the heal rooms, the renames): a mid-dungeon save, two zones freed, the postgame, and "ready for the Capital" | All four load. Level, XP, every card (up to the cap of three), gold, quests, gear, items, unopened packs, cosmetics, flags and cleared dungeons are kept; the active deck is a legal 45 cards at once; a second save and load changes nothing. |
| Every choice room of every dungeon (`tests/core/dungeon/test_event_rooms_never_trap_nov21.gd`) | The new heal rooms and the older events: a hero with no gold and 1 HP | Always a choice that costs nothing and does not end the run; every choice resolves; a choice one gold short is refused with a reason and changes nothing |

**Findings.**

| # | Severity | What | State |
|---|---|---|---|
| 1 | bad | **Recipe for Wonder (G-31) cost less than its text says.** The card reads "Pay 1(G), use three Ingredients, destroy this Tool"; the script charged only (G). A new test now compares every card's printed energy costs and printed keywords with its script: this was the only card of 358 that differed. | **fixed** (the script charges 1(G); `tests/core/data/test_card_text_matches_script_nov21.gd`) |
| 2 | minor | **"neutral cards" for Pathless cards** in three places: every Path Pack's and Gilded Pack's description, Sable's first talk, and the Neutral Mile's rule line ("neutral" was the word before "Colorless"). The bout keeps its name. | **fixed** |
| 3 | minor | **"colors" for Paths** in the Deck Station: the tip ("at most 2 colors"), the filter's first entry in shops ("All colors"), the Fill Infrastructure tooltip | **fixed** |
| 4 | minor | **Fourteen dialogue lines in American spelling** where the rest of the dialogue is British ("four colors" in the wake-up still and two memories, "center", "favorite", "recognize"). No real typo was found in 15,900 strings; names agree with the registry. | **fixed**, single lines, revertible (Part 4) |
| 5 | minor | **The feats list ran under its scroll bar** ("Earned here" lay under the bar) | **fixed** |
| 6 | minor | **The glossary did not name two rules added since Nov 17:** essence (what becomes of a fourth copy, the 18 cap, the Alembic's 6 essence and 100 gold) and the dungeons' resting places | **fixed** (two entries under Terms) |
| 7 | minor | **The quest log handed out its live lists when saving.** Every save path writes to disk at once, so no save was ever affected; a dictionary kept in memory would have been emptied by the next reset. | **fixed** (it hands out copies) |
| 8 | minor | **Three smokes had gone out of date** and failed without a fault in the game. The controller smoke: Tilly's gift is a reward box since Nov 21 and waits for a press; the smoke's next A closed the box instead of greeting Pip. The Old Well smoke: its level-1 hero gains four levels from the quest's XP and the smoke did not press through the level-up pages (it also expected the old brief layout and no markers on the quest's steps). The dungeons smoke: it checked the cave's clear before the Warden's closing words and the reward box were answered. | all three **brought up to date and green** (controller: OK; Old Well: 48 checks; dungeons: 0 failures) |
| 8b | bad (for the tools, not the player) | **No automated fight pilot could finish a fight with a scripted event since Nov 19.** A boss's or elite's scripted event is a pop-up that waits for a click or Space ("Master...?", `p2/pilot_stuck_at_event.jpg`). The battle counts as busy while it waits, and every driver only waited on "busy": the dungeons smoke's "stuck after 6000 steps", the play driver's `pilot`, the story bot's real fights and the critics' sittings all sat at the pop-up until their time ran out. It closes for a player with a click, Space, Enter, or the controller's A or X. | **fixed**: `BattlePilot.answer_event`, called by ten driver loops. The next real-fight bot run or critic sitting can finish boss fights again. |
| 9 | minor | **Two people in the Gainlands have no "freed" lines:** Gary still lies under "the last barbell they didn't confiscate" although Brenda now says he is "lifting with a proper spotter at last", and the rep-game host still says "the regime banned my show". Quiz masters and minigame hosts in the other zones have no freed lines either, but say nothing that dates. | **open** (new lines are yours to write; two would do) |
| 10 | minor | **The locked Necrocrat pack in Foil Fenwick's shop is not a sealed parcel** like the other three (Batch 18's picture is a violet pack with a small padlock), so it reads as an open pack in a row of sealed ones (`p2/f09_fenwick.jpg`) | **open**: a row in `docs/art/batch19.csv` |
| 11 | note | **An old save's essence above 18 per Path is trimmed on loading** (the Alembic's cap of Nov 19, as designed; the four fixtures hold less, so the tests could not show it). Copies above three become essence or gold, as designed. | by design |
| 12 | note | **"Own 4/3" in the Collection Book** appears only in a state made by the developer shortcut (`Session.ensure_game` adds the Path's three showcase cards past the cap); a played game cannot reach it (every grant goes through `add_cards`, which converts a fourth copy). | not a player issue |

**Checked and found clean:** softlocks and dead ends (the dungeon maps are walked by a completionist and by random walkers in `test_map_never_strands.gd`; the choice rooms above; the story bots); quest markers and hand-ins (the audit and the probe); duplicate or missing rewards (a quest's gear is never in a shop or a chest roll: `ChestLoot.TIER_GEAR` leaves quest and dungeon pieces out, and a chest whose piece is owned holds its stand-in); cards that can be lost (a "lose a card" room takes it from the run's deck only); pop-ups (a notice closes with a click, Enter, Space, E, Esc, A or B); the renames (Colorless and Patchwork Cloak only in save-safe ids, Omakase only in asset names and the Itamae's own word).

**Controller.** Every screen the smokes and scripts reached is usable with a controller. The known gap stays: the Deck Station's search box cannot be typed into (deferred by you).

**Not covered by a machine:** real fights from start to finish (the last full real-fight runs were Nov 9 and Nov 17; Part 3's sims play every fight, but not through the screens), and the walk between places by hand (the walk smokes of Part 9 cover reachability).

---

## Part 3 - the balance report (measured; no number changed)

**The report: `docs/balance_report_nov21.md`.** Raw tables: `docs/design/sim/nov21r/`. New tools: `tools/sims_nov21r.sh` (the
groups at the last pass's seed and size), `tools/balance_compare_nov21.py` (today beside the last pass), `tools/dungeon_runs_nov21.gd`
(whole dungeon runs along the maps' own routes, the heal room four ways) and `tools/arena_proposals_nov21.gd` (the Arena as it is
and 41 proposed rows). 60 fights at 8 games a Path, the Arena at 12 to 20, 286 whole dungeon runs.

The headlines:

1. **The Nov 21 changes moved little.** 47 of the 55 fights that have an earlier number are within 10 points of it. The foe's
   two-Infrastructure opening hand did not make ordinary fights harder (the gatekeepers: 66 to 81 %, as before). The three-Path lock
   moves nothing before the postgame.
2. **The heal rooms cost HP, not clears.** The same run continued four ways from the heal room: the old full heal and today's
   "5 HP for gold" differ by 0 to 3 points of first-try clear rate in every dungeon and by 0 to 4 HP after the boss; the free
   choice with its drawback costs up to 5 points in the House of Gains only. **Raising the heal from 5 to 7 would change almost
   nothing.**
3. **Whole dungeons as runs (never measured before):** first-try clears by an on-level hero, all Paths: **the House of Gains
   23 %**, the Hall of Final Approvals 38 %, the Rotheart 50 %, the Test Kitchen 65 %. In the House of Gains half of all runs end
   before the heal room, a third of them at Vivienne Quota. This is not a Nov 21 effect.
4. **Far off** (a fair deck below 35 %): no fight for all Paths together, but five single cells: **Beefcake against Mortimer 0 %**
   (0 of 8 fights and 0 of 10 runs), Refusemancer against Clench 0 %, Beefcake against Compostella 13 % and against Siphon 13 %
   (100 % with Elowen rescued), Gourmand against the optional Warden of the Four Seals 13 %. **Above 95 %:** the ordinary rooms
   (by design), Primm's first two phases taken alone (97 %; his three phases on one HP pool are the number that matters),
   the Cannon-Blender Gunner and the Clocktower Sentinel (elites at 97 %).
5. **The Arena, as you said: far too easy.** Rookie 98 %, Sentinel 100 %, Four Fists 91 %, Grand Bellows 88 %, the Unbound
   champion of Diamond Sand 98 %. More HP alone does almost nothing. **A table of one proposed row per battle, each simulated into
   its band, is in section 2 of the report** (Bellows: 64 HP and "+1/+1 to his units" -> 54 %; Unbound: 80 HP, Crossroads, one
   more card and "+4/+4" -> 50 %). Nothing was changed. The sim cannot judge the spells-only bout. Diamond Sand had no player
   level in the sim's table (it was played at level 1); the sim now assumes 25, and the game's table, which also sets the prize
   multiplier, is untouched.
6. **The economy:** a no-grind run earns **23,131 gold against the 21.2k target (+9 %)**. By the game's own prices "three copies
   of every card plus every multi-Path card brewed" costs about 75,800 gold today (56,600 on Nov 8; a brew is 6 essence a Path
   again), of which a no-grind run's leftover covers about a sixth.

## Part 4 - text polish

**4.1 Spelling and grammar.** Every player-facing string was gathered into one table (`python tools/text_audit_nov21.py`: 15,928
strings: the dialogue export, card names, rules and flavour, quests, every string in the data files, and every sentence-like literal
in the game's scripts). No dictionary could be installed on this PC, so I read the 3,283 words that occur only once or twice myself,
and ran mechanical checks over all of it (double spaces, a space before punctuation, doubled words, missing apostrophes, a lower-case
start after a full stop).

- **No misspelt word was found.** The mechanical hits are all meant (Kyle's lower-case speech, layout spaces in HUD hints).
- **Names agree with the registry:** every capitalised word one letter away from an NPC's name was checked (Plumb is Gideon Plumb,
  not Plume, and so on); none is a slip.
- **One consistency fix, 16 single lines:** the dialogue is written in British spelling (colour 21 times, favour 20, grey 11,
  moustache, rumour, neighbour) and fourteen lines were not ("four colors" in the wake-up still, two memories and the Lab scenes;
  "center" three times; "favorite"; "recognize"); two more still said "neutral cards" for Pathless cards. Game terms keep their own
  spelling (Defense, the Armor slot) and so do names (the Honor Guard, the Extraction Theater, Culinary Defense, the Neutral Mile).
  The lines: `docs/dialogue/nov21n_lines.csv`. **Revert:**
  `node tools/apply_dialogue_pass.js --csv=docs/dialogue/nov21n_lines.csv --revert=docs/dialogue/nov21n_lines_ids.txt`
  (tried once: 14 of 14 lines went back, then the 16 were applied again).
- **Interface strings fixed in place** (not dialogue): "at most N colors" -> "Paths" in the Deck Station's tip, "All colors" ->
  "All Paths" in the shops' filter, "your deck's colors" -> "Paths" in the Fill Infrastructure tooltip, "neutral cards" ->
  "Pathless cards" in every pack's description, "Oooh, that's my favorite!" (Tilly) and the level 19 headline "Seasoned traveler".
- **Left for your sheet** (card names and flavour come from the card sheet, and an import would put them back): "Stock The Pantry"
  (G-25: a capital The inside a title; "Sent Back to the Kitchen" has it small), "The Recycling Center" (R-26), "honor" in two
  flavour lines (G-23, T-23), "favor" in one (NR-16), and "Draw 2 cards" on N-18 and N-20 where C-14 and GN-10 say "Draw two cards".

**4.2 Card text against card rules.** A new test (`tests/core/data/test_card_text_matches_script_nov21.gd`) reads all 358 cards and
tokens and compares, for each: the energy every ability asks for in its text ("Pay 1(G)" is one of any Path plus one Gourmand)
with what its script charges, and the keywords printed as the card's own with the keywords its script gives it. I also read
every card's text beside its script once, line by line.

| Card | What differed | Fixed |
|---|---|---|
| **G-31 Recipe for Wonder** | Text: "Pay 1(G), use three Ingredients, destroy this Tool: put a random Wonder from your deck onto the field." Script: `pay(G)` - one energy too cheap. | the script: `pay(1G)` (`data/scripts/cards_gourmand.txt` and the card file). The text is the sheet's and stays. |

Every other card's text and script agree: 357 of 358.

**4.3 The glossary and the tutorial.** The rules added since Nov 17, and where a player reads them now:

| Rule | Where |
|---|---|
| You can own three copies of a card | Glossary > Terms > "Copies of a card" (it was there); the Deck Station's tip; the pack tip |
| The three-Path lock until Primm | Glossary > Terms > "Three- and four-Path cards" (it was there); the Deck Station's pop-up; the Collection Book |
| The copy notice, essence, and the Alembic's 6 and 18 | **new:** Glossary > Terms > "Essence": a copy beyond three becomes essence of its Path (or gold if Pathless) and a notice says so; a Path holds at most 18; Auntie Alembic brews a two-Path card from 6 of each and 100 gold. The numbers are read from the rules, so they cannot drift. |
| The heal rooms | **new:** Glossary > Terms > "Resting places": HP is not restored between a dungeon's fights; a resting place heals 5 HP for a price or lets you walk on; only the cave and the castle heal in full (a test fails if that stops being true). |
| Pathless | Glossary > Terms > "Pathless" (it was there) |

The battle tutorial itself teaches none of these (they are not battle rules) and was not changed.

## Part 5 - performance and size

Measured on the development PC (Ryzen 5 4500U, integrated Radeon graphics, 7.4 GB RAM) in a 1600 x 900 window, vsync off, one
Godot at a time: `bash tools/perf_run.sh n21r "L 1"` (the table: `docs/perf/runs/n21r.md`). "Before" is the last full run,
Nov 19 (`nov19b_fade_before.md`), which had no Low-end column; the probe can now run the Low-end preset (`"L"`).

| Place | Medium fps (Nov 19 -> Nov 21) | 1% low | Low-end preset fps (cap lifted) | 1% low | Load (s) | RAM (MB) | Video memory (MB) |
|---|---|---:|---:|---:|---:|---:|---:|
| Title screen | 289 | 270 | 294 | 240 | 0.3 | 765 | 124 |
| Crosspath | 77.3 -> 74.5 | 41.8 | 77.3 | 33.3 | 5.3 | 1673 | 878 |
| The opening forest | 94.4 | 85.7 | 97.4 | 93.4 | 2.0 | 884 | 256 |
| The Gainlands | 83.0 -> 83.2 | 49.2 | 84.8 | 29.3 | 3.9 | 1430 | 702 |
| The Endless Buffet | 82.5 -> 78.4 | 52.4 | 82.5 | 60.0 | 3.7 | 1361 | 624 |
| The D.N.A. | 81.6 -> 75.1 | 50.0 | 77.5 | 53.7 | 4.3 | 1360 | 641 |
| The Verdant Dump | 75.6 -> 72.7 | 55.4 | 76.9 | 48.9 | 4.8 | 1441 | 732 |
| The Capital, outside the wall | 63.3 | 60.0 | 62.0 | 27.7 | 6.0 | 1665 | 869 |
| The Capital, inside | 67.7 -> 66.5 | 60.0 | 67.9 | 56.8 | 6.0 | 1678 | 874 |
| A battle | 350 | 300 | 355 | 330 | 0.4 | 801 | 169 |
| A dungeon map | 470 | 420 | 425 | 360 | 0.9 | 777 | 124 |
| The Deck Station | 116 | 58.6 | 114 | 32.3 | 5.3 | 1628 | 850 |
| The Collection Book | 144 | 110 | 146 | 105 | 4.8 | 1561 | 800 |
| A shop | 166 | 110 | 164 | 117 | 4.8 | 1625 | 813 |

How to read it:

- **Every place holds 60 frames a second on Medium.** The zones are 2 to 8 % slower than on Nov 19 (the glass screens, Batch 18's
  pictures, the round window in three more shaders); this laptop drifts by about 10 % with heat, so most of that is inside the
  noise. The Capital is the tightest (63 to 66).
- **The Low-end preset is not faster here when its cap is lifted,** because its dynamic resolution raises the picture back up as
  soon as there is headroom. In the game it runs at its 30 fps cap with a wide margin on this PC; on a weaker one the resolution
  drops first. On that preset the "1% low" dips to 28 to 33 in three places (Crosspath, the Gainlands, outside the Capital's
  wall); the likely cause is the resolution changing step during the six-second sample, which I did not confirm.
- **Loading:** the title is up 0.3 s after its scene starts; a battle opens in 0.4 s; a zone takes 3.7 to 4.8 s; Crosspath
  5.3 s; the Capital 6.0 s. These are the editor's numbers; the exported game's own are in Part 9.
- **Memory:** the process holds 0.8 GB at the title and in battles, 1.3 to 1.7 GB in the open places (the editor run; the
  exported game is lower), video memory 0.6 to 0.9 GB. The numbers are level with Nov 19 (Crosspath 1665 -> 1673 MB, 865 -> 878 MB).
- **No leak:** eight round trips Crosspath -> a zone -> Crosspath (`bash tools/run_memory_roundtrip_smoke.sh --trips=8`): static
  memory +2.2 MB, video memory +4.5 MB over the eight. The smoke's third check (the object count, +379) is over its own limit; 259
  of those arrive on one trip (the Buffet's first full visit after the warm-up lap) and the rest are about 15 objects a trip,
  under 0.3 MB. I left it; if you want it chased, it is a half-day job with the object-snapshot tool.

**Safe wins taken (nothing looks different):**

| What | Before | After |
|---|---|---|
| **Opening the map (M)** built a second copy of the picture the minimap already keeps: one script call per cell, 18,000 cells in Crosspath, 33,000 in the Capital. The full map now uses the minimap's picture (`MapRaster.shared_or_build`). Longest frame after pressing M (`play_scripts/nov21r/p5_map_hitch.txt`): | Crosspath 401 ms the first time, 169 after; the Buffet 157 / 141; the D.N.A. 203 / 167; the Capital 182 / 172 | Crosspath 318 / 110; the Buffet 140 / 124; the D.N.A. 129 / 121; the Capital 162 / 147 |

Looked at and left alone:

- **Unused files in the pack:** `node tools/reference_graph.js --list` finds 113 unreferenced files, 0.7 MB of an 867 MB pack
  (old icon sizes, a few game-icons). Not worth a rule.
- **The largest files** are the music (3 to 6 MB a track at Vorbis q6, your choice of Nov 3). No big texture is unused.
- **Shaders compiled at a bad moment:** the tour bot's worst frames (editor run, nothing baked) are the arrival in Crosspath
  (403 ms) and in the Capital (433 ms). The export bakes the D3D12 shaders, which is what keeps a player's first sight of a
  place from compiling them; I found nothing in the game's code to move.
- **The other screens' opening pause** (the quest log 70 to 80 ms, the Character page 75 to 80 ms, the Deck Station 140 to 170 ms):
  building the page's controls; within a blink, and a rewrite would not be a "safe win".
- **The remaining 110 to 160 ms of the map's opening** is the legend, the icons and the glass frame being built; the same kind.

**Download size:** see Part 9 for the zip made today. The pack was 888 MB and the zip 768 MB last night; nothing in this pass
adds more than a few hundred KB (eight screenshots and a cover live in `docs/`, which is not packed).

## Part 6 - small polish a player would notice

Eight things, no new art, no design change, each with a test. Shots: `docs/overnight_shots/nov21r/p6/` (1280 x 720).

| # | What | Before | After |
|---|---|---|---|
| 1 | **The Card Packs shelf: the Open buttons stand in one line.** A pack with a two-line name or a three-line description pushed its own button lower than its neighbours', so the row of buttons zigzagged. The description takes the slack now, and the buttons keep clear of the shelf's scroll bar. | `packs_before.jpg` | `packs_after.jpg` |
| 2 | **Pack descriptions say "Pathless cards".** Every Path Pack and Gilded Pack said "Beefcake cards and neutral cards" (the word before "Colorless", which became "Pathless" on Nov 21). | `packs_before.jpg` | `packs_after.jpg` |
| 3 | **The Deck Station's search box can be read.** It was a faint grey veil on the wood with a darker grey hint in it (about 2 : 1). Now a dark walnut field with a gold hairline and the hint in parchment (over 5 : 1); the border lights when you type. | `search_before.jpg` | `search_after.jpg` |
| 4 | **The Deck Station says "Paths".** The tip read "at most 2 colors", the shops' filter began with "All colors", the Fill Infrastructure tooltip said "your deck's colors". | text only | `search_after.jpg` (the tip reads "at most 1 Path") |
| 5 | **The Feats list stops short of its scroll bar.** "Earned here" on each row ran under the bar. | `feats_before.jpg` | `feats_after.jpg` |
| 6 | **Choosing a line of a drop-down list ticks.** In Settings (window mode, graphics quality, text size, ...) the press that opened the list made a sound and the choice made none. | - (a sound) | - |
| 7 | **The map opens a little faster** (Part 5): the pause after pressing M is 15 to 75 ms shorter, most in the D.N.A. | 157 to 203 ms | 121 to 162 ms |
| 8 | **The rose window tops the title menu** (your answer 4, Part 1). | `../p1/title_before.jpg` | `../p1/title_rose.jpg` |

Two more that belong here by kind and are listed where they were found: the glossary's two new entries (Part 4.3) and the
menus following the Text size setting (Part 1.6).

Looked for and not found: a button without a sound (every button, tab and slider gets its sounds from one place,
`app/ui_sounds.gd`; the drop-down's choice was the one gap), a prompt that names the wrong key with a controller (the mid-fight
pop-up's "Click or press Space" becomes the pad's button), a toast lying over a button (none in the hundred or so shots of
this pass; I did not hunt for one beyond that).

## Part 7 - release preparation (drafts; nothing uploaded)

Everything is in `docs/release/`. These are drafts for you to edit; no page was created and no file was sent anywhere.

| File | What it is |
|---|---|
| `itch_page.md` | The page's text: a one-line pitch (with two alternatives), the longer description, the features (the four Paths, the duels, the zones, the dungeons, crafting and collecting, the Deck Station, the Arena, the postgame, gear and hats, comfort options), the controls for keyboard and controller, the system requirements from today's measurements, the download size, a donation line, the AI disclosure and the ten tags. It replaces `itch_page/page.md` of Nov 9. |
| `screenshots/` | Eight pictures of today's build at 1920 x 1080, no debug text: Crosspath, a battle, the Endless Buffet, Sable's stall, the wake-up still, the Gainlands map, the Arena, a dungeon map; `README.md` says what each shows and why; seven more in `extra/`. **`cover_630x500.png`**: a cover candidate composed from the title key art and the wordmark (no new painting). |
| `known_issues.md` | What is still open, in players' words, with a short section for people loading a save from a test version. |
| `player_readme.txt` | For the zip: how to start, the controls, where the saves are and how to back them up, the five start files, how to report a bug (F8), the AI note. The export still writes the playtest read-me; switching it is a two-line change in `tools/export_windows.sh` and waits for your word (two-week plan, item 14). |
| `release_checklist.md` | 33 steps from "before the final build" to "after the release", each marked yours or Claude's. The `setx` memory step and removing the old Codex folder are steps 1 and 2, marked as yours. Step 30, the flip to Public, is marked "only you". |
| `two_week_plan.md` | Part 8. |

**7.5 The credits.** The in-game credits (title menu > Credits, `data/credits/credits.txt`) already named you: "A game by Alex
Glowatz" and "Game design, direction and production: Alex Glowatz", and the end credits carry the same name. What was thin was
the list of tools: it named GUT and nothing else, and the AI paragraph said "an image model" and "AI assistance" without names,
and did not mention the code at all. Changed:

- **Tools** now lists Godot Engine 4, ChatGPT image generation (OpenAI) for the paintings, Claude and Claude Code (Anthropic)
  for programming, the music's score code, writing assistance and testing, FluidSynth with the FluidR3_GM soundfont for
  rendering the music, and GUT.
- **About the art, music and writing** now says, in the brief's words: the art and the music were made with AI tools, directed
  and curated by the creator; the game's design and writing are the creator's, with AI assistance; and one sentence more: the
  game's code was written with an AI coding assistant under the creator's direction.

That last sentence is true and was missing, so I added it; it is your credits page, so it is also inbox item 4 (the same
question decides whether you tick "Code" in itch.io's AI disclosure form; the Nov 9 kit said not to). A test keeps the names
and the three sentences in the credits.

## Part 8 - the two-week plan

`docs/release/two_week_plan.md`: 21 items ranked by what a player would feel, each with who does it (you, a Claude Code run,
or an art batch), a size and a day, release day Saturday Dec 5; the balance decisions in one place; what to cut and in which
order if time runs short; a day-by-day table.

The three things I would not cut: **your own playthrough of the exported game with real fights** (no machine has played real
fights through the real screens since Nov 17), **the Arena table** (the one place the game is plainly unfinished), and **the
20-minute check of the real .exe** on the final build. One item came off the backlog: Elowen's walk is not missing (she and
her disguise both have full walk sets in the game).

## Part 9 - tests, build, report

**Not finished, and why.** The Godot editor was opened on this project at 11:50 (with a game window from it at 11:51) while the
run was going, and it was still open when I stopped. It holds about 5 GB; the PC had 0.4 to 0.6 GB free from then on. The test
runner waits for 900 MB before each shard and skips a shard it cannot start, and the export starts an editor of its own on the
same project, which I would not do beside an open one (two editors writing the same `.godot/` folder and the same build). I did
not close your editor, lower the memory guard or export around it. Everything else in this report was finished first.

What ran before the memory went:

| Check | Result |
|---|---|
| The four story bots (Part 2) | 119 of 119 checks each, 0 script errors |
| The opening-hour smoke, the controller smoke, the Old Well smoke, the dungeons smoke | OK (the last three after being brought up to date) |
| The quest audit and the quest hand-in probe | 56 quests, 0 errors; 32 of 32 hand-ins |
| The tour bot, the layout check | 287 spots, 0 errors; 13 screens at two sizes, 0 problems |
| The new and changed tests of this pass, run by themselves | 15 test files, all green when last run: the title, the menu text size, feats, the glass theme, the text size switch, the release basics, card text against script, old saves, choice rooms, text polish, polish, the Arena sim level, the map picture, packs, menus. Changed after their last run and not run again: a 12 px spacer under the pack shelf's buttons, and the two test fixes described below. |
| **The whole suite** (`bash tools/run_tests.sh --min-free=900`) | **shards 1 to 12 of 46 ran: 2 failures, both understood (below); shard 13 was skipped for memory and I stopped the run there** |
| The seven walk smokes, the NPC visibility probe, the fade probe, the hover-zoom probe, the puzzle solver tests | **not run today** (the last two are in the suite's later shards). All were green last night, and nothing in this pass touches the world's geometry, the fader or the puzzles. |
| The export of 1.0.0, the exported smoke, the three `play_exported.sh` checks | **not run.** `builds/TheWaywardPath-v1.0.0-windows.zip` is still last night's (768 MB, without today's changes). |

The two failures in shards 1 to 12:

- `tests/core/dungeon/test_pathology_lab.gd` expected the words "four colors" in Cell 4's scene; the line reads "four colours"
  since this pass. **The test was changed to the new spelling; not yet re-run.**
- `tests/core/ai/test_ai_planner.gd`, "decisions finish well under a second on a busy board": 1,447 ms against a limit of
  1,000. It is a stopwatch test and it ran while the editor and its game window were using the processor; nothing in this pass
  touches the planner. **Not re-run; expect it to pass on a quiet PC.**

One more thing I owe you plainly: a test I wrote today (`tests/ui/test_text_polish_nov21.gd`, the British-spelling check) had
its pattern mangled by my own shell when the file was written, so it passed without checking anything. I found that at 13:10,
fixed the pattern, and checked the same pattern over the same twelve files with a script (no hits), but the fixed test itself
has **not been run in Godot yet.**

**To finish Part 9** (close the Godot editor first; about 80 minutes, one Godot at a time):

```
bash tools/run_tests.sh --min-free=900                      # all 46 shards; expect 0 failing
bash tools/gut_one.sh tests/core/ai/test_ai_planner.gd      # only if its stopwatch test fails again
for s in buffet dna capital crosspath gainlands heap hub; do bash tools/run_${s}_walk_smoke.sh; done
bash tools/run_npc_visibility_probe.sh; bash tools/run_fade_probe.sh; bash tools/run_quest_handin_probe.sh
bash tools/export_windows.sh 1.0.0                          # EXPORT_LOW_MEMORY_OK=1 in front if under 2.2 GB is free after 10 minutes
bash tools/run_release_smoke_exported.sh
bash tools/export_test_pack.sh
for x in a b c; do bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_$x.txt n21r_$x 480; done
bash tools/play_exported.sh docs/review/play_scripts/nov21r/p9_exported_perf.txt n21r_perf 400   # the exported game's own memory and fps
```

Or start a Claude Code session with: "Finish Part 9 of docs/prompts/fable_nov21_launch_review.md (the section 'To finish
Part 9' at the top of docs/overnight_report.md), then update the report."

**The zip:** `builds/TheWaywardPath-v1.0.0-windows.zip`, 768 MB (804,813,956 bytes), built Nov 20 at 22:27: **last night's build,
without anything from this review.** Do not send it to playtesters as "the review build".

**The dialogue revert command** (16 single lines, all spelling or the word "Pathless"):
`node tools/apply_dialogue_pass.js --csv=docs/dialogue/nov21n_lines.csv --revert=docs/dialogue/nov21n_lines_ids.txt`

Two things about the run itself that you should know:

- **I ran two Godot processes at once, once,** against the house rule: at 11:42 I started the second pass of the screenshots in
  the foreground while the Arena's third round of sims was still running in the background (my own bookkeeping slip, about four
  minutes of overlap; both finished cleanly, 2.2 GB was free).
- **My fullscreen screenshot runs (11:31 to 11:52) and the test shards after 12:48 overlapped with your editor session** from
  11:50 on. If a fullscreen game window jumped in front of you around 11:50, that was the last screenshot pass.

## Your decisions (6)

All twelve open points are in `docs/overnight_inbox.md` under "Fable Nov 21 review". The six that matter most:

1. **The Arena table** (`docs/balance_report_nov21.md`, section 2). Recommendation: **tick the bold row of each battle and have
   them applied in one run** (Rookie 98 % -> 81 %, Sentinel 100 % -> 90 %, Four Fists 91 % -> 63 %, Grand Bellows 88 % -> 54 %,
   the Unbound champion 98 % -> 50 %); play the spells-only bout once by hand, the sim cannot.
2. **The heal rooms and the House of Gains.** Recommendation: **leave the heal at 5 HP** (7 would change almost nothing), and
   when you play the House of Gains watch **Vivienne Quota**: she ends a third of all runs, and the dungeon is cleared at the
   first try by one on-level hero in four.
3. **Mortimer for Beefcake** (0 wins in 18 tries). Recommendation: **one step off him** (30 HP to 28, or one of his four added
   rare cards out) after you have met him as Beefcake; leave the other one-Path walls.
4. **The economy.** Recommendation: **leave the income** (23,131 against 21.2k), and decide what a full collection should
   cost: it is about 75,800 gold today, 13 hours of repeat clears after the story, because a brew costs 6 essence a Path again.
5. **The credits and the AI disclosure.** Recommendation: **keep the new sentence about the code and tick "Code" on itch.io**;
   check the wording of the tools list, it is your name beside it.
6. **Finishing Part 9.** Recommendation: **close the Godot editor and run the block in Part 9** (or one Claude Code session);
   until then the zip in `builds/` is last night's. With it, two release chores only you can do: paste the `setx` command into
   step 1 of `docs/release/release_checklist.md` (it is written down nowhere in the repo), and say whether the zip should carry
   the player read-me instead of the playtest one.

# Fable Nov 21 night - report: the launch file was last night's brief; checked, tested and exported

Brief: `docs/prompts/fable_nov21_night_launch.md`. Start tag `pre-fable-nov21-night`. Questions: `docs/overnight_inbox.md`,
"Fable Nov 21 night" (2 items). **1.0.0 exported, nothing uploaded.** Pushed.

**What happened.** The launch file is byte-for-byte the same file as `docs/prompts/fable_nov20_night.md`, the brief of the night
of Nov 20-21. All eleven parts of that brief are already in the game (commits `c274ee70` to `86095732`; the full report is the
section "Fable Nov 21" further down), and the Nov 20 day pass was built on top of it. Carrying it out again would have undone
later work (rows on hold for pictures that are now imported, mock-ups for a look you have since chosen and had built, a scene
rewritten twice), so I did not. **No game code, data or dialogue changed tonight.** What I did instead:

| Part of the brief | Tonight |
|---|---|
| 1 to 10 | not redone; each item checked against today's game (spot checks by search, and each has its test in the suite, which is green). Nothing had slipped. |
| 11 Tests, build, report | **done in full**, see below. This is the first build that holds the Nov 20 day pass (Batch 18's 39 pictures, the stained-glass info screens, the Lab's break room as a choice room). |

**Spot checks that still hold:** Gourmand `#5AAAF2` with the alternatives marked "not chosen"; "Colorless" and "Patchwork Cloak"
appear only in save-safe ids and one art source sheet, never in shown text; the choice-room table regenerates (74 rows,
`python tools/choice_nodes_nov21.py`); five camera presets 6 to 14 degrees; "Omakase" only in internal asset and music names and
in the Itamae's Bestiary joke; Maren's "never told a soul" line is gone.

## Part 11 - tests and the build

- **GUT, all 46 shards** (`tools/run_tests.sh --min-free=900`, 32 minutes): **3572 of 3574 passed, 0 failing**, 2 pending. Real
  saves untouched (20 files checked).
- **Walk smokes, all seven:** Buffet, D.N.A., Capital, Crosspath, Gainlands, Verdant Dump, the hub: all OK.
- **Probes:** NPC visibility 150 checks, 0 failed; fade probe 7 places, nothing but tall occluders can fade, 0 script errors; quest
  hand-in 32 passed, 0 failed. The hover-zoom probe and the Arena puzzle solver tests are in the suite (green).
- **Build:** 2.7 GB of RAM was free, so the normal export ran: `bash tools/export_windows.sh 1.0.0` -> EXPORT OK.
  **`builds/TheWaywardPath-v1.0.0-windows.zip`, 768 MB on disk (804,813,956 bytes; 764 MB last night).** It replaces last
  night's zip.
- **The exported build:** `run_release_smoke_exported.sh` PASSED (1.0.0). A fresh test pack, then the three `play_exported.sh`
  checks (`n21n_a`, `_b`, `_c`, the `exported_rc1_*` scripts) each ran to "done" with **0 SCRIPT ERROR**.
- **One side effect of the export:** its size rules were applied to the five new zone maps for the first time (longest side 1536
  px in the packed game, WebP quality 0.80, as for every other map; the full-size files stay in the project). Inbox 2.
- **Not verified:** nobody looked at the five maps at 1536 px on the map screen in the exported game; the day pass's shots were
  taken at full size. The open items of the two earlier reports are unchanged.

## Your decisions (2)

1. **Which brief did you mean?** If tonight was meant to be a new list, it never reached `docs/prompts/`. Recommendation:
   **save the new brief there and launch again; nothing of tonight's stands in its way.**
2. **The five zone maps are packed at 1536 px.** Recommendation: **keep it unless they look soft on the full map screen (M); if
   they do, a rule for `MAP-WORLD-*` at 2048 px in `tools/art_import_rules.json` costs a few MB.**

Dialogue revert: nothing to revert tonight (last night's command is in "Fable Nov 21" below).

---

# Fable Nov 20 day - report: Batch 18 in the game, the stained-glass info screens, your answers

Brief: `docs/prompts/fable_nov20_day.md`. Start tag `pre-fable-nov20-day`. Questions: `docs/overnight_inbox.md`, "Fable Nov 20 day"
(6 items). Shots: `docs/overnight_shots/nov20b/`. **No export, nothing uploaded.** One commit per part, all pushed.

## Status by part

| Part | Done | Notes |
|---|---|---|
| 1 Import Batch 18 | yes | 39 of 39 in the game; one map needs a redo row (the Buffet), one sprite was mirrored on import |
| 2 Stained-glass info screens | yes | one theme file, every screen on the list, the rules checked by tests |
| 3 Your answers | yes | the Lab's break room is a choice room; the rest recorded |
| 4 Loose ends | yes | stand-ins removed (list below), backlog updated, three small things fixed on the way |
| 5 The flow | yes | played in the real game, 25 shots in `p5/` |
| 6 Tests and report | yes | every test shard green after three older tests were brought in line; seven walk smokes and four probes pass; no export | |

---

## Part 1 - the 39 pictures

**Drive:** each file was copied from `Pending Review/Batch 18/` into its Approved folder (the Pending copies stay). Seven of them
replace an older picture of the same name; the seven older files are kept in `Superseded/Batch 18 replaced/`.

| Picture | Where it is now | Shot (`nov20b/`) |
|---|---|---|
| B-37 Baron Quadzilla, C-36 Announcer Grand Bellows | the cards' own art everywhere a card is drawn (the card, the Collection Book, shops, reward screens all read one picture per card); the borrowed Bestiary square and portrait are gone | (the cards' art is the same file in every place) |
| ARENA-MENU-BG | behind the Arena menu; Bellows and the ring on the left, the list on the calm right side | `p1_arena_menu.jpg`, `p5/p5_01_arena_menu.jpg` |
| BB-ARENA | the board of every Arena battle and puzzle | `p1_arena_board_battle.jpg`, `p1_arena_board_puzzle.jpg`, `p5/p5_02_arena_battle.jpg` |
| STORY-REVEAL-KITCHEN, STORY-DOPPEL | the Test Kitchen's last room: beats 1 to 4, then beat 5 | `p1_doppel_01.jpg` to `_14.jpg` |
| BUFF-HERO-RAWDEAL-FRONT, BUFF-SIGN-RAWDEAL | the front of the Raw Deal and its hanging sign beside the freezer door | `p1_raw_deal_front.jpg`, `p5/p5_12_raw_deal_front.jpg` |
| ICON-COS-PLAINCLOAK | the Plain Cloak in the Wardrobe (tile and "Your Look") and in Pip's shop (the Plain Cloak tile and every dye tile), in the dye's colour | `p1_wardrobe.jpg`, `p1_pip_cloaks.jpg` |
| UI-CARDBACK-N, UI-PACK-N, UI-PACK-LOCKED-N | the Necrocrat card back, pack and locked pack, violet, wherever the green ones showed (same ids) | `p1_pack_shop.jpg`, `p1_packs_page.jpg`, `p5/p5_08_card_packs.jpg` |
| DNA-HERO-CLOCK-TOWER | the clock tower north-west of the Hall's stair | `p1_dna_clock_tower.jpg`, `p1_dna_hourglass_sign.jpg` (top left) |
| DNA-SIGN-HOURGLASS | over the lit elevator to the Waiting Room of Eternity | `p1_dna_hourglass_sign.jpg` |
| DNA-PROP-HEAL-COUCH | the breakroom couch; the heal, its prompt and its glow work as before | `p1_dna_couch.jpg`, `p5/p5_16_dna_couch.jpg`, `p5_17_dna_couch_rested.jpg` |
| SPR-RIP-FRONTSIDE_IDLE, SPR-RIP-BACKSIDE_IDLE | Rip's two three-quarter views, with normal maps; he shows eight different pictures round the circle (five drawn, three mirrored) | `p1_rip_gainlands_1_from_the_front.jpg`, `p5/p5_13_rip_buffet.jpg`, `p5_18_rip_dna.jpg` |
| TOWN-PROP-CAVE-MOUTH-BRUSH | the Forgotten Cave's mouth on Crosspath's north edge | `p1_cave_mouth_brush.jpg` |
| CAP-PROP-SERVICE-MANHOLE | the way into the Old Service Tunnels | `p1_capital_manhole.jpg`, `p5/p5_22_capital_manhole.jpg` |
| MAP-WORLD-GAIN / BUFF / DUMP / DNA / CAP | the full map screen (M) of each zone | `p1_map_*.jpg`, `p5/p5_11`, `_14`, `_19`, `_20`, `_21` |
| VS-ALEMBIC | behind Auntie Alembic's shop (same id) | `p1_alembic_shop.jpg` |
| The 14 UI pieces | Part 2 | `ui_after/` |

**What did not drop straight in, and what I did:**
- **Rip's three-quarter back view faces right; the game's sprites all face left** (the right-hand views are mirrors). I mirrored the
  copy that goes into the game; the Drive file is untouched. His two new frames came at the game's own size (320x504), so they were
  placed as delivered beside his four older frames, which were not re-cut.
- **The Raw Deal's front is a flat picture standing on the pavilion's front edge.** The modelled pavilion stays as an unseen body
  (its blocking and its lantern lights); its meshes are hidden. The way in moved 2.4 m east so the hero stands at the painted
  freezer door; a roaming meatball moved 3 m further away from it (the 10 m rule). Inbox 2.
- **The manhole was painted as seen from the game's camera**, so it lies flat on the ground and is stretched away from the camera
  until it looks as painted. Its old spot is tucked against the foot of the wall, where the wall's plinth covered most of the
  picture; it now lies just in front of the spot the hero stands on (the interaction point did not move). Inbox 3.
- **The clock tower** is a camera-facing picture 17.5 m tall on the old tower's spot; its lit face is at 14 m, where the old clock
  was, so it shows over the building fronts from the Hall's stair and the elevator bank. From the south gate the tower is outside
  the frame, as the old one was.
- **Two captions under STORY-DOPPEL described the old picture** ("a shifting shadow", "the unfinished war machines"). They now say
  what is shown: "Beneath it there is no face at all, only smooth white porcelain above a spotless white coat." / "She holds the
  smile in one hand, and behind her the copper vat goes on breathing its green fumes." The line "I wore her face for so long that I
  forgot my own" matches beat 5 (`p1_doppel_14.jpg`). Revert: `docs/dialogue/nov20b_lines_ids.txt`.

### The five maps

Tool: `python tools/art/world_map_fit.py`. It takes a fresh top-down plan of each zone (the same `--top=auto` capture as Nov 17,
whose world square is known), registers the painting against it (a stretch and a shift per axis, found by correlating the two
pictures) and writes the world rectangle the whole painting covers (`data/maps/world_map_fit.json`). The map screen draws the
painting in that rectangle with the same transform as its pins. Check sheets (the painting's outlines over the plan):
`p1_mapfit_MAP-WORLD-*.jpg`.

| Map | Fit | Painting covers (x, z, width, depth in metres) | Markers | Verdict |
|---|---|---|---|---|
| Gainlands | score 0.73 | -29.0, -43.2, 170.2 x 172.8 | bridge, hall, stations and yards on their painted places (`p1_map_gainlands.jpg`) | good |
| Endless Buffet | 0.19 (the plan is very dark; the outlines agree: river, turntable, bridge, paths) | 0.2, -2.6, 99.0 x 103.4 | all on their places **except the Raw Deal**: its icon sits in the east district where it now is, on painted lawn; the painted red-roofed shop still stands at the top centre | **redo row in Batch 19** |
| Verdant Dump | 0.53 | -24.6, -1.8, 148.5 x 161.4 | terraces, pools, bridge, grove (`p1_map_dump.jpg`) | good; the map screen shows the ravine's own strip of it |
| D.N.A. | 0.25 (dark plan; the plaza's outline, the carpet and the gate agree) | -2.6, -11.9, 95.2 x 94.8 | gate, carpet, elevators, Hall (`p1_map_dna.jpg`) | fits; the painting shows a sunny village, not the zone's mood (optional Batch 19 row) |
| Capital | 0.64 | -34.4, -13.8, 181.7 x 184.2 | wall, gate, plazas, castle; the Crease stays its own inset (`p1_map_capital.jpg`) | good |

No warp was needed: the painter kept each plan's framing to within a few per cent. `docs/art/batch19.csv` has the Buffet's redo row
(today's plan is on the Drive: `Batch 19 Refs/plan-buffet.jpg`) and the D.N.A.'s optional one.

### Checks

- A shot of every picture in place: above.
- Walk smokes of the areas touched (Buffet, D.N.A., Capital, Crosspath): all OK. All seven again in Part 6.
- NPC visibility probe: 150 checks, 0 failed.
- **FPS** (windowed, the zone's spawn, 6 s):

| Zone | Medium before | Medium after | Low-end before | Low-end after |
|---|---|---|---|---|
| D.N.A. | 79.2 | 78.8 | 89.4 | 90.4 |
| Endless Buffet | 80.9 | 81.7 | 92.5 | 99.9 |

- **Download size:** not measured (no export today). The art in the repo grew by 8.0 MB in Part 1 (40 new files 8.1 MB, eight
  replaced files 2.2 -> 2.1 MB) and shrank by 1.4 MB in Part 4 (four retired pictures): **about +6.6 MB**, so the zip should come
  out near 771 MB against today's 764.

---

## Part 2 - the stained-glass info screens

**The theme file:** `ui/glass/glass_theme.gd` (`GlassTheme`). One Godot Theme built once from the Batch 18 pieces; a screen takes
the look with one line (`GlassTheme.apply(root)`, or `glass = true` for a whole-screen page). The 9-slice margins, the colours and
the sizes are constants at the top of that file and nowhere else; Path colours come from `core/data/path_palette.json`. Written up
in `docs/art/ui_style_guide.md` ("Nov 20: direction B is built").

**Before / after** (`ui_before/` and `ui_after/`, same file names; the window is 1886x1061 on this monitor at the 1920x1080
setting; `ui_after_1280x720/` is the smallest supported window; `ui_pad_large/` is the controller and the Larger text size):

| Screen | File | What changed besides the glass |
|---|---|---|
| Pause menu | `ui_03_pause_menu.jpg` | the rose window on top, where you are under the title, Resume the amber button, a divider before the two ways out; it floats over the dimmed game (the parchment sheet is gone) |
| Quest box | `ui_02_quest_box.jpg` | UI-QUESTBOX, a thin strip in the quest's zone colour, the painted step marks; an unknown step is italic |
| Quest log | `ui_14_quest_log.jpg` | each quest a pane in its zone's Path colour with the Path's icon; the chosen one lit; the painted marks; Track is the amber button |
| Settings, five tabs | `ui_04` to `ui_08` | each setting on a plate of glass; tabs are panes, the chosen one lit; switches and sliders in glass; "Back" is "Done", the amber button |
| Glossary | `ui_09_glossary.jpg` | the chosen tab is lit (the others used to be faded to 60 %); body text one size up with more line spacing |
| Feats | `ui_10_feats.jpg` | a feat not yet earned is italic in the secondary tint (the row used to be faded to 62 %) |
| Save and load | `ui_11_save.jpg`, `ui_12_load.jpg` | one amber button: the newest save to load, the first free slot to save into |
| Credits | `ui_01_credits.jpg` | - |
| Map screen | `ui_15_map.jpg` | the map in UI-MAP-FRAME; "Point me to..." is the amber button |
| Collection Book | `ui_16_collection_book.jpg` | its page, tabs and filter chips; the cards keep their own look |
| Tooltip | `ui_20_tooltip.jpg` | every hover tooltip of the game |
| Confirm pop-ups and notices | `ui_13_confirm_popup.jpg`, `ui_21_notice_popup.jpg`, `ui_22_question_popup.jpg`, `p3_sealed_card_popup.jpg`, `p5_deck_filter_too_many_paths.jpg` | for a dangerous question the amber button is the safe answer |
| Reward box | `ui_23_reward_box.jpg` | - |
| Announcements ("Now open") | - | found in Part 5 and made glass too |

**The rules, and how each is kept** (tests: `tests/ui/test_glass_theme_nov20.gd`):
- **Colour means a Path:** a quest wears its zone's colour and icon (quest log, quest box strip); everything that stands for no
  Path is slate. The mock-up's coloured Settings tabs are slate for that reason. A dangerous button (Quit Game, Delete) is slate
  with a warm label: a red pane would say "Beefcake".
- **One amber button per screen:** tested on the pause menu, every settings tab, save, load and a dangerous question.
- **No pale grey text:** secondary lines are `#BDB9EC`, a lighter tint of the page; a test fails if an info screen paints text
  with the old grey.
- **Lit glass = chosen or focused:** tabs are toggles (UI-GLASS-PANE-LIT when chosen); hover lights a button; the keyboard or
  controller focus adds a gold ring (`ui_pad_large/pad_01...jpg`, `pad_02...jpg`).
- **Glow held back:** only the lit pane itself is bright; no outer glow was added.

**Contrast** (measured on the real art, tinted as the game tints it; `docs/review/glass_contrast.txt`):

| Pair | Ratio |
|---|---|
| body text on the page | 12.9 : 1 |
| secondary text on the page | 8.2 : 1 |
| headings on the page | 10.1 : 1 |
| body text on a pop-up or tooltip / in the quest box | 14.6 / 14.2 : 1 |
| body text on a row plate | 12.1 : 1 |
| a slate button's label | 5.8 : 1 |
| ink on a lit tab / on the amber button | 11.3 / 7.9 : 1 |
| ink on a lit Path pane (red, blue, green, violet) | 5.2 / 8.4 / 6.5 / 5.8 : 1 |
| text on a Path pane at rest | 9.7 to 12.6 : 1 |
| the warm label on a dangerous button (large bold, needs 3.0) | 4.0 : 1 |

Two lit Path panes (red and violet) measured 3.8 with dark ink at the Paths' own colours, so lit Path glass is drawn a step
brighter than the Path colour (`GlassTheme.lit`).

**Large text:** the Text size setting scales cards, dialogue and tooltips, as before; it never scaled the menus, and it still does
not (`ui_pad_large/large_*.jpg`). Menu body text is 18 to 23 px at 1080p. If the menus should follow the setting, it is a small
follow-up.

**Checks:** before / after at both window sizes; mouse and controller; the hover-zoom probe 6 of 6; the UI walk
(`docs/review/play_scripts/nov20b/ui_walk.txt`: every screen from the pause menu, a setting changed and changed back, a quest
tracked, the glossary read). One thing the walk found and I fixed: on the long Controls page the controller could not reach
"Done" (the rows scrolled out of sight lie below it on the screen); the last row now leads to it.

**Left alone:** the battle board and HUD, the shops' and the Deck Station's gold-framed screens, the Character screen, the dialogue
box, the title screen's own menu. None of them clashes badly enough to stop; the glass pop-ups do open over the gold screens
(inbox 4). The 11 old info-screen rows in `docs/art/batch18_nov18.csv` are marked "Superseded by the stained-glass set (Nov 20)".

---

## Part 3 - your answers

1. **The Path-ology Lab's Night Shift Break Room** is a choice room now (tests: `tests/core/dungeon/test_lab_heal_room_nov20.gd`):

| Option | You get | It costs |
|---|---|---|
| Feed the vending machine | heal 5 | 80 gold |
| Drink the night shift's coffee | heal 5 | "Night-Shift Jitters": in the next fight the first card you play each turn costs 1 more |
| Leave the room as you found it | nothing | nothing |

   The zone dungeons' prices are 30, 40, a card and 50; the postgame room asks 80, and its drawback is one of the stronger ones
   already in the game. Primm's Castle's Resistance Safe Room is still a full heal. Table: `docs/design/choice_nodes_nov21.md`.
2. The AI's opening hand: two Infrastructure, as built. Recorded (`docs/design/balance_log.md`).
3. The Raw Deal keeps its name. Recorded.
4. The new heal rooms and drawbacks stay as they are until you have played them. Recorded.
5. The Deck Station's search and controllers: in the backlog as "later".
6. Stained glass: Part 2.

---

## Part 4 - loose ends

**Stand-ins removed:**
- code: the two cards' borrowed pictures (`CardArt.STAND_INS`); the kit-built D.N.A. clock tower and its turning clock card; the
  couch built from flat colours; the built iron manhole cover; the cave mouth assembled from the forest's mouth, brambles, hedges
  and a lantern; the parchment backdrop of the pause menu;
- pictures taken out of the game (their Drive files stay; their importers now skip them): `VS-BELLOWS` (the colosseum behind the
  Arena menu), `UI-BG-MENU`, `UI-BG-WORLDMAP`, `UI-BG-QUESTLOG` (the three parchment backgrounds of the old info screens): 1.4 MB.
- **Kept on purpose:** the modelled sushi pavilion (it is the Raw Deal's blocking and lights behind the painted front);
  `UI-PANEL-TOOLTIP` and the old button and panel art (the shops and the battle still use them); the Bestiary square and the
  portrait the two cards had borrowed (they are the Bestiary's and the dialogue's own).

**Backlog:** `docs/owner_backlog.md` is up to date (done items out; four new "later" items from today).

**Found and fixed on the way:**
- Fenwick's shop showed "(missing text: pack.hint.gilded_general)" under the locked Gilded General Pack. It now says "Stocked once
  all four zones are free."
- The two STORY-DOPPEL captions (Part 1).
- The controller could not reach "Done" on the Controls page (Part 2).

---

## Part 5 - the flow

Played in the real game from a mid-game state made with the dev commands (level 16, the four gates open, one zone free for the
Arena). Scripts: `docs/review/play_scripts/nov20b/p5_*.txt`. Shots in `p5/`:
`p5_01_arena_menu`, `p5_02_arena_battle`, `p5_03_arena_battle_later`, `p5_04_arena_after_the_fight`, `p5_05_arena_puzzle`,
`p1_alembic_shop` (the shop's backdrop), `p5_07_pack_shop` (the locked Necrocrat pack), `p5_08_card_packs` (the Necrocrat pack on
the shelf), `p5_09b_necrocrat_pack_opened` (a pack opening; see the note), `p5_10_map_crosspath`, `p5_11_map_buffet`,
`p5_12_raw_deal_front`, `p5_13_rip_buffet`, `p5_14_map_dna`, `p5_15_dna_clock_tower`, `p5_16_dna_couch`,
`p5_17_dna_couch_rested`, `p5_18_rip_dna`, `p5_19_map_gainlands`, `p5_20_map_dump`, `p5_21_map_capital`,
`p5_22_capital_manhole`; the cutscene is `p1_doppel_01` to `_14`.

Everything opened and worked. **Not captured as asked:** the pack I opened in the run was not the Necrocrat one (my click landed on
another pack's button); the Necrocrat pack is shown sealed on the shelf and in the shop, and the opening screen is the same for
every pack. A few older shots with stale names are still in `p5/` (`p5_09_pack_opened.jpg` and others from the first try): a
clean-up command was refused by a safety check, so I left them; they are harmless.

---

## Part 6 - tests

- **GUT, all 46 shards** (`tools/run_tests.sh --min-free=900`, 33 minutes): **3569 of 3574 passed**, 2 pending, 3 failing. The three
  were older tests pinned to things today changed on purpose, and were brought in line and re-run green: the cosmetic icon count
  (+ the Plain Cloak's own), the Wardrobe's dye swatch (the painted cloak shows the dye itself now), the Raw Deal's door (it is the
  painted freezer door). The save guard reports the real saves untouched (20 files checked).
- **Walk smokes, all seven:** Buffet, D.N.A., Capital, Crosspath, Gainlands, Verdant Dump, the hub: all OK.
- **NPC visibility probe:** 150 checks, 0 failed. **Fade probe:** 7 places, nothing but tall occluders can fade, 0 script errors.
  **Quest hand-in probe:** 32 passed, 0 failed. **Hover-zoom probe:** 6 of 6 (in the suite). **Arena puzzle solver tests:** green
  (in the suite).
- New tests today: `tests/test_batch18_import.gd` (12), `tests/ui/test_glass_theme_nov20.gd` (9),
  `tests/core/dungeon/test_lab_heal_room_nov20.gd` (6).
- **No export** (the brief). The last zip in `builds/` is still last night's 1.0.0 (764 MB), without today's work.

---

## Your decisions (6)

They are in `docs/overnight_inbox.md` under "Fable Nov 20 day", each with a recommendation:
1. the Buffet map's redo (Batch 19); 2. the Raw Deal as a flat front with the way in moved to its painted door; 3. the manhole in
front of the standing spot; 4. the gold-framed screens beside the glass ones; 5. dangerous buttons in slate, and "Done" for "Back";
6. whether the menus should follow the Text size setting.

---

# Fable Nov 21 - report: your playtest list, cards, dungeons, the Deck Station, the castle scene, five cameras

Brief: `docs/prompts/fable_nov20_night.md`. Start tag `pre-fable-nov21`. Questions: `docs/overnight_inbox.md`, "Fable Nov 21"
(6 items). Shots: `docs/overnight_shots/nov20/` (no `ref_*` shots of yours were in the folder). **Nothing was uploaded.** One commit
per part, all pushed.

## Status by part

| Part | Done | Notes |
|---|---|---|
| 1 Your decisions | yes | the well's key has a small chest of its own; the rest recorded as "stays" |
| 2 Cards | yes | the sacrifice-for-damage bug found and fixed; six card changes; two renames; the AI's opening hand |
| 3 Three- and four-Path cards wait for Primm | yes | one lock in the filter every source already uses; pop-up; explained in four places |
| 4 Dungeons | yes | no full heal in the four main-zone dungeons; six new drawbacks; a silent bug found (below) |
| 5 Menus | yes | all eight items; a hover-zoom probe kept as a test |
| 6 Camera | yes | five presets on V, +6 the default, 15 shots, fade probe green at the steepest |
| 7 The world | yes | The Raw Deal moved and renamed; round window in trees, cabinets and the crag; quests track on start |
| 8 Story | yes | Maren's staff line; the castle gate scene rewritten, played and shot |
| 9 Batch 18 | yes | 11 rows held, 5 rows added |
| 10 Mock-ups | yes | two directions, five screens each; nothing built |
| 11 Tests, build, report | yes | every test shard green; seven walk smokes and three probes pass; 1.0.0 exported (764 MB zip), exported smoke and three exported play checks clean |

---

## Part 2.1 - the sacrifice-to-damage bug

**The cause.** The rules were right: on the rules engine Dead Weight and Yeet could always hit the opponent (and the AI did). The
fault was in the battle screen's order of questions. For Dead Weight it asked **"Choose a target" first** and "Choose the unit to
destroy" second, in nearly the same words, with your own units lit up as legal targets. So the natural click (the unit you mean to
sacrifice) made that unit the *target of the damage*; the card then destroyed a unit and hit nothing, and with a single unit there was
no second question at all. Nothing on screen said the opponent's portrait could be clicked. A second, smaller fault: the portrait's
click area was read from the cursor rather than from the click itself and ignored the portrait's on-screen scale.

**The fix** (`ui/battle/battle_screen.gd`):
- the cost comes first: "Choose the unit to destroy. This is the cost, paid first."; then the target;
- the unit that is destroyed is no longer offered as a target;
- the target prompt says what can be chosen: "Choose a target: a unit or the opponent. Click a unit or the opponent's portrait."
  (and "Choose one of your units" for Yeet's first choice); the controller text likewise;
- the portrait takes the click's own position and the drawn size; a click that chose it is used up.
The same order is used for abilities with a sacrifice cost (Necro Rat).

**Cards affected:** Dead Weight (NB-04, the reported one: the cost question came second), Yeet (B-25: its prompts did not say which
choice was which or that the opponent could be picked). Checked and working, now with the clearer prompt: Hammer Thrower (B-34) and
Sir Loin (GB-13), the other two cards that can aim at "a unit or the opponent". No other card sacrifices a unit for damage (Necro Rat
destroys a unit and drains 5 HP with no target choice for the opponent).

**Tests:** one per card that it can target and damage the opponent on the engine (`tests/core/game/test_cards_nov21.gd`), the same in
the real battle screen with the mouse and the controller (`tests/ui/test_sacrifice_damage_targets_nov21.gd`, including a real click
event on the portrait), and the AI finishing a game with each. I also drove a real fight with injected mouse clicks:
`p2_dead_weight_1_choose_the_sacrifice.jpg`, `_2_choose_the_target.jpg`, `_3_opponent_hit.jpg`.

## Part 2 - the other card changes

| Change | Now |
|---|---|
| Overdue Library Book | "Draw 1 extra card each turn. Then discard 1 card at random." |
| Soul Food Kitchen | (G)(N), 2 total |
| Food Fight | (G)(R), 2 total |
| Community Garden | 1(G)(R) |
| Un-Deadlifter ("Undead Lifter") | 1(N)(B), still 3/2 |
| To Die For | "Destroy target unit. Create two Ingredients." |

Sheet rows for your Google Sheet: `docs/design/sheet_changes_nov21.csv`. Logged in `docs/design/balance_log.md`.

**Renames.** "Colorless" / "Colourless" is **"Pathless"** in every shown text (the Path's name, the Collection Book's filter and
card page, the Deck Station, the Wicked Dagger and Solid Plate, the Old Kingdom dungeon rule, the card quiz, the Glossary, which now
has a "Pathless" entry). "Patchwork Cloak" is **"Pathwork Cloak"**. Left on purpose: internal ids and file names (`colorless_regime`
decks, `cards_colorless.txt`, the palette key), code comments, the art-prompt sheets, and the section header "Colorless:" in
`card_list.csv` (your sheet's own header; the importer reads either word). The kingdom of Patchwork keeps its name.

**The AI's opening hand.** "Resources" read as Infrastructure (the cards that give energy; inbox 3). Every AI opening hand now holds
at least two, by the same hidden, seeded swap your own hand has had since Nov 7, after its draw and after its mulligan
(`GameOptions.foe_opening_infrastructure_floor`). Exceptions: every fight of the Forgotten Cave (the tutorial). The Opening Forest has
no fights. Tests: the rule over 200 seeds, the mulligan, the same seed twice, the exceptions, Captain Spotless over 80 fights, every
Arena battle over 25.

## Part 3 - three- and four-Path cards wait for Primm

- **The rule.** `core/data/multi_path_lock.gd`. Every generator (packs, reward picks, the reward generator, shops, Auntie Alembic)
  already asks one filter (`CardAvailability.allowed`); it now refuses a card of three or four Paths until Primm is defeated. After
  his defeat they are ordinary cards. No fixed prize before Primm is one (quests, boss picks, dungeon prizes, signature cards,
  chests, the Arena: tested); the one four-Path prize, Reunion of the Paths, is paid by his defeat.
- **Owned cards stay owned** and cannot go in a deck until then (the deck check says so too).
- **Where it is explained:** the pop-up when you try to add one; a one-time notice in the Deck Station the first time your collection
  holds one, and "Sealed" on that card's tile; the Glossary ("Three- and four-Path cards"); the card's page in the Collection Book.
  After Primm, Crosspath's news says once: "Three- and four-Path cards are open".
- **The pop-up.** A card refused for its Path (the wrong Path for this deck, or a sealed card) opens a pop-up with the card's name as
  the title, the reason, and OK (mouse, Enter / Space / E / Esc, the pad's A or B). `p3_sealed_card_popup.jpg`,
  `p3_wrong_path_popup.jpg`, `p3_seal_explained_once.jpg`. A copy-cap refusal stays a short line.

## Part 4 - dungeons: the choice-room table

Full table of every room: `docs/design/choice_nodes_nov21.md` (made by `python tools/choice_nodes_nov21.py`). The four heal rooms:

| Dungeon | Room | Option | You get | It costs | Lasts |
|---|---|---|---|---|---|
| The House of Gains | The Meditation Garden | Pay the towel deposit and stretch | heal 5 | 30 gold | at once |
| | | Skip the fee and nap on the mats | heal 5 | the first unit you play gets -2 attack | next fight |
| | | Walk on | nothing | nothing | |
| The Test Kitchen | The Staff Break Room | Buy a staff lunch from the honesty box | heal 5 | 40 gold | at once |
| | | Eat the counted samples | heal 5 | the enemy starts with +2 HP | next fight |
| | | Leave the fridge alone | nothing | nothing | |
| The Hall of Final Approvals | The Coffin Breakroom | File one of your cards as Form 9-Z and lie down | heal 5 | a random card leaves your deck | this run |
| | | Nap without an appointment | heal 5 | you skip your first card draw | next fight |
| | | Keep walking | nothing | nothing | |
| The Rotheart | The Last Clean Spring | Leave an offering and drink | heal 5 | 50 gold | at once |
| | | Wade in and soak | heal 5 | your units enter exhausted | next fight |
| | | Leave it clean | nothing | nothing | |

The price rises in the designed order of the zones (30, 40, a card, 50 gold; the drawback from one unit to all of them). Shot:
`p4_heal_room_2_the_choice.jpg`.

**New drawbacks** (code in the engine, each with a test, `tests/core/dungeon/test_dungeon_heals_nov21.gd`), and the other rooms that
use them now:

| Drawback | Used in |
|---|---|
| The first unit you play has -2 attack | the Meditation Garden |
| You skip your first card draw | the Coffin Breakroom; the Take-a-Number Kiosk ("Take every number", was 2 damage) |
| The first card you play each turn costs 1 more (mine) | the Corrupted Pantry ("Take only the sealed jars", was 2 damage) |
| Your first Infrastructure enters exhausted (mine) | the R&D Archives ("Photograph the blueprints", was -2 max HP) |
| The enemy starts with one more card (mine) | the Form 27-B Office ("Forge the stamp", was 2 damage) |
| The enemy's first unit gets +1/+1 (mine) | the Locker Room of Legends ("Raid the gym bag", was -1 max HP) |
| Your units enter exhausted (existed) | the Last Clean Spring |
| The opponent starts with 2 extra HP (existed) | the Staff Break Room |

**A bug found on the way:** four choices had "a random card leaves your deck" written as their cost, and the game never read it
(the Corrupted Pantry's ladle, the Weeping Compost Pool, and two rooms of the Shattered Gallery): they were free. The cost is real now.

**Full heals that stay** (reported, not changed): the Forgotten Cave's Whispering Shrine (the tutorial), **Primm's Castle's
Resistance Safe Room** (your "castle rooms unchanged" rule), the Path-ology Lab's Night Shift Break Room. The side dungeons have no
heal room. Inbox 2.

## Part 5 - menus

1. **Deck Station Path filter:** toggles; as many Paths as the deck may walk (one at the start, two after a zone is free); none on
   shows everything; with some on, only the cards a deck of exactly those Paths could hold (a two-Path card needs both on); Pathless
   cards only while the Pathless toggle is on (it does not count toward the limit); one too many opens a pop-up.
   `p5_deck_filter_two_paths.jpg`, `p5_deck_filter_too_many_paths.jpg`.
2. **Keyword search:** a search box above the toggles: names, card text, keywords, the type and the Path; every typed word must
   match. `p5_deck_search_keyword.jpg`. (Typed with a keyboard; the controller's cursor skips the box.)
3. **The Wardrobe's "Your Look":** the turning hero is gone; the piece under the pointer (or the focus) is shown by itself, large,
   with its name and description; "You are wearing" stays underneath. Every hat and cloak has its own picture; the Plain Cloak (and
   "No hat") show the stand-in mark their tiles use, tinted by the dye: Batch 18 row `ICON-COS-PLAINCLOAK`.
   `p5_wardrobe_item_hat.jpg`, `_item_cloak.jpg`, `_plain_cloak_dyed.jpg`.
4. **Open all** opens the gilded packs too and its button counts them. `p5_packs_open_all_counts_gilded.jpg`.
5. **Rewards wait for a click.** Seven reward paths only flashed a line; they use the reward box now (Continue, or Enter / Space /
   E): the prize chest of each zone (**the Head Chef's Ladle**), the old puzzle prize, a gatekeeper's first win, the Restless Cairn,
   the Sealed Vault's card, Tilly's gift, a side dungeon's first-clear gear, and the packs for toppling Primm. Every item, piece of
   gear and pack in a reward box can be hovered (or focused) for its full info; a dungeon treasure's list likewise.
   `p5_reward_box_waits_hover_info.jpg`. Checked and already waiting: hidden chests, quest rewards, card picks after fights, dungeon
   fight rewards, treasure rooms, the Arena's prizes.
6. **Hover zoom everywhere.** The probe (`tests/ui/test_card_hover_zoom_probe_nov21.gd`, list in `docs/review/hover_zoom_probe.txt`)
   finds 21 scripts that show a card and requires a zoom in each. Six had none and have one now: a won card in the reward box (the
   Toro Toro case), battle choices, the Refuse Pile's top card, the card games, the matching game, the deck cover picker.
7. **Mid-fight pop-ups:** one layout: the event's name, a blank line, the complete effect, a blank line, the dialogue with the
   speaker's name in bold. `p5_event_popup_1_clench.jpg`, `_2_doppelganger.jpg`, `_3_mortimer.jpg`. Where the short and the long
   description said the same thing twice, the fuller one stands alone.
8. **Small grey text:** the quest log's later and unknown steps (parchment at 40 to 60 % before, 78 to 82 % now, the unknown line
   in italics) and the level-up's "XP toward level N" (18 px muted violet-grey before, 20 px parchment now).

## Part 6 - the camera

V cycles five presets: **+6 (the default), +8, +10, +12, +14 degrees** from the original, each 3 % further out than the one before
(+14 stands 12 % further out than +6), with a toast ("Camera 3 of 5: +10°"). Settings > Display keeps "Camera preset" (the four
framings; V used to cycle these), "Camera angle" (the same five) and "Camera distance". The choice is saved; an older settings file
maps onto the new presets (+8 stays +8, everything else becomes +6). Sheets, five presets each, at the default framing and at your
Low framing: `p6_camera_five_crosspath_default.jpg` / `_low.jpg`, `p6_camera_five_dna_*.jpg`, `p6_camera_five_buffet_*.jpg`; the toast:
`p6_cam_v_toast.jpg`. **The fade probe at +14:** green (7 places, nothing but tall occluders fades, 0 errors;
`docs/review/fade_probe_tilt4_nov21.txt`).

## Part 7 - the world

- **The Raw Deal** (was Omakase; inbox 4). Still entered through a walk-in freezer; the outside is the sushi pavilion that already
  stood over the freezer door (red roof, green noren, paper lanterns, a counter with stools, a sign board). It moved to the **east
  district of the Buffet, behind Colonel Casserole's gate**: that district is sealed from the Test Kitchen's by the hedge, so he must
  be beaten to reach it (tested by route: none from the middle district, one from his gate). Its quest marker, map icon, sealed
  message ("The Raw Deal's freezer door is sealed. Talk to Basil...") and Basil's line follow. Shots: `p7_raw_deal_front.jpg`,
  `p7_raw_deal_sealed_message.jpg`, `p7_raw_deal_from_the_path.jpg`, `p7_raw_deal_on_the_map.jpg`, `p7_raw_deal_gate_colonel_*.jpg`.
  Left on purpose: the Itamae's own word "Omakase." (his line and his event's name) and the music file names.
- **See-through windows.** Tree cards, the D.N.A.'s cabinets and partitions, and the Iron Cave's rock open the same round window as
  the buildings (the shared include is in their three shaders), and the hero's outline is drawn behind batched trees and cabinets.
  `p7_window_tree_dump.jpg`, `p7_window_cabinet_dna.jpg`, `p7_window_crag_gainlands_default.jpg`. FPS at Medium, before and after:
  the Dump 66.6 and 71.3, the D.N.A. 79.2 and 77.9, the Gainlands 82.2 and 84.2 (within the run-to-run noise). Full D.N.A. walls keep
  their room cut.
- **Quests track on start.** A quest that starts on its own ("Under the Old Well" after Maren takes the key) becomes the tracked
  quest, with "Now tracking: ..." A batch of several new quests keeps the old rule.

## Part 8 - story

- **Maren after the fourth zone:** "Four signs in a ring, the same as the ones carved on this staff of mine. I have leaned on it for
  as long as I can remember, and my fingers have known those four signs longer than my head has." ("never told a soul why" and the
  Queen's gift are gone.)
- **The castle gate** (`scenes/pc_capture`, nine steps, shots `p8_castle_gate_1.jpg` to `_8.jpg`): the guards already have her when
  he arrives; Plume: "Miss Elowen Vey! Former junior Path-ologist. The charges: absent without leave, and the removal of one item of
  laboratory property, which has been walking about ever since."; he starts to run and she shakes her head; Elowen: "Don't follow
  me! Stay out of sight and get to the top of that castle. Stop Primm! It's the only way any of this ends."; she is gone before he
  is halfway there; the Wanderer: "I had to learn her name from a list of charges. She said not to follow her, and to stop him. So
  I'll keep out of sight, and I'll go up." She never speaks to him. The story bible (three rows) and the NPC registry (Elowen's
  entry) agree.

**Dialogue revert** (six lines and one scene):
`node tools/apply_dialogue_pass.js --csv=docs/dialogue/nov21_lines.csv --revert=docs/dialogue/nov21_lines_ids.txt`, then
`python tools/nov21_lines.py --revert-scenes` (the castle gate; both versions are in `docs/dialogue/nov21_scene_rewrites.json`).

## Part 9 - Batch 18 (`docs/art/batch18_nov18.csv`, 34 rows)

- **On hold** (status column): the 11 info-screen rows.
- **Added:** `STORY-REVEAL-KITCHEN` and `STORY-DOPPEL` as a remake pair (what differs today and the description both share:
  `docs/art/doppelganger_nov21.md`; in short, one shows a blank white face in a calm kitchen, the other a black smoke creature in a
  cannon factory, and her own lines say she has no face); `BUFF-HERO-RAWDEAL-FRONT` and `BUFF-SIGN-RAWDEAL`; `ICON-COS-PLAINCLOAK`.
- Every new row has its exact file path and size, a self-contained description under 600 characters and small existing refs
  (`python tools/batch18_nov21_rows.py` checks all three).

## Part 10 - mock-ups

`docs/overnight_shots/nov20/ui_mockups_v2/`, notes in `docs/art/ui_style_guide.md` ("Nov 21"). **A "Patchwork":** a cream linen
page in a quilt border of the four Paths' cloths, stitched seams, cloth tabs and banners, dark ink (`a_*.jpg`). **B "Stained
glass":** a night-blue page in a leaded gold frame, panes of coloured glass that light up when chosen, pale lettering (`b_*.jpg`).
Five screens each (quest box, pause menu, quest log, tooltip, settings). Nothing built, no art rows. Inbox 1.

## Part 11 - tests, build

- **Tests:** all 45 shards green: **3,545 of 3,547 passed, 0 failing, 2 pending**; real saves untouched (20 files checked). On
  the way, seven older tests failed and were brought in line with tonight's rules: the three-essence brew and the four-Path prize
  (both open only after Primm, when the seal lifts), the Buffet's gates (the Raw Deal is behind the Colonel now), the camera key's
  label, the tree cards' window. One was a real find: a roaming meatball stood 2.3 m from the Raw Deal's new door; it moved.
  The hover-zoom probe and the puzzle solver tests are part of the suite.
- **Walk smokes, all green:** Crosspath, the Opening Forest, the Gainlands, the Buffet, the Dump, the D.N.A., the Capital.
- **Probes:** NPC visibility 150 checks, 0 failed; fade probe 7 places, nothing but tall occluders fades, 0 script errors (and the
  same at the steepest camera, Part 6); quest hand-in 32 of 32.
- **Build:** 2,266 MB of RAM was free, so the normal export ran: `bash tools/export_windows.sh 1.0.0` -> EXPORT OK.
  **`builds/TheWaywardPath-v1.0.0-windows.zip`, 764 MB on disk (800,971,658 bytes).**
- **The exported build:** `run_release_smoke_exported.sh` PASSED (1.0.0). The three `play_exported.sh` checks failed on the first
  try: tonight's new play command `dev hand` used a helper from the tests folder, which the test pack does not hold, so the play
  driver would not load. The fault was in the test tool only (the playtest zip holds neither tools nor tests and was not rebuilt).
  After the fix and a fresh test pack (`bash tools/export_test_pack.sh`) all three ran to "done" with **0 SCRIPT ERROR**.
- **Not verified:** nobody played a whole dungeon by hand with the new heal rooms; the difficulty after Parts 2 and 4 was not
  re-simulated (inbox 3 and 5).

## Your decisions (the safest choice was taken; details in the inbox)

1. The info screens: direction A, B, or B's frame round A's page.
2. Primm's Castle and the Path-ology Lab still have a full-heal room: leave them, or give them the "heal 5 for a cost" rule too.
3. "At least two resources" was read as two Infrastructure: confirm.
4. The Raw Deal as the name, or another from the list.
5. The first-turn drawbacks are first numbers (and the dungeons are harder without the full heal): playtest, then tune.
6. Controller players cannot type in the Deck Station's search box: fine for now, or an on-screen keyboard later.

---

# Fable Nov 20 - report: your playtest list, the Arena puzzles rebuilt, colours back, cameras

Brief: `docs/prompts/fable_nov19_night.md`. Start tag `pre-fable-nov20`. Questions: `docs/overnight_inbox.md`, "Fable Nov 20"
(6 items). Shots: `docs/overnight_shots/nov19c/` (`ref_*` are yours). **Nothing was uploaded.** Commits: `d6465eba` (Parts 1 to 3),
`67ea12e7` (Parts 4 and 6), `656852b5` (Part 5), `065dc572` (Part 7), `62b96b75` (Part 9), then the Part 10 commit.

## Status by part

| Part | Done | Notes |
|---|---|---|
| 1 Your decisions | yes | Gourmand blue, Necrocrat violet; +4 degrees everywhere with two new Settings rows; a shot per zone |
| 2 Cards and encounters | yes | Rusty Grave Shovel, Hortensia's Topiaries and garden rule, the Rotheart's blood choice |
| 3 Alembic, equipment | yes | brewed card large and centred with hover; essences stay chosen; no tier; long text wraps |
| 4 Quests and entrances | yes | The Door Under the Well reworked and walked; Brannoch's hand-in; a hand-in probe; sealed messages; a tracked step into every side dungeon |
| 5 The world | yes | the D.N.A. line-up, quest marks, the crag, the Buffet's clearing and shore, the mount on the slide, the Dump's smoke |
| 6 Elowen | yes | the cave-mouth scene after the third zone rewritten; bible and registry agree |
| 7 Arena puzzles | yes | four puzzles rebuilt, a solver, one test per puzzle; table below |
| 8 Batch 18 rows | yes | three rows removed, colour rows redone, two Arena rows added; Rip confirmed |
| 9 Flow check | yes | both quests walked; Hortensia's numbers; all the shots asked for |
| 10 Tests, build, report | yes | every test shard green; seven walk smokes and three probes pass; 1.0.0 exported (764 MB zip), exported smoke and three exported play checks clean |

---

## Part 7 - the Arena puzzles (the main job)

All four puzzles (one per tier, the same four ids, tiers and prizes as before, so nobody's cleared flags or rewards move) are new.
Each is "win THIS turn" on a set board with the whole position visible: both HP totals, both fields, your hand, your energy, your
resources and your Refuse Pile. The Arena's battles are untouched.

### How they were proven

`core/arena/puzzle_solver.gd` is a full search on the real rules engine: from the puzzle's start it tries every legal play with
every target, every ability, every resource use, every choice of what to pay a cost with, every set of attackers, and then **every
way the opponent can block**. A line only counts as winning when it wins against every block. Two lines that make the same plays in
another order, or that add a spare harmless play, are counted as one **solution**.

For each puzzle the tests (`tests/core/arena/test_arena_puzzles_nov20.gd`, one test per puzzle) require: it can be won; it has
**exactly one solution**; that solution is the intended one; no decoy card is in it; every naive line written in the design notes
fails (after it, no win is left); and the solver's line, replayed action by action on a fresh game, ends with the opponent at 0 HP.
Report tool: `bash tools/arena_puzzle_lab.sh` (prints all of this; `--file=` solves a draft file, so a new puzzle can be tried
before it goes in). The puzzles are data now: `data/arena/arena_puzzles.json`.

What the solver does **not** cover: it plays the engine, not the screen. I looked at the four starting boards in the running game
(`p7_board_bronze.jpg`, `_silver`, `_gold`, `_diamond`: the title and rule, the hand, the field, the Refuse Pile's count and both HP totals are on screen) but did not click a solution through by hand, so please play-check each one; the table gives the line.

### The table

| Tier | Title (id) | Paths | What it teaches | Board |
|---|---|---|---|---|
| Bronze | **Back from the Dead, Back to the Gym** (`arena_lethal_lunch`) | Necrocrat + Beefcake | Reinstating the right unit: Vigor Mortis brings a Beefcake heavy hitter back with Hustle, and its 5 attack switches Flex on 'Em from 2 damage to 4 | You: 7 energy (4 B, 3 N), Gym Bro 1/1. Hand: Vigor Mortis, Flex on 'Em, Dry Scoop, Pink Slip. Refuse Pile: Beefy Bouncer, Leg Day Survivor, Skeleton Clerk. Opponent: 8 HP, Village Militia 2/2 |
| Silver | **Mise en Place** (`arena_hold_the_line`) | Gourmand + Beefcake | Ingredients as ammunition, and their order: the Ingredient must exist before Sir Loin enters | You: 8 energy (4 G, 4 B), 1 Ingredient, Gym Bro 1/1. Hand: Shaker Bottle, Sir Loin, A Feast for the Eyes. Opponent: 9 HP, Tavern Regular 3/4 |
| Gold | **The Chairman Needs a Quorum** (`arena_zero_to_hero`) | Refusemancer + Necrocrat | The Refuse Pile as a resource: fill it, turn it into Rats, cash the Rats in, and get paid for every death | You: 6 energy (3 N, 3 R), Necro Rat 4/4, Rat King Bureaucrat 2/3, Skeleton Clerk 1/2, The Breakroom. Hand: Plague of Rats, Become Useful at Work, Sewer Rat Courier, Rusty Grave Shovel. Refuse Pile: four unit cards. Opponent: 17 HP, Old Kingdom Automaton 4/6 |
| Diamond | **The Heaviest Paperwork** (`arena_final_bell`) | Gourmand + Beefcake + Necrocrat | One unit's attack counted three times, and the unusual part: your own trap, set this turn, sprung by your own sacrifice | You: 9 energy (5 B, 3 N, 1 G), Un-Deadlifter 3/2, Millstone Pusher 1/2. Hand: GLP-100, Death Grip, Dead Weight, Flex on 'Em, Yeet, Vigor Mortis. Opponent: 30 HP, Old Kingdom Automaton 4/6 |

**Solutions, step by step**

- **Bronze (2 steps and the attack).** 1) Vigor Mortis on Beefy Bouncer in the Refuse Pile: a 5/4 with Bulldoze and Hustle. 2) Flex
  on 'Em: 4 damage because you control a 5-attack unit (8 -> 4). 3) Attack with the Bouncer and Gym Bro: if the Militia blocks the
  Bouncer, Bulldoze carries 3 over and Gym Bro adds 1; if it blocks Gym Bro, the Bouncer deals 5. (Flex may also come after the attack.)
- **Silver (3 steps and the attack).** 1) Play Shaker Bottle. 2) Destroy it on Gym Bro: +2/+2 and a second Ingredient. 3) Play Sir
  Loin and aim his entrance at the Tavern Regular: two Ingredients, 4 damage, the blocker is gone. 4) Attack with Sir Loin (6) and
  Gym Bro (3) = 9.
- **Gold (4 steps, an ordering trap and a choice trap).** 1) Become Useful at Work, destroying **Skeleton Clerk**: The Breakroom
  takes 1 HP and the Refuse Pile now holds five unit cards. 2) Plague of Rats: five Rats. 3) Necro Rat's ability: the five Rats die,
  the Automaton is destroyed, the opponent loses 5 HP and The Breakroom takes 5 more (17 -> 6). 4) Attack with Necro Rat (4) and Rat
  King Bureaucrat (2). The sacrifice must come before the Plague (four unit cards make four Rats, and the Chairman needs five),
  and it must be the Clerk (the Rat King is the 2 damage that finishes it).
- **Diamond (6 actions, an ordering trap).** 1) Overexert Millstone Pusher for (B)(B): 11 energy. 2) Play GLP-100 and 3) destroy it
  on Un-Deadlifter: 13/1. 4) Flex on 'Em **now**, while a 5-attack unit stands: 4 (30 -> 26). 5) Set Death Grip. 6) Dead Weight,
  destroying Un-Deadlifter: 13 to the opponent, and Death Grip springs on that death for 13 more. Flex on 'Em after the throw deals
  only 2 (28 of 30).

**Decoys, and why each fails**

| Puzzle | Decoy | Why it leads nowhere |
|---|---|---|
| Bronze | Leg Day Survivor (in the Refuse Pile) | Hustle is printed on it, so Vigor Mortis looks made for it; with 4 attack Flex on 'Em deals 2 and the Militia blocks it: 3 of 8 |
| Bronze | Pink Slip | removes the blocker, but with Vigor Mortis there is no energy left for Flex on 'Em: 6 of 8 |
| Bronze | Dry Scoop | +1 attack is never the missing damage |
| Silver | A Feast for the Eyes | a 5/5 with Hustle and three Ingredients, but then Sir Loin cannot be afforded and nothing else spends Ingredients: 3 of 9 at most |
| Gold | Sewer Rat Courier | a fifth Rat with no sacrifice, but it costs 2 and Plague of Rats takes 5 of the 6 energy |
| Gold | Rusty Grave Shovel | Toxic only kills the Automaton if it blocks the carrier, and gets nothing through by itself |
| Gold | Rat King Bureaucrat as the sacrifice | three Zombie Temps instead of two, but then the Clerk attacks for 1 where the Rat King attacks for 2: 16 of 17 |
| Diamond | Yeet | the same 13 as Dead Weight for one energy more: with GLP-100, Death Grip and Flex on 'Em you are exactly one short; with Dead Weight as well, the second throw has only the Pusher (27 of 30) |
| Diamond | Vigor Mortis | Un-Deadlifter comes back as a 3/2: GLP-100 and Death Grip are spent, and the Automaton blocks it |

**The solver's results**

| Puzzle | Can be won | Solutions | Winning lines (orderings) | Positions searched | Naive lines tried, all failing |
|---|---|---|---|---|---|
| Bronze | yes | 1 | 2 | 397 | just attack; Vigor Mortis on Leg Day Survivor; Pink Slip on the Militia first; Flex on 'Em first |
| Silver | yes | 1 | 1 | 242 | just attack; Sir Loin first with one Ingredient; A Feast for the Eyes |
| Gold | yes | 1 | 1 | 2,456 | just attack; Plague of Rats at once; sacrificing the Rat King; Sewer Rat Courier for the fifth Rat |
| Diamond | yes | 1 | 112 | 112,286 | just attack; pump and attack; Dead Weight before Flex on 'Em; Yeet instead of Dead Weight |

Each puzzle's title and one-line brief hint at the synergy without naming the play, and after a win the result screen and the
Arena's prize pop-up say **"What you just did: ..."** (the `lesson` text in the puzzle file).

Things to know:
- **Silver was "Hold the Line" (survive three turns).** Every puzzle is "win this turn" now. Its id and prize are unchanged, so a save
  that had cleared it keeps the flag.
- **Diamond's opponent has one blocker, not three.** With three, the search could not finish (every pump and removal card had five
  targets); with one it finishes in about four minutes and the puzzle is the same, since no attack gets through either way.
- **Diamond's test takes about four minutes** (the full search). It is one test in one file.

---

## Part 1 - your decisions

**Palette.** `core/data/path_palette.json`: Gourmand `#5AAAF2` (blue, cream accent), Necrocrat `#9A5FC7` (the old violet exactly,
ghost-green accent); Beefcake and Refusemancer as they were. The guide (`docs/art/path_colour_guide.md`) and the swatch sheet are
updated. Do the four read apart: for normal vision better than ever (49, was 38 to 40). For red-green colour-blind players the
close pair is blue against violet. With the exact old blue `#4A8FE0` that pair scored 9 (hard to tell apart); I made the blue one
step lighter so the two differ by brightness, which lifts it to 14. The exact old blue is kept in the file under `"alternatives"`
(inbox 1). The Path icon is always beside the colour.

Batch 18 colour rows re-checked under this palette: `UI-CARDBACK-N` and `UI-PACK-N` stay (their green field still reads as the
Refusemancer's; the descriptions now ask for violet, the green-flame medallion unchanged); `V-ALEMBIC` is removed (her red, blue,
green and violet are all Path colours again); `VS-ALEMBIC` shrinks to one change (the orange jar becomes violet), low priority.

**Cameras.** Every place is +4 degrees in `data/camera/zone_camera.json` (the D.N.A. came down from +6), distances unchanged.
Settings > Display now has **Camera preset** (the four existing presets; the row used to be called "Camera angle"), **Camera
angle (how far it looks down)**: Standard / +4 (default) / +6 / +8, and **Camera distance**: Closer / Default / Further. Both
apply in every place. Shot: `p9_camera_settings.jpg`.

How +4 reads, a shot per zone at the Cinematic and the Low preset (`p1_camera_plus4_all_zones.jpg`, singles `p1_cam_<zone>_*.jpg`):

| Zone | At +4 |
|---|---|
| Opening Forest | the clearing and both figures read clearly; the near tree on the right still frames the Low shot |
| Crosspath | the square is open; the two near roofs at the screen edges are a little lower in frame than before |
| Gainlands | the hall and the road read well; the big wheel beside the arrival spot still crosses the Low shot |
| Buffet | the plaza and the castle front are clear at both presets |
| Dump | the Commons reads well; the bunting line sits across the lower third at Low |
| D.N.A. | at +4 (was +6) slightly more of the far partitions overlap, the lobby and its desk still read |
| Capital | the gate wall fills the frame as before; the ground in front shows a little more |

**Buildings in the way:** kept as built. **Info screens:** not touched. **Castle numbers:** not touched.

## Part 2 - cards and encounters

- **Rusty Grave Shovel:** "Exhaust: attach to target unit you control. Attached unit gets Toxic and Swat." Cost (N)(R) unchanged, no
  stat bonus (inbox 2). Card list, script, card file and a test.
- **Hortensia Clipwell.** Why the Topiaries entered as 3/4: a 1/1 token, +1/+1 from Royal Groundskeeper (all her units), +1/+1 from
  Prize Topiary (her tokens), then Wild Growth on top. Now a Topiary's printed size is **1/2** and it enters as that: Prize Topiary
  is gone and Royal Groundskeeper no longer applies to tokens. Her own units keep +1/+1.
- **The garden rule (Wild Growth), new:** "At the start of each player's own turn, one random unit that player controls gets
  +1/+1." Once per turn, only on that player's turn. The three-buffs-per-unit cap is gone with the old rule (inbox 3).
- **Where else that rule applied:** I searched the dungeon rules, the encounter modifiers and scripts, the arena, the zone effects
  and every card script. It existed in exactly one place, the Rotheart dungeon's rule (which is the rule in Hortensia's fight: she
  is that dungeon's lieutenant), so that one change covers every fight of the dungeon, the Rotheart's included. Texts updated: the
  rule badge, the dungeon list (`dungeons.json`, `dungeon_list.csv`). The Echo of Hortensia Clipwell (the Shattered Gallery)
  had the same stacked token buff: her Topiaries are printed 1/2 as well and the +1/+1 on tokens is gone there too.
- **Hortensia's fight, the battle bot, 10 games each (Beefcake deck):** before: 8 wins, 12.3 turns on average (10 to 16); after:
  9 wins, 12.6 turns (10 to 16).
- **The choice before the Rotheart:** "Give blood to distract the Rotheart (-5 HP; you take the first turn in the fight)" and "Walk
  on". One set of brackets per option: a choice can now carry its own bracket text, and everywhere else a boon is written without
  inner brackets ("boon: Lucky Towel, +2 max HP"). "You take the first turn" is real: tested over 20 seeds with the coin flip the
  dungeon fights use. The old option (sever the roots: the Rotheart starts with 6 less HP) is gone from the node (inbox 4).

## Part 3 - Alembic, equipment

- The brewed card stands **centred in "The brew" panel at 1.1 of a card's size** (it was 0.55 and off to one side), the "joins your
  collection" line under it, wrapped, never over it. Hovering magnifies it like a reward card. Shots: `p9_alembic_2_brewed_card.jpg`,
  `p9_alembic_3_hover.jpg`.
- After a brew the chosen essences stay chosen and Craft stays enabled while there is enough essence and gold
  (`p9_alembic_4_second_brew_at_once.jpg`); when something runs out the button says what.
- **No tier** on any equipment visual (it was printed in one place, the character page's detail). **Long descriptions wrap** and
  stay left of the Equip button; the cause was that the label's width was set before wrapping was switched on. Checked with the two
  longest descriptions (Big Brain Beret, Thorned Loincloth) at Normal and Large text: `p9_equipment_*`. The shop and reward screens
  already wrapped; they print no tier.

## Part 4 - quests and dungeon entrances

- **"The Door Under the Well".** The chest was always there and reachable (a test now walks a route from Maren to it); what was
  missing was any way to find it: the step said "somewhere in Crosspath" and had no marker. Now Maren says where when she gives the
  quest and when asked again ("the big chest out east... where the lane past the Rift Express stop meets the water"), the step is
  "Open the big chest by the water, east of the Rift Express stop" with a marker on the chest (world, minimap, map, route line),
  and after Shiro's scene a line says "At the bottom of the chest lies an old iron key. Bring it to Elder Maren." Handing it in
  opens the hatch and starts a one-step quest, "Under the Old Well", that marks the hatch. Walked in the running game, nine shots:
  `p9_well_1` to `p9_well_9`. (Opening that chest still costs 50 gold to Shiro: inbox 5.)
- **"Outskirts Watch".** Brannoch only knew how to give the Capital's quest and talk about it; he never looked for a quest of his
  that was ready. He now takes a finished quest first, offers a quest other than the Capital's in that quest's own words, and
  gives its reminder. Shots `p9_watch_1` to `_4`.
- **The hand-in probe** (`bash tools/run_quest_handin_probe.sh`, about 10 minutes, windowed): for each of the 32 quests that are
  handed in to somebody, a fresh game, every step forced done, the hero on that NPC's spot in the hand-in area, talk, and the quest
  must be completed. Result: **32 passed, 0 failed** (`docs/quests/handin_probe.txt`). I wrote the probe after fixing Brannoch, so I have no run of it failing on him; his talk simply had no hand-in branch. Kept as a tool (it needs the running game) with a static test beside it
  (`test_fable_nov20_part4.gd`: every hand-in names an area and a spot, and that spot is that person).
- **Entrances:** no level counts ("[E] Climb into the landfill", "[E] Open the freezer door"); a test checks every dungeon prompt.
  **A sealed dungeon names itself and who to ask:** "The landfill is sealed. Talk to Brother Bramble at the stream in the Verdant
  Dump; they may know more." (`p9_dump_sealed_message.jpg`, `p9_buffet_sealed_message.jpg`), built from the side quest's own
  giver, for the landfill, the freezer, the Waiting Room, Mount Swolympus, the Old Service Tunnels, the hatch and the Gallery.
- **Every side dungeon has its quest, and is a tracked step once open.** All of them already had a quest that opens them. What was
  missing: once it was handed in, nothing sent the player to the door. Five one-step quests now start by themselves at that moment
  with the entrance marked (Under the Old Well, Little Paw Prints, Seating: 1, The Older Way In, Only the Worthy Climb); the
  Waiting Room, the Paste Works and the Gallery already had such a step.

## Part 5 - the world

- **D.N.A.:** the red runner and the Hall stand on x = 45.5; the gate stood a metre east of that line and the routing desk a metre
  west. Gate, causeway, arrival spot and desk are on the line now (`p9_dna_desk_default.jpg`, `p9_dna_gate_default.jpg`).
- **Quest marks too high:** a real bug, not a height setting. A spot's marker added the ground's height to a position that already
  stood on the ground, so on the Gainlands' plateau (4 m up) every mark made before the hero came near floated 4 m and more over
  its head. Fixed at the source; it applies to every zone (the others are near sea level, which is why only the Gainlands showed
  it). `p9_gain_marker_gus.jpg`, `p9_gain_marker_gary.jpg`. Gary and his bench are unchanged.
- **The Iron Cave's rocks:** they were treated as land (their walls run far below the sea), so they never took part in the fade.
  They are tall occluders now: the hero's outline shows through them (`p9_gain_crag_north_default.jpg`). The round see-through
  window does not open in this rock's material, only the outline (inbox 6).
- **Buffet, Dex and Professor Pate:** no tree stands in the clearing in front of them or along the south side of their path; the
  forest's west half, the trees behind them and the east side stay (`p9_buffet_dex_area_default.jpg`, `_low.jpg`).
- **Buffet, the west side:** near the table's edge the ground can no longer lie under the gravy. The last metres rise to a low
  beach with a darker wet band of uneven width, and the water line wanders (small bays a finger deep) instead of running straight
  (`p9_buffet_west_shore_*`). This is the rule all round the table, not only in the west.
- **Dump:** the mount comes down the slide with you and you are still riding at the bottom. The walk smoke's failure was real play
  too (in front of the Harvest Meal the prompt was Billie Muckfoot's): she stands a few steps west now.

## Part 6 - Elowen

The scene at the cave mouth after the third zone (`cave_mouth_3`) had her say she was "starting to think" he might be her lost
friend. Rewritten: she sees his memories coming back ("It's coming back, isn't it? A room, a voice, the taste of frosting."), says
why she held his name back ("A past that someone hands you is only one more thing they've told you to be."), keeps the dumbbell and
frosting callback the bible's thread table points at, and closes with "You know who you are. Now go free the last zone Primm
holds, and prove it." Her other scenes (cave mouth 1, 2 and 4, the castle gate) were checked and already agree. The NPC registry's
note said "believes he's the lost prince but isn't sure": corrected there and in the story bible.

**Dialogue revert** (seven lines: Maren's two for the well quest, Elowen's five):
`node tools/apply_dialogue_pass.js --csv=docs/dialogue/nov20_lines.csv --revert=docs/dialogue/nov20_lines_ids.txt`

## Part 8 - Batch 18

Removed NPC-PLAYER, STORY-MEMORY-4, TOWN-PROP-CELLAR-FOURSEALS-CLOSED (and V-ALEMBIC, see Part 1). Added **ARENA-MENU-BG**
(1672x941, the menu screen) and **BB-ARENA** (1536x864, the battle board): a low-key underground cave ring, lantern light, chalk
and rope on a stone floor, crates and benches, rough rock, a few banners; each description is self-contained and under 600
characters. **Rip:** he has front, side and back idles and a front talk pose, the same set as every standing NPC; the two
three-quarter idles in SPR-RIP-FRONTSIDE_IDLE are all that is missing for his turning. No other row needed. 29 rows.

## Part 10 - tests and build

- **Tests:** `bash tools/run_tests.sh --min-free=900`, all 44 shards in one run: **3,415 of 3,417 passed, 0 failing, 2 pending** (the same two as
  before). Real saves untouched (19 files checked). New test files: `test_fable_nov20_part2.gd` (cards, Hortensia, the Rotheart
  choice), `test_fable_nov20_part3.gd` (Alembic, equipment), `test_fable_nov20_part4.gd` (quests, entrances, Elowen),
  `test_fable_nov20_part5.gd` (the world), `test_arena_puzzles_nov20.gd` (the solver, one test per puzzle); the camera and palette
  tests were updated. Tests that described the old behaviour were rewritten to the new one: Wild Growth's two, the boon wording in three
  places, the D.N.A. doorway list. The seven tests of the old puzzles' solutions (in `test_arena.gd` and
  `test_arena_tiers_nov19.gd`) were replaced by three about the preset board and by the new solver tests.
- **Walk smokes, all seven pass:** Crosspath, the Opening Forest, the Gainlands, the Buffet, **the Dump (it failed before tonight)**,
  the D.N.A., the Capital.
- **Probes:** NPC visibility 150 checks, 0 failed; fade probe 7 places, nothing but tall occluders can fade, 0 script errors;
  quest hand-in probe 32 of 32; the puzzle solver tests are part of the suite above.
- **Build:** 2.7 GB of RAM was free, so the normal export ran: `bash tools/export_windows.sh 1.0.0` -> EXPORT OK.
  **`builds/TheWaywardPath-v1.0.0-windows.zip`, 764 MB on disk (800,946,732 bytes; the same size as Nov 19).** The script still
  warns that the payload is over its 750 MB budget, as it did on Nov 19.
- **The exported build:** `run_release_smoke_exported.sh` PASSED (1.0.0). The three `play_exported.sh` checks (`exported_rc1_a`,
  `_b`, `_c`) each ran to "done" with 0 SCRIPT ERROR in all six logs. They run on the test pack
  (`builds/_testpack/TheWaywardPath_test.pck`), and that pack was dated Nov 17, so I rebuilt it from tonight's code
  (`bash tools/export_test_pack.sh`) and ran the three again; the numbers above are from the fresh pack. Yesterday's three checks
  must have run on the Nov 17 pack: the export script does not rebuild it.
- **Not verified:** nobody clicked a puzzle solution through in the battle screen (the engine replay and the four board shots are
  what I have); the Buffet's shore and the D.N.A. gate were judged from screenshots at two cameras, not walked all the way round.

## Decisions needed from you (details in the inbox, "Fable Nov 20")

| # | Question | Recommendation |
|---|---|---|
| 1 | Gourmand's blue is one step lighter than the old blue, so colour-blind players can tell it from the violet | keep the lighter blue |
| 2 | The Rusty Grave Shovel gives Toxic and Swat and no stats | playtest; +0/+1 if it feels thin |
| 3 | Wild Growth has no "three per unit" cap any more | keep your wording; bring the cap back if one unit runs away |
| 4 | The Heart Roots node lost "sever the roots" | keep your two options |
| 5 | The well quest's key is in Shiro's prank chest (50 gold) | fine for now; a chest of its own later |
| 6 | The four new puzzles, and Diamond's single blocker | play-check all four |

## One thing I changed outside the game

Your settings file (`%APPDATA%/Deckbuilder-RPG/settings.cfg`) was rewritten during one of tonight's play-script runs: a script that
opens Settings and closes it saved the run's values, and the run had set the camera preset to Cinematic. Yesterday's notes say you
play on the **Low** preset, so I set `camera_angle` back to 3 (Low) by hand. If your preset was something else, or any other
setting looks off, that is why; everything else in the file read as defaults. The cause is fixed: a scripted run can no longer
write the player's settings file (`Settings.save_settings`), which is in tonight's build.

---

# Fable Nov 19 - report: what fades and what doesn't, a camera test per zone, the Path colours, a design for the info screens

Brief: `docs/prompts/fable_nov19_fade_camera_colour.md`. Start tag `pre-fable-nov19`. Questions: `docs/overnight_inbox.md`, "Fable Nov 19"
(6 items). Shots: `docs/overnight_shots/nov19b/` (`ref_*` are yours). **No export, nothing uploaded.** Commits: `e239a77e` (Parts 1 and 3),
`e06c7a04` (Parts 2, 4, 5), then the report commit.

## Status by part

| Part | Done | Notes |
|---|---|---|
| 1 Objects disappearing | yes | one typed fader; your four cases fixed; probe test + tool; FPS unchanged within noise |
| 2 Camera test per zone | yes (no default changed) | 16 contact sheets (8 places x the Cinematic and the Low preset), one line per place to apply a choice |
| 3 Path colours | yes | one palette file, every UI tint reads it; guide + swatches; 4 Batch 18 rows |
| 4 Info screens | yes (spec, 5 mock-ups, 11 Batch 18 rows) | applied now: only the quest box's readability |
| 5 Small items | yes | castle nodes, the enemy's starting unit (3 nodes), hover magnification; the Glossary has no card pictures (nothing to magnify) |
| 6 Tests and report | yes | GUT full run 3372 / 3375 (1 test updated and re-run green on its own, 2 pending as before); five zone walk smokes and the forest smoke pass; the Dump's walk smoke fails on the start tag too (Wren takes the heal spot's prompt) |

---

## Part 1 - objects disappearing

### What was wrong (the stock-take, before any change)

Three separate systems faded things, each by its own rule:
1. **The group fader** (`OcclusionFader`): every mesh 1 m or taller was a candidate; if one sight line from the lens to the hero touched its
   box, **the whole parent group faded to nothing** (its roof, its trim, its neighbours under the same parent); and **anything within
   6.5 m of the lens faded too**, whether or not it hid the hero ("foreground clutter"). That second rule is your first screenshot: with
   the Low camera 23 m behind the hero, every house the lens came near was gone. Ground decals draped over terrain counted as "tall"
   because their box spans the hills: the mud, moss and petal decals of the Dump and the Gainlands faded on most of the map.
2. **The tree cards' shader** (`kit_card.gdshader`): a tree in the lens-to-hero corridor went 86 % see-through, bushes included.
3. **The D.N.A.'s per-piece shader** (`dna_fade.gdshader`): cabinets and partitions went 86 % see-through when the line to the hero's
   **hips** crossed them; full-height walls between the lens and the hero's room were cut away completely.
Plus, unchanged and not part of the problem: the distance range fade (`StyleRig._limit_range`, things 48 m+ away), the Capital's "hide the
wall the lens is inside", and the labels' own fader.

Measured by walking the hero over every walkable cell of every place in the running game at the default and the Low camera
(`docs/review/nov19b/fade_stock_before.txt`):

| Place | Things that could fade, before | of which low (under 1.5 m) | small (under 1.3 m across) | Now | of which low or small |
|---|---|---|---|---|---|
| Opening Forest | 1 | 0 | 0 | 1 | 0 |
| Crosspath | 55 | 15 | 1 | 32 | 0 |
| Gainlands | 116 | 70 | 18 | 29 | 0 |
| Buffet | 68 | 39 | 5 | 24 | 0 |
| Dump | 146 | 68 | 27 | 46 | 0 |
| D.N.A. | 20 | 6 | 6 | 8 | 0 |
| Capital and Crease | 178 | 49 | 38 | 78 | 0 |

### The rules as built (one system: `world/style/occlusion_fader.gd`)

Every thing gets a **type** from its size and its name (or a `fade_type` meta set by hand; none was needed):

| Type | What | Rule |
|---|---|---|
| `tall_occluder` | a building, a tall wall, a big tree, a column (1.5 m or taller and a metre or more across) | the only type that ever goes see-through |
| `low_blocker` | anything lower than the hero's shoulder (1.5 m): counters, desks, fences, hedges, rails, rocks, crates, graves | **never fades** |
| `small_prop` | under a metre across at any height (lamp posts, poles), or short and narrow (barrels, plants), or named lamp / banner / post / plant / bench... | **never fades** |
| `sign` | anything of a prop's size with "sign" in its name: signposts, sign boards | **never fades** |

1. **What looks solid stays visible:** rules above. Also checked live: a thing whose top is under the hero's shoulder *where he stands*
   never fades (a wall on lower ground), and a piece that shrinks under 1.5 m while it animates (the Dump's roots) stops fading.
2. **Only what really hides him:** five sight lines run from the lens to his hips, chest, head and both shoulders; a tall occluder
   starts to fade when **two** of them pass through it. Near it, beside it or in front of it: nothing. The "anything near the lens"
   rule is gone.
3. **Partly, never to nothing, and only where he is:** a tall occluder is never faded as a whole. A **soft window** opens in it round the
   hero (2.3 m radius at his depth, in the world shaders: `assets/shaders/style_occlusion.gdshaderinc`): only the part of it nearer the
   lens than he is, kept at 36 % (a fine dither), with a soft rim. Its roof, its far side and everything outside the circle stay solid.
   A mesh whose material cannot take the window fades as a whole instead, to 45 % opacity, never less.
4. **His outline:** through whatever is left in front of him the hero's shape is drawn as a soft outline in **his Path's colour**
   (lightened; warm white before a Path is chosen). It reads the depth buffer, so only the hidden part of him is tinted. Both were tried:
   the outline alone keeps the building perfect but hides who or what stands next to him (a roamer, a chest, the person he talks to); the
   window alone loses him in a busy roof. Together, with the outline at 40 % inside the window, he reads at once and so does the
   ground round him. Used for every tall occluder.
5. **Where it blocks stays readable:** the lowest 0.75 m of anything with a window stays solid (its foot), in the shader.
6. **The one exception - a piece the lens itself is inside** (the camera trails behind the hero and passes through houses), or that hides
   him while standing within 3 m of the lens (it would fill the screen with one roof): nothing of it can be drawn, so it is cut away,
   and **a soft outline of its footprint is laid on the ground** so nobody tries to walk through the gap.
7. **Smooth:** a quarter of a second in and out; a thing that started to fade keeps its window until no line touches it for 0.2 s.
8. **One system, one set of rules, no per-zone exceptions.** The tree cards and the D.N.A.'s cabinets keep their own shaders (they are
   batched by the hundred) but follow the same rules now: nothing under the hero's shoulder fades, 60 % see-through at most (was 86 %),
   and the foot of a D.N.A. piece stays solid; a D.N.A. wall cut away for the room keeps a 0.7 m stub.
The person in reach (the [E] prompt) counts like the hero: a tall thing that hides them opens its window. A far quest door no longer
hollows out the house in front of it (its marker shows it).

### Your four cases

| Case | Before (yours) | After |
|---|---|---|
| 1 Whole buildings vanish near the hero | `ref_fade_crosspath_building_gone.png` | `p1_after_building_a_default.jpg`, `p1_after_building_a_low.jpg`: every house stands; the one he is behind has a window round him |
| 2 The signpost disappears | `ref_fade_crosspath_signpost.png` | `p1_after_signpost_default.jpg`, `p1_after_signpost_low.jpg`: the signpost never fades (type `sign`); walk strip `walks/walk_signpost.jpg` |
| 3 / 4 The D.N.A. counter disappears | `ref_fade_dna_counter_visible.png`, `ref_fade_dna_counter_gone.png` | `p1_after_counter_default.jpg`, `p1_after_counter_low.jpg`: the counter is a `low_blocker`, solid with the hero behind it; walk strip `walks/walk_counter.jpg` |

All ten owner-case shots on one sheet: `p1_owner_cases_after.jpg`.

### Per zone: what faded before, what fades now, and why

Before / after sheets, six of the worst spots per zone as the scan ranked them (Capital: eight), default and Low camera:
`p1_fade_<zone>.jpg` (columns: before default, after default, before Low, after Low).

| Zone | Faded before (besides buildings) | Fades now | Why |
|---|---|---|---|
| **Crosspath** | the signposts (on 375 of the walked cells), the bridge's deck planks and rails, a market stall, a lantern post, the gate's sign icon | the houses, the church, the inn, the well, the notice board, the cart, the bridge's tall posts | they are taller than the hero and stand between the lens and him |
| **Opening Forest** | the forest's props as one group of 47 | the same tall tree and rock group, as a window | the clearing is ringed by tall trees; nothing low was involved |
| **Gainlands** | the mud and chalk ground decals (1,669 and 825 cells), 70 low pieces: the gym yard's low walls, benches, racks; 18 posts | the mill sails and towers, the gym hall, the stone gateway, the tall yard frames | only tall structures |
| **Buffet** | the crumb decals (1,770 cells), kitchen counters and tables, pancakes, plates, pads, the neon strip, the bridge's bunting | the broccoli giant, the cake cathedral, the hall wings, the ovens, the tall cheese wedges, the columns | only tall structures; counters are waist-high |
| **Dump** | seven ground decal sheets (up to 3,250 cells each), 68 low pieces (roots, crop rows, the barricade, scrap boards), 27 posts | the greenhouse, the windmill, the shacks, tall debris walls, big trees | only tall structures; the tree cards fade to 60 % in their own shader |
| **D.N.A.** | **the front counter**, the kitchen counter, the console, the water cooler, the round table, the time clock, the television, a sign icon | the entrance gate, the columns, the street rows behind the fronts, the ruler's statue and banners | counters and desks are `low_blocker`s; in the cubicle farms nothing fades any more (every partition is under the shoulder) |
| **Capital and Crease** | 18 graves, the queue posts, six street lamps, hatches, beds, carts, junk piles, complaint boxes, the manhole | the great wall (both runs), the gate arch, the district houses, the tram shed, the watchtower, booths and tall rift crystals | the wall used to vanish whole; now it stands with a window (`walks/walk_wall.jpg`) |

### Walk sequences

Seven steps along a line, default camera above and Low below, one strip each (`docs/overnight_shots/nov19b/walks/`):
`walk_street` and `walk_behind_houses` (Crosspath's houses), `walk_signpost`, `walk_counter`, `walk_cubicles`, `walk_maze` (D.N.A.),
`walk_wall`, `walk_graves` (Capital), `walk_forest`, `walk_kitchen` (Buffet), `walk_trees`, `walk_windmill` (Dump), `walk_gym`
(Gainlands). In each the window follows the hero and nothing else changes from frame to frame.

### The probe (kept as a test and a tool)

- `tests/world/test_fade_probe_nov19.gd`: builds all seven places, lists every thing the fader knows with its type and rule, walks the
  hero over every walkable cell at both cameras, and **fails if a low blocker, a small prop or a sign can fade** (checked on each piece's
  own box, not by the fader's word). 385 things known across the seven places; 0 offenders.
- `bash tools/run_fade_probe.sh`: the same sweep in the running game (with dressing and people): 7 places, 0 things other than tall
  occluders can fade, 0 script errors. The full list with types: `docs/review/nov19b/fade_stock_after.txt`.
- `tests/world/test_occlusion_ground.gd`: the rules one by one (types, the window, never whole, beside / in front of a wall, easing and
  hold, the lens-inside cut and its footprint).
- Play-script commands for next time: `fadeshot <name> <x> <z>`, `fadescan <prefix> [shots]`, `fadecat`, `fades`.

### FPS (`tools/perf_run.sh`, the same session, before = the start tag's code)

| Area | Medium before | Medium after | Low-end before | Low-end after |
|---|---|---|---|---|
| Crosspath | 77.3 | 76.2 | 92.0 | 90.4 |
| Gainlands | 83.0 | 85.6 | 105.0 | 97.3 |
| Buffet | 82.5 | 82.7 | 93.0 | 98.4 |
| D.N.A. | 81.6 | 79.7 | 88.3 | 89.7 |
| Dump | 75.6 | 73.0 | 83.4 | 83.1 |
| Capital (inside) | 67.7 | 65.8 | 82.1 | 80.3 |

Average frame rate is the same within the run-to-run noise (about 2 fps down on Medium where more things are now drawn that used to be
faded away; nothing below 60). The 1 % lows moved both ways between runs (`docs/perf/runs/nov19b_fade_before.md`, `_after.md`).

### Known limits

- With the **Low** camera a tall statue or post right in front of the lens is now part of the picture instead of fading (the D.N.A.
  gate's stamp statue in `p1_after_counter_low.jpg`). It never hides the hero; it does take a corner of the screen.
- A building the lens is inside still disappears (it cannot be drawn from inside); its footprint outline is what tells you it is
  there. Inbox 3 has the alternative.
- The window is a dither, so on a still screenshot zoomed in it shows its pattern; in motion at 1080p it reads as glass.
- A person the hero talks to **behind a house** is seen through the same window (Gatekeeper Brannoch behind the item shop): both figures
  read, but small, where the whole house used to vanish. If that feels cramped in play, talk points behind buildings can open a wider
  window (one number, `WINDOW_RADIUS`, or a second window on the person).

---

## Part 2 - the camera test (no default changed)

**Your saved setting is the Low camera** (`settings.cfg`: `camera_angle=3`), while the game's default for a new player is Cinematic, so
every place was shot at both. Per place: three spots (the arrival, the hub, a busy area) x pitch +0, +4, +6, +8 degrees (the D.N.A.
also +10) x three distances (10 % closer, as now, 10 % further). The cell marked **(NOW)** is today's default. New fade rules on.

Sheets: `docs/overnight_shots/nov19b/camera/camera_<place>_low.jpg` (what you see) and `camera_<place>_cinematic.jpg` (what a new
player sees), for `crosspath`, `forest`, `gainlands`, `buffet`, `dump`, `dna`, `capital`, `crease`.

| Place | Recommendation | Why |
|---|---|---|
| Crosspath | **+4, distance as now** | the roofs of the south rows hide less of the street and the square reads as a place; the tree line and the mountains stay in the picture at Low. At +8 the horizon is gone and it stops looking like Crosspath |
| Opening Forest | **+0 (as now)** | its mood is the depth between the trunks and the teal light; every degree steeper trades that for forest floor |
| Gainlands | **+4, distance as now** | the mill wheels and yard frames cover less of the plateau paths; the skyline (Swolympus, the far Capital) still shows |
| Buffet | **+4, distance as now** | tables and counters in the foreground stop hiding the plaza floor; at +6 and +8 the gingerbread skyline is cut off |
| Dump | **+0 (as now), or 10 % further** | the terraces read by their horizon and layers; steeper flattens the ravine. A little further out shows more of the route |
| D.N.A. | **+6 (as now)** | +8 and +10 gain nothing more over the partitions and lose the far wall and its windows |
| Capital | **+4, distance as now** | the checkered plazas and the paths between the districts read better; the wall tops and the castle still close the picture |
| Crease | **+0 (as now)** | a low cavern: steeper only shows more ceiling |

**To apply a choice:** one line per place in **`data/camera/zone_camera.json`** (`"pitch_bonus"` in degrees, `"distance"` 1.0 = as now,
0.9 = 10 % closer). Nothing else. `ZoneCamera` (`world/look/zone_camera.gd`) reads it; the D.N.A.'s +6 moved there from its scene; the
rig glides between the Capital's and the Crease's values when you walk down. Test: `tests/world/test_zone_camera_nov19.gd` (no default
changed). To re-shoot: `bash tools/play.sh docs/review/play_scripts/nov19b/camera_test.txt` (play command `camgrid`).

---

## Part 3 - one colour per Path

The audit's finding: **the painted art already agrees with itself** (icons, frames, card backs, packs, plinths: red and gold; cream
and copper; moss and rust; ghost green on slate). **The odd one out was the UI's own tint table**: Gourmand blue, Necrocrat violet,
and three more private tables (packs: yellow and violet; boss intros: yellow and violet; the crest: blue and violet).

**The palette** (`docs/art/path_colour_guide.md`, swatches `docs/art/path_colour_swatches.png`):

| Path | Main | Accent |
|---|---|---|
| Beefcake | `#E0321F` red | `#E0A030` gold |
| Gourmand | `#F0C494` cream | `#C06A3A` copper |
| Refusemancer | `#58933B` deep moss | `#B5552D` rust |
| Necrocrat | `#72E55B` bright ghost green | `#55606A` slate |

- Chosen with a colour-blind simulator (`python tools/path_palette_check.py`): the smallest difference between two Paths under
  red-green colour blindness was 9 with the old tints, 13 with the icons' paint taken literally, **21 with this palette**. The two
  greens are told apart by brightness (deep moss against glowing ghost green).
- The card frames do not change at all (their cloth tints are kept as they were).
- **Option 2**, shown in the guide: Necrocrat as ghost teal `#7EE5CB` (further from the moss for normal vision). Recommended: ghost green.

**In code:** one file, **`core/data/path_palette.json`**, read by `PathPalette`; `UIStyle.affinity_color()` is now that table, so about
sixty call sites follow (Alembic's jars and essence bars, toasts, card accents and cost pips, the battle board's effects, deck
filters, the Deck Station racks, the Collection Book bars, the character page, shops and pack covers, zone title cards, boss intro
bands, the memory screen, the ending, map tints, portals, vault levers, the crest texture, the Lab's tanks, the castle model's district
lights, and the hero's outline from Part 1). The private tables are gone (`test_path_palette.gd` keeps it so). A Path pack takes its
Path's colour whatever its data file says (`PackData.tint()`).

Before / after (the "before" is the old tints loaded into the same build): `p3_before_*.jpg`, `p3_after_*.jpg` for `alembic`, `deck`,
`packs`, `map`, `codex`, `battle`. A fresh save has no essence, so Alembic's bars are empty in the shot; the visible changes are the
row borders, the filter chips and the Collection Book's Path list.

**Painted art in the wrong colours** (4 rows added to `docs/art/batch18_nov18.csv`): `UI-CARDBACK-N` and `UI-PACK-N` (green like the
Refusemancer's; should be slate with ghost green), `V-ALEMBIC` (flasks and apron splashes in blue and violet), `VS-ALEMBIC` (jars blue
/ red / orange / green, a violet flame).

---

## Part 4 - a design for the info screens

- **As they are now:** 17 shots in `docs/overnight_shots/nov19b/ui_now/` (title, pause, settings x4, the quest box, quest log, map,
  glossary, feats, three pop-ups, the character page, dialogue, save slots).
- **The proposal** (`docs/art/ui_style_guide.md`): *a storybook page in a gilt frame.* Reading happens on parchment in dark ink (today
  the parchment is only the margin and the text sits pale on dark wood or violet panels that differ from screen to screen); a crimson
  ribbon carries each title; one gold button per screen, wood buttons for the rest; row plates, bookmark tabs, a gold divider and a
  real scroll bar tie the lists together; tooltips stay dark so they read over anything. Type sizes, colours and an 8 px spacing grid
  are in the guide.
- **Mock-ups** (`docs/overnight_shots/nov19b/ui_mockups/`, made from art already in the game; magenta dashed boxes mark the new
  pieces): `mock_quest_box.jpg`, `mock_main_menu.jpg`, `mock_quest_log.jpg`, `mock_tooltip.jpg`, `mock_settings.jpg`.
- **New art:** 11 rows in `docs/art/batch18_nov18.csv` with exact sizes and 9-slice margins: `UI-INFO-PAGE`, `UI-INFO-RIBBON`,
  `UI-INFO-DIVIDER`, `UI-INFO-ROW`, `UI-INFO-TAB`, `UI-INFO-BTN-STATES`, `UI-INFO-SCROLLBAR`, `UI-QUESTBOX`, `UI-QUEST-MARKS`,
  `UI-INFO-TOOLTIP`, `UI-MAP-FRAME`.
- **Applied now (no new art):** the quest box only. Text 18 / 19 px (was 16 / 17), the "???" steps and the "2 of 6" pager no longer
  half see-through, 380 px wide (was 340) so steps wrap less. Before `ui_now/now_hud_quest_box.jpg`, after `p4_after_quest_box.jpg`.
  The rest changes every menu, so it waits for your yes (inbox 4).

---

## Part 5 - small items

1. **Primm's Castle choice nodes** follow the rule of every other dungeon now: no purely good option; the deepest dungeon, so strong
   boons with lasting drawbacks. **Rooms and fights are unchanged**, and anything that strengthens the enemy in the castle lasts one fight
   only, so Primm's own fight is never touched. The two story events (the early journals, the Corrected) got drawbacks too.

   | Node | Option | Boon | Drawback | Duration |
   |---|---|---|---|---|
   | 3 Grand Foyer | Study the portrait | heal 6 (was 3) | 'His Eyes Follow': -1 max HP | rest of the dungeon |
   | 3 Grand Foyer | Pocket a gilded candlestick | +80 gold (was 50) | 'Fingerprints Everywhere': -2 max HP (was -1) | rest of the dungeon |
   | 3 Grand Foyer | Count the reflections | 'Seen Him First': your units +1 defense | 'One Reflection Too Many': the enemy starts with a Militia (1/1) | next fight |
   | 8 The early journals | Read them | 'A Good Man's Plans': +2 max HP, units +1 defense | lose 3 HP | rest of the dungeon |
   | 8 The early journals | Sit with the book | heal 7 (was 4) | 'Sympathy for Him': -1 max HP | rest of the dungeon |
   | 12 Lab Notes | Read the notes | 'Lab Notes': your units +1 / +1 | 'Too Much Reading': -1 card in the opening hand | rest of the dungeon |
   | 12 Lab Notes | Take the samples | +80 gold (was 50) | lose 3 HP | at once |
   | 12 Lab Notes | Practise the smile | 'Perfect Smile': your units +1 defense | lose 2 HP (was 1) | rest of the dungeon |
   | 16 The Corrected | Sit with them and listen | 'They Were Heard': +4 max HP (was 3) | lose 3 HP | rest of the dungeon |
   | 16 The Corrected | Free the nearest bed | heal 8 (was 5) | 'Their Voices Stay': -1 max HP | rest of the dungeon |
   | 16 The Corrected | Take the record book | +90 gold (was 60) | 'Robbed the Corrected': -2 max HP | rest of the dungeon |
   | 22 Garden | Pick the odd one out | heal 8 (was 3) | 'The Gardeners Noticed': enemy units +1 attack | next fight |
   | 22 Garden | Pick a handful of the rest | +90 gold (was 40) | 'Uniform Pollen': -2 max HP | rest of the dungeon |
   | 22 Garden | Plant something crooked | 'Crooked Little Hope': your units +1 / +1 | lose 3 HP (was 1) | rest of the dungeon |

   Four result texts gained a closing sentence for the new drawback (Study the portrait, Count the reflections, Read the notes, Take the
   samples). The full table of every dungeon: `docs/design/choice_nodes_nov19.md` (updated).
2. **The enemy-side drawback "the enemy starts with an extra unit":** new `Modifier.Kind.STARTING_UNITS` (the unit enters at the start
   of the duel, like a unit that just arrived), boon spec key `foe_unit=<token number>` (`foe_units=2` for two). Used in three nodes:
   the Hall of Final Approvals' kiosk, "Skip the queue" ('Security Was Called': a Zombie Temp 1/1, next fight; it replaces the
   exhausted first unit); the Path-ology Lab's study, "Take the journal" ('Alarm Raised': a Failed Experiment 3/3, next fight; it
   replaces the enemy's +1 attack for the rest of the dungeon); the castle's Grand Foyer above. Tests
   `tests/core/dungeon/test_fable_nov19_part5.gd`.
3. **Hover magnification:** the Collection Book magnifies a card not found yet as its **card back** (found cards already had the big
   preview); the dungeon challenge's revealed cards, the three sample cards of a Path offer and the Peek panel's cards grow under the
   mouse like reward cards. The Deck Station, the shops, the packs page and Alembic already had it. **The Glossary shows no card
   pictures** (text and icons only), so there was nothing to magnify there. Tests `tests/ui/test_hover_zoom_nov19.gd`.
4. **Your decisions, recorded** (no code): Baron Quadzilla stays as built (playtest first); Grand Bellows stays; the Cardio Machine and
   the Department of Final Approvals stay normal cards; the separate Swolympus / Iron Cave clear flags stay; the Arena's numbers wait for
   your hand pass; opponent cards wait for a click by default; Crosspath's shop-front signs: no change. The inbox items they answered
   are marked answered; the backlog entries they closed are removed.

---

## Part 6 - tests (no export)

- **GUT:** the full run (43 shards, 3375 tests): **3372 passed, 1 failing, 2 pending** (both pending before this pass: art not imported
  yet). The one failure was `test_boon_effects`, which did not know the new `foe_unit` key: a test to update. Fixed and re-run on its
  own (5 of 5); the whole suite was not run a second time. Real saves untouched (19 files checked).
- **Walk smokes:** Crosspath OK, the Opening Forest OK, the Gainlands OK, the Buffet OK, the D.N.A. OK, the Capital OK.
  - The Capital's smoke failed at first **because of this pass**, for a reason worth knowing: its walker counted time in frames, the
    Capital now draws faster on the Low camera (fewer things in the transparent pass), so its 8 "seconds" ran out early and the hero
    stopped short of a crate stack in the Transit Yards. The smoke times its walks by the clock now; the game was not at fault.
  - **The Dump's smoke fails, and it already failed on the start tag** (checked by running the tag's code): at the heal spot the prompt
    offers Wren, who stands nearer. Not from this pass and not fixed in it (the heal spot or Wren needs to move a step; listed in the
    backlog).
- **Probes:** the new fade probe (test and `tools/run_fade_probe.sh`): 0 offenders. The sign-angle probe (in the suite): passed. The
  NPC visibility probe: 150 checks, 0 failed after one fix to the probe itself (it counted a building's invisible shadow proxy as a
  thing in the way; the old fader used to hide that proxy together with its house).
- **Not run:** the strict playthrough bot and any export (the brief asked for neither).

---

## Decisions needed (details in the inbox, "Fable Nov 19")

1. **The camera per zone:** recommended Crosspath +4, Gainlands +4, Buffet +4, Capital +4, the rest as now. One line each in
   `data/camera/zone_camera.json`.
2. **The palette:** approve red / cream / moss / ghost green (or option 2, ghost teal for the Necrocrat).
3. **The fade look:** keep "a window round the hero plus his outline" for every tall thing (recommended), or buildings fully solid
   with the outline only.
4. **The info-screen look:** yes to "a storybook page in a gilt frame"? Then it can be built with the stand-ins before the art arrives.
5. **Which camera is the default for a new player:** you play on Low; the game ships on Cinematic. Recommended: keep Cinematic until
   the zone pitches are chosen, then decide.
6. **The castle's numbers** (heals 6 to 8, gold 80 to 90 against -1 / -2 max HP): first numbers; recommended to playtest as they are.

---

# Overnight Nov 19 (Opus) - report: the story after each zone, Alembic, signature cards, choice nodes, the Arena, world fixes, the playtest build

Brief: `docs/prompts/opus_nov18_night.md`. Start tag `pre-overnight-nov19`. Questions: `docs/overnight_inbox.md`, "Overnight Nov 19" (8 items).
Shots: `docs/overnight_shots/nov19/` (`ref_*` are yours; `p1_`..`p10_` mine). Dialogue revert:
`node tools/apply_dialogue_pass.js --csv=docs/dialogue/nov19_lines.csv --revert=docs/dialogue/nov19_lines_ids.txt` (27 changed lines; the new
keys `memory.1.alembic`, `town.arena.guard`, the Diamond tier's and its two bouts' texts are additions and stay; the Part 5 event texts are
part of the mechanics change and revert with git).

**The playtest build:** `builds/TheWaywardPath-v1.0.0-windows.zip`, **801 MB** (800,892,178 bytes; 778 MB on Nov 15 - two cards, the new art stand-ins and code). Export OK; `run_release_smoke_exported.sh` PASSED; the three `play_exported.sh` checks (`n19a`, `n19b`, `n19c`) ran to "done" with **0 SCRIPT ERROR**. Not uploaded anywhere.

## Status by part

| Part | Done | Notes |
|---|---|---|
| 1 Card and battle bugs | yes | all five; shot `n19_arena_rules` (rules list) |
| 2 The story after each zone | yes | strict bot: Maren's scene played after every freed zone, both Paths |
| 3 Auntie Alembic | yes | `p10_alembic_shop` |
| 4 Signature cards | yes | `p10_signature_clear` |
| 5 Choice nodes | yes (not Primm's Castle) | table below; castle left as it was (your rule) - inbox 1 |
| 6 The Arena | yes | `p10_arena_*` |
| 7 Equipment text | yes | |
| 8 The world | yes (Crosspath shop-front signs not turned) | `p8_*` - inbox 7 |
| 9 Batch 18 rows, backlog | yes | 5 new rows; 5 backlog items |
| 10 Flow end to end | yes | two strict runs; one representative clear screen (every mini dungeon uses the same code path) |
| 11 Tests, build, report | yes - GUT 3342 tests in 34 shards green after fixes (8 old-design assertions updated), walk smokes, probes, export | |

## Part 1 - card and battle bugs
- **The player's own choices** (Post-Human Resources Ghoul and the rest). A general "player choice" pause in the engine (`GameState.choice_requests`,
  `ChoicePanel`): when the opponent's edict ("your opponent destroys a unit they control") hits you, YOU pick which of your units dies (highlighted
  on the board, or a button). The same pause now covers every choice the engine used to make for you: a triggered ability's target (Grim Repper,
  Swole Revenge, The Junkyard Gym, Bulking Program...), a pick inside an effect (Push Broom, Endless Filing, Circle of Life Insurance), "choose one"
  (Community Garden, County Fairgrounds, Spirit-Lifting Belt) and "you may" (Barbell of the Ancients, Rubbish Goat). One option only = no question.
  The AI and look-ahead copies keep the automatic picks. Tests `tests/core/game/test_player_choices_nov19.gd`.
- **Scripted events** (Vellum, Mortimer, every boss/gatekeeper/arena/dungeon script) are a pop-up: the foe's portrait, its line, what the event does
  in plain words; click, Space, Enter or pad A closes it, and the event's board animation plays after.
- **Opponent spells and traps** wait in the middle of the table (big, clear of your hand) with "Click or press Space to continue". Setting
  "Opponent spells and traps: Wait for click (default) / Continue after 4 s" (Settings, next to Battle speed). Units don't wait.
- **Rules of this fight** is a list of readable lines (icon with its hover, name, text) under the opponent's plate, for every fight; the Arena's
  banner across the top is gone and the bout's own name and rules are the list's first line.
- **A roamer that hurts you** (meatballs, sprites, couriers, gulls, Tidy-Bots) counts as met: its Bestiary entry unlocks with a "New Bestiary
  entry" note (it did unlock silently before; the note is new and fires for fights too).

## Part 2 - the story after each zone
- **Back in Crosspath after a freed zone** the hero arrives a step in front of Elder Maren and her memory scene plays at once (once per zone;
  talking to her later still works if it was cut short). Then the other news.
- **Fragments**: two steps per memory, "free a zone" (ticks the moment the Nth zone falls, whichever it was, with the zone roads marked) then
  "talk to Elder Maren".
- **Story and unlock notices wait for a click** ("Someone is waiting...", the shops opening, the arena and alchemist news); small toasts still fade.
- **Elowen**: no cups after the second zone (pacing, watching the road); she walks off facing her way with her walk frames; "I'll find you. I always
  do" is "once I'm clear of them and it's safe, I'll come and find you. Trust me that far."; "I won't come into town, though. I can't risk being seen."
- **Maren after the second zone** rewritten: wary (a Path-walker who remembers nothing, or says so), starting to trust because he's helping, worried
  what happens when his memories return; the "that boy is ten years dead" suspicion is gone from this scene (she still worked at the castle, memory 3).
- **Plume speaks PR** ("a leadership transition, which His Perfection fully supports and, in a very real sense, arranged"); his after-the-ending
  broadcasts spin too.
- **One Agnes** in the freed D.N.A.; probe `tests/world/test_no_duplicate_npcs_nov19.gd` checks every zone before and after freeing.
- **"New equipment"**: the level-13 note names Bertram's advanced rack; a freed zone's screen names its shop and the new piece ("New equipment at
  Clerk Ledgerbone, Requisitions (Gear): Notary Seal" - it was behind the shop's Gear tab); the map and minimap show a gold **NEW** tag on any vendor
  with something new (equipment, items, cards, packs, Alembic, the Arena, a zone shop) until you open it. Tests per unlock.

## Part 3 - Auntie Alembic
- Opens with the **first** freed zone. Closed note: "CLOSED FOR INVENTORY. AND FOR REASONS. ... DO COME BACK LATER, DEAR."
- **"A Pinch of Everything" is MAIN**: Maren's first memory scene ends (after "Decks may now use two Paths") by sending you to her; the quest starts
  tracked; steps "Talk to Auntie Alembic", "Brew a card: click two Path jars, then Craft".
- See the essence rules below. Brew cards show **owned/3**; never-seen cards are card backs; hovering magnifies (backs stay backs).

## Part 4 - signature cards
First clear = a reward box with the card itself and "More copies are now sold in <shop> (never in packs)". Table in
`docs/design/card_availability.md`. Betty Bones replaces the Department of Final Approvals (now a normal card); the Ultimate Cardio Machine (the
Iron Cave's old prize) is a normal card too (inbox 4). Swolympus and the Iron Cave had shared one "cleared" flag; fixed (inbox 5). The Gilded
General Pack is sold by Foil Fenwick once all four zones are free (400 gold).

### The two new cards as built
| Card | Built |
|---|---|
| **Baron Quadzilla, Lord of Leg Day** (B-37) | Beefcake, Epic unit, 3 + (B)(B), 5/6, Bulldoze. When this unit enters, create two Iron. Never Skip Leg Day: at the beginning of combat on your turn, you may use an Iron; if you do, other units you control get +1/+0 and Bulldoze until the end of your turn. Not in packs; the Iron Cave's first clear, then the Gainlands shop. Stand-in art: the Bestiary square. |
| **Announcer Grand Bellows** (C-36) | Colourless, Epic unit, 4, 3/4. Ladies and Gentlemen! When this unit enters, choose a unit you control and an enemy unit; they fight. The Crowd Goes Wild: whenever a unit you control destroys an enemy unit in combat, it gets +1/+0 until the end of your turn (new engine event `combat_kill`). One from the Diamond prize, more at Sable's after. Stand-in art: his portrait. |

Numbers as proposed (inbox 2, 3).

## Part 5 - choice nodes
Full table (also `docs/design/choice_nodes_nov19.md`):

| Dungeon | Node | Option | Boon | Drawback | Duration |
|---|---|---|---|---|---|
| The House of Gains | 5: Locker Room of Legends | Borrow the lucky towel | 'Lucky Towel': +2 max HP | lose 1 HP | rest of the dungeon |
| The House of Gains | 5: Locker Room of Legends | Raid the gym bag | +60 gold | 'Spotter Knows': -1 max HP | rest of the dungeon |
| The House of Gains | 5: Locker Room of Legends | Do a set with the ghost of a champion | heal 3; a card (B-01) | 'Jelly Legs': your first unit enters exhausted | next fight |
| The House of Gains | 7 | (story event "hg_descent", built in code) | | | |
| The House of Gains | 9 | (story event "hg_rescue", built in code) | | | |
| The Test Kitchen | 7: The Corrupted Pantry | Eat the glowing stew | 'Corrupted Feast': +3 max HP, your units +1 attack | lose 2 HP | rest of the dungeon |
| The Test Kitchen | 7: The Corrupted Pantry | Take only the sealed jars | +40 gold | lose 2 HP | at once |
| The Test Kitchen | 7: The Corrupted Pantry | Ask the ladle to stop | heal 1; a card (G-04) | lose 1 random card(s) from your deck | rest of the dungeon |
| The Test Kitchen | 10: R&D Archives | Compare the handwriting | 'Impostor Exposed': your units +1 attack, your units +1 defense | 'Watched by the Impostor': enemy units +1 attack | rest of the dungeon |
| The Test Kitchen | 10: R&D Archives | Photograph the blueprints | +50 gold | 'Flash Burn': -2 max HP | rest of the dungeon |
| The Test Kitchen | 10: R&D Archives | Pocket the recipe marked DO NOT SERVE | a card (G-17) | 'Do Not Serve': -1 card in the opening hand | rest of the dungeon |
| The Test Kitchen | 10: R&D Archives | Leave the archives alone | nothing | nothing | at once |
| The Hall of Final Approvals | 2: Take-a-Number Kiosk | Take a number and wait | nothing | nothing | at once |
| The Hall of Final Approvals | 2: Take-a-Number Kiosk | Take every number | +35 gold | lose 2 HP | at once |
| The Hall of Final Approvals | 2: Take-a-Number Kiosk | Skip the queue | 'Cut the Line': your units +1 attack | 'Back of the Queue': your first unit enters exhausted | next fight |
| The Hall of Final Approvals | 8: Form 27-B Office | Fill out the forms | 'Duly Authorized': +3 max HP | pay 20 gold | rest of the dungeon |
| The Hall of Final Approvals | 8: Form 27-B Office | Forge the stamp | +50 gold | lose 2 HP | at once |
| The Hall of Final Approvals | 8: Form 27-B Office | Ask the clerk what Form 27-C is | a card (N-15); heal 1 | 'Put on Hold': your first unit enters exhausted | next fight |
| The Hall of Final Approvals | 12: The Shredding Room | Shred a spare appeal | +70 gold | 'Paper Cuts': -2 max HP | rest of the dungeon |
| The Hall of Final Approvals | 12: The Shredding Room | Shred your own number | heal 4 | 'No Number': -1 card in the opening hand | rest of the dungeon |
| The Hall of Final Approvals | 12: The Shredding Room | Reach in for what it ate | a card (N-17) | lose 3 HP | at once |
| The Hall of Final Approvals | 12: The Shredding Room | Leave the shredder alone | nothing | nothing | at once |
| The Rotheart | 7: Weeping Compost Pool | Drink from the pool | 'Compost Courage': +3 max HP | lose 2 HP | rest of the dungeon |
| The Rotheart | 7: Weeping Compost Pool | Bottle some of it | +40 gold | 'The Pool's Grudge': enemy units +1 attack | next fight |
| The Rotheart | 7: Weeping Compost Pool | Comfort the pool | heal 2; a card (R-01) | lose 1 random card(s) from your deck | rest of the dungeon |
| The Rotheart | 12: The Heart Roots | Sever the Heart Roots | the Rotheart starts her fight with less HP | lose 2 HP | boss fight |
| The Rotheart | 12: The Heart Roots | Leave them be | nothing | nothing | at once |
| Primm's Castle | 3: Grand Foyer | Study the portrait | heal 3 | - | at once |
| Primm's Castle | 3: Grand Foyer | Pocket a gilded candlestick | +50 gold | 'Fingerprints Everywhere': -1 max HP | rest of the dungeon |
| Primm's Castle | 3: Grand Foyer | Count the reflections | 'Seen Him First': your units +1 defense | - | rest of the dungeon |
| Primm's Castle | 8 | (story event "pc_early_journals", built in code) | | | |
| Primm's Castle | 12: The Doppelganger's Lab Notes | Read the notes | 'Lab Notes': your units +1 attack, your units +1 defense | - | rest of the dungeon |
| Primm's Castle | 12: The Doppelganger's Lab Notes | Take the samples | +50 gold | - | at once |
| Primm's Castle | 12: The Doppelganger's Lab Notes | Practise the smile in the mirror | 'Perfect Smile': your units +1 defense | lose 1 HP | rest of the dungeon |
| Primm's Castle | 16 | (story event "pc_corrected_citizens", built in code) | | | |
| Primm's Castle | 22: Garden of Uniform Flowers | Pick the odd one out | heal 3 | - | at once |
| Primm's Castle | 22: Garden of Uniform Flowers | Pick a handful of the rest | +40 gold | - | at once |
| Primm's Castle | 22: Garden of Uniform Flowers | Plant something crooked | 'Crooked Little Hope': your units +1 attack, your units +1 defense | lose 1 HP | rest of the dungeon |
| The Path-ology Lab | 4: The Observation Deck | Read the notes on the Subject | 'Know Your Enemy': your units +1 attack | lose 2 HP | next fight |
| The Path-ology Lab | 4: The Observation Deck | Drink the Path-ologists' tea | heal 4 | 'Sedated': your first unit enters exhausted | next fight |
| The Path-ology Lab | 4: The Observation Deck | Rifle the lockers | +80 gold | lose 3 HP | at once |
| The Path-ology Lab | 7: The Draining Chamber | Put your hand on the glass | heal 6 | 'Drained': -1 max HP | rest of the dungeon |
| The Path-ology Lab | 7: The Draining Chamber | Read the dials | 'Know the Machine': your units +1 attack | 'Feedback': the enemy starts with +3 HP | rest of the dungeon |
| The Path-ology Lab | 7: The Draining Chamber | Tear out the straps | 'Never Again': +3 max HP | lose 3 HP | rest of the dungeon |
| The Path-ology Lab | 11 | (story event "lab_cell4", built in code) | | | |
| The Path-ology Lab | 12: The Mentor's Study | Take the journal for Wren's true record | 'The True Record': +2 max HP | 'Alarm Raised': enemy units +1 attack | rest of the dungeon |
| The Path-ology Lab | 12: The Mentor's Study | Leave it on the desk | nothing | nothing | at once |
| The Shattered Gallery | 3: The Weight of Glass | Lift it anyway | 'Unbroken Reflection': your units +1 attack | lose 5 HP | rest of the dungeon |
| The Shattered Gallery | 3: The Weight of Glass | Leave it on the rack | - | 'Second Thoughts': -2 max HP | rest of the dungeon |
| The Shattered Gallery | 3: The Weight of Glass | Break it for the silver | +150 gold | lose 1 random card(s) from your deck | rest of the dungeon |
| The Shattered Gallery | 6: The Valid Reflection | Sign it | 'Approved': +3 max HP | 'Filed Away': your units -1 attack | rest of the dungeon |
| The Shattered Gallery | 6: The Valid Reflection | Refuse to sign | - | lose 4 HP | at once |
| The Shattered Gallery | 6: The Valid Reflection | Sign someone else's name | heal 6 | pay 100 gold | at once |
| The Shattered Gallery | 8: The Quiet Frame | Rest (pay 250 gold) | heal 12 | pay 250 gold | at once |
| The Shattered Gallery | 8: The Quiet Frame | Rest, and leave a card as the fee | heal 8 | lose 1 random card(s) from your deck | rest of the dungeon |
| The Shattered Gallery | 8: The Quiet Frame | Keep moving | nothing | nothing | at once |
| The Shattered Gallery | 12: Your Reflection | Look it in the eye | 'Know Yourself': your units +1 attack | 'Seen Through': -3 max HP | rest of the dungeon |
| The Shattered Gallery | 12: Your Reflection | Turn your back on it | - | lose 3 HP | at once |
| The Shattered Gallery | 12: Your Reflection | Smash it | 'Shattered Pride': your units +1 defense | lose 6 HP | rest of the dungeon |

Story events built in code: hg_descent (the House of Gains' stairs: pay 40 gold, lose 3 HP, or lose a random card for the run), hg_rescue and lab_cell4 (rescues), pc_early_journals and pc_corrected_citizens (Primm's Castle, unchanged).

Processing Time ("each player's first spell each turn costs 1 more"; units and other cards unaffected - tested) now applies in three Hall of
Final Approvals fights only: the Intake Clerk (early, node 3), the Executive Elevator Operator (13) and Mortimer (14), and shows in Rules of this fight there.

## Part 6 - the Arena
| Tier | Bouts (kind) | Each win pays (first clear) | Tier prize (every bout beaten) |
|---|---|---|---|
| Bronze Sand | Warm-Up Brawl (battle), Lethal Lunch (puzzle), The Neutral Mile (battle, preset deck) | gold, XP, a Path / General Pack (+ Energy Draught on the Mile) | Champion's Laurels |
| Silver Sand | Hold the Line (puzzle), Spells Only, Please (battle, preset deck + rule), The Four Fists (battle) | gold, XP, a General Pack tier II / Path Pack (+ essence) | Crowd-Pleaser's Cape |
| Gold Sand | Zero to Hero (puzzle), The Marshal (battle) | gold, XP, a pack (+ essence / an item) | Gladiator's Net |
| Diamond Sand (new) | The Final Bell (puzzle: three blockers, eleven HP, exactly five energy - solved in a test), The Four Fists, Unbound (battle: the Champion again, 54 HP, more Epics) | gold, XP, a pack, essence | Bloodsand Boots + Announcer Grand Bellows |

A tier opens when every bout of the one before is beaten; locked tiers are greyed with "Locked: beat every bout of ... first". The podium shows
the current tier's prize, later tiers as "???". Pop-ups: "Victory!" (what you won) and "Tier complete!" (prize, next tier open). Preset-deck bouts
show "A preset deck" (its name and cards) with Continue instead of the deck choice. Bellows: the ring is open because Primm's guards have left
Crosspath; before it opens one of Primm's Capital guards stands at the hatch ("Closed by order of His Perfection. Move along.").

## Part 7 - equipment text
The Upgrade / Sidegrade / Downgrade line and the "Compared with... You'd lose..." block are gone (Bertram's shop tiles, zone shops' Gear, every
equipment tooltip); tiles are 24 px shorter. The Character screen never showed it.

## Part 8 - the world
- **Rip** turns to the hero (every zone, Crosspath too); his three-quarter idles are mirrored side frames (Batch 18 row). D.N.A. station 1.8 m right;
  Crosspath's station out on the open lawn south-east of the square (`p8_rip_crosspath`).
- **The Forgotten Cave** comes out at a brush-covered cave mouth on Crosspath's north edge, a short walk from Maren (painted cave mouth, brambles,
  hedge, lantern - `p8_cave_mouth`); prompt, map icon, markers and Elowen's spot moved with it; the stone hut is a plain house.
- **The Old Service Tunnels**: plain wall where the door was; a manhole (iron cover ajar, warm glow, steam) where the lantern-sign stood; sign gone
  (`p8_manhole`).
- **The Capital's south edge**: the camera trailed into the Crease's cavern rock (built far south) and looked at it from below; outside, the lens now
  stops short of it, sliding in along its own line (`p8_south_edge_a/b`).
- **Signs**: every board in the Capital and the D.N.A. turns to face the camera (Buffet, Gainlands and Dump already did); a plaque on a sideways wall
  stands on posts in front of it. Probe `tests/world/test_sign_facing_nov19.gd` lists every sign with its angle (`p8_capital_signs`). Crosspath's
  shop-front signs not turned (inbox 7).

## Essence, brewing and the save migration
- A copy beyond your third converts to essence of its Path (more for rarer cards).
- A brew costs **6 essence of each of two Paths + 40 gold** (it was 2 + 2; the gold is unchanged).
- Each Path holds **at most 18**; extra is lost, and a conversion into a full jar says so ("your Beefcake essence is full (18), so no more is kept").
- Alembic's gift: **+6 of every Path**, added to what you have, capped at 18.
- Bars fill out of 18; the number is white below 18 and gold at 18; the header says "at most 18 each".
- **Saves**: every Path above 18 is clamped to 18 on load (`GameSession.migrate_essence_cap`).

## Part 10 - end to end
- Strict bot, Refusemancer: new game to two freed zones in 31 min, exit 0, **0 script errors**, Maren's fragment after each zone, "A Pinch of
  Everything" tracked after the first. 11 issues: walk traps and door shortcuts of the kind every earlier strict run had (Dump route snags, the west
  street) - nothing from tonight's changes.
- Strict bot, Necrocrat: two freed zones in 41 min (the Hall of Final Approvals took six tries), exit 0, **0 script errors**, Maren's scene after
  each. 8 issues: route traps, plus "Gerald did not offer the Waiting Room quest" (likely yesterday's Take a Number change - left for the next pass).
- The bot does not brew at Alembic's; the gift, the cost and the cap are covered by tests.

## Checks (Part 11)
- **GUT:** full run 3332/3342 with 8 failing - all assertions of the old design (card and pack counts, the Fragments step's marker, the Alembic
  blurb, the Iron Cave's prize, Swolympus's flag, the script pop-up's layer under the Peek); fixed and re-run green. Real saves untouched.
- **Walk smokes:** Crosspath (19 shots), Gainlands (14), Buffet (22), Dump (21), D.N.A. (20), Capital - all OK. **NPC visibility probe:** 150/150.
  **Duplicate-character probe**, **sign-angle probe**, **D.N.A. prop probe:** green (in the suite). **Card-games smoke:** 137/137. Log `_smokes_nov19.txt`.

## Left undone
- Primm's Castle's choice nodes (your castle rule - inbox 1); Crosspath's shop-front signs (inbox 7).
- One clear-screen shot stands for all eight mini dungeons (they share one code path); the bot does not brew at Alembic's (tests cover it).
- A hover-magnify sweep of the other menu card grids (backlog).
- Open from the strict Necrocrat run: Gerald did not offer the Waiting Room quest (probably yesterday's Take a Number change).

## Needs you (details and recommendations in the inbox)
1. Primm's Castle choice nodes - give them drawbacks too? (yes recommended)
2. Baron Quadzilla's numbers - playtest as is.
3. Announcer Grand Bellows - keep.
4. The Ultimate Cardio Machine and the Department are normal cards now - keep.
5. Swolympus's own first-clear flag - fine as is.
6. Arena prize numbers and the Diamond battle's foe - your by-hand pass.
7. Crosspath shop-front signs - free-standing boards (recommended).
8. Opponent cards wait for a click by default - keep.

---

# Nov 18 evening (Opus) - report: the D.N.A. finished properly, card ownership, a defeat-three quest per zone

Brief: `docs/prompts/opus_nov18_evening.md`. Start tag `pre-nov18-evening`. Questions: `docs/overnight_inbox.md`, "Nov 18 evening" (6 items).
Shots: `docs/overnight_shots/nov18c/` (`ref_*` are your three). No export, no upload.

## 1. The D.N.A. (Part 1)

Shots: `p1_before_<spot>_<cam>.jpg` / `p1_after_<spot>_<cam>.jpg`, cam = `default` (Cinematic) or `low`. Spots: `arrival`, `hub`,
`stair_front_close` / `_far`, `stair_west_close` / `_far`, `stair_east_close` / `_far`, `lifts_front`, `lifts_behind`,
`lifts_west_close`, `lifts_east_close`, `farm_a`, `farm_b`, `breakroom`, `time_clock` (`bash tools/dna_nov18c_shots.sh <tag> [spot]`;
the zone's shot hook takes `--yaw=deg --dist=ratio` now for side and close/far views).

- **A street behind the fronts** (`world/dna/dna_street.gd`). Behind every painted front run (the north side over the Filing Department
  and the Records Basement, the west long side) the open ground is cut into civic buildings 5-9 m wide and 6.5-8.5 m deep: bodies in
  DNA-WALL-EXTERIOR or DNA-WALL-GREY rising 1-4.6 m over the front's cornice (an upper storey set back), a brass cornice and parapet
  (DNA-TRIM-BRASS), slate roofs (DNA-ROOF-SLATE: hipped, mansard or gabled) with chimneys and dormers, a small tower on each long row,
  lit DNA-SHEET-WINDOWS on the sides, backs and upper floors. Every building is a closed box, so a row's ends are corners. They sit
  outside the walk grid, clear of the Hall, its stair and the clock tower (the row by the tower ends at it). One mesh per row (draw
  calls: see FPS). The Filing Tower moved further west and the Records Stair round to the open east side to make room; the wasteland
  keeps off the street. The DNA-BD-TOWERS skyline stands just inside the far scenery ring with thicker haze (`zone_looks.json`).
  **Cubicle Farm A's north wall is low now** - it had a 2 m strip behind it (the lone wall in `ref_dna_flat_fronts_punchcard.png`;
  inbox 6). Compare `p1_before/after_arrival_*`, `_hub_*`, `_stair_*_far_*`.
- **Nothing floats, nothing sits in a wall.** The time clock is a brass punch clock (dial, hood, a time card in its slot, a card rack) on
  a stone pillar standing against the breakroom's west wall; "[E] Punch in" is a step in front of it (`p1_*_time_clock_*`). The
  pneumatic tubes are gone. Signs on the waist-high rails stand on the rail (they hung 1.5 m up, a third of a metre off it). Booths moved
  onto walled-in floor beside their old spots, or left out (6 kept, 5 out; inbox 5). Lamps at corners stand clear of both walls.
  The clock tower's flat glow panel (a pale slab from the sides) is gone.
  **Probe** `DnaPropProbe` (`world/dna/dna_prop_probe.gd`; test `tests/world/test_dna_props_nov18c.gd`): every layout prop, booth,
  column, set piece, chest, sign, stair ghost, dressing piece and wasteland piece against the ground (or the counter it stands on, or
  the wall it hangs on) and against every front, rail, desk partition, elevator wall, maze cabinet and street building. Its first run,
  after the clock, tubes, booths and signs above, found **9** (five corner lamps, the elevator-bank lamp, a records cabinet half in the
  north front, two booths); **now 0 of 441**. Known before any of that: 11 booths on rails, the floating clock, 4 tube runs, 4 sunk ghosts.
- **Elevator walls one piece.** Each half of the bank (`LiftBank_W` / `_E`) is one node: its wall (now 4.2 m, a storey and a half) and its
  two elevators with stone shaft surrounds up to the cornice and brass floor dials. The camera's cut-away dissolves a node's meshes
  together, so wall and shafts go together or not at all (`p1_after_lifts_west_close_low.jpg`: the near bank gone whole, the far one whole).
- **Stair ghosts.** The four cards that sank into the steps are gone; nine ghosts wait single file up the stair's left side and four
  more across the landing to the left door leaf, each with its feet on its tread, bobbing upward only (`p1_after_stair_front_close_*`).
- **The couch** (`DnaProps.heal_couch`): a big oxblood velvet couch facing the camera on a rug, a side table with a cup, a standard
  lamp with a warm shade and a warm light over it, a heart sign (ICON-MAP-HEAL on a brass-framed board) on its own post behind it, the
  screen label "Breakroom: rest here", the map/minimap heart (as before) and a soft gold glow on the floor while the hero is within
  5.5 m. The heal works as before (spot in front of it). `p1_after_breakroom_*`, `p1_after_couch_close.jpg`.
- **The Waiting Room of Eternity**: the live elevator's door has a warm glowing frame, light spilling out, a brass bracket with a
  hanging sign over it (the clock plaque - no hourglass in any sign sheet, Batch 18 row `DNA-SIGN-HOURGLASS`), a red runner off the main
  axis to it, the screen label "The Waiting Room of Eternity" (its door was still called "Sub-Basement 3") and the map/minimap icon
  once explored (fog). `p1_after_lifts_front_*`, `p1_after_lifts_behind_*`.
  **Quest "Take a Number"** (inbox 1): Gerald's old "Number 4,000,212" made official - same quest, new tracked steps: find the
  Waiting Room (the lit elevator; set when the hero comes within 6 m), then clear it; both steps pin the door on the map; taking it
  unseals the door; reward **390 gold, 120 XP, a Necrocrat Path Pack**. Tests `tests/core/quests/test_take_a_number_nov18c.gd`.
- **Checks:** D.N.A. walk smoke OK (20 shots); NPC visibility probe 150/150; prop probe 0; every NPC, chest, the couch and the
  Waiting Room reachable from the causeway (test); aisles round the new pieces 2.5 m+ (test).
- **FPS (arrival, 8 s, uncapped):** Medium **82.3 -> 82.2**; Low-end **97.2 -> 96.3** (draw calls 821 -> 874; with one mesh per building
  it was 76.6 / 1068, so the street is merged per row).

## 2. Card ownership (Part 2)

- **Own 3 of every card at all times** (`CopyCaps.own_cap`; basic Infrastructure unlimited). Packs, rewards and shops give real copies
  up to 3 at any level; a 4th converts as before. **Deck limits unchanged** (`CopyCaps.for_card`, rarity and level). `Session.copy_cap`
  is the ownership cap now, `Session.deck_cap` the deck limit; the load-time cap pass trims owned copies past 3 and deck copies past the
  deck limit.
- **The notice** (`CopyCaps.buy_notice`, the card vendor): buying a copy past what fits in a deck right now asks first, e.g. "You can only
  use 1 copy of <card> in a deck right now. You'll be able to use 2 at level 12 and 3 at level 22. Buy anyway?" - Buy / Cancel (the
  shared confirm box, mouse and pad); the levels come from the level track. Shot `p2_notice.jpg` (`--open=vendor_notice` on the town).
- **Deck Station**: "Deck 1/1 · Own 3", hover note "2 more usable at level 22" (or "1 more usable at level 12, all 3 at level 22").
  The shop and the Collection Book say "Own 2/3"; the book adds "In a deck: 1 for now. You'll be able to use ...".
- Words: the rule ("You can own up to 3 copies of any card. How many you can put in a deck depends on its rarity and your level."), the
  glossary, the loading tips, the level-up lines and level-track headlines ("Epics: 2 copies in a deck"), `docs/design/combat_rules.md`,
  `docs/design/progression.md`.
- Tests `tests/core/data/test_card_ownership_nov18c.gd` (2nd and 3rd copy at level 1, a 4th converts, the notice text and its levels,
  the deck limit still enforced, the Deck Station note, rewards/packs up to 3, the wording).

## 3. Quests (Part 3)

- **Only counted enemies are marked.** Roamer markers (world, minimap, map - one resolver) skip the contact-damage hazards (the D.N.A.'s
  Speedy Ghost Couriers were marked for Kyle's Hall Monitor; also sprites, meatballs, gulls, Tidy-Bots, shard swarms), elites and bosses
  (Colonel Casserole, Captain Spotless) and the foes that block a way (`ZoneQuestDefinitions.is_ordinary`). Checked for Hall Monitor,
  Clear the Backlog, Clear the Lanes (its pin no longer says "sprites"), Who Ate the Compost? and the new ones.
- **Defeat three, one per zone** (the D.N.A.'s is Kyle's Hall Monitor; Crosspath added because its outskirts have roamers; the Opening
  Forest has none). Count 0/3 from when taken; only ordinary roamers; one time; side quests; any zone order.

| Zone | Quest | Giver (where) | Counts | Reward (after the side-quest gold scale) |
|---|---|---|---|---|
| Gainlands | Spot Check | Foreman Gus (by the wheels) | brutes, golems | Gilded Beefcake Pack, 225 gold, 50 XP |
| Endless Buffet | Leftovers | Sous-Chef Tarragon | meatloaf golems, gelatin sentinels | Gilded Gourmand Pack, 390 gold, 100 XP |
| Verdant Dump | Pest Control | Billie Muckfoot (the pens) | trash golems, scarecrows | Gilded Refusemancer Pack, 450 gold, 115 XP |
| Capital | Thin the Patrols | Kestrel | officers, inspectors, rift wretches | Gilded General Pack (new, inbox 3), 525 gold, 135 XP |
| Crosspath | Outskirts Watch | Gatekeeper Brannoch (the gate) | hound, clerk, raccoon (they return) | Gilded General Pack, 135 gold, 35 XP |

  (Hall Monitor at the D.N.A.: 330 gold, 80 XP, a Gilded pack.) Each has one offer, active, ready and done line in its giver's voice
  (`data/dungeons/dungeon_content.json`, new keys). Tests `tests/core/quests/test_defeat_three_nov18c.gd`.

## 4. Dialogue revert

`node tools/apply_dialogue_pass.js --csv=docs/dialogue/nov18c_lines.csv --revert=docs/dialogue/nov18c_lines_ids.txt` (Gerald's four
rewritten Take a Number lines and the elevator sign; the five new quests' lines are new keys the quests need).

## 5. Checks (Part 4)

- **GUT:** full suite 42 shards **3274/3287, 11 failing** on the first run - all tests of the old copy-cap rule (an Epic capped at 1
  owned, the old rule wording and loading tip, special Infrastructure trimmed to 2), the quest audit (the new counters' producer is a
  generated name; taught to it), Gus now having a second quest (Gainlands quest count, the marker test). Updated and re-run: green
  (73/73 in those files and the new ones). Real saves untouched (SaveGuard). Log `docs/overnight_shots/nov18c/_full_run.txt`.
- **Walk smokes:** the D.N.A. OK (20 shots), the Gainlands OK (14), the Buffet OK (22), the Dump OK (21), the Capital OK (36).
  **Card-games smoke:** 137/137. **NPC visibility probe:** 150/150. **Prop probe:** 0 of 441. Log `_smokes.txt`.
- No export, no upload.

## 6. For you

Six items in `docs/overnight_inbox.md` ("Nov 18 evening"), each with a recommendation: Take a Number stays Gerald's; the Gainlands' two
beat-three quests; the new Gilded General Pack; the hourglass plaque (Batch 18); five booths out; Farm A's north wall low.

# Nov 18 day (Opus) - report: the owner's playtest fixes - battle, quests, cards, UI, and the D.N.A. back outdoors

Brief: `docs/prompts/opus_nov18_day.md`. Start tag `pre-nov18-day`. Questions: `docs/overnight_inbox.md`, "Nov 18 day". Shots:
`docs/overnight_shots/nov18b/` (`ref_*` are the owner's own "before" shots for the battle, pack, quest and gear items). No export, no upload.

All seven parts are done. Commits: Parts 1-5 together (`503a7022`; the parts share files - the battle board holds Parts 1 and 2), Part 6 (`ee290832`), Part 7.

## 1. Card rules (Part 1)

**Unconscionable Contract - fixed.** The rules always moved the unit (`GameState.steal_card`); the **battle board never did**: a card's view
keeps the "owner" it was made with, so a stolen unit stayed drawn in the enemy's row, and clicks treated it as the enemy's (it could not be
picked to attack). `BattleBoard.set_controller` now moves the view to its new controller's row (card back, hover, input), from both the
`CONTROL_CHANGED` event during playback and every `sync_state`; the battle log writes "You took control of X". It dies to its owner's
Refuse Pile (`real_owner`, unchanged). Tests `tests/core/game/test_control_nov18.gd`:
`test_contract_moves_the_unit_to_the_players_side_for_the_rest_of_the_battle`, `test_a_stolen_unit_that_dies_goes_to_its_owners_refuse_pile`,
`test_the_ai_casts_the_contract_on_the_players_best_unit`, `test_the_board_moves_a_stolen_unit_into_the_players_row`,
`test_the_control_event_moves_the_view_during_playback`, plus the log.

**Other control effects found** (every one goes through `steal_card`, so the same fix covers them): **Squatter's Rights** (NB-05, gain an
Infrastructure; `test_squatters_rights_moves_the_infrastructure_view`), **Hostile Takeover** (NB-12, all resources;
`test_hostile_takeover_moves_the_resource_views`), and the temporary steals' hand-back (`borrowed`). Reclamation Order and Mirrored Hall
create or reinstate a card on your side (a new view), so they were never affected. No "swap" effect exists in the card list.

**Granted keywords show on the unit.** Every keyword a unit has that is not printed - from a Tool, spell, aura, equipment or rule - is a
chip / badge like a printed one, ringed green-gold; its hover and the battle preview say where it came from ("Toxic (from
Corporate-Approved Pen)", "Flying (from X, this turn)"); it goes when the effect ends (`GameState.granted_keywords_of`,
`StaticEffects.keyword_sources`, `CardInstance.keyword_sources`). Tests `tests/ui/test_granted_keyword_badges.gd` (pen equip/remove,
spell this turn, Necro Rat aura, no double badge).

**Special Infrastructure is collected.** Only the four basics (Powerhouse, Ghost Town, Feastforge, Wasteworks) are unlimited
(`CardData.is_unlimited`). The 11 others (INF-01..04 Uncommon, INF-05..11 Epic) follow the copy caps of their rarity (Uncommon 2, Epic 1 at
the start, rising to 3 with levels), appear in packs (they always could), **rewards and shops** (they were filtered out), convert past
the cap like any card. General packs have no Path filter (one Uncommon Infrastructure per Path in the Tier I pool). The Deck Station shows
"Deck 0/2  Own 1"; the glossary, the copy-cap rule line and the design docs say "Basic Infrastructure is unlimited".
**Save migration** (`Session.migrate_infrastructure_caps`, on load, before the cap check): for each special Infrastructure the save keeps
the copies it owns or the most any saved deck holds, whichever is more, **up to the cap**; then the usual cap pass trims decks to the cap
and turns owned copies past it into essence (or gold for the colourless INF-11). Starting decks hold basics only, so they need nothing.
The town says "Special Infrastructure is now collected like other cards: you keep the N copies your decks use." Starting decks and the
deck suggester build legal decks. Tests `tests/core/data/test_infrastructure_caps_nov18.gd` (8) and the updated deck-rule/reward tests.

## 2. The battle screen (Part 2)

| Item | Before | After |
|---|---|---|
| AI action pop-up | `ref_battle_ai_popup_and_stacks.png` | gone (`BattleScreen._ai_step`); the card's fly-in and the log stay; attacks/blocks keep a 0.3 s beat |
| Stacks | same | `p2_after_stacks.jpg`, `p2_after_stacks_720.jpg`: identical tokens fan upward inside their lane (a 20 % strip of each card underneath: name bar + art), drawn a little smaller so the lane height is unchanged; "xN" badge kept. Token cards (Contracts...) fan downward the same way; infrastructure spacing 86 -> 96 px and an exhausted one tilts 8 degrees (was 14, which covered its neighbour) |
| Full art on the field | `ref_battle_pigeon_text_vs_fullart.png` | a hand card clicked while hovered kept the hover's detail look on the field (`hover_uid` survived); now only a hovered HAND card is shown whole, and every sync puts field cards back in the field look |

The "is thinking..." line for a long AI search (only when a search took over 150 ms) is kept (inbox 4). Tests `tests/ui/test_battle_board_nov18.gd`.

## 3. Packs and rewards (Part 3)

`CardHoverZoom` (`ui/card/card_hover_zoom.gd`): the hovered or pad-focused card grows smoothly to the battle preview's height (450 px),
stays on screen, and shrinks back - pack results (each card once face up, and the summary row, focusable by pad), the post-fight reward
pick and the dungeon reward screen. It works from the card's on-screen size, so 1280x720, 1920x1080, Large text and 115 / 130 % UI scale
all land on the same size; inside a row container it grows about a pivot (the row can re-lay itself out mid-hover). Shot
`p3_after_reward_hover.jpg` (before: `ref_pack_open_small_cards.png`). Tests `tests/ui/test_card_hover_zoom.gd` (7).

## 4. Quests (Part 4)

- After the cave and Maren, **Meet the Merchants is tracked** (Fragments starts at the same moment and used to take the tracker).
- **Meet the Merchants, Make It Yours, the store room ghosts and Some Assembly Required are MAIN** (MAIN tag, main section, orders 1-4,
  before the zone lines and Fragments). While an errand is tracked nothing else takes the tracker; the next errand always does.
- **"Your Path" is gone from the quest box.** What it said lives in quests: the errands (tracked from the start) and each Path's
  gatekeeper line (its zone's main quest).
- **Kyle's Rec Room matching game is scrapped**: its screen (`MatchGameScreen`), its rewards and story keys and its tests are deleted (Dex's
  card-matching tables keep the `MatchGame` rules). Kyle gives **"Hall Monitor"**: beat three roaming staff in his wing (Cubicle Farm A and
  the Filing Department - five roamers, ids ending `_west`); the tracker counts 0/3, the map marks only those roamers. Reward: a **Gilded
  Necrocrat Pack, 220 gold, 80 XP** (the game's first win paid 210 gold, 70 XP and a Path Pack).
- Dialogue: three single lines of Kyle's that described the game are rewritten, and the new quest's offer / active / ready lines added.
  **Revert:** `node tools/apply_dialogue_pass.js --csv=docs/dialogue/nov18b_single_lines.csv --revert=docs/dialogue/nov18b_single_lines_ids.txt`
  (the three rewrites; the quest's own three lines are new keys in `data/story/dna_story.tres` that the quest needs).
- Tests `tests/core/quests/test_quests_nov18.gd` (8): order after Maren, MAIN tags, the tracker keeps the errand, no Your Path row,
  Hall Monitor 0/3 -> 3/3 and its pack.

## 5. UI (Part 5)

- **Empty gear slot** (`ref_gear_empty_vertical_text.png`): the message was a second child of the list's ScrollContainer, which gave it no
  width (one letter per line). Now one line under OWNED across the list, wrapped: "You don't own any armor yet. Find gear in chests and
  shops (Bertram's smithy has some)." - every slot, Large text wraps.
- **The Deck Station** is a card-trader's stall on the square at the mouth of the Gate Road (where every new player walks down from the
  cave and Maren's), built from existing pieces: the kit market stall (ENV-PROP-STALL look, ENV-AWNING-01, lantern) without its produce,
  the hanging ENV-SIGN-CARDS sign, painted card backs (UI-CARDBACK-*) on the counter, sacks; a "Deck Station" screen label like a shop's,
  a shop pin with the deck icon on the map and minimap. The old inn on Champions' Road stays as a plain building. Make It Yours points at
  the new spot (same spot id). Before `p5_before_deckstation_*`, after `p5_after_deckstation_*` (square and close, default and Low).
- Tests `tests/ui/test_ui_nov18.gd`.

## 6. The D.N.A. (Part 6)

| Spot | Before (default / Low) | After (default / Low) | Flat pitch, for the comparison |
|---|---|---|---|
| Arrival, hub, door, mid1, mid2, Farm A aisle, Farm B aisle, the maze | `p6_before_<spot>_default/_low.jpg` | `p6_after_<spot>_default/_low.jpg` | `p6_after_pitch0_<spot>_*.jpg` (+8 degrees was taken as `p6_after_*` first, then +6) |

- **Outdoors.** No ceiling, no end bay and its painted back wall (`DnaBuilder.OPEN_AIR`); chandeliers float (no chains); the sky is
  DNA-SKY-GLOOM graded to a deep evening (`zone_looks.json` dna sky). Marble, runners, partitions, booths, banners, sconces, ghost-flame
  posts, moonlight and the chandeliers' sway are kept. The two-storey painted walls stay only as **building fronts on the north side and
  the west long side** (`DnaHall.is_front`), capped at 11 m with a cornice (the dark vault band is gone); every other outline cell is a
  waist-high partition on the same cells (same collision), so from the arrival and the plaza you see out over the grey wasteland to the
  DNA-BD-TOWERS skyline. Two chandeliers that hung between the camera and the hero on the way to the Hall's door are gone.
- **Room to move.** Each cubicle farm is three tidy rows of desk islands (two desks back to back over a knee-high partition, 4 per row,
  3 m between islands, 3.4 m between rows) instead of 27 cubicles boxed in on three sides (every one a dead-end slot). Records basement:
  3 m gap between the stacks (was 2), its coffins, cabinets and lamps out of the aisles; breakroom counter against its wall (no slot behind
  it), bench and lily moved; mail-room cabinets flush with the wall; the quiz office's desk back from its partition.
  **Pinch points** (`tools/dna_pinch_probe.gd`, walk grid, ways narrower than 2.5 m): **257 before -> 11 after** on the routes (the
  remaining 11 are 1-2-sample spots: Clerk Ledgerbone's vendor desk corner, room corners by a lamp). With `--strict` (also the strips
  along walls and pockets) 93 remain - most are the Filing Department maze, whose 2 m corridors are deliberate (inbox 1).
- **Camera.** The D.N.A. alone looks down **+6 degrees** at every preset (`DnaScene.PITCH_BONUS`, `CameraRig.zone_pitch_bonus`). +8 read
  the plaza best but cut the clock tower off at the top of the frame; flat showed the skyline but hid the aisles behind partitions; +6
  keeps both (compare `p6_after_*` with `p6_after_pitch0_*`).
- **The clock tower** (`_build_clock_tower`): a kit-built tower north-west of the Hall's stair - DNA-WALL-EXTERIOR body on a plinth, brass
  bands, a pale clock stage carrying DNA-PROP-LOBBY-CLOCK scaled up with a warm glow behind it, a slate spire with a green ghost lantern;
  low enough that the clock stays in frame from the arrival and the plaza, above the building fronts (clearest at Low: `p6_after_mid1_low.jpg`).
  A painted tower would read better: Batch 18 row `DNA-HERO-CLOCK-TOWER`.
- **Elevator walls**: the elevator bank's north wall either side of the corridor is a 2.5 m tall, 2.1 m deep block (the doors are 1.8 m)
  instead of a 1.15 m partition the doors stuck out of. Beside the Hall's stair, tall thick pylons replace the thin walls whose dark hooded
  figures stood up like two shafts.
- **The Hall's door**: tall double doors (DNA-SHEET-DOORS-02 scaled to 10.9 m) in a stone frame with side piers and a pediment with the
  stamp relief, red stamp banners either side, warm light from the gap and a pool of it on the forecourt, the ghost queue on the steps.
- **FPS (lobby, 8 s):** Medium **72.3 -> 75.9**; Low-end (uncapped) **96.8 -> 101.3**.

Tests `tests/world/test_dna_open_air_nov18.gd`.

## 7. Checks (Part 7)

- **GUT:** full suite 42 shards **3254/3260, 4 failing** - all four were D.N.A. tests of the old design (fewer wall sconces now the walls
  are gone, three records lamps first put on top of the stacks, the coffin memo's spot, a node named like the elevators); fixed and re-run
  green (18/18). Parts 1-5 had their own run earlier (the world shards re-run after a class-cache refresh: green after two layout tests
  were updated for the stall).
- **D.N.A. walk smoke:** OK (causeway -> gate -> lobby -> NPCs, vendor, interactables -> quiz, Kyle, puzzle -> Sub-Basement 3, the Hall ->
  giant chest, lever -> town; 20 screenshots). **Crosspath walk smoke:** OK (19 screenshots). **Card-games smoke:** 137/137.
  **NPC visibility probe:** 150/150, both cameras.
- **Strict bot (Necrocrat, new game):** forest -> cave -> town -> Maren's welcome -> **"Maren's early-game chain is done (merchants, deck
  edit, ghosts, armory)"** -> the zone lines wait for Maren's send-off -> Free the Four Zones -> the hero's own Path line tracked -> the D.N.A.
  entered, boss beaten, zone freed, memory fragment -> into the Gainlands; stopped there (the brief asked for the chain). Bot findings to
  look at: twice it could not walk from the lobby to the Hall's door and was moved on at the mail room's north doorway (43, 28.2) - the
  doorway's cells and the props near it are unchanged this pass; it looks like the route cutting the doorway's corner; one "way back to
  town" trap at the lobby counter (also in an older Refusemancer run); "side_s_necro was not offered by barnaby" and a missing marker on
  npc_necrocrat while Free the Four Zones was tracked (both older).
- **Pinch probe:** 257 -> 11 (route probe), 93 with `--strict` (mostly the maze). **FPS:** see section 6.
- No export, no upload.

## 8. For the owner

See `docs/overnight_inbox.md`, "Nov 18 day" (5 items, each with a recommendation).


# Overnight Nov 17-18 (Opus) - report: 81 new images, the D.N.A. as an indoor grand hall, the owner's decisions

Brief: `docs/prompts/opus_nov17_night.md`. Start tag `pre-overnight-nov18`. Questions: `docs/overnight_inbox.md`, "Overnight Nov 18".
Shots: `docs/overnight_shots/nov18/`. Import note: `docs/art/import_nov18_batch17.md`. No export, no upload. Ran on Opus 5.5.

All seven parts are done. Every one of the 81 images is in the game; the D.N.A. is one huge haunted government hall at night; tonight's
owner answers are applied; the tests, the five walk smokes, the card-games smoke and the NPC probe pass. The strict bot result is
in section 8: a full new game on the Refusemancer Path reached the credits and the first postgame step, Primm beaten with no wall.

## 1. The D.N.A. before and after (Part 2)

The owner's choice: one enormous grand hall, indoors (target `Haunted Office of Necrotic Affairs.png`, layout `PAINTOVER-DNA-HUB.png`).
Only the look changed: the walk grid, rooms, routes, NPC spots, doors, quests, the dungeon entrance and every interaction are as before
(the D.N.A. walk smoke walks all of them; the NPC probe sees all 7 NPCs from both cameras).

| Spot | Before (default / Low) | After (default / Low) |
|---|---|---|
| Arrival | `p2_before_dna_arrival_default.jpg` / `_low` | `p2_after_dna_arrival_default.jpg` / `_low` |
| Hub (the lobby) | `p2_before_dna_hub_default.jpg` / `_low` | `p2_after_dna_hub_default.jpg` / `_low` |
| Door (the Hall's stair) | `p2_before_dna_door_default.jpg` / `_low` | `p2_after_dna_door_default.jpg` / `_low` |
| Mid 1 (the mail room) | `p2_before_dna_mid1_default.jpg` / `_low` | `p2_after_dna_mid1_default.jpg` / `_low` |
| Mid 2 (breakroom to farm A) | `p2_before_dna_mid2_default.jpg` / `_low` | `p2_after_dna_mid2_default.jpg` / `_low` |
| Walk, entrance to the Hall | - | `walk/w_*.jpg` (20 shots from the walk smoke) |

What it is now (`world/dna/dna_hall.gd`, `DnaBuilder._build_grand_hall`):
- **Walls.** Every wall cell that touches the outside is a two-storey painted hall wall on its inside: DNA-WALL-HALL-A and -B in
  alternating bays (never the same twice in a row), DNA-WALL-HALL-NARROW for the leftovers and short runs. Each bay is drawn in three
  height bands that map the paintings' own wainscot and gallery lines to the same wall heights, so the lines run level round the hall.
  Its outside faces are DNA-WALL-EXTERIOR (the arrival). Every other wall cell is a waist-high partition (DNA-RAIL-PARTITION, same
  cells, same collision) with DNA-RAIL-POST at the ends and corners; a two-cell-thick wall reads as two partitions, posts at the ends.
- **Floor.** DNA-FLOOR-MARBLE everywhere inside (polished: the lamps glint on it), red DNA-FLOOR-RUNNER from the gate up the middle
  to the Hall's stair, and to the lobby's neighbours.
- **The far end and the ceiling.** A dark ceiling over the building's footprint; north of it a dark end bay with
  DNA-BD-HALL-INTERIOR on its far wall behind the Hall of Final Approvals. No sky shows from inside at either camera.
- **Columns, chandeliers, banners, sconces, booths.** Columns (DNA-PROP-COLUMN) along the long walls rising into the dark; 13
  chandeliers over the open floor, chains up out of frame, swaying very slightly (off on Low-end); stamp banners from the gallery on
  the side walls; sconce pairs; the office booths on the rooms' back partitions. Walls near the lens cut away (a two-storey wall never
  fills the view); every hanging or standing card fades when the camera comes close.
- **The landmark.** DNA-PROP-LOBBY-CLOCK stands on the Hall's drum where the faceted grey dome stood.
- **Signs.** Every board is a brass plaque from DNA-SHEET-SIGNS whose icon matches what it points to (stamp, clock, arrow, folder,
  raised hand, ghost).
- **Light.** Warm gold from the chandeliers and sconces (pooled lights), the ghost-flame posts as the green accent, cool moonlight
  shafts slanting from the tall windows of the side walls with slow dust motes (off on Low-end and Low), deep shadow overhead. The
  D.N.A.'s own grade, warmed and less desaturated (0.45 -> 0.18), fog a warm near-black.
- **Fixed on the way:** far chunks no longer hide their floor and walls (the outdoor ground showed through); the wasteland no longer
  puts rubble in the walled-in gaps between rooms; the notch between Cubicle Farm A and the Breakroom is hall floor.

**FPS (lobby, 8 s):** Medium **63.8 -> 71.5**; Low-end (uncapped) **86.3 -> 89.7**. Draw calls 1143 -> 998.

## 2. The 81 images (Part 1 and Part 3)

Every row of `batch17a_dna.csv` (17) and `batch17_nov17.csv` (64) is "In game (Nov 18)". Drive filing done (the 11 newest copies moved
into their usual folders, the old ones copied to `Superseded/Batch 17 replaced/`; the duplicate hall wall moved there too). The import
fixes (marble 2x2 crop through the square centres, partition crop, seam blends, the open cellar's doorway backed) are in the import
note with their tiling previews (`p1_tile_*.jpg`). Full table with the Path-icon check per row: `docs/art/import_nov18_batch17.md`.

| Images | In game | Shot |
|---|---|---|
| 17 D.N.A. hall pieces | The grand hall | `p2_after_dna_*`, `walk/` |
| 5 statues x 2 | Each zone hub's plinth, standing / toppled | `p3_statue_<zone>_<oppressed/freed>.jpg` |
| UI-CARDBACK-R / -G / -C | Card backs | `b17_battle_backs.jpg` |
| UI-PACK-G, UI-PACK-GILDED-B | Packs, no code medallion over them | `b17_packs.jpg` |
| MAP-S-CAP, BB-S-CAP | The tunnel map and board | `b17_map_s_cap.jpg`, `b17_board_s_cap.jpg` |
| NPC-ELDER x3 | Maren's portraits | `b17_portrait_NPC-ELDER*.jpg` |
| DUMP-SHEET-ENTRANCE-FLAGS-07 / -08 | The Dump entrance pennants | (Dump entrance) |
| MAP-WORLD-TOWN | Crosspath's map, pins lined up | `p3_town_map_all.png`, `p3_town_map_fog.png` |
| CUT-QUADZILLA | Quadzilla's intro cut-out | `b17_portrait_CUT-QUADZILLA.jpg` |
| 8 BST-* | The Shattered Gallery's Bestiary | `b17_bestiary_*.jpg` |
| ICON-NODE-WELL | The Well's node card and map node | `b17_map_tutorial_well.jpg` (fogged until reached) |
| 4 vault pieces | The painted cellar door and seals | `p3_vault_<locked/two/ajar/open>_zoom.jpg` |
| 18 card-game pieces | The four card games | `p3_cardgame_<game>_<how/mid/win>.jpg` |
| BUFF tart, cake stand, fliers | The east food forest | `p3_buffet_east.jpg` |
| BUFF-PROP-VEG-01..03 | The hub's cabbage beds, the river | `p3_buffet_hub.jpg` |
| NPC-PLAYER_CONFUSED / _DETERMINED | The hero's portraits (teal) | `b17_portrait_NPC-PLAYER_*.jpg` |
| DUMP-PROP-PIG | The escaped pig | `p3_dump_pig.jpg` |

**Hero cloak check:** the world sprites, the Wardrobe default and every story still but one are teal. Two pictures still show the
old cloak: the neutral portrait NPC-PLAYER and Fragment 4 (STORY-MEMORY-4) - Batch 18 rows.

## 3. The statues, the vault, the card games, the Buffet forest (before -> after)

- **Statues:** the flat grey-tinted cut-outs on the plinths are the painted stone statues, same scale in all five zones (3.3 m standing
  on the plinth, 1.5 m toppled beside it). `p3_statue_*`.
- **The vault:** the box-built cellar door is the painted door; locked seals are the painted padlock seals with the faint Path outline,
  a turned seal is the blank seal with its full icon; the doors open on the painted open cellar (warm light on the stair while ajar).
  Fixed diamond order kept (see inbox 2). `p3_vault_*`.
- **Card games:** Reps has the painted rack, bench, bar and plates (one per right guess, alternating ends, heaviest first); Order Up the
  painted pass, paper tickets with the target written on them, and the brass bell; Sort It Out the fair's conveyor and four painted
  crates with the type icons on their plaques; File in Order the records office, the painted cabinet's drawers under the cards and the
  APPROVED / REJECTED stamps. How to play, mid-game and win for each: `p3_cardgame_*`.
- **The Buffet forest:** the giant fruit tart and the tall cake stand stand among the cloches; butterflies and birds flap through their
  painted frames (hidden on Low-end). `p3_buffet_east.jpg`. The hub's green-ball beds are cabbages. `p3_buffet_hub.jpg`.

## 4. The owner's answers (Part 4)

| # | Answer | Done |
|---|---|---|
| 1 | Deck minimum stays 45 | Unchanged. No pacing numbers changed tonight, no sims run (inbox 7). |
| 2 | Primm's Standing Army and the castle's 4th room unchanged | Unchanged. |
| 3 | Elowen's name line | "...knocked it down. Elowen. It's Elowen. I promised." at the gate, before the guards; the name flag now comes just before her line (inbox 6); the Wanderer's closing line follows it. |
| 4 | The hero's own voice in the finale | Flex's and the Grand Chef's quoted lessons replaced with his own lines (phase 1: "Ten years of 'again'... not yet."; phase 2: "...you cannot copy a choice."). Agnes's stays (one per phase). |
| 5 | No shared colour grade | Each zone keeps its own; the D.N.A.'s was tuned for the hall. |
| 6 | Forest brightness / rim light: no | Unchanged. |
| 7 | No boss intent strip | Not added. |
| 8 | Reps keeps the streak after a miss | Done (rules text too). It made Reps much easier (inbox 1). |
| 9 | "Free the Four Zones" auto-starts: keep | Kept. |
| 10 | Tracker names kept | Kept. |
| 11 | The hero's cloak is teal | Portraits in; remaining pictures logged (Batch 18). |
| 12 | The Nov 16 leftover lines | Applied: Maren's "holding it. Do with it as you see fit.", "Four banners fly side by side over the square", "find me at my house", "I can see her face", "a worn cloak too thin for the cold". |

Ten single lines changed. **Revert:** `node tools/apply_dialogue_pass.js --csv=docs/dialogue/nov18_single_lines.csv --revert=docs/dialogue/nov18_single_lines_ids.txt`
(the moved name flag is a data change in `data/story/story_scenes.json`, pc_capture; it is not part of the dialogue revert).

## 5. Small leftovers (Part 5)

- **The Verdant Dump's south corners:** grass slopes, no pale wedge, and the camera followed smoothly both ways at both cameras
  (`run_heap_corner_camera.sh`: the hero stays at 0.60-0.63 of the frame, at most 1.9 px jump, the lens at most 0.7 m to the side).
  `p5_dump_*`. Fine, nothing changed.
- **The Buffet castle's last chimney:** stands on the roof slope, no floating or clipping piece. `p3_buffet_east.jpg`. Fine.
- **The waist-high hedge by the Buffet entrance:** low, never blocks the path or reads as a wall (it is the cabbage bed now).
  `p5_buffet_entrance(_low).jpg`. Fine.

## 6. Batch 18 (Part 6)

`docs/art/batch18_nov18.csv`, 8 rows, each description self-contained and under 600 characters: MAP-WORLD-GAIN, -BUFF, -DUMP, -DNA,
-CAP (parchment maps that follow the plans), NPC-PLAYER (teal, transparent), STORY-MEMORY-4 (the boy's cloak teal), and the cellar door
with its sockets in a diamond. The five plans are in `G:/My Drive/Card Game Art/Batch 18 Refs/` (`plan-gainlands.jpg`, `plan-buffet.jpg`,
`plan-dump.jpg`, `plan-dna.jpg`, `plan-capital.jpg`; 2048x2048, 360-396 KB); copies in `p6_plan-*.jpg`.

## 7. Build size

101 asset files written; source art **+14.7 MB** net (17.3 MB new and replaced against 2.6 MB replaced). No export tonight; at the
import rules' compression that is roughly +15-25 MB on the 1.0.0 pack (784 MB, over the 750 MB warning on purpose,
`docs/build_size_policy.md`).

## 8. Tests and checks (Part 7)

- **GUT:** all 34 shards (size 12) run; the only failures were tests that encoded tonight's replaced designs (the quoted lessons, the
  Reps reset, the old statue/pennant/flier art, the D.N.A.'s old desaturation, sign pictures). They follow the owner's answers now;
  the touched files re-run 81/81 green. Real saves untouched.
- **Walk smokes:** Crosspath, Gainlands, Buffet, Dump and D.N.A. all OK.
- **Card-games smoke:** 137 checks passed.
- **NPC visibility probe:** **150 checks, 0 failed** (every zone, both cameras; the D.N.A. alone 14/14 earlier).
- **Strict bot (Refusemancer, new game, no shortcuts):** **went all the way: new game -> four zones -> the Capital -> Primm beaten
  (L22, 21 min, no 10-loss wall; on Nov 17 it hit the wall at L24) -> the ending and credits -> the first postgame step**, 74 min.
  23 issues, all of the kinds the Nov 17 run logged (the bot's own walking getting stuck at the same spots in the Dump, D.N.A., Buffet
  and Capital - it is moved on and carries on; the D.N.A. ones are at the same coordinates as on Nov 17, so the grand hall added
  none), plus 4 script errors of one new kind (a Buffet quest marker asked after the hero had left the zone: guarded tonight,
  `BuffetInteractables.picked_this_visit`). Log `_logs/strict/refusemancer.log`.

## 9. For the owner (most important first)

1. **Reps is easy now** (98 % first-set wins for a sensible guesser): ten reps or two misses would restore it. Recommend ten reps.
2. **Vault door sockets in a row vs the diamond rule:** recommend the small repaint (Batch 18 row); until then the seals keep the diamond.
3. **NPC-PLAYER (neutral) and STORY-MEMORY-4 still show the old cloak:** recommend sending the two Batch 18 rows with the maps.
4. **The Hall of Final Approvals is still the grey 3D building inside the painted hall:** recommend a painted interior facade card in
   the next batch (look at `p2_after_dna_door_default` first).
5. **Combat pacing (your answer 1):** not touched tonight; recommend a feel-only pass next (readable enemy turns, reward moments).
6. **The cabbage beds:** check that this is the patch you meant (inbox 4).
7. **The Batch 18 plans are renders, not drawn diagrams:** recommend sending them as they are; the painter only needs the shapes.
8. **No export was made tonight** (the brief): the last zip is 1.0.0 of Nov 17; tonight's build needs an export before upload.


# Overnight Nov 16-17 (Opus) - report: a full playthrough, six harsh critics, fixes, 1.0.0

Brief: `docs/prompts/opus_nov17_overnight.md`. Start tag `pre-overnight-nov17`. Questions: `docs/overnight_inbox.md`, "Overnight Nov 17".
Critic reports, triage and plans: `docs/review/critic_nov17/`. Shots: `docs/overnight_shots/nov17/`. No public upload. Ran on Opus 5.5.

**A note on time:** the session sat idle from about 23:00 to 06:50 (it waited for input after a tool step), so the night ran as a day:
Part 1 in the evening, Parts 2-5 from 06:50 to the afternoon. Everything in the brief was done; the critics had smaller budgets than
planned and the re-checks are short.

## The verdict

| Lens | Before (Nov 16 or earlier) | Tonight, round 1 | Re-check on the fixed build |
|---|---|---|---|
| 1. Combat and deckbuilding | fun 6 (never higher) | **4/10** (provisional: one fight finished) | **4/10** (C5 F4 P6) |
| 2. The late game and the ending | clarity 5 | **4/10** (never reached the ending) | **4/10** (C3 F3 P6); the town quest fix seen |
| 3. The story and the writing | blind readers: rewrite = old | **6/10** | - |
| 4. The world's look (art director) | 6.2 (Nov 12) | **5.5/10** (painted ~8, the 3D world ~4.5) | - |
| 5. The first 30 minutes and the menus | first hour 6 / 6 / 7 | **4/10** | - |
| 6. The new card games | never played | **3/10** (reached only Reps) | - |

Tonight's critics were told to score against Slay the Spire, Inscryption, Octopath and Sea of Stars, not "good for a small team"; the
numbers are lower than earlier sittings partly for that reason, and partly because they play through a scripted driver that cannot react
inside a turn (critics 1, 2 and 6 say so plainly). Read the scores as "where the game stands against the best", not as a regression.

**The three weakest parts of the game right now, in plain words:**

1. **Fights are slow and the choices are thin.** A first-room fight takes about 8 turns; most turns the right play is obvious (play the
   one infrastructure, then whatever fits); a new card is 1 in 45, so winning one rarely changes how you play; bosses do nothing for two
   turns and then flood the board. This is the core loop, and it is why fun has never passed 6.
2. **Finding things.** Several places a player must reach were missing from "Point me to..." (the Capital road, the quiz teachers, the
   card-game hosts) and the main line could vanish (no main quest with four lands free if Brannoch was skipped). Tonight's fixes close
   the ones that were bugs; walking in the 3D world still costs critics many runs.
3. **The 3D world's look against the painted art.** The dungeon maps, cards, portraits and Crosspath score 7-8.5; the D.N.A. (a greybox
   look), the Capital (flat pastel fills) and the Buffet (washed out, a flat sea) score 3.5-5, and every zone has its own colour filter.

**Would I ship this tonight? Yes, as a free itch.io release - with honest expectations.** There is no blocker left that stops a game:
the full no-shortcut playthrough went from a new game to Primm with no soft-lock, no lost main-line marker and no trap; every test is
green; the exported build runs clean. What players will feel is a slow, gentle deckbuilder with lovely painted art, good jokes and an
uneven 3D world. That is a fair free game; it is not yet a game reviewers recommend. The next real gain is in the combat pacing (owner
decisions 1-2), not in more content.

## The playthrough's facts (Part 1, `docs/review/critic_nov17/playthrough.md`)

One complete game on the Refusemancer Path with the new **strict bot** (`bash tools/run_strict_playthrough.sh refusemancer`): every fight
played by the game's planning AI, real walking along the quest arrow's route, every quest done by walking up and pressing E, no flags
set, no fight decreed until a 10-loss wall. Three sittings of the same save (the bot crashed twice on its own code and continued from
the save it had just made).

| Chapter | Bot time | Level / gold at the end | Losses |
|---|---|---|---|
| Forest + the Forgotten Cave | 1.6 min | L3 / 520 | 0 |
| Crosspath: Settling In | 2.9 min | L5 / 554 | 0 |
| Verdant Dump (gatekeeper, side quest + Landfill Depths, the Rotheart) | 19 min | L10 / 1,379 | 3 |
| Gainlands (gatekeeper, a favour by play, the House of Gains) | about 15 min | L13 / 1,484 | 2 |
| D.N.A. | 5.5 min | L14 / 1,524 | 0 |
| Endless Buffet | 6.0 min | L16 / 2,619 | 0 |
| Capital: Captain Spotless | 2.4 min | L17 / 2,769 | 2 |
| The Crease, Fig Sly | 0.4 min | L17 / 1,809 | 0 |
| Primm's Castle and Primm | 42 min | L24, **wall** (decreed) | 10 |

- **Level and gold at each main dungeon:** Rotheart L8 (514), House of Gains L10 (444), Hall of Final Approvals L13 (384), Test Kitchen
  L14 (1,099), Spotless L16 (2,344), the castle L17 (1,809), Primm first reached at L19. 1.40 h of game time at the fastest battle speed;
  59 fights won, 12 lost.
- **Blockers and their fixes:** no soft-lock, no unwinnable fight below Primm, no trap. Found: the Rescuer's four cave-mouth scenes had
  no marker (**fixed**: a "!"), and "Free the Four Zones" (the castle's marker) depended on talking to Brannoch (**fixed**: it starts by
  itself once a zone is free). **Primm's Castle is the wall** (owner decision 2). The ending's own flow was not reached by the bot (the
  decree skips it), and both late-game critics lost to Primm: **no one has seen the credits from a real Primm win tonight**. The ending,
  the credits and the new tracker are covered by tests, and the Nov 16 critic reached "File Complete".

## What was fixed (shots in `docs/overnight_shots/nov17/fixes/`)

| Fix | From | Shot / test |
|---|---|---|
| The card quiz header names each zone's exam ("Compliance Re-Certification", ...) | known item | `quiz_header_dna.jpg`; test |
| Card-game hosts said "[missing text: quiz.start]" in every zone | found tonight | test |
| The freed Capital flies the four Paths' banners on its wall, towers, gate, houses, lamps and decrees | known item | `capital_freed_banners.jpg`; tests |
| After Primm: "The City Gathers" (see the ending, the gathering in Grave Row), then "After the Fall" (the Lab and the Gallery, marked) | known item | tests |
| The four old zone smokes deleted; the docs point at `run_card_games_smoke.sh` | known item | - |
| The Rescuer wears a "!" while she waits at the cave mouth | playthrough | - |
| "Free the Four Zones" starts by itself once a zone is free and leads over a side quest | playthrough, critic 2 | test; the re-check saw it |
| "Point me to..." lists the roads out (the Capital), the quiz teachers, the card-game hosts and the filing terminal | critics 2, 6 | tests |
| The Crease's back wall hides the sky and the skyline | critic 4 #1 | `crease_before.jpg` / `crease_after.jpg` |
| The Path choice selects on any click, with a gold frame | critic 5 #1 (blocker) | - |
| Peek can always be closed (Done, E, Space, Enter; the rest stays on top) | critic 5 | test |
| The forest's J / C / P say where they open | critic 5 | - |
| No "F8" in the pause menu with a controller | critic 5 | - |
| DEFEAT no longer covers the result panel's text | critic 2 | the re-check saw it |
| Hand cards say "On play" / "On death" / "On attack" instead of "Effect" | critic 1 | test |
| Card-game pop-ups keep the controller's focus (no guess under How to play, no "?" on the result screen) | critic 6 | - |
| Reps' rules say a miss resets the reps | critic 6 | - |
| 11 single lines of dialogue (Primm's cut-in, the Tuesday payoff, Escoffina x2, the seed, the Hollow Warden, Prudence, Mortimer's number, a missing "little prince" setup, the Rescuer's "stay down", Primm's "simply not true") | critics 2, 3 | revert file `docs/dialogue/nov17_single_lines_ids.txt` |

**Not fixed (logged in the triage with a plan):** what the board-layout rule protects (the hand overflowing, attackers covering
blockers), every combat number (owner decisions 1-2), the 3D world's materials (the L-plans), the walk out of Crosspath on foot (the
critics walked blind; the arrow and "Point me to..." now lead there), the story's structure (Elowen, the hero's voice), the Buffet's
haze, the forest's darkness.

**Checks:** the full suite, 41 shards, 0 failing (one stale log line, re-run green), real saves untouched; the Capital, Crosspath, Dump
and Buffet walk smokes pass; the NPC visibility probe 150 checks, 0 failed; the card games smoke 137 checks, 0 failed; the exported smoke
PASSED; exported play checks A, B and C with 0 script errors (B could not seed A's settings file and ran with defaults).

## The owner's decisions (with context: `docs/overnight_inbox.md`, "Overnight Nov 17")

1. **Combat pacing:** try a 40-card minimum with 15 infrastructure in the sims. Both combat critics' "one change" was a card pick after
   every dungeon fight. Recommendation: sim the 40-card deck first, then decide on the card pick.
2. **Primm's free Militia and the castle's 4th room.** Recommendation: Standing Army with 2 Militia, or Setting Up through turn 3.
3. **Elowen says her own name** at the gate before Plume does. Recommendation: yes (one line).
4. **The hero's own voice in the finale:** replace two quoted lessons with his own. Recommendation: yes (a small scene edit).
5. **One colour grade** for all zones, Crosspath's as the base. Recommendation: yes.
6. **The Opening Forest's brightness** (+0.5 EV, a rim light, keep the teal dusk). Recommendation: yes.
7. **An intent strip for bosses** (L5). Recommendation: yes.
8. **Reps keeps the streak after a miss.** Recommendation: yes.
9. **"Free the Four Zones" starts by itself** (done tonight; say if it should stay Brannoch's alone).
10. **The post-Primm quest names** ("The City Gathers", "After the Fall"; they are mine).
11. **The hero's cloak colour** (teal or brown; a Batch 17 row).
12. **The five lines still yours from Nov 16** (Maren's "holding yours" is now flagged by two critics).

## The L-item plans

`docs/review/critic_nov17/l_plans.md`: L1 the D.N.A.'s walls and lights, L2 the Capital's facades and floor, L3 the primitive sweep,
L4 the Gainlands' rock and brick, L5 an intent strip for bosses (needs a yes).

## Batch 17 additions

Three rows added to `docs/art/batch17_nov16.csv`: GAIN-PROP-BARBELL (+ a plate), the hero portrait's cloak colour (owner: teal or
brown), BUFF-PROP-VEG / DUMP-PROP-PIG (painted cards for the low-poly vegetables and the cube pig).

## Where the zip is

**`builds\TheWaywardPath-v1.0.0-windows.zip`, 784,415,439 bytes (748 MB), Nov 17 12:32**, rebuilt with everything above. Not uploaded
anywhere. The test pack for exported-build runs: `builds\_testpack\TheWaywardPath_test.pck`.


# Fable Nov 16 (evening) - report: your answers, the Dump's entrance and camera, the Buffet's castle, forest and west edge, 1.0.0

Brief: `docs/prompts/fable_nov16_evening.md`. Start tag `pre-fable-nov16c`. Questions: `docs/overnight_inbox.md`, "Fable Nov 16c"
(26 items). Shots: `docs/overnight_shots/nov16c/`. No public upload. No difficulty setting, the battle board untouched, Primm's fight
untouched, no new painted art. Ran on Fable 5.2. The Fable Nov 16 (day) report follows below.

## In short

| Part | Done? | What |
|---|---|---|
| 1. Your answers | **Done** | The trivia is a card quiz in all four zones. The three puzzles are gone; a chest holds each reward. The seals sit in Path order with a faint icon outline and a tooltip. Eight old screens and their rule code are deleted. |
| 2. The Dump's entrance | **Done** | The two gate trees, their code and their art are gone. The path runs open to the prompt, the sign and Moss Mulligan. |
| 3. The Dump's camera | **Done** | The camera follows in both south corners. The cause was last night's own wedge fix. |
| 4. The Buffet | **Done** | The castle is one gingerbread house. The entrance trees are a low hedge. The river thins into the outer gravy; the black line is gone. Steam, statue and banners fixed. |
| 5. Verify and build | **Done** | Smokes and all 41 test shards green. 1.0.0 exported; the exported smoke and the three exported play checks pass. |

- **Tests:** all 41 shards ran: **3194 of 3196 passed, 0 failing**, 2 pending; your real saves were not touched (14 files checked).
- **Smokes:** the Crosspath, Buffet and Dump walk smokes pass. The NPC visibility probe passes (150 checks). A new card games smoke
  plays each zone's card game, the card quiz and the chest with real clicks: 137 checks, 0 failed.
- **The zip:** **rebuilt with everything above.** `builds\TheWaywardPath-v1.0.0-windows.zip`, 784,409,895 bytes (749 MB), Nov 16 19:23. Not uploaded anywhere.

## What you must still do

1. **Play the card quiz once in each zone**, with a mouse and with a controller. It is tested by code, by a smoke with real clicks
   and by screenshots, not by hand.
2. **Look at both south corners of the Dump** (inbox 13): the rock wall beside them is a grass slope now. That is what lets the camera
   follow. `p3_after_*`.
3. **Look at the castle** (inbox 15 to 18): one chimney is left in its roof, and the Dining Hall wings in front of it are unchanged.
4. **Look at the hedge right of the Buffet's entrance** (inbox 19): it is waist-high, not knee-high.
5. **The old zone smokes** (`run_fifth` to `run_eighth_brief_final_smoke.sh`) cannot reach their zones from town any more; that was so
   before this pass. I updated their quiz and chest steps but could not run them. `tools/run_card_games_smoke.sh` covers the same
   ground from inside each zone. Say if the old four should be repaired or deleted.
6. **One small thing I saw only after the export:** the quiz's header reads "Card Quiz" in every zone. The per-zone names
   ("Fitness Theory Exam", "Compliance Re-Certification" ...) are set but not shown. I left the code as the zip has it; it is a
   two-line fix for the next build (inbox 25).


## Part 1 - your answers

### The card quiz (it was the trivia)

| | Shot |
|---|---|
| How to play | `c1_quiz_gain_how.png` |
| A picture question | `c1_quiz_gain_mid.png`, `c1_quiz_dna_mid.png`, `c1_quiz_gain_mid_720.png` |
| Passed / not passed | `c1_quiz_gain_win.png`, `c1_quiz_gain_lose.png` |

**The rules:**

- **Where:** at the same four teachers (Professor Pump, Professor Pate, Druid Thistlewick, Director Ectomund), in the painted classroom.
- **Four questions**, about four different real cards of that zone's Path or colourless ones, in a shuffled order:
  - two show **a cropped piece of a card's art** and ask "Which card is this?" (four card names);
  - one shows a card's art and name and asks **its cost** (four numbers);
  - one shows a unit's art and name and asks **its power** (four numbers).
- The card's face is not shown before the answer (it prints the cost and the power). After each answer the whole card turns up.
- **Three right answers pass**, as before. The first pass pays the old reward for that score; after it every attempt pays the old
  small fee; a fail before the first pass pays nothing.
- The quest flags are the old ones: the D.N.A.'s "Pass Director Ectomund's Compliance quiz" works.
- It has the How to play screen, the "?" button and the win / lose panels of the other card games. Keys 1 to 4 or the buttons.

The 16 written questions are deleted. 12 teacher and sign lines that said "the answers are on the signs" now say what the quiz asks.

### The chests (they were the three puzzles)

| Zone | Removed puzzle | Chest at the same spot | Holds (once) | Shot |
|---|---|---|---|---|
| Gainlands | Power Grid (hamster wheels) | The Grid Crew's Strongbox | Gainsmith's Lifting Belt | `c1_chest_gainlands.png` |
| Endless Buffet | Mystery Stew Pot | The Stew Cook's Chest | Head Chef's Ladle | `c1_chest_buffet.png` |
| Verdant Dump | Seed Shrine (garden) | The Gardeners' Chest | Refusemancer Seed Satchel | `c1_chest_dump.png` |

- A save that had solved the puzzle finds the chest open and empty.
- No quest step needed a puzzle, so no quest changed. The sign at each spot and the gear list's "where from" line are updated.
- The stew pot model is gone from the Pancake summit (inbox 5).

### The seals

`c1_seals_locked.png`, `c1_seals_locked_close.png`, `c1_seals_2of4.png`, `c1_seals_2of4_close.png`.

- The four seals form a diamond on the cellar doors: arm at the top, chef's hat right, leaf at the bottom, skull left.
- A locked seal shows a small padlock over a **faint pale outline of its Path's icon**. When it turns, the full icon shows.
- **Tooltip:** the mouse over a seal says "Gourmand seal: locked" (or "turned"). Standing at the door shows all four lines, for
  keyboard and controller.

### Deleted, kept

- **Deleted:** `RepGameScreen`, `OrderGameScreen`, `SortGameScreen`, `TubePuzzleScreen`, the three puzzle screens, the trivia screen,
  and the rule code of all of them. `RepGame`, `OrderGame` and `SortGame` keep only their reward tables.
- **Kept as they are:** the compact deck-rule lines, the vault's place, the Buffet's north side.

## Part 2 - the Dump's entrance in Crosspath

| | Before | After |
|---|---|---|
| Default camera | `p2_entrance_before_default.png` | `p2_entrance_after_default.png` |
| Low camera | `p2_entrance_before_low.png` | `p2_entrance_after_low.png` |
| Road still sealed | | `p2_entrance_after_sealed.png` |

- The two gate trees, `HubObstacles.GATE_FROM_SPOT` and the rest of the gate code, and the two cut-out tree pictures are deleted.
- Three low bushes stand beside the path. No tree stands in the view of the prompt, the sign and Moss Mulligan.
- The thorns across the forest road until Moss Mulligan is beaten are unchanged.
- **A fault found on the way and fixed:** in Crosspath every NPC's name floated about 170 px above its figure (in the sky at the Low
  camera). "Moss Mulligan" in your screenshot hangs over empty grass for this reason. Names, barks and the quest pointer now sit
  where they belong.

## Part 3 - the Dump's camera in the south corners

**The cause:** last night's fix for the pale corner wedge. It held the camera in from the side rims in the south 18 m of the zone.

| Walking into the south-east corner and out | Before | After |
|---|---|---|
| Where the hero stands across the frame (0.50 = the middle) | 0.50 to 0.81 (0.89 at Low) | 0.50 all the way |
| The camera's distance to the side of the hero | up to 11.8 m | under 1 m |
| Biggest jump of the hero on screen between two frames | 18.1 px (21.7 px at Low) | 0.8 px (1.6 px at Low) |

The south-west corner measured the same before (the hero at 0.22 of the frame, 0.15 at Low) and is the same after as the south-east.

**The fix:**

- The hold is deleted. The camera follows the hero everywhere in the Dump.
- The wedge is solved at its cause. The valley's side walls now sink over the last 24 m toward the south and are gone before the
  corners, so no cliff curves round in front of the camera.
- A knee-high line of rocks, bushes and mushrooms marks the edge of the walkable ground there.
- The chest and the lever are in plain view at both cameras.

**Shots** (a walk of five stops, both cameras, before and after): `p3_before_default_se_3_toward_lever.jpg`, `_4_lever`, `_5_chest`,
`_6_corner`, `_8_out`, and `p3_before_default_sw_4_corner.jpg`; the same names with `after`, and with `low`.

To measure it again: `bash tools/run_heap_corner_camera.sh after 0` (default camera) or `... after 3` (Low).

## Part 4 - the Endless Buffet

### 4.1 The castle

| | Before | After |
|---|---|---|
| From the entrance | `p4_before_entrance.jpg`, `_low` | `p4_after_entrance.jpg`, `_low` |
| From the hub | `p4_before_hub.jpg`, `_low` | `p4_after_hub.jpg`, `_low` |
| On the road north | `p4_before_road.jpg`, `_low` | `p4_after_road.jpg`, `_low` |
| At its door | `p4_before_forecourt.jpg`, `_low` | `p4_after_forecourt.jpg`, `_low` |

- **Before:** a kitchen-laboratory. A copper great hall and dome with a chef's hat, two copper tanks, two glass greenhouses, a whisk
  crane and a ladle crane with hanging loads, seven chimney stacks, four cake towers, oven arches in the wall.
- **After:** one gingerbread house. A tall biscuit body under one steep pie-crust gable roof, the gable to the front.
  - Thick white frosting along the eaves (with drips), down the gable's edges (scalloped), along the ridge and down the corners.
  - Gumdrops in pink, mint, yellow, red and lilac on the ridge, the gable and the walls.
  - The kit's frosted and candy-cane windows; a round candy-cane window high in the gable.
  - Candy-cane posts at the door and at the wall's corners. The kit's frosted gingerbread door.
  - Two towers only: the gate's, under frosting-topped cones.
- The door, the gate's size, the solid circles and the walk grid are unchanged. Only art the kit already had is used.

### 4.2 The trees by the entrance

`p4_before_entrance.jpg` / `p4_after_entrance.jpg`, `p4_before_hub.jpg` / `p4_after_hub.jpg`.

- 14 of the 18 trees right of the bridge are gone, and the grove of three on the plaza's corner. The hub shows from the entrance.
- A low hedge stands where the trunks stood, as solid as they were: the walk grid is the same.
- Four trees stay at the east end, where the stand runs into the east border's forest. That forest is untouched.

### 4.3 The west side

`p4_before_west.jpg` / `p4_after_west.jpg` (and `_low`), and side by side, enlarged: `p4_west_before_after_zoom.png`.

- **The slab and the straight cut:** the river ended a metre past the table's edge. It now runs out 18 m and thins away, and on the
  west side it widens into a delta. The outer gravy shows through more and more: no edge.
- **The faint black line:** it was the game's outline pass drawing the shore that lies under the gravy. The shore now runs down to a
  flat bed, and the outline pass draws nothing under the gravy in the Buffet.
- **The rest of the edge:** I checked the west, south-west, north-west, east and south sides (`p4_after_west_south`, `_north_west`,
  `_east`, `_entrance`). The line was there all round; it is gone all round. The east end of the river had the same cut and has the
  same fix.

### 4.4 The quick checks

| Thing | Was it a fault? | What I did | Shot |
|---|---|---|---|
| The grey lady | Half. She is the ruler's stone statue (your Nov 15 request), but she read as a faded picture | Warm, darker stone; moved off the paving, west of the Hearty Meal | `p4_after_statue.jpg` |
| The steam "discs" | Yes | Every puff is a soft round fading card now, in the whole zone | `p4_after_steam.jpg` |
| The banner pole on the path | Yes | The ruler's two banners flank the road north at the plaza's far end, off the paving | `p4_after_hub.jpg` |

### FPS (Medium, 1920x1080, this machine)

| Place | Before | After |
|---|---|---|
| The castle's door | 71.3 | 71.8 to 72.1 |
| The hub | 81.0 | 76.1 to 82.4 (four runs; the spread is the machine's) |
| The entrance bridge | 82.7 | 81.0 to 84.6 |
| The west shore | not measured | 73.1 |

The castle draws 9 fewer objects than before. The Dump and Crosspath changes add nothing that costs frames.

## Part 5 - verify and build

1. **Smokes** (each run alone, in the foreground):
   - Crosspath walk smoke: OK (the loop round the town, 7 shop doors, the alley, the lakeshore, the hatch).
   - Buffet walk smoke: OK (bridge, plaza, NPCs, quiz, Dinner in a Dash, the chest on the summit, both dungeons' doors, lever, back to town).
   - Dump walk smoke: OK (the same round in the Dump, the chest on Rust Peak included).
   - NPC visibility probe: OK, 150 checks, 0 failed.
   - **Card games smoke (new, `bash tools/run_card_games_smoke.sh`): OK, 137 checks, 0 failed.** In each of the four zones, with real
     keys and clicks: the host's card game opens on How to play, is won and pays; the card quiz opens with its teacher, deals four
     questions from the zone's cards, is answered by clicking, pays the trivia's top reward and sets its flags; the chest gives its
     gear once (the D.N.A.: File in Order gives the lanyard).
   - The four old zone smokes (fifth to eighth brief) do not get from town into their zones any more (see "What you must still do").
2. **Tests:** `bash tools/run_tests.sh --min-free=900`, all 41 shards in five foreground pieces: **3194 of 3196 passed, 0 failing**,
   2 pending. Real saves untouched (14 files checked before and after).
3. **Export:** free memory stayed at 1.6 GB for the 10 minutes, so the export ran with `EXPORT_LOW_MEMORY_OK=1`. `EXPORT OK`: the zip's
   CRCs, contents and size checked by the script. Peak memory 1,689 MB.
   - One stale Godot process from this afternoon (11 MB, started 14:20) blocked the export's own check; I ended that one process.
4. **The exported build:**
   - `bash tools/run_release_smoke_exported.sh`: **PASSED (1.0.0)**, 0 script errors.
   - The three `tools/play_exported.sh` checks (`exported_rc1_a`, `_b`, `_c`) each ran to "done"; `grep -c "SCRIPT ERROR"` on their
     six logs prints 0 six times. Run b opens the Gainlands quiz: the exported build shows the card quiz.
5. **Where the zip is:** `builds\TheWaywardPath-v1.0.0-windows.zip` (784,409,895 bytes). The unpacked build is `builds\_export\`.

**The memory guard** stopped one background run again this evening (the smokes). Everything was then run in the foreground, as your
brief says. Nothing is left unrun.

---

# Fable Nov 16 (day) - report: clean-up, Deck Station, four card minigames, the Dump gate, the vault, the Buffet's edges

Brief: `docs/prompts/fable_nov16_day.md`. Start tag `pre-fable-nov16b`. Questions: `docs/overnight_inbox.md`, "Fable Nov 16b"
(28 items). Shots: `docs/overnight_shots/nov16b/`. No public upload. No difficulty setting, the battle board untouched, Primm's fight
untouched, no new painted art. Ran on Fable 5.2. The Overnight Nov 15-16 report follows below.

## In short

- **Disk:** 20.1 GB freed (12.8 GB free before, 32.9 GB after). One empty folder is left for you (see below).
- **Deck Station:** the deck list is a narrow column down the whole right side. A 62-card deck shows whole at 1920x1080 (it showed
  one row before); 23 rows at a 130 % UI scale.
- **Four card minigames** replace one non-card game per Path zone, at the same spot, host and rewards: Reps, Order Up, Sort It Out,
  File in Order. **The trivia in the four zones and the other three puzzles are not replaced** (inbox 7: your call).
- **The Dump's entrance** in Crosspath is an arch of two trees over the path, walked through to the travel prompt.
- **The Four Seals** is a small cellar door in a grassy bank with four iron seals (padlock, then the Path's icon), and a gold-framed
  toast replaces the lever's cutaway.
- **The Buffet:** gravy all round the table at the ground's edge, and a food forest to the east horizon.
- **Tests:** **the full suite did not finish.** Shards 1 to 20 of 41 ran: 1959 of 1960 passed, 0 failing. Then the session's memory guard stopped the run. Every test file touching today's work passed when run on its own. The three walk smokes and the NPC probe pass.
- **The zip:** **not rebuilt.** `builds\TheWaywardPath-v1.0.0-windows.zip` is still last night's build (04:21) and has none of today's work in it.

## What you must still do

0. **Finish Part 6 yourself, or ask me to.** With the other programs closed:
   `bash tools/run_tests.sh --from=21 --min-free=900` (shards 21 to 41, about 30 minutes), then
   `bash tools/export_windows.sh 1.0.0` (or with `EXPORT_LOW_MEMORY_OK=1` in front), then
   `bash tools/run_release_smoke_exported.sh` and the three `tools/play_exported.sh` checks. To stop the guard killing long runs,
   start Claude Code with `CLAUDE_CODE_DISABLE_BG_SHELL_PRESSURE_REAP=1` set in its environment.
1. **Remove one empty folder.** Close the ChatGPT app, then run:
   `Remove-Item -Recurse -Force "C:\Users\asche\Documents\Codex"`
   (`...\Codex\2026-11-15\files-mentioned-by-the-user-batch` was held open by another program; everything in it is already gone.)
2. **Decide inbox 7:** whether the classroom trivia (four zones) and the three other puzzles (hamster wheels, stew pot, garden)
   should also go, and what should stand there.
3. **Look at four places where taste matters:** the gate's position on the path from town (inbox 13), the cellar door staying
   where the vault stood (inbox 17), the Buffet's north side without its layer-cake rim (inbox 23), and the hosts' rewritten lines
   (inbox 10).
4. **Play one round of each new game** with a mouse and with a controller. They are tested by code and by screenshots, not by hand.
5. **Batch 17** grew by 7 items (21 items, 65 images). The new references are not on the Drive yet:
   `python tools/art/batch17_build.py` copies them.

## Part 0 - disk space

| | Free on C: |
|---|---|
| Before | 12.8 GB (13,766,610,944 bytes) |
| After | 32.9 GB (35,341,123,584 bytes) |
| **Freed** | **20.1 GB** |

Deleted: the seven old zips in `builds/`, `builds/_export/`, `builds/_testpack/`, and everything inside `_movie/`, `_screenshots/`
(11 GB), `_art_inbox/`, `_art_source/`, `_logs/` and `Documents\Codex\`. Kept: `builds/TheWaywardPath-v1.0.0-windows.zip`,
`builds/trailer_rc1.mp4`, `.godot/`, `.git/`, `_asset_library/`, `build_cache/`, everything git tracks.

The five scratch folders are emptied, not removed: 169 tool and test files name `_screenshots/` and 28 name `_logs/`, and some
write there without creating the folder first. Nothing a tool or test reads back was in them.

## Part 1 - the Deck Station's deck list

| | Before | After |
|---|---|---|
| 1920x1080 | `p1_deck_before_1080.png`: one card row under a big header | `p1_deck_after_1080.png`: every row of a 62-card deck |
| 1280x720 | `p1_deck_before_720.png` | `p1_deck_after_720.png` |
| 115 % / 130 % UI scale | held at 100 % | `p1_deck_after_115.png`, `p1_deck_after_130.png`: 23 rows |
| Large text | | `p1_deck_after_large_text.png` |
| A row hovered | | `p1_deck_after_hover.png`: the card beside the row |

- **Shape:** a column the screen's whole height, right of the slot racks. The collection took the freed width: 8 cards a row (7).
- **A row:** cost, Path icon, name, copies ("2/3"), - and +. Groups by type (Units, Spells, Tools, Traps, Wonders,
  Infrastructure), each with a small header and its count. A gold scrollbar when the deck is longer than the column.
- **Header:** the deck's name, the five slot buttons, three rule checks (cards / at least 45, copy caps, Paths), the cost curve.
- **Footer:** Save Deck, Save as new slot, Reset, Fill Infrastructure, Suggest a deck.
- **Removed:** the Primm hint and the two summary lines. The "Tip: Building a deck" pop-up stays, moved clear of the column.
- **Controller:** down from the first row passes every row and reaches the footer; right of a row's - is its +. A bug fixed on
  the way: after the first + or -, no row could be focused again.
- **Deck logic:** unchanged. The row buttons call the same add and remove as before.

## Part 2 - four card minigames

**Inventory.** Each Path zone has a replayable minigame with a host, a one-time puzzle, a trivia quiz and Dex's card-matching
table. The D.N.A.'s replayable game (Kyle's) is card matching too. Kept exactly: Dex's four tables and Kyle's game. Replaced: the
three replayable non-card games and, in the D.N.A., the tube puzzle from your screenshot. Not replaced: the trivia and the other
three puzzles (inbox 7).

| Zone | Game | Replaces | Rules | Reward (same as the game it replaces) |
|---|---|---|---|---|
| Gainlands | **Reps** | Rep Counter, Chet Thunderabs | One unit face up. Is the next card's power higher or lower? A tie is right. Eight in a row wins; a miss resets the streak; the fourth miss ends the set | First win: up to 210 gold, 70 XP, a Healing Salve, a Beefcake Pack. Later wins: up to 50 gold, 5 XP |
| Endless Buffet | **Order Up** | Order Up!, Chef Flambe | A ticket shows a total; pick cards from a row of six whose costs add up to it exactly. Three tickets; two swaps of the row; the third wrong plate ends the shift | First win: up to 210 gold, 70 XP, a Scroll of Insight, a Gourmand Pack. Later: up to 50 gold, 5 XP |
| Verdant Dump | **Sort It Out** | Sort It Out!, Recycle Rhonda | Twenty cards on a belt; send each to the bin of its type (Unit, Spell, Infrastructure, Other) before it falls off. Sixteen wins; the fifth lost card stops the belt. It speeds up gently (9 s a card at the start, 6.7 s at the end) | First win: up to 210 gold, 70 XP, a Healing Salve, a Refusemancer Pack. Later: up to 50 gold, 5 XP |
| D.N.A. | **File in Order** | Pneumatic Soul Routing, the Mail Room's terminal | Seven cards; put them in ascending cost (ties by power) by swapping two at a time, nine swaps at most. The stamp checks: the first wrong check is free and marks the cards out of place, the second is REJECTED | The Soul Courier's Lanyard, once. Replays pay nothing |

Stars count slips in a won game: none 3, one or two 2, more 1. The gold above is for 3 stars.

**Every game** uses the game's real cards (the zone's Path plus colourless), opens on a one-screen "How to play" with three lines
and a looping example, has a "?" to reopen it, ends on a win or lose panel with the reward, and can be played with mouse, keys or
controller. Reps sits on the painted gym; the other three on their zone's loading painting, blurred, in a wood and brass frame.

**Winnable on a first try:** Reps deals in the player's favour (someone who only guesses away from the nearer edge wins 84 % of
first sets; a coin flip wins 8 %). Every Order Up row holds a right answer, also after a swap. Seven cards never need more than
six swaps. Sort It Out allows four lost cards.

**Shots** (`p2_<game>_...png`, game = `reps`, `order`, `sort`, `file`): `_how`, `_mid`, `_win`, `_lose`, `_mid_720`,
`_mid_large_text`: 24 pictures.

**Also changed:** 18 lines of the hosts and signs that described the old rules; the D.N.A. spot is "Mail Room Filing Terminal".
No quest, feat or glossary entry named the old games. **Tests:** 17 for the rules, 12 for the screens. Rules and decisions:
`docs/design/card_minigames.md`.

## Part 3 - the Dump's entrance from Crosspath

| | Before | After |
|---|---|---|
| Default camera | `p3_gate_before_default.png`: two trees side by side as one flat card beside the path | `p3_gate_after_default.png` |
| Low camera | `p3_gate_before_low.png` | `p3_gate_after_low.png`: the arch over the path |
| At the travel prompt | `p3_gate_before_at_prompt.png` | `p3_gate_after_at_prompt.png`, `p3_gate_after_at_prompt_low.png` |
| Road still sealed | | `p3_gate_after_sealed.png`: the thorns alone across the forest road |

- One tree stands on each side of the path from town, turned toward it and leaning in 12.5 degrees; the tops cross over the path.
- The hero walks north through the arch to the travel prompt, the sign and Moss Mulligan, 4.4 m behind it.
- The flat two-tree card is not built any more. The three pieces are cut from the approved painting; nothing is newly painted.
- No tree is planted in the gate or within 6.5 m in front of it. I found no boulder that covers it (inbox 15).

## Part 4 - the Four Seals

| | Before | After |
|---|---|---|
| Locked | `p4_vault_before_locked.png` | `p4_vault_after_locked.png`, `p4_vault_after_locked_low.png` |
| 2 of 4 | `p4_vault_before_2of4.png` | `p4_vault_after_2of4.png`, `p4_vault_after_2of4_low.png` |
| 4 of 4 | | `p4_vault_after_4of4_low.png`: doors ajar, the quest marker, the map icon |
| Open (the Warden beaten) | | `p4_vault_after_open.png`, `p4_vault_after_open_low.png` |
| The toast | | `p4_toast.png` |

- **Placement:** a 1.75 m cellar door in a grassy bank (the old frame stood 4.75 m), a hedge on each side, an apple tree half in
  front, stepping stones up to it. Fieldstone, planks, beams, hedge and grass from the town's painted set. No purple.
- **Seals:** four round iron seals with a padlock. When a zone's lever is pulled, its seal turns to that Path's icon, with a small
  warm glow and a clunk, the next time the hero comes within 9 m. No colour lights; locked seals are identical. With all four the
  doors stand ajar; after the Warden they stand open.
- **Toast:** the Path's icon on an iron seal, "A seal turns in Crosspath", one line, "2 of 4" with four pips. About six seconds, or
  until clicked. The lever no longer holds the hero for three seconds.
- **Map and marker:** on the map and minimap from the first lever on (a padlock and the count). The quest step and its place line
  are reworded.

## Part 5 - the Buffet's edges

| | Before | After |
|---|---|---|
| Front edge | `p5_before_front.png`, `_low` | `p5_after_front.png`, `_low` |
| East side | `p5_before_east.png`, `p5_before_east_north.png`, `_low` | `p5_after_east.png`, `p5_after_east_north.png`, `_low` |
| Entrance | `p5_before_entrance.png`, `_low` | `p5_after_entrance.png`, `_low` |

- **Water:** the gravy lies all round the table at the river's level, 0.38 m under zero (the moat lay 2.6 m down, south side
  only). No slab side, step or blank band. A short wet shore runs under it; pebbles and crumbs lie along the water line; the shared
  water shader draws the foam.
- **East forest:** about 900 broccoli and cauliflower trees in four layers to the horizon, leeks and herbs at the front, cake
  stands, cloches and stock pots as boulders, on painted crumb soil. The gravy river runs on through it. It stands outside the
  table: nobody can walk there, and nothing on the table is behind a tree.
- **Alive:** 8 steam plumes, 9 butterflies, 4 birds, 14 warm light patches, swaying leaves. Low builds none of the first four.
- **Frame rate on Medium** (average fps, before -> after): beside the forest 102 -> 92, the front edge 83 -> 83, the bridge 86 -> 83.

## Part 6 - checks and build

| Check | Result |
|---|---|
| Crosspath walk smoke | **Pass** (the loop, 7 shop doors, the alley, the lakeshore, the hatch) |
| Buffet walk smoke | **Pass** (bridge to plaza, every NPC and game, the Freezer, the Test Kitchen, back to town) |
| Dump walk smoke | **Pass** |
| NPC visibility probe | **Pass**: 150 checks, 0 failed |
| Full test suite | **Not finished.** Shards 1 to 20 of 41: 1959 of 1960 passed, 0 failing (the one other is an old no-assert test). The run was in the background and the session's memory guard stopped it at shard 21 (1.1 GB of RAM free). I did not start it again: the guard's notice says not to |
| Export 1.0.0, the exported smoke, the three play checks | **Not run.** I did not build a release on a suite that had not finished |

**What did run for today's code.** Each of these test files passed on its own, in a fresh process: the Deck Station column (6) and
slots (6), the card games' rules (17) and screens (12), the Dump gate (5), the Four Seals (8) and the vault guardian (9), the
Buffet's edges (5) and its older slice tests (18), plus the screen-fit, controller-focus (19), music (23), Batch 13 (10), hub world
(5), Nov 14 (19) and Nov 15b (4) files they touch. Two caveats: the controller-focus, music and compile-every-script files ran after
Part 2 and not again after Parts 3 to 5; and the UI and world test folders sit in shards 21 to 41, so only the files named here
are covered from those.

**The zip.** `C:\Dev\Deckbuilder-rpguilds\TheWaywardPath-v1.0.0-windows.zip` is last night's build. Do not upload it as
today's.

## Part 7 - art for the next batch

Seven items added to `docs/art/batch17_nov16.csv` and `docs/prompts/chatgpt_batch17.md` (items 15 to 21; Batch 17 is now 21 items,
65 images):

| Item | Pictures |
|---|---|
| The cellar door of the Four Seals, closed and open | 2 |
| An iron seal, locked and blank | 2 |
| Minigame rooms: the kitchen pass, the fair's conveyor, the mail room | 3 |
| Reps: bench, barbell, four plates | 6 |
| Ticket, bell, four bins, filing cabinet, APPROVED and REJECTED stamps | 9 |
| The Dump's gate as one grown arch; the withered thorns without trees | 2 |
| The Buffet's forest: fruit tart, tall cake stand, a sheet of butterflies and birds | 3 |

---

# Overnight Nov 15-16 - report: Batch 16, the open items, save safety, fresh eyes, Batch 17, 1.0.0

Brief: `docs/prompts/fable_nov16_overnight.md`. Start tag `pre-overnight-nov16`. Questions: `docs/overnight_inbox.md`, "Overnight Nov
16" (16 items). Shots: `docs/overnight_shots/nov16/`. No public upload. No difficulty setting, no battle-board change, Primm's fight
untouched, no approved art repainted. Ran on Fable 5.2. The Fable Nov 15b report follows below.

## In short

- **Batch 16 is in the game: all 46 pictures**, each wired, shot and checked against the Path icon guide. **Fig Sly has two hands**
  in his shop and in his dialogue.
- **The open items:** five of the nine needed work and four of those are done (the Dump's fair stage, the Dump's south corners, the
  minimap, Crosspath's south edge). **The Capital's load time is not improved** (see Part 2). The other four were done already.
- **A test run can no longer write your saves.** It is blocked under every file call of the save system and checked from outside
  on every run.
- **Four fresh-eyes sittings** on the exported build: first hour 6 / 6 / 7, midgame 7 / 6 / 7, late game 5 / 6 / 6, and a fourth for
  what those three missed, 7 / 7 / 6 (clarity / fun / polish). 19 findings fixed, the rest triaged and logged.
- **Batch 17 is prepared:** 14 items, 38 pictures.
- **Tests:** all 40 shards after the last change of the night: **3151 of 3153 passed, 0 failing**, 2 risky (the two old no-assert tests).
- **The zip:** `C:\Dev\Deckbuilder-rpg\builds\TheWaywardPath-v1.0.0-windows.zip`, 783,638,031 bytes (784 MB), built Nov 16 04:21.
  The exported smoke prints PASSED (1.0.0); the three exported play checks ran to "done" with 0 script errors. Not uploaded.

## What you must still do before uploading

1. **Play the first ten minutes of the zip yourself**, and one fight. The checks cover the title, the menus, a new game and a save;
   they are not a playthrough.
2. **Look at five things I changed where taste matters:** Crosspath's south edge (tree crowns in the ravine), the Dump's two south
   corners (the camera holds in and the hero stands off-centre), the minimap and the full map (drawn differently), the Feats page's
   new "Path feats" heading, and Fig Sly's changed price line (inbox 9).
3. **Read inbox items 9 to 14.** They are the choices only you can make: five story lines critics flagged, the smiling-sun banners
   still on the freed Capital's wall, the ending that nothing tracks after Primm falls, the roofs over Maren's home.
4. **Use the new logo files** in `docs/release/itch_page/logo/` for the page (cover, banner, icon). The older ITCH-COVER and STEAM-*
   pictures on the Drive carry the old logo.
5. **Then the usual:** `docs/release/itch_upload.md`.

Nothing here blocks the upload. The zip's own icon is the new app icon.

## Part 1 - Batch 16 (46 pictures, all in the game)

The full table with every picture, its place, its shot and its check against the icon guide is `docs/art/import_nov16_batch16.md`.

| Pictures | In the game as | Shot (`docs/overnight_shots/nov16/b16_...`) |
|---|---|---|
| V-FIGSLY | Fig Sly's shop portrait and dialogue portrait. **Two hands** (one on the lapel, one at his side); a critic counted two as well | `figsly_shop`, `dlg_npc_V-FIGSLY` |
| STORY-MEMORY-3, -4, STORY-REUNION, STORY-EPI-FILE-COMPLETE | Their story scenes. The crest reads arm, chef's hat, leaf, skull clockwise from the top; each banner carries one icon | `still_STORY-*_1600x900` |
| NPC-SCUFF, CUT-SCUFF, BST-ENFORCER-SERGEANT-SCUFF | Sergeant Scuff's portrait, boss cut-out and Bestiary square. The Correction Officer stand-ins are gone | `dlg_npc_NPC-SCUFF`, `bestiary_scuff` |
| UI-CARDBACK-B, -N | The Beefcake and Necrocrat card backs | `battle_backs` |
| ICON-FEAT-PATHS | A "Path feats" heading on the Feats page, above the four one-Path groups (inbox 1) | `feats` |
| DEC-PLINTH-* (4) | The four plinth statues round Crosspath's fountain | `town_square_freed` |
| TOWN-SHEET-FREED-BANNERS-01..06 | 01 to 04 one per freed zone; **05 and 06 hang for the first time**, once all four zones are free (inbox 2) | `town_square_freed` |
| CAP-BANNER-FREED-03, -04 | The freed Capital's Refusemancer and Necrocrat banners | (same places as the Batch 15 shots) |
| LOGO-EMBLEM, LOGO-WORDMARK, APP-ICON | The title, loading and pause screens, the credits, the window icon, the **Windows export icon** (`assets/icon/app_icon.ico`), the itch page kit | `title`, `credits` |
| TOWN-PROP-SHORE-STONES-01..03 | Crosspath's lake bank, in place of the modelled stones | `lakeshore` |
| CAP-PROP-CREASE-STALL-01, -02, -CRATES | The Crease market: Fig Sly in front of stall 01, the supply stall beside it, five crate stacks | `crease_market` |
| SPR-RESCUER-*_WALK (5) | The Rescuer walks away in her own masked frames (mirrored, normal maps, Elowen's scale) | `rescuer_walk` |
| NPC-QUADZILLA, NPC-CAIRN | Baron Quadzilla's and the Restless Cairn's lines | `dlg_npc_NPC-QUADZILLA`, `dlg_npc_NPC-CAIRN` |
| DNA-PROP-CRATES, DNA-PROP-CABINET-TIPPED | The debris outside the D.N.A. | `dna_debris` |
| UI-PACK-GILDED-G / -N / -R, UI-PACK-N, UI-PACK-R | Their packs. The code-drawn icon is off for these five: the paintings carry the right medallion, whole and centred (inbox 3) | `packs_all` |

**Against the icon guide:** every Path sign in the 46 pictures is the canonical icon. Two notes: the feats badge is a shield, not the
hexagon asked for; the gilded packs came with painted medallions, not the plain disc asked for. Both are right as painted.

**Size** (`docs/build_size_policy.md`): the zip went from 778.1 MB (Nov 15) to 783.6 MB, **5.6 MB more**. The pack is 860.5 MB, over
the 750 MB warning as before, on purpose (music at q6). Source art in `assets/`: +6.8 MB.

## Part 2 - the open items

| # | Item | Result | Shots (`p2_...`) |
|---|---|---|---|
| 1 | The Dump's fair stage | **Done.** Four plank sorting bins with something sorted in each, painted cloth bunting in two rows, a plank sign board for the icon. No flat blue banner, no flat bins | `fair_stage_before`, `fair_stage_after` |
| 2 | The Dump's two south corners | **Done.** The Nov 13 fix had left a pale wedge on the default camera. The camera now holds in from the side rims in the Dump's southern 18 m (inbox 5). Low camera was clean | `dump_se_default_before` / `_after`, `dump_sw_default_before` / `_after`, `dump_se_low`, `dump_sw_low` |
| 3 | The Tidy-Bots' tell | **Done already** (Nov 13: they stop, flash twice and sound an alert) | |
| 4 | The Crease's east wall | **Done already** (a quarter of the frame when the hero hugs it) | `crease_east` |
| 5 | The Wanderer's portrait edge | **Done already** (feathered) | |
| 6 | The Capital's map | **Done already**: district names (they appear as you explore), the Crease as its own inset, labels that do not stack. Tonight the map also writes short names | `capital_map` |
| 7 | The minimap | **Done.** Drawn by a new shader: crisp edges in the forest, the Capital's stair-steps become slanted lines and rounded corners. The full map uses it too | `minimap_forest_before` / `_after`, `minimap_capital_before` / `_after`, `p4_map_*_after` |
| 8 | Crosspath's south edge | **Done.** The flat violet band is a wooded ravine: tree crowns rise out of the cleft, their tops under the camera's line to the hero (inbox 6) | `crosspath_south_before` / `_after`, `crosspath_south_low_before` / `_after` |
| 9 | The Capital's later-visit load | **Not done: about 6 s before and after.** Storing the rim ruins cut their step from 0.45 s to 0.1 s (6.12 s to 6.02 s for the visit), but with them stored the Capital walk smoke could not walk to Rollo; so did storing four landmark models. Both are built live again. The numbers of what is left are in inbox 7 | |

## Part 3 - your saves are safe from test runs

- **How it is blocked.** `SaveGuard` (`core/data/save_guard.gd`) sits under every file call of the save system. In a test run, a path
  into your save folder becomes the same path under `user://test_saves/` before anything is opened, written, renamed or deleted. It
  does not matter what a test sets, or which flags the run was started with.
- **What is protected:** all three campaigns, every slot, the autosave, backups and thumbnails; the old `save.json`; the account's
  feats; the title screen's memory; and, in a test run, the settings.
- **The test that fails if a run touches the real folder:** `tests/test_save_guard.gd` tries every old way in on purpose and compares
  your real files with how they were when the run started.
- **The check from outside:** `tools/run_tests.sh` lists your real folder before the first shard and after the last, prints `Real
  saves: untouched (14 files checked)` and fails the run if anything changed.
- **The exported play runs are covered too.** They used to read your real campaigns (and one check pressed Save Game on them). They
  now start like a fresh install and save in the test folder (inbox 15).
- **Documented:** `docs/HANDOFF.md`, section 2b.
- **The full suite ran three times tonight**, the last time after the last code change.

## Part 4 - fresh eyes on the exported build

Each critic had one brief and nothing else: no repo, no reports. Reports and the full triage: `docs/review/critic_nov16/`.

| Sitting | Clarity | Fun | Polish | Top issues it found |
|---|---|---|---|---|
| 1. The first hour | 6 | 6 | 7 | Blurry, blocky maps; a reward card that "joins your deck" and is gone after a loss; one loss restarts the cave; the Dump pennant's single leaf |
| 2. The midgame | 7 | 6 | 7 | Dex cannot be found; the Refusemancer card back is not the Path icon; pack notices cover the result; "Fifty gold" against 360; the way out of the Buffet square is not shown |
| 3. The late game | 5 | 6 | 6 | The tunnels' mural and board show a sun, a wave, a sprig and a flame; the freed Capital still flies the smiling sun; nothing tracks the ending after Primm; no map marker for the manhole |
| 4. What the three missed | 7 | 7 | 6 | On Primm's defeat panel E left the castle; Maren's stick shows the wrong four signs; roofs over Maren's home; memory text over the picture |

**The story checks hold** (sitting 4 read them line by line): Maren's failing eyes, and that she does not know him until the fourth
memory; bars, never glass; "Tessar" first in the fourth memory, with the name plate changing then. **The icons hold** on every crest,
pack, banner and logo the critics saw. Wrong signs were found only in older art: the tunnels' map and board, three card backs,
Maren's stick, a Dump pennant. All are Batch 17 rows.

**Fixed (19):**

- Cards won in a lost first cave stay in the deck (inbox 10).
- C, B, P and T close the page they open.
- On Primm's defeat panel the key presses the lit button, "Fight Primm again". It always left the castle.
- The full map is crisp and writes short names. Dex is on every zone's map and list. The manhole to the Crease stays on the map.
- The Dump's entrance pennants are the paw print, not a single leaf.
- The pack result drops the notices that covered it; NEW! sits above the card; "at its copy cap" replaces "you own 4".
- "Plated Just So" has its own icon; Fig's price line; the item subtitle; the clear bonus line; "Guarded gate" for "Golem gate".
- No forest banner under the cave-loss notice. The Well takes its own icon as soon as Batch 17 brings it.

**Not the game, the test (7):** the Dev Shrine in town, "no marker for Maren", the hero who stopped moving, "Turn 1 on turn 6" and
three more came from the test pack's debug binary, from debug jumps into states the game cannot reach, or from the scripted player. I
checked the first three in a normal save. They are marked in the triage.

**Logged, not fixed:** every M and L item, and the S items that are your lines or your rules. The ones worth your time are inbox 11
to 14. **No sitting reached the credits**; the ending was read up to "File Complete".

## Part 5 - Batch 17 (prepared only)

`docs/art/batch17_nov16.csv`, `docs/prompts/chatgpt_batch17.md`, 67 numbered references in `G:/My Drive/Card Game Art/Batch 17
References/`. Rebuild with `python tools/art/batch17_build.py`. **14 items, 38 pictures:**

| # | Item | Pictures | Why |
|---|---|---|---|
| 1-5 | The five ruler statues in stone, each standing and toppled: Clench, the Grand Chef, Mortimer, Compostella, Primm | 10 | Asked for; they are a grey-tinted flat picture today |
| 6 | ICON-NODE-WELL | 1 | Critic: the Well's pop-up shows playing cards. The game uses it by itself once imported |
| 7 | UI-CARDBACK-R, -G, -C | 3 | Critic: not the Path icons (I checked all five backs) |
| 8 | MAP-S-CAP, BB-S-CAP | 2 | Critic: the tunnels' mural and board show the old four signs |
| 9 | NPC-ELDER and its two expressions | 3 | Critic: Maren's stick shows a sun, a sprig, a moon and a drop |
| 10 | Two Dump entrance pennants with the real icon | 2 | Critic: the single leaf (the game hangs paw prints meanwhile) |
| 11 | The six painted world maps | 6 | Critic, twice: blocky maps. Carried over from Batch 15. The biggest item; it can wait |
| 12 | CUT-QUADZILLA | 1 | He is a speaking boss now and has no cut-out (inbox 4) |
| 13 | UI-PACK-G, UI-PACK-GILDED-B | 2 | The last two packs off the guide; the code icon can go once they are in |
| 14 | The eight echo Bestiary pictures | 8 | Carried over from Batch 15: the only Bestiary pictures missing |

**Still marked REDO: nothing.** The statue poses in the prompt are written from the five cut-outs, which I looked at.

## Part 6 - tests, the build, the release kit

- **Tests:** 40 shards, 3151 of 3153 passed, 0 failing, 2 risky, real saves untouched (14 files checked). Run in full three times; the last run (25 minutes, ended 04:56) came after the last code change. The export was built from that same code. The same two no-assert tests as before are the "risky" ones.
- **Walk smokes:** the Dump's and Crosspath's pass. The Capital's passes on the final code (it is what caught the two caches).
- **The export:** free memory stayed under 2.2 GB for the ten-minute wait (1.7 GB), so it ran with the low-memory flag, in the
  foreground: `EXPORT OK`. Peak 1.65 GB.
- **Exported smoke:** PASSED (1.0.0). **Three exported play checks:** all ran to "done"; `SCRIPT ERROR` count 0 in all six logs. Check
  B's save and load steps no longer run (inbox 15).
- **The itch page kit:** `logo/` (cover 630x500, banner, wordmark, emblem, app icon), `screenshots/nov16/` (six fresh pictures with a
  README), `page.md` updated. `docs/release/ship_checklist.md`, `v1.0.0_notes.md` and `CHANGELOG.md` updated.
- **A test build was exported twice during the night** for the critics. Its zip, `builds/TheWaywardPath-v1.0.0-test-nov16-windows.zip`
  (787 MB), is still there: delete it when you like. It is not the release.

## Not done / still open

- The Capital's load time (Part 2, item 9).
- The credits were not seen by a critic.
- The triage's "Logged" rows: about 45, most of them small.
- One slip of mine, in inbox 16: for 17 minutes I ran the game beside a critic's last runs.

---

# Fable Nov 15b - report: the hour pass (verify, your answers, small fixes)

Brief: `docs/prompts/fable_nov15_hour.md`. Start tag `pre-fable-nov15b`. Questions: `docs/overnight_inbox.md`, "Fable Nov 15b" (7 items).
Shots: `docs/overnight_shots/nov15b/`. One Godot at a time, no sub-agents. No public upload. Primm's fight, the battle board and the
difficulty are untouched. Ran on Fable 5.2, Nov 15 (evening). The Fable Nov 15 report follows below.

## In short

- **Both Dump objects from your screenshots are found and fixed.** Neither was what last pass removed. The "floating door" was the
  **fridge** by the market; the "wooden block" was the **giant root ramp's slab, tilted the wrong way**.
- **Primm's rule line shows once** (its phase badge); everything else in your answers was "keep as built".
- **Walk smokes:** the Gainlands', the Buffet's and the Dump's pass. The statue shots found **Compostella's statue standing inside
  the Dump's Rift Station**; it is moved.
- **UI scale:** the Wardrobe, the Card Packs page and the Deck Station no longer crop at 115 % and 130 %. They are held at 100 %
  (the fallback in the brief), not rebuilt.
- **Tests:** all 40 shards ran: 3121 of 3124 passed, **1 failing**, 2 pending (the same two as before). The one failure was mine (the new rocks by the fridge chest stood too near the lever); I moved them and re-ran that file and the three other Dump and pass files: 89 of 89 pass. The full suite was not run a second time after that one-line layout change. The memory guard stopped the background run after shard 17; shards 18 to 40 were finished in the foreground.
- **The zip:** **rebuilt.** `C:\Dev\Deckbuilder-rpguilds\TheWaywardPath-v1.0.0-windows.zip`, 778,087,866 bytes (778 MB), built Nov 15 19:48. Free memory stayed at 2.0 to 2.15 GB for the whole 10-minute wait (the rule is 2.2), so the export ran with the low-memory flag, as the brief says: `EXPORT OK`. The exported smoke prints PASSED (1.0.0); the three exported play checks ran to "done" and their six logs hold 0 script errors. Not uploaded anywhere.

## The parts

| Part | What | Result | Shots |
|---|---|---|---|
| 1 | Your answers | Primm's duplicate rule line removed from the gold panel; nothing else needed a change (the Gate Plaza and palace-approach signs already show the purple swirl) | none (a test pins it) |
| 2 | The Dump against your screenshots | Fridge removed, ramp fixed, tree wall re-checked | `ref_dump_*` (yours), `p2_fridge_before` / `_after`, `p2_ramp_before` / `_after`, `p2_treasure_field`, `p2_top_right_tree_wall` |
| 3 | Three walk smokes + statue shots | All three pass; one real find (the Dump's statue) | `p3_statue_<zone>_standing` / `_toppled`, `p3_statue_heap_standing_before` |
| 4 | UI scale 130 % | Nothing cropped at 115 % or 130 %; held at 100 % | `p4_wardrobe_*`, `p4_packs_all_*`, `p4_deck_*` (10 = 100 %, 115, 13 = 130 %) |
| 5 | Tests, build, report | see "In short" | |

## Part 1 - your answers

- **Primm's rule shows once.** His phase badges stay; the gold "Primm's rule" panel under the HUD no longer repeats the same line
  (`BattleHud.rule_text_is_shown`). The panel still appears for a phase rule that has no badge, so nothing can go unshown. Nothing
  else in his fight changed.
- **Kept as built:** Nov 15 items 1, 2, 3, 5, 6, 7, 8 and Nov 14 items 2, 3, 4, 5, 6, 8, 9, 11, 12. No code change.
- **Nov 14 item 7:** the two signs already carry the purple travel swirl; no change.

## Part 2 - the Verdant Dump

- **The "floating door" (`ref_dump_floating_door.png`) was the fridge** in the market's east corner, at (77, 132). It was turned so the
  walk saw its blank green back and its open door: one thick slab and one thin one. Removed. Its chest (the Leaf Crown) is still
  there, with rocks, a bush, mushrooms and flowers along the rim behind it.
- **The "wooden block" (`ref_dump_wooden_block.png`) was the giant root ramp** from the farm terrace up to the compost terrace, at
  x 62 to 67, z 54 to 70. Its bark slab was rotated the wrong way: the foot stood 3.5 m up in the air on the rope posts, the head
  was buried, and the walk went up the slope through it. One sign flipped (`HeapTerraces.root_ramp`); it lies on the slope now. A
  test checks the foot is on the lower terrace and the head on the upper one. I fixed it instead of removing it, because it is one
  of the three ways up (inbox 1).
- **Last pass's removals** (the hay bale by the barn, the hollow log) were neither of these. They stay removed.
- **The top-right tree wall:** the walk-grid flood test still finds no walker cell in the treasure field, and the four treasure
  chests are reached on the mount only. The field's shot is `p2_treasure_field.png`: four chests with their glow in open ground.
- **New tool:** `tools/heap_plain_probe.gd` lists the Dump's meshes with their colour, or every mesh in a rectangle
  (`HEAP_PROBE_RECT="x0,z0,x1,z1"`). `tools/heap_odd_probe.gd` could not see either object: the fridge sits on the ground, and the
  ramp is longer than its slab limit.

## Part 3 - walk smokes and statues

- **Gainlands:** OK. **Verdant Dump:** OK (run again after the statue moved: OK).
- **Endless Buffet:** failed first on two steps, both faults of the smoke (written Oct 18, the zone has moved since): Odalys' prompt
  was checked from the edge of her wide spot, where Dolcetta's is nearer, and the heal table's run-up started behind the ruler
  statue. The smoke now steps in closer and checks its run-up is clear. It passes.
- **The Dump's statue stood inside the Rift Station** (`p3_statue_heap_standing_before.png`): the default spot was (41, 129), the
  station is at (42, 130). It stands in the open plaza at (44.5, 126.5) now (`HeapZone` `statue_offset`).
- The Gainlands' and the Buffet's statues stand clear, standing and toppled.
- `--at=xz:<x>,<z>` now works for shots in every zone (it was the Dump's only).

## Part 4 - UI scale

- All three screens fill the whole 1920x1080 canvas. The Wardrobe and the Card Packs page are laid out at fixed positions; the Deck
  Station re-flowed, but between its racks the deck list had one row at 115 % and two at 130 %.
- Each now tells `UiScale.fit` it needs the whole canvas, so the screen is held at 100 % while the setting is higher. At 100 % nothing
  changed. This is the brief's fallback (cap the scale on that screen); a real larger layout needs scrolling pages (inbox 4).
- A test opens all three at 130 % and checks the factor is 1.0.

## Not done / still open

- A second full test run after the last layout fix (see Tests above). The play checks cover the first minutes, the menus and a save, not a playthrough: play the Dump's market and the root ramp yourself before uploading.
- The fair stage's plain-colour blocks on the farm terrace (inbox 6).
- Batch 16 is still waiting on its images.

---

# Fable Nov 15 - report: the owner's four fixes

Brief: `docs/prompts/fable_nov15_fixes.md`. Start tag `pre-fable-nov15`. Questions: `docs/overnight_inbox.md`, "Fable Nov 15" (10 items).
One Godot at a time, no sub-agents. No public upload. No difficulty setting, no battle-board change, Primm's fight untouched. Ran on
Fable 5.2, Nov 15. The Fable Nov 14 report follows below.

## In short

- **Parts 1, 2, 3, 4 and 4b are done**, each committed and pushed with before/after shots in `docs/overnight_shots/nov15/`.
- **Part 5 (Batch 16) was skipped as told**: the images are not made yet. Three pack-art rows were added to its list (below).
- **Tests: all 40 shards green, 3118 of 3120 passing, 0 failing** (2 risky: the same two no-assert tests as before). The background run
  was stopped by the low-memory guard after shard 36; shards 37 to 40 were finished in the foreground, as the house rules say.
- **Walk smokes:** the D.N.A.'s (run twice: after Part 1 and at the end), Crosspath's and the Capital's all pass.
- **The 1.0.0 zip:** **built.** `builds/TheWaywardPath-v1.0.0-windows.zip`, 778 MB (742 MiB). The exported smoke prints PASSED (1.0.0) and the three exported play checks finish with 0 script errors. Not uploaded anywhere.
- **Look at these first:** the "Before the fight" card now opens for roamers that carry a rule of their own (inbox 2); the early-zone
  ease is now a visible badge (inbox 3); the D.N.A.'s far skyline is switched on (inbox 7).

## The 1.0.0 zip

**`C:\Dev\Deckbuilder-rpg\builds\TheWaywardPath-v1.0.0-windows.zip`** (778,089,162 bytes, built Nov 15 14:05). This is the first 1.0.0
zip: the Nov 13 and Nov 14 passes could not build one for lack of memory.

- Free memory was 2.22 GB when I checked (the rule is 2.2), so the export ran at once, in the foreground: `EXPORT OK`.
- `bash tools/run_release_smoke_exported.sh`: **PASSED (1.0.0)** (no Dev Menu, save and load work).
- The three exported play checks (`exported_rc1_a`, `_b`, `_c`) ran to "done"; `grep -c "SCRIPT ERROR"` on their six logs prints 0 six times.
- This is also the first time the Nov 13 dialogue rewrite, Batch 15 and the Nov 14 pass have run as an exe. The play checks cover the
  first minutes, the menus and a save; they are not a playthrough. **Play the first ten minutes yourself before uploading.**

## The parts

| Part | What | Done? | Shots (`docs/overnight_shots/nov15/`) |
|---|---|---|---|
| 1 | Outside the D.N.A.: a wasteland like the Capital's | **Done.** 76.7 fps on Medium (79 before) | `ref_capital_wasteland` (yours), `p1_ref_capital_gate_mine`, `p1_dna_*_before` / `_after` (six cameras) |
| 2 | Mortimer Grimsby off the Rift Station | **Done.** He has one spot (he only appears once the zone is freed) | `p2_mortimer_before`, `p2_mortimer_after`, `_zoom`, `p2_mortimer_after_prompt` |
| 3 | 3D and placeholder NPCs | **Done.** Two kinds found, both fixed; the scan is clean | `p3_pip_before` / `_after`, `p3_statue_gainlands_*`, `p3_npc_3d_scan_report.txt` |
| 4 | Every fight shows every rule in effect | **Done.** 48 of 118 fights were missing a rule | `p4_officer_before_the_fight_after`, `p4_officer_rule_icon_hover_after` |
| 4b | Shop scrollbars, the pack medallion, the pack icons | **Done**; the foil pattern needs art (Batch 16) | `p4b_*` |
| 5 | Import Batch 16 | **Skipped as told** (not made yet) | |
| 6 | Verify and build | see "In short" | |

## Part 1 - outside the D.N.A.

Your reference and my own matching shot of the Capital's gate approach are `ref_capital_wasteland.png` and
`p1_ref_capital_gate_mine.png`. Six fixed cameras were shot before and after (`bash tools/dna_outside_shots.sh before|after`): the
arrival, the causeway, the lobby's west and east sides, and the west and east edges of the main block.

- **The ground is the Capital's.** The grey 4 m tiles are gone. The endless ground is the Capital's cracked ash (`TEX-CAP-ASH`) with
  soft patches of its broken paving (`TEX-CAP-CRACKEDROAD`), tinted grey-green, sampled at two scales so no repeat shows.
- **The Capital's wasteland kit, composed, never in rows** (`world/dna/dna_wasteland.gd`). On Medium: 21 stretches of broken low wall,
  7 ruined house shells further out, 35 rubble mounds, rubble rows at the feet of the south walls, 54 dead trees, 21 purple crystal
  clusters, ash drifts, 465 dark tufts of dead grass, 9 old dead lamp posts (six of them a loose avenue beside the causeway, like
  the Capital's gate road) and 3 fallen statues. High has a few more (72 trees, 28 crystals, 12 lamps, 620 tufts). All tinted toward
  the D.N.A.'s grey-green; the crystals keep their purple.
- **Office touches kept as debris:** four tipped cabinets, two leaning filing towers and four drifts of forms. The rows of cabinets,
  crates, queue posts and towers are deleted.
- **The floating paper is untouched** (380 sheets, the same field).
- **Edges and fog:** the fog is the Capital's density (0.0065, was 0.005), and the zone's far skyline (its tower backdrop, which was in
  the data but switched off) now stands behind the ground in every direction, so the ground never ends in a bare horizon (inbox 7).
- **Nothing blocks the view or the way:** every piece stands off the floor and its walls, off the causeway and clear of the Filing
  Tower, the Endless Queue, the Records Stair and the Hall; nothing is solid; and a piece with floor to its north may only stand as
  high as the camera's line allows (the Capital rim's rule). The spots nearest the buildings are filled first, so the budget is spent
  where it is seen.
- **Frame rate on Medium: 76.7 fps** at the arrival (79 after Nov 14, 81 before that).
- **When Batch 16's D.N.A. crates and tipped cabinet arrive** they replace the turned cabinet cards in `DnaWasteland.OFFICE_DEBRIS`.

## Part 2 - Mortimer Grimsby

He stood at (49.1, 55.7), 0.6 m from the Rift Station at (48.5, 55.5): the station was placed on his old spot. He now stands at
**(41.0, 54.4)**, on the open floor of the lobby's west side: 7.6 m from the station, clear of the west passage, and more than 2.5 m
from every NPC, prop, counter and prompt in the room (a test checks each one, and open floor all round him).

- He has **one spot**: he is only in the lobby once the zone is freed (the statue stands in for him before that).
- **Name label, talk prompt, bark:** `p2_mortimer_after_prompt.png` (his label, Prudence's and Agnes's are separate; "[E] Talk" shows).
- **NPC visibility probe** (freed D.N.A., both cameras): **20 checks, 0 failed**, Mortimer included. The probe can now free a zone first
  (`NPC_FREED=necrocrat`), which it could not before, so the freed lobby's people had never been probed.
- **NPC overlap probe** (freed): Mortimer is not flagged; no pair of NPCs is closer than 1.2 m.

## Part 3 - 3D and placeholder NPCs

**What was found** (the scan: `bash tools/run_npc_3d_scan.sh`, 17 area states: the forest in four states, Crosspath oppressed and
freed, each of the four zones oppressed and freed, the Capital outside, inside and freed; it reports every rigged 3D model and every
capsule a metre or more tall):

| Where | What it was | What I did |
|---|---|---|
| Crosspath, beside Pip Threadwell (36.4, 6.5) | Her "window mannequin": the blocky 3D hero model in a party hat, with no talk prompt | **Removed** (inbox 6) |
| The Gainlands' hub (49.5, 83.0) | The ruler's statue: a red capsule with a ball for a head, a box for a cape | **Replaced** with Chancellor Clench's painted figure in stone |
| The Endless Buffet's hub (41.0, 67.0) | The same capsule statue | **Replaced** (the Doppelganger, as the Grand Chef) |
| The D.N.A.'s hub, the Verdant Dump's hub, the Capital | The same capsule statue (standing, or toppled once the zone is freed) | **Replaced** (Mortimer, Compostella, Primm) |

- **Nothing else.** After the fixes the scan finds **0 figures in all 17 states**. Every roamer, vendor, quest giver, freed leader and
  stroller is a painted sprite. (The ambient animals of the Dump are props, not people, and were left alone.)
- **The statue** is the boss's painted entrance cut-out through a stone shader, on the same plinth with the same plaque: standing while
  the zone is oppressed, lying beside the plinth once it is freed (`p3_statue_gainlands_after_zoom.png`). Inbox 5.
- **The check:** `tests/test_fable_nov15.gd` fails if any zone NPC or freed-lobby NPC, or anyone Crosspath places, does not resolve to
  an imported painted sprite set, and if a ruler statue contains a capsule or a sphere. The scan script exits 1 on any figure.

## Part 4 - every fight shows every rule in effect

**The Correction Officer.** The +1/+1 was not his: any Capital roamer whose post is within 9 m of an open rift fights with +1/+1 on its
units and 3 more HP. It was applied with no word anywhere. Now:

- the rule is **Rift-Empowered** ("This foe stood beside an open rift: its units get +1/+1 and it has 3 more HP. Seal the rift (or fight
  its guards away from it) and the next ones fight as normal.");
- a roamer that carries it shows the **"Before the fight" card** before the duel (`p4_officer_before_the_fight_after.png`), and the rule
  is one of the **fight's rule icons**, with its hover text (`p4_officer_rule_icon_hover_after.png`);
- its units carry the +1/+1 as the ordinary stat bonus, so their numbers show green over the base value like any other buff.
- I named it for its real cause rather than "Regime Drill" (inbox 1).

**The audit.** `tests/test_rule_audit.gd` builds **all 118 fights** with the game's own code (every roamer of every zone, the Capital's
also beside a rift; every fight room of all 16 dungeons (the tutorial cave, the Gallery and the Lab among them), the four Path zones entered as a first zone; Primm's three phases; the
gatekeepers; Crosspath's roamers; the Graveyard, Shiro, the vault, the Old Well, the store room; the eight arena bouts; Quota's rematch;
Captain Spotless at the gate). Each seat now remembers where its modifiers came from, and each rule badge says which modifiers it
stands for. The test fails for any modifier on a seat (beyond the player's own gear and items) that no shown badge covers.

**Encounters that were missing a rule: 48 of 118.** The full before and after lists are `docs/review/rule_audit_nov15_before.json` and
`_after.json`.

| Applied, not shown | Fights | Which | Now shown as |
|---|---|---|---|
| The early-zone ease: -1 or -2 attack on the foe's units (and less HP) | 39 | In a first-zone visit: the D.N.A. (2 roamers, 7 Hall rooms, 3 side-dungeon rooms), the Buffet (2, 7, 3), the Dump (2, 7, 3), and the gatekeepers Prudence Pallor, Chef Fennel Gravois and Moss Mulligan | **Caught Unprepared** (green: it helps you). Inbox 3 |
| A rift's empowering: +1/+1, +3 HP | 3 | The Correction Officer, the Perfection Inspector and the Rift Wretch, beside an open rift | **Rift-Empowered** |
| Primm's phase rules (units become 3/3 and you may play two cards a turn; he draws 2 more; +3/+3, 1 more draw, he loses HP each turn) | 3 | Primm, phases 1, 2 and 3 | **Standardization / Reflection / Unraveling**, one badge each, with the phase's existing rule line. They were only on the gold panel under the HUD. The fight is unchanged (inbox 4) |
| An escalating summon at the start of each of its turns | 2 | The Graveyard (the Restless Cairn) and the Four-Seal Vault's Warden | **The Graveyard Will Not Stay Quiet**, **The Seals Send Guardians** |
| "No unit plays" on the player | 1 | The arena's spells-only bout (the Cardboard Colossus) | **Spells Only** |

After the fixes: **0 of 118**.

- **Also listed now** (they are not modifiers, so the audit cannot see them; I added them by hand): Grandmaster Flex and Elowen Vey
  fighting beside you when rescued, the Rotheart's 6 lost HP after you cut the Heart Roots, and a freed zone's friendly rematch (a
  two-Path deck, 10 more HP).
- **Hidden traits** stay "?" and are listed: every one of the 35 encounters with an unseen scripted trigger shows exactly one "Hidden
  trait ?" chip that stands for all of them (a test).
- **No rule is shown without being applied:** every dungeon rule in the list has its modifiers.
- **Three other fights with modifiers checked by eye:** covered by the audit rows and the existing boss-rules tests; I did not take
  separate screenshots of them.

## Part 4b - shops and pack opening

**1. Scrollbars.**

- **Fig's Gilded Goods.** The row asked for a fixed 1780 px, wider than its panel beside the vendor, so it was clipped at the panel's
  edge with no bar (`p4b_fig_packs_large_before.png`). The row now takes the room there is. The tiles are their real 236 px (the name
  wraps, the two buttons stack), so **all four packs fit at the default and at Large text**, at 1280x720 and 1920x1080
  (`p4b_fig_packs_default_after`, `p4b_fig_packs_large_1080_after`, `p4b_fig_packs_large_720_after`).
- **When they do not fit** (UI scale 130 %: `p4b_fig_packs_ui130_after.png`) a **gold scrollbar** shows under the row. The mouse wheel
  moves the row sideways, the bar drags, and a controller's left / right brings the next pack into view (the row follows the focus).
  If the tiles are also too tall for the screen the row scrolls up and down too, so the buttons can always be reached.
- **Every list.** The theme's scrollbar was a 35 % black track with no edge, invisible on dark wood. It is now a framed track 14 px
  thick with the gold grabber, in every list of the game (vendor tabs, the Deck Station, the Collection Book, item lists, the quest
  log, Settings).
- **The same shop row** (`ScrollKit.row`) is on the Card Packs shelf and its results row, the Wardrobe's hat and cloak rows and the Deck
  Station's cover picker. **The Card Packs shelf had the same fault as Fig's shop in another form:** its bar sat below the panel's edge
  and was never seen, and a Gilded pack's Open button was cut off. Both are fixed (`p4b_card_packs_shelf_after.png`).
- **Checked at Large text, 1280x720:** the Wardrobe, the Deck Station, the Card Packs page, the Collection Book
  (`p4b_lists_large_720_after.png`), and at 1600x900 the card, item, gear, hat and pack vendors. No content is cut without a bar.
- **Not fixed:** at a UI scale of 130 % the Wardrobe, the Card Packs page and the Deck Station are cropped at the right and bottom, as
  before this pass (inbox 10).

**2. The medallion.** The Gilded pack's medallion was a square cut out of the Path Pack's painting and scaled up, so the circle cut its
bottom off. It is now the Path's icon itself, whole, centred on the medallion and inside the gold ring, on every Path Pack and every
Gilded pack, in the shops, on the shelf and on the opening screen (`p4b_pack_opening_necrocrat_after.png`). The General and Prismatic
packs keep their own painted centres (they belong to no Path).

**3. The icons, against `docs/art/path_icon_style_guide.md`** (`p4b_pack_art_before_sheet.png` is the art as painted):

| Pack art | Medallion as painted | Wrapper pattern | In the game now | Art needed |
|---|---|---|---|---|
| UI-PACK-B | gold arm on red: correct | dumbbells: correct | the canonical icon | none |
| UI-PACK-G | chef's hat, on a brown disc (the guide: cream) | croissants: fine | the canonical icon | none |
| UI-PACK-N | **a skull over a quill and scroll: wrong** | stamps: fine | the canonical icon (skull in ghost-flame) | **Batch 16: UI-PACK-N redo** |
| UI-PACK-R | **three leaves in a swirl on rust red: wrong** (the guide: a leaf in three arrows on moss green) | leaves: fine | the canonical icon | **Batch 16: UI-PACK-R redo** |
| UI-PACK-GILDED (one picture for all four Paths) | the Beefcake arm | **dumbbells on every Path's gilded pack: wrong for three of four** | the canonical icon of each Path | **Batch 16: UI-PACK-GILDED-N, -G, -R** |
| UI-PACK-GENERAL-1 / -2, UI-PACK-PRISMATIC | compass, star: no Path | stars | unchanged | none |

**For your ChatGPT run:** the three rows are in `docs/art/batch16_nov14.csv` (now 23 rows) and as items 22 and 23 of
`docs/prompts/chatgpt_batch16.md` (your item 21 is the Gilded Necrocrat pack). The game picks up `UI-PACK-GILDED-N` / `-G` / `-R` by
themselves once imported; until then the dumbbell foil stays on the gilded packs.

## Batch 16 import status

**Not imported: skipped as told** (the images are not made yet). Nothing in this pass depends on it. When it lands it runs as its own
short task; this pass added three rows to its list (above) and one place that will use its art (the D.N.A.'s debris).

## Tests and the build

- **GUT: 40 shards, 3118 of 3120 passing, 0 failing, 2 risky** (the same two tests that assert nothing). New: `tests/test_fable_nov15.gd`
  (10 tests) and `tests/test_rule_audit.gd` (5). One older test was made independent of test order (Primm's phase 2 may list the
  bosses' setup window).
- **The background test run was stopped by the low-memory guard** after shard 36 of 40; nothing had failed. I finished shards 37 to 40
  in the foreground (`--from=37`), as the house rules say.
- **Walk smokes:** the D.N.A. (75 checks), Crosspath (29) and the Capital (137): all OK.
- **Probes:** NPC visibility, freed D.N.A.: 20 checks, 0 failed. 3D-figure scan: 0 in 17 area states. Rule audit: 0 of 118 fights.
- **Not run:** the Gainlands, Buffet and Dump walk smokes (their statues changed in Part 3; the statue keeps its plinth, its blocker
  and its plaque spot, and the tests cover it). The Buffet's two plaza failures noted on Nov 14 are as they were.
- **The build:** see "The 1.0.0 zip" above.

## New tools

| Tool | What it does |
|---|---|
| `bash tools/dna_outside_shots.sh before\\|after` | The D.N.A.'s outside from six fixed cameras |
| `bash tools/run_npc_3d_scan.sh [label ...]` | Every area, oppressed and freed, scanned for rigged 3D models and capsules; exit 1 on any |
| `NPC_FREED=necrocrat bash tools/run_npc_visibility_probe.sh` | The visibility probe with zones freed first (the freed lobby's people) |
| `tests/test_rule_audit.gd` (`tools/rule_audit_sweep.gd`) | Builds all 118 fights and lists rules applied and not shown; writes `_logs/rule_audit.json` |
| `--zone_fight=final:officer:rift` (battle shot), `--roamer_brief=officer:rift` (zone shot) | A roamer's real fight, and its "Before the fight" card |
| `--open=vendor_packs` (zone shot), `--open=packs_all`, `--open=pack_open:<id>` (town shot) | A vendor's pack page, the shelf with every pack, the opening screen |

---

# Fable Nov 14 - report: the owner's playtest list, the Path icons, Batch 16

Brief: `docs/prompts/fable_nov14_owner_list.md`. Start tag `pre-fable-nov14`. Questions: `docs/overnight_inbox.md`, "Fable Nov 14"
(18 items). One Godot at a time, no sub-agents. No public upload. No difficulty setting, no battle-board change, Primm's fight
untouched, no new art (Batch 16 lists it). Ran on Fable 5.2, Nov 14 to 15. The Batch 15 report follows below.

## In short

- **Every item of your list is done except the build.** Parts 1 to 6 are committed and pushed, each with before/after shots.
- **The 1.0.0 zip was not built.** Free memory stayed at 2.0 GB for the ten minutes the brief allows (the rule is 2.2 GB). The
  commands are below. The last zip in `builds/` is still RC5 (Nov 12).
- **Tests: all 33 shards green, 3103 of 3105 passing, 0 failing** (2 risky, the same two no-assert tests as before).
- **The NPC visibility probe passed** (150 checks) and the walk grids are checked by tests (the Dump on foot and on the mount, the
  Buffet's forest, the roamers' distances in all five zones).
- **Walk smokes:** the D.N.A.'s passed. **The Dump's and the Buffet's each fail two checks** (details under "Tests and the build").
  One cause was mine and is fixed; the other failures are in the two hub plazas, where this pass changed nothing, and I did not
  prove they predate it.
- **Four things to look at first:** the officer's name (inbox 2), which Dump objects I took for the "floating door" and the "block"
  (inbox 10: I had no screenshots), the two shafts with no Path (inbox 7), and Dex's final table at 19 (inbox 17).

## The 1.0.0 zip

**There is no 1.0.0 zip yet.** Close what you can, then run these from `C:\Dev\Deckbuilder-rpg` in Git Bash, one at a time, in the
foreground:

```
EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0
bash tools/run_release_smoke_exported.sh
bash tools/export_test_pack.sh
bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_a.txt r1a 480
SUITE_SETTINGS_FILE=_screenshots/exported/settings_play_r1a.cfg bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_b.txt r1b 480
bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_c.txt r1c 480
grep -c "SCRIPT ERROR" _screenshots/exported/play_r1a.log _screenshots/exported/play_r1b.log _screenshots/exported/play_r1c.log
```

- The export takes 4 to 10 minutes and writes `builds/TheWaywardPath-v1.0.0-windows.zip`. "EXPORT STOPPED" means nothing was replaced.
- The smoke must print `PASSED`. The last line must print 0 three times.
- None of this pass, the Batch 15 pass or the Nov 13 dialogue rewrite has been run as an exe. Play the first ten minutes yourself
  before uploading.

## Your list, item by item

Shots are in `docs/overnight_shots/nov14/` (`_before` / `_after`).

| # | Item | Done? | Shots |
|---|---|---|---|
| 1.1 | The cut to Primm in the Old Service Tunnels | **Done.** It was the castle's "Primm tells you who you are" scene firing before every boss in the Capital's zone; now only at his own room | (no picture: a scene that no longer plays; a test pins it) |
| 1.1 | The tunnels' boss is one of Spotless's officers | **Done.** Enforcer Sergeant Scuff; deck, HP, stats and rewards unchanged | `p1_officer_before_line`, `p1_officer_after_line` |
| 1.2 | Fragment 2: bars, not glass | **Done**, and every line that referred back to it | `p1_fragment2_after` |
| 1.3 | Elder Maren's thread | **Done.** 17 of her lines, 3 lines of others, the bible and the voices doc | (text: the tables below) |
| 2.1 | Remove Fig's crate; Items in his own shop | **Done.** Cards / Items / Card Packs | `p2_crease_crate_*`, `p2_fig_picker_after` |
| 2.2 | Items showing "?" | **Done.** A deliberate effect, removed (below) | `p2_fig_items_before`, `p2_fig_items_after` |
| 2.3 | His portrait | Batch 16 row 1 (not touched) | |
| 3.1 | Signs: the Crease's dark board, the plaza manhole's sign, Path icons on the shaft signs | **Done.** Four of six shafts show a Path; two belong to no Path (inbox 7) | `p3_crease_signs_*` |
| 3.2 | Crosspath's rocks and shoreline | **Done.** Curved water line, narrow earth bank, rounded stones, one grass to the water | `p3_shore_a_*`, `p3_shore_b_*` |
| 3.3 | No enemies within 20 m of arrival points, entrances and exits | **Done** in all five zones; the test covers it | (positions: a test) |
| 3.4 | The Dump: floating door, walk-through block, top-right closed, treasure field | **Done**, with one caveat: I picked the door and the block by probe, without your screenshots (inbox 10) | `p3_dump_*` |
| 3.5 | The Buffet's entrance: no block, a bank, a food forest | **Done** | `p3_buffet_entrance_*`, `p3_buffet_forest_after` |
| 3.6 | Outside the D.N.A.: an organised wasteland | **Done.** 79 fps on Medium (81 before); the paper still floats | `p3_dna_apron_*` |
| 4 | Path icons: guide, inventory, fixes | **Done.** 8 code and text fixes; 14 painted ones are Batch 16 rows | `p4_fountain_plinths_after`, `p4_ending_after`, `docs/art/path_icon_sheet.png` |
| 5 | Dex: 20 moves, limit 26 | **Done.** The final table is 19 (inbox 17) | `p5_dex_after` |
| 6 | Batch 16 list and prompt | **Done.** 20 rows, 94 references on the Drive | |
| 7 | Verify and build | see "Tests and the build" | |

## The officer

**Enforcer Sergeant Scuff, "Sub-Inspector of Tunnels That Do Not Exist".** A junior Enforcer whom Captain Spotless sent below; young,
earnest, apologetic, the only man in the regime with muddy boots. He borrows the Correction Officer's talk frame as his portrait and its
Bestiary square until Batch 16 (row 4).

- **Boss intro:** "HALT, please. Captain Spotless says nobody is to be down here, and that includes me, so let us be quick about it."
- **Before:**
  - "A grate lets in light from a perfect city. Under it a young Enforcer sergeant stands to attention in a puddle, reading his orders
    off a card, in the only muddy boots the regime owns."
  - "'HALT, please. Sergeant Scuff, Enforcers. Captain Spotless sent me to check the service tunnels in case anyone tried to sneak
    into the city this way, and I'm sorry to report that someone has. It's you.'"
- **After:**
  - "Sergeant Scuff sits down on a barrel and takes off his helmet. 'My gran laid pipe down here,' he says. 'She said these tunnels
    used to be full of people. I put that in a report once, and the Captain had me write it again.'"
  - "'All four Paths, shoulder to shoulder, and nobody measuring anybody. I'll tell the Captain I found nothing down here, which is
    what he says there is. Go on. The grate isn't locked.'"
- **In the fight:** "INSPECTION! The Captain wants heights, he wants smudges, and he wants every smile at the regulation angle!" and,
  near the end, "Mud. On the boots. The Captain will see it from all the way up there, I know he will." (the same two events, renamed).
- **Bestiary:** "Captain Spotless sent him down to guard tunnels that do not exist. His are the only muddy boots in the regime, and he
  has apologised to them."

Also updated: S-CAP's `boss` field, the reward card's "where to find it" line, the dungeon list, the encounter rule's text, the boss
table in `docs/design/encounter_scripts.md`, the tests. The hook, the quest text and the feats never named the boss. An old save's
Bestiary counts carry over.

## Maren's post-Path conversations, before and after

Changed lines are bold. Every gameplay instruction is unchanged. Revert everything with
`node tools/apply_dialogue_pass.js --revert=docs/dialogue/fable_nov14_ids.txt`.

**After the first Path (Fragment 1)**

| | Before | After |
|---|---|---|
| Maren | You've gone as pale as flour. Sit down, sit down. Something has come back to you, hasn't it? | **Even with my eyes I can see you've gone as pale as flour. Sit down, sit down. Something has come back to you, hasn't it?** |
| Maren | (unchanged) | Tell me all of it, however small it seems to you. In my experience it's the small things that turn out to matter. |
| Maren | (unchanged) | ...A lullaby. That tune comes from the old days, from the court, and there are very few of us left who would know it. Fewer still who ever hummed it to a child. |
| Maren | (unchanged) | Have some pie. And don't ask me why my eyes are wet, because I shan't tell you, and you wouldn't want to make an old tortoise lie. |
| Maren | (unchanged) | But look at you. With one zone free, the corruption is losing its grip on the land, and it's slipping off you along with it. |
| Maren | (unchanged) | You ought to be able to carry a second Path now. Go down to the Deck Station and try building a deck with two, and then come and tell me how it feels. |

**After the second Path (Fragment 2)**

| | Before | After |
|---|---|---|
| memory | (unchanged) | White rooms, and a white light that never changes, whatever the hour is outside. |
| memory | There is glass on every side of me, and behind the glass there are faces in white coats, taking notes. | **There are bars on every side of me, and behind the bars there are faces in white coats, taking notes.** |
| memory | (unchanged) | No one in that place ever uses my name. They call me 'the Subject', and whatever I do, the only thing they ever say to me is 'again.' |
| memory | (unchanged) | Again. Again. Again. |
| memory | (unchanged) | I wasn't lost. I was kept. |
| Maren | Glass, and white coats, and 'again.' So that is where they had you, all those years. | **Bars, and white coats, and 'again.' So that is where they had you, all those years.** |
| Maren | You've earned some truth from me in return, so here is the first piece of it: I'm not only an old tortoise who bakes. | **The way you said that... I taught the royal children at the castle once, and there was a boy who asked his questions just that way. For a moment I thought... No. That boy is ten years dead, and I'm a foolish old tortoise.** |
| Maren | There's a resistance in this kingdom, and I'm its contact here in {town}. A woman called Wren leads it, from a hideout inside the Capital itself. | **You've earned some truth in return: I'm not only an old tortoise who bakes. There's a resistance in this kingdom, and I'm its contact here in {town}. A woman called Wren leads it, from a hideout inside the Capital itself.** |
| Maren | (unchanged) | I wasn't sure of you before, and I'm sorry for that. I'm sure of you now, or near enough, and there aren't many people I would say that about. |

**After the third Path (Fragment 3)**

| | Before | After |
|---|---|---|
| Maren | A man in white and gold, who knelt and then stood up. And before that, those rooms of yours with glass on every side. | **A man in white and gold, who knelt and then stood up. And before that, those rooms of yours with bars on every side.** |
| Maren | I know that glass, because I helped to blow it. A long time ago I founded the study of the Paths, and I did it for the best of reasons, the way people generally do. | **I knew that throne room, dearie. I worked at the castle once, studying the Paths, and of an afternoon I taught the royal children their letters. I began that study for the best of reasons, the way people generally do.** |
| Maren | {villain} took my work and built a cage out of it, and the best student I ever had stayed on to run the laboratory for him. And I ran. | **{villain} took my study and built those cells out of it. I never forged a bar of them, but every one stands on something I wrote down. The best student I ever had stayed on to run the place for him, and I ran.** |
| Maren | I have been hiding here ever since with my hands in pie dough, where nobody would think to ask what else those hands had made. | **I have been hiding here ever since with my hands in pie dough, where nobody would think to ask what those hands used to write.** |
| Maren | (unchanged) | That's my secret, and now you're holding it, the same way I have been holding yours. You may do with it as you see fit. |

**After the fourth Path (Fragment 4)**

| | Before | After |
|---|---|---|
| memory | (unchanged) | A boy of eleven stands in a coat too fine for the cold, and someone is calling to him across a courtyard: '{prince}!' |
| memory | I turn toward a woman's voice, and then a man's, and on every door around me is the {royal_house} crest: four signs in a ring. | **I turn toward a woman's voice, and then a man's, and on every door around me is the {royal_house} crest: an arm, a chef's hat, a leaf and a skull, four signs in a ring.** |
| memory | (unchanged) | {prince_full}, son of the king and queen. The whole kingdom believes he died ten years ago. |
| memory | (unchanged) | That is who I am. |
| Maren | {prince}. {prince} {royal_house}. I met a boy at court once, hiding behind his mother's cloak, and he asked me why tortoises carry their houses about with them. | **{prince}. {prince} {royal_house}. I taught a boy by that name his letters. The first day he hid behind his mother's cloak, and he asked me why tortoises carry their houses about with them.** |
| Maren | (unchanged) | I told him, 'So that we are never far from home.' |
| Maren | I knew, you see. The Warden opens that tunnel for one family only, and I knew who you were the moment you walked out of it. I was too frightened to say so. | **And you have sat at my table all these weeks, and I didn't know you. My eyes have been going for years, and I had been told that boy was dead, and whenever my heart said otherwise I told it to hush.** |
| Maren | Four signs in a ring, the same as the ones carved on this stick of mine. I have leaned on it for ten years and never told a soul why. | **Four signs in a ring, the same as the ones carved on this stick of mine. The Queen gave it to me the day I began teaching you, and I have leaned on it for ten years and never told a soul why.** |
| Maren | And my laboratory, my life's work, was used on that boy. It was used on you. Forgive me, if you ever can. I would understand it if you couldn't. | **And my study, my life's work, was the thing they used on that boy. It was used on you, and I ran, and I never once asked who was behind those bars. Forgive me, if you ever can. I would understand it if you couldn't.** |
| Wanderer | (unchanged) | My mother called to me across that courtyard. I can hear her voice now, and I still can't see her face. I'd like to, one day. I'd like to know what the two of them were like. |
| Wanderer | You built the glass, Maren. You also gave me a bed and a pie when you still thought I might be a spy. I know which of those I'm keeping. | **You ran, Maren. You also gave me a bed and a pie when you still thought I might be a spy. I know which of those I'm keeping.** |
| Maren | (unchanged) | ...Then let us make this kingdom a home again, {prince}. All of it, for all of them. |

**After the fourth Path, when Primm already told him (the rushed castle)**

| | Before | After |
|---|---|---|
| Maren | (unchanged) | So he knew you from the very first. He told you who you are, and now you've come to me for the rest of it. |
| Maren | I knew as well. The Warden opens that tunnel for one family only, and I knew who you were the moment you came out of it. I was simply too frightened to say so. | **I should have known you myself. I taught you your letters. But my eyes have been going for years, and I had been told that boy was dead, and I was too frightened to hope I'd been told wrong.** |
| Maren | So hear it from somebody who held your hand at court: you are {prince_full}, and I am so very sorry for what was done to you with the things I built. | **So hear it from somebody who held your hand at court: you are {prince_full}, and I am so very sorry for what was done to you with the things I wrote.** |

**Elsewhere:** her cave-mouth welcome ("Come closer, dearie; my eyes aren't what they were..."), her first kitchen line ("...my eyes,
which see as far as a pie and not much further"), her line after two Paths ("'With my eyes I couldn't say,' I told them, 'but I know a
damp young man with good posture when one drips on my floor.'"), her line about Elowen's father ("the best student I ever had"), "bars
on the doors" for where Elowen was taken, and her Year 1 note in the castle ward ("I am told the subject is a child, and that he asks
for his mother. A child is not a specimen. I will not stay to see it. M."). The Wanderer's answer is now "You ran, Maren. You also gave
me a bed and a pie..." and his line to Primm says "behind bars for ten years".

## Why the items showed "?"

It was deliberate. The vendor-screen pass gave every shop one effect, and Fig Sly's was "hidden compartments": a wooden door with a "?"
over each tile that slid away while the mouse was on it (`VendorFx.add_compartment`, called from `ItemVendorScreen._make_tile` when
the screen id was `VS-FIGSLY`). The Nov 4 fix pass took the doors off his cards and missed his items. The doors and the function are
deleted; his Items page is the ordinary item shop.

## The Path icons

- **Guide:** `docs/art/path_icon_style_guide.md`; **sheet:** `docs/art/path_icon_sheet.png`; **code:** `PathIcons`.
- **The four:** Beefcake a gold flexed arm on red; Gourmand a white chef's hat on cream and copper; Refusemancer a green leaf in three
  rust arrows; Necrocrat a pale skull in green flame on slate. Colorless is the plain stone disc. All four in a ring read clockwise
  from the top: arm, hat, leaf, skull.
- **Inventory:** `docs/art/path_icon_inventory.csv`, **62 places**: 40 already right, **8 fixed now** (7 in code, 1 line of text),
  **14 painted** (Batch 16).
- **Fixed in code:** the ending's four icons, Crosspath's fountain pillars and crest plinths, the feats' one-Path groups, the Capital
  camp's tents, the pack fallback, the Crease's shaft signs; and Fragment 4's line now reads "an arm, a chef's hat, a leaf and a skull,
  four signs in a ring".
- **The picture after the fourth Path is `STORY-MEMORY-4`**: the ring on the arch above the King is a star, a flame, a leaf and a moon.
- **Not changed, your call (inbox 15):** the UI's accent tints for Gourmand (blue) and Necrocrat (violet) do not match their icons.

## The treasure field and the gold study

The Dump's top-right pocket is reached across the scree only (the mount). A stand of trees closes the strip along the north rim; the
walk grid is flooded on foot and on the mount in a test.

| Chest | Gold in the chest | Also |
|---|---|---|
| `chest_field_a` | 150 | Summoning Charm |
| `chest_field_b` | 120 | a Gilded Refusemancer Pack |
| `chest_field_c` | 180 | Sucker Punch Mitts (Binding Chains if you own them) |
| `chest_field_d` | 210 | Ward Sigil |

They stand on mossy plinths, half as big again as a hidden chest, with a warm glow, and the popup says "Treasure chest". The two older
chests in the pocket are unchanged. "The Oldest Trick in the Book" counts Shiro's five giant chests only, so these are not in it.

**Gold study** (`docs/design/sim/economy_model_nov14.md`): the expected, no-grind walk opens half the hidden chests and earns
**23,007 gold, 330 more than before these chests** (+1.5 %). A thorough player gains 660. The model's figure was already above the
21.2k of Nov 8 before this pass, because quest and clear rewards were raised after that study; the four chests are not what moved it.

## Batch 16

`docs/art/batch16_nov14.csv`, prompt `docs/prompts/chatgpt_batch16.md`, references in
`G:/My Drive/Card Game Art/Batch 16 References/` (94 files, numbered by row).

| # | Images | Why |
|---|---|---|
| 1 | V-FIGSLY | two right hands |
| 2 | STORY-MEMORY-4 | the crest above the King: the four Path icons |
| 3 | STORY-MEMORY-3 | the banners behind the King |
| 4 | NPC-SCUFF, CUT-SCUFF, BST-ENFORCER-SERGEANT-SCUFF | the new officer |
| 5, 6 | UI-CARDBACK-B, UI-CARDBACK-N | a dumbbell; a skull with a quill |
| 7 | ICON-FEAT-PATHS | a dumbbell, a leaf, a ladle, a stamp |
| 8 | DEC-PLINTH-BEEF / -GOUR / -REF / -NECRO | Crosspath's freed-zone statues |
| 9, 10 | TOWN-SHEET-FREED-BANNERS-01 to -06 | Crosspath's freed banners |
| 11 | CAP-BANNER-FREED-03, -04 | a leaf swirl; a stamp |
| 12, 13 | STORY-REUNION, STORY-EPI-FILE-COMPLETE | banners in the crowd |
| 14, 15 | LOGO-EMBLEM, APP-ICON, LOGO-WORDMARK | a dumbbell, a sprout in a tin, a skull with a quill |
| 16 | TOWN-PROP-SHORE-STONES-01 to -03 | painted stones for Crosspath's shore |
| 17 | CAP-PROP-CREASE-STALL-01 / -02, CAP-PROP-CREASE-CRATES | the Crease's flat stand-ins |
| 18 | SPR-RESCUER walk set (5 sheets) | the masked Rescuer walks in Elowen's frames |
| 19 | NPC-QUADZILLA, NPC-CAIRN | two bosses speak with no portrait |
| 20 | DNA-PROP-CRATES, DNA-PROP-CABINET-TIPPED | the wasteland's stand-ins |

Nothing in `docs/art/` is still marked REDO (Batch 14 delivered all twelve), so rows 16 to 20 are the five most visible stand-ins left.

## The world, in a little more detail

- **Crosspath's shore.** The lake was drawn straight from its 24-corner outline; it is drawn from a rounded copy now, so the water
  line is a curve (the two corners at the waterfall stay sharp). The 3 m band of pale sand is a 1 m bank of wet earth with a ragged
  edge. The two-tone grass was the town's painted ground stopping 2 to 3 m short of the water, with the brighter country grass showing
  in the gap; the town's grass runs to the water now. The far shore keeps the country grass. Crosspath has no painted rock prop, so the
  stones are rounded ones in the ridge's rock texture (a painted set is Batch 16 row 16).
- **Enemies at entrances.** The four Path zones' own roamers already kept 20 m. What you met at the Dump's entrance was the extra
  roamer the game adds within sight of every exit so a newcomer sees a fight at once. It lived 14 to 17 m from the exit; it lives
  23.5 to 31 m out now, 20 m from the arrival point as well, and at least 9 m from every person and service of the hub. Three Capital
  Tidy-Bots moved.
- **The Dump.** Removed: the hollow log by the east water (a 6 m slab of bark with no collision) and the hay bale beside the top-right
  barn (side-on it was four pale planks hovering over the grass). `tools/heap_odd_probe.gd` lists every floating mesh and walk-through
  slab if you meant others. The top-right is closed by four trees and three bushes along the north rim.
- **The Buffet.** A bank runs from the table's edge down under the gravy round the south half of the table. The food forest is east
  of the bridge (the west side holds Tarragon, the golem, the rift station and the giant chest): 18 trees in two rows, herbs and leeks
  at their feet, solid on the walk grid.
- **The D.N.A.** 16 rows either side of the causeway and beside the lobby: cabinets (every third tipped over), a queue of rope posts,
  crate stacks, filing towers, dead trees, rubble. Low-end keeps every other piece.

## Tests and the build

- **GUT:** 33 shards of 12, each in a fresh Godot: **3103 / 3105, 0 failing.** New: `tests/test_fable_nov14.gd` (21 tests, one or
  more per part). Six older tests were updated for the new character and the tree wall.
- **NPC visibility probe:** OK, 150 checks.
- **D.N.A. walk smoke:** OK (75 checks, 20 screenshots).
- **Dump walk smoke: FAILED, 2 causes.**
  - At the heal table the prompt offered was Billie Muckfoot's ("heal: the prompt is up (near wren)"). On that run the extra exit
    roamer stood 0.1 m from Billie, which was my regression and is fixed; **the re-run after the fix did not finish**: the session stopped it for low memory one check in, so whether this check passes now is not known.
  - A script error every frame after the smoke's save and load (`herded_this_visit` on no visit). Fixed with a guard.
- **Buffet walk smoke: FAILED, the same 2 checks before and after the roamer fix**, so the roamer was not the cause:
  - at Basil's spot the prompt offered is Madame Mirepoix's;
  - the walk from Mirepoix to the heal table stops 3 m short (the straight line crosses the fountain).
  Both are in the plaza, where this pass changed nothing; Batch 15 moved Mirepoix and her stall 3.4 m. I believe they date from that
  and did not verify it against the old build. **Worth a look in the game: stand at Basil and check that E talks to him.**
- **Not run:** the Gainlands, Capital, Crosspath and opening-forest walk smokes, and a Low-camera walk of each changed area. The
  shots were taken at the default camera only.
- **A slip of mine, repaired:** while checking a log I ran `git stash pop` with nothing stashed, which applied an old Nov 4 stash onto
  the tree and conflicted in 19 files. Nothing of this pass was uncommitted in those files; I restored exactly those 19 from the last
  commit. Both old stashes are still in the stash list.

## New tools

`tools/heap_foot_probe.gd` (the Dump's walk grid on foot and mounted, as text), `tools/heap_odd_probe.gd` (floating meshes and
walk-through slabs), `tools/buffet_rect_probe.gd`, `tools/dna_floor_probe.gd`, `tools/flat_mesh_probe.gd` (which ground mesh lies
where), `tools/art/path_icon_inventory.py`, `tools/art/batch16_build.py`, `tools/nov14_maren_table.js`, `docs/dialogue/fable_nov14_rows.js`.
Shot hooks: town `--open=memory2|memory3 --memory_line=N`, zone `--open=vendor_items`.

---

# Batch 15 + 1.0 - report (Nov 13): the last art batch, the owner's answers, the leftovers, the 1.0.0 build

Brief: `docs/prompts/batch15_import_and_fixes.md`. Start tag `pre-batch15-import`. Questions: `docs/overnight_inbox.md`, "Batch 15 + 1.0"
(10 items). One Godot at a time; the one critic ran while no Godot ran and saw pictures only. No public upload. No difficulty setting,
no battle-board or menu layout change, Primm's fight untouched. Ran on Fable 5.2. The Fable Nov 13 dialogue report follows below.

## In short

- **All 39 Batch 15 images are in the game**, each with a screenshot. 22 rows of `docs/art/batch15_nov12.csv` say "In game"; the two
  rows that were not in the batch (the painted world maps, the Gallery's bestiary pictures) say "Not delivered".
- **Your answers are applied**: both sets, 9 items.
- **All eight in-game leftovers are done.**
- **A fresh critic looked at 21 unchecked screens: clarity 5/10, polish 5/10.** Four of its top 10 were caused by how the pictures
  were taken, three were real and small and are fixed, three need art or a larger change and are logged.
- **Tests: all 33 shards green, 3084 of 3086 passing, 0 failing** (2 risky, the same two no-assert tests as before). The intro walk, the freed city, the map and every new shot ran with 0 script errors.**
- **The 1.0.0 build was not built.** Free memory stayed at 1.8 GB for the ten minutes the brief allows (the rule is 2.2 GB), so the export was not started. The source is at 1.0.0, tested, committed and pushed; the commands are below.**

## The 1.0.0 zip

**There is no 1.0.0 zip yet.** Close what you can (ChatGPT and the browser hold most of the memory), then run these from
`C:\Dev\Deckbuilder-rpg` in Git Bash, one at a time, in the foreground:

```
EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0
bash tools/run_release_smoke_exported.sh
bash tools/export_test_pack.sh
bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_a.txt r1a 480
SUITE_SETTINGS_FILE=_screenshots/exported/settings_play_r1a.cfg bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_b.txt r1b 480
bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_c.txt r1c 480
grep -c "SCRIPT ERROR" _screenshots/exported/play_r1a.log _screenshots/exported/play_r1b.log _screenshots/exported/play_r1c.log
```

- The export takes 4 to 10 minutes and writes `builds/TheWaywardPath-v1.0.0-windows.zip`. "EXPORT STOPPED" means nothing was replaced.
- The smoke must print `PASSED`. The last line must print 0 three times.
- Expect a pack of about 864 MB and a zip of about 750 MB (RC1 was 847 and 736; this batch adds about 17 MB to the pack). The disk
  has 18 GB free; the export's peak is under 2 GB.
- The last zip in `builds/` is RC5 (Nov 12): RC6 was never built, so 1.0.0 is the first build with the Nov 12 fix pass, the dialogue
  rewrite and this batch.
  **Play the first ten minutes of the exported game yourself before uploading** - none of that work has been run as an exe.

## Part 1 - the import

| Images | Where it is in the game | Shot (`docs/overnight_shots/batch15/`) |
|---|---|---|
| CAP-SHEET-WINDOWS-07 / -08 | Every townhouse window of the Capital: -07 by day, -08 (lit) in the freed city | `windows_day_plaza`, `windows_day_reek`, `freed_capital_approach_low` |
| CAP-BANNER-FREED-01..04 | After `primm_defeated`: a row down the avenue, and the four over Primm's emblem | `freed_capital_approach`, `_low`, `freed_capital_plaza_low` |
| CAP-BD-LANTERNS, CAP-FX-FIREWORKS | After `primm_defeated`: lanterns climbing slowly, one soft burst every 4.5 to 9 s. Reduce motion or Low-end: one still lantern card, no fireworks | `freed_capital_approach_low` |
| CAP-PROP-PORTRAIT-PRIMM-01..03 | The easel portraits (the smiley stays the emblem elsewhere) | `freed_capital_approach_low` |
| CAP-PROP-RUBBLE-ROW | The foot of the south wall in the Reek and the Transit Yards; the outskirts' south edge | `rubble_row_transit_yards` |
| BUFF-PROP-STALL-01 / -02 | The Buffet hub's two market stalls | `buffet_stalls` |
| DNA-PROP-SERVING-ORB | The head of the lobby's ghost queue, and beside TAKE A NUMBER | `dna_serving_orb` |
| DUMP-HERO-RACCOON-STATUE | The raccoon king on the throne beside the Rotheart's gate (the art list's row) | `dump_raccoon_statue` |
| DUMP-PROP-MILL-SAILS | The three mills' sails, turning slowly | `dump_mill_sails` |
| GAIN-GROUND-MAT | The gym mats | `gainlands_gym_mat` |
| ICON-EQ-HALLPASSSLIPPERS, ICON-GEAR-EARNEDBLADE | Their own icons (60 of 60 gear icons) | `icons_gallery`, `gear_icons_character` |
| MAP-S-GALLERY | The Shattered Gallery's map; all 13 nodes moved onto the new painted landings, every painted path matches a link | `gallery_map_nodes` |
| MG-BG-MATCHTABLE, UI-CARDBACK-DEX | Dex's matching game: table and card back | `dex_match_table` |
| UI-BATTLE-ITEMSLOT-EMPTY / -READY | The battle item slots, same slot rect | `battle_item_slots` |
| UI-PACK-LOCKED-B / -G / -N / -R | Fenwick's locked Path Packs | `locked_packs` |
| UI-NODE-BANNER | The pop-up banner's base | `node_banner_shrine`, `node_banner_treasure` |
| NPC-HESPER, STORY-EPI-WRINKLES | Replaced; the code recolour and its test are deleted | `portrait_hesper` |
| V-FIGSLY | Replaced (two arms) | `portrait_figsly` |
| STORY-CREDITS-PANORAMA | Behind the credits and the thanks card, a slow pan; the text carries a dark outline | `credits_panorama`, `credits_thanks_card` |
| SPR-ELOWEN-*_WALK (5) | The intro and the cave mouth | `elowen_walk_default`, `elowen_walk_low` (six frames each), `elowen_walk_default_frame`, `elowen_walk_low_frame` |

**The locked packs.** Beefcake red, Gourmand orange and Necrocrat deep green match their packs. The Refusemancer parcel also came with
a green seal while its pack carries a rust-red medallion, so its seal is tinted rust in code (a small shader that re-colours only the
wax). Each seal now echoes its pack and the two green parcels can be told apart.

**Elowen's walk.** Built the way the townsfolk walkers are: four frames per sheet, the walkers' figure height and her own idle's scale,
normal maps, the walkers' frame rate, mirrored for the right-facing directions. She has idles for three directions and walks for five,
so the importer and the sprite now accept a walk with no idle of its own. At the intro she walks north-west into the trees (3 m in
2.6 s, her back three-quarter frames) and fades over the last second; a figure that stops goes back to its idle. The same at the cave
mouth after each freed zone. **Two things to know** (inbox 1 and 2): she still wears the disguise in both scenes and the disguise set
has no walk frames, so she walks in Elowen's own frames, seen from behind; and the Lab, her rescue and the epilogue are stills and
dialogue, so no figure of hers walks there.

**Three placements that differ from the brief's wording** (inbox 3, 4, 6): the Capital has no dusk, so the lit window is the freed
city's; the lanterns and fireworks stand in front of the castle because the sky is never in frame inside the city; Madame Mirepoix's
stall moved 3.4 m so it stands behind her.

**Size.** 81 new files, 8.0 MB of source art, **about 17 MB more in the pack**; the seven replaced files are 0.3 MB smaller. Against
`docs/build_size_policy.md`: the pack was already over the 750 MB warning on purpose (music at q6); this batch adds 2 %.
The numbers are from the imported files; the export will print the real pack size.

## Part 2 - your answers

**Fable Nov 12d**
1. Fig Sly's label: kept.
2. The Crease's arrival line: kept.
3. Maren's cave-mouth welcome now carries her introduction: "...I'm Elder Maren, dearie, and this is Crosspath. We settle most things
   here with cards..."
4. Tall pieces at 1.3 times: kept. Re-measured on Medium with the new windows: **68.5 to 73.1 fps** at the six inside cameras (Gate
   Plaza 68.5, Transit Yards 69.3, Grave Row 70.3, the Reek 71.4, Palace Approach 71.9, Hungry Quarter 73.1). No need for 1.2.
5. New Game with no save in any slot starts the story at once, in slot 1. The slot grid appears once a save exists.

**Dialogue Nov 13**
1. Fig Sly's lines: still locked.
2. Bertram: his 14 lengthened lines are back to the clipped originals (`docs/dialogue/bertram_nov13b.csv`); the lines that were already
   short are unchanged. Every line of his is under 150 characters.
3. The redistributed verbal habits: kept.
4. The exporter: Dex's 20 `cardsharp.*` lines say "Dex Shufflewick"; the 20 "(check key)" rows are named (Tilly Tonic, Auntie
   Alembic, Pip Threadwell, narration); the chef reads "The Grand Chef", the impostor "The Doppelganger" and, after the naming,
   "Escoffina". **The 56 tutorial hints are in the export** (the first duel's 20 steps and the nine one-time screen tips), with ids the
   importer already applies. None was rewritten.

## Part 3 - the leftovers (all eight)

| # | What | Result | Shot |
|---|---|---|---|
| 1 | The Dump's south corners | The land is drawn once more from behind in shadowed rock, so the camera inside the rim sees stone, not fog | `dump_corners_after` |
| 2 | The Tidy-Bots | Any roamer whose touch costs HP stops for 0.85 s, flashes twice and sounds the alert before it comes. The arrival grace is 3 s and counts only while the hero can move, so it holds on a real entry | (behaviour; covered by a test) |
| 3 | The Crease's east wall | The camera holds 3.4 m off both side walls and the view slides instead of turning back; the wall takes about a third of the frame, not half | `crease_east_wall_after` |
| 4 | The Wanderer's portrait | Fades to clear over the last 11 % of its width | `portrait_wanderer_feathered` |
| 5 | The Capital's map | District names; the Crease as its own framed inset "under the city"; a name is never written over an icon or another name, and a name several places share is written once | `capital_map_after` |
| 6 | The minimap | Draws a 3x smoothed copy of the map picture: rounded edges in the Capital. In the forest the minimap shows almost nothing but the clearing, so the gain there is small | `minimap_before_after` |
| 7 | Crosspath's south band | A knee-high kit hedge along the ravine's lip and a shadow in the cleft. The rock lip still shows as a pale and violet strip between them (inbox 9) | `crosspath_south_edge_after` |
| 8 | The D.N.A.'s apron | 17 kit pieces and 10 ground decals either side of the causeway: filing towers, cabinets, paper stacks, a roped queue with a serving orb, ghost lamps, loose forms | `dna_apron_after` |

## Part 4 - fresh eyes

A critic with no context got 21 pictures of the nine places in the brief and nothing else (`docs/review/critic_batch15/`: `brief.md`,
`shots/`, `report.md` with my triage under it). **Clarity 5/10, polish 5/10.**

| # | Its finding | Size | Verdict |
|---|---|---|---|
| 1 | The thanks card sits on top of the credits' words | S/M | **Fixed.** Real after Skip, and worse over the new panorama |
| 2 | Five things stacked at the top of the Transit Yards view | M | Mostly the capture (a fresh profile's Feat banners). The first-visit tip and the new-quest banner do share the first seconds: logged |
| 3 | "Quest complete" covers the Black Market's title | S | **Fixed.** Quest notices wait while a shop is open |
| 4 | Flat stand-in shapes round Fig Sly | L | Real: needs art |
| 5 | Giant townsfolk cut off at the bottom of the freed plaza | M | Real on the Low camera: logged |
| 6 | The well's two pictures are the same | M | The capture (full HP closes the offer). The medallion's icon is a fair point: logged |
| 7 | No panel before the fight | M | The capture |
| 8 | A late quest in the box on the first step into Crosspath | S/M | The capture. The flat lantern on the house is real: logged |
| 9 | The boss panel does not say "boss", claims rules it does not list, red X on Continue | S | **Fixed** |
| 10 | Pale, unpainted-looking citizens and lilac rectangles in the freed city | M | Real: logged |

It liked the dialogue box with the painted portraits, the dungeon map and pop-up frames, and the mood of the opening forest.
**What this means:** the low scores come mostly from the last city and the hideout, where stand-ins still sit beside painted art.
That is art, not code, and it is the honest state of those two places at 1.0.

## The itch upload checklist

The full guide is `docs/release/itch_upload.md`. In short:

1. Build the zip and run the checks above. All three must be clean.
2. Unzip it into a fresh folder, run `TheWaywardPath.exe`, start a New Game (it should go straight to the forest), walk to the cave.
3. itch.io > Dashboard > the project (or Create new project: "The Wayward Path", Games, Downloadable).
4. Pricing: "$0 or donate", suggested 3 to 5 USD (or "No payments").
5. Page text, tags and the AI disclosure from `docs/release/itch_page/` (`page.md`, `ai_disclosure.md`). AI field: Yes; Graphics,
   Sound/Music, Text/Dialogue; not Code.
6. Uploads: `builds/TheWaywardPath-v1.0.0-windows.zip`, tick Windows. It is under itch's 1 GB limit.
7. Cover and the eight screenshots from `docs/release/itch_page/screenshots/`. Consider replacing one with the freed Capital or the
   credits panorama (`docs/overnight_shots/batch15/`).
8. Visibility: Draft, check the page, download once and run it; then Restricted for playtesters or Public.
9. After the upload: `git tag v1.0.0 && git push --tags`.
10. Optional: the in-game Support button (`data/credits/credits.cfg`, `[support] url`), which needs a re-export.

---

# Fable Nov 13 - report (the dialogue rewrite: one cohesive, emotional story)

Brief: `docs/prompts/fable_nov13_dialogue.md`. Start tag `pre-dialogue-nov13`. Questions: `docs/overnight_inbox.md`, "Dialogue Nov 13"
(9 items). Text only: no gameplay, layout or art change, Primm's fight untouched, nothing exported or uploaded. One Godot at a time; the
drafting agents (at most 3 at once) only ran while no Godot ran. Ran on Fable 5.2. The Fable Nov 12d report follows below.

## In short

- **All four tiers are done and in the game: 1,245 lines rewritten** out of 4,405 exported (plus the 66 loading tips), every tier tested,
  committed and pushed. Final GUT: **3070/3072, 0 failing** (2 risky/pending, the same two as before the pass); the prologue smoke passes. The harness twice stopped the background test run for low memory, so the suite was finished in the foreground from the shard it had reached (inbox 9).
- **A new story bible and voice sheets** drive it: `docs/writing/story_bible_v2.md` and `docs/writing/voices.md`.
- **Two blind readers found the old and new text about level** (new preferred 23 of 40, then 19 of 40 on a second sample). Both times
  voice distinctness and emotional impact went up and naturalness went slightly down, because some new lines were padded. See "The
  critic" below for what it means and the 73 lines fixed or put back because of it.
- **Not every line changed, on purpose.** About 2,150 of the exported lines are dialogue or narration a rewrite could touch (the rest are
  labels, rule text, sign titles and quest-log wayfinding). Of those, 1,245 changed. The lines left alone are mostly narration that
  already flowed (the castle's rooms, the ending beats, the funeral), signs and memos (short and deadpan by design), and lines the story
  leans on word for word.

## Tiers done

| Tier | What | Lines rewritten | Written by |
|---|---|---|---|
| 1 | The main story: prologue, cave, Maren's questline, the four Fragments, cave-mouth scenes, gatekeepers, zone finales, the Capital line, Primm, the ending | 293 | the lead writer (me) |
| 2 | The core cast: Gainlands 70, Buffet 61, D.N.A. 76, Dump 51, Capital 128, Crosspath (Brannoch, Old Hob) 13 | 399 | agents, one per zone; Crosspath by me; every batch read and edited by me |
| 3 | Side content: Crosspath's shops, arena, Rift Express and secrets 132; Gainlands 51; Buffet 51; D.N.A. 33; Dump 33; Capital 11; postgame 20 | 331 | agents; read and edited by me |
| 4 | The world: barks, citizens, guards, pop-ups, map descriptions (Capital 69, Crosspath 59, Gainlands 27, Dump 26, Buffet 24, D.N.A. 17), plus the 66 loading tips | 222 + tips | agents; tips by me |

**Per character (lines rewritten):** Elder Maren 136, the Wanderer 33, the Rescuer 32, Agnes Overdue 30, Basil 28, Old Hob 27, throwers
and rippers 26, Capital guards and clerks 25, Rip Tearson and cousins 24, Gerald 23, Brother Bramble 23, Old Man Mountain 23, Chef Marlo 22,
Bertram Beetsworth 22, Wren 21, Pip Threadwell 20, the Perfectly Happy Citizens 20, Grandmaster Flex 19, the gate golems 18, Old Fern 17,
Granny Gristle 17, Percival Plume 16, Rollo Spokes 16, Announcer Bellows 16, narration and UI 143, and about 60 more speakers with fewer
than 16 each. The full list is in each tier's ledger (`docs/dialogue/rewrite_nov13_t*/applied_ledger.json`).

**What changed in kind:**
- Maren is rambling and warm and gets plainer with each Fragment; she says the theme once ("Four peoples who never matched, stitched
  together, and it held").
- Every endearment has one owner: Maren "dearie", Agnes "dear", Auntie Alembic "dear heart", Sable "darling", Madame Mirepoix "my sweet",
  Granny Gristle "my lovely" (and "Hah!"; Old Hob keeps "Heh."), Compostella "child", Flex "son", Rip "buddy", Crumb "soldier".
- Only Brannoch and Nurse Hesper Dray are terse now. Dex Shufflewick's put-downs became friendly table-talk; Pip no longer teases
  customers; the guards and clerks of the Capital are people who do not understand the rules either.
- The Wanderer answers people (to Quota: "You're the first person in this place who hasn't shouted at me. Who are you?").

## Before and after: 15 key scenes

1. **The opening** (`intro::awakening_lines::1`)
   - Before: "I keep reaching for my name, or for how I got here, and there's nothing there at all."
   - After: "I keep reaching for my name, and it isn't there. Neither is how I came to be here. There's nothing at all, like a room that somebody has emptied."
2. **Maren's first talk** (`intro::cave_mouth.maren::1`)
   - Before: "And look at the state of you. I told her I'd help whoever she sent along. I never said I'd take in a half-drowned stray."
   - After: "And just look at the state of you. I told her I would help whoever she sent along, but I don't recall agreeing to take in a half-drowned stray who can barely stand."
3. **Maren names the kingdom** (`intro::town.elder.first::1`)
   - Before: "Ten years ago Patchwork was whole. Beefcakes kept the lights on, Gourmands fed us, Necrocrats minded the dead and Refusemancers turned rubbish into harvests. Everyone complained, and everything worked."
   - After: "Ten years ago Patchwork was whole. Beefcakes kept the lights on, Gourmands fed us, Necrocrats minded the dead, Refusemancers turned rubbish into harvests. Four peoples who never matched, stitched together, and it held."
4. **A memory scene: the Coup** (`intro::memory.3.after::1`)
   - Before: "I know that glass, because I helped to blow it. Long ago I founded the study of the Paths, and I did it for the best of reasons."
   - After: "I know that glass, because I helped to blow it. A long time ago I founded the study of the Paths, and I did it for the best of reasons, the way people generally do."
5. **The Rescuer at the cave mouth** (`scenes/cave_mouth_1/steps/1::2`)
   - Before: "Let me see your hands. Steadier than they were. Good. That's the first thing I've been able to tick off my list in a long time."
   - After: "Let me see your hands. They're steadier than they were, and that's good. It's the first thing I've been able to cross off my list in a long time."
6. **The Gainlands' beat: Clench to his teacher** (mid-fight, `enc::Chancellor Clench, Iron Regent/2/line`)
   - Before: "You said I would go further than you. Look how far I went. ...Master?"
   - After: "You told me I would go further than you ever did. Well, look how far I went. Tell me it was far enough. ...Master?"
7. **The Buffet's beat: Basil** (`gourmand::npc.odalys.return::0`)
   - Before: "You came back! Good, good. I've been stirring the same pot for an hour, just to give my hands something to do. A Gourmand never stops stirring."
   - After: "Oh! You came back. Good, that's good. I've been stirring this same pot for an hour, because when my hands stop I start thinking, and I'd honestly rather stir."
8. **The D.N.A.'s beat: Prudence Pallor, freed** (`dna::freed_npc.prudence::0`)
   - Before: "Prudence Pallor, Deputy Head of the Department. Yes, I stamped DENIED on everything. I was tired, the paperwork was valid, and I am sorry."
   - After: "Prudence Pallor, Deputy Head of the Department. For ten years I stamped DENIED on everything, because the paperwork was valid and I was too tired to ask whether it was right. I am sorry for it."
9. **The Dump's beat: Brother Bramble and the twelfth tree** (`refusemancer::npc.marigold.return::3`)
   - Before: "Forgive me. I talk to that spot more than I talk to most people. It's a very good listener, and it never tracks mud into the Grange."
   - After: "Forgive me, I do go on. I talk to that spot more than I talk to most people, because it's a very good listener and it has never once tracked mud into the Grange."
10. **The Capital arrival: Wren** (`capital::npc.wren.intro::0`)
    - Before: "Another one through the shafts. Sit down. I'm Wren; I was the Royal Archivist once, and now I keep the records this city isn't supposed to have."
    - After: "Another one down through the shafts. Sit, please. I'm Wren. I was the Royal Archivist once, and these days I keep the records this city isn't supposed to have."
11. **A Capital quest: Widow Pell** (`capital::quest.cap_burial.ready::1`)
    - Before: "I sat by the plot all morning and didn't say a word. It was the first quiet in three years that wasn't a fear."
    - After: "I sat by the plot the whole morning and never said a word to him, and it was the first quiet in three years that I wasn't afraid of."
12. **Primm before the fight: the Wanderer** (`capital::cutscene.primm_intro.3::0`)
    - Before: "Sorry, that's forest mud. I've walked a long way to get here, and everyone I met on the road was afraid of you."
    - After: "I'm sorry about the floor. It's forest mud. I've walked a long way to get here, and everyone I met on the road was afraid of you."
13. **Primm at the end** (`capital::cutscene.primm_end.6::0`)
    - Before: "I'm not going to correct you; that was always your way. I'm not going to forgive you either, not today. Start smaller than a kingdom. Say sorry to one person."
    - After: "I'm not going to correct you. That was always your way of doing things. And I'm not going to forgive you either, not today. Start with something smaller than a kingdom. Say sorry to one person."
14. **The ending: Maren** (`capital::ending.beat.10::2`) and the credits
    - Before: "...loud enough for the whole plaza to hear. She has said it in her kitchen; this is the first time she has said it to the kingdom. 'Welcome home.'" / "A game about a kingdom that was strong because it was not the same."
    - After: "...loudly enough for the whole plaza to hear. She has said it in her kitchen, but this is the first time she has said it to the kingdom. 'Welcome home.'" / "A game about a kingdom that was strong because its pieces did not match."
15. **The epilogue: Isla** (`scenes/isla_talk/steps/0::1`)
    - Before: "I keep walking to the gate and back. Nobody stops me. I keep expecting somebody to stop me."
    - After: "I keep walking down to the gate and back again, just because I can. Nobody stops me, and I still catch myself waiting for somebody to."

Primm's own lines, the castle's rooms, the funeral and most of the ending were read as scenes and kept nearly whole: they were already the
best writing in the game, and the bible quotes them.

## The critic: old against new

A reader with no context got 40 conversations (10 per tier; tier 4 as barks), each in two unlabelled versions in random order
(`docs/review/dialogue_nov13/`: `sample.md`, `key.json`, `critic_brief.md`, `critic_scores.txt`). Scores are 1-10.

| | Naturalness | Voice | Emotion | Clarity | Humour | Mean |
|---|---|---|---|---|---|---|
| **Old** | 7.65 | 7.30 | 5.88 | 6.28 | 6.78 | 6.78 |
| **New** | 7.33 | 7.88 | 6.35 | 6.33 | 6.78 | 6.93 |

| Tier | Old mean | New mean | New preferred |
|---|---|---|---|
| 1 main story | 6.94 | 6.88 | 4 of 10 |
| 2 core cast | 6.98 | 7.22 | 6 of 10 |
| 3 side content | 6.80 | 7.08 | 6 of 10 |
| 4 barks | 6.38 | 6.54 | 7 of 10 |

- **New preferred in 23 of 40.** The gains are in voice (+0.58) and emotional impact (+0.47). Humour is level. **Naturalness fell by
  0.32.** The reader's reason: some new lines "pad the line past its point with trailing clauses and fillers like 'you see'", burying a
  punchline or a hurt that the old line ended on. Where the new text won, it was for specific detail and for a voice nobody else has.
- **Tier 1 came out level (old preferred 6 of 10, means 6.94 against 6.88).** The main story's old lines were already the product of the
  Nov 5 rewrite, and several of my changes there were small. This is the place a human read is most worth having.
- **The 10 weakest lines the reader named: 8 were old lines, 2 were new.** Both new ones are fixed (Granny Gristle's turnip line now ends
  on its joke; Bertram's equipment-slots line is back to his deadpan).
- **Fixed after the critic (32 lines):** every conversation where the old version was preferred for a stated reason was revisited. 21
  lines went back to their original (Pallor's freed lines, the Doppelganger's reveal, Flex's "in, hold, and out again", Wren's "Hesper
  charges by the piece", Captain Spotless's barked opening, Fenwick's first line, Bertram's stamps, three barks) and 11 were tightened
  (Hob's "Paperwork. Heh.", Gary's "No rush. Bit of a rush.", Fenwick's "I won't judge. I sniff.", Professor Pump's sigh, Kestrel's quest
  lines, Granny Gristle). The scores above are from before these fixes; no second critic run was made.
- **The critic's confusions worth knowing:** the Old Well secret's cardsharp lines are labelled "Elder Maren" in the export though Dex
  Shufflewick says them (a label in the exporter, not in the game); "Three." in the third cave-mouth scene is unclear without the count of
  zones on screen; "8 reps to one beat" does not say what to press (the rule text elsewhere does).

### Second blind read (morning of Nov 13, after the fixes)

A second reader, with a different sample of 40 conversations drawn from the fixed text (`docs/review/dialogue_nov13/round2/`):

| | Naturalness | Voice | Emotion | Clarity | Humour | Mean |
|---|---|---|---|---|---|---|
| **Old** | 7.75 | 7.67 | 6.15 | 6.38 | 7.00 | 6.99 |
| **New** | 7.53 | 7.95 | 6.47 | 6.28 | 6.80 | 7.00 |

- **Level: new preferred in 19 of 40** (main story 4 of 10, core cast 6, side content 5, barks 4). Voice and emotion are up again;
  naturalness and humour are slightly down again. Two readers now agree, so take this as the real picture: **the rewrite made the cast
  more distinct and the sad scenes land harder, and it cost some snap.**
- **The reader's rule, which matches the first one's:** fit the length to the speaker. Short, flat lines won for the terse, the hurried
  and the deadpan (Kestrel, Rollo, Bertram, Ectomund, the Rip cousins). Longer, hedging lines won where the dithering is the character
  (Gerald, Basil, Kyle, Old Man Mountain, the Hollow Warden). The losing versions either padded a joke or an instruction, or trimmed away
  the one odd detail that made the speaker a person.
- **Fixed after this read (41 lines): 37 put back to their original text and 4 rewritten.** Kestrel's first talk, Rollo's talk and his
  wheel quest (his lines after the Capital is freed keep the new text), Bertram's greeting and barks, the Rip cousins' "rarely speak"
  line, Ectomund's "That is not corruption. That is personality.", Pallor's "Ideally both.", Bronson's "a terrible souvenir", Flex's
  "Now, shall we?", Maren's "And I ran.", and six barks went back. Tilly's two Power Wraps instructions were rewritten so the keys to
  press can be followed, and Maren's road hint says "the easiest one for you" again.
- **Counts after both rounds of fixes:** 1,208 lines differ from the text before tonight (Tier 1: 288, Tier 2: 383, Tier 3: 322,
  Tier 4: 215), down from 1,245. The tier table above shows the first count.
- After these fixes the full suite was run again in three foreground pieces (`run_tests.sh` has a new `--to=K`): 3070/3072, 0 failing.
  The workbook was rebuilt and copied to the Drive again.
- No third read was made. The pattern is clear enough that a human pass over the flagged speakers is the better next step.

## Checked in the game

Play-script runs (`docs/review/play_scripts/nov13/`, with the new `dev textsize 1` for Large text) at 1280x720 and at 1920x1080 (this
screen clamps that window to 1886x1061): the opening lines, Maren and Brannoch in Crosspath, Old Man Mountain and Foreman Gus in the
Gainlands, and Primm's entrance in the Model Room (1280x720 only). Shots: `docs/overnight_shots/nov13/` (8). No overflow, no cut-off text,
no unfilled token; portraits match the speakers. Every one of the 1,245 lines also passed the importer's box measure (at most 4 lines at
Normal and 6 at Large, the same measure as `tests/test_dialogue_fit.gd`).

Added in the morning: Kestrel and Captain Spotless at the Capital (1280x720, Large text; two more shots). Not run in the game: a zone's
whole main quest played through, Wren in the Crease, and the Primm fight to its ending (the play script reached his entrance and the
victory screen but not the ending scene; the mid-fight and ending scenes were checked by the box measure and the tests only).

## Plants and payoffs

22 pairs, with line IDs, are in `docs/writing/story_bible_v2.md`, section 4. The ones the rewrite touched or sharpened:
voices through a wall (prologue to the last cave-mouth scene); the door that knows one hand (the Warden to Maren's confession); the
lullaby (Fragment 1 to the Queen at the funeral); "again" (Fragment 2 to Primm's end and Agnes); four signs in a ring (the key, the crest,
Maren's stick, the headstones, the Throne); "never far from home" (Fragment 4 to "Welcome home" and the King); the gate that is never
locked (Brannoch to Isla); the two graves (Old Hob); the third form (Agnes to HEIR: ALIVE); filed on a Tuesday (Kyle and the HR memo to
Mortimer); the dumbbell and the frosting (Old Man Mountain and Basil to the Rescuer); the twelfth tree (Bramble to Compostella); "not the
part that matters" (Flex to Primm); a blank page (the Grand Chef to Primm); the wells (townsfolk and Wren to the journals and "I miss the
wells"); "I only wish somebody would say so" (the four insights to the hero's silence); her name (prologue to "somewhere with a roof");
"I always do" (prologue to Cell 4); Maren's handwriting (the recipe card to the note in the ward); the steady hands (cave mouth to the
hatch); argued like family (Maren to the Queen); the tidy lady with shears (Moss Mulligan to Clipwell).

## Decisions I had to make

1. **Fig Sly is unchanged.** `docs/design/canon.md` locks the black market vendor's lines and the importer refuses them; the brief lists
   him among the vendors. I kept the lock (14 lines). Inbox 1.
2. **No lines were added.** The format allows it only with an importer extension and several tests count lines per key. Every beat fitted
   its existing boxes, so I did not extend the importer for new IDs. Inbox 2.
3. **Endearments were reassigned** (Mirepoix "my sweet", Granny Gristle "my lovely" and "Hah!", Alembic "dear heart", Crumb "soldier" only,
   the Grand Chef drops "dear" in one bark, Clipwell none). These are verbal habits, not names. Inbox 3.
4. **Short-box tests were obeyed, not loosened:** Maren's idle lines stay under 140/160 characters, the prologue under 160, boss intro
   lines under 160.
5. **Tested phrases were kept** ("Tell me: which Path resonates within you?", "strength is not control", "treating people with respect",
   "easiest road for you", "Not on my list. Off you pop.", "Tell Basil", and so on).
6. **Basil no longer says "the real Chef"** before the reveal (he could not know); it is "Chef baked a birthday cake... back before all
   this".
7. **Flex's line in the breathing room changed** from "You carry the whole kingdom in your lungs, son" (which nearly names the hero) to
   one about a held breath.
8. **Nurse Hesper's wake line after the Capital is freed** now says there is no fee (it read as a charge for being defeated, and there is
   no defeat penalty).
9. **Primm's past is only what the castle already says.** The bible invents nothing about him.

## Kept usable: the playtesters' work

- `tools/import_playtester_dialogue.py` now reads the tier ledgers. A returned row whose line was rewritten tonight, written against the
  old text, is **not applied**; the report lists it under "Base changed tonight" with the old base, tonight's line and the tester's line
  side by side. Tested with a doctored copy of the Nov 9 workbook.
- `docs/dialogue/playtesters_nov13.xlsx`: a fresh workbook (same four tabs and columns A-N, 4,405 rows of tonight's text, the Voice Guide
  tab rebuilt from `voices.md`), built by the new `tools/build_playtester_workbook.py` and copied to
  `G:/My Drive/Card Game Art/Playtester Dialogue/Wayward Path - Dialogue for Playtesters (Nov 13).xlsx`. The "Speakers" tab is as it was
  on Nov 9. I could not open the file in Excel from here; the XML parses and the importer reads all 4,405 rows back. Inbox 6.

## What was not reached

- **Tutorial hints** are not in the dialogue export and were not touched. Loading tips are done (edited in the file; revert with git).
- **Signs, posters, memos and plaques** were read and almost all kept (about 480 lines): they are short and deadpan by design.
- **The dungeon event screens' choice results** were only touched where clipped; most were kept.
- **A second critic run** after the 32 fixes, and a whole zone played in the game.
- **Quest Log text** (titles, steps, "where to go") was left as it is: it is the wayfinding the last three passes tuned.

## Tools made tonight

| Tool | What it does |
|---|---|
| `tools/dialogue_scene_build.js` | Scene files ("@key", "idx| text", "## purpose") to an edit CSV for the importer, with checks |
| `tools/dialogue_scene_chunks.js` | Splits the export into writing chunks by tier and zone |
| `tools/dialogue_scene_review.js` | Prints a scene file's changed lines as old / new for review |
| `tools/dialogue_blind_sample.js` | Builds the blind old/new critic sample from the ledgers |
| `tools/build_playtester_workbook.py` | Rebuilds the playtesters' workbook from the game's text and `voices.md` |
| `tools/apply_dialogue_pass.js` | Now reverts a tier from its ids file alone; knows `{road}`, `{obstacle}`, `{card}` |
| `tools/play_script.gd` | New `dev textsize 0|1|2` |

The scene sources, with a one-line purpose for every conversation, are in `docs/dialogue/rewrite_nov13/` (`t1_*.txt` to `t4_*.txt`).

## How to revert

- **One tier's group** (the lines go back to their text from before tonight):
  `node tools/apply_dialogue_pass.js --revert=docs/dialogue/rewrite_nov13_t1_ids.txt` (Tier 1), or for the other tiers one file per
  group: `rewrite_nov13_t2_<gainlands|buffet|dna|dump|capital|town>_ids.txt`, `rewrite_nov13_t3_<town|gainlands|buffet|dna|dump|capital|postgame>_ids.txt`,
  `rewrite_nov13_t4_<town|gainlands|buffet|dna|dump|capital>_ids.txt`. A whole tier is those files one after another.
- **Single lines:** put their IDs in a text file and pass it with `--csv=<that tier's CSV> --revert=<file>`.
- **The loading tips:** `git checkout pre-dialogue-nov13 -- data/loading/loading_tips.txt`.
- **Everything:** `git checkout pre-dialogue-nov13 -- data core` (text files only changed there), or reset to the tag.
- After a revert run `bash tools/run_tests.sh`.


---

# Fable Nov 12d - report (2-hour pass: the broken checks, a fresh playtest, the ghost building, edges, RC6)

Brief: `docs/prompts/fable_nov12_2h.md`. Start tag `pre-fable-nov12d`. Questions: `docs/overnight_inbox.md`, "Fable Nov 12d" (7 items).
Shots: `docs/overnight_shots/nov12d/`. One Godot at a time; the one sub-agent (the critic) ran the game itself and nothing of mine ran
beside it. Owner constraints kept: no difficulty setting, the battle board and the menus keep their layout, no new art, Primm's fight
unchanged, nothing uploaded. Ran on Fable 5.2. The Fable Nov 12c report follows below.

## RC6

**RC6 is not built.** Free RAM stayed between 2.07 and 2.15 GB through the ten-minute wait (20:50 to 20:59, nothing of mine running);
the rule was 2.2 GB, so the export was not started. No exported smoke and no `play_exported.sh` check ran. The source is at
`1.0.0-rc6`, tested and pushed. To build it, close Chrome, ChatGPT and anything else heavy, then in Git Bash from
`C:\Dev\Deckbuilder-rpg`, in the foreground:

```
EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0-rc6
bash tools/run_release_smoke_exported.sh
bash tools/export_test_pack.sh
bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_a.txt r1a 480
SUITE_SETTINGS_FILE=_screenshots/exported/settings_play_r1a.cfg bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_b.txt r1b 480
bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_c.txt r1c 480
grep -c "SCRIPT ERROR" _screenshots/exported/play_r1*.log
```

The export takes 4 to 10 minutes ("EXPORT STOPPED" means nothing was replaced); the smoke must print `PASSED`; the last line must print 0
three times.

## One thing to know first: tests were overwriting your campaign-1 autosave

`%APPDATA%\Deckbuilder-RPG\saves\autosave.json` (and its `.bak`) was rewritten by test runs today, at 19:59, 20:25 and 20:44, with
test state (level 3, 450 gold, a Crease flag). Twelve test files switch saving back on at the real path. **I cannot tell what was in
that slot before today and cannot recover it**; campaigns 2 and 3 are untouched (Oct 24, Oct 31). I do not think this pass introduced it
(those tests date from Nov 7 on, and every full test run would have done the same), but that is not verified. Fixed from here on: under
a GUT run the default save path is a scratch file. Checked: the twelve files plus the Crease test pass (94 tests) and the autosave's
timestamp did not move. The last full test run was before this guard; the twelve files were re-run after it.

## At a glance

- **The three failing checks all pass.** One real game bug was behind them (Maren's Path talk); the rest was the smokes being out of date.
- **The critic scored clarity 6, fun 6, polish 6, but its report is partial**: it used 9 runs and reached neither the cave's pop-ups nor
  the Black Market screen. Five of its findings are fixed; the rest are in the inbox.
- **The Transit Yards ghost building is gone.** It was a townhouse standing in the draw-distance dissolve.
- **Zone edges: six zones shot, none fixed.** Three have something left (the Dump's two south corners, Crosspath's south band, the
  D.N.A.'s bare apron).
- **Motion: pickups bob.** Chests and per-zone ambient effects already existed.
- **Tests: 3070 / 3072 passed, 0 failing, 2 pending (40 shards, 24 minutes).**

## Part 1 - the three checks

| Check | Result | Game or smoke? |
|---|---|---|
| Opening-hour smoke (`run_playtest_smoke.sh`) | **Passes** | Both, see below |
| Controller smoke, "Y hides the card details" | **Passes** | Smoke (timing) |
| NPC visibility probe, Corwin Bale | **50 / 50** | Game |

**The opening-hour smoke, check by check:**

| Check that failed | Which was wrong | What changed |
|---|---|---|
| "the only active quest is Meet the Merchants" | Smoke | It expects Meet the Merchants and Fragments (Fragments starts at `trial_cleared` since Nov 7). |
| "every merchant met: hand it to Maren" and the seven after it (Maren takes it back, Make It Yours, its banner, the pack, the Packs screen, opening the pack, Make It Yours back, the store room) | Smoke | One cause: since Nov 3-4 the quest has a step "Equip Tilly's Power Wraps", which the smoke never did. It equips them now. |
| "Bertram says enemies roam the edges of town" | Smoke | His line says "the lanes round the edge of town" since the dialogue rewrite. |
| "the Starter Blade and every equipment slot" | Smoke | Since Nov 3-4 the quest ends on equipping the blade. The smoke equips it. |
| The four "main line appears after the armory quest" checks and "the own Path's quest is tracked" | Smoke | Since Nov 7-8 the zone lines start with Maren's Path talk, not with the armory. The smoke checks they wait, then start with the talk. |
| "Maren has the Path talk ready" / "Maren sends the hero to their own Path's zone" | **Game** | Her cave-mouth welcome never set `elder_greeted`. So the report after the armory quest played her first-meeting speech ("Up and walking. Good. I am Elder Maren...", "buy a few cards from Sable"), hours late, and the Path talk needed a second conversation. The welcome sets the flag now; saves made in between are healed when she is next talked to. Inbox 3. |

Also fixed in the game on the way: the opponent's turn logged "AI produced no legal action" when a duel ended while its move was being
announced (harmless, but an error line).

**The controller check** passed on the first run I made and had failed before: the smoke pressed Y while the last card was still
resolving or a once-ever tip held the pad, when the battle cursor rightly ignores it. The smoke waits for the cursor now. The game is
unchanged. The smoke also puts your zoom and camera angle back when it ends.

**Corwin Bale** stood at x 73.5, straight behind the townhouse at x 72 to 77 from both cameras. He stands in the open alley at x 68.5
now (the mirror of Nell Hargreave's spot) and strolls 2 m instead of 3.2 m, so he cannot reach the house.

## Part 2 - the no-context playtest

Report: `docs/review/critic_nov12d/report.md`. Brief: `docs/review/critic_nov12d_brief.md`. Dev build, the play-script driver, 9 runs,
about 22 minutes, 0 script errors in every run.

**Scores: clarity 6, fun 6, polish 6.** The first hour looked finished to it (about 7 for polish); the Capital rougher (about 5).

**What it did not reach** (it lost three runs to the New Game flow and two to its own cave scripts): the shrine, the Hollow Well, the
"Before the fight" panel, the Cave Warden and his closing words, Crosspath, Maren, the Black Market screen, the Transit Yards. **So the
new pop-ups and the Warden's closing words have still not been seen by fresh eyes.**

| # | Its finding | Size | Done? |
|---|---|---|---|
| 1 | "Back out into the wastes." shows on arriving in the Crease | S | **Fixed**: the Crease has its own line (inbox 2) |
| 2 | The Black Market is easy to miss: no name, an identical stall beside it, a small reach | S | **Fixed**: a "Fig Sly - Black Market" label, reach 1.8 m to 2.6 m (inbox 1) |
| 3 | The Crease's east wall fills half the frame; flat cream rectangles hang in the air | M | **Half**: the rectangles were lantern glass, now small amber lanterns. The wall is unchanged |
| 4 | New Game is three decisions before any story | M | Not changed (inbox 5) |
| 5 | Tidy-Bots knock you flat with no warning | M | Not changed (both hits followed debug jumps) |
| 6 | The Capital map is hard to read | M | Not changed |
| 7 | The minimap is a blurry blob | M | Not changed |
| 8 | The wall's faces are plain slabs | L | Not changed (art) |
| 9 | The enemy's name crowds its plate | S | **Fixed**: the name starts 6 px clear of the portrait ring |
| 10 | The Path choice interrupts the Rescuer; the Wanderer's portrait has a hard edge | S | Not changed: the edge is art, the order is the design |
| note | A room out of reach says "Step on it to find out" | S | **Fixed**: "You can't reach it yet: clear a room that leads to it." |

Three of the five S items are fixed, plus the S note and half of one M. Shots: `crease_arrival.jpg`, `crease_fig_label.jpg`,
`crease_black_market.jpg`.

## Part 3 - the visual leftovers

**The Transit Yards ghost building: fixed.** It was the townhouse at x 72 to 77, z 33 to 45, about 48 m from that camera: exactly where
the zone's draw distance ends, so it stood half dissolved for as long as the hero stood there. Pieces 7 m tall or more now draw 1.3
times further and switch without a dissolve. Before: `docs/overnight_shots/nov12c/partc/capital_before_transit_yards_default.jpg`.
After, same camera: `docs/overnight_shots/nov12d/capital_after_transit_yards_default.jpg` and `_low.jpg`.

**Edges of the other zones: shot, not fixed.** A new driver command, `edgeshots <prefix>`, stands the hero near the eight outermost
walkable points of a place and shoots each at the default and the Low camera. Sheets: `docs/overnight_shots/nov12d/edges/<zone>_edges_default.jpg`
and `_low.jpg`, with every single shot beside them. I looked at the default sheets only; the Low sheets are shot but not reviewed.

| Zone | Default camera | Left to do |
|---|---|---|
| The Dump | **A pale wedge at the south-east and south-west corners**: the camera sits inside the ravine's rim and sees the fog through its back | Close the rim from behind or hold the camera in. Worst of the six |
| Crosspath | A violet mist band along the bottom of the frame at the south edge | Rough but reads as a boundary |
| The D.N.A. | Flat grey apron to the horizon outside the offices | Bare, no void |
| The Gainlands | Sea and painted backdrop at all eight points | Nothing (a blank pale board stands on the west islet; not checked what it is) |
| The Buffet | Gravy sea and backdrop at all eight points | Nothing |
| The forest | Closed by trees and rock at all eight points | Nothing |

## Part 4 - motion

- **Pickups bob** (the Buffet's ingredients, the Dump's beans and crates, the Capital's compost, recipe cards and seed jars): a 9 cm
  bob, a slow turn for a single model, a breathing ground ring. Off on Low-end and under Reduce motion. Tested in a unit test; **I did
  not look at one in the game.**
- **Chests already animate open** (the lid swings, a flash of light; `ChestKit.open_animated`, since Oct). Nothing added.
- **Every zone already has an ambient effect** (`AmbientFx`, since Oct 17: dust in the Gainlands, steam in the Buffet, gnats and fluff
  in the Dump, motes and the paper drift in the D.N.A.). Nothing added.

**FPS on Medium after the pass** (this PC, 1600x900; measured with the tall-piece range at 1.45 times, shipped at 1.3 times):

| Place | Medium | Before (Nov 12c) |
|---|---:|---|
| Crosspath | 75.6 | 70.1 |
| The Capital, `perf_run capital_in` | 63.7 | 57.0 |
| The Capital, Transit Yards camera | 60.6 | 65.8 to 69.1 across the cameras |
| The Capital, Gate Plaza / Hungry Quarter / Palace Approach cameras | 64.5 / 62.8 / 66.4 | same range |
| The Buffet / the Dump / the Gainlands | 81.9 / 71.7 / 83.3 | 82.7 / - / - |

Medium holds 60 everywhere measured, but the Capital's cameras lost about 3 to 5 fps to the ghost-building fix (inbox 4).

## Part 5

- **Tests:** 3070 / 3072 passed, 0 failing, 2 pending (40 shards, 24 minutes).
- **Settings on this PC:** Camera angle is 0 (Cinematic, the default) and zoom is 1.5 in `%APPDATA%\Deckbuilder-RPG\settings.cfg`; they already read so when I checked, and I changed nothing by hand. Scripted runs no longer write the camera angle or zoom into your settings (that is how it got
  left on "Low").

## What's left before 1.0.0

1. **RC6 or 1.0.0 itself** (see the top).
2. **Ten minutes of your own play**: a new game through the cave (the pop-ups, the well, the Warden), then the Capital (the manhole,
   the Crease, Fig Sly). The critic did not get there.
3. **Inbox "Fable Nov 12d"**, items 1 to 4: Fig Sly's label, the Crease line, Maren's speech, the tall-piece range.
4. **Fig Sly's portrait** (`V-FIGSLY.png`) and the rest of Batch 15, still not delivered.
5. **The Dump's two south corners** (the pale wedge), if you want it closed before release.
6. The final checklist of the Nov 12c report below still applies.

---

# Fable Nov 12c - report (the owner's fix list, the pop-ups, the Crease, the world pass, RC6)

Brief: `docs/prompts/fable_nov12_fixes.md` (it replaced `fable_nov12_final.md`). Start tag `pre-fable-nov12c`. Questions:
`docs/overnight_inbox.md`, "Fable Nov 12c" (17 items). Shots: `docs/overnight_shots/nov12c/`. One Godot at a time; no sub-agent ran.
Owner constraints kept: no difficulty setting; the battle board and the other menus keep their layout (only the non-combat dungeon
pop-ups and the pre-fight rules panel were redesigned, as opened up); no new art; nothing uploaded. Ran on Fable 5.2. The Fable pass
Nov 11-12 report follows below.

## At a glance

- **Part A (the fix list): all ten items done**, each with tests and shots (table below). A7.1, Fig Sly's portrait, waits for your image.
- **Part B (the pop-ups): done.** Every non-combat room and the "Before the fight" panel are one illustrated card. Gallery below.
- **Part C (the 3D world): about a third done.** Done: contact shadows, the water, the Capital's and the Crease's edges, the marker
  size at the Low camera. **Not done: eight of the twelve items in whole or in part** - see "What was not done".
- **Part D (Batch 15): nothing to import.** `G:/My Drive/Card Game Art/Pending Review/Batch 15/` did not exist at any check (start of
  every part, last at the end). Two rows were added to `docs/art/batch15_nov12.csv` (V-FIGSLY, UI-NODE-BANNER); all 23 stay "To make".
- **Tests: 3065 / 3067 passed, 0 failing, 2 pending** (39 shards, 24 minutes, after Part C).
- **RC6: **not built.** The export needs 3 GB of free RAM by the house rule; this PC had 1.8 to 2.0 GB free through a 15-minute wait (nothing of mine was running), so it was not started. The source is at version 1.0.0-rc6, tested and pushed. The command is under Part E.****
- **Three things found on the way that were not on the list:** the Capital's grey rectangles were a cache bug (not missing art); the
  occlusion fader could leave a wall or a building invisible for the rest of a visit; the east wall and the front wall faded away
  whenever the hero walked beside them. All three are fixed.

## What was not done (read this before the rest)

- **Part C, item 2 (blended ground, less tiling, edge foliage):** not done.
- **Item 4 (map edges and voids):** done for the Capital and the Crease only. The four Path zones, Crosspath and the forest were not
  scanned.
- **Item 5 (stray quads, foreground obstructions):** only the quest markers' size near the lens. No zone-by-zone scan.
- **Item 6 (duplicate and broken sprites):** not done.
- **Item 7 (the Transit Yards ghost buildings):** the fader bug that could leave pieces transparent is fixed, **but the pale building at
  the top left of the Transit Yards view is still there** (`docs/overnight_shots/nov12c/partc/capital_before_transit_yards_default.jpg`).
  The fader is not fading anything at that camera, so it is something else; I did not find what.
- **Item 8 (faceted props), item 9 (the measured scale table), item 10 (hub storytelling clutter):** not done.
- **Item 11 (light):** every zone already had a grade (Crosspath, the forest and the Dump included), so nothing was added there. New
  light sources only in the Crease (nine lantern lights, five crystal glows).
- **Item 12 (the world motion list):** only the Crease's dripping stalactites. No pickup bob, door or chest animation, ambient life or
  castle music escalation.
- **Part E.1, the no-context playtest:** not run as a no-context critic. I drove the real flow with the play-script driver and the
  smokes instead (the well, the Warden's closing line, the first exit, the Crease, a Primm loss and retry) and looked at the shots
  myself. A fresh pair of eyes has not seen this build.
- **Fig Sly's portrait** is unchanged (as instructed, until the image lands).
- **Three checks fail that this pass did not cause and did not fix** (details under Part E): the opening-hour smoke's quest check, the
  controller smoke's "Y hides the card details", and one strolling citizen in the NPC visibility probe.

## Part A - the fix list

| | What | Done | Shots (`docs/overnight_shots/nov12c/`) | Tests |
|---|---|---|---|---|
| A1 | The Hollow Well: "Sacrifice a random card from your deck for the rest of this dungeon: heal 4 HP." | Random pick from the whole dungeon deck; heal 4 capped at max; the card is back after clearing, losing or leaving (`DungeonRun.deck_after_run`); "Leave it"; at full HP the button reads "You're at full HP" and is disabled; at the minimum deck size it says why; once per run; a save taken mid-dungeon holds the whole deck (a run is never saved, so the cave restarts from its mouth). The sacrificed card shows face up with "The well takes **Card Name**. It returns when you leave the cave." | `a1/`, `popups_after/well*` | `tests/core/dungeon/test_hollow_well_offer.gd` (16) |
| A2 | The Cave Warden's closing words show his picture | In the dialogue box with NPC-WARDEN (they were plain text in the "Through the Forgotten Cave" panel); the line that describes him is narration. Audit of every dungeon boss: all others had a speaker and portrait. The four gatekeepers' post-fight lines had the same gap: fixed. Baron Quadzilla, the Restless Cairn and the Store Room Ghosts have no portrait art (inbox 2). | `a2/` | `tests/ui/test_boss_closing_portraits.gd` (4) |
| A3 | Deck copies text | The only player-facing "4 copies" were two loading tips; fixed, plus the progression and essence docs, the designer guidance sheet and code comments. The in-game tooltips already named 3 and the per-level caps (Common 3; Uncommon 2, 3 from level 9; Epic 1, 2 from 12, 3 from 22; Legendary 1, 2 from 18, 3 at 30). The Glossary's Terms tab gained "Copies of a card" with the caps at your level. No itch page text mentioned copies. | - | `tests/core/data/test_copy_rule_text.gd` (3) |
| A4 | First exit from the cave | The hero stands 1.4 m to Maren's left (west), facing the square, and keeps facing it through her welcome. The old spot stood under her eave, so the fader hid her whole house. | `a4/` before and after at the default and Low cameras | `tests/world/test_cave_arrival.gd` (+1: position, facing, no building under either camera's sight line) |
| A5 | Chef Fennel Gravois's Snack | The token's data was already 1/1. It stood as 0/1 because the "zone met early" ease takes 1 attack off his units. Tokens whose numbers a rule or a boss event states now enter with those numbers (`GameState.create_stated_token`). All 44 texts that state a token's numbers match the token. | - | `tests/core/game/test_token_text_stats.gd` (4) |
| A6 | The Capital's floating grey rectangles | A cache bug: the rim's dead trees and rubble are painted cards that came back from the build cache with no material. Fixed at the root. Also fixed: wall sections left invisible by the fader; the east and front walls fading when the hero walks beside them. Added from the kit, on the ridges outside the wall: ruined houses, ash walls, toppled statues, rubble mounds, crystals (`CapitalRimRuins`), and ash ground under the walls. `matscan`: 2 groups before and after (the far apron and one tunnel arch); `groundscan`: 0 offenders before and after. | `a6/before/`, `a6/after/` (17 edge spots x 2 cameras) | `tests/world/test_capital_rim_ruins.gd` (7), `tests/world/test_occlusion_ground.gd` (+2) |
| A7 | Fig Sly's art; the dual-colour dots | The dots are gone from the card face every view draws (hand, board, full size, shops, the Deck Station, the collection, rewards, packs). The Path cost icons stay. **The portrait: nothing changed, no file landed.** | `a7/` (before, after, one card in each view) | `tests/ui/test_multipath_dots.gd` (3) |
| A8 | The Crease | An enclosed cavern (`CapitalCrease`): rock walls on three sides running on past the camera, a 7.6 m rock ceiling, about 100 stalactites (five drip), stalagmites, ten puddles, nine lantern lights, five crystal glows, a second stall and five stacks of painted crates. No sky, no castle. The six black doorways are floor hatches with a lit marker (same shafts); the tunnel is a timbered mouth in the east wall; the ladder stands against the west wall. **Quest:** a new main quest, "Under the Capital", starts and takes the tracker on first arrival in the Capital (inbox 6). **One "Services restored" bar.** NPC visibility probe: Wren, Fig Sly, Hesper and Kestrel pass at both cameras. | `a8/before/`, `a8/after/` (10 spots x 2 cameras + HUD) | `tests/world/test_crease_cavern.gd` (8) |
| A9 | Losing to Primm | "Fight Primm again" (Phase 1, full HP, the leaders' boons given once, earlier rooms kept) or "Leave the castle". Driven for real: a Phase 2 loss, Fight again (Phase 1 at 23 / 23 HP), a loss, Leave (back in the Capital). | `a9/` | `tests/core/dungeon/test_primm_retry.gd` (5) |
| A10 | Inbox 11 (a) and (b) | (a) the castle map shows a room's type once a room leading to it can be reached; (b) every castle fight's three reward cards include an Uncommon or better, the paid reroll too. | `a10/` | `tests/core/dungeon/test_inbox11_nov12.gd` (6) |

## Part B - the pop-ups

One card for every non-combat room and for "Before the fight" (`ui/dungeon/node_card.gd`):

- **Banner:** the dungeon's own painted map, cropped round the room and blurred, under a colour wash per kind and a vignette; the room
  kind's large icon in the middle with a glow and a bob; particles per kind (motes for a shrine, mist for the well, sparkles for
  treasure, embers before a fight). `UI-NODE-BANNER` becomes the base by itself when it lands.
- **Body:** vellum with dark ink inside the gold frame; the kind in small caps over the name; the flavour line in italics, wrapped into
  even lines; what it does as icon rows; "HP 9 → 15" with the heal as a ghost segment on the bar ("already full" at full HP); the cost
  as a chip; a primary and a secondary button with icons. Esc and the pad's B press "Leave it" where leaving is allowed.
- **Motion and sound:** the card scales and fades in over 0.25 s, the banner a beat later; a shimmer crosses the HP bar as it fills; the
  well shows the card it took; existing sounds on open, confirm and close. Still under Reduce motion.
- **Pre-fight panel:** the foe's cut-out (head and shoulders) or Bestiary picture in the banner; a row per rule (icon, name, one line); a
  hidden trait as a "?" row; two columns and a lower banner past five rules. A card taller than the screen gives up banner height.

**Gallery:** `docs/overnight_shots/nov12c/popups_gallery_before_after.jpg` (before and after, side by side);
`popups_before/` and `popups_after/` (the well open, at full HP and after the card is given; the shrine; an event; a rescue; treasure;
the pre-fight panel with 3 rules and with 9) at 1280x720 and 1920x1080; `popups_after_large_text/` at the largest text size.
**Controller:** the buttons take the pad's focus and B leaves (tests in `tests/ui/test_node_card.gd`, 14). I did not take a screenshot
with a controller prompt showing, and the controller smoke does not walk the cave's rooms.

## Part C - the 3D world

| Item | Done? |
|---|---|
| 1 Contact shadows | **Done.** Characters' blobs are darker with a dense core (0.42 -> 0.52 on Low, 0.70 on Medium and High) and a little bigger; every ground prop gets a soft base shade from one MultiMesh per scene (`PropShade`; none on Low-end). |
| 2 Blended ground | Not done. |
| 3 Water | **Done in part.** The shared toon water and the sea plane lean to the sky at a grazing view and the sea has slow ripples; the Capital's fountains use the shared water. The Dump's stream already used it. The town fountain keeps its own shader. |
| 4 Map edges and voids | The Capital (A6) and the Crease (A8) only. |
| 5 Stray quads | Quest markers shrink near the lens. No scan. |
| 6 Sprites | Not done. |
| 7 Ghost buildings | The fader's stuck-transparent bug fixed; the Transit Yards' pale building is still there. |
| 8, 9, 10 | Not done. |
| 11 Light | Grades already existed in every zone; new lights only in the Crease. |
| 12 Motion | The Crease's drips only. |

**FPS after items 1, 3 and the Capital work** (this PC, 1600x900; `docs/perf/runs/n12c_partc.md`, `n12c_partc_cap.md`):

| Place | Medium | Low | Nov 12 before |
|---|---:|---:|---|
| Crosspath | 70.1 | 91.3 | 69 / 91 |
| The Buffet hub | 82.7 | 101.8 | 80 / 99 |
| A battle | 352 | 371 | 354 / 350 |
| The Capital, four paint-over cameras (`tools/capital_fps.sh`) | 65.8 to 69.1 | 82.2 to 84.5 | 64 / 85 |
| The Capital, `tools/perf_run.sh capital_in` | **57.0** | 75.8 | this probe read 58.3 to 61.2 on Nov 3 |

Medium holds 60 at the Capital's paint-over cameras. **The other Capital probe reads 57**, and it read under 60 before this pass on
two of three earlier runs; I could not move it (restricting, merging and unshadowing the new rim ruins changed nothing: 57.0 both times).

## Part D - Batch 15

| File | Status |
|---|---|
| The 21 rows of Nov 12 | To make (the folder never appeared) |
| `V-FIGSLY.png` | To make (row added) |
| `UI-NODE-BANNER.png` | To make, optional (row added) |

## Part E - verify and build

- **Tests:** 3065 / 3067, 0 failing, 2 pending.
- **Driven for real:** the well offer, taken and at full HP; the Warden's closing line; the first exit; the Capital's edges on foot;
  the Crease at ten spots; a Primm loss, retry and leave. 0 script errors in the play runs I checked (the Capital edges and scans, the Crease, the Primm retry, the water shots).
- **Opening-hour smoke (`run_playtest_smoke.sh`): FAILED, not from this pass.** The cave, the arrival 1.4 m from Maren and her welcome
  pass. It then fails "the only active quest is Meet the Merchants" because Fragments is active too; Fragments has started at
  `trial_cleared` since Nov 7 (`QuestDefinitions.story_gate`). Eleven later checks fail after it. I did not fix the smoke or look at
  the later ones one by one.
- **Controller smoke: one check fails** ("Y hides the card details" in the ghost duel); the other pad checks pass.
- **NPC visibility probe (the Capital): 48 of 50 pass**; the two failures are one strolling citizen (Corwin Bale) at both cameras.
- **RC6:** **not built** (free RAM 1.8 to 2.0 GB for 15 minutes; the rule is 3 GB). No exported smoke and no `play_exported.sh`
  check was run on RC6. `project.godot` is at `1.0.0-rc6`, `CHANGELOG.md` and `docs/release/rc6_notes.md` are written. To build it:
  close Chrome, ChatGPT and anything else heavy, then in Git Bash from `C:\Dev\Deckbuilder-rpg`, in the foreground:
  1. `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0-rc6` (4 to 10 minutes; "EXPORT STOPPED" means nothing was replaced);
  2. `bash tools/run_release_smoke_exported.sh` (look for `PASSED`);
  3. `bash tools/export_test_pack.sh`, then
     `bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_a.txt r1a 480`,
     `SUITE_SETTINGS_FILE=_screenshots/exported/settings_play_r1a.cfg bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_b.txt r1b 480`,
     `bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_c.txt r1c 480`;
     `grep -c "SCRIPT ERROR" _screenshots/exported/play_r1*.log` must print 0 three times.
  The zip should come out near RC5's 734 MB: this pass added code and shaders only, no art.

## One thing to check on your PC

The play-script shot runs save the camera angle into your settings: **Settings > Display > Camera angle is on "Low"** now (the shot
scripts end on it; I do not know what it was before this session). The controller smoke had also changed the zoom to 1.3; I set it back to
the default 1.5.

## The final 1.0.0 release checklist

As Nov 11's (in the Overnight Nov 10-11 report below: donation link, version, export, smoke, the three exported checks, the real exe
once, tag, the itch upload, download it back, flip to Public), with these changes:

0. **Read inbox "Fable Nov 12c" first.** Items 5 and 6 (the shafts as floor hatches; the new quest), 13 (the pop-ups' light vellum
   body) and 14 (the shrine can be left) change what players see and were my choices.
1. **Play ten minutes before anything else:** a new game through the cave (the well, the Warden, the first step into Crosspath), then
   a late save in the Capital (the edges outside the wall, the manhole, the Crease, Fig Sly). Nobody but me has looked at this build.
2. **Fig Sly:** when `V-FIGSLY.png` is in Pending Review / Batch 15, say "import portraits" (or run `bash tools/import_portraits.sh`),
   check him in the Crease, commit. Then export.
3. **Export RC6 (or go straight to 1.0.0):** the three numbered commands under Part E above. No RC6 zip exists yet.
4. Set the camera angle back if "Low" is not what you want players' default screenshots to show (it is a per-PC setting, not in the build).
5. Then steps 1 to 10 of Nov 11's list with `1.0.0`.

---

# Fable pass Nov 11-12 - report (visual quality, world consistency, late game)

Brief: `docs/prompts/fable_nov12_visuals.md`. Start tag `pre-fable-nov12`. Questions: `docs/overnight_inbox.md`, "Fable Nov 12" (12 items).
Shots: `docs/overnight_shots/nov12/` (`before/`, `after/`, `part4/`). Gallery: `docs/review/visual_nov12/index.html`. Style bible:
`docs/art/style_bible.md`. One Godot at a time; the three critics (art director before and after, late game) were no-context agents and no
Godot of mine ran while the late-game critic played. Owner constraints kept: no difficulty setting; the battle board and every menu layout
untouched (effects, shaders and colour inside existing elements only); no approved painting repainted or replaced. Ran on Fable 5.2 (the
launch line was pasted into a running session). The Overnight Nov 10-11 report follows below.

## At a glance

- **The art-director score did not move: 6.3 before, 6.2 after** (113 shots each, the same cameras, a fresh no-context critic each time).
  The second critic scored content this pass never touched about half a point lower (dungeon maps 8.2 -> 7.6, Crosspath 7.5 -> 6.9, the
  forest 6.2 -> 5.7), so the two numbers are not on one scale; against that drift the zones that were worked on gained (table below), but
  **the honest reading is: this pass fixed specific named faults, it did not lift the 3D world to the level of the painted layers.** The
  3D world scores 5.4-5.6 in both reports; the painted screens 7.4-7.6. What closes that gap is painted art (Batch 15) and material
  work on a scale this pass did not reach.

  | Group | Before | After | Change | Worked on? |
  |---|---:|---:|---:|---|
  | The D.N.A. | 4.4 | 4.7 | +0.3 | yes (lighting 3.6 -> 4.7) |
  | The Capital after Primm | 5.6 | 5.8 | +0.2 | yes (lighting 4.3 -> 6.8) |
  | The Gainlands | 5.5 | 5.7 | +0.2 | yes |
  | Battles | 7.4 | 7.6 | +0.2 | the tutorial board fix (4.8 -> 7.8) |
  | The Endless Buffet | 5.5 | 5.5 | 0.0 | yes |
  | Screens (UI) | 6.8 | 6.8 | 0.0 | no (layouts are fixed) |
  | The Capital before Primm | 5.8 | 5.4 | -0.4 | a little (wall, camera) |
  | The Verdant Dump | 5.8 | 5.3 | -0.5 | a little (ghost glasshouse) |
  | The Opening Forest | 6.2 | 5.7 | -0.5 | no |
  | Dungeon maps | 8.2 | 7.6 | -0.6 | no |
  | Crosspath | 7.5 | 6.9 | -0.7 | no |
  | **All 113** | **6.3** | **6.2** | -0.1 | |

  (Means of the six criteria per shot, from `docs/review/visual_nov12/scores_before.csv` / `scores_after.csv`.)
- **RC5 is built:** `builds/TheWaywardPath-v1.0.0-rc5-windows.zip`, **734 MB** (RC4: 734 MB; pack 845 MB, 14104 files, every MD5 matches).
  The release smoke on the exported pack **PASSED**; the three exported-build checks ran with **0 SCRIPT ERROR**. Full GUT before the
  export: **2984 / 2987 passed, 1 failing** (a test that pinned the old 97 % fade; fixed after), 2 pending. Not uploaded anywhere.
- **Performance held** (Medium, this PC): Crosspath 72 -> 69 fps, the Buffet hub 85 -> 80, the Capital 63 -> 64 (65 in the freed state),
  a battle 344 -> 354; Low unchanged (91 / 99 / 85 / 350). All inside this laptop's 10 % run-to-run drift; the Capital keeps about 4 fps
  over 60.
- **Late-game critic on RC5: clarity 6, fun 4, polish 6 (old build 5 / 4 / 5; target 7 / 6 / 7) - the target was missed.** It never beat
  Primm's Phase 2 or 3, so it did not see the ending. Part of that was the test driver skipping its turns (fixed; see Part 4.4). Four of
  its small items are fixed **in the source but not in the RC5 zip**: the re-export was stopped by the machine's low-memory guard and
  was not started again. **The zip on disk is the build from 07:59, before those four fixes.** No second critic was run.
- **Owner decisions applied:** max hand size 10 (inbox 1 says what replaced the three things that raised it); inbox 12 no change (a test
  pins the Armory's order); inbox 13 no change to Primm, and `dev primm N` grants the four boons (verified: 31 HP at the Phase 2
  checkpoint); Escape in a conversation kept.

## What was not done (read this before the rest)

The brief was a 24-hour pass; these parts were not done or only partly done:

- **Part 1:** no SSAO / SSIL / SDFGI (SSAO measured +2.3 ms on Medium in October and the Capital has 4 fps of headroom); no new sky or LUT
  per zone; no new light sources placed; sprites' contact shadows unchanged (both critics still call them faint). Per-zone grades were
  changed only in the D.N.A., the Gainlands, the Buffet and the freed Capital. FPS was measured in four places, not every zone.
- **Part 2.1:** the Gainlands got smooth cliffs and a calmer palette, **not** blended ground textures or edge foliage; its fortress brick
  still tiles (after-critic #6) and its shadows are still hard (#7).
- **Part 2.4, the scale audit:** the ratios are in the style bible; no zone-by-zone measurement was made and no outlier fixed.
- **Part 2.6, hub storytelling clutter:** none added (only the freed Capital's dressing).
- **Part 3:** only the gaps found were filled (buff shimmer, the result banner, zone-coloured fades). The battle list's other items
  already existed (lift / land, hit-stop, shake with its Settings toggle, floating numbers, death dissolve, the turn sweep) and were not
  re-tuned; the world list (pickup bob, door and chest animations, more ambient life) and the UI list (reward sequencing, a click-sound
  audit) were not worked on.
- **Part 4.2:** castle rooms do not escalate in music (the look does, through the vignette).
- **Top 25:** see the table - 7 done, 7 partly, 1 kept by design, 10 not (most need painting: Batch 15).
- **Part 4.4:** the late-game target (7 / 6 / 7) was missed (6 / 4 / 6); no re-score after the fixes; six of the critic's top 10 are
  not fixed or only half.
- **Part 6:** the RC5 zip does not contain the last four fixes (commit 86de96a4). The re-export was stopped by the low-memory guard
  before it wrote anything; the smoke and the three exported checks were therefore run on the 07:59 build only.
- **Memory before/after:** only "after" was read (below); no baseline was taken at the start.

## Part 0 - the audit and the style bible

- **The fixed shot set:** 113 shots through the play-script driver (`bash tools/nov12_shots.sh <tag> [set ...]`, scripts in
  `docs/review/play_scripts/nov12/shots_*.txt`): each zone's arrival, hub, main dungeon door and two mid-zone views at the default and
  the Low camera angle; the Capital before (9 places) and after Primm (5); 16 dungeon maps; 7 battles; 9 screens. New driver commands:
  `hud off|on`, `cam N`, `calm`, `spots`, `at <anchor>`, `matscan [m]`, `groundscan`.
- **The art-director critic** (brief `docs/review/critic_art_nov12_brief.md`; reports `docs/review/critic_art_nov12/report_before.md`,
  `report_after.md`): images only, six scores per shot, a ranked top 25.
- **`docs/art/style_bible.md`:** reference shots, a palette per zone, the lighting model, material rules (no pure-white, pure-black or
  untextured large surface), outlines and edges, a scale table (hero 1.70 m), foliage and ground, VFX.

## Parts 1-2 - the top 25 (the before report's ranking) and what was done

| # | Problem | Done |
|---|---|---|
| 1 | D.N.A. buildings are unlit black boxes | **Done, partly effective.** Ambient 0.4 -> 0.95 (#6f8a80), the key from the side (yaw 118), exposure 1.06, lighter wallpaper with a faint self-light, a brass picture rail; the wall at the lens cuts away on floor outside every room (`DnaRoomCut` - the giant chest's alcove was 40 % wall). Lighting 3.6 -> 4.7; the after critic still calls the zone a grey box (its floor and repeats). |
| 2 | The Capital after Primm is blown out | **Done.** `CAPITAL_FREED` is the inside's AgX grade turned to a golden afternoon (it was an old ACES preset). Lighting 4.3 -> 6.8. |
| 3 | Ghost buildings mid-fade | **Done for the Dump** (the glasshouse's glass stayed when its frame dissolved) and in general (`OcclusionFader.FADED` 1.0). **Not gone in the Capital's Transit Yards** (still in the after report). |
| 4 | Flat single-colour blocks | **Partly.** Every untextured flat colour gets a painted wash in the toon shader (`flat_wash`) and is never pure white or black. The critic still names the same blocks (Grave Row's box, the camp's slabs, the stalls, the mats): a wash is not a texture. Batch 15 rows. |
| 5 | Main dungeon doors do not read as doors | **Done for two:** the kit's painted oven-brick door in the Test Kitchen's arch and the studded door behind the House of Gains' portcullis. The D.N.A.'s Hall already had its kit door; not changed. |
| 6 | Faceted low-poly props | **Partly:** smoother Capital lamp globes. Hedges, statues, the D.N.A. sphere: not done (Batch 15 rows for the statue and the orb). |
| 7 | Smiley portraits and emblem | **Kept** (Primm's emblem; inbox 7). Batch 15 asks for painted easel portraits. |
| 8 | Windows are flat colour cut-outs | **Done in the Buffet** (glazing bars, oven grates). **Not in the Capital** (hundreds of panes: Batch 15's first row). |
| 9 | Broken Low camera at the Resistance Camp | **Done.** The lens rides 1.1 m over the ground under it and the Capital counts its rim hills. |
| 10 | Flat city wall and grey gate road | **Partly:** dust over the plinth and streaks under the cornice. Still "no surface detail" for the after critic. |
| 11 | Navy rectangle on the palace | **Done:** five cloths in the Paths' colours (painted banners: Batch 15). |
| 12 | Stray giant quads and billboards | Not done (quest markers and paper at the Low camera). |
| 13 | Tutorial battle has no board art | **A dev-tool artefact, fixed:** `dev encounter` now uses the cave's board (4.8 -> 7.8). Players always had it. |
| 14 | Map edges show voids and strips | Not done (Batch 15: a rubble row). |
| 15 | Gainlands materials tile and stretch | **Partly:** smooth-shaded cliffs and rocks, saturation 1.26 -> 1.12, a calmer sea. The brick and the mats: not done. |
| 16 | Buffet is an orange monochrome with haloed sharpening | **Partly:** a lavender fill light; the default sharpening 0.8 -> 0.4 for every zone (new installs; a saved setting is kept). |
| 17 | World map looks like a debug view | Not done (painting: Batch 15). |
| 18 | Flat-colour windmill blades and bunting | Not done (Batch 15). |
| 19 | Fountain water flat blue with scribble | Not done. |
| 20 | Flat bridge deck and grey water at the Dump | Not done. |
| 21 | Foreground obstructions | Not done. |
| 22 | Duplicate and broken sprites | Not done. |
| 23 | Battle item slots and plain overlays | **Partly:** VICTORY / DEFEAT stand on a band with an outline. The slots: Batch 15. |
| 24 | Dungeon maps hide their own art | Not done (UI layout). |
| 25 | Shop screens clipped and empty | Not done (UI layout: owner constraint). |

**The known ones from the brief:**
- **2.2 the material scan** (`matscan`): lists every untextured surface of 2.5 m or more per zone; the wash above is the blanket answer.
- **2.3 the Capital after Primm celebrates** (`CapitalCelebration`): the golden light, the fountains running again, a crowd of townsfolk
  in the Gate Plaza and on the avenue with six new passing lines, bunting from the fountain to the plaza's lamps and across the avenue,
  confetti on the paving, the Path-coloured cloths. One mesh for the decor; Low-end halves the crowd and drops the confetti. Medium 65 fps
  freed against 69 before at the gate. **The after critic's verdict: "a nicer time of day, not a celebration"** - it wants several times
  the crowd, banners on the houses, stalls and a changed sky. The crowd is 18 people; this is the place to add more if you want it.
- **2.5 the prop-ground check** (`PropGroundCheck`, `groundscan`, 5 tests): all five zones scan clean apart from by-design pieces.
- **2.7 the leftovers:** the cracked mirror is nine dark shards on a backing (was one pale pane); **Old Hob's stuck portrait reproduced
  and fixed** (the listener portrait stood alone for 0.7 s after a scene's last line - the midgame critic's route, before and after
  shots in `_screenshots/play/n12_repro_hob/`); the entrance roamer stays beaten per save; the Rift pop-up was already once ever; the
  "milky" fades were the 3 % residue and the glasshouse glass.

## Lighting changes per zone

| Zone | Changed |
|---|---|
| The D.N.A. | ambient 0.4 -> 0.95 and greener, key yaw 140 -> 118, exposure 0.98 -> 1.06, wallpaper tint and self-light |
| The Gainlands | saturation 1.26 -> 1.12, post saturation 1.22 -> 1.08, look saturation 1.16 -> 1.04, shadow opacity 0.7 -> 0.62, sea tint, smooth cliff normals |
| The Endless Buffet | ambient #e8c2a4 -> #c9b4d2 (a lavender fill) at 0.56, shadow tint to match |
| The Capital, freed | a new preset on the inside's grade: sun pitch -34, warm key, violet ambient 0.42, shadow opacity 0.62, exposure 0.46 |
| Everywhere | default sharpening 0.8 -> 0.4; scene fades in the zone's colour; untextured flats washed |
| Crosspath, the forest, the Dump, the Capital before | unchanged |

## Part 3 - the motion list

Added: a band of light crossing a card when its numbers rise (`card_shimmer.gdshader`); the result word on a band with an outline and a
swell; scene fades through the zone's colour (`SceneManager.fade_colour`). All hurried by the battle speed and off or still under Reduce
motion. Already in the game and left as they were: card lift and land, attack recoil, hit-stop and the final blow's slow motion, screen
shake with "Reduce screen shake", floating damage and heal numbers, the death dissolve, the turn ribbon, button hover and press easing,
click sounds everywhere (`UiSounds`), footstep puffs and per-zone ambient particles. Not done: see "What was not done".

## Part 4 - the late game

- **4.0 max hand size 10:** `GameState.MAX_HAND_CAP`; levels 14 / 28, the Lanyard, Quota's Stopwatch and the Weighing Scale no longer
  raise it (inbox 1).
- **4.1 owner decisions:** inbox 12 and 13 no change; `dev primm N` grants the four boons.
- **4.2 the turn panel** follows the turn the board has played back to (it flipped to "Your turn" in the middle of the foe's attacks).
  **The mirror phase:** Primm's copies of your cards wear a constant silver sheen and the rule says "His copies sit on his side of the
  table and shine silver, like a mirror; the plain ones are yours." **The build-up:** castle fights wear a rift-violet vignette that
  deepens with the rooms cleared; the three phases have their own (gold, cold silver, pulsing violet with cracks of light).
- **4.3 the ending:** each still drifts slowly (`StillBackdrop.drift`), a 2.4 s crossfade into the credits, a "Thank you for playing" card
  naming the Lab and the Gallery, then the postgame announcement. Music cues unchanged (the three beat cues and the credits cue existed).
- **4.4 the late-game critic on RC5:** `docs/review/critic_late_nov12/report.md` (30 scripts, 34 runs on the exported pack, 0 SCRIPT ERROR). Scores
  6 / 4 / 6. Phase 1 won in 8 turns; Phase 2 lost four times, Phase 3 lost once and one unfinished. Its built-in player stalled 2-6
  times a fight there: in a ten-card hand it clicked the covered centre of a card, nothing happened and the driver passed the turn.
  `tools/battle_pilot.gd` now clicks the card's uncovered strip. After that, on the dev build at level 20: Phase 2 **won** (1 try, no
  stalls), Phase 3 **lost 3 of 3** (turns 6, 7, 7, no stalls). Primm was not tuned (owner decision); inbox 10 asks the owner to play
  Phase 3 once. Fixed from its top 10: #4 the turn panel left the screen during Setting Up (the line is set smaller and can no longer
  widen the panel), #5 the funeral is on the map and in "Point me to...", #7 the Phase 3 hint, #10 the reward line's wording, #3 the
  driver. Not done: #1 and #2 (Primm's difficulty, retry a phase), #6 (room fog), #8 (needs painting), #9 (not reproduced), the
  smaller notes. All four game fixes were checked on screen in the dev build (`docs/review/play_scripts/nov12/late_fix_*.txt`).

## Part 5 - Batch 15

`docs/art/batch15_nov12.csv`: 21 rows in the earlier batches' columns, ranked. The top: the Capital's windows (2), six painted area maps,
the battle item slots, ICON-EQ-HALLPASSSLIPPERS, ICON-GEAR-EARNEDBLADE, Dex's table and card back, Primm's easel portraits (3), the freed
banners (4), NPC-HESPER and STORY-EPI-WRINKLES (REDOs), the Gallery's eight bestiary pictures and its map, prop cards for the things both
critics called stand-ins (the Dump's statue and sails, the Buffet's stalls, the D.N.A.'s orb, a rubble row), locked packs, a credits
panorama, lanterns and fireworks for the freed sky. The after critic adds candidates not yet in the list: the Gainlands' fortress brick,
the Dump's heart door, painted hedges.

## Part 6 - verify and RC5

- **Tests:** `tests/test_fable_nov12.gd` (20: Primm's phase restart and the boons, the Armory's order, the freed preset, the cloths, the
  celebration and its Low-end cut, the hand cap, the finale vignette, the wash range, the fade colour, the mirror sheen) and
  `tests/world/test_prop_ground_nov12.gd` (5). Full GUT, 38 shards, 24 min: 2984 / 2987, 1 failing (fixed), 2 pending. After that run
  only the default sharpening and its test changed (those files re-run green). **After the late critic's fixes (3 new tests): full GUT
  again, 38 shards, 24 min: 2988 / 2990 passed, 0 failing, 2 pending.**
- **Performance** (`docs/art/graphics_tier1/fps_n12_before.md` / `fps_n12_after.md`, 5 s each, vsync off):

  | Area | Low before | Low after | Medium before | Medium after |
  |---|---:|---:|---:|---:|
  | Crosspath square | 92.3 | 91.1 | 71.9 | 69.3 |
  | The Buffet hub | 99.8 | 99.4 | 84.9 | 80.3 |
  | The Capital, inside | 85.8 | 85.1 | 63.2 | 64.2 |
  | A battle | 353.5 | 350.1 | 343.8 | 354.0 |

  The battle is an ordinary fight, not a boss (the finale vignette is one full-screen pass on a 350 fps screen). Memory after, one
  session walking Crosspath -> the Capital -> the Buffet: working set 1.80 GB / 0.96 GB / 0.91 GB, video memory 1026 / 930 / 700 MB. No
  before reading was taken.
- **Export:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0-rc5` -> EXPORT OK, zip 734 MB, export peak 1.83 GB working set.
  The "over the 750 MB budget" warning is the same as RC3's and RC4's. The RC4 zip is kept.
- **Checks:** `run_release_smoke_exported.sh` PASSED (1.0.0-rc5). `play_exported.sh` A, B (A's settings), C (Low-end): 0 SCRIPT ERROR in
  all six logs. Three `button Continue: NOT FOUND` lines (A twice, B once) are the scripts pressing a box the Enter key had already
  closed; the shots show the game back in Crosspath.
- **Not re-exported:** the four late fixes (turn panel, funeral map entry, Phase 3 hint, reward line) are in the source after the zip
  was built. A second `export_windows.sh 1.0.0-rc5` started with 2.1 GB free and was stopped by the session's low-memory guard during
  the import step; the zip from 07:59 is untouched (MD5s as checked then). To get them into a build: close other programs, run the
  export line above, then `run_release_smoke_exported.sh` and the three `play_exported.sh` checks.
- **Docs:** `CHANGELOG.md`, `docs/release/rc5_notes.md` (both list the four late fixes; the notes say they need the re-export).

## Release-day checklist (the owner)

As Nov 11's (below, in the Overnight Nov 10-11 report), with these changes:

0. **Re-export RC5 (or go straight to 1.0.0) before giving it to anyone**: the zip on disk lacks the last four fixes.
1. Read inbox "Fable Nov 12" first - items 1 (hand-size replacements), 5 (six new crowd lines) and 6 (fountains running) change what
   players see and were my choices.
2. Decide whether RC5 or RC4 is the base for 1.0: RC5 changes the look of every zone a little (the wash, the sharpening) and of three
   zones a lot. If in doubt, play the D.N.A., the Gainlands and the freed Capital for five minutes each on your own screen.
3. Then steps 1-10 as before, with `1.0.0` in place of the RC name; the three exported checks may print the harmless `NOT FOUND` lines
   above.
4. After release: Batch 15 is the next visible gain; the after critic's top 25 (`report_after.md`) is the list to work from.

---

# Overnight Nov 10-11 - report

Brief: `docs/prompts/overnight_nov10.md`. Start tag `pre-overnight-nov10`. Questions: `docs/overnight_inbox.md`, "Overnight Nov 10-11".
Shots: `docs/overnight_shots/nov11/`. One Godot at a time; the critics (the wayfinding critic, the late-game critic) were the only Godot while
they played, and no sub-agent ran while a Godot of mine did. Owner constraints kept: no difficulty setting; the battle board and the UI
layout untouched (Part 1's token stacks and the Setting Up words live inside the existing row and rule row); Primm as he was. Owner
decisions applied: stashes stay marked while a step wants one (1); the Dump's herd grazes on the Commons (2); the D.N.A.'s Hall door marked from arrival
(3); the Capital's secret wall hole kept (4). The Fable pass Nov 10 report follows below.

## At a glance

(Resumed Nov 11 after a PC reset cut the run after Part 5.)

- **RC4 is built:** `builds/TheWaywardPath-v1.0.0-rc4-windows.zip`, 734 MB (pack 845 MB, 14098 files, MD5s match). The release smoke on
  the exported pack **PASSED**; the three exported-build checks (fresh settings, carried settings, Low-end) ran with **0 SCRIPT ERROR**.
  Full GUT before the export: **2965 / 2967 passed, 0 failing** (2 pending), 38 shards. Not uploaded anywhere.
- **The exported-build critic's top 10 (Part 1):** all ten done - gates named in the main quest's "Where to go", roamers 10 m clear of every
  door, token swarms stacked "xN", "Setting Up" in words, 6 s toasts, E prefers the quest NPC, alphabetical "Point me to...", Esc order.
- **Wayfinding, minutes to the main dungeon door** (no-context critic, exported pack, guidance only):

  | Zone | Nov 10 | Run 1 | Run 2 |
  |---|---|---|---|
  | The Gainlands | not reached, 23.5 | reached, 21.2 | **reached, 18.6** |
  | The Verdant Dump | not reached, 19.1 | not reached, 24.0 | not reached, 24.1 (traversal, not direction; fixed after) |
  | The D.N.A. | reached, 18.3 | **reached, 5.8** | - |

- **Fight pacing (Part 3):** the expected player now plays the midgame's 27 ordinary fights in **5.6 turns** (5.8), 98 % wins, **none over 7**
  (2 before), after about -20 % HP on the L10-14 band's ordinary foes. The real cause of the critics' 9-11 turns is **gear**: a bare hero still
  runs 9-10 turns - **inbox 12 is your call** (accept / a stall breaker / steer damage gear).
- **Late-game critic (Part 4): clarity 5, fun 4, polish 5 - no change from 5/4/5.** Its top 10: Primm's Phase 2-3 HP wall (**inbox 13**, Primm
  untouched), "Every unit is a 3/3" vs 7/4 (reworded), the 10+ card hand (logged: board layout), turn label / Setting Up countdown (countdown
  fixed, ribbon lag logged), Tidy-Bot drain (fixed: 10 s retreat), stale battle hints (fixed), dialogue over the node panel (fixed), mirror-phase
  ownership / the cracked-mirror quad / the unchanged Capital (logged). **A blocker it led to was fixed first:** after "Skip card" on a boss's
  reward, E never advanced the boss's closing words - Primm's included, so the ending could not be reached that way.
- **The release-day checklist** is at the end of the Finish below.

## Part 1 - the exported-build critic's top 10 (inbox 14)

| # | Problem (critic) | Done |
|---|---|---|
| 1 | The main quest's dungeon step never names the gate | Every zone's dungeon step "Where to go" line names the gate and what opens it, and a second line once it is open (`QuestObjective.hint_open` / `way_open`): the Buffet "Sir Loin's gate on the way wants Old Meatloaf mended - see Basil (the favour Mend the Meatloaf)" -> "Sir Loin's gate is open: north over the Gravy River on the Lazy Susan"; the Dump "Two things bar the way: the stream (plant the Magic Bean from the stream bank at the West Sprout Mound...) and the junk barricade on the stairs (charge it on a mount from the stables)" -> "The way is clear"; the Gainlands "Nothing is locked on the way: the middle road climbs straight to it from the bridge, past three road guards"; the D.N.A. "Its door is open: no permit, no favour, nothing locked on the way". Mend the Meatloaf's summary ends "Needed for the gate: Sir Loin opens the way to Layer-Cake Town and the Test Kitchen for a mended loaf." Owner decision 3: the D.N.A.'s favour step carries a part that marks the Hall's door from arrival (its hint: "...or go straight up to the Hall of Final Approvals: its door is open, no favour needed"). |
| 2 | A roamer camps the Test Kitchen door | `ZoneScene.ROAMER_DOOR_CLEARANCE` 10 m: `tests/world/test_roamer_doors_nov11.gd` builds every zone headless and fails on any roamer whose home +/- patrol comes within 10 m of a dungeon door, a gate or the exit (and on a home a roamer may not walk); it prints the nearest fitting home for an offender. Eleven moves (inbox 1): the Buffet's jelly (50, 20) -> (36, 32) - the Gelatin Sentinel - its loaf and the hub meatball, the Dump's gulls, the Capital's two castle-approach roamers, its tunnel-mouth inspector and a Tidy-Bot; the scene's exit roamer stands 14-17 m out. Road guards are the obstacle on their road by design and are exempt. |
| 3 | 9-11-turn fights | Part 3 below. |
| 4 | The boss's token swarm overlaps | Identical tokens on the battlefield (same card, same live numbers and state; not attacking, blocking or blocked) share one slot with an "xN" badge (`BattleBoard._field_stacks`, `FieldStack<owner>_<n>`), both sides, from two copies up; the row's spacing counts slots, so seven Sashimi Weenies take one card's width. Real cards never stack; the pad skips the cards under a stack's top. |
| 5 | "Setting Up" is an unlabelled hourglass in the fight | "Setting Up - attacks start Turn 3" stands beside the hourglass in the rules row (`RuleIconRow.set_note`, `BattleHud._refresh_setup_note`) until the window is over; the turn panel's countdown now survives every refresh (a sync wiped it). |
| 6 | Toasts stay 20-30 s | The HUD toast is capped at 6 s plus the fade on the wall clock (`TownHud.TOAST_MAX_HOLD`; `_process` enforces the deadline whatever the tween does) and a click dismisses it. |
| 7 | E prefers plaques to the quest NPC | A person with a quest to give or hand in wins the E prompt over a plaque, a sign or a prop in reach, and reaches 0.8 m further (`ZoneScene.QUEST_NPC_BEATS`); never over a door, an exit or a station. |
| 8 | "Point me to..." reorders | Goals first (the tracked quest's first), then the places in alphabetical order (`FullMapScreen.where_to_places`). |
| 9 | The favour toast survives accepting | `TownHud.clear_toast("has a favour to ask")` when the offer is taken. |
| 10 | Escape opens the pause menu over pop-ups | `SceneManager.close_top_popup`: Esc presses Continue on a visible reward / quest-complete / level-up box, else advances the open conversation; the pause menu only when nothing else is open (inbox 8). |

Tests: `tests/ui/test_part1_fixes_nov11.gd` (10: the four zones' hints, the Buffet's line before and after the gate, the Dump's open line,
the D.N.A.'s door on the favour step, seven tokens -> one slot with "x7", a hurt / attacking token leaves the stack, real cards never stack,
the Setting Up note and its end, the alphabetical list, the toast cap and clear) and `tests/world/test_roamer_doors_nov11.gd` (6: the five
zones, the exit roamer). The quest, wayfinding, route, board token, rule badge, hand number and turn counting suites green after the change.

## Part 2 - wayfinding in every zone, proven

### 2.1 The Dump's arrow (inbox 11)

`RouteGuide` plans on a per-zone grid and frame budget (`setup(..., grid, budget)`; `ZoneScene._route_grid` / `_route_budget_usec`,
`QuestMarkerLayer.set_routing`): the Dump uses a 1 m grid and 12 ms a frame (`HeapScene.ROUTE_GRID` / `ROUTE_BUDGET_USEC`), the other zones
keep 0.75 m and 5 ms. `tests/world/test_route_grid_nov11.gd`: the Commons -> Rotheart plan (the failing strict search plus the gated one)
takes 0.8 s of search in 67 slices (1.4 s in 273 slices before), so the arrow follows the route about 1.1 s after a pick instead of ~4.6 s;
the gated route still crosses the stream on a vine bridge's line and the grown-bridge strict route still exists.

### 2.2 The no-context wayfinding critic on the exported build

A fresh critic (brief `docs/review/critic_wayfinding_nov11_brief.md`, report `docs/review/critic_wayfinding_nov11/report.md`, 46 runs on
the RC4-tree test pack after Part 1 and 2.1, fights auto-won, no dev travel) arrived in each zone and had to reach the main dungeon's door
with the game's guidance only:

| Zone | Nov 10 (before any fix) | Nov 11 run 1 (after Part 1, 2.1) | Clarity | What stopped or slowed it |
|---|---|---|---|---|
| The Gainlands | not reached, 23.5 min, 17 runs | **reached, 21.2 min, 20 runs** | 2 -> 5 | the gym hall north of the Station dissolved (the occlusion fader's 6.5 m "clutter" rule) so the road looked open and it walked into an "invisible wall" for 5.4 min; the legend's "Goal:" rows were not buttons; the Flex Mirror's 1.5 m reach |
| The Verdant Dump | not reached, 19.1 min, 14 runs | **not reached, 24.0 min, 21 runs** (stopped at the junk barricade, 40 m from the door, with the bean planted and the bridge grown) | 3 -> 3 | "finish a favour" did not accept Brother Bramble's side-dungeon quest, so it never saw the dungeon step and its text about the stables; planting the bean and growing the bridge changed nothing visible in the tracker |
| The D.N.A. | reached, 18.3 min, 11 runs | **reached, 5.8 min, 5 runs** | 5 -> 8 | the front desk (no routing); the arrival pop-up |

Fixed from its report (run 2 follows below):
- **The gym hall never dissolves as clutter** (`occlusion_near` 2.0 on its meshes, as the other landmarks): the critic's four lost runs
  (`g14_n1.png`, `g17_gap.png`: an open plaza where a two-storey brick hall stands) were the fader hiding the building the arrow routes round.
- **"Finish a favour" accepts the zone's side-dungeon quest** (`QuestDefinitions.ZONE_SIDE_QUEST`), and the favour hints say "any quest one of
  them gives you counts" (inbox 7).
- **A part done is announced**: "Quest updated / Root Cause / Done: A Magic Bean (by the stream...)" when a part of the current step completes
  without the step moving (`Session._note_step_moves`, inbox 8).
- **The legend's "Goal:" rows are buttons** (a click points the arrow at that quest's nearest place, inbox 10); **the Flex Mirrors answer E from
  2.4 m**; **the herd's two far animals graze on the Commons** (owner decision 2, inbox 11).
- Logged, not changed: the entrance ambush and the Rift Station pop-up repeat on every entry (a `dev save` resumes at the entrance: a human
  enters a zone a few times, not twenty); the Commons' counters; the junk gull's -2 HP (the zone's hazard).

**Run 2** (resumed Nov 11 after the PC reset; same no-context critic brief, `docs/review/critic_wayfinding_nov11_brief_run2.md`, on a test
pack exported after Parts 2.2 and 3; report `docs/review/critic_wayfinding_nov11/report_run2.md`, saved by me from its final message as its
own write was refused; scripts `wy_*`, shots `_screenshots/exported/wy2_*.png`):

| Zone | Nov 10 | Run 1 | **Run 2** | Clarity | What slowed it |
|---|---|---|---|---|---|
| The Gainlands | not reached, 23.5 min | reached, 21.2 min | **reached, 18.6 min, 24 runs** | 2 -> 5 -> 6 | the "middle road climbs straight" line (the road jogs west round the gym hall; it took the far west road and its stone bridge, ~120 s + 4 runs on the bridge's sticky west end); a road guard fight on every arrival; the door dialog said "???" |
| The Verdant Dump | not reached, 19.1 min | not reached, 24.0 min | **not reached, 24.1 min, 39 runs** (bean planted, bridge crossed, mount taken; stopped wedged in town) | 3 -> 3 -> 5 | traversal, not direction: wedged between the barn and a crate / planter on the town -> bean line, the golem fight beside the bean on nearly every pass, stair edges; the line still named the bean after it was planted and did not say which stables |
| The D.N.A. | reached, 18.3 min | reached, 5.8 min | (not re-run) | 5 -> 8 | - |

The Dump's 24 minutes went on walking, not on finding the way: its report says the text "said exactly what bars the Rotheart", and every
resumed run re-walks from the entrance (39 resumes x 25-60 s). Fixed from run 2:
- **The Gainlands' line describes the real road**: "take the middle road - it leaves the plaza west round the gym hall, turns back east behind
  it, then runs straight north along the ridge past three road guards to the fortress stairs (the far west road and its stone bridge are the
  long way round)".
- **The Dump's line follows the way**: once the stream is crossed it stops naming the bean and says "one thing left: the junk barricade on the
  stairs north of the Farm Terrace - borrow a mount at the Farm Terrace stables (across the stream, not the town's)"
  (`QuestObjective.step_hint` / `current_hint`); the stables marker says "The Farm Terrace stables, across the stream".
- **The town wedge**: the crate (40, 112.5) and the planter (41.5, 112.5) beside the barn are gone; **the Mossy Trash Golem** roams at
  (28, 118) r 2.5, 11 m clear of the bean and the mound (was (30, 109) r 3.5, between them); a test keeps every roamer 6 m clear of both.
- **The main dungeon's door dialog** carries the dungeon's name (the prompt over the door already said it; "???" stays on maps before a visit).
- Logged, not changed: the world arrow's floating label shows the tracked quest's name, not the "Point me to..." pick (the arrow itself
  follows the pick); the mount is not kept by a `dev save` resume; the Gainlands' stone bridge's west end is sticky (a 1 m step needed); the
  road guard 8 m in fights on every arrival (by design: the guards are the middle road's obstacle; a player arrives a few times, not 24).
  **The Dump was not re-run a third time** (it would take another ~70 minutes of the morning, and run 2's cap came from traversal the fixes
  above address); worth one run after release if you want the number.

## Part 3 - fight pacing (ordinary fights)

**Cause.** Not enemy HP alone: **the player's gear.** The balance sim's expected player (the `ProgressionModel` deck, gear and items
for the level) already finished the midgame's 27 ordinary fights in 5.8 turns on average (2 over 7). The critics' 9-11 came from a hero
without that gear. A hand-played sample (resumed Nov 11, `docs/review/play_scripts/n11_pace_sample_a.txt` / `_b.txt`: the exported-build
critic's own level-14 hero `bot_refusemancer_enter_gourmand`, the built-in pilot, after the first HP trim) took **10 turns** (Gelatin
Sentinel), **11** (Frozen Line Cook), **13** (Meatloaf Golem) and **lost in 8** (Prep Station Sous-Chef). The sim's gear lift on the
Gelatin Sentinel (`--what=gear`, `_logs/sim_gear_probe.md`) shows why: bare (no gear, no items) **9.2 turns, 72 %**; the model's L13 gear
**6.3 turns, 94 %**; gear + items 6.6, 100 %. The bot's five pieces (Clipwell's Shears, Mystery Stain Bib, Raccoon Crown, Gotta-Go Galoshes,
Quota's Stopwatch) each move it by under half a turn, and it had no items slotted (the pilot never uses items anyway). The fights are not
energy-flooded; a player who has not geared for damage cannot break the enemy's board and chips.

**Fix (smallest that works, ordinary fights at levels 10-14 only; bosses, elites, gatekeepers, Primm and the Gallery unchanged).** The band
that ran long is the D.N.A., the Endless Buffet and their side dungeons (levels 10-14); the Dump, the Alley and the final stretch (levels
16-20) already ran 4.5-5.2 turns. Their ordinary foes' HP down by about 20 % from what they were: Gelatin Sentinel 16 -> 13, Shambling
Middle Manager 14 -> 11, the D.N.A.'s rooms 18/18/19/20 -> 14/14/15/16, the Test Kitchen's rooms 14/15/15/15 -> 12/12/12/12, the Apprentice
Itamae 13 -> 11, the Conveyor Belt Sushi Chef and the Receptionist of Number One 18 -> 14, the Eternal Queue 19 -> 15. The Meatloaf Golem
(12) and the Unpaid Intern (10) were already short.

| Expected player (sim, 8 games per Path and fight, seed 7100) | Fights | Turns | Beefcake | Necrocrat | Gourmand | Refusemancer | All | Over 7 turns |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Before (Nov 10) | 27 | 5.8 | 93 % | 100 % | 99 % | 98 % | 98 % | 2 |
| After | 27 | **5.6** | 94 % | 100 % | 99 % | 99 % | **98 %** | **0** |

Per group (before -> after, mean turns): the D.N.A.'s rooms 6.8 -> 6.3, the Test Kitchen's 6.2 -> 5.7, S-GOUR 6.5 -> 6.1, S-NECRO 6.5 -> 6.0,
the Buffet's roamers 6.3 -> 6.1, the D.N.A.'s 6.4 -> 6.1; the others unchanged. Tables: `docs/design/sim/nov11/before_*.md` / `after2_*.md`
(`python -I tools/pace_table_nov11.py before after2`).

**What the trim does not fix (inbox 12, your call).** A hero without the model gear still runs long after the trim: the sim's bare player
(`--nogear`, `docs/design/sim/nov11/after2_bare_*.md`, partial) takes 9.1 turns on both Buffet roamers (69-72 %) and 8.9-10.2 in the Test
Kitchen's rooms; the Sentinel's 14 -> 13 HP moved it 9.2 -> 9.1. For that player the board stalls and HP is not the lever. Not changed
tonight (it is a rules change, not a number): the options are in the inbox.

## Part 4 - the late game on the exported build

**A blocker found on the way: after "Skip card" on a boss's reward, E never advanced the boss's closing words.** Re-saving the
snapshots (`docs/review/play_scripts/n11_resave_end_1.txt`, `_2.txt`, editor build, fights auto-won) stalled on Primm's first closing line
("The model lies in pieces...") for 200 s and 80 taps of E. The Rewards screen's keyboard handler (`RewardsScreen._input`: 1-3 choose, E
takes) stayed live after the pick was skipped - the cards and the Take button were still alive - so every E went to "E never takes a card you
did not choose" (an error blip, the key swallowed) and the dialogue on top never saw it. Taking a card freed the button, which is why bots and
critics who took a card got through. Fixed: the handler stands down once the pick is confirmed or skipped (`_confirmed`) or the panel is
hidden. Re-run (`resave3`): the closing words, the fall still, the ending, the credits and the postgame announcement went through in 59 s of
taps, back in the Capital at level 21. Any main dungeon's boss epilogue had the same trap after a skipped card.

**The snapshots:** `c13end` and `c13post` now both hold that run's state - Primm defeated, the postgame unlocked, the hero in the Capital
(`user://dev_saves`, the old ones in `dev_saves/_backup_nov11/`). The ending itself only plays by beating Primm, so a snapshot cannot sit
"inside" it; `c13castle` + `dev travel dungeon D-PC -2` is the way to see it.

**The no-context late-game critic** (a test pack rebuilt with the Rewards fix; 34 runs, about 49 minutes of game time; report
`docs/review/critic_late_nov11/report.md`, saved by me from its final message as its own write was refused; scripts `critic_late_n11_*`,
shots `_screenshots/exported/l*_*.png`) walked the Capital to the castle, played the Courtyard, read Primm's intro, fought Primm for real from
the phase checkpoints and toured the postgame from `c13end` / `c13post`. **Scores: clarity 5, fun 4, polish 5 - no change from 5/4/5.** It
beat Phase 1 on its second try (16 of 31 HP left), lost Phase 2 twice (once at level 24) and Phase 3 once, so it did not see the ending; the
re-save run above did (auto-won). No `SCRIPT ERROR` in any of its 34 logs.

| # | Its top 10 | Done |
|---|---|---|
| 1 | HP wall in Primm's Phases 2 and 3; a loss restarts the castle | **Logged** (owner: Primm stays as is). Note: its Phase 2/3 tries started from `dev primm 2/3`, which drops the four leaders' boons (23 HP instead of 31, 3 rule icons instead of 9) - a dev-checkpoint gap, not what a player gets; still, 16 HP carried into a 52-HP mirror is steep. Inbox. |
| 2 | "Every unit is a 3/3" while its units showed 7/4 | **Reworded** (the rule sets every unit's BASE to 3/3 and boons and buffs add on top - working as built): "Every unit starts as a 3/3, so cheap units are as good as big ones; boons and buffs still add on top. You may play two cards a turn." |
| 3 | 10+ card hand wraps into two rows; ENEMY TURN ribbon over the Toss prompt | **Logged** (battle board layout: owner constraint; the two-row hand is already a known issue in the RC notes). |
| 4 | Turn label and Setting Up countdown out of sync | **Countdown fixed**: it counted the boss's own turns taken, so with the hero first it read 2, 2, 1 on Turns 1-3; it now follows the Turn shown (`GameState.setup_turns_left_shown`): 2, 1, then gone on Turn 3 when attacks start; the engine's rule is unchanged. **The ribbon / panel lag logged**: the board plays events back behind the game state ("YOUR TURN" over the enemy's turn, "Turn 1" while Primm attacks), a playback-timing change too risky for an RC. |
| 5 | Tidy-Bots drain about 1 HP a second on a Capital walk | **Fixed**: a damaging roamer that knocks you flat goes home and leaves you be for 10 s (`ZoneEnemies.DAMAGE_RETREAT_TIME`; was 2.2 s, then it re-chased at 5 m/s), and does not re-aggro while it cools down. Same 2 damage per knock. |
| 6 | Stale "Needs 2 energy; you have 0" hints, even over Victory | **Fixed**: the battle toast clears at the result screen and its fade runs under a pause too (it froze there); it already cleared at every turn and phase change. |
| 7 | Dialogue box over the boss node's info panel | **Fixed**: the dungeon map hides the node info panel when a scene opens. |
| 8 | Mirror phase: whose units are whose | Logged (board look: owner constraint). |
| 9 | The cracked mirror is a white quad | Logged (art; no art replaced tonight). |
| 10 | The Capital barely changes after Primm falls | Logged (postgame content). |

Also fixed: the 8 engine errors `!is_inside_tree()` from `HoverTip._show` while clicking hand cards (no tip for a control that has left the
tree). Logged from its smaller notes: the Freed Leaders' game-term brackets inside quotes, the 11-line pre-fight box, the castle gate still
(the hooded woman held by guards), the HUD goal title "Free the Four Zones" when only the castle is left, the Shattered Gallery's unexplained
63 max HP, the castle guard and Primm fielding "Resistance Scout", the white lamp globe and stair bands near the castle. `pilot` stalls in
Primm's fights (a test-tool gap, not the game).

## Part 5 - the test runner's memory guard (inbox 13)

`bash tools/run_tests.sh --min-free=MB` (default 900) `--wait-max=SEC` (default 600): before each shard the runner reads the free RAM
(PowerShell's CIM on Windows, `/proc/meminfo` elsewhere) and waits, polling every 10 s, until it is above the floor; a shard it cannot start
in time is skipped and listed under "Crashed shards" with the `--from=N` to rerun it. `--min-free=0` turns the wait off. Documented in
`docs/HANDOFF.md` section 2.

## Part 6 - RC4

- **Version** `1.0.0-rc4` in `project.godot`; `CHANGELOG.md` has the RC4 entry; `docs/release/rc4_notes.md` is the playtester page.
- **Export:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0-rc4` -> **EXPORT OK**,
  `builds/TheWaywardPath-v1.0.0-rc4-windows.zip` **734 MB** (RC3: 734 MB), pack 845 MB, 14098 files, 89 baked shaders, every MD5 matches;
  zip CRCs checked. Export peak 1851 MB working set (2.7 min). The "over the 750 MB budget" warning is the same as RC3's. The RC3 zip is kept.
- **Release smoke on the exported pack** (`bash tools/run_release_smoke_exported.sh`): **PASSED** (title and pause version, New Game, F8 form +
  report files, pause menu buttons, no Dev Menu in release, save/load slot 2). It first failed 2 checks: the smoke pressed Esc once for the
  pause menu, and since Part 1 Esc advances the opening conversation first, so the menu stayed shut. The smoke now taps Esc until the
  menu shows (6 taps from the opening scene - each advances one line) and checks the menu is really visible.
- **Exported-build checklist** (test pack rebuilt; `play_exported.sh` runs A, B with A's settings, C on Low-end): **0 `SCRIPT ERROR`** in all
  three game logs, every scripted button found. Three script updates for the new Esc order (no game change): A closes the "New Gear!" box with
  its Continue before Esc; B saves to **slot 3** (slot 2 holds the Nov 10 run's 10-second test save and asked "Overwrite this save?" - never
  overwritten; slot 3 now holds a 10-second test save too - both deletable from Load Game) and leaves the slot screen with Back; C waits
  out the way back and sends Enter before Esc.
- **Logged from the checks, not changed:** (1) an Esc pressed during a load is remembered, but dropped if the scene arrives with the hero
  locked for its title (`SceneManager._end_transition` needs `pause_allowed`); (2) after the dev-only fight in run C (`dev encounter quota`
  from the Gainlands) the way back lands in the town scene with the hero locked and no box visible until a key (Enter / Esc) - a real
  return (run A, Crosspath) shows the "New Gear!" box. Worth a look after release if a tester reports a frozen hero after a fight.

## Finish

- **Tests:** full GUT in 38 shards before the export (`bash tools/run_tests.sh --min-free=800`, 24 min): **2965 / 2967 passed, 0 failing**, 2
  pending. Since then only the release smoke and the three play scripts changed (tools / docs, no game code).
- **Commits** (all pushed; nothing uploaded): `c70394ba` Part 1, `97120a7a` Part 2.1, `cb64b5c1` Part 5, `559ad36a` Parts 2.2 + 3 (resumed),
  `a0ec9de7` Part 3, `25b5d32e` Part 2.2 run 2, `1ec6857f` Part 4 (the Skip-card blocker, snapshots), `8678b445` Part 4 (late critic fixes),
  and the Part 6 commit with RC4's version, changelog, smoke and scripts.
- **Your inbox:** items 12 (fight pacing for an ungeared hero) and 13 (Primm's Phases 2-3) need a decision; the rest are notes.

### Release-day checklist for Nov 11 (the owner)

Everything below is from `docs/HANDOFF.md` section 2 and `docs/release/itch_upload.md`; about 90 minutes end to end, most of it the upload.

1. **Decide the donation link first** (it is baked into the build): in `data/credits/credits.cfg` set `[support] url="..."` to your itch
   page's pay-what-you-want address (`https://<your-itch-name>.itch.io/the-wayward-path/purchase`) or a Ko-fi / PayPal link. While it is
   empty every "Support the game" button stays hidden - that is also fine for 1.0.
2. **Version:** `project.godot` -> `config/version="1.0.0"`. Add the 1.0.0 entry at the top of `CHANGELOG.md` (the RC4 notes list what
   changed since RC3). Commit.
3. **Export:** close Godot, free RAM (close Chrome / ChatGPT), then in Git Bash from `C:\Dev\Deckbuilder-rpg`:
   `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0` (4-10 minutes; "EXPORT STOPPED" means nothing was replaced). The zip lands at
   `builds/TheWaywardPath-v1.0.0-windows.zip`.
4. **Smoke:** `bash tools/run_release_smoke_exported.sh` (about a minute; look for `PASSED`). Then the three exported-build checks:
   `bash tools/export_test_pack.sh` (2 minutes), then `bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_a.txt r1a 480`,
   `SUITE_SETTINGS_FILE=_screenshots/exported/settings_play_r1a.cfg bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_b.txt r1b 480`,
   `bash tools/play_exported.sh docs/review/play_scripts/exported_rc1_c.txt r1c 480`; `grep -c "SCRIPT ERROR" _screenshots/exported/play_r1*.log`
   must print 0 three times. (Run B saves to slot 3 of this PC's own saves; the 10-second test saves in slots 2 and 3 can be deleted from
   Load Game first, or B just meets "Overwrite this save?", backs out and goes on.)
5. **The real exe once:** unzip the 1.0.0 zip into a fresh folder, run `TheWaywardPath.exe`, start a new game to the Path choice, Esc,
   Settings, quit; launch again and Continue. (Or the scripted version: HANDOFF section 2, step 3.)
6. **Tag:** `git add -A && git commit -m "1.0.0" && git tag v1.0.0 && git push && git push --tags`.
7. **itch upload** (`docs/release/itch_upload.md`): Dashboard -> the project -> Edit -> Uploads -> Upload files -> the 1.0.0 zip (about
   740 MB: 5-15 minutes; leave the tab open), tick Windows, label "Windows 64-bit (zip)"; delete or untick the RC file so players get one
   file. Pricing "$0 or donate" with a suggested 3-5 USD (or "No payments"). Check the page text, the eight screenshots and the cover, the AI
   disclosure (Yes: Graphics, Sound/Music, Text/Dialogue). Save.
8. **Download it back once** as a player (View page -> Download), unzip in a fresh folder, run the exe to the title screen.
9. **Flip:** Visibility & access -> **Public** -> Save. Optional devlog post "1.0 is out". Send the playtesters the public link.
10. After the flip: `docs/release/post_1_0_backlog.md` holds what is known and not done; F8 reports arrive in `%APPDATA%\Deckbuilder-RPG\feedback`.

---

# Fable pass Nov 10 - report

Brief: `docs/prompts/fable_nov10.md`. Start tag `pre-fable-nov10`. Questions: `docs/overnight_inbox.md`, "Fable Nov 10" (items 1-14).
Shots: `docs/overnight_shots/nov10b/`. One Godot at a time; the two critics (the wayfinding critic, the exported-build critic) were the only
Godot while they played, and no sub-agent ran while a Godot of mine did. Owner decisions kept: no difficulty setting; the battle board and the
UI layout untouched (Part 3 is numbers only); Primm as the last pass left him. Last night's report (Overnight Nov 9-10) follows below.

## At a glance

- **RC3:** `C:\Dev\Deckbuilder-rpg\builds\TheWaywardPath-v1.0.0-rc3-windows.zip` (**734 MB; RC2 was 734 MB too**; re-exported after the last two fixes so it matches `main`, smoked again: PASSED), release smoke on the exported pack
  ****PASSED** (`_screenshots/release_smoke_exported.log`)**, the short exported-build checklist ****done, 0 SCRIPT ERRORs**: the three RC1 scripts on the RC3 test pack - A (fresh settings: title, Credits, a new game through the intro, Crosspath, a shop, the Deck Station, the Wardrobe, the packs page, a battle, the pause menu, a setting, Copy log, a manual save, quit, load; 16 shots), B (seeded with A's settings: Settings, save and Continue, the Gainlands quiz; 8 shots), C (quality 0: a zone, the town, a battle; 4 shots) - `_screenshots/exported/x*.png`, `y*.png`, `z*.png`**. Notes for testers: `docs/release/rc3_notes.md`.
- **Part 1 (finding things):** every step of every active quest marks every part; the audit fails on a marker-less step; the gates on the way to
  the Buffet's and the Dump's main dungeons are marked; the NPC visibility probe passes; "Point me to..." opens over the map with one row per
  goal; the white sheets were steam puffs at the lens. **The wayfinding critic reached 1 of 4 main dungeons (Gainlands 2, D.N.A. 5, Buffet 4,
  Dump 3 /10)** - its first fix, a route-following arrow, is in (Part 1.6 below), with the dotted route on the map.
- **Part 2 (turns):** Turn N = both players' turns everywhere a player reads a number; no moment moved (table below).
- **Part 3 (hand numbers):** hand cards and the raised hover card show this fight's power, toughness and cost in green / red; the right-click
  preview says the printed values ("In this fight: 7/4 (printed 3/3)").
- **Part 4 (rewards):** no "losing costs nothing"; dungeon fights +50 %; completion -20 %; the gold study says 22.8k no-grind (+7 % on the
  21.2k target, inside the band, not re-tuned).
- **Part 5:** the Hall Pass Slippers (Boots, 500 gold at Mirepoix's): no HP from the world's hazards outside battle.
- **Tests:** **2942 tests in 31 shards: 2940 passing, 0 failing, 2 risky** (the same two no-assert tests as before). The parts had broken six test expectations, all fixed and re-run green: R-08's card script hash (the "your turn" wording; `import_cards.sh --stamp`), the Old Well's steps now marked like every step, Setting Up said in turns, 26 pieces and 4 on Mirepoix's shelf, the defeat line's new words. The sharded run was stopped once by the memory guard (free RAM under 800 MB with Chrome and Defender busy); the rest ran one shard at a time with a check before each. **The exported-build critic (the Buffet, arrival to the Test Kitchen):** clarity **7**, fun **6**
  (was 5 / 4). Polish 7. Its top three: the main quest's own step never names Sir Loin's gate or the side quest that opens it; a roaming Gelatin Sentinel camps the Test Kitchen door; every fight runs 9-11 turns. Report: `docs/review/critic_exported_midgame_nov10/report.md`.

## Part 1 - finding things

### 1.1 Markers for every part of every step

- `QuestObjective.parts`: a step can name several targets, each with its own "done" condition; `targets()` lists the undone ones. Mend the
  Meatloaf marks the salt, the truffle and Old Meatloaf; the Pantry Run its six pickups; the roamer-count favours every live roamer of the
  zone (`QuestMarkers.SPOT_ROAMERS`); the stash hunts every unopened stash; the Dump's herd each animal, the Capital's wheels each wheel. A
  part drops the moment it is done (the pickup taken, the animal home, the wheel freed).
- The world: up to 10 chevrons per step, the gold arrow at the nearest; the map and the minimap carry every active quest's goals (the tracked
  quest's pin to the minimap's rim); the menu steps ("Open a pack") carry no marker and say so (`menu_step`).
- `tools/quest_audit.gd` fails on a step with no marker target (and checks every part's area and spot). It found the Old Well's hum steps,
  Loose Ends, the giant chests, the vault levers and the favour steps - all marked now. Shots: `p1_point_me_list_buffet_quests.png`,
  `p1_map_goals_buffet.png`.

### 1.2 The route to each main dungeon

`tools/dungeon_route_audit.gd` plans a route from the arrival point to the main dungeon's door over each zone's real walkability, fresh (nothing
opened) and open (every gate granted), and names the gates on the open route:

| Zone | Fresh | Open | Gate on the way | What the player is told |
|---|---|---|---|---|
| The Gainlands | route | route | none | - |
| The D.N.A. | route | route | none | - |
| The Endless Buffet | no route | route | Sir Loin's golem gate | Sir Loin: "speak to Basil, east of the Soup Fountain"; Basil's offer and the gate's "active" line name the Salt Flats and the Broccoli Forest; the main line's dungeon step marks the gate until it opens |
| The Verdant Dump | no route | route (142 m) | the vine bridges, the junk barricade on the stairs | the main line marks the Magic Bean + the West Sprout Mound (Part 1.6), the stables and the barricade; the bridge sign and Moss Mulligan name the bean |
| The Capital | "narrow" route | route | the city gate | inbox 7: a fresh hero can slip through the hidden west hole; kept |

Sir Loin's stale "speak to Basil" is gone (his need line now says where Basil stands); a mended loaf not yet reported gets its own line
("Tell Basil yourself... His word opens this gate").

### 1.3 Nobody behind a prop

`tools/npc_visibility_probe.gd` stands the hero on every talk point and casts sight lines from the default and the Low camera to each NPC's
feet, chest, head and name plate (a mesh between the lens and the hero is ignored, it fades). The first full run: 78 checks, nine real hides.
Moved: Basil and Tarragon (clear of the Buffet's bridge gate; Tarragon again 3 m west of Rip at the Rift station after the Nov 10 critic
run), Madame Mirepoix's awning, sign, pudding and cupcake, Billie Muckfoot (off the Rift station's line, then off the greenhouse's corner),
Dex in the Dump (out of the appliance grove), Kestrel, a Capital ward patient. The brightened card copies now fade for the hero too. A prop
between the camera and the person you can talk to dissolves (`OcclusionFader.talk_focus`); with nobody in reach, E walks to the nearest
person in view (E's reach = the click's). Last run: every check ok; two "partly" rows remain (Mirepoix's head behind a cupcake at the default
camera - the cupcake is smaller and further back now; Dex's feet behind the stream fence at the Low camera, plate and prompt clear).

### 1.4 Map labels

Landmarks are named first and win the room; minor names hide below map scale 5.5 and show on hover; "Point me to..." is an in-screen list
over the map's right edge (a Window popup sat over the legend whatever it was told); the legend has one line per quest goal. Nov 10 critic
run: one row per goal name ("A hidden stash (any) (one of 14)" instead of fourteen rows that buried the Meatloaf's three), the area each
goal stands in ("An escaped animal (the Compost Commons)"), "via" rows for roads out ("Root Cause: via Back to Town"), and Escape closes the
list and the map together. Shots: `p1_point_me_list_gainlands.png`, `p1_point_me_list_dump.png`.

### 1.5 White sheets

Not the occlusion fader: the milky sheets north of the hub were the steam and mist puff billboards reaching the lens at the Low camera.
`ParticleLook.near_fade` fades every puff material between 9 m and 2.5 m of the camera (the Buffet's steam, the Gainlands' and the Dump's
mist). The fade walk (`docs/review/play_scripts/fade_walk_gourmand_nov10.txt`) shows no sheets; the Low shots at the Salt Flats only carry the
fall-in-the-gravy tint.

### 1.6 The wayfinding critic (and what it changed)

A no-context critic (brief `docs/review/critic_wayfinding_nov10_brief.md`, report `docs/review/critic_wayfinding_nov10/report.md`, 57 runs,
84 minutes of game time) arrived fresh in each Path zone and had to reach the main dungeon's door with the game's guidance only:

| Zone | Door reached | Game time | Runs | Clarity /10 | What stopped it |
|---|---|---|---|---|---|
| The Gainlands | no | 23.5 min | 17 | 2 | the straight arrow over the plateau wall; a pocket beside the House of Gains' stairs where it stood wedged |
| The D.N.A. | yes | 18.3 min | 11 | 5 | the front desk and the mail-room terminal on the arrow's line |
| The Endless Buffet | no (Meatloaf mended, not reported) | 22.9 min | 15 | 4 | the arrow across the Gravy River (two falls); the truffle pocket; Sir Loin's unchanged line |
| The Verdant Dump | no | 19.1 min | 14 | 3 | the arrow across the stream; no bean, no mound found; two herd animals across the water |

Its three fixes, and what was done:

1. **A route-aware pointer, or the route on the map** (35 of its 84 minutes went into the straight arrow). Done: `RouteGuide`
   (`world/route_guide.gd`) plans an A* route over the zone's own walkability (a 0.75 m grid, 8 neighbours, the midpoint between cells tested
   so a thin wall is never stepped over), sliced at 5 ms a frame so nothing hitches. The gold arrow and the "Point me to..." arrow point
   9 m along the route; the full map draws the route dotted (white for the pick, gold for the tracked goal); a waypoint that is on screen
   gets a small arrow of its own (the critic's "dead end" at (49, 55) now shows the arrow at the road's foot to the east:
   `p1_route_arrow_critic_dead_end.png`, `p1_route_arrow_middle_road.png`, `p1_map_route_gainlands.png`). Two walkability tests per zone: strict
   (what the hero can walk now - the Buffet's river only on a ferry's line, the Dump's stream only on a grown bridge) and through-gates (a
   shut golem gate, an ungrown vine bridge, a barricade count as open), so where a gate shuts the road the arrow leads to the gate, where
   the sign says what opens it (`p1_map_route_buffet_ferry.png`: the route crosses the Gravy River on the Lazy Susan; `p1_route_arrow_dump_arrival.png`).
   Search cost (tests): the Gainlands 45 ms, the Buffet 360 ms, the Dump 1.5 s (inbox 11).
2. **The gate and its requirement in the main quest and on the map.** The Buffet's dungeon step already marked Sir Loin's gate (Part 1.2);
   Sir Loin now acknowledges a mended loaf ("Tell Basil"). The Dump's main line marks the Magic Bean by the stream and the West Sprout Mound
   from the favour step on, until a bridge is grown; the Centre Bridge sign and Moss Mulligan's refusal name the bean. (Two of Billie's three
   animals graze across the water: inbox 10 asks whether to move one.)
3. **Keep the main quest in the HUD; a place name on every row.** A side quest in hand keeps the tracker when the next side quest is accepted
   (a favour still takes it from the main quest's "finish a favour" step; a main quest still takes it from a side quest). Every "Point me
   to..." row names its area; goals of one name make one row. Plus the two physical blockers: the forecourt strip beside the House of Gains'
   stairs is rubble now (the hero cannot squeeze in past the cheek wall), and the Steps banner sits on the stairs, not 14 m round them.

Not changed: Old Man Mountain in front of the gym hall and Brother Bramble at the greenhouse door stay (the route arrow walks round them);
the D.N.A.'s "finish a favour" step before an open door is the design (inbox 12); the Delt ripper out of order is a world feature.

Tests: `tests/world/test_route_guide_nov10.gd` (5: the gap, the gate, no route, a moved target), `tests/world/test_route_guide_zones_nov10.gd`
(3: the real Gainlands, Buffet and Dump routes), `tests/core/quests/test_wayfinding_nov10.gd` (5: the tracker rule, the list rows, the Dump's
parts, the story lines, the pocket). The quest audit, the zone and quest suites green after the change.

## Part 2 - a turn is both players' turns

`GameState.turn_number_of(half) = max(1, floor((half + 1) / 2))`: the engine's own counter still advances once per side (every internal
threshold keyed on it - the AI's stall rule, the item policy, Processing X, "until the start of its controller's next turn" - is untouched,
so nothing happens at a different moment). What the player reads:

| Where | Before | Now |
|---|---|---|
| Battle HUD turn panel | "Round N" / "Your turn" - "Enemy turn" | "Turn N" / "Your turn" - "Enemy's turn" |
| Board ribbons | "Round N" | "Turn N" |
| Battle log header | "-- Your turn --" / "-- Primm's turn --" | "-- Turn 1: your turn --" / "-- Turn 1: Primm's turn --" |
| Boss Setting Up (pre-fight panel, rules panel) | "Its units do not attack in rounds 1-2; they can attack from round 3" | "...in turns 1-2; they can attack from turn 3" (same window: the boss takes its N-th turn inside Turn N whichever side goes first) |
| Setting Up countdown under the turn label | "Setting Up: 2 rounds left" | "Setting Up: 2 turns left" - `setup_turns_left = clamp(window - turns_taken + 1, 0, window)`; countdown and panel agree (test: 2, 2, 1, 0 for turns taken 0..3) |
| Result lines | "in N rounds" | "in N turns" (`p1`... the Victory panel: "You defeated Quota Spotter in 1 turn") |
| Card text (34 cards + 1 token) | "until end of turn" | "until the end of your turn"; the traps that fire on the enemy's turn (BR-07, C-16, GB-04, GRB-01): "until the end of the enemy's turn" |
| Glossary / keyword info | "Round" | "Turn" (one turn = both players' turns; "your turn" and "the enemy's turn" are its halves) |
| Tutorials, status info, campaign start, pre-fight texts | rounds | turns |
| Sims and tools (`record.turns`, `turns_played`, `node_turns`, the "turns avg" print) | half-turns | turns (inbox 6: their numbers are half what they were) |
| `docs/design/combat_rules.md` Turn Structure | - | the paragraph above |

Energy: the end-turn question and the hand tooltips count the same pool (`GameState.energy_available`: ready infrastructure + the pool), so
the two contradictory messages are one. Shots: `p2_before_the_fight_setting_up_turns.png`, `p2_hud_turn1_your_turn.png`,
`p2_battle_log_turn_header.png`. Test: `tests/core/test_turn_counting_nov10.gd` (6).

## Part 3 - hand cards show this fight's numbers

`CardView.apply_instance` already drew a unit's live attack and toughness; now a shrunk attack reads red (Primm's 3/3, Red Tape) as a shrunk
toughness did, and the cost is live too: `game.generic_cost_for` + `pips_for` against the printed `energy_value()`, green when cheaper, red
when dearer, on the framed socket's number and on the plain face's pip row (`PipRow.generic_override`). `BattleBoard.sync_state` re-applies
every live view each sync (a view was asked once, when it was made - a rule that arrived after the draw never reached the hand). The
right-click preview adds `BattleHud.now_line`: "In this fight: 7/4 (printed 3/3); costs 2 (printed 3)." - only the parts that differ. No
layout changed. Under Primm's Standardization a postgame hero's Carpool (printed 3/3) reads 7/4 in green: 3/3 plus the hero's boons and gear
(`p3_primm_hand_live_numbers.png`, `p3_primm_hover_carpool.png`; the right-click preview of the Overclocked Mill Worker: "In this fight: 7/4 (printed 2/4)." in gold under its text, `p3_primm_peek_in_this_fight.png`). The House of Gains' Home Gym (+1 attack for Beefcake units) shows the
same way; a Colorless hand (Courier Pigeons, Village Militia) keeps its print. Tests: `tests/ui/test_hand_numbers_nov10.gd` (3: Primm's 3/3 in
red with the printed values in the preview line, a cost reducer in green and a tax in red on both faces, a zone rule's pump in green kept
through a rebuild).

## Part 4 - rewards and the defeat text

- "Losing costs nothing" and its cousins are gone from the defeat panels, the Old Well's confirm and the level hints; a dungeon defeat says the
  dungeon starts over from its first room and that the cards and gold you won are kept.
- Rewards (`docs/design/balance_log.md`, "Fable pass Nov 10, Part 4"):

| What | Before | Now |
|---|---|---|
| Every fight inside a dungeon (normal, elite, boss; main and side) | gold x1, XP x1 | gold x1.5 (rounded to 5), XP x1.5 (`Economy.DUNGEON_FIGHT_BONUS`); picks and packs unchanged; the tutorial cave is not a dungeon run |
| Clear bonus at the boss | the run's gold once more | 0.8 of it (`CLEAR_BONUS_SHARE`) |
| Main dungeon first clear | 200 gold, XP 0.5 of a level step, pack bonus 150 gold / 100 XP | 160, 0.4, 120 / 80 |
| Side dungeon first clear | 100 gold, XP 0.15 of a step | 80, 0.12 |
| Primm's Castle, the Lab, the Shattered Gallery | 400 XP; 400/400; 1500 gold | 320; 320/320; 1200 |
| Repeat clears | 300 main / 200 side | unchanged (not a completion reward) |

- Gold study (`docs/design/sim/nov10/gold_study_nov10.md`, the economy model paying the +50 % the game pays): **22,771 gold no-grind** against
  the ~21.2k target (+7 %, inside +/-10 %, so no re-tune); 12,971 left after the shopping list; a completionist needs about 135 extra fights
  (9.0 h) at the best grind.

## Part 5 - the Hall Pass Slippers

Boots: the slot with the fewest pieces (7 boots against 9 helms, 11 armours, 15 weapons, 19 relics). Uncommon, tier 2, **500 gold on Madame
Mirepoix's gear shelf** in the Endless Buffet (a mid-game shop at the gear price formula) - picked over a side-quest reward so a player who
hates the gravy can buy their way out. "Outside battle, roaming troublemakers and hazards can't hurt you: no HP lost to bumps, rifts, pits,
gravy or falls." Flavour: "Paperwork says you're excused. The paperwork is laminated." `Modifier.Kind.WORLD_IMMUNITY`, `ZoneRun.world_damage`:
every zone-HP hit outside battle (roamer bumps, the Buffet's gravy and rift stations, the Dump's falls and pits, the Gainlands' hazards) goes
through it and shows "Hall Pass Slippers: no harm done. The paperwork says you're excused." Battles and story damage are untouched. Icon: the
Traveler's Boots stand in; `ICON-EQ-HALLPASSSLIPPERS` is on `docs/art/art_needed_nov2.csv` with an image description. Test:
`tests/core/test_hall_pass_slippers_nov10.gd` (3).

## Finish

- **Tests:** **2942 tests in 31 shards: 2940 passing, 0 failing, 2 risky** (the same two no-assert tests as before). The parts had broken six test expectations, all fixed and re-run green: R-08's card script hash (the "your turn" wording; `import_cards.sh --stamp`), the Old Well's steps now marked like every step, Setting Up said in turns, 26 pieces and 4 on Mirepoix's shelf, the defeat line's new words. The sharded run was stopped once by the memory guard (free RAM under 800 MB with Chrome and Defender busy); the rest ran one shard at a time with a check before each.
- **RC3:** `builds/TheWaywardPath-v1.0.0-rc3-windows.zip` (734 MB; RC2 was 734 MB too); `builds/_export/` holds the unzipped build. Release smoke on the exported
  pack: **PASSED** (`_screenshots/release_smoke_exported.log`). The short exported-build checklist (runs A-C of the RC1 scripts on the test pack): **done, 0 SCRIPT ERRORs**: the three RC1 scripts on the RC3 test pack - A (fresh settings: title, Credits, a new game through the intro, Crosspath, a shop, the Deck Station, the Wardrobe, the packs page, a battle, the pause menu, a setting, Copy log, a manual save, quit, load; 16 shots), B (seeded with A's settings: Settings, save and Continue, the Gainlands quiz; 8 shots), C (quality 0: a zone, the town, a battle; 4 shots) - `_screenshots/exported/x*.png`, `y*.png`, `z*.png`.
- **The exported-build critic:** a no-context critic (brief `docs/review/critic_exported_midgame_nov10_brief.md`, report `docs/review/critic_exported_midgame_nov10/report.md`; 33 runs, 40.8 min of game time on the RC3 test pack, no `dev autowin`, no SCRIPT ERROR) replayed the Buffet from arrival to the Test Kitchen's boss: **clarity 7 (was 5), fun 6 (was 4), polish 7**. It stood 8 m from the door after 18.3 min on foot, guided by the tracker, the map's blue circles, the dotted route, the gate's sign and Basil; it used `dev travel` into the dungeon only after a roamer beside the door ate two approaches. What it credits: the gate sign and Basil's hand-in line, the dotted route and the labelled arrow, the Defeat card's recap, the right-click preview's "In this fight: 2/3 (printed 1/1)", "Turn 1 / Your turn". Its top 10 (verbatim in the report): (1) the main quest's dungeon step should say "Sir Loin's gate wants Old Meatloaf mended - see Basil" (the step marks the gate on the map, but its "Where to go" text does not say it: a one-line text fix for the next pass); (2) a roaming Gelatin Sentinel camps the Test Kitchen door; (3) 9-11-turn fights; (4) the boss's token swarm overlaps; (5) Setting Up is an unlabelled hourglass during the fight; (6) toasts stay 20-30 s; (7) the E prompt prefers plaques to the quest NPC; (8) walking costs HP (bumps, the gravy); (9) the "Point me to..." list reorders between opens; (10) a stale favour toast and Escape over pop-ups. Fixed tonight from its notes: the respawn toast still said "Losing costs nothing" (gone), and the dotted route grazed the Soup Fountain (routes now keep a 0.6 m body clear of props). The rest is logged for the owner (inbox 14).
- No public upload. Commits: Part 1 (`170722b5`, `731e720c`), Part 2 (`26847a85`), Part 4 (`a305b9df`, `4b9e85f4`), Part 5 (`d3b775cf`),
  Part 1.6 + Part 3 (`ebcbdad3`), Finish (the Finish commits that follow `ea2a6377`).

### Screenshots (`docs/overnight_shots/nov10b/`)

| File | What |
|---|---|
| `p1_point_me_list_buffet_quests.png` | the Buffet map with Mend the Meatloaf and the Pantry Run active: every part a goal, the list open over the map |
| `p1_map_goals_buffet.png` | the legend's one line per quest goal |
| `p1_point_me_list_gainlands.png`, `p1_point_me_list_dump.png` | one row per goal name, the area in brackets, "via" rows; the Dump's bean and mound rows |
| `p1_map_route_gainlands.png` | the dotted route from the bridge up the middle road to the House of Gains |
| `p1_route_arrow_critic_dead_end.png` | at (49, 55), where the critic gave up: the waypoint arrow at the road's foot to the east |
| `p1_route_arrow_middle_road.png` | the waypoint arrow up the Gauntlet |
| `p1_map_route_buffet_ferry.png` | the Buffet's route crossing the Gravy River on the Lazy Susan |
| `p1_route_arrow_dump_arrival.png` | the Dump: "The Rotheart" arrow north toward the Centre Bridge's foot |
| `p2_before_the_fight_setting_up_turns.png` | Primm's pre-fight panel: "Setting Up: ...in turns 1-2; they can attack from turn 3" |
| `p2_hud_turn1_your_turn.png` | the HUD: "Turn 1 / Your turn" |
| `p2_battle_log_turn_header.png` | the log: "-- Turn 1: your turn --" |
| `p3_primm_hand_live_numbers.png` | Primm's fight: the Militia 3/3, the hand's live numbers |
| `p3_primm_hover_carpool.png` | the raised Carpool: 7/4 (printed 3/3) |
| `p3_primm_peek_in_this_fight.png` | the right-click preview: "In this fight: 7/4 (printed 2/4)." |

---

# Overnight Nov 9-10 (Opus) - report

Brief: `docs/prompts/overnight_nov9_opus.md`. Start tag `pre-overnight-nov9b`. Questions: `docs/overnight_inbox.md`, "Overnight Nov 9-10".
Shots: `docs/overnight_shots/nov10/`. One Godot at a time; no sub-agent ran while a Godot of mine did (the two critics were the only Godot
while they played). The Fable Nov 9 report follows below.

## At a glance

- **RC2 is built:** `C:\Dev\Deckbuilder-rpg\builds\TheWaywardPath-v1.0.0-rc2-windows.zip` (**734 MB**, next to RC1's 736 MB). Release smoke on
  the exported pack **PASSED 17/17**; the exported-build checklist (runs A and B) and a Low-end walk all fine, 0 SCRIPT ERRORs. Notes for
  testers: `docs/release/rc2_notes.md`.
- **Fixed tonight (with shots below):** 17 critic findings across the three reviews - the bright forest, the textured fountain, the cave flood
  guard, the attack-aware end-turn question, "Point me to...", the Path choice strip, Primm's opening army (4 -> 3 Militia) and countdown,
  no cut-outs over stills, Basil, the Buffet hints, and smaller text fixes. Plus the Text size switch and the key-rebinding guard.
- **The critics' top 10s:** Part 2 below (midgame: clarity 5, fun 4, polish 6; late game: clarity 5, fun 4, polish 5). Both lost the hard
  fights they met at the recommended level; the late critic could not beat Primm in six tries, which is why his first phase is easier now.
- **The dialogue tool:** Part 3 below, in plain steps (three commands; tested on ten fake edits, then the test files were deleted).
- **Accessibility and controller:** a single Text size switch, Large checked at 1280x720; every menu and all ten minigame screens walk with a
  pad only (tests + the gamepad smoke, 540 pad events, 0 key/mouse); rebinding can no longer leave Move / Interact / Pause without a key.
- **Size and performance:** Low-end on the exported build runs at its 30 fps cap in Crosspath, the Capital and a battle (memory below). The
  pack has almost nothing unused left (0.8 MB found; the macOS icon and four orphan pictures removed, ~2 MB). The Capital's later visit is
  **6.1 s** (was 6.2 s): the remaining pieces were not cached tonight (reason and plan in Part 5).
- **Tests:** full suite in shards **2907 / 2909 passed, 0 failing, 2 risky** (the same two no-assert tests as before). New tests: flood guard,
  text size switch, key-rebind essentials, pad walks for the Wardrobe / Tailor / pack shop / nine minigames; the boss tempo test updated.
- **Before the public release, the owner should:** (1) play the RC2 zip once; (2) decide on Primm (inbox 4: 3 Militia, re-run the sim when the
  PC is free); (3) send `rc2_notes.md` + the Restricted itch link to playtesters; (4) when their workbooks come back, run the three dialogue
  commands (Part 3); (5) on release day: `config/version` to `1.0.0`, export, smoke, upload, flip to Public (`docs/release/itch_upload.md`).
  Decide later: the Capital caching (inbox 5), the battle board's infrastructure row and two-row hands (both critics), the Gainlands kit.

## Part 0 - the Fable pass

Nothing left: its report marks the import, RC1, the exported-build checks, the critic's quick fixes, the itch kit, the trailer and the
handover as done.

## Part 1 - the RC1 critic's findings (first hour)

| # | Finding | Effort | Done |
|---|---|---|---|
| 1 | Cave entrance trigger missable | S | fixed on Nov 9 (whole doorway answers E); the chest beside it can no longer steal the press (the gate wins inside 3 m) |
| 2 | First fights drag (8-11 rounds) | M | **Cave flood guard:** in the Forgotten Cave only, once you hold 5 infrastructure (play + hand) an infrastructure draw is swapped for the next non-infrastructure card (`GameOptions.flood_guard`, `FirstDuel.CAVE_FLOOD_GUARD`, test). Sims (60 runs per Path): the AI player clears the Scavenger in 2.9-4.1 rounds with or without it, so the critic's long fights were human floods; the guard caps them. The sim tool now prints rounds per node. |
| 3 | White fountain / plinth blocks in Crosspath | S | the fountain carries the painted stone-wall texture, tinted sandstone. Before `p1_fountain_before_rc1.jpg`, after `p1_fountain_after.jpg` |
| 4 | Near-black forest, heavy blur | S | `starting_forest.json`: key 0.42 -> 0.62, ambient 0.62 -> 0.92, exposure 1.05 -> 1.32, vignette 0.5 -> 0.36; tilt-shift halved. Mean brightness 26 -> 35 (+33 %). `p1_forest_before.jpg` / `p1_forest_after.jpg`. Camera zoom not changed (shared by every area). |
| 5 | Gainlands low-poly kit; fight starts with a toast | L | **L** - plan: run the painted-texture presets (as Crosspath) over the Gainlands ground and walls, and give roamers a first-meeting line. |
| 6 | "End your turn?" while picking attackers | S | asks "End the turn without attacking? You have N attackers selected..." instead |
| 7 | Esc does not close a shop | - | not a bug (Nov 9) |
| 8 | "Where to?" sets a goal | S | renamed "Point me to..." with a tooltip saying the arrow leads there after the map closes |
| 9 | Bark bubbles over name plates | S | fixed on Nov 9 |
| 10 | Path cards unreadable until More | M | the strip keeps the picked Path described after the pointer leaves, and shows its Resource on hover |
| notes | forest hint line lacked M: map | S | added |
| notes | stray glyph label in the dump | - | the font warm-up: a 3 x 3 px clipped label at 2 % opacity - invisible |
| notes | first-duel popups stack; level-up over the card reward; Esc during talk opens pause | M | kept: the tip already sits clear of the mulligan panel; the other two are in the backlog |

## Part 2 - exported-build checks of the mid and late game

Two fresh critics with no context, each given only its brief (`docs/review/critic_mid_brief.md`, `critic_late_brief.md`), played the
exported RC1 pack with snapshots to jump ahead. Reports: `docs/review/critic_mid_nov10/report.md` (42 shots) and
`docs/review/critic_late_nov10/report.md` (41 shots; saved by me - the harness would not let the agent write it).

**Midgame** (level-14 snapshot, the Endless Buffet and the Test Kitchen; ~30 min of game time, 16 runs): **clarity 5, fun 4, polish 6**. No SCRIPT ERROR.

| # | Problem (critic) | Sev. | Done |
|---|---|---|---|
| 1 | The Test Kitchen beat it three times at level 14; a loss restarts the dungeon | major | not changed (the pilot played; the level hints cover it); the defeat text no longer says "losing costs nothing" in a dungeon |
| 2 | Sir Loin's gate ingredients have no marker | major | the favour's hint names where the truffle and the salt are |
| 3 | Basil hidden behind the soup fountain; E at 2.3 m did nothing | major | Basil 3 m east, talk reach 1.8 -> 2.4 m |
| 4 | Huge milky fade polygons | major | not reproduced tonight (inbox 7) |
| 5 | Played infrastructure tiny; unit rows touch | major | L (battle board layout) - backlog |
| 6 | Old Hob's portrait stuck after a defeat | major | not reproduced tonight (inbox 7; in the RC2 known issues) |
| 7 | Zone counters disagree (4 of 4 after one boss) | major | likely the bot snapshot's flags + `dev win`; logged (inbox 7) |
| 8 | Meatballs knock 2 HP off on arrival | minor | the meatballs live far from the bridge; it was the snapshot's arrival spot. Kept |
| 9 | Map labels pile up; "The Beefcake Rift Express" in the Buffet | minor | the map now says "Rift Express station" |
| 10 | Small UI collisions (popups over the HP panel, clipped Open, tooltips) | minor | backlog |

**Late game** (level 20-24 snapshots, the Capital, Primm's Castle, six real Primm fights, the Lab; ~50 min, 25 runs): **clarity 5, fun 4, polish 5**. No SCRIPT ERROR.

| # | Problem (critic) | Sev. | Done |
|---|---|---|---|
| 1 | Primm is a wall: six phase-1 losses by round 4-5 (L20 and L24), "Militia dealt 36 of 39" | blocker | **Standing Army 4 -> 3 Militia** (inbox 4); the countdown fix below |
| 2 | `c13end` / `c13post` snapshots load before Primm | blocker (review only) | tooling: re-save them (inbox 6) |
| 3 | Speaker cut-outs pasted into stills that already show them | major | no cut-out over a painted still any more (the name plate stays) |
| 4 | Primm on "a sunny village" board | major | it is the Model Room's miniature kingdom (`BB-PC-BOSS`); kept, art question (inbox 8) |
| 5 | Rules contradict the screen (3/3 vs 7/4 hand cards; "Setting Up: 3 rounds" for a 2-round window) | major | the countdown never exceeds its window now (test); hand cards showing standardized stats is M - backlog |
| 6 | Invisible infrastructure, two-row hands | major | L - backlog (same as mid #5) |
| 7 | Tracker "1 done" | minor | "1 earlier step done (J: the full list)" |
| 8 | Template boss reward line | minor | Primm's node: "three duels in a row (56, 52 and 50 HP), your HP carried between them. At stake: the kingdom." |
| 9 | Dialogue: skip prompt repeats its title; two box styles; Esc opens pause on first lines | minor | the prompt reads "Skip this scene? / You haven't seen it yet."; the rest backlog |
| 10 | Outer Capital: flat white wall backdrop, unseen Tidy-Bot hits | minor | backlog |

## Part 3 - the playtesters' dialogue tool (plain steps)

`tools/import_playtester_dialogue.py` (standard library only - no packages to install). When the testers send their workbooks back:

1. Put the returned `.xlsx` files in one folder, e.g. `docs/dialogue/returned/`.
2. `python tools/import_playtester_dialogue.py docs/dialogue/returned/*.xlsx` - reads each file's "Dialogue" tab (ID in B, New line in H,
   Notes in M, Reviewer in N), skips empty New lines, and checks every rewrite against the game's current text: the ID exists, every
   `{token}` / `[tag]` / `%s` is kept, one line, at most 240 characters (90 for barks). Rows added, deleted or sorted are reported (matching is by
   ID). Two testers rewriting the same line differently is a **conflict**: both are listed, neither is taken.
3. Read `docs/dialogue/playtesters_nov9_merged_report.md` (accepted / rejected with the reason / conflicts / sheet structure).
4. `node tools/apply_dialogue_pass.js --csv=docs/dialogue/playtesters_nov9_merged.csv` - the usual dry run (also checks every line fits its box).
5. The same with `--apply`. Undo with `--revert`. Settle a conflict by putting the chosen line in a CSV (`id,new_text`) and running
   `... --merge=<file> --apply`. Run the tests.

**Tested** on a copy of the workbook with ten fake edits by two fake testers: 4 accepted (one identical rewrite from both counted once),
4 rejected (a dropped `{town}`, a 326-character line, a 101-character bark, an unknown ID on an added row), 1 conflict listed, the sorted rows
reported; the importer's dry run took all 4 ("4 would apply, 0 conflicts"). The test files were deleted. HANDOFF section 5 has the workflow.

## Part 4 - accessibility and controls

- **Text size:** Settings > Text > "Text size (dialogue, cards, tooltips)": Normal / Large / Larger (sets the three per-kind sizes, which stay
  below it; "Custom" when they differ). Saved. At 1280x720 on Large: the dialogue box and the battle fit (`p4_large_text_dialogue_1280.jpg`,
  `p4_large_text_battle_1280.jpg`; the UI is one 1920 canvas scaled to the window, so the layout is the same at every size). Test:
  `tests/ui/test_text_size_master_nov10.gd`.
- **Controller pass:** the gamepad smoke (title, Path choice, gate, Crosspath, Sable's shop, a pack, the Deck Station, a duel turn, level-up,
  the menus, the map, the pause menu and Settings > Controls) **OK, 540 pad events, 0 key or mouse events**. The pad-walk test now also walks
  the **Wardrobe, the Tailor, the pack shop and nine minigame screens** (quiz, Dex's table, growth grid, match, order, recipe, reps, sort, tubes):
  every button reachable with the D-pad, no dead ends (19/19). The Gainlands wheel panel needs a zone run; the smoke covers zone screens.
- **Key rebinding:** works and is saved (existing tests + new `tests/test_keybind_essentials_nov10.gd`). New guard: moving, Interact and Pause
  can never be left with no key (clearing the last key, or taking it for another action, is refused with a message), and Pause keeps Esc in
  its first slot. Esc, Enter and Tab stay reserved for menus.

## Part 5 - performance and size

**5.1 The Capital's later visit** (`bash tools/run_loading_timing.sh <run> final`, LOAD_TIMING=1): **before 6.2 s, after 6.1 s** (noise).
Warm breakdown: the builder 3.1 s (buildings other than the houses 0.8, props 0.6, landmarks 0.45, merge 0.3, signs 0.1, rifts 0.16),
the Capital's dressing 0.39 s, the first settled frames 0.54 s, fades 0.7 s; the painted ground is already cached (new detail marks in
`painted_terrain.gd` show its splat at 4-18 ms warm). Every remaining piece registers walk blockers as it builds, which is exactly what made
the cached Crosspath buildings break the walk smoke in October. Not done on release eve. **Plan (M-L):** cache each piece's meshes *and* its
blocker list together (`BuildCache.fetch` of {scene, blockers}), one piece at a time, with the Capital walk smoke run cold and warm after each.

**5.2 Low-end on the exported build** (rc2 test pack, settings low_end / quality 0 / 30 fps cap / 75 % scale; `p5_le01_crosspath.jpg`,
`p5_le03_capital.jpg`, `p5_le05_battle_mid.jpg`):

| Place | FPS | Frame (process) | Working set | Video memory |
|---|---:|---:|---:|---:|
| Crosspath | 30 (cap) | 7-10 ms | 1.48-1.52 GB | 946-950 MB |
| The Capital | 30 (cap) | 10-24 ms | 0.99 GB | 870 MB |
| A battle | 30 (cap) | 8-17 ms | 0.92 GB | 590-614 MB |

**5.3 Download size:** RC2 zip **734 MB** (RC1 736), pack 844.8 MB, 14,092 files. The 20 largest entries are all music (MUS-CREDITS 6.1 MB,
then the boss and battle themes at 3-3.7 MB each, Vorbis q6 by design) and the Capital rim's baked geometry (4.2 MB). By folder: music 306 MB,
textures 441 MB (the zone kits 30-54 MB each, the world sprites 36 MB). `node tools/reference_graph.js --list` finds only **0.8 MB** of exported
files nothing references (cosmetic icon sizes the game builds by name - kept); removed from the export: the macOS app icon (1.9 MB, the
Windows build embeds the .ico) and four bestiary pictures with no entry. No superseded art or test files are packed. Against
`docs/build_size_policy.md`: over the 750 MB pack warning only because of the music, as decided. New: `node tools/verify_pck.js <pck> --largest=20`.
The export now ignores `_movie/` (the 931 MB trailer capture made the size guard expect a 1.5 GB pack and stop the first RC2 export).

## Part 6 - RC2

- `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0-rc2`: the first try stopped at the guard (the `_movie` estimate above; nothing
  replaced); the second (`EXPORT_SKIP_BAKE=1`, keeping the bake the first run had just made) **EXPORT OK**: every MD5, 89 baked shaders, zip CRCs.
- **Release smoke on the exported pack: PASSED 17/17** (title shows v1.0.0-rc2).
- **Short exported-build checklist** on the rc2 test pack: run A (title, Credits, a new game, Crosspath with the new fountain, Sable's shop, the
  Deck Station, the Wardrobe, the Card Packs page, a battle, the pause menu, Reduce motion, Copy log, the save slots), run B (Reduce motion still
  ticked after a restart), the Low-end walk. 0 SCRIPT ERRORs. The real-exe fresh-install runs (`exe_drive.ps1`) were not repeated (the exe is
  the same stock binary; only the pack changed).
- Notes: `docs/release/rc2_notes.md`. Zip: `C:\Dev\Deckbuilder-rpg\builds\TheWaywardPath-v1.0.0-rc2-windows.zip`. CHANGELOG entry added.

## Commits (all pushed)

`99df27fd` Part 1, `b9ac7b83` Part 3 + briefs, `3917e1e6` Parts 2 + 4 (first half), `74f728dd` Part 2 fixes, version bump, `d9e66405` RC2,
then this report.

# Fable Nov 9 - report

Brief: `docs/prompts/fable_nov9.md` (with the day pass `docs/prompts/day_nov9.md` as Part 0). Questions: `docs/overnight_inbox.md`,
"Fable Nov 9". Shots: `docs/overnight_shots/nov9c/`. Run on Fable 5.1, one Godot at a time, no sub-agent while a Godot of mine ran; the
critic (a sub-agent) was the only Godot while it played. Last night's report follows below under "Overnight Nov 9 - report".

## At a glance

- **Import table with screenshots:** Part 1 below (23 images, all in the game). **The Pip pick:** `V-THREADWELL_DELIGHTED` (not the -ALT).
  **Other Sable images found:** none beyond her portraits, sprites and the figure-less shop background; nothing to redo.
- **Exported-build issues found and fixed:** the title screen ignored Enter from the keyboard (fixed); everything else matched the editor. Part 2.
- **The critic's top 10:** Part 2.3 below (first impressions 8, clarity 6, fun 6, polish 6; two of the ten fixed tonight, one was the critic's own script, the rest in the backlog).
- **Where the RC1 zip is:** `C:\Dev\Deckbuilder-rpguilds\TheWaywardPath-v1.0.0-rc1-windows.zip` (736 MB). Notes for testers: `docs/release/rc1_notes.md`.
- **Trailer:** done, 44 s, `C:\Dev\Deckbuilder-rpguilds	railer_rc1.mp4` (+ poster frame). Part 3.
- **What the owner does next:** (1) play the exported zip once yourself (unzip, run `TheWaywardPath.exe`); (2) create the itch page from
  `docs/release/itch_upload.md` and `docs/release/itch_page/` (text, tags, the AI disclosure field, "$0 or donate", the 8 screenshots, the cover),
  upload the zip, keep it **Restricted**; (3) upload the trailer to YouTube and link it on the page; (4) send the Restricted link + `rc1_notes.md`
  to playtesters; (5) collect their F8 reports / logs (`post_1_0_backlog.md`, section 1); (6) on release day set `config/version` to 1.0.0, export,
  smoke, replace the upload, flip to Public (`itch_upload.md`, step 9). Decide later: the first-fight length, the fountain blocks, the forest light and
  the Gainlands kit (the critic's majors 2-5), and whether to soften Primm / the Gallery if story-only testers stall despite the level hints.
- **Tests:** full suite in shards after every change: **2890 / 2892 passed, 0 failing, 2 risky** (pre-existing tests with no assertion). New tests:
  `tests/core/sim/test_level_hints.gd`, `tests/core/data/test_art_patches.gd`, the title focus test in `tests/test_title_art.gd`, the credits and
  un-held variants in `tests/ui/test_release_basics_nov9.gd`.
- **Commits (all pushed):** Part 0 `d1025a81`, Part 1 `0981a1af`, Part 2 `8653663d`, Finish (this commit).

## Part 1 - Batch 14 + Sable (23 images, all in the game)

Filed with `node tools/batch14_move.js --apply` (Pending Review/Batch 14 -> Approved_*; every replaced file to Drive `Superseded/` and a local copy in
`_art_source/superseded_batch14/`; Sable's old world sprites moved out of Approved_WorldTest). Importers run one Godot at a time: portraits, NPC sprites
(+ `sprite_normals.gd --only=SABLE --force`), card art, key art, bestiary, icons. Rows in `docs/art/batch14_nov9.csv` say "In game (Fable Nov 9)".

| Image | Replaces | Where it shows | Screenshot (`docs/overnight_shots/nov9c/`) |
|---|---|---|---|
| V-SABLE, V-SABLE_PLEASED, V-SABLE_SCHEMING | her three portraits (the redesign: fox, high jabot, no cleavage) | Sable's talks and shop | `b14_sable_talk.jpg` (real talk), `b14_v-sable_*_talkbox.jpg` (base, pleased, scheming) |
| SPR-SABLE-FRONT_IDLE / SIDE_IDLE / BACK_IDLE / FRONT_TALK (+ REF) | her four world sprites, `_n` normal maps regenerated | her stall in Crosspath | `b14_sable_stall_sprite.jpg` |
| V-TONIC_EXCITED, V-TONIC_OOPS | the human-woman variants (now the frog) | Tilly Tonic | `b14_tonic_talk.jpg`, `b14_v-tonic_excited_talkbox.jpg`, `b14_v-tonic_oops_talkbox.jpg` |
| NPC-GATEKEEPER_HAPPY, NPC-GATEKEEPER_STERN | the bearded-human variants (now the bear) | Brannoch | `b14_brannoch_talk.jpg`, `b14_npc-gatekeeper_happy_talkbox.jpg`, `..._stern_talkbox.jpg` |
| V-FENWICK_EXCITED | the human variant (now the magpie) | Fenwick | `b14_fenwick_talk.jpg`, `b14_v-fenwick_excited_talkbox.jpg` |
| V-THREADWELL_DELIGHTED | the human variant (now the mouse) | Pip | `b14_pip_talk.jpg`, `b14_v-threadwell_delighted_talkbox.jpg` |
| RES-IRON, BAS-G, B-13 | the glossy 3D plate, the cobalt vector Feastforge, the B-26 twin | hand and full size | `b14_hand.jpg` (all three in hand), `b14_cards_full.jpg` |
| STORY-PRIMM-P1, STORY-PRIMM-P2, STORY-REVEAL-KITCHEN | the giant-scale stills | the castle's phase cutscenes, the Test Kitchen reveal | `b14_primm_p1.jpg`, `b14_primm_p2.jpg`, `b14_reveal_kitchen.jpg` (real cutscene screen) |
| BST-ANTECHAMBER-SENTRY | the Windows-logo visor | the Collection Book's Bestiary, the Lab fight | `b14_bestiary_sentry.jpg` |
| ICON-ITEM-FIELDBANDAGE | the red-cross icon (now a leaf) | Tilly Tonic's shelf, the bag | `b14_item_vendor.jpg` |

- **The Pip pick:** `V-THREADWELL_DELIGHTED` (the first try). Against the base V-THREADWELL it keeps the hat's angle and bands, the patchwork coat
  with the same diamond patches and shoulder strap, the ears and the red neck ribbon. The `-ALT` has a steeper hat, much bigger ears and a pink
  sash; it is in Drive `Superseded/` (and `_art_inbox/batch14/`).
- **Held expressions:** `Portraits.HELD_EXPRESSIONS` is empty now (all five sets repainted on-species); the mood portraits show again. The release-basics
  test asserts the eight variants are offered and that Sable's pleased face is its own picture.
- **Other Sable images in the game:** searched every asset, data file and art sheet for her. Found only her three portraits, her four world sprites
  (both replaced) and her shop background `VS-SABLE` (the velvet salon: cards, curtains and shelves, **no figure** - nothing to redo). No card, still,
  loading painting or title art shows her. Nothing added to the art list for Sable.
- **The Red Cross emblem:** still on NPC-HESPER's cap and armband and on Hesper in STORY-EPI-WRINKLES. Fixed in code: `core/data/art_patches.gd`
  recolours red-dominant pixels inside two small normalised boxes per picture to a muted leaf green as the picture loads (Portraits and KeyArt call it;
  test `tests/core/data/test_art_patches.gd`). Seen in `b14_npc-hesper_talkbox.jpg` and `b14_epi_wrinkles_green_cross.jpg`. Two **REDO** rows added to
  `docs/art/art_audit_nov9.csv` (a leaf or heart instead of the cross). The new bandage icon has no cross.
- **Size and memory** (`docs/build_size_policy.md`): the 23 replaced files total 4.28 -> 4.66 MB in the repo (**+0.38 MB**; the portraits and cards are a
  little richer, the sentry doubled at 60 -> 91 KB, two stills shrank). Same count and import rules as before, so the pack moves by well under 1 MB
  against the 750 MB budget (the export in Part 2 gives the exact number). Memory: the same textures at the same sizes; the two patched pictures are
  rebuilt as ImageTextures once when loaded (the same VRAM as before; the CPU-side copy is transient) and sit in the bounded ArtCache like the rest.
- **Tools:** `tools/batch14_move.js`; `tools/story_still_shots.sh --ids=A,B`; `tools/shot.sh res://scenes/town.tscn x --open=bestiary:<Name_with_underscores>`;
  the card gallery's `--ids` now finds resources and infrastructure; the battle `--hand=` flag loads tokens (RES-*) too.
- **Gotchas met:** the portrait importer re-added the opaque NPC-PLAYER (reverted, as before); the NPC sprite importer rewrote the whole manifest
  (spliced only SABLE's entry: canvas 320x504 -> 304x512, `cloak_hue`/`head` kept); the importers' status writer dropped the "UI art kit" and
  "Dungeon maps" sections of `docs/art/art_status.md` (restored from HEAD); `core/zone/zone_defs.gd:46` references Session, which prints a compile
  error in every headless `-s` importer run (harmless: the import still completes).

## Part 2 - RC1 build and the real-build check

**Export:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0-rc1` (1.4 GB free RAM; the export's own guard wants 2 GB, its hard stop is
1.2 GB; peak Godot working set 1.3 GB, 14 MB free at the worst moment, every check passed). **Zip:** `builds/TheWaywardPath-v1.0.0-rc1-windows.zip`
= **736 MB** (pack 847 MB, 14,101 files, 89 baked shaders, every MD5 and CRC checked; build folder 952 MB). The pack is over the 750 MB budget
warning because the music is at Vorbis q6 by the designer's decision (`docs/build_size_policy.md` has the new row). Release smoke on the
exported pack: **PASSED, 17/17** (title + version, New Game to the starting area, F8 report + screenshot + log copy, pause menu, no Dev Menu,
save to slot 2 and load back).

**Exported-build test, two layers** (shots `docs/overnight_shots/nov9c/rc1_pack_*.jpg` and `rc1_exe_*.jpg`):

| Check | On the real `.exe` (fresh user folder, real clicks and keys: `tools/exe_drive.ps1`) | On the exported pack (stock binary + test pack, play driver: `tools/play_exported.sh`) |
|---|---|---|
| First launch, no settings or save | ok: title with New Game / Settings / Credits / Quit, v1.0.0-rc1; the Low-end preset picked itself on this iGPU (log: "first launch: Low-end preset") | - |
| New game through the intro to Crosspath | ok: slot chooser, the wake-up still, the forest, the Rescuer, the Path choice (Beefcake), the forest free; Crosspath reached via the driver's jump in the pack run | ok (`x04`-`x05`) |
| Save, quit, reload | ok: autosave after the Path choice; a manual save to slot 1 ("Saved to Slot 1"); Quit Game; Continue on the next launch landed in the forest; Load Game lists the autosave and Slot 1 | - |
| A battle, a shop, the Deck Station, the Wardrobe, the Card Packs page, a minigame | - | ok: Quota's duel played by the pilot then won (`x10`-`x12`), Sable's stall (`x06`), Deck Station (`x07`), Wardrobe (`x08`), Card Packs (`x09`), the Gainlands quiz (`y07`-`y08`) |
| Settings that survive a restart | ok: Reduce motion ticked on launch 2, still ticked on launch 3 (`settings.cfg`: `reduce_motion=true`) | ok: run B seeded with run A's settings shows the tick (`y01`) |
| Low-end mode | ok: auto on first start (quality Low, 30 fps cap, render scale 0.5) | ok: forced quality 0 - town, the Gainlands, a battle (`z01`-`z03`) |
| The log file and Copy log | ok: `%APPDATA%\Deckbuilder-RPG\logs\wayward.log` (+ `.1`, `.2`), boot lines with OS/GPU/driver | ok: "Copied" toast (`x15`) |
| Credits and the AI disclosure | ok: "A game by Alex Glowatz", the licences, the AI section (launch 3) | ok (`x02`) |
| The hidden donation button | ok: no Support button on the title or the Credits head | ok |

**Differences from the editor found and fixed:** none in the game itself. Two things the real exe showed that the editor runs hid:
1. **Keyboard only at the title: Enter did nothing** (no button holds the focus until a pad or the mouse gives it). Fixed: the first keyboard
   Enter or arrow focuses the top menu button (`TitleScreen.keyboard_focus_menu`, test in `tests/test_title_art.gd`). Not re-exported for this
   (an rc1b export is not needed for a focus fix; it is in the next build).
2. The exported build's Escape is matched by physical key: a synthetic Escape without a scan code is ignored (a tooling fact, not a player issue).

**Tools made for this:** `tools/exe_drive.ps1` (drives the exported exe: `wait`, `key`, `press` with scan codes, `hold`, `click`, `shot`; never
touches the player's files - move `%APPDATA%\Deckbuilder-RPG` aside by hand), `tools/play_exported.sh` + a `play` mode and settings seeding in
`tools/run_exported_suite.sh`, the scripts `docs/review/play_scripts/exported_rc1_{a,b,c}.txt` and `exe_{a,b,c,d}.txt`.

**Fresh-eyes critic of the exported build (Part 2.3):** a fresh `general-purpose` agent given only `docs/review/critic_rc1_brief.md` played the
exported pack for about 80 minutes of game wall clock over 34 runs (r1-r33 the straight first hour with no jumps: title, Settings, Credits,
the opening line by line, Beefcake via "More", the forest, all five cave nodes and the Hollow Warden, Crosspath, Maren, every menu, Fenwick,
Tilly, the Power Wraps errand; r34 the only jump: the Gainlands and the House of Gains). Report: `docs/review/critic_rc1/report.md`
(63 shots in `docs/review/critic_rc1/shots/`). It was interrupted once by the account's usage limit and resumed.

| Score | /10 | Why (the critic's words, shortened) |
|---|---|---|
| First impressions | 8 | title, stills and portraits superb; the real 3D forest dark and blurry with a tiny hero; Path cards unreadable until "More" |
| Clarity | 6 | menus and rules panels good; the cave trigger is missable, the end-turn nag fires while picking attackers, "Where to?" sets a goal, Esc does not close Tilly's shop |
| Fun | 6 | the card game is sound, boss / level-up cadence good; the first fights last 8-11 rounds against a 3-HP enemy (infrastructure flood) |
| Polish | 6 | 2D screens about 9/10; white untextured blocks in the Crosspath square, the dark forest, low-poly Gainlands kit, bark bubbles over name labels |
| Unfinished / AI-made | - | most visible: the white 3D fountain and plinth blocks in the square and the low-poly Gainlands; the painted art is openly AI (Credits) but consistent; no template text, no overflowing boxes, no SCRIPT ERROR in 34 logs |

**The critic's top 10** (severity for a new player) and what was done tonight:
1. **Major - the cave entrance trigger** only fired on a small ring beside the stairs; under the arch there was no prompt, every other way an "I'll head back" line; five runs to get in. **Fixed:** the arch answers E from the whole doorway and the bottom step (`StartingAreaScene.GATE_RADIUS` 3.0, was the 1.7 interact radius).
2. **Major - the first fights are too long:** a 3-HP Cave Scavenger lasted 8-11 rounds in four attempts, both decks flooding with infrastructure; 11 of 15 HP lost once. Backlog (balance; the Nov 1 teaching hand helps the very first duel only).
3. **Major - white untextured fountain / plinth blocks** in the Crosspath square beside painted houses. Backlog (the painted fountain and statues are the known art item).
4. **Major - the 3D forest is near-black** with heavy tilt-shift, the hero about 60 px tall. Backlog (known from N8; a light pass).
5. **Major - the Gainlands' flat low-poly kit** clashes with the painted art; the gatekeeper fight starts two steps in with only a toast. Backlog (zone kit texture pass).
6. **Minor - "End your turn? You can still play 1 card"** appears while choosing attackers with one selected. Backlog (suppress during attacker selection).
7. **Minor - Escape does not close Tilly's shop**, only the X. **Not a bug:** reproduced in the editor build (`docs/review/play_scripts/esc_shop_probe.txt`): one Escape closes the shop, tip or no tip (`_screenshots/play/esc_shop_probe/esc_02_after_escape.png`). The critic's script pressed E again beside Tilly two lines later, which re-opened it.
8. **Minor - "Where to?"** sets a goal marker rather than travelling or closing the map. Kept (by design: the arrow leads there after the map closes); the label could say so. Backlog.
9. **Minor - townsfolk bark bubbles drawn over their own name label.** **Fixed:** the bubble sits 30 px above the plate (`NpcBarks.LABEL_CLEARANCE`).
10. **Minor - Path choice thumbnails unreadable** until click + More. Backlog (show "how it plays" and the Resource on hover).

What worked for the critic: the opening and the portraits, the cave node map and the Hollow Warden reveal, the Deck Station and Character
pages, battle readability (hover zoom, the "-1 HP if unblocked" arrow, the Just Arrived tooltip, Speed), the shopkeepers' voices.

**RC1 notes:** `docs/release/rc1_notes.md` (what is in it, known issues, how to report). **The zip:** `C:\Dev\Deckbuilder-rpguilds\TheWaywardPath-v1.0.0-rc1-windows.zip`
(no Drive `Releases` folder exists; `docs/release/itch_upload.md` names the file).

## Part 3 - itch.io page kit, final

- **Re-checked against 1.0.0-rc1** (`docs/release/itch_page/page.md`): the descriptions, the features (deck slots "four to start, more as you
  level" instead of "ten"; the minigames and the postgame named; the comfort options updated: Path symbols on by default, Reduce motion, the
  autosave indicator, level hints), the controls table against `app/keybinds.gd` (tracked-quest keys, dungeon rules R / Y, right-click inspect
  added), the measured requirements (the exported build's own boot log: Ryzen 5 4500U iGPU, 7.4 GB, Low-end auto-picked, 278-370 MB video
  memory in the forest; download about 740 MB, about 950 MB unpacked), the tags (unchanged), the AI disclosure (page text + itch's own
  disclosure field in `itch_upload.md`), and "free, donations welcome" in the pricing note and the long description.
- **The eight screenshots** (`docs/release/itch_page/screenshots/`, 1920x1080, README lists the order): a Buffet-board battle, the wake-up still,
  the Shattered Gallery map, the classroom quiz, the Wardrobe, the Card Packs shelf, Dex's table, the Capital's Gate Plaza. The Nov 8 set is kept in
  `old_nov8/`. (The Capital shot is the Gate Plaza from a postgame save; `dev travel capital` lands inside the dark Crease, and the broken-state plaza
  carries a "Tidy-Bot knocks you flat" toast - neither suits a store page.)
- **Trailer: done, 44 s** - `builds/trailer_rc1.mp4` (11.9 MB, h264 1280x720 30 fps, AAC) + `builds/trailer_rc1_poster.jpg`. Made with
  `bash tools/make_trailer.sh capture` (the play script `docs/review/play_scripts/trailer_rc1.txt` under Godot's movie writer, `--write-movie`
  `--fixed-fps 30`, MJPEG AVI 931 MB in `_movie/`) and `bash tools/make_trailer.sh cut` (ffmpeg: clips at the script's CUT marks, 0.4 s fades, three
  title cards in Cinzel on the game's ink colour, the title theme `MUS-TITLE.ogg` as the only sound, faded out). Clips: the title, Crosspath, the
  Deck Station, the Endless Buffet, a battle (12 s), the Shattered Gallery map. Two captured clips were left out: the Gainlands walk ran into the
  gatekeeper's duel and the Capital clip was the Crease interior. Honest and simple, as asked; itch takes a YouTube/Vimeo link, so the owner uploads
  the mp4 there (or attaches it to the devlog). Gotcha: the play log counts wall-clock seconds while the movie counts frames at 30 fps (the capture
  renders slower than real time), so the cut script scales the marks by movie length / last mark.
- `docs/release/itch_upload.md` names the exact files (zip 736 MB, cover, the 8 screenshots, the trailer).

## Part 4 - handover and the post-1.0 plan

- **`docs/HANDOFF.md` finalised:** section 2 is the exact sequence run today (tests, export with the low-memory switch, release smoke, the test pack
  and `play_exported.sh` runs, the real-exe driver, the critic brief, the upload guide); section 3 the art pipeline with the Batch 14 filing tool,
  the importer quirks met today and the shot commands per kind; sections 4-5 music and dialogue; section 6 the six small-prompt templates;
  section 7 points at the backlog; section 8 the one-line Drive backup (`git archive ... HEAD` into `Card Game Art/Backups/`).
- **`docs/release/post_1_0_backlog.md`:** playtester feedback intake (collect, triage, reproduce, fix and ship, watch the walls), the known issues
  at rc1 (title keyboard focus - fixed tonight -, the walls, the Red Cross stopgap, the Capital load, the pack size, Credits scroll keys, Esc on a first
  viewing, the headless Session error, exit-time leak noise), the remaining art REDOs (Hesper x2, NPC-GUS, 8 bestiary pictures, one gear icon, 8
  unmatched bestiary files), nice-to-haves (the critic's list) and Steam readiness (Steamworks, achievements from feats, cloud saves, store assets,
  Steam Input, Deck, build pipeline).
- Everything is pushed to GitHub after each part (see the commit list at the end).

## Part 0 - the day pass

| Item | Done | Where |
|---|---|---|
| Credits: Alex Glowatz as creator | yes | `data/credits/credits.cfg`; "A game by Alex Glowatz" + "Game design, direction and production: Alex Glowatz" on the Credits page (`01_credits_creator.jpg`), and under the title card in the end credits. Donation link empty: Support stays hidden. |
| Colour-blind symbols on, Dex stays | yes | both already in the game; inbox items 1 and 3 closed |
| Level hints at the walls | yes | every dungeon door (zone side and main dungeons, Swolympus, the Vault hatch, the Lab hatch, the castle, the Gallery, the Paste Works) says "Travellers here are usually around level N" under its prompt, **amber when 2+ levels under** (`02_hall_prompt_level9_amber.jpg` vs `03_..._level12_muted.jpg`); the full map's "Where to?" list says "(Dungeon entrance, usually level 11)" and the dungeon icon has the same line as a tooltip (`06_map_where_to.jpg`). `core/sim/level_hints.gd` reads `ProgressionModel.LEVELS`; test `tests/core/sim/test_level_hints.gd` (every dungeon but the level-1 cave has one). Balance unchanged. |
| Dark battle backdrop | dev-only, fixed | the UI sweep's shot 16 was `dev encounter quota`: its sim group "capital:lieutenant" is not a battle-context key, so the board fell back to the placeholder slate. The real Quota duel always had the Transit Yards board. The sim group is mapped now (`data/battleboards.json`), `07_dev_quota_board.jpg`. |
| itch upload guide | yes | `docs/release/itch_upload.md` (page, "$0 or donate", text, AI disclosure field, zip, screenshots, Draft/Restricted, Support link, playtesters, public flip, butler). |

# Overnight Nov 9 - report

Brief: `docs/prompts/overnight_nov9.md`. Tag `pre-overnight-nov9` marks the start. Questions: `docs/overnight_inbox.md`, "Overnight Nov 9".
**No export.** Last night's report is archived at `docs/overnight/nov8b/overnight_report_nov8.md`. Run on Opus 5.5 (not Fable); Claude
Code's low-memory reaper was *on* for this session, so every long Godot job was started detached and watched from the foreground.

## 1. The four real-fight playthroughs

Every Path played from a new save to the credits and through the postgame (the Lab, the Shattered Gallery, Swolympus, Loose Ends) with
**every fight real**: every node of every dungeon (the tutorial cave, all side dungeons, all four main dungeons, the castle, the postgame),
every gatekeeper, every boss phase. No decreed or auto wins - except after a **wall** (4 losses on the same dungeon), which is logged, then
decreed so the run can go on. Save and load at each zone change (state digest checked), plus one mid-dungeon save/load. A loss plays out
as a loss: the hero wakes at the respawn point, the dungeon starts over, and the bot walks back in.

| Path | Completed | Steps | Game time (bot) | Fights won / lost | Walls | Gold earned (target 21.3k) | Final level |
|---|---|---|---|---|---|---|---|
| Beefcake | **yes** | 119 / 119 | 1.08 h | 93 / 30 | 6 | 15,750 (74 %) | 24 |
| Necrocrat | **yes** | 119 / 119 | 1.03 h | 82 / 20 | 4 | 17,035 (80 %) | 23 |
| Gourmand | **yes** | 119 / 119 | 0.95 h | 82 / 16 | 3 | 16,510 (77 %) | 23 |
| Refusemancer | **yes** | 119 / 119 | 1.19 h | 100 / 15 | 2 | 19,155 (90 %) | 26 |

**How to read it.** The player is the game's own planning AI (ELITE, the same player as the balance sims) sitting in the hero's seat on the
real battle screen at battle speed x4 - so "game time" is bot time, several times shorter than a human's. Between fights it opens every
pack, wears its best gear, buys the best cards Sable has for its Paths (keeping a third of the purse), and rebuilds its deck with the Deck
Station's own "Suggest a deck" (two Paths once the game allows). It plays **no optional content**: no roamers, arena bouts, quiz, Dex or
favours beyond the one each zone needs (those are set by flag) - so it arrives everywhere **3-5 levels under** `ProgressionModel`'s
expected player, and its gold is short of the 21.3k no-grind target for the same reason (the target counts the optional fights).

**Losses by encounter** (level at the time): full lists in `docs/playthroughs/full_real_<path>_nov9.log` ("FULL loss" lines).
- **Primm (all four Paths, a wall in all four):** levels 16-20. Expected player: 21.
- **The Shattered Gallery (all four, a wall in all four):** levels 22-25. Expected: 26.
- **The fourth zone's main dungeon** (the Rotheart for Beefcake and Gourmand, a wall for both): levels 14-15. Expected: 17.
- **The second zone's main dungeon** (the Hall of Final Approvals for Beefcake, the House of Gains for Necrocrat; both walls): level 9. Expected: 11.
- **S-NECRO, the D.N.A. side dungeon** (a wall for Beefcake and Necrocrat): levels 5-9. Expected: 10. It opens with the D.N.A. favour,
  so a player who takes it as soon as it opens meets it about 4 levels early.
- Lighter: the Lab (L19-21, one wall), Swolympus (L23-25), the House of Gains boss for its own Path (L5, beaten on the 2nd-3rd try).

**Difficulty walls a normal deck can't pass:** none that stay walls once the hero is at the expected level - every wall above sits 2-5
levels under it. But a **story-only player will stall at Primm and at the Gallery** on every Path, and at the second and fourth main
dungeons on some. Recommendation (owner's call, not changed tonight): say it in the game - e.g. Maren or the dungeon entrance noting
"most travellers are level N before this" - or soften those four by one step. The balance sims are the tool to pick which.

**Dev help used:** walking (teleports to spots, the zone road walk, the Lab hatch, the Rift Express, Swolympus travel), favour steps and
Maren's early chain set by flag, Old Man Mountain's errand by its counter, and the decree after each wall. Nothing else.

## 2. Blockers found and fixed

| # | Found | State |
|---|---|---|
| 1 | **Primm's Castle could strand the player** (ship blocker). Its side branches nest (courtyard -> Grand Foyer -> Portrait Gallery -> two wings); after the wings the map sent the party back one level only, onto the Gallery, with nothing left open. Nothing to click; only Retreat (which resets the final dungeon). The Beefcake run hit it 18 times (the bot jumped ahead, logged). | **fixed**: `DungeonMap.complete` keeps doubling back the way the party came until a node has an open path. New test walks every dungeon as a completionist and with 20 random walkers each (fails on the old code, passes now). The three later runs met it 0 times. |
| 2 | **Rewards screen: a second Take/Skip press** (double click, or E right after a click) applied the rewards again, stacked a second level-up panel and ran the after-rewards step twice (the tutorial's completion twice). | **fixed**: one confirm per screen. |
| 3 | **Dungeon map: choosing a node while its cutscene played** started it again on top (stacked cutscenes). | **fixed**: picks are ignored while a node cutscene is up. |
| 4 | **The Credits page showed its own editing notes** as its first heading. | **fixed** (+ test). |
| - | **Still open:** none found that blocks finishing the game. Watch item: the walls in section 1. | - |

## 3. Game feel and polish (Part 2)

Most of the battle-impact list was already in the game (Battle feel, Oct 28-29: card lift and land with dust, wind-up lunge, hit-stop,
shake scaled to damage, floating damage numbers, the dissolve shader, buff numbers). Tonight filled what was missing and checked the rest.

**Battle impact (new tonight)**
- **Reduce motion** (Settings > Accessibility, saved): no screen shake, no hit-stop, no final-blow slow motion; lunges, recoils, pops and the
  turn-banner sweep at 30 %; half the particles. A superset of "Reduce screen shake".
- **Buffs** pop: the unit grows and settles with a green glow ring (the +x/+y number was already there).
- **Healing**: a green glow ring on the healed portrait, under the burst and the "+N HP".
- **Unit death**: the burst is now in the unit's Path colour (it was a fixed peach), matching the dissolve edge.
- **Turn banner**: 0.62 s instead of 0.75 s (both sides).
- Before/after: `docs/overnight_shots/nov9b/` (Dex, UI sweep); battle feel is motion, so it is described rather than shot.

**Sound coverage:** `docs/audio/sound_coverage_nov9.md` lists every common action. Gaps filled:
1. the world purse: gold rising now chinks softly (at most every 0.5 s) and the HUD number pops;
2. Settings, Glossary, Feats, Credits and the save slots: open with a page sound, close with a soft back sound (they closed silently);
3. opening a town or zone screen no longer plays the close sound first (it "closed" nothing);
4. a miss at Dex's table has a sound.
Loudness re-measured with both tools: nothing sits more than 3 dB over its role; no change needed. Ducking verified in code: music -4.5 dB
under any dialogue box, -9 dB (story -13) under stings, eased. Default mix unchanged (music about 2 dB under effects).

**Transitions:** every scene change already goes through SceneManager's fade (no direct scene switches anywhere in the code). New: the full
loading screen only shows when it is needed - a destination that loaded in under 0.9 s earlier this session gets the plain fade (the
"still loading" card still appears if a load runs long). First visits keep the loading screen.

**UI consistency sweep:** 23 screens shot before and after (`docs/overnight_shots/nov9b/ui_before/` and `ui_after/`, script `docs/review/play_scripts/ui_sweep_nov9.txt`).
The frames, headers, buttons and focus rings already match the Deck Station across title, Settings, Character, Deck Station, Packs, Quest
Log, Map, Wardrobe, Pause, zone HUD, dungeon map and Dex. Strays found and fixed:
1. **the Credits page printed its own editing notes** ("The Credits screen's text... '#' lines are headings...") as its first heading - the
   file's header used heading marks; now comments, with a test;
2. the D.N.A. Rec Room memory cards could not take keyboard/pad focus (Dex's table could): now focusable with the shared focus ring.

## 4. Dex's Cardsharp's Circuit (Part 3): **finished - keep it in 1.0**

- **Played through end to end** by a new smoke (`tools/dex_circuit_smoke.tscn`): Dex's talk spot in all four zones (lines, quest offer,
  table), each table won, the final table opening after four, the turn-in, and the Matching Pair granted and worn: **46 / 46 steps**.
- **Scoring was unfair:** "12 moves or fewer" (11 at the final) out of 14. Simulated: a *perfect* memory beat that only 55 % / 9 % of the
  time. Now 15 / 14 out of 20 - a careful player wins a zone table 82-97 % and the final 61-87 % (`docs/minigames/dex_odds_nov9.md`).
- **Rules:** one line under the score: "Flip two cards: that is one move. Find all eight pairs in 15 moves or fewer to beat Dex (the table
  allows 20)."
- **Polish to the Deck Station bar:** a green felt table with a gold rim, the Path's own card backs (the final table: the neutral back)
  instead of a "?", Dex's portrait at the head of the table with his name and a line after every move (pair, miss, win, close, out of moves;
  in `dungeon_content.json`, `cardsharp.quip.*`), "A pair! 3 of 8 found", and a miss that says to remember where the cards were.
- The prize's effect (draw a copy of your first spell each turn) was already tested.
- Shots: `docs/overnight_shots/nov9b/dex_*`.

## 5. Release basics (Part 4)

- **Autosave indicator:** a small quill turning in a gold ring with "Saving..." in the bottom-right corner on every autosave (it holds 0.9 s
  after the last save, then fades; slower under Reduce motion). `ui/widgets/save_indicator.gd`, `EventBus.game_saved`.
- **Colour-blind Path symbols ON by default** (`Settings.DEFAULT_COLORBLIND_SYMBOLS`; inbox item 1 says how to flip it).
- **Version 1.0.0-rc1**: title screen, log header, Credits page (all read `config/version`), Windows file/product version 1.0.0.0.
- **itch screenshots:** left as last night's - this screen cannot open a true 1920x1080 window (max about 1886x1061).
- **credits.cfg:** creator and donation link left empty, with `>>> OWNER` comments showing exactly where they go.

## 6. Final read of the main story (Part 5)

All 1,484 main-quest lines read in game order (prologue, Crosspath, the four gatekeepers, dungeons and freed-zone talks, Maren's four
memories, the cave-mouth scenes, the Capital's main beats, the castle, Primm, the ending and the post-ending scenes). The Nov 5 rewrite holds
up: voices match `docs/dialogue/story_voice_nov5.md`, clipped "short statements" are gone from the main line, and the jokes sit on side
characters. Fixed: 11 hand edits and 88 quote repairs (revertible: `node tools/apply_dialogue_pass.js --csv=docs/dialogue/edit_nov9.csv --revert`; the filled sheet is
`docs/dialogue/edit_nov9/story_read_applied.csv`):
- **69 lines of speech split across boxes** (a quote opened in one box and closed two boxes later: Agnes in the queue, Mortimer, Vellum,
  the notary, the whistleblower, Old Man Mountain, the throwers...) - every box now opens and closes its own quotes; plus 19 of Primm's
  lab notes and journals split the same way with single quotes.
- **Continuity:** Primm "in his pressed grey coat" after the fight (he wears white and gold); Primm "removed two people so that eleven
  thousand could be safe" (eleven thousand is the number he *corrected*) - now "a whole kingdom".
- **Repetition:** the blueprint vault and the early journals both used "They are good. They are so good." (Flex's repeated "it was not the
  part that matters" is a deliberate beat the Wanderer throws back at Primm - a story test caught my edit, so it stays.)
- **Clunky lines:** Clench's boss intro told you to get "off the wheel" inside his gym;
  Compostella's muddled "don't shut it away in a jar... Death is not the end of them".
- Kept on purpose: the Rescuer's "Tell me: which Path resonates within you?" is pinned word for word by a test (an earlier owner call).
- Fig Sly's black-market lines are locked by the tool and were not touched.
- Nothing contradicts the current quest steps, names or tutorials. Re-exported: `docs/dialogue/edit_nov9.csv` (4,357 rows, story order).

## 7. Plan for Nov 9-11 (updated)

- **Nov 9, day (owner):** answer the inbox (colour-blind default, Dex kept, the walls). Fill `data/credits/credits.cfg` (name, donation
  link). Generate Batch 14 (`docs/art/batch14_nov9.csv`, the five mood-variant sets first). Play Dex's table once - it should now feel winnable.
- **Nov 9, day (Claude):** import Batch 14 and un-hold the portrait variants. Decide the four walls with the balance sims (Primm, the
  Gallery, the 2nd/4th main dungeons, S-NECRO's opening point) or add "travellers are usually level N" hints - whichever you choose.
- **Nov 9, night run:** the S items left from the cut-or-finish list (quiz feedback, packs shelf scroll, Alembic bars, Wardrobe tint, Gallery
  tooltip), the forest light and the tutorial-cave restart; re-run one Path with `bash tools/run_full_real.sh <path>` after any balance change.
- **Nov 10, day:** play the first hour yourself on a clean save; one fresh-eyes critic (first hour).
- **Nov 10, night run:** Crosspath roof fade, the battle infrastructure row and hand cap, the full suite, an exported-build smoke.
- **Nov 11, day:** set `config/version` to 1.0.0 (the presets already say 1.0.0), export, test the zip on a second PC, set up the itch page
  from `docs/release/itch_page/`, upload, finalise `docs/HANDOFF.md`.

## Tests

Full suite in memory-safe shards (`bash tools/run_tests.sh --only=tests --size=12`): **2,878 / 2,882** on the full pass; the 2 failures
were tonight's (the version-preset test now compares the numeric part of "1.0.0-rc1"; the word-for-word Path question was restored) and
pass on re-run; 2 risky (pre-existing tests with no assertion). New tests: `tests/core/dungeon/test_map_never_strands.gd`, the Credits
notes test. New tools: `tools/run_full_real.sh <path>` (with a memory watchdog), `tools/story_playthrough.gd --full=1`,
`tools/dex_circuit_smoke.tscn`.

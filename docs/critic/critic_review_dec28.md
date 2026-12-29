# The Wayward Path: an outside critic's review (Dec 28)

Build reviewed: version 1.0.0, exported Dec 27 (`builds/_export`). Nothing in the game was changed for this review.
Fix list: [`fix_list_dec28.csv`](fix_list_dec28.csv). Screenshots: [`shots/`](shots/) (`a1080_*` first hour, `b1080_*` first zone,
`c720_*` 1280x720 pass, `d1080_*` whole-game tour).

## Verdict in one screen

**Ready after fixes. Not ready today.** As it stands, expect about **70 % positive** on Steam (plausible range 60 to 78 %) on a
small number of reviews. The game is big, stable, kind to the player and well written. It loses people in the first two hours:
the cards are hard to read, the start is slow, the first rewards are flat or unusable, and a dungeon loss sends you back to room
one. The 3D world looks a class below the game's own painted screens.

| # | Area | Score (7 = a well-reviewed indie in the genre) |
|---:|---|---:|
| 1 | First impression | 5 |
| 2 | Battle-board clarity | 4 |
| 3 | Onboarding | 4 |
| 4 | Core combat fun | 6 (low confidence: not played by a person) |
| 5 | Deckbuilding and collection | 6 |
| 6 | Visual quality and consistency | 5 |
| 7 | Game feel and juice | 5 (low confidence: judged from stills) |
| 8 | Music and sound | 4 (not heard; scored on production facts only) |
| 9 | Writing and humour | 7 |
| 10 | World and exploration | 5 |
| 11 | Pacing and length | 5 |
| 12 | Technical polish | 6 |
| 13 | Steam page appeal | 5 |

**Top five fixes:** readable cost, energy and card text in battle; cut the 20 to 25 minute errand chain; move tutorial tips off the
board; get the roofs out of the first town view; stop selling a one-Path player unmarked cards of the other three. The full ranked
list of 25 is in Part D.

## How this review was made, and its limits

Read this before trusting any number below.

- **Who played.** No human played. The game was driven by scripted mouse and key input, and fights were played by the game's
  built-in `pilot` (a weak auto-player) except the first tutorial turns, which were clicked by hand. Every screen was judged from
  screenshots. Human times are estimates and are marked as such.
- **Which binary.** The release exe refuses bot scripts, so all scripted play ran the same exported content (the test pack) on the
  stock Godot 4.7.2 binary. The real release exe was launched once, only to time its boot. Frame rates are therefore a floor for the
  release build, not a measurement of it.
- **Machine.** AMD Ryzen 5 4500U laptop, integrated Radeon, 7.4 GB RAM, 1080p 60 Hz. A low-end target. All performance numbers are
  for this one machine.
- **Fresh install.** A separate, empty user-data folder was used. The owner's save folder was hashed before and after
  (`fae87966b593` both times).
- **Debug jumps.** The first hour (forest, cave, town arrival, first shops) was played in order. After that, snapshots and debug
  jumps (`dev goto`, `dev travel`, `dev level`, `dev encounter`, `dev win`) were used more and more, and the whole-game tour is
  almost all jumps. Where a finding might be an artifact of a jump, it says so.
- **Not checked at all:** sound and music (nobody listened; no score below is based on hearing anything), controller play, Steam
  Deck, a true cold boot, any resolution other than 1920x1080 and 1280x720, the release exe's frame rate, and how the game feels in
  the hand. A review without a human at the mouse cannot judge "fun" directly; the combat score rests on rules, sims and screenshots.
- **Balance numbers** come from the game's own sim tool, with the game's own "expected player" model on each side of the screen.
  They show how the game treats its own model player, not real people. Sample sizes are small (10 to 32 games per cell) and are
  given with each table.
- **Benchmark games** were not played or watched for this review. Comparisons use public store facts checked on Dec 28 (price,
  review share, review counts) and general knowledge of those games' design.

---

# Part A. The first two hours as a new player

## A1. Measurements

### Reading load

| Point in the game | Words a player must read | Boxes to click through | Optional words on offer |
|---|---:|---:|---:|
| Before the first card is played | 689 | 38 | 205 |
| About 15 minutes (prologue and cave to the boss door) | 1,146 | 64 | 404 |
| End of the cave | 1,387 | 80 | 404 |
| After Elder Maren's welcome | 1,746 | 92 | 404 |
| After the four "Settling In" errands | 3,614 | 172 | 1,571 |
| About one hour | 3,959 | 192 | 1,653 |

Counted from the dialogue export and tip data, not from play; the 15-minute and one-hour cut-offs are assumptions. The play pass
then counted 65 dialogue boxes between the cave and the first gatekeeper fight, which fits. Each box needs two presses of E (one
ends the typing, one advances). Whole game: 4,986 dialogue lines, at least 83,298 words.

### Tutorial pop-ups

| Where | Count |
|---|---|
| Battle coach bubbles defined in data | 25 (626 words) |
| "Tip:" panels defined in data | 8 (401 words) |
| Seen in the first duel, by hand | 12 tips, then an end-turn confirm, a Victory box and a reward panel |
| Seen from New Game to the first shop purchase | 23 distinct tips, panels and toasts groups (table in the play notes) |
| First hour, estimate | 15 certain, 19 to 24 likely |

### How much there is to learn

| Thing | By end of the cave | By end of the first zone | In the whole game |
|---|---:|---:|---:|
| Keywords on cards | 6 | 7 to 8 | 13 |
| Card types | 4 to 5 | 6 | 6 |
| Resources on the tray | 3 | 4 | 5 |
| Turn phases | 5, plus the mulligan | 5 | 5 |
| Glossary entries | - | - | 60 |
| New terms met in the first duel alone | about 30 | - | - |
| Fight rules shown at once (first dungeon fight / first main boss) | - | 5 / 8, rising to 9 | - |

### Smallest text in battle (measured glyph sizes, px)

| Element | At 1920x1080 | At 1280x720 |
|---|---|---|
| Infrastructure and token card faces on the board | 2.6 to 6.5 | 1.8 to 4.3 |
| Hand card at rest (name, type line) | 8.1 to 14.5 | 5.4 to 9.7; the rules text is below the screen edge |
| Hovered card rules text | 9.5 to 17.2 | x-height 5 to 6 |
| Board unit name | 7.8 to 14 | about 7 |
| Attack / health numbers | 22.4 | 11 to 12 |
| Resource tray counts ("x0") | about 9 | 6, blurred grey |
| "Rules of this fight" list | 11 to 13 | capitals 6, x-height 4 to 5 |
| Tooltip / battle log | 19 / 17 | 12.7 / 11.3 |

The UI is one 1920x1080 canvas scaled to the window, so everything at 720p is two thirds of its 1080p size and nothing re-flows.
The Settings sliders (UI scale 90 to 150 %, text size up to "Larger") do not change cards, the hand, the rules list, tray counts or
energy in battle; UI scale 150 % only enlarges the portrait plates and the turn panel, and makes the HP bar cover the rules header
(`c720_20` against `c720_22`, `c720_21` against `c720_23`).

### Clicks per action (by hand)

| Action | Inputs | Confirmation |
|---|---|---|
| Play a card | 1 click | none |
| Use a Resource on a unit | 2 clicks | none |
| One attack | 3 (To Combat, the unit, "Attack with 1") | none |
| One block | 3 (own unit, the attacker, Confirm Blocks) | none |
| End turn with plays left | 2 | yes, with a "Don't ask again" box |
| Take a reward card | 2 | - |
| Buy a card | 2 | yes |

Playing a card is as cheap as it can be. Attack and block are one step heavier than they need to be for a single unit.

### Loading and performance (this laptop only; test pack on the stock binary)

| Load | Seconds |
|---|---:|
| Release exe: launch to title (black window from 0.7 s, no splash; opens windowed 1600x900) | 9.0 to 9.9 |
| New Game to the opening still | 2.6 warm, 7.8 with a new user folder, 9 to 10 in the first run |
| Battle start / rewards / dungeon map | 1.0 to 1.4 / 0.9 / 0.8 to 1.4 |
| Town, first real arrival from the cave | 13.9 |
| Town from a snapshot | 6.4 to 9.1 |
| The Gainlands | 3.7 to 5.1 |
| The Capital | 6.2 to 8.3 |

| Scene (uncapped) | Avg fps | 1% low | Worst frame |
|---|---:|---:|---:|
| Crosspath, walking | 81 to 93 | 67 to 73 | 19 ms |
| The Gainlands, walking | 89 to 91 | 72 to 80 | 54 ms |
| The Capital, walking (heaviest scene found) | 63 | 49 | 56 ms |
| The Capital, walking, at 1280x720 | 79 | 60 | 67 ms |
| Crosspath / Capital on the Medium preset | 56 / 56 | 40 / 45 | 65 / 58 ms |
| Battle, six units a side, combat animations | 152 | 70 | 59 ms |
| Battle, idle | 189 | 172 | 10 ms |

What a player on this class of machine actually gets is different: the first launch picks a "Low-end" preset (3D drawn at 50 %
and stretched, 30 fps cap) even though the machine holds 49 fps or better at 1% low in the worst scene (`c720_24`, `c720_25`).
Memory: 0.63 GB at the title, 1.1 GB in the first battle, 1.8 to 2.1 GB in town and the Capital, plus about 1 GB of shared video
memory. Hitches a player would feel: first map open in town 277 ms, first Deck Station open 174 to 188 ms, first quest log 117 ms.

### Fight length in the first zone and before

| Fight | Enemy HP | Pilot result | Turns | Pilot seconds |
|---|---:|---|---:|---:|
| Cave Scavenger (tutorial) | 3 | 6 wins; 1 loss when played passively by hand | 5 to 8 | 24 to 98 |
| Hollow Stalker | 5 | 4 wins, 1 loss | 4 to 11 | 27 to 81 |
| Hollow Warden (cave boss) | 9 | 1 win, 1 loss | 7 | 57 to 60 |
| Store Room Ghosts | 3 | 3 wins, 1 loss | - | - |
| Brick Bronson (gatekeeper) | 13 | 1 win, 3 losses | - | - |
| House of Gains, first room, hero level 5 | - | win, leaving 1 of 17 HP | - | - |
| Chancellor Clench, hero level 8 | 20 | loss in 10 turns, 0 damage dealt | 10 | - |

The sim's model player (which plays far better than the pilot) takes 4 to 6 turns in the cave, 7 to 11 against gatekeepers and
about 8 against Clench. **Estimate, not a measurement:** a reading human at 30 to 45 seconds a turn spends 3 to 4 minutes on a cave
fight and 5 to 8 minutes on a first-zone fight.

## A2. Screen by screen

For each first-time moment: what a newcomer gets, what they miss, and what is wrong on screen.

**Title** (`a1080_00a_title`, `c720_01_title`). Clean menu, readable at both sizes. The key art is a glossy 3D-render look that
matches nothing else in the game. First impression of quality is fine; first impression of *what kind of game this is* is absent:
no card is visible.

**Opening still and first dialogue** (`a1080_00b_first_dialogue`). 13 lines over a painted still, in a third art style (anime-like).
The hero cannot move for 19 boxes. The box offers only "E / Click to continue"; the code has an Esc skip with a confirm, but nothing on screen says so and it was not tried in play. The writing is pleasant, but this is 689 words before a card is played.

**Path choice** (`a1080_00c_path_choice_more`, `c720_03_path_choice`, `c720_04_path_more`). The most important choice in the game is
made from four tiles whose sample cards are 56 px wide at 720p (text 2 to 3 px). The "More" panel is six lines of small text, one
of them low-contrast grey. A newcomer picks by picture and name. The choice locks a deck to one Path, and nothing here says the
shops will later sell cards of all four.

**Forest** (`a1080_00d_forest`, `a1080_00e_forest_map`). Dark, low-resolution 3D with a tiny hero; a fourth look. The map is a bare
beige blob. The way to the cave is short and found without help.

**First duel, opening hand** (`a1080_00f_first_duel_opening_hand`, `c720_05_opening_hand`). The hand is cut by the bottom of the
screen: at rest no card shows its cost clearly or any rules text. Two tips and the side-panel hint are on screen at once, a
"New Bestiary entry" toast overlaps the top, and the trays show four unexplained "x0" icons twice. At 720p the hand shows art and a
type chip and nothing else.

**Hover zoom** (`a1080_01_hover_zoom_hand_card`, `c720_06_hover_zoom`). The zoomed card is about 265x390 px at 1080p (rules text
about 13 px) and 172x258 px at 720p (x-height 5 to 6 px). A 1-cost card shows a Path swirl with no number. Energy is two orbs of
about 18 px in the bottom-left corner that no label names; at 720p they are 12 px dots on the screen edge. The two numbers a card
game lives on, cost and energy, are the hardest things on the board to read.

**Tutorial tips** (`a1080_02_tip_spend_iron_overlap`, `a1080_04_attacker_picked_tip_covers_enemy`,
`a1080_09_tools_tip_covers_own_units`, `a1080_19_refuse_tip_overlaps_phase_panel`). The teaching order is sensible and each tip is
short. The placement is not: the Attack tip sits on the enemy unit the player is about to attack into, the Tools tip covers both of
the player's units, and the Iron and Refuse Pile tips sit on the phase panel with its text poking out round the edges. Two tips
contradict each other: "Hoarding is encouraged" (Resource tip) against "spend them the turn you make them" (Defeat tip).

**First block** (`a1080_10_block_tip_first_attack`, `a1080_11_block_assigned_overlap`). Blocking is taught when three 2/1 attackers
and "-6 HP" are already coming. Flying is on the board before anyone says what it does. Attackers tilt over the player's own unit
names.

**Losing the tutorial** (`a1080_12_defeat_tutorial_passive`). Played timidly by hand (no attacks, one block), the hero died on turn
5 against an enemy with 3 HP. A tutorial that can be lost in five turns by doing nothing is a risk; the Defeat panel itself is the
best screen in the first hour: it names the card that killed you and gives one true, specific tip.

**Victory and first reward** (`a1080_13_victory_box`, `a1080_05_first_reward`, `a1080_06_reward_selected_overlaps`). Two "Victory!"
screens in a row. Clicking a reward card with the mouse enlarges it over the heading, the neighbour's name and the "joins your
deck" line. Keywords on the reward (Hustle, Exhaust, Tool) are explained only after selecting the card.

**Cave map, well, shrine** (`a1080_07_cave_map`, `a1080_08_hollow_well`, `a1080_08b_well_given_stale_hud`). The painted map is
handsome. Every node is "?", so there is nothing to decide. The HP readout goes stale while the Well or Shrine panel is open
(13/15 on the HUD against "15/15, already full" in the panel).

**Cave boss** (`a1080_15_boss_intro_dialogue`, `a1080_16_boss_start_bestiary_toast`, `a1080_17_boss_board_turn5`,
`a1080_18b_boss_reward_commons`). The Hollow Warden has 9 HP and two units; the pilot won losing 1 HP in one try and lost in
another. A "-3" is drawn across the boss's name, and the rule text spills past its orbs. The reward for the first boss is three
Commons, one of them the starter 1/1 the player already has at the cap ("becomes essence"). The first big win of the game pays
out a card you cannot use.

**Arrival in Crosspath** (`a1080_20_town_arrival_maren_roofs`, `a1080_21_town_free_after_maren`, `a1080_25_town_square_roofs`,
`b1080_01_pip_approach_roof`, `b1080_06_hero_under_roof_south_road`). Two foreground roofs fill about half the screen; the hero is
about 80 px tall in the gap between them. NPC labels are drawn faded across the roofs, and walking south from the fountain puts the
hero inside a cottage, visible through a dithered hole. The quest tracker shows a quest before Maren has spoken. This is the first
view of the hub, 13.9 seconds of loading after the cave, and it is mostly roof.

**Quest log, map, character** (`a1080_22_quest_log`, `a1080_23_town_map_clipped_labels`, `b1080_07_town_map_route_to_gatekeeper`,
`a1080_24_character_screen`). The quest log is clear and says where to go; the dotted route on the map is good. The map uses 880
of 1920 px and its zone labels are cut at the frame ("he Verdant Dump", "The Endless Buffe"). The character screen is clean.

**Deck Station** (`a1080_26_deck_station_first_open_tip`, `c720_14_deck_station`). First open: a 55-word tip with about 15 new
terms, over a grid of cards whose text is about 9 px at 1080p and x-height 3 px at 720p. Minimum 45 cards, one Path, copy caps,
sleeves, covers, slots, racks, all at once.

**First shop and first pack** (`a1080_27_sable_cards_tip`, `a1080_28_sable_buy_confirm`, `a1080_31_pack_opened_all_off_path`,
`c720_12_sable_cards`, `c720_13_pack_opened`). The buy confirm is good ("470 gold left"). The stall sells all four Paths to a
player whose deck can hold one, with no "you can use this" mark. The one 100-gold pack opened held three Refusemancer cards for a
Beefcake player: zero usable. One sample, but nothing in the shop warns about it, and it is the first thing the game asks the
player to spend money on.

**The errand chain** (`b1080_02_square_handin_arrow`, `b1080_03_bertram_dialogue_maren_portrait`). Between the cave and the first
gatekeeper: 65 dialogue boxes, five visits to Elder Maren, four Quest Complete panels, two level-up pages, two equip chores and
two forced fights. The fights and chores cannot be skipped, and no skip is offered on screen for the dialogue. **Estimate:** 20 to 25 minutes for a reading player. Bertram asks for "one fight won, I count
zero" from a player who has just won four.

**Forced fights before the zone** (`b1080_05_roamer_choice_panel_covers_enemy`, `b1080_09_brick_trap_reveal_popup`,
`b1080_10_brick_board_turn5_block`, `b1080_11_brick_intro_card`). The outskirts fight makes the player destroy one of their own
units on turn 4, behind a panel that covers the card causing it. Brick Bronson's trap springs on the first attack. Neither traps
nor forced sacrifice has been taught. Neither fight asks "ready?": the last press of E on the dialogue starts it.

**Gatekeeper reward** (`b1080_12_gatekeeper_reward_popup3`). One more press of E after Brick's last line closed "Choose a card for
your collection" with no card taken and no confirm (run `p2_29`, log 104.2 to 106.8 s). A player mashing E through six lines of
dialogue loses the reward for the hardest fight so far.

**The Gainlands** (`b1080_13_gainlands_arrival_double_title`, `b1080_14_gainlands_bridge_view`, `b1080_15_gainlands_map_first_arrival`,
`b1080_16_swole_station_old_man_mountain`, `c720_25_gainlands_world`). The first zone looks a class below the town: flat sand, flat
blue rectangles, cream pillars with no texture, a waterfall that starts mid-cliff, under a rich painted HUD. The zone title prints
twice on arrival. "Zone HP: no healing after battles" is a major new rule given as one grey 12 px line under the HP bar. The map
opens with 14 named icons that mean nothing yet.

**House of Gains** (`b1080_18_house_of_gains_node_map`, `b1080_19_house_of_gains_enter_panel`,
`b1080_20_dungeon_before_fight_five_rules`, `b1080_21_dungeon_challenge_sauna`, `b1080_22_dungeon_event_meditation_garden`,
`b1080_23_dungeon_rescue_flex_still`). The door warns "around level 8" but opens at level 5, and the first room then costs 16 of 17
HP. All 12 rooms are "?", including a two-way choice. The first dungeon fight lists five rules; the challenge and event panels are
clear and nicely painted.

**First main boss, Chancellor Clench** (`b1080_24_boss_clench_defeat_board_8_rules`, `b1080_25_boss_defeat_panel_restart`,
`c720_19_boss_start_rules_list`). Eight rules at the start and nine by the end, in an 11 px list with its own scrollbar and the last
entry cut. At 720p the boss's name is three lines of 4 to 6 px. The level-8 pilot lost in 10 turns having dealt no damage; a boss
loss restarts the dungeon from room 1.

**Zone freed** (`b1080_26_zone_freed_panel_toasts_cover_title`). No scene. A panel with eight unlock lines in small caps, its title
covered by a Quest Complete toast and three feat and sleeve bars. Reached by a debug win, so the toast pile-up may be worse than a
player sees; the missing pay-off scene and the wall of small caps are real either way.

**First draft** (`b1080_28_draft_pick_screen_reroll_focused`, `b1080_30_draft_deck_step`, `b1080_32_draft_match_defeat_rival_necrocrat`,
`c720_26_draft_pick`). The first draft a player can reach is Trey Pickett's cart at the Gainlands bridge; the town draft house and
the puzzles are locked until much later (three zones freed; puzzle 1 is tagged level 14). The pick screen has the most readable
cards in the game. Reroll has keyboard focus when it opens, so Enter spends the only reroll; keys 1 to 3, which pick cards on
reward panels, do nothing here. The panel promises rivals "who drafted the same way", and the first rival played Necrocrat cards at
29 HP. **Estimate:** 32 picks and 3 to 5 fights is 20 to 30 minutes, and nothing says so up front.

**First puzzle** (`b1080_33_puzzle1_tea_garden_board_devjump`). Not reachable in two hours. Seen only by a debug jump, with no intro,
fail or solve screen, so it is not judged here.

## A3. What the first two hours add up to

1. **The game teaches competently and presents badly.** The order of lessons is right. The tips cover the things they describe, the
   hand is cut off, and cost and energy are the smallest things on screen.
2. **It is a slow start.** About 4,000 words and 190 boxes in the first hour, with a 20 to 25 minute errand chain before the first
   zone. No skip is offered on screen.
3. **The first rewards are flat or wasted.** A boss reward of Commons including a capped starter card, a first pack with no usable
   card, a gatekeeper reward that one extra key press throws away.
4. **Difficulty is erratic early.** A tutorial that can be lost, forced fights with untaught mechanics, a dungeon that lets you in
   three levels early and takes 16 of 17 HP in one room.
5. **At 1280x720 card text cannot be read** anywhere except the draft table, and the text settings do not fix it.
6. **What works:** the Defeat panel, the combat preview lines ("-2 HP if unblocked", "-6 HP incoming"), the confirms, the painted
   portraits and maps, the quest log's "where to go", and fast, smooth battles.

---

# Part B. The whole game at speed

**How this part was made.** Nothing after the first zone was reached by honest play. Places and fights were reached by debug
jumps from a level-8 Beefcake snapshot, with `dev level` raised to the level the game's own model expects. Fights in the tour were
played by the weak pilot with a level-9 deck and no gear, so **the pilot's losses below are not balance evidence**; the sims are.

## B1. Zones and the Capital

| Place | Verdict | Evidence |
|---|---|---|
| Crosspath (hub) | Warm, painted, the best-looking walkable area, spoiled by roofs over the camera | `a1080_21_town_free_after_maren`, `a1080_25_town_square_roofs` |
| The Gainlands | Flat low-poly sand and blue rectangles under a painted HUD; double title on arrival | `b1080_14_gainlands_bridge_view`, `b1080_13_gainlands_arrival_double_title` |
| The D.N.A. | Weakest zone: a dark flat floor with hundreds of tiny repeated props; does not look like the same game as the town; a tan map for a blue-grey world; NPC label drawn through its own speech bubble | `d1080_01_dna_arrival`, `d1080_02_dna_lobby_label_over_bubble`, `d1080_04_dna_map_revealed` |
| The Endless Buffet | The one finished-looking zone; matches its map | `d1080_06_buffet_arrival`, `d1080_07_buffet_wide_rift_popup`, `d1080_08_buffet_map_revealed` |
| The Verdant Dump | Three art styles in one view (flat see-through planes, a plain cylinder, low-poly blobs beside painted sprites); the map is a strip 14 % of the screen wide with cut labels | `d1080_10_dump_arrival`, `d1080_11_dump_wide_commons`, `d1080_12_dump_map_revealed` |
| The Capital | Flat untextured lavender walls, a plain white staircase, a flat orange arch; far below the game's own painted castle screens | `d1080_16_capital_gate_outside`, `d1080_18_capital_palace_approach`, `d1080_19_capital_castle_stairs` against `d1080_20_castle_gate_still`, `d1080_21_castle_node_map` |

The pattern is constant: **every painted 2D screen (cards, portraits, node maps, stills, shops) is good, and most of the 3D world
you walk through is a class or two below it.** Wayfinding inside the later zones was not tested by walking.

## B2. Boss boards

| Boss | Hero level | Pilot (not balance evidence) | What is distinctive | Shots |
|---|---:|---|---|---|
| Chancellor Clench | 8 | loss, 10 turns | 8 to 9 rules; "Setting Up" window; Brownout on his turn 5 | `b1080_24_boss_clench_defeat_board_8_rules` |
| Mortimer Grimsby | 11 | loss, 6 turns | +3 Red Tape, a 1/1 Zombie Temp every second turn; floods the board | `d1080_26_mortimer_board_turn5`, `d1080_27_mortimer_board_turn11_tooltip` |
| The Doppelganger | 14 | loss, 7 turns | Painted unmasking cutscene; a +1/+1 buff that ends at half HP | `d1080_24_doppelganger_cutscene`, `d1080_25_doppelganger_board_turn7` |
| Compostella | 17 | loss, 6 turns | Unit buffs stack to +2/+3; her rules list states the buff wrongly | `d1080_29_compostella_board_turn5`, `d1080_30_compostella_turn6_wrong_rule_text` |
| Captain Spotless | 19 | loss, 7 turns | 46 HP and a Militia swarm (started by a debug jump: no intro or backdrop seen) | `d1080_33_spotless_board_turn5_devencounter_no_backdrop` |
| Vivienne Quota | 20 | loss, 5 turns | Plays the hero's own Path cards; nothing on screen says why | `d1080_34_quota_board_turn6_victory` |
| Primm, phase 1 | 23 | loss (with healing help), 8 turns | Every unit is 3/3; one card of each type per turn | `d1080_35_primm_before_the_boss_panel`, `d1080_36_primm_phase1_board_turn7` |
| Primm, phase 2 | 23 | loss, 7 turns | A copy of your own deck against you | `d1080_37_primm_phase2_board_turn7` |
| Primm, phase 3 | 23 | loss, 6 turns | His units +2/+2; he loses 1 HP a turn | `d1080_38_primm_phase3_board_turn5` |

**Are the bosses different fights?** Mostly not. From the data, each boss is the zone's rules, a starting resource or token rule,
a flat stat buff, a "Setting Up" window and one or two events on a turn number or an HP threshold; the same low-HP event ("his
units get -1/-0") is reused on four of them. In the tour, what killed the hero each time was a common unit (Zombie Temp, Possum
Prowler, Militia), not a boss mechanic, and Mortimer's hidden trait stayed hidden for 12 turns. The real exceptions are Primm's
first two phases, which change how you must play. The Doppelganger stands out for its cutscene, not its rules.

**The board when busy.** Rows of 7 to 9 enemy cards run under the turn panel; the hover tooltip covers the turn panel and the To
Combat button; the hover preview covers the rules list; a "-2" is drawn over "YOU" (`d1080_27`, `d1080_25`,
`d1080_09_buffet_roamer_board_turn6`). Primm shows 10 to 11 rules in a list that scrolls and cuts words.

## B3. Balance across the Paths (sims)

Tool: `tools/run_balance_sim.gd` and `tools/dec09_zone_fights.gd`, the game's own model player at the expected level with its
reference deck and gear, seed 7000. Raw output: `_logs/critic_dec28/` (not committed). Small samples: read differences under about
20 points as noise.

**Single fights, win rate per Path**

| Fight | Level | Games per Path | Beefcake | Necrocrat | Gourmand | Refusemancer | All |
|---|---:|---:|---:|---:|---:|---:|---:|
| Cave Scavenger / Hollow Stalker / Hollow Warden | 1 | 16 | 100 / 100 / 100 | 100 / 100 / 100 | 100 / 100 / 94 | 100 / 100 / 100 | 98 to 100 |
| Gatekeeper Brick Bronson | 3 | 16 | 94 | 94 | 88 | 81 | 89 |
| Gatekeeper Chef Fennel Gravois | 3 | 16 | 88 | **38** | 69 | **44** | 59 |
| Gatekeeper Moss Mulligan | 3 | 16 | 100 | 75 | 75 | 81 | 83 |
| Gatekeeper Prudence Pallor | 3 | 16 | 94 | 75 | 69 | 63 | 75 |
| Chancellor Clench | 8 | 10 | 80 | 50 | **20** | 40 | 48 |
| Mortimer Grimsby | 11 | 10 | 70 | 90 | 100 | 40 | 75 |
| The Doppelganger | 14 | 10 | 70 | 60 | 90 | 60 | 70 |
| Compostella | 17 | 10 | 40 | 90 | 60 | 90 | 70 |
| Captain Spotless | 20 | 10 | 70 | 80 | 60 | 80 | 73 |
| Vivienne Quota | 19 | 10 | 80 | 100 | 100 | 100 | 95 |

**Primm, three phases on one HP pool (32 runs per Path)**

| Path | Cleared | Most losses in |
|---|---:|---|
| Necrocrat | 81 % | phase 1 |
| Gourmand | 63 % | phase 3 |
| Refusemancer | 59 % | phases 1 and 3 |
| Beefcake | **34 %** | phases 1 and 3 |

**A whole main dungeon in one attempt, taken as the first zone at level 8 (24 runs, all Paths pooled)**

| Dungeon | Cleared in one go | Where runs die |
|---|---:|---|
| House of Gains (5 fights) | 25 % | spread over all five |
| The Test Kitchen (6 fights) | 33 % | spread over all six |
| Hall of Final Approvals (6 fights) | 8 % | Mortimer: 2 wins in 10 arrivals |
| The Rotheart (5 fights) | 4 % | Compostella: 1 win in 7 arrivals |

What this says:

- **Weak Path at the end: Beefcake** (34 % against Primm; 81 % for Necrocrat). **Strong Path overall: Necrocrat late, Beefcake
  early.** Beefcake is the Path the game steers a new player to, it has the easiest first three hours and the hardest ending.
- **Wall bosses:** Chef Fennel Gravois for Necrocrat and Refusemancer (38 % and 44 % in a gatekeeper fight that should be a
  formality); Chancellor Clench for Gourmand (20 %); Primm for Beefcake.
- **Pushovers:** the cave (98 to 100 %), Brick Bronson (89 %), Vivienne Quota (95 %), and every boss when it faces its own Path
  (70 to 100 %).
- **The dungeon is the real difficulty, not the boss.** A boss that is beaten 50 to 75 % of the time sits at the end of a
  no-healing run that is cleared 4 to 33 % of the time. Since any loss inside a dungeon restarts it from room 1 (see B4), a model
  player needs three or more full attempts at a first dungeon, and many more at the Rotheart or the Hall of Final Approvals if
  taken first. The zone tool's level-8 "first zone" setting is harsh on the later dungeons on purpose, but nothing stops a player
  choosing them first; the game only warns.

## B4. What a loss costs

| Where | What happens | Cost |
|---|---|---|
| World or roamer fight | "You come to, a little bruised." | Nothing (`d1080_32_roamer_defeat_panel`) |
| Any fight inside a dungeon, boss included | Carried out to the zone hub at full HP; "The dungeon starts over from its first room." No retry button | The whole dungeon run (`d1080_41_concede_defeat_panel_dungeon_restarts`, `d1080_31_boss_loss_wake_old_hob`) |
| Primm | "Fight Primm again" restarts at phase 1 with full HP; "Leave the castle" resets the castle | Earlier phases again (`d1080_39_primm_defeat_two_choices`) |
| Concede (Esc menu) | Counts as a loss; inside a dungeon it restarts the dungeon, and the confirm box does not say so | As above (`d1080_40_concede_confirm`) |

No loss ever takes gold, XP or cards, which is kind. But the final boss gets an on-the-spot retry and the four zone bosses do not,
which is back to front: the place a mid-game player is most likely to quit is a boss loss that costs 12 rooms.

## B5. Pacing and the "15 to 20 hours" claim

**Bot run.** One fresh full playthrough by the project's story bot (Beefcake, every fight real, 71 minutes of wall time, own save
folder; log kept outside the repo). The bot walks and talks at machine speed and never changes its deck, so its clock says nothing
about human time. What it does give is a count.

| From the bot run | Value |
|---|---:|
| Real fights fought | 99 (67 won, 32 lost) |
| Fights won on the way to the ending (cave 3, gatekeepers 4, four main dungeons 21, three side dungeons 13, Primm's castle 11) | 52 |
| Fights lost before the ending | about 20 |
| Average length of a lost fight | 11.3 turns |
| Places where the bot was carried out four times and then waved through by a debug step | Mortimer's dungeon, Compostella's dungeon, Primm, one side dungeon, and three post-game places |
| Hero level on reaching Primm | 17 (the game's model expects 22 to 25) |

Two findings before any arithmetic. A player who keeps the starter Beefcake deck and follows the main quest **hits walls at two of
the four zone bosses and at Primm**, which matches the sims. And the main quest alone delivers the hero to the final boss about
five levels short, so the side content is not really optional.

**Human-time estimate.** This is arithmetic on stated assumptions, not a measurement.

| Part | Assumption | Hours |
|---|---|---:|
| Fights that must be won: about 62 (the bot's 52, the two errand fights, and about 8 it was waved past) | 8 turns each (sims: 6 to 11); 35 to 50 seconds a turn for a person at 1x speed, plus a minute for reward and loading: 6 to 8 minutes a fight | 6.2 to 8.3 |
| Lost fights and repeated dungeon rooms | 30 to 60 % on top, because any dungeon loss repeats the dungeon | 2 to 4.5 |
| Reading on the main path | 35,000 to 40,000 of the game's 83,000 words at 200 to 230 words a minute | 2.6 to 3.3 |
| Walking, shops, deck building, events, node maps, menus | no data; a guess | 2 to 3 |
| **Main story** | | **13 to 19** |
| Side content: 54 side quests, four more side dungeons, zone drafts, favours | no data; a guess | 5 to 8 more |
| Post-game: Path-ology Lab, Shattered Gallery, trials, town drafts, puzzles | not played | not estimated |

**Verdict on the claim.** "15 to 20 hour story" is plausible for a player who reads, and the range above brackets it. It is not
verified: the store figure is a model (16.5 hours), this figure is another model, and neither is a person with a stopwatch. A
player who skips dialogue and plays at 2x could finish in 10 to 12 hours. A meaningful share of the total is repetition forced by
dungeon restarts, which is the wrong kind of length. Next to the benchmarks (SteamWorld Quest 14.5 hours, Cardpocalypse 11.5,
Thronebreaker 27.5) the length is competitive for $19.99; the pacing inside it is not: a slow first hour, a level gap before the
first dungeon, and walls on the weak Paths.

## B6. The ending

Seen by debug wins on each Primm phase. After the fight: 2 narration and 8 dialogue boxes, 9 painted stills with text, about 30
seconds of credits with a Skip button, a thank-you card, a "The Paths Unbound" panel, then 2 boxes back in the Capital. About 21
boxes and 900 to 1,100 words; **estimate** 5 to 7 minutes to read. The stills are strong paintings (`d1080_42_ending_model_falls_toasts`,
`d1080_43_ending_file_complete_text_overflow`). Afterwards there is a real post-game in the same save (two new places, decks of
three or more Paths, new crafting, draft modes and a fifth puzzle); there is no New Game+ (`d1080_45_postgame_paths_unbound`).
The credits disclose AI image tools and code-written music plainly (`d1080_44_credits`).

Problems in the ending are in the bug log (11 to 14).

## B7. Bug log

"Player" = would a real player hit it: yes, no (debug artifact), or unsure. Steps name the snapshot and commands used; snapshots
live in the review's own user folder, so the steps describe the state to reach.

| # | Bug | Steps | Shot | Player |
|---:|---|---|---|---|
| 1 | One extra E after the gatekeeper's dialogue closes "Choose a card for your collection" with no card and no confirm | Beat Brick Bronson; press E through his six lines and once more | `b1080_12_gatekeeper_reward_popup3`; run `p2_29` log 104.2 to 106.8 s | yes |
| 2 | Tutorial tips cover what they describe (enemy unit, own units, phase panel) | First duel: turn 2 Iron tip, turn 2 Attack tip, turn 3 Tools tip, turn 5 Refuse tip | `a1080_02`, `a1080_04`, `a1080_09`, `a1080_19` | yes |
| 3 | Two tips contradict: "Hoarding is encouraged" against "spend them the turn you make them" | Make a Resource; later lose with Iron unspent | run `p1_01` log 61.6 s, `p1_09` log 170.4 s | yes |
| 4 | Reward card clicked with the mouse covers the heading, neighbour name and "joins your deck" line | Win a fight; click a reward card and leave the pointer on it | `a1080_06_reward_selected_overlaps` | yes |
| 5 | Cave HP readout stale while the Well or Shrine panel is open | Use the Well at 13/15; look at the HUD before Continue | `a1080_08b_well_given_stale_hud` | yes |
| 6 | Map labels cut at the frame (town and three zones); Verdant Dump map is a narrow strip; D.N.A. legend runs off-screen | Press M in town, the D.N.A., the Dump | `a1080_23`, `b1080_15`, `d1080_04`, `d1080_12` | yes |
| 7 | Damage numbers drawn over name plates ("HOLLOW WAR-3N", "Yo-2") | Hit the boss; take damage | `a1080_17_boss_board_turn5`, `d1080_09` | yes |
| 8 | Hero walks into a cottage south of the fountain and is drawn through a dithered hole in the roof | Crosspath: hold S from the fountain | `b1080_06_hero_under_roof_south_road` | yes |
| 9 | Zone title printed twice on arrival; zone banners appear while still in Crosspath | Cross the bridge to the Gainlands; walk the town outskirts | `b1080_13`, `b1080_04_outskirts_dump_banner_roof` | yes |
| 10 | Compostella's rules list says her units get +0/+1; tooltip and board show +2/+3 | Compostella fight, turn 5 or later, hover an enemy unit | `d1080_30_compostella_turn6_wrong_rule_text` | yes |
| 11 | Ending still "File Complete": the text box is taller than a 1080p screen; last lines and the continue prompt (y 1134) are cut | Win Primm phase 3; advance to the seventh still | `d1080_43_ending_file_complete_text_overflow` | yes |
| 12 | Stage directions shown as spoken lines: "(a long silence)", "(he stops.)", "(normal voice)" | Primm phase breaks and post-fight scene; Grand Bellows in the Undercroft | run `p4_31` log lines 114 to 154 | yes |
| 13 | Card reward screen after Primm ignores E and Space; every other panel takes them | Win Primm phase 3, Continue, press E | run `p4_30` (44 presses, 125 s, no change) | yes |
| 14 | First ending still covered by four toasts and a quest banner | As 11, first still | `d1080_42_ending_model_falls_toasts` | unsure |
| 15 | Zone-freed panel title covered by a Quest Complete toast and three feat and sleeve bars | Beat Chancellor Clench | `b1080_26_zone_freed_panel_toasts_cover_title` | unsure (reached by a debug win) |
| 16 | Draft pick screen opens with Reroll focused: Enter spends the only reroll; keys 1 to 3 do nothing | Trey Pickett's cart, first pick | `b1080_28_draft_pick_screen_reroll_focused` | yes |
| 17 | Draft panel says rivals "drafted the same way"; the first rival played another Path at 29 HP | Start a zone draft, first match | `b1080_32_draft_match_defeat_rival_necrocrat` | yes |
| 18 | NPC name label drawn through its own speech bubble (Agnes Overdue, Old Man Mountain) | D.N.A. lobby; Swole Station | `d1080_02`, `b1080_16` | yes |
| 19 | "NEW!" stickers cover the pack title; a stray "Tip: Buying cards" chip floats over Sable; the shop's last dialogue line stays on screen over the equipment grid | Open a pack; Sable, Cards, Got it, Card Packs; Bertram's shop | `a1080_31`, `a1080_29_sable_packs`, `d1080_46_equipment_shop` | yes |
| 20 | Quest tracker shows "Say hello to Tilly Tonic" before Maren speaks and keeps it after the hello | Arrive in town; greet Tilly | `a1080_20`; run `p1_13` log 111.3 s | yes |
| 21 | Rules list overflow: last entry cut, cut words ("Militi:", "everyo"), three Primm rules share one icon, "+28 HP" rule missing from the Before-the-boss panel | Clench, Mortimer, Primm phase 1 | `b1080_24`, `d1080_26`, `d1080_35`, `d1080_36` | yes |
| 22 | UI scale 150 %: HP bar covers the rules header; hint box loses its last line | Settings, UI scale 150 %, any boss fight at 720p | `c720_22_board_ui150_text_larger` | yes |
| 23 | Two "Victory!" screens in a row; same 934 gold called "a Common card's worth" and "an Uncommon card's worth" on consecutive panels | Win any fight; gatekeeper reward panels | `a1080_13`, `a1080_05` | yes |
| 24 | Mortimer fight hung at turn 12 with "Click or press Space to continue" left on screen | Pilot with a debug heal every 15 s | run `p4_16` | unsure, likely a debug artifact |
| 25 | After the ending the hero stands behind a building, visible only through a dotted window | End of the ending sequence | run `p4_31`, `z_final.png` | unsure |

Across about 130 scripted runs there was **no crash and no script error**. One engine error line appears at every exit
(`RenderingServer::get_singleton()` is null) and is not player-visible.

---

# Part C. Against the benchmarks

**Basis.** None of these games was played or watched for this review. Prices, review shares and review counts were read from
public store and aggregator pages on Dec 28; lengths are HowLongToBeat main / main-plus-extras figures; design traits are general
knowledge. Treat the trait column as informed opinion, not observation.

| Game | Price | Length (main / with extras) | Steam positive (reviews) | Why it is a fair yardstick |
|---|---:|---|---|---|
| SteamWorld Quest | $24.99 | 14.5 / 20 h | 87 % (1,982) | Story RPG with card combat, hand-made art, tight small decks |
| Cross Blitz | $22.99 | - | 75 % (1,596) | Story card RPG; praised art, criticised balance and grind |
| Cardpocalypse | $24.99 | 11.5 / 15 h | 88 % (193) | Story card RPG with a walkable hub; note how few reviews |
| Thronebreaker | $19.99 | 27.5 / 36.5 h | 87 % (4,785 English) | Story, map exploration, puzzle battles, top-tier writing and voice |
| Slay the Spire | $24.99 | 12 / 47.5 h | 97 % | The standard for readable cards and intent |
| Monster Train | $24.99 | 3 / 32.5 h | 96 % | Busy boards that stay readable |
| Balatro | $14.99 | about 8 / 46.5 h | 98 % | Juice and clarity on a tiny budget |
| Wildfrost | $19.99 | 10.5 / 26.5 h | 91 % English (about 83 % all; opened near 60 %) | Lovely art; early reviews punished difficulty spikes |

The lesson in that table for this game: **story card RPGs with good art and fair balance land at 87 to 88 %; good art with
contested balance or grind lands at 75 to 83 %; and Wildfrost shows that difficulty spikes alone can open a beautiful game at
60 %.** The Wayward Path has the Cross Blitz and early-Wildfrost risk profile, without their art consistency.

## C1. Scores

7 means "on par with a well-reviewed indie in this genre". Confidence is how much the evidence supports the number.

| # | Area | Score | Confidence | Evidence | Main gap to the benchmarks | What would raise it by 2 |
|---:|---|---:|---|---|---|---|
| 1 | First impression | 5 | medium | 689 words and 19 locked boxes before a card; four art styles in ten minutes (`a1080_00a` to `00f`); hand cut off on the first board | Slay the Spire and Balatro have you playing a card inside a minute | Play the first card within two minutes; one art style from title to first fight |
| 2 | Battle-board clarity | 4 | high | Cost with no number, energy as 18 px orbs, infrastructure faces at 2.6 to 6.5 px, hand rules text off-screen, 8 to 11 rules in a cut list, tooltips over buttons (`a1080_01`, `c720_19`, `d1080_27`) | Slay the Spire and Monster Train show cost, energy and enemy intent large, and never hide a card | A numeric energy counter, cost numerals on every card, full hand cards on screen, rules list capped at three with the rest folded |
| 3 | Onboarding | 4 | high | Sensible lesson order; tips cover their subject; tutorial losable in 5 turns; 20 to 25 minute errand chain; traps and sacrifice untaught; 30 new terms in fight one | SteamWorld Quest introduces one idea per fight and never stops play for errands | Cut the errands to one visit; move tips off the board; teach traps before Brick |
| 4 | Core combat fun | 6 | low | Not played by a human. Rules are a sound attack-and-block game with resources; previews are good; sims show fights of 6 to 11 turns with real swings; bosses share one kit | Thronebreaker and SteamWorld Quest make each boss its own puzzle | Three more bosses as distinctive as Primm phases 1 and 2; fewer passive stat rules |
| 5 | Deckbuilding and collection | 6 | medium | 335 cards, four Paths, 83 pieces of gear, crafting, drafts, a collection book; but a 45-card minimum, a one-Path lock while shops and packs sell all four unmarked, Deck Station text at 9 px | Cross Blitz and Cardpocalypse keep decks small and every new card usable | Mark or filter off-Path cards; make the first packs on-Path; raise Deck Station card size |
| 6 | Visual quality and consistency | 5 | high | 2D painted work would score 7 to 8 alone; 3D zones would score 3 to 4 (`b1080_14`, `d1080_01`, `d1080_16`); at least four rendering styles; the hero differs between capsule, still and world | Every benchmark has one hand and one style | Bring the Gainlands, D.N.A., Dump and Capital to the Buffet's level, or hide the 3D behind painted backdrops |
| 7 | Game feel and juice | 5 | low | Judged from stills and logs only. Damage numbers, previews and trap pop-ups exist; numbers land on name plates; two Victory screens; a 30 fps default cap | Balatro and Monster Train are the bar; this cannot be shown to be near it | A human pass on hit feedback and timing; lift the 30 fps default |
| 8 | Music and sound | 4 | very low | **Not heard.** Scored on facts only: 126 tracks, 237 minutes, and credits that say the music is "written as code and played on the FluidR3 soundfont", a free General MIDI set; the trailer notes say no human has listened to the mix | Every benchmark has a recorded or produced score | A human listen first. If it sounds like MIDI, license or commission 20 minutes of produced music for title, town and battle |
| 9 | Writing and humour | 7 | medium | A read of about 60 random lines plus the scenes seen: consistent, gentle, British-office whimsy, good names, real jokes; but wordy (Crosspath's first visit alone is 12,500 words) and stage directions leak into dialogue | Thronebreaker is far above; this is level with Cardpocalypse | Cut a third of the early dialogue; show the skip on the box; fix the stage directions |
| 10 | World and exploration | 5 | medium | A hub, four zones and a capital with side dungeons, favours and secrets, good quest log and dotted map route; but "?" nodes everywhere, clipped maps, roofs over the hub, and 3D spaces that are not pleasant to look at | Thronebreaker's maps are a reason to play; here walking is a cost | Label node types; fix maps; fix the hub camera |
| 11 | Pacing and length | 5 | medium | See B5. Enough content for the claim; slow first hour; whole-dungeon restarts on any loss; level gates (5 to 8) with an unclear way to close them | SteamWorld Quest is 14.5 hours with almost no repeats | Retry at the boss door; a visible dialogue skip; a clear "do this to reach level 8" |
| 12 | Technical polish | 6 | medium | No crash or script error in about 130 runs; battles at 150 fps and 1.1 s loads; but 25 logged bugs, mostly overlaps and cut text, 9 s of black window at boot, 13.9 s first town load, a windowed 1600x900 first launch, 2 GB in town | The benchmarks ship with few visible layout faults | Fix the 15 cheap layout bugs; add a splash; fullscreen by default |
| 13 | Steam page appeal | 5 | medium | Capsule does not say "card game"; every battle shot is a staged turn 1; four art styles on the page; trailer has a blown-out shot at 17.6 s and an error message at 22.4 s; $19.99 beside a free itch.io build | Benchmarks sell the board in the first screenshot | A capsule with cards on it; real mid-game boards; fix and slow the trailer; a demo |

**Average: 5.2.** Two of the thirteen (7 and 8) are barely evidenced; without them the average is 5.3.

## C2. Overall verdict

**Expected Steam result as it stands: about 70 % positive ("Mostly Positive", at the low edge), with a plausible range of 60 to
78 %, on a small number of reviews.** How that estimate is built:

- The comparable band for story card RPGs is 75 to 88 %. This game sits below Cross Blitz (75 %) on art consistency and on
  first-hour friction, level with it on balance complaints, and above it on nothing that shows in the first two hours except
  writing.
- Refund-window risk is high: the first two hours contain the roofs, the errand chain, the unreadable hand, the off-Path pack and
  the first dungeon restart. Steam's refund limit is two hours.
- AI art is disclosed. Public figures put AI-disclosing games at a lower median score (84.6 % against 88.3 %) and about half the
  review volume. Here the AI look is visible because styles change between screens, which is what draws those reviews.
- Roughly half of Steam releases never reach 10 reviews. Nothing on the store page as it stands argues this one will escape that.
- What holds the floor up: it does not crash, it is generous (no loss takes anything), the writing has a voice, and there is a lot
  of game.

**Five negative reviews it would plausibly get**

1. "I can't read the cards. Cost is a swirl, energy is two dots, and at 720p the text is mush. Refunded."
2. "Forty minutes in I'd fought three times and talked to a turtle five times."
3. "Lost to the boss, got sent back to room one. Did it again. Lost again. Uninstalled."
4. "AI art, and you can tell because the hero looks different on every screen. The 3D zones look like a different, cheaper game."
5. "My first pack had zero cards I could put in my deck. The shop sells you things you can't use and doesn't tell you."

**Five positive reviews it would plausibly get**

1. "Genuinely funny. A lich in accounts payable and a zombie temp agency. The writing carried me through."
2. "A proper single-player card RPG with a real campaign, drafts, puzzles and a post-game, and no microtransactions."
3. "The card art and portraits are lovely and every one of the 335 cards has its own picture."
4. "Fights are quick, the previews tell you exactly what an attack will do, and losing never costs you anything."
5. "Four Paths that actually play differently, and Primm's phases are a clever final exam."

**Verdict: ready after fixes. Not ready today.** The must-fix list in Part D is about three to five weeks of work, most of it small,
and it should be followed by something this review could not provide: **five strangers playing the first two hours while someone
watches.** The owner plays the game himself, but the project's playtest feedback log is empty, its own records say the trailer's
sound has not been heard by anyone, and the playtime on the store page comes from a model. Launching at $19.99 on that basis is the largest single risk, and it is cheaper to remove than any item on the list.

---

# Part D. The fix list

Ranked by how many reviews and refunds each problem is likely to cost, with the first hour weighted heaviest. Effort: S under a
day, M up to a week, L more. The same list, with a "known" column, is in [`fix_list_dec28.csv`](fix_list_dec28.csv).

| # | Problem | Where | Why it costs reviews | Fix | Effort | Type | When |
|---:|---|---|---|---|---|---|---|
| 1 | Cost, energy and card text are the hardest things to read; the hand is cut off; text settings do not reach the battle | Battle, all sizes; worst at 720p | A card game whose cards cannot be read is refunded in ten minutes | Numeric energy counter beside the hand; cost numeral on every card including 1-cost; raise the hand so the cost and first rules line show; make hover zoom at least 40 % of screen height; make "card text size" scale the zoom | L | code | must |
| 2 | 20 to 25 minutes of errands, 65 boxes and five Maren visits between the cave and the first zone; no skip shown on the dialogue box; two presses per box | Crosspath, "Settling In" chain | It is inside the refund window and it is not the game | Collapse to one Maren visit and one shop stop; make equip and deck-save steps optional hints; show the existing Esc skip on the box (or add hold-to-skip); one press per box | M | data, code | must |
| 3 | Tutorial tips sit on the units and panels they describe; two tips contradict | First duel | The first fight teaches the player to click through text they cannot use | Anchor tips to free board space; delete "Hoarding is encouraged" or the Defeat tip's opposite | S | code, data | must |
| 4 | Roofs fill half the first town view; hero walks inside a cottage | Crosspath arrival, south road | The first look at the hub is a roof | Fade or cut foreground roofs near the camera; fix the cottage collision; raise the arrival camera | M | art, code | must |
| 5 | Shops and packs sell all four Paths unmarked to a one-Path deck; first pack had no usable card | Sable, packs, Deck Station tip | Feels like being cheated with the first 100 gold | Badge every card "fits your deck" or grey it; make the first two packs on-Path or Pathless; say in the tip that other Paths are for later | S | code, data | must |
| 6 | Any loss inside a dungeon restarts it from room 1; zone bosses have no retry; Concede does not warn | All dungeons | The most likely mid-game quit point; sims clear a first dungeon in one go 4 to 33 % of the time | "Retry this fight" once per dungeon, or a checkpoint at the boss door; add the warning line to Concede | M | code, design | must |
| 7 | The first dungeon opens three levels early and takes 16 of 17 HP in one room; "no healing after battles" is a grey 12 px line; no clear route from level 5 to 8 | Gainlands, House of Gains door | A new player walks in, is crushed, and does not know why | Make the door panel say "you are level 5, this is level 8, do X first" with a button to the favours; show the zone-HP rule as a real pop-up once | S | data, code | must |
| 8 | 5 to 11 "Rules of this fight" in a tiny list that scrolls and cuts off | Every dungeon fight and boss | Nobody reads it, then loses to it | Show at most three rules; fold zone-wide rules into one line; announce each boss event when it fires | M | design, code | must |
| 9 | One extra E throws away the gatekeeper's card; the post-Primm reward ignores E | Gatekeeper reward; reward screens | A lost reward after the hardest fight so far | Reward panels ignore input for half a second and never close without a choice or an explicit Skip; make E, Space and Enter behave the same on every panel | S | code | must |
| 10 | Early fights can be lost by a passive player or to untaught rules; fights start on the last E of a dialogue | Tutorial, Store Room, outskirts roamer, Brick Bronson | Losing the tutorial or a forced errand fight reads as unfair | Make the first duel unlosable before turn 6; move the sacrifice enemy and Brick's trap behind a one-line lesson; add "Ready?" | S | data | must |
| 11 | First boss pays three Commons, one already capped; rewards feel flat | Cave boss reward | The first big win gives nothing | Guarantee an Uncommon of the player's Path; never offer a capped card | S | data | must |
| 12 | Store page: capsule shows no cards; staged turn-1 boards; trailer faults; mixed art | `steam/` | Decides whether anyone clicks at all | New capsule with a card fan; three real mid-game boards; fix the 17.6 s and 22.4 s trailer shots; slow the cuts | M | art | must |
| 13 | First launch on an integrated GPU picks 50 % render scale and a 30 fps cap although the machine holds 49+ fps; opens windowed at 1600x900 after 9 s of black | Boot, Settings | The game looks blurry and sluggish for no reason | Default to Medium at 100 % scale with a 60 cap unless a quick benchmark fails; fullscreen by default; a splash image at boot | S | code | must |
| 14 | Cheap, visible text faults: Compostella's rule wrong by +2/+2; ending box runs off the screen; stage directions as dialogue; map labels cut; damage numbers on name plates; double zone title | Listed in B7 (6, 7, 9, 10, 11, 12) | Each one is a screenshot in a negative review | Fix each; add a check that no text box exceeds the screen | S | data, code | must |
| 15 | No outside player has been watched playing, no full human playthrough has been timed, and the trailer mix is unheard; "15 to 20 hours" comes from a model | Whole project, store text | Unknown unknowns; a claim that may be wrong | Five outside players for two hours each, watched; one full playthrough timed; a human listen to music and trailer | M | design | must |
| 16 | The 3D zones look far below the 2D art (Gainlands, D.N.A., Dump, Capital) | World | "Looks like two different games" and the AI-art complaint | Bring one zone a month to the Buffet's level; until then pick store shots from 2D screens and the Buffet | L | art | should |
| 17 | Path balance: Beefcake 34 % at Primm against Necrocrat 81 %; Chef Fennel 38 to 44 % for two Paths; Clench 20 % for Gourmand | Sims, B3 | Players of the weak Path hit a wall at the very end | Retune Primm phases 1 and 3 against Beefcake; soften Fennel and Clench for off-Paths; rerun at 100 games per cell | M | data | should |
| 18 | The Path choice is made from 56 px sample cards and a wall of small text | New game | The biggest decision is a guess | One line per Path on how it plays, two large sample cards, and "you can change later" if true | M | design | should |
| 19 | Busy boards overflow: 7 to 9 enemy cards under the turn panel; tooltip over To Combat; reward card overlap | Late fights, reward screen | Late-game fights become hard to operate | Shrink or stack enemy rows past six; keep tooltips off the right column; fix the reward hover | M | code | should |
| 20 | Every dungeon room is "?" | All node maps | Removes the route choice the map promises | Show node type icons for rooms one step ahead | S | code, data | should |
| 21 | The zone-freed moment has no scene and its panel is buried under toasts | After each zone boss | The four big pay-offs of the campaign land flat | One painted still per zone; queue toasts after the panel | M | art, code | should |
| 22 | Long loads: 13.9 s first town, 6 to 8 s Capital; first-open hitches on map, Deck Station and quest log | Town, Capital | Feels heavy on modest machines | Preload the three panels during the town load; show a tip screen with progress | M | code | should |
| 23 | Draft: Enter spends the reroll; wrong copy about rivals; no length warning; seven modes at once in the Shuffle House | Draft cart, Shuffle House | A good mode with a bad first minute | Focus the first card; correct the text; say "about 25 minutes"; unlock modes one at a time | S | code, data | should |
| 24 | Bosses share one kit; hidden traits can go unseen; common units decide the fights | Four zone bosses, Spotless, Quota | "All the bosses are the same" in longer reviews | Give each zone boss one rule as bold as Primm's | L | design | after launch |
| 25 | Price against proof: $19.99, no demo, a free itch.io build in the wild, music of unknown quality | Store | A weak first week sets the review tone | Launch at $14.99 or with a demo of the first zone; decide after the playtests | S | design | should |

## D1. Must, should, after launch

- **Must fix before launch (15):** items 1 to 15.
- **Should fix (9):** items 16 to 23 and 25.
- **After launch (1):** item 24.

## D2. Cheap changes with a big effect

Each is a day or less.

1. Move the tutorial tips off the board and delete the contradicting tip (3).
2. Make reward panels refuse to close on a stray E (9).
3. Badge cards that fit the player's deck in shops and packs, and make the first packs on-Path (5).
4. Change the integrated-GPU default to 100 % scale and 60 fps, fullscreen (13).
5. Add the dungeon-restart warning to Concede and a plain level warning with a route on the dungeon door (6, 7).
6. Guarantee a usable Uncommon from the first boss (11).
7. Fix Compostella's rule text, the ending text box and the stage directions (14).
8. Put a number on energy and on every card's cost (the cheapest part of 1).

## D3. What not to change

1. **The writing's voice.** It is the one area at benchmark level. Cut length, not character.
2. **The card art and the painted 2D screens** (portraits, node maps, stills, the pack table, the Shuffle House). They are what the
   store page should be built from.
3. **The defeat panels and the "nothing is ever taken from you" rule.** Honest, specific and kind.
4. **The combat previews and confirms** ("-2 HP if unblocked", "You have 2 energy left and can still play 2 cards").
5. **One click to play a card, and battle speed.** Fights load in about a second and run far above 60 fps.
6. **The quest log's "where to go" line and the dotted route on the map.**
7. **The draft pick screen's card size.** It is the proof that the game can show a readable card; use it as the model for the rest.
8. **Primm's first two phases.** They are the best-designed fights seen.
9. **The plain AI disclosure in the credits and the store survey.** Keep it exactly as honest as it is.

---

# Afterword. What the project's own records already say

Written after the review above was finished. Only then were the project's reports, inbox, earlier critic passes and design notes
searched, and only to mark each of the 25 problems as known or not. Nothing above was changed because of them except two
corrections of fact: a dialogue skip exists in the code (Esc, then a confirm), and the owner does play the game himself.

| Known already | Count | Items |
|---|---:|---|
| Yes | 10 | 1, 4, 5, 6, 16, 17, 18, 20, 22, 25 |
| Partly | 14 | 2, 3, 7, 8, 9, 10, 11, 12, 13, 14, 15, 19, 21, 24 |
| No | 1 | 23 (draft: reroll focus, wrong rival text, no length warning) |

The detail for each is in the last two columns of [`fix_list_dec28.csv`](fix_list_dec28.csv). Three patterns matter more than the
count:

1. **Most of the worst problems are old and were deferred, not missed.** The cut-off hand (kept by a "board layout stays" rule),
   the missing energy counter (asked for on Nov 6 and Nov 10), off-Path packs (Nov 6; the owner chose Path-neutral packs), the
   dungeon restart (Nov 6, only Primm got a retry), "?" rooms (fixed for the castle only), the unreadable Path choice (backlog),
   Beefcake against Primm (Dec 16, fix proposed and not applied), the price and demo question (Dec 23, undecided). An outside
   reviewer ranks these 1, 5, 6, 17, 18, 20 and 25. They are owner decisions, and they are the ones that cost reviews.
2. **Several things recorded as fixed are still visible in the build.**
   - Tutorial tips over the units: reported Oct 31, Nov 7 and Nov 12; recorded as fixed on Dec 8-9; still seen (`a1080_04`, `a1080_09`).
   - Roofs over the hero in Crosspath: the Nov 19 "fix" is the dithered window, which is what the review saw as a hole in the roof
     (`b1080_06`); the arrival view is still half roof (`a1080_20`).
   - "Rules of this fight" overflow: recorded as fixed on Dec 3 by making it scroll; the last entry is still cut (`b1080_24`, `c720_19`).
   - E on reward panels: fixed twice (Nov 11-12, Dec 17); two new cases found (bug log 1 and 13).
   - "The Text size setting scales cards" (Nov 20): at 1280x720 in battle the hover card, rules list and phase list measured the
     same pixels on "Larger" (`c720_21` against `c720_23`).
3. **Two defaults the project judged correct are, from outside, mistakes.** The Low-end preset on this laptop was recorded on Dec 3
   as "nothing needed fixing", although the project's own numbers show Medium holding 60 fps on it. And the errand chain was timed
   by a bot at about three minutes, which says nothing about a person who reads 65 boxes.

Where the records agree with this review without being asked: the trailer's sound has not been heard by anyone, the store's
"15 to 20 hours" comes from a model (16.5 hours), and the playtest feedback log has no entries.

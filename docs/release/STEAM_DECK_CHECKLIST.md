# Steam Deck checklist

Written Dec 9 night (Part D). What was checked on this PC, what could not be, and what you check with a Deck in your hands.
Nothing here was tested on a real Steam Deck: this PC has none. "Checked here" means with simulated controller input and a
1280x800 window.

## 1. What Valve looks at for "Verified"

| Requirement | State | How it was checked |
|---|---|---|
| Every action with the controller, no mouse or keyboard needed | see section 2 | `bash tools/run_gamepad_smoke.sh` (pad events only; the run fails if a key or mouse event reaches the game) |
| Button prompts show controller glyphs when a controller is used | yes | prompts come from `PromptText` / `InputDevice` and switch on the last device used; tests `tests/ui/test_pad_*` |
| Text readable at 1280x800 | see section 3 | shots in `docs/overnight_shots/dec09n/deck/` |
| The default settings run well | not measured on a Deck | see section 5 |
| No launcher, no outside account | yes | the game starts on its title screen and never opens a browser by itself |
| An on-screen keyboard comes up for text entry | **to check on a Deck** | text entry: the hero's name, the Deck Station's search box, a deck's name, the bug report's note |

## 2. Controller

Default layout (every action can be rebound in Settings, Controls, except Start):

| Action | Pad |
|---|---|
| Walk | left stick or D-pad |
| Interact, confirm | A |
| Back, cancel, close, dismount | B |
| Pause menu | Start |
| Menu | D-pad up |
| Quest log; tracked quest previous / next | D-pad left; LB / RB |
| Packs; Wardrobe | D-pad right; D-pad down |
| Character; Deck Station | Y; X |
| Map | View (Back) |
| Sprint (hold) | L3 |
| Camera: next angle | R3 |
| Camera: zoom | the Share / Misc button |
| Battle: next phase | X |
| Battle: end turn at once | View (Back) |
| Battle: inspect the selected card | Y |

Things to know for the Deck:
- **Camera zoom is on the Share / Misc button, which the Deck does not have.** In the Steam Input layout, put it on a back
  grip (L4), or rebind it in Settings, Controls. Everything else is on buttons the Deck has.
- **Typing.** The Deck Station's search box cannot be typed into with a controller (known issue; the Path, type, cost and
  rarity filters do the same job). The hero's name and a deck's name need the on-screen keyboard: Steam + X on a Deck.
- The Dealer's Visor's face-up card cannot be enlarged with a controller (known issue).

## 3. The 1280x800 pass

The game draws on a 1920x1080 canvas and scales it to the window, keeping its shape. At 1280x800 (16:10) the picture is
1280x720 with a 40-pixel band above and below. Nothing is laid out differently, so a screen that fits at 1280x720 fits
on the Deck. The smallest text the style guide allows (18 on the canvas) is 12 pixels tall on the Deck's screen.

Results of tonight's pass are in "Results" at the end of this file.

## 4. Builds

- **Windows build through Proton.** This is what a Deck would run today. The game uses Direct3D 12 by default on Windows;
  under Proton that goes through VKD3D. **To check on a Deck:** that it starts, and whether `--rendering-driver vulkan` as a
  launch option runs better (Godot's Vulkan renderer under Proton is the commoner path).
- **Native Linux build: not made.** The project has no Linux export preset and this PC has no Linux export templates
  (only the Windows ones are installed, about 1 GB more to download), and there is no Linux machine here to run the result
  on. A build that was never started once is not something to ship. When you want it: install the 4.7.2 Linux templates,
  add a "Linux" preset copied from "Windows Desktop", export, and run the exported smoke on a Linux PC or a Deck.

## 5. To check with a Deck in your hands

1. It starts from Steam (or as a non-Steam game) without a keyboard.
2. The title screen takes the D-pad at once; New Game, the name box (Steam + X), the Path choice.
3. The first walk, the first duel (play a card, attack, end the turn, the pause menu, Concede), the first shop.
4. Frame rate in the Capital and in a late duel on the default settings; then with Settings, Graphics, Low-end mode on.
   Aim: 30 or more everywhere, 40 or more in duels.
5. Battery: an hour of play; note the watts shown in the performance overlay.
6. Suspend and resume in a duel and in a zone: the game goes on, the music comes back.
7. The on-screen keyboard for the Deck Station's deck name.
8. Sound through the speakers: nothing clips at full volume.
9. Saves: quit from a zone, start again, Continue lands where you were.
10. Steam Cloud, once it is set up in Steamworks (see the report's "What is left for Steam").

## Results

### Dec 9 night

**Controller only: passed.** `bash tools/run_gamepad_smoke.sh` plays with pad events alone (it fails if one key or mouse event
reaches the game) and ended OK at 1600x900 and again at 1280x800 (about 212 s each). What it covers now:

| Step | By pad |
|---|---|
| New game, the wake-up lines, the Path choice, Begin | A, D-pad |
| The gate and its confirm box, the first walk | stick, A |
| Maren's welcome; Sable's shop (category, a card bought, back) | A, D-pad, B |
| A pack opened from the menu; the Deck Station (a rack slot) | D-pad up, A, B |
| A real duel turn: keep the hand, play a card, combat, end the turn | A, X |
| Bertram, a roamer, the gear; Character (Y), Quest Log (D-pad left, RB), map (View) | |
| **New tonight:** twelve more town screens, each one opened, walked with the D-pad and closed with B: Sable's stall, Tilly's supplies, Bertram's armory, Fenwick's packs, Auntie Alembic's, the Undercroft arena, the Collection Book, Threadwell's, the travel map, the Deck Station, the Wardrobe, Card Packs | D-pad, B |
| The pause menu, Settings, the Controls page, back out | Start, D-pad, A, B |
| **New tonight:** Concede in a duel: Start, Concede, the confirm box, the duel is lost | Start, D-pad, A |

**Found and fixed by the new steps:** at Fenwick's, a new player's stall has only locked packs, and the D-pad had nowhere to
go but the close button. Locked tiles take the controller's focus now (test in `tests/ui/test_dec09n_fenwick_shop.gd`).
The travel map of a new game has one control (close) because there is no stop to travel to yet; that is right.

**Not covered by the pad smoke** (each has pad tests of its own or was checked on earlier nights, but was not walked
tonight): the zone minigames and card games, the Shuffle House's draft tables, Octavia's puzzles, dungeon maps, the Lab,
the ending. They use the same focus system (`PadFocus`, `PadClick`); play one of each on the Deck.

**Button prompts switch by themselves: passed.** The smoke's first pad press turns "[E]" into "[A]" and the hint line into
"Left stick"; a key press turns them back (tests `tests/ui/test_pad_*`). Settings, Controls, "Controller button names" picks
Xbox, PlayStation or Nintendo names, or follows the controller.

**1280x800: passed, with one thing to decide.** 26 screens were shot at 1280x800 with the pad run:
`docs/overnight_shots/dec09n/deck/` (`_sheet_1.jpg` to `_sheet_3.jpg` show them all). The window shows the 16:9 picture
(1280x720) with a band above and below; nothing is cut off, no panel runs off the screen, every button is reachable.
**Small text is small on a 7-inch screen:** the caption sizes (15 to 17 on the canvas: the Deck Station's deck list, the
arena's rule lines, the equipment tiles) are 10 to 11 pixels tall at this size. Settings, Text, has UI scale (0.9 to 1.5)
and Text size (Normal, Large, Larger) for exactly this, and the screens hold at 1.5. Decision for you: start the game at UI
scale 1.25 when it runs on a Deck (Steam sets the environment variable `SteamDeck=1`). Not done tonight because it cannot
be tried on the device from here.

**Linux build: not made** (section 4): no Linux preset, no Linux templates on this PC, nothing to run it on.

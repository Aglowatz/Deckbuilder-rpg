# Steam Deck readiness

Where the game stands against Valve's Deck checks, measured on this PC at the Deck's 1280x800. **Nothing was run on a real Steam Deck: there is none here.** No code was changed for this; what would need changing is listed as decisions at the end. The longer notes from Dec 9 are in `docs/release/STEAM_DECK_CHECKLIST.md`.

Valve rates a game Verified, Playable, Unsupported or Unknown, and it does the rating itself after release (you cannot ask for it early; a game with Deck players gets reviewed in time). The four things it checks are input, display, seamlessness and system support.

## Summary

| Valve's check | Today | Verdict |
|---|---|---|
| **Input**: whole game with the controller, right button pictures, on-screen keyboard for typing | whole game plays by pad; button names switch by themselves; typing boxes do not open a keyboard | **passes for Playable, fails for Verified** (the keyboard) |
| **Display**: 1280x800 supported, text readable | runs at 1280x800 (16:9 picture with a 40-pixel band above and below); default text is smaller than Valve's line | **passes for Playable, likely fails for Verified** (text size) |
| **Seamlessness**: no launcher, no compatibility warnings | no launcher, no account, no browser | passes |
| **System support**: runs on Proton with default settings at a playable frame rate | unknown: never run on Proton or a Deck | **unknown** |

**Expected rating if nothing changes: Playable** (if it runs well on Proton), not Verified. Two small pieces of work would close the gap (decisions 1 and 2).

## Input

**Controller-only run at 1280x800: passed today** (231 s, 734 controller events, 0 key or mouse events, no script errors). `GODOT_ARGS="--resolution 1280x800" bash tools/run_gamepad_smoke.sh` plays a new game with controller events alone and fails if a single key or mouse event reaches the game: new game, the Path choice, the first walk, shops, a pack, the Deck Station, a real duel turn, the Character page, the Quest Log, the map, twelve town screens, the pause menu and Settings, and Concede.

Not walked by that run (same focus system, tested on their own): the zone minigames, the Shuffle House draft tables, Octavia's puzzles, dungeon maps, the Lab, the ending. Play one of each on a Deck.

**Button pictures.** Prompts follow the device last used: "[E]" becomes "[A]" at the first pad press. Settings > Controls can fix them to Xbox, PlayStation or Nintendo names. The Deck's buttons carry Xbox letters, so the default is right.

**Default layout** (the game's own; every action but Start can be rebound):

| Action | Button | | Action | Button |
|---|---|---|---|---|
| Walk | left stick or D-pad | | Map | View |
| Interact, confirm | A | | Sprint (hold) | L3 |
| Back, close | B | | Camera angle | R3 |
| Pause menu | Start (Menu) | | Camera zoom | Share / Misc: **the Deck has none** |
| Game menu | D-pad up | | Battle: next phase | X |
| Quest log; previous / next quest | D-pad left; LB / RB | | Battle: end turn | View |
| Packs; Wardrobe | D-pad right; D-pad down | | Battle: inspect card | Y |
| Character; Deck Station | Y; X | | | |

For Steam's side: choose the standard **Gamepad** template as the default Steam Input layout. To give the Deck camera zoom, add one binding in that layout (a back grip, L4, sending the Share button), or leave it: zoom is also in Settings.

**Typing: where the on-screen keyboard is needed.** Every one is optional; the game can be finished without typing a letter.

| Box | What happens without a keyboard |
|---|---|
| a save slot's name | it is called "Save 1" to "Save 5" |
| a deck's name | it keeps its default name |
| a gear loadout's name | it keeps its default name |
| the Deck Station's search | the Path, type, cost and rarity filters do the same job |
| the bug report's note | the report can be made with an empty note |

On a Deck the player can open the keyboard by hand (Steam + X). Valve's Verified line asks the game to open it by itself when a text box takes focus. That needs the Steam SDK (one call, `ShowFloatingGamepadTextInput`), which is the same plug-in the achievements need.

Also known: the Dealer's Visor's face-up card cannot be enlarged with a controller.

## Display

The game draws a 1920x1080 canvas and scales it to the window, so at 1280x800 everything is two thirds of its designed size, with a 40-pixel band top and bottom. Nothing overlaps or falls off: a screen that fits at 1280x720 fits on the Deck.

**Text size at 1280x800, default settings.** Valve's line: no text smaller than 9 pixels tall, and it recommends 12.

| Text | Size on the canvas | On the Deck (font size) | A capital letter is about |
|---|---|---|---|
| smallest labels in the game (a counter on the battle board, a sleeve button and a filter button in the Deck Station) | 15 to 16 | 10 to 10.7 px | 6.5 to 7 px |
| the Deck Station's compact layout (used below 900 pixels of height, so on the Deck) | 13 to 14 | 8.7 to 9.3 px | about 6 px |
| captions, counts (the style guide's smallest: 17 to 19) | 18 | 12 px | 7.7 px |
| card rules text on a full-size card | 20 | 13.3 px | 8.5 px |
| dialogue, body text | 22 to 24 | 14.7 to 16 px | 9.4 to 10.2 px |

These are worked out from the font sizes in the code and the two-thirds scale; the letter heights use the font's proportions (a capital is about 0.64 of the font size). They were not read off a Deck's screen.

So at the default settings, dialogue and body text pass; card text is on the line; captions and the smallest labels are under it. The game already has the cure in Settings: **Text size** (Normal, Large, Larger), **UI scale** up to 1.5, and separate card and tooltip text sizes. At UI scale 1.25 the captions reach 15 px and card text 16.7 px. What is missing is choosing that by itself on a Deck (decision 2).

## Seamlessness

No launcher, no login, no outside account, nothing opened in a browser. The game starts on its title screen and the D-pad works at once. The "Report a Bug" button opens a folder window on Windows; on a Deck that would open the desktop file manager or do nothing. Harmless, but worth a look on the device.

## System support

- **Only a Windows build exists.** On a Deck it runs through Proton. The game uses Direct3D 12 by default, which Proton translates (VKD3D). Godot's Vulkan path is the commoner one under Proton; the "Play with Vulkan" launch option is already in `build_for_steam.md` and may be the better default there. **Unknown until tried.**
- **No native Linux build:** no Linux export templates on this PC and no Linux machine to run one. Not needed for Verified (Proton counts).
- **Performance: unknown.** The Deck's chip is roughly in the class of this PC's Ryzen 4500U graphics, slightly stronger, at fewer pixels. Here the game holds 54 to 70 fps walking on Medium at 1080p, and it starts new integrated-GPU players on its Low-end preset at 30 fps. That suggests it is playable on a Deck; it is an inference, not a measurement.
- Saves: Proton keeps `%APPDATA%` inside the game's own prefix, and Steam Cloud's `WinAppDataRoaming` rule follows it, so the Cloud settings in `steam_cloud.md` should work unchanged. To check on the device.

## To check with a Deck in hand

1. It installs and starts from Steam with no keyboard. Try both the default start and "Play with Vulkan".
2. New Game, the Path choice, the first walk and duel, a shop, the Deck Station, the pause menu.
3. Read a card's rules text and a caption at arm's length. Then Settings > UI scale 1.25 and look again.
4. Steam + X in a deck's name box.
5. Frame rate in the Capital and in a late duel, on the settings the game chose.
6. Suspend and resume in a duel and in the world.
7. Battery: with the 30 fps Low-end preset and with Medium.

## Decisions (no code was changed)

1. **Open the on-screen keyboard by itself.** Needs the Steam SDK plug-in (GodotSteam), so it rides with achievements: about an hour on top of that work. Without it the Deck rating tops out at Playable. Recommended: do it when achievements are built.
2. **Larger text on a Deck by default.** When the game sees it is running on a Deck (Steam tells it through the SDK, or the 1280x800 screen does), start with UI scale 1.25 and Text size Large. About two hours with tests. Recommended, in the same pass as 1.
3. **Camera zoom on a button the Deck has.** A Steam Input binding (no code) or a different default button (code). Recommended: the Steam Input binding.
4. **A native Linux build.** Not recommended before release: Proton is what Valve tests, and a build nobody can run here should not ship.

What to tick on the store page today: **Partial Controller Support** (`store_text.md`, section 4). Steam's "Full" asks that text entry works with the controller too.

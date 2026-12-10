# UI style guide

Written Dec 9 night (Part E) from what the game already does. It is the rule a screen is checked against; where a screen
differs, the screen is fixed, not the guide. The numbers are in the 1920x1080 design canvas (the window stretches it; the
smallest supported window is 1280x720 and the Steam Deck is 1280x800).

## 1. Two families, one rule for which to use

| Family | Where | Built with |
|---|---|---|
| **Storybook** (wood, brass, gold corners, plum panels) | Everything that belongs to the world: shops and stalls, the battle table, minigames, the Deck Station, dungeon maps | `UIStyle`, `UIKit`, `UiSkin`, `FancyButton`, `OverlayScreen` |
| **Stained glass** (deep blue-violet pages, gold lead lines, glass buttons) | Everything that belongs to the game itself: the title and pause menus, Settings, the Journal, the Collection Book, pop-ups, tooltips, reward boxes, the Shuffle House tables | `GlassTheme`, `PopupFrame`, `AnnouncementScreen`, `ConfirmDialog`, `RewardPopup` |

A screen uses one family for its frame. A pop-up over any screen is always stained glass.

## 2. Colours

| Use | Colour | Constant |
|---|---|---|
| Body text on dark | parchment `#f3e9d2` | `UIStyle.PARCHMENT` (`GlassTheme.TEXT` `#f2ecdd`) |
| Titles, prices, the thing to look at | gold `#e8b04a` | `UIStyle.GOLD` (`GlassTheme.TITLE` `#f4ce78`) |
| Secondary text (a count, a caption) | muted lilac `#a89bb5` | `UIStyle.MUTED` (`GlassTheme.SECONDARY`) |
| Good news (a win, a heal, XP) | green `#6fbf73` | `UIStyle.GOOD` |
| Bad news (a loss, cannot afford) | red `#d9534f`, on dark text `#ff9d98` | `UIStyle.DANGER` |
| A warning that is not an error | amber | `LevelHints.AMBER`, `GlassTheme.CAUTION` |
| A Path | its colour from `core/data/path_palette.json` only | `UIStyle.affinity_color` / `affinity_text_color` |
| Panels | ink `#14101c`, plum `#241c30`, plum light `#352a45` | `UIStyle.INK`, `PLUM`, `PLUM_LIGHT` |

Rules:
- **Muted is for captions, never for a sentence the player must read.** A hint, a rule or a reason is parchment (it may be
  darkened by up to 0.15). Fenwick's locked packs broke this rule until Dec 9.
- A Path colour is never typed in a screen; it comes from the palette file.
- Text on a picture gets an outline or sits on a dark plate.

## 3. Type

| Style | Font | Size | Use |
|---|---|---:|---|
| Title (`TitleLabel`) | Cinzel | 44 (a screen's name 44 to 62) | one per screen |
| Heading (`HeadingLabel`) | Cinzel | 28 (21 to 26 in a tile) | a section, a tile's name |
| Body | Alegreya Sans | 22 (never under 18) | sentences |
| Caption | Alegreya Sans | 17 to 19 | counts, labels over a number |
| Button | Alegreya Sans Bold | 24 | |
| A speech line | Alegreya Sans Italic | 24 to 28 | what a character says on a screen |

- Nothing a player must read is under 18. Card text follows its own setting (Settings, Card text size).
- Every label that can grow (a name, a translated or Large-text line) wraps (`AUTOWRAP_WORD_SMART`) inside a minimum width;
  it never runs off its panel.
- UI scale runs from 0.9 to 1.5 (Settings). A screen must still reach all its buttons at 1.5: a row that no longer fits
  scrolls (`ScrollKit`), it is never cut off.

## 4. Buttons

| Kind | Variation | Use |
|---|---|---|
| Primary | `PrimaryButton` (amber) | the one thing the screen wants: Buy, Fight, Continue, Keep |
| Plain | default | everything else |
| Danger | `DangerButton` (red) | cannot be undone or costs the fight: Concede, Quit, Delete |
| Ghost | `GhostButton` | a quiet toggle in a row |
| Close | `UiSkin.close_button` (the round X, top right) | every overlay; Esc and pad B do the same |

- All buttons are `FancyButton` (hover: grow to 1.04 with `ui_hover`; press: 0.96 then `ui_click`). A bare `Button` is only
  used as an invisible tile that holds a picture.
- Sizes: a pop-up's main button 260x62; a row button 200 to 260 x 52 to 62; a tile button 170x44. Never under 44 high.
- One primary button per screen or pop-up. The safe answer of a question is on the right and plain; the dangerous one is
  on the left and red (`ConfirmDialog.ask(..., danger = true)`).
- A button that cannot be used now stays visible and says why when pressed or hovered (a toast or a tooltip). It does not
  vanish, and it does not fail silently.

## 5. Panels, tiles and spacing

- Screen frame: `OverlayScreen` (title top left, close top right, gold in the header for the purse).
- Spacing steps: 4, 8, 12, 16, 26, 46. A column of text uses 8; a row of tiles 16 to 26; a pop-up's column 16.
- A tile's content fills the tile or sits in its middle. **No tile shows an empty slab** because another state of the
  same tile needs more room (Fenwick, Dec 9).
- Tiles of one row line up: the same picture height and the same text block height in every tile.
- A locked thing shows what it is (its picture, a parcel or the padlock) and says so in words, with when it opens:
  **"Not in stock yet"** for goods a shop will sell later (Fenwick, Tilly, Threadwell; "Coming soon" at Bertram's, the
  owner's Dec 8 wording), **"Locked"** for a fight, a tier or a price, **"No station yet"** on the travel map.
- "???" is only for things the player has not discovered: an entry of the Collection Book, a hidden feat, an unvisited
  dungeon's name, a later arena tier's prize. It is never the name of something a shop shows on its shelf.

## 6. Pictures and icons

- A reward is always shown with its picture: the big tiles of `RewardPopup` in a reward box, `RewardChips` (a small square
  icon beside each name) in a line. A reward is never words only.
- Icon sizes: 22 to 30 inline in a row, 34 to 46 in a result line, 74 in a reward tile.
- Painted icons (`IconArt`) are shown in full colour; a glyph fallback (`CardIcons`) is tinted parchment or its Path colour.
- Cards are always `CardView` at a scale, never a cropped picture. A card that can be read at a larger size grows under
  the pointer (`CardHoverZoom`), except under a pop-up or a result (`UiCover`).

## 7. States

| State | Look |
|---|---|
| Hover | grows a little; a card lifts |
| Controller focus | the gold focus frame (`PadFocus`); every screen starts with a sensible focus |
| Pressed | shrinks to 0.96 |
| Disabled / locked | darker (0.4 to 0.5), still readable, says why |
| Selected | gold outline |
| New | the small "NEW" tag in gold |

## 8. Pop-ups

- Order on screen: title, one or two sentences, the reward or the choice, the buttons. At most about 900 wide.
- A result pop-up says won or lost in its title, shows what was earned with pictures, and has Continue.
- E / Enter / Space / pad A confirm; Esc / pad B cancel or close. Esc closes the top pop-up before it opens the pause menu.
- A question about something that cannot be undone names the cost in its body ("It counts as a loss.").

## 9. Motion

- Short: 0.06 to 0.12 s for a press, 0.12 to 0.25 s for a hover or a pop, 0.3 to 0.4 s for a screen or a pop-up arriving.
  Nothing blocks input for longer than 0.4 s except a reward ceremony the player can skip.
- Ease out with a small overshoot (`TRANS_BACK`) for things arriving; linear fades for things leaving.
- **Settings, "Reduce motion and screen shake"** (`Settings.reduce_motion`): no screen shake, no hit-stop, no parallax or
  drifting backdrops, tweens cut to fades. Every new effect checks it.
- Low-end mode (`Settings.low_end`) drops particles and blurred backdrops; the screen must still read without them.

## 10. Sound

- Every button: `ui_hover` (quiet, -8 dB) and `ui_click`. A refused action: `ui_error`. A screen opening: `ui_open`.
- A purchase: `STG-PURCHASE`. A minigame's end: `STG-MINI-SUCCESS` / `STG-MINI-FAIL`. A level: `level_up`.
- No screen is silent when something is bought, won, lost or refused.

## 11. Controller and Steam Deck

- Every action on every screen is reachable without a mouse: D-pad or left stick moves the focus, A confirms, B goes back,
  the shoulder buttons change tabs, Start opens the pause menu.
- Button prompts in text come from `PromptText` and switch with the device in use (keyboard words, pad glyphs).
- At 1280x800 nothing is cut off and no text is under 18 design pixels (about 12 on the Deck's screen); see
  `docs/release/STEAM_DECK_CHECKLIST.md`.

## 12. Checklist for a new or changed screen

1. One family for the frame; pop-ups in glass.
2. One primary button; a red one only for a real cost.
3. No sentence in muted grey; nothing under 18.
4. Every reward with a picture.
5. No empty slab; rows line up.
6. Locked things say what, and when.
7. Works at 1280x720, 1280x800 and 1920x1080, at UI scale 1.5, with mouse and with a controller only.
8. Checks "Reduce motion and screen shake".
9. Makes a sound when something happens.
10. A test names the nodes a player needs (`find_child`) and a shot is in the night's folder.

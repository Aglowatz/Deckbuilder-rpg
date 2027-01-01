# Store and library graphics

Made by `python steam/tools/make_assets.py` from the approved key art in `G:\My Drive\Card Game Art\Approved_KeyArt` (TITLE-KEYART, LOAD-TOWN, STEAM-HERO-4K, LOGO-WORDMARK, APP-ICON) and one battle frame. Nothing new was painted and no AI art was made in this run. **Dec 27:** every file was made again from the Batch 25 title picture (the Verdant Dump corner without cars, the Wanderer in his teal cloak) and the native library hero. The script checks every file's size as it saves it; `steam/preview/checks.md` repeats the check.

`thumbnail_check.jpg` shows each capsule at the sizes Steam shows it (made by `python steam/tools/make_thumbnail_sheet.py`).

## Which variant to use (Dec 31: capsules that show a card game)

An outside review said the capsule did not show that this is a card game. The new capsules lay a fan of the game's own cards over the title art: Yeet, Toro Toro, The Big Unit, Mass Layoffs and Landfill Leviathan (one or two per Path, The Big Unit in the middle). The card faces are drawn by the game itself (`bash tools/run_dec31_card_faces.sh`, which saves what `CardView` shows) and laid out by `python steam/tools/make_capsules_dec31.py`. Nothing was painted or generated.

| Slot | Recommended | Why | The other |
|---|---|---|---|
| Small capsule 462x174 | `small_capsule_E_one_card.png` | At 120x45 the name is still readable and one upright card says "card game". | `small_capsule_D_cards.png`: three cards, but the name is smaller and the cards blur together at 120x45. |
| Header capsule 920x430 | `header_capsule_D_cards_right.png` | Reads best of all at 460x215 and 292x136: the logo on the left over the Wanderer's road, the whole Big Unit card on the right. | `header_capsule_E_cards_below.png`: the logo is larger, but the cards are cut at the bottom and become a strip at 292x136. |
| Main capsule 1232x706 | `main_capsule_D_cards.png` | The largest slot: room for the logo on top and all five cards below. | `main_capsule_E_cards_right.png`: the same layout as the header, if you want the two to match. |
| Vertical capsule 748x896 | `vertical_capsule_D_cards.png` | The logo on top, the fan below. | the Dec 23 one |

`thumbnail_check.jpg` shows all of them at Steam's sizes.

**The risk:** Steam's capsule rule is the logo and artwork and no other writing. A card has a name and rules text on it. Other card games do show cards on capsules, but if the review objects, the Dec 23 set without cards is in `_dec23/` (variant A was the recommended one; `python steam/tools/make_assets.py` makes them again into that folder). A painting made for the capsule (cards with art only, held in a hand) is asked for in `docs/art_requests/batch27.csv`.

## What is weaker than it should be

- **`library_hero.png` (3840x1240)** is the native painting STEAM-HERO-4K since Dec 27 (Batch 25), used pixel for pixel: no crop, no enlargement, no sharpening. The Wanderer stands inside the 860x380 centre that Steam always shows, and the lower middle is calm for the logo. It is not in git (5 MB+); run the script to make it.
- **The vertical and library capsules** are crops of the wide title art with the logo on top. They pass, but a portrait painting made for that shape would look better. Not requested yet: say so if you want a row for it.
- Steam's rules for capsules: the game's logo must be on them and readable; no review scores, award names, discount text or other writing. All recommended files follow that.

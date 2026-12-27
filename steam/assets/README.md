# Store and library graphics

Made by `python steam/tools/make_assets.py` from the approved key art in `G:\My Drive\Card Game Art\Approved_KeyArt` (TITLE-KEYART, LOAD-TOWN, STEAM-HERO-4K, LOGO-WORDMARK, APP-ICON) and one battle frame. Nothing new was painted and no AI art was made in this run. **Dec 27:** every file was made again from the Batch 25 title picture (the Verdant Dump corner without cars, the Wanderer in his teal cloak) and the native library hero. The script checks every file's size as it saves it; `steam/preview/checks.md` repeats the check.

`thumbnail_check.jpg` shows each capsule at the sizes Steam shows it (made by `python steam/tools/make_thumbnail_sheet.py`).

## Which variant to use

| Slot | Recommended | Why | The others |
|---|---|---|---|
| Small capsule 462x174 | `small_capsule_A_words.png` | It is the only one whose name is still readable at 120x45, the smallest size Steam uses (search lists, wishlist rows). The name fills the capsule; the emblem row is left off. | `B_full_logo`: the whole logo, the name is about a third smaller. `C_wanderer`: prettier, name smallest. |
| Header capsule 920x430 | `header_capsule_A_wanderer.png` | The Wanderer on the road and the logo: one clear subject, reads at 292x136. | `B_battle`: shows the game best, but the cards in it carry their own names, and Steam's rule is that a capsule holds the logo and art and no other text. `C_town`: the logo covers the vendor. |
| Main capsule 1232x706 | `main_capsule_A_wanderer.png` | Same picture as the header, so the page looks like one game. | `B_battle`, `C_town` as above. |

Use the same letter for header and main capsule.

## What is weaker than it should be

- **`library_hero.png` (3840x1240)** is the native painting STEAM-HERO-4K since Dec 27 (Batch 25), used pixel for pixel: no crop, no enlargement, no sharpening. The Wanderer stands inside the 860x380 centre that Steam always shows, and the lower middle is calm for the logo. It is not in git (5 MB+); run the script to make it.
- **The vertical and library capsules** are crops of the wide title art with the logo on top. They pass, but a portrait painting made for that shape would look better. Not requested yet: say so if you want a row for it.
- Steam's rules for capsules: the game's logo must be on them and readable; no review scores, award names, discount text or other writing. All recommended files follow that.

# Story art review (Dec 26)

Every story picture in the game was looked at one by one at about 1100 px wide, with close crops of hands, faces, lettering and the
Verdant Dump corners, and compared with the approved portraits in `assets/art/portraits/` and the text of the scene it is shown with.

- Contact sheet of everything, in story order: `story_art_sheet.jpg`. One sheet per chapter: `story_art_ch1_title_opening.jpg` to
  `story_art_ch9_epilogue_other.jpg`.
- Rows for the art batch: `batch25_story_rows.csv` (23 rows, most important first). They are in `docs/art_requests/batch25.csv` now as Orders 3 and 5 to 26 (LOAD-DUMP is Order 3; Order 4 is the D.N.A. map).
- Reference crops for three rows: `docs/art_requests/refs/batch25_*.jpg`.

## Update, Dec 27: Batch 25 is in the game

All 18 pictures asked for in this review came back, were approved and are in the game (`docs/art_requests/batch25.csv`, rows marked imported).
Each was looked at again at full size and in the game (`docs/overnight_shots/dec27/`), and its row in the tables below is re-scored. The contact
sheets and the thumbnails were made again. The text under "Summary" and "Top 10 to fix" is the review as it stood on Dec 26.

| | Dec 26 | Dec 27 |
|---|---|---|
| Keep | 33 | 51 |
| Repaint | 16 | 0 |
| Recreate | 2 | 0 |
| Not shown any more | 3 | 3 |
| Average score of the 54 scored pictures | about 8 | 8.5 |

What the four repeated problems look like now:

1. **Modern junk in the Verdant Dump:** gone from all five pictures (LOAD-DUMP, both title pictures, the credits panorama, the Dump banner).
2. **The cloak:** teal in every story picture now, and on TITLE-KEYART and LOAD-GAINLANDS. Brown is left on TITLE-KEYART-NIGHT and in the portrait NPC-PLAYER. One owner decision is still open: repaint the night title to teal, or leave it.
3. **Agnes:** the pale blue ghost in STORY-VACANCY and STORY-EPI-FILE-COMPLETE.
4. **Two rendering styles:** unchanged (the landscapes are still lineless); not worth new pictures.

Two things seen in the game, neither in the art: the narration box covered the hands and the seed of STORY-SEVER (fixed in code: that picture is
drawn 16 % higher), and the ending's text box covers the paper of STORY-EPI-FILE-COMPLETE (not changed; a decision in the Dec 27 report).

## Summary

57 files in `assets/art/keyart/`. 54 are story pictures and were scored; the logo, the emblem and the app icon are listed but not scored.

| Recommendation | Count | Which |
|---|---|---|
| Keep | 33 | see the table |
| Repaint (same picture, named changes only) | 16 | LOAD-DUMP, ZONE-TITLE-DUMP, TITLE-KEYART, TITLE-KEYART-NIGHT, STORY-PRIMM-FALL, LOAD-GAINLANDS, STORY-WONDER, STORY-EPI-FILE-COMPLETE, STORY-VACANCY, STORY-EPI-DECREE, STORY-WAKE-NIGHT, STORY-CREDITS-PANORAMA, STORY-RESCUE, STORY-MEMORY-4, STORY-MEMORY-2, STORY-SEVER |
| Recreate | 2 | STORY-CLENCH-THRONE, STORY-EPI-TOGETHER |
| No action, not shown any more | 3 | STORY-FUNERAL (replaced by STORY-GRAVESIDE), STORY-REUNION (its beat was removed on Dec 16), STORY-WAKE (day version, only a fallback) |

Average score of the 54: about 8. Nothing is broken at the level of extra fingers or melted faces; the problems are consistency and story
match. Four things come up again and again:

1. **Modern junk in the Verdant Dump.** LOAD-DUMP is full of rusted cars. The same junk-farm (pick-up trucks, a steel crane, a steel wind-pump)
   sits in the right corner of TITLE-KEYART, TITLE-KEYART-NIGHT and STORY-CREDITS-PANORAMA, so the first and the last picture of the game both show it.
2. **The Wanderer's cloak has three colours.** Dark teal with a gold geometric border in 12 story pictures (WAKE, WAKE-NIGHT, REVEAL-KITCHEN, DOPPEL,
   SEVER, PRIMM-P1, PRIMM-P2, THRONE, CELL-4, GRAVESIDE and others); plain green in 3 (CLENCH-THRONE, RESCUE, PRIMM-FALL); grey-brown in his portrait
   NPC-PLAYER, on the title picture, the credits and LOAD-GAINLANDS. The rows fix the three green ones to teal, because teal is what the story
   pictures already agree on. **Owner decision:** teal or brown as the one true cloak. If brown, the rows for CLENCH-THRONE, RESCUE and PRIMM-FALL
   should say brown, and the 12 teal pictures become the odd ones.
3. **Agnes is painted the old way.** Her approved look is now the pale blue see-through ghost (NPC-AGNES-GHOST, used in STORY-GRAVESIDE). She is
   still a solid green lady in STORY-VACANCY and STORY-EPI-FILE-COMPLETE (and her hand is green in STORY-EPI-TOGETHER).
4. **Two rendering styles.** The character pictures are inked (dark outlines, cel shading). The big landscapes (TITLE-KEYART, the credits, LOAD-BUFFET,
   LOAD-DUMP, STORY-EPI-RIFTS-CLOSE, STORY-ROTHEART) are soft and lineless, like a 3D animated film. LOAD-DNA and STORY-APPROVAL are a third,
   flatter cartoon look. This is not bad enough to redo pictures for, but new pictures should follow the style bible at the end of this file.

### Top 10 to fix

1. **LOAD-DUMP** (5/10): six rusted car bodies, car wheels, steel derricks and a railway bridge. Repaint with fairy-tale junk and critters (owner's request).
2. **TITLE-KEYART** and **TITLE-KEYART-NIGHT** (7/10): the Dump corner shows trucks, cars, a steel crane and a wind-pump. Most-seen picture in the game.
3. **STORY-CLENCH-THRONE** (6.5/10): a different room and different guards from STORY-FLEX, which follows it one click later; seven guards in one pose; green cloak. Recreate.
4. **STORY-PRIMM-FALL** (6.5/10): the Wanderer is a different person (green cloak, leather armour, dagger, older face) from the two pictures just before it.
5. **STORY-WONDER** (6.5/10): the unmasked impostor is black smoke here but white porcelain in STORY-DOPPEL; the "plain golden dish" is a jewelled feast.
6. **LOAD-GAINLANDS** (7/10): the thrower is a human, in the game it is Big Hurl the stone troll; the Wanderer's eyes are cut off by the top edge.
7. **STORY-EPI-TOGETHER** (7/10): a fine picture of the wrong moment (the leaders' hands), under words about a ladder, a hammer and a crooked sign. Recreate.
8. **STORY-EPI-FILE-COMPLETE** and **STORY-VACANCY** (7.5/10): Agnes solid green, not her approved blue ghost look.
9. **STORY-EPI-DECREE** (8/10): the word WILL is crossed out on the paper; the story says only MAY and SHOULD are.
10. **STORY-WAKE-NIGHT** (8/10): the first story picture; its third caption describes a hooded figure kneeling beside the Wanderer, and nobody is there.

Also in the list, lower down: STORY-CREDITS-PANORAMA (same Dump corner), STORY-RESCUE (green cloak with Flex's sun on it), STORY-MEMORY-4 (modern
gym dumbbell, boy too old), STORY-MEMORY-2 (modern lab fittings), STORY-SEVER (tangled fingers), ZONE-TITLE-DUMP (two bottle caps, optional).

## The pictures, in story order

Sizes are the files in the game. Everything is 16:9 except the zone title banners (3:1, transparent) and the credits panorama (3:1). No 16:9
picture is a full 1920 wide, so all are enlarged a little on a 1920x1080 screen. The six at 1536x864 (LOAD-BUFFET, LOAD-DUMP, LOAD-GAINLANDS,
STORY-PRIMM, STORY-ROTHEART, STORY-WAKE) are enlarged 1.25 times and look slightly soft; the 1659 to 1792 wide ones are fine. All read clearly
at 1280x720.

### 1. Title and opening

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/TITLE-KEYART.jpg) | TITLE-KEYART 1920x1080 | Title screen until the story is finished | 8.5 | **Replaced Dec 27 (Batch 25).** The Verdant Dump corner is now a mossy heap of carts, cart wheels, barrels and a round shield under a patched cloth-sail windmill, with two goats and a raccoon; no trucks, crane or wind-pump. The Wanderer now wears the teal cloak with the gold border. Still the lineless film look. A full 1920 wide. | Keep | done |
| ![](thumbs/TITLE-KEYART-NIGHT.jpg) | TITLE-KEYART-NIGHT 1920x1080 | Title screen after the story is finished (despite its name it is a sunrise, with four banners on the castle) | 8 | **Replaced Dec 27 (Batch 25).** The same repainted Dump corner. The Wanderer still wears the brown cloak here, while TITLE-KEYART now shows teal: the two title pictures disagree (see the decisions of Dec 27). | Keep (cloak colour: owner decision) | done |
| ![](thumbs/STORY-WAKE-NIGHT.jpg) | STORY-WAKE-NIGHT 1792x1008 | First story picture, three captions | 9 | **Replaced Dec 27 (Batch 25).** A hooded, masked figure now kneels beside the Wanderer with a hand on his shoulder, face in shadow, so the third caption is true. The bluebird is still there. | Keep | done |
| ![](thumbs/STORY-WAKE.jpg) | STORY-WAKE 1536x864 | Only if the night picture is missing | 8 | Same as the night one in daylight. Right hand on the grass: probably five fingers, not sure about a sixth nub at the far right. Not shown in normal play. | Keep (no action) | - |
| ![](thumbs/ZONE-TITLE-START.jpg) | ZONE-TITLE-START 1920x640 | Banner on entering the Forest Clearing | 8 | None. | Keep | - |
| ![](thumbs/LOAD-DUNGEON.jpg) | LOAD-DUNGEON 1672x941 | Loading screen of every dungeon, starting with the Forgotten Cave | 9 | None. | Keep | - |

### 2. Crosspath and the four memories

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/LOAD-TOWN.jpg) | LOAD-TOWN 1672x941 | Loading screen of Crosspath and the forest | 9 | None. The town looks more southern than the half-timbered town on the title picture (small). | Keep | - |
| ![](thumbs/ZONE-TITLE-TOWN.jpg) | ZONE-TITLE-TOWN 1920x640 | Banner on entering Crosspath | 8.5 | None. | Keep | - |
| ![](thumbs/STORY-MEMORY-1.jpg) | STORY-MEMORY-1 1792x1008 | Memory 1, Warmth | 9 | None. Matches the text (four-colour light, the Queen's hand on his head, lavender). | Keep | - |
| ![](thumbs/STORY-MEMORY-2.jpg) | STORY-MEMORY-2 1792x1008 | Memory 2, The Cells | 8 | **Replaced Dec 27 (Batch 25).** White marble room in white light, iron lanterns, a wooden trolley and cupboard, a pewter tankard: nothing modern left. The scratched tally mark and the four coloured tanks are kept. | Keep | done |
| ![](thumbs/STORY-MEMORY-3.jpg) | STORY-MEMORY-3 1792x1008 | Memory 3, The Coup | 9 | None. Primm, the King, the Queen, the boy and Siphon all match their portraits. | Keep | - |
| ![](thumbs/STORY-MEMORY-4.jpg) | STORY-MEMORY-4 1792x1008 | Memory 4, A Name | 8.5 | **Replaced Dec 27 (Batch 25).** The dumbbell is a small round wooden shield; the boy looks about eleven; his cloak is thin, grey and frayed, and there is frost on the paving. | Keep | done |

### 3. The Gainlands

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/LOAD-GAINLANDS.jpg) | LOAD-GAINLANDS 1920x1080 | Loading screen of the Gainlands | 8.5 | **Replaced Dec 27 (Batch 25).** The thrower is Big Hurl, the mossy stone troll; the Wanderer is whole inside the picture, in the teal cloak. A full 1920 wide. The loading tip stays readable over the grass. | Keep | done |
| ![](thumbs/ZONE-TITLE-GAINLANDS.jpg) | ZONE-TITLE-GAINLANDS 1920x640 | Banner on entering the Gainlands | 8 | Glossier, more 3D than the other banners (small). | Keep | - |
| ![](thumbs/STORY-RESCUE.jpg) | STORY-RESCUE 1792x1008 | Behind the scene where Flex is found in his cell | 8.5 | **Replaced Dec 27 (Batch 25).** The Wanderer in the doorway wears the teal cloak with the gold border and no sun on it. Flex unchanged. | Keep | done |
| ![](thumbs/STORY-CLENCH-THRONE.jpg) | STORY-CLENCH-THRONE 1792x1008 | Behind beats 1 and 2 of the Flex scene | 8.5 | **Recreated Dec 27 (Batch 25).** Now the same open golden hall as STORY-FLEX: lion banners, arches to the sky, dark-armoured guards with red plumes (two, in different poses), weights on racks. Flex with his hands together; the Wanderer in teal, seen from behind. | Keep | done |
| ![](thumbs/STORY-FLEX.jpg) | STORY-FLEX 1792x1008 | Full screen at the reveal, then behind beats 3 to 5 | 8.5 | Good. Flex and Clench match their portraits; Clench's hand has five fingers. Only problem is the mismatch with the picture before it (fixed there). | Keep | - |

### 4. The Endless Buffet

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/LOAD-BUFFET.jpg) | LOAD-BUFFET 1536x864 | Loading screen of the Buffet | 8 | Lineless 3D-film look. No other problem. | Keep | - |
| ![](thumbs/ZONE-TITLE-BUFFET.jpg) | ZONE-TITLE-BUFFET 1920x640 | Banner on entering the Buffet | 9 | None. | Keep | - |
| ![](thumbs/STORY-REVEAL-KITCHEN.jpg) | STORY-REVEAL-KITCHEN 1672x941 | Behind beats 1 to 4 of the Test Kitchen reveal | 9 | None. | Keep | - |
| ![](thumbs/STORY-DOPPEL.jpg) | STORY-DOPPEL 1672x941 | Full screen at the reveal, then behind beat 5 | 8.5 | Her hat and hair are a little different from the picture before (small). Matches the caption (porcelain blank face, smile in her hand, green vat). | Keep | - |
| ![](thumbs/STORY-WONDER.jpg) | STORY-WONDER 1792x1008 | Behind the scene after the boss | 8.5 | **Replaced Dec 27 (Batch 25).** The former impostor has the blank white porcelain face of STORY-DOPPEL with a violet glow at the seam; the dish is one plain copper pan with a golden pie. In the game the lower half of the pie is under the narration box; the top and the steam show. | Keep | done |

### 5. The D.N.A.

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/LOAD-DNA.jpg) | LOAD-DNA 1672x941 | Loading screen of the D.N.A. (and the Lab) | 7.5 | Flatter, simpler cartoon look than the rest. No errors seen. | Keep | - |
| ![](thumbs/ZONE-TITLE-DNA.jpg) | ZONE-TITLE-DNA 1920x640 | Banner on entering the D.N.A. | 8 | None. | Keep | - |
| ![](thumbs/STORY-APPROVAL.jpg) | STORY-APPROVAL 1672x941 | Full screen after the boss | 8 | The ghost clerks all share one wide-eyed face (reads as clones, small). Same flatter look as LOAD-DNA. The stamp face is blank, which is right for the no-text rule. | Keep | - |
| ![](thumbs/STORY-VACANCY.jpg) | STORY-VACANCY 1792x1008 | Behind the scene where Agnes takes the office | 8.5 | **Replaced Dec 27 (Batch 25).** Agnes is the pale blue see-through ghost of her approved portrait. Mortimer and the clerk in the doorway unchanged. | Keep | done |

### 6. The Verdant Dump

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/LOAD-DUMP.jpg) | LOAD-DUMP 1920x1080 | Loading screen of the Verdant Dump | 9 | **Replaced Dec 27 (Batch 25).** No cars, towers or railway bridge. A broken cart with goats, raccoons carrying a barrel, rats in acorn caps with a wheelbarrow, a possum on a pole, a mole with a sprout, crows on a lantern post, a stone bridge and a far castle. Compostella as in her portrait. A full 1920 wide; the tip sits on the dark lower fifth. | Keep | done |
| ![](thumbs/ZONE-TITLE-DUMP.jpg) | ZONE-TITLE-DUMP 1920x640 | Banner on entering the Verdant Dump | 8.5 | **Replaced Dec 27 (Batch 25).** The two bottle caps are gone; the rope ends are plain knots with leaves. Clear background, the ribbon free for the zone name. | Keep | done |
| ![](thumbs/STORY-ROTHEART.jpg) | STORY-ROTHEART 1536x864 | Full screen after the boss | 8.5 | The top of her staff is a rusty bent pipe with cog wheels (the same as her portrait). Background ruins are stone: fine. Lineless look. | Keep | - |
| ![](thumbs/STORY-SEVER.jpg) | STORY-SEVER 1792x1008 | Behind the scene where the seed is let die | 8.5 | **Replaced Dec 27 (Batch 25).** The four hands are separate and every finger can be counted. The Wanderer's sleeves are still more yellow than cream (small). In the game the hands and the seed were under the narration box, so this one picture is drawn 16 % higher with a soft fade below it (`StoryStills.LIFT`). | Keep | done |

### 7. The Capital and Primm

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/LOAD-CAPITAL.jpg) | LOAD-CAPITAL 1672x941 | Loading screen of the Capital | 9 | None. | Keep | - |
| ![](thumbs/ZONE-TITLE-CAPITAL.jpg) | ZONE-TITLE-CAPITAL 1920x640 | Banner on entering the Capital | 8.5 | None. | Keep | - |
| ![](thumbs/STORY-CAPTURE.jpg) | STORY-CAPTURE 1792x1008 | Behind the scene where Elowen is seized at the gate | 9 | None. Elowen, the guards and Plume match their portraits; the dark shape in front is the Wanderer hiding. | Keep | - |
| ![](thumbs/STORY-MODEL-ROOM.jpg) | STORY-MODEL-ROOM 1792x1008 | Behind Primm's first scene | 8.5 | The "reflections" in the mirrors show Primm in several different poses, so they read as copies of him and not as mirror images. Probably meant. | Keep | - |
| ![](thumbs/STORY-KEPT-FACE.jpg) | STORY-KEPT-FACE 1792x1008 | Behind "I kept your face" | 8 | A second, older face (the adult Wanderer) floats above the boy inside the frame. Not sure if it is meant as his reflection in the glass; it can read as a two-headed portrait. | Keep | - |
| ![](thumbs/STORY-PRIMM-P1.jpg) | STORY-PRIMM-P1 1659x933 | Behind the scene after phase 1 | 8 | Primm smiles calmly while his lines are rattled (small). | Keep | - |
| ![](thumbs/STORY-PRIMM-P2.jpg) | STORY-PRIMM-P2 1659x933 | Behind the scene after phase 2 | 8.5 | None. | Keep | - |
| ![](thumbs/STORY-PRIMM-FALL.jpg) | STORY-PRIMM-FALL 1792x1008 | Behind the last scene with Primm | 8.5 | **Replaced Dec 27 (Batch 25).** The Wanderer is the one from P1 and P2: teal cloak with the gold border, cream shirt, satchel, young face; no armour or dagger. | Keep | done |
| ![](thumbs/STORY-PRIMM.jpg) | STORY-PRIMM 1536x864 | Full screen after the final boss | 8.5 | The caption says "no crown"; he still wears his gold laurel (small). Slightly soft at 1920 wide. | Keep | - |

### 8. The ending

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/STORY-EPI-MODEL-FALLS.jpg) | STORY-EPI-MODEL-FALLS 1792x1008 | Ending beat 1, The Model Falls | 9 | None. | Keep | - |
| ![](thumbs/STORY-THRONE.jpg) | STORY-THRONE 1792x1008 | Ending beat, The Pathwork Throne | 9 | None. | Keep | - |
| ![](thumbs/STORY-FACADE-FALLS.jpg) | STORY-FACADE-FALLS 1792x1008 | Ending beat, The Facade Falls | 8.5 | None. The sign shows four colour blobs in place of the words, which suits the no-text rule. | Keep | - |
| ![](thumbs/STORY-EPI-RIFTS-CLOSE.jpg) | STORY-EPI-RIFTS-CLOSE 1792x1008 | Ending beat, The Rifts Close | 8.5 | Lineless look. Shows everything the text names (the family at the grave, the crews in the sun, the stove). | Keep | - |
| ![](thumbs/STORY-EPI-PRIMM-SEES.jpg) | STORY-EPI-PRIMM-SEES 1792x1008 | Ending beat, Primm Sees | 8.5 | None. | Keep | - |
| ![](thumbs/STORY-EPI-WRINKLES.jpg) | STORY-EPI-WRINKLES 1792x1008 | Ending beat, The Wrinkles | 8.5 | None. Wren, Hesper and Fig Sly match their portraits. | Keep | - |
| ![](thumbs/STORY-EPI-FILE-COMPLETE.jpg) | STORY-EPI-FILE-COMPLETE 1792x1008 | Ending beat, File Complete | 8.5 | **Replaced Dec 27 (Batch 25).** Agnes is the pale blue ghost. HEIR: ALIVE and FILE COMPLETE are spelled right. In the game the ending's text box covers the paper and half the stamp (it did before too; see the decisions of Dec 27). | Keep | done |
| ![](thumbs/STORY-EPI-TOGETHER.jpg) | STORY-EPI-TOGETHER 1792x1008 | Ending beat, Together | 9 | **Recreated Dec 27 (Batch 25).** Now the moment the words describe: a Beefcake holds the ladder, a Necrocrat on it checks a form, a Gourmand reaches up with a hammer, a Refusemancer catches a nail, and the blank wooden sign hangs crooked. | Keep | done |
| ![](thumbs/STORY-EPI-DECREE.jpg) | STORY-EPI-DECREE 1792x1008 | Ending beat, The New Decree | 8.5 | **Replaced Dec 27 (Batch 25).** MAY and SHOULD are crossed out and WILL stands, as the story says; the pigeon sits by the full stop. Spelling checked letter by letter: DIFFERENT PATHS MAY / SHOULD / WILL, MIX AGAIN IF THEY FEEL LIKE IT. Right. | Keep | done |
| ![](thumbs/STORY-CREDITS-PANORAMA.jpg) | STORY-CREDITS-PANORAMA 3072x1024 | Pans behind the credits | 8.5 | **Replaced Dec 27 (Batch 25).** The Dump corner at the right end is the same fairy-tale heap as on the title picture (windmill, carts, goats). Same size as before, so the credits pan runs at the same speed (39.7 px a second for 33 s) and ends on that corner. | Keep | done |

### 9. Epilogue, and files not shown

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/STORY-GRAVESIDE.jpg) | STORY-GRAVESIDE 1792x1008 | Behind the royal funeral on Grave Row | 8.5 | Small story misses: Agnes stamps a form where her line says she tears one up; Maren has no pie; Wren is not there. Everyone matches their portrait, and Agnes is the right blue ghost. | Keep | - |
| ![](thumbs/STORY-FUNERAL.jpg) | STORY-FUNERAL 1792x1008 | Nowhere while STORY-GRAVESIDE is in the game | 7.5 | Older version: green Agnes, plain headstones. | No action (can be deleted; already an open decision) | - |
| ![](thumbs/STORY-HOME.jpg) | STORY-HOME 1792x1008 | Behind Isla's homecoming at the Crosspath gate | 9 | None. | Keep | - |
| ![](thumbs/STORY-CELL-4.jpg) | STORY-CELL-4 1792x1008 | Behind the scene in the Prince's old cell (the Lab, after the ending) | 8.5 | Tree roots growing through a white-tiled lab cell are odd. The text says her hands are bound; she has cloth wraps on her wrists, not sure it reads as bound. | Keep | - |
| ![](thumbs/STORY-REUNION.jpg) | STORY-REUNION 1792x1008 | Nowhere (its ending beat was removed on Dec 16; still listed in `StoryStills.IDS`) | 7.5 | Green Agnes; a lizard creature at the right edge. The Wanderer here is the closest match to his portrait in the whole set. | No action | - |
| ![](thumbs/LOGO-WORDMARK.jpg) | LOGO-WORDMARK 1280x640 | Title screen | not scored | - | - | - |
| ![](thumbs/LOGO-EMBLEM.jpg) | LOGO-EMBLEM 1254x1254 | Pause menu | not scored | - | - | - |
| ![](thumbs/APP-ICON.jpg) | APP-ICON 1254x1254 | The game's icon | not scored | - | - | - |

### Other full-screen pictures (not story pictures, not scored)

- The 13 shop backgrounds in `assets/art/vendors/` (VS-*, ARENA-MENU-BG).
- The battleboards in `assets/art/battleboards/` (BB-*), shown blurred behind the result and rewards screens.
- Boss entrances use the cut-out portraits (`assets/art/portraits/CUT-*`), not a full picture.
- Memories, cut-scenes, the ending and the epilogue scenes use only the STORY-* pictures above.

## Verdant Dump: modern junk audit

Only a list, as asked. A row was written only where a piece plainly shows a car, tyres or a dumpster (marked "row").

**Story and key art**

| File | What is modern |
|---|---|
| `assets/art/keyart/LOAD-DUMP.webp` | Dec 26: rusted cars (six), car wheels, steel derricks, railway bridge, steel shovel. **Replaced Dec 27: nothing modern.** |
| `assets/art/keyart/ZONE-TITLE-DUMP.webp` | Dec 26: two metal bottle caps. **Replaced Dec 27: none.** |
| `assets/art/keyart/TITLE-KEYART.webp`, `TITLE-KEYART-NIGHT.webp` | Dec 26: Dump corner with pick-up trucks, cars, steel crane, steel wind-pump, tin-roofed barn. **Replaced Dec 27: nothing modern.** |
| `assets/art/keyart/STORY-CREDITS-PANORAMA.webp` | Dec 26: the same Dump corner. **Replaced Dec 27: nothing modern.** |
| `assets/art/keyart/STORY-ROTHEART.webp`, `portraits/NPC-COMPOSTELLA.webp`, `NPC-ROTHEART.webp` | Compostella's staff is a bent plumbing pipe with cog wheels; her crown has bottle caps. Listed only. |
| `assets/art/keyart/STORY-SEVER.webp` | Nothing modern. |

**Zone kit, `assets/art/zone_kits/heap/`**

| File | What is modern |
|---|---|
| `DUMP-HERO-JUNK-MOUNTAIN.webp` | Dec 26: a rusted car, rubber tyres, a white bathtub, a metal bed frame. **Replaced Dec 27:** a wagon, cart wheels, barrels and furniture, with a goat; nothing modern. |
| `DUMP-HERO-THRONE-DUMPSTER.webp` | Dec 26: a modern green steel dumpster, bottle-cap bunting, a car hub cap, tin cans. **Replaced Dec 27:** a big wooden chest behind the throne; nothing modern. |
| `DUMP-PROP-TYRE.webp` | Dec 26: stacked rubber car tyres as planters. **Replaced Dec 27:** half-barrels and baskets as planters. |
| `DUMP-TREE-BIRCH.webp` | Dec 26: the birch grows through a rubber tyre. **Replaced Dec 27:** it grows through a half-barrel. |
| `DUMP-PROP-SCRAPPILE.webp` | Dec 26: a rubber tyre, bent plumbing pipes, a tin bucket. **Replaced Dec 27:** cart wheels, a broken barrel, kettles and cogs. |
| `DUMP-SHEET-SIGNS-02.webp` | The sign is a rusty fuel can (jerrycan shape) with a bottle on it. Listed only. |
| `DUMP-DEC-OIL.webp` | A rainbow oil slick (motor oil). Listed only. |
| `DUMP-ROOF-TIN.webp`, `DUMP-WALL-SCRAP.webp` | Corrugated tin sheets. Listed only. |
| `DUMP-GROUND-GRAVEL.webp` | Bottle caps and glass chips. Listed only. |
| `DUMP-SHEET-DOORS-02.webp`, `DUMP-SHEET-DOORS-05.webp` | A wire screen door; a round steel hatch door with a hand wheel. Listed only, borderline. |
| `DUMP-ROOF-THATCH.webp`, `DUMP-PROP-BOTTLES.webp`, `DUMP-TREE-OAK.webp` | Glass bottles (old-world enough). Fine. |
| Everything else in the folder (cart with goat, windmill, stall, stable, compost, pig, waterwheel, doors 01/03/04/06, windows, signs 01/03/04/05/06, plants, trees, statues, skies, backdrops, thorn walls) | Fairy-tale already. `DUMP-PROP-CARGOAT`, `DUMP-PROP-WINDMILL` and `DUMP-PROP-STALL` are the best models for the new pictures. |

**Other Verdant Dump pictures**

| File | What is modern |
|---|---|
| `assets/art/battleboards/BB-DUMP.webp` | A rusted car or truck front at the top right, rubber tyres all round the edge. No row written (not a kit piece); it needs one if the owner wants the fight board fixed too. |
| `assets/art/battleboards/BB-S-REF.webp` | The board is the inside of a steel dumpster, with drink cans and pizza boxes. Listed only. |
| `assets/art/maps/MAP-S-REF.webp` | A dumpster lid, big steel culvert pipes, oil drums. Listed only. |
| `assets/art/maps/MAP-ROT.webp` | Small rusty vehicles or carts near the bottom left; not sure at this size. |
| `assets/art/vendors/VS-GRISTLE.webp` | A steel wind-pump in the distance, tin cans on the counter. Listed only, borderline. |
| `assets/art/bestiary/BST-BIN-RACCOON.webp`, `BST-HIS-MAJESTY-THE-RACCOON.webp`, `portraits/NPC-RACCOONKING.webp` | A bin-lid shield with bottle caps; a pizza-box robe and soup-can crown (these are the characters' jokes). Listed only. |
| Refusemancer cards `assets/art/cards/R-02` (Dumpster Diver), `R-15` (Turf War: dumpster), `R-19` (Alley Scrap: brick alley, bin bag, drink can, pizza slice), `R-27` (oil drums), `R-04` (a road sign) | The card set itself leans on modern rubbish. Listed only; the critters on these cards are still the right reference for the animals. |

**World props made in code (no picture file; not checked in the running game)**

`world/heap/heap_props.gd` builds `car_husk`, `fridge`, `tire_stack`, `wall_tires`, `appliance_ring`, `appliance_pile` and `landfill_gate`;
`world/heap/heap_layout.gd` (lines 1073 to 1078) places `car_husk` and `tire_stack`; `world/heap/heap_dressing.gd` places four `tyre_garden`
spots and the tyre wall. Some of these were already replaced by painted kit cards (`heap_builder.gd` lines 1095 to 1097). If the tyres and cars go
from the art, these need the same swap in code (carts, barrels, wheels).

## Style bible (paste into future art batches as the STYLE TARGET)

Taken from the pictures that work best and are seen most: STORY-WAKE-NIGHT, STORY-CAPTURE, STORY-REVEAL-KITCHEN, STORY-MEMORY-1 and -3,
STORY-HOME, STORY-EPI-MODEL-FALLS, LOAD-TOWN, LOAD-CAPITAL, and the zone title banners.

**STYLE TARGET.** A painted storybook illustration for a warm, funny fairy-tale card game.

- **Line.** Characters and foreground objects have clean, confident outlines in dark brown (never pure black), a little thicker on the outer
  shape and thinner inside. Far backgrounds have softer or no outlines, so the characters stand out. Never fully lineless on a character.
- **Rendering.** Cel shading with painted gradients on top: two or three clear tones per surface, soft blended edges inside the shapes, small
  crisp highlights on metal, hair and eyes. Hand-painted, not photographic and not 3D-rendered. Fabric shows stitching, patches and embroidery.
- **Brushwork.** Visible but tidy. Leaves, grass, stone and clouds are painted as clumps and shapes, not as noise. No smeared or muddy areas.
- **Light.** One warm key light, low and from one side (golden hour, a lamp, a window), with a cool blue or violet fill in the shadows and a thin
  warm rim light on the characters. Shafts of light and a little dust or fireflies are welcome. Night scenes are deep blue with warm points of
  light. Shadows fall in one direction and everything touches the ground.
- **Palette.** Saturated and warm: gold, honey and cream, deep teal and moss green, rust red, violet for magic and for Primm's corruption. Each
  zone keeps its colour grade: Gainlands red and gold sandstone; Buffet pastry pink, cream and copper; D.N.A. slate grey with ghost blue and
  poison green; Verdant Dump moss green, rust and gold; the Capital white and gold with violet cracks; the forest teal and moonlight.
- **Composition.** 16:9, one clear subject, read in one second at 1280x720. Low or eye-level camera, characters large (a face is never smaller
  than about a tenth of the picture's height when it matters to the scene). A calm, darker lower fifth on loading pictures (a tip is written
  there) and on story pictures (a caption box sits there). Nothing important in the outer 5 %; no head or hand cut by the edge.
- **Characters.** Always as in the approved portraits: same species, face, hair, build, clothes and colours.
  - The Wanderer (Prince Tessar): thin young man of 21, messy dark-brown hair, brown eyes, cream shirt, brown trousers and boots, brown satchel,
    leather wrist wraps, hooded cloak (dark teal with a gold geometric border and a round bronze star clasp in the story pictures; the owner to
    confirm teal or the portrait's brown). No armour, no weapon. A four-colour glow in one hand when magic matters.
  - Elowen: dark curly hair in a braid, moss-green hooded cloak, stained white coat, satchel with four coloured vials. Her face is hidden (hood
    and a wine-red scarf) before her name is known.
  - Maren: an old tortoise, red headscarf, round glasses, patchwork shawl with tassels, carved staff. Her sight is failing: she peers, she does
    not read fine print or spot things far away.
  - Flex: an old lion with a huge pale mane, eyes usually closed, torn red-and-cream robes with suns. Clench: square-jawed human bodybuilder,
    white uniform with red and gold, lion dumbbell. Hurl: mossy grey stone troll.
  - Primm: slender, long pale-gold hair, gold laurel, white and gold robes with feathered shoulders, white gloves, a hand mirror at his belt.
  - Agnes: a pale blue, see-through ghost fading to mist below the waist, grey curls, gold glasses on a chain, pearls, cardigan. Never solid
    green. The King and Queen as ghosts: pale, see-through, he in blue with a fur collar and short dark beard, she with a long braid wound with
    four colours.
  - Hob: thin old man, battered top hat, ragged brown coat, spade and lantern. Compostella: antler and flower crown, long white braids, moss
    and patchwork robes. The Grand Chef and the impostor: white and gold chef's coat, tall hat, grey curls; the impostor without her mask has a
    blank white porcelain face.
  - One character appears once per picture. Crowds are made of different people in different poses, never the same figure repeated.
  - Scale: people are people-sized next to each other (Flex and Clench are big, not giants; Primm is an ordinary man).
- **Hands and faces.** Five fingers on every human hand, hands separate and countable, both eyes matching and looking at the same thing.
- **Text.** No text, letters, numbers, logos or UI anywhere, unless the brief gives exact words to write; then spell them exactly and keep them
  large and hand-painted.
- **What never appears.** Anything modern: cars, trucks, tyres, engines, cranes, steel towers, road signs, plastic, drink cans, dumpsters,
  electric lights, screens, modern gym equipment, modern glasses frames or clothes. Junk is fairy-tale junk: broken carts and wagon wheels,
  barrels, crates, pots, kettles, buckets, broken furniture, old shields, helmets and lanterns. No guns. No blood or gore; the game is family
  friendly. No photo-real textures, no 3D-render gloss, no blurred or melted backgrounds, no floating objects, no buildings that could not stand.

## What could not be verified

- The pictures were checked as files, not in the running game (Godot was not started), so how each one is cropped on screen (`KeyArt` crops
  loading pictures at 75 % and story pictures at 35 % from the top when the shape differs) was not seen. All but the banners and the panorama
  are already 16:9, so no crop should happen.
- Which of the code-built Dump props (car husks, fridge, tyre stacks) are still visible in the current build.
- Whether the Wanderer's true cloak is teal or brown: no written rule was found; the portrait is brown, most story pictures are teal. A newer
  NPC-PLAYER on Drive is noted as "not imported" in earlier notes and was not seen.
- STORY-WAKE (day): a possible sixth finger on the hand on the grass could not be settled from the crop. STORY-KEPT-FACE: whether the second
  face in the frame is meant. MAP-ROT: whether the small rusty shapes are carts or vehicles.
- The exact moment STORY-KEPT-FACE and the Rotheart pair (STORY-ROTHEART, STORY-SEVER) play in their dungeons was placed from the text, not from a playthrough.

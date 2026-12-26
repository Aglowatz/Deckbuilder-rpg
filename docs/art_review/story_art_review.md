# Story art review (Dec 26)

Every story picture in the game was looked at one by one at about 1100 px wide, with close crops of hands, faces, lettering and the
Verdant Dump corners, and compared with the approved portraits in `assets/art/portraits/` and the text of the scene it is shown with.

- Contact sheet of everything, in story order: `story_art_sheet.jpg`. One sheet per chapter: `story_art_ch1_title_opening.jpg` to
  `story_art_ch9_epilogue_other.jpg`.
- Rows for the art batch: `batch25_story_rows.csv` (23 rows, most important first). They are in `docs/art_requests/batch25.csv` now as Orders 3 and 5 to 26 (LOAD-DUMP is Order 3; Order 4 is the D.N.A. map).
- Reference crops for three rows: `docs/art_requests/refs/batch25_*.jpg`.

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
| ![](thumbs/TITLE-KEYART.jpg) | TITLE-KEYART 1672x941 | Title screen until the story is finished | 7 | Right edge, upper third: the Verdant Dump is rusted pick-up trucks and cars, a steel lattice crane, a steel wind-pump, a tin-roofed red barn. Lineless 3D-film look, unlike the inked story pictures. The Wanderer's cloak is brown (matches his portrait, not the story pictures). The D.N.A. is a modern glass tower with a green light (matches the zone, so left alone). | Repaint (Dump corner only) | TITLE-KEYART |
| ![](thumbs/TITLE-KEYART-NIGHT.jpg) | TITLE-KEYART-NIGHT 1672x941 | Title screen after the story is finished (despite its name it is a sunrise, with four banners on the castle) | 7 | Same Dump corner as TITLE-KEYART. | Repaint (Dump corner only) | TITLE-KEYART-NIGHT |
| ![](thumbs/STORY-WAKE-NIGHT.jpg) | STORY-WAKE-NIGHT 1792x1008 | First story picture, three captions | 8 | Strong picture; this is the Wanderer every other picture should match. Story: caption 3 says someone in a hood is kneeling beside him shaking his shoulder; nobody is in the picture. Bluebirds awake at night (small). Hands checked: five fingers each. | Repaint (add the hooded figure) | STORY-WAKE-NIGHT |
| ![](thumbs/STORY-WAKE.jpg) | STORY-WAKE 1536x864 | Only if the night picture is missing | 8 | Same as the night one in daylight. Right hand on the grass: probably five fingers, not sure about a sixth nub at the far right. Not shown in normal play. | Keep (no action) | - |
| ![](thumbs/ZONE-TITLE-START.jpg) | ZONE-TITLE-START 1920x640 | Banner on entering the Forest Clearing | 8 | None. | Keep | - |
| ![](thumbs/LOAD-DUNGEON.jpg) | LOAD-DUNGEON 1672x941 | Loading screen of every dungeon, starting with the Forgotten Cave | 9 | None. | Keep | - |

### 2. Crosspath and the four memories

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/LOAD-TOWN.jpg) | LOAD-TOWN 1672x941 | Loading screen of Crosspath and the forest | 9 | None. The town looks more southern than the half-timbered town on the title picture (small). | Keep | - |
| ![](thumbs/ZONE-TITLE-TOWN.jpg) | ZONE-TITLE-TOWN 1920x640 | Banner on entering Crosspath | 8.5 | None. | Keep | - |
| ![](thumbs/STORY-MEMORY-1.jpg) | STORY-MEMORY-1 1792x1008 | Memory 1, Warmth | 9 | None. Matches the text (four-colour light, the Queen's hand on his head, lavender). | Keep | - |
| ![](thumbs/STORY-MEMORY-2.jpg) | STORY-MEMORY-2 1792x1008 | Memory 2, The Cells | 7 | Modern things: flat electric ceiling light panels, a steel trolley and cupboard, a plain modern mug. The text says white rooms and white light; the room is dark blue. | Repaint | STORY-MEMORY-2 |
| ![](thumbs/STORY-MEMORY-3.jpg) | STORY-MEMORY-3 1792x1008 | Memory 3, The Coup | 9 | None. Primm, the King, the Queen, the boy and Siphon all match their portraits. | Keep | - |
| ![](thumbs/STORY-MEMORY-4.jpg) | STORY-MEMORY-4 1792x1008 | Memory 4, A Name | 7.5 | A modern six-sided gym dumbbell on the ground, bottom centre. The boy "of eleven" looks fourteen or more. The text says a cloak too thin for the cold; the picture is a warm flowery day. | Repaint | STORY-MEMORY-4 |

### 3. The Gainlands

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/LOAD-GAINLANDS.jpg) | LOAD-GAINLANDS 1536x864 | Loading screen of the Gainlands | 7 | The thrower is a human strongman; in the game the thrower is Big Hurl, a mossy stone troll (NPC-HURL). The Wanderer at the top is cut off above the mouth by the picture's edge. Brown cloak. | Repaint | LOAD-GAINLANDS |
| ![](thumbs/ZONE-TITLE-GAINLANDS.jpg) | ZONE-TITLE-GAINLANDS 1920x640 | Banner on entering the Gainlands | 8 | Glossier, more 3D than the other banners (small). | Keep | - |
| ![](thumbs/STORY-RESCUE.jpg) | STORY-RESCUE 1792x1008 | Behind the scene where Flex is found in his cell | 8 | The small Wanderer in the doorway wears a green cloak with a gold sun on the back (Flex's sign). Flex matches his portrait. | Repaint (cloak only) | STORY-RESCUE |
| ![](thumbs/STORY-CLENCH-THRONE.jpg) | STORY-CLENCH-THRONE 1792x1008 | Behind beats 1 and 2 of the Flex scene | 6.5 | A closed marble hall with fist banners and white-and-red uniformed guards, while STORY-FLEX one click later is an open golden arena hall with lion banners and dark-armoured, red-plumed guards. Seven guards in the same stance; the two human guards at the far left and far right are the same figure twice. Clench is small and far away. The Wanderer's cloak is green. | Recreate (in the room of STORY-FLEX) | STORY-CLENCH-THRONE |
| ![](thumbs/STORY-FLEX.jpg) | STORY-FLEX 1792x1008 | Full screen at the reveal, then behind beats 3 to 5 | 8.5 | Good. Flex and Clench match their portraits; Clench's hand has five fingers. Only problem is the mismatch with the picture before it (fixed there). | Keep | - |

### 4. The Endless Buffet

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/LOAD-BUFFET.jpg) | LOAD-BUFFET 1536x864 | Loading screen of the Buffet | 8 | Lineless 3D-film look. No other problem. | Keep | - |
| ![](thumbs/ZONE-TITLE-BUFFET.jpg) | ZONE-TITLE-BUFFET 1920x640 | Banner on entering the Buffet | 9 | None. | Keep | - |
| ![](thumbs/STORY-REVEAL-KITCHEN.jpg) | STORY-REVEAL-KITCHEN 1672x941 | Behind beats 1 to 4 of the Test Kitchen reveal | 9 | None. | Keep | - |
| ![](thumbs/STORY-DOPPEL.jpg) | STORY-DOPPEL 1672x941 | Full screen at the reveal, then behind beat 5 | 8.5 | Her hat and hair are a little different from the picture before (small). Matches the caption (porcelain blank face, smile in her hand, green vat). | Keep | - |
| ![](thumbs/STORY-WONDER.jpg) | STORY-WONDER 1792x1008 | Behind the scene after the boss | 6.5 | Right: the former impostor has black-and-red smoke hair and black hands; STORY-DOPPEL showed white porcelain. Centre: the text says a plain golden dish smelling of butter and bread; the picture is a jewelled feast in an ornate gold pan. Left edge: half of a blue-skinned cook is cut off. | Repaint | STORY-WONDER |

### 5. The D.N.A.

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/LOAD-DNA.jpg) | LOAD-DNA 1672x941 | Loading screen of the D.N.A. (and the Lab) | 7.5 | Flatter, simpler cartoon look than the rest. No errors seen. | Keep | - |
| ![](thumbs/ZONE-TITLE-DNA.jpg) | ZONE-TITLE-DNA 1920x640 | Banner on entering the D.N.A. | 8 | None. | Keep | - |
| ![](thumbs/STORY-APPROVAL.jpg) | STORY-APPROVAL 1672x941 | Full screen after the boss | 8 | The ghost clerks all share one wide-eyed face (reads as clones, small). Same flatter look as LOAD-DNA. The stamp face is blank, which is right for the no-text rule. | Keep | - |
| ![](thumbs/STORY-VACANCY.jpg) | STORY-VACANCY 1792x1008 | Behind the scene where Agnes takes the office | 7.5 | Agnes is a solid green lady; her approved look is the pale blue see-through ghost (NPC-AGNES-GHOST). Otherwise very good. | Repaint (Agnes only) | STORY-VACANCY |

### 6. The Verdant Dump

| Picture | ID and size | Where it is shown | Score | Problems | Recommendation | Batch 25 ID |
|---|---|---|---|---|---|---|
| ![](thumbs/LOAD-DUMP.jpg) | LOAD-DUMP 1536x864 | Loading screen of the Verdant Dump | 5 | **This is the one with the cars.** Four rusted car bodies in the middle, two more at the right edge, car wheels in the flower bed, steel derricks and towers on every hill, a railway bridge over the river, a steel shovel. Compostella herself matches her portrait. | Repaint (large) | LOAD-DUMP |
| ![](thumbs/ZONE-TITLE-DUMP.jpg) | ZONE-TITLE-DUMP 1920x640 | Banner on entering the Verdant Dump | 8 | No cars. The only modern things are two metal bottle caps (red on the left, blue on the right) in the rope knots. Bottle caps are also in Compostella's approved crown, so this is the owner's call. | Repaint (optional, small) | ZONE-TITLE-DUMP |
| ![](thumbs/STORY-ROTHEART.jpg) | STORY-ROTHEART 1536x864 | Full screen after the boss | 8.5 | The top of her staff is a rusty bent pipe with cog wheels (the same as her portrait). Background ruins are stone: fine. Lineless look. | Keep | - |
| ![](thumbs/STORY-SEVER.jpg) | STORY-SEVER 1792x1008 | Behind the scene where the seed is let die | 7.5 | Centre: the four hands around the seed run into each other and the fingers cannot be counted. The Wanderer's shirt is mustard yellow here (cream in most pictures). | Repaint (hands only) | STORY-SEVER |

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
| ![](thumbs/STORY-PRIMM-FALL.jpg) | STORY-PRIMM-FALL 1792x1008 | Behind the last scene with Primm | 6.5 | Right: the Wanderer wears a green leaf-embroidered cloak, dark leather armour, fingerless gloves and a dagger, with an older, sharper face. In P1 and P2 just before, he is in the teal cloak, cream shirt and satchel. The room has a throne and red banners that the Model Room of P1 and P2 does not (small). Primm is right. | Repaint (the Wanderer only) | STORY-PRIMM-FALL |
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
| ![](thumbs/STORY-EPI-FILE-COMPLETE.jpg) | STORY-EPI-FILE-COMPLETE 1792x1008 | Ending beat, File Complete | 7.5 | Agnes is solid green, not her approved blue ghost look. The lettering (HEIR: ALIVE, FILE COMPLETE) is spelled right. | Repaint (Agnes only) | STORY-EPI-FILE-COMPLETE |
| ![](thumbs/STORY-EPI-TOGETHER.jpg) | STORY-EPI-TOGETHER 1792x1008 | Ending beat, Together | 7 | Well painted, hands correct. But it shows the four leaders' hands stacked, and the words on screen are about a Beefcake holding a ladder, a Necrocrat checking a form, a Gourmand passing a hammer and a Refusemancer catching a nail. The hands belonged to the reunion beat removed on Dec 16. The ghost hand is green. | Recreate (to match the words), or the owner keeps it as it is | STORY-EPI-TOGETHER |
| ![](thumbs/STORY-EPI-DECREE.jpg) | STORY-EPI-DECREE 1792x1008 | Ending beat, The New Decree | 8 | The word WILL is crossed out; the story says only MAY and SHOULD are crossed out. The pigeon sits on the wall, not on the full stop. Spelling is right. | Repaint (the paper only) | STORY-EPI-DECREE |
| ![](thumbs/STORY-CREDITS-PANORAMA.jpg) | STORY-CREDITS-PANORAMA 3072x1024 | Pans behind the credits | 7.5 | Right edge: the same Dump corner as the title picture (trucks, a steel crane, a wind-pump). Lineless look. | Repaint (Dump corner only) | STORY-CREDITS-PANORAMA |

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
| `assets/art/keyart/LOAD-DUMP.webp` | Rusted cars (six), car wheels, steel derricks, railway bridge, steel shovel. **Row 1.** |
| `assets/art/keyart/ZONE-TITLE-DUMP.webp` | Two metal bottle caps. No cars. **Row 2 (optional).** |
| `assets/art/keyart/TITLE-KEYART.webp`, `TITLE-KEYART-NIGHT.webp` | Dump corner: pick-up trucks, cars, steel crane, steel wind-pump, tin-roofed barn. **Rows.** |
| `assets/art/keyart/STORY-CREDITS-PANORAMA.webp` | The same Dump corner. **Row.** |
| `assets/art/keyart/STORY-ROTHEART.webp`, `portraits/NPC-COMPOSTELLA.webp`, `NPC-ROTHEART.webp` | Compostella's staff is a bent plumbing pipe with cog wheels; her crown has bottle caps. Listed only. |
| `assets/art/keyart/STORY-SEVER.webp` | Nothing modern. |

**Zone kit, `assets/art/zone_kits/heap/`**

| File | What is modern |
|---|---|
| `DUMP-HERO-JUNK-MOUNTAIN.webp` | A rusted car in the middle, rubber tyres, a white bathtub, a metal bed frame. **Row.** |
| `DUMP-HERO-THRONE-DUMPSTER.webp` | A modern green steel dumpster, bottle-cap bunting, a car hub cap, tin cans. **Row.** |
| `DUMP-PROP-TYRE.webp` | Stacked rubber car tyres as planters. **Row.** |
| `DUMP-TREE-BIRCH.webp` | The birch grows through a rubber tyre. **Row.** |
| `DUMP-PROP-SCRAPPILE.webp` | A rubber tyre, bent plumbing pipes, a tin bucket (also a kettle, crate and cogs, which are fine). **Row.** |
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

import csv

OUT = r"C:/Dev/Deckbuilder-rpg/docs/art_review/batch25_story_rows.csv"
HEAD = ["ID", "Asset", "Lock", "Image Description", "Size", "References", "In-Game Use", "Order", "Status"]

STYLE = ("Painted storybook style of the game: clean dark-brown outlines on the characters, soft cel shading with painted gradients, warm golden light, "
         "rich saturated colour. No text, no letters, no logos, no UI. Family friendly.")
FAIRY_JUNK = ("broken wooden carts and wagon wheels, old barrels, crates, clay pots, copper kettles, wooden buckets, broken chairs, tables and bed frames, "
              "old round shields, dented helmets and iron lanterns")
NO_MODERN = ("NO cars, car parts, car frames, tyres, engines, trucks, cranes, steel towers, pipes, oil drums, tin cans, dumpsters, road signs or anything "
             "made after the age of castles")
CRITTERS = ("the Refusemancer unit cards for the animals: R-01 Mulch Mole, R-04 Rubbish Goat, R-05 Kidding Around (goats), R-06 Curbside Rat, "
            "R-08 Possum Prowler, R-13 Reclaimed Land (raccoons), R-27 Raccoon, R-35 Sewer Choir (rats) (files assets/art/cards/R-01.webp and so on)")
WANDERER = ("The Wanderer as in STORY-WAKE-NIGHT and Approved_Characters/NPC-PLAYER: a thin young man of about 21, messy dark-brown hair, cream shirt, "
            "brown satchel on a strap, leather wrist wraps, and a dark teal hooded cloak with a gold geometric border and a round bronze star clasp")

rows = [
    # ---- Part E: the owner asked for these by name ----
    ["LOAD-DUMP", "Loading picture: The Verdant Dump",
     "Keep the zone's moss-green and gold colour grade and the golden-hour sunset. " + NO_MODERN + ". The bottom fifth stays calm and dark for the loading tip. "
     "Compostella's look must match her portrait. " + STYLE,
     "Repaint of the current picture, keeping its layout: Archdruid Compostella kneeling at the left, planting seedlings in a bed of dark compost in the "
     "foreground; flowers everywhere; a low sun over a river in the distance. CHANGE: every rusted car body in the picture (the four car wrecks in the "
     "middle, the two at the right edge, and the car wheels) becomes fairy-tale junk overgrown with moss, vines and flowers: " + FAIRY_JUNK + ", piled into "
     "soft green heaps. The rusty steel towers, derricks and the railway bridge in the background become mossy heaps of the same old wooden and iron "
     "things, with one patched wooden windmill with cloth sails (as in the zone kit) on the left hill and a small stone bridge over the river. "
     "The steel shovel on the right becomes a wooden spade. Fill the middle and the background with critters at work and play among the heaps, drawn like "
     "the Refusemancer unit cards: two or three goats on top of a broken cart (keep the goats that are there now), raccoons carrying a barrel together, "
     "rats in little acorn-cap helmets pushing a wheelbarrow, a possum hanging by its tail from a wagon pole, a mole popping out of the compost with "
     "a sprout, crows on a lantern post. Small, cheerful, each one doing something. Compostella stays as she is (antler and flower crown, long white "
     "braids, moss and patchwork robe); her staff is a twisted wooden branch wound with vines, not a pipe.",
     "1536x864 now (16:9). Please make it 1920x1080 or larger, 16:9.",
     "Approved_KeyArt/LOAD-DUMP (the picture to repaint; the cars to remove are shown in docs/art_requests/refs/batch25_LOAD-DUMP_cars_to_remove.jpg); "
     "Approved_Characters/NPC-COMPOSTELLA; " + CRITTERS + "; the zone kit in Approved_ZoneKits/VerdantDump for the look of the place: DUMP-PROP-CARGOAT "
     "(goat on a cart), DUMP-PROP-WINDMILL, DUMP-PROP-COMPOST, DUMP-PROP-STALL, DUMP-SHEET-DOORS, DUMP-PLANT-WILD, DUMP-TREE-OAK",
     "The loading screen every time the player enters the Verdant Dump (full screen, a tip line over the bottom).", "", "Requested"],

    ["ZONE-TITLE-DUMP", "Zone title banner: The Verdant Dump",
     "Same banner, same size and shape, same transparent background, same empty middle (the game writes the zone's name there). Moss-green and burlap "
     "colours. No text.",
     "Repaint of the current banner; change only one thing. This banner has NO cars, but the two knots at its ends are tied through two modern metal "
     "bottle caps (a red one on the left, a blue one on the right). Replace each bottle cap with a fairy-tale thing of the same size and colour: a small "
     "red-painted wooden cart wheel hub on the left and a blue enamel tin button or an old blue-glass lantern lens on the right. Everything else (the "
     "patched burlap ribbon, rope, vines, daisies, clover, violets) stays exactly as it is.",
     "1920x640 (3:1), transparent background",
     "Approved_KeyArt/ZONE-TITLE-DUMP (the picture to repaint)",
     "Slides in from the top of the screen when the player walks into the Verdant Dump; the zone's name is drawn on it.", "", "Requested"],

    # ---- most-seen pictures first ----
    ["TITLE-KEYART", "Title screen picture (new game)",
     "Do not change anything except the Verdant Dump corner at the right edge. The Wanderer, the road, the town, the four other places, the sky and the "
     "light all stay. " + NO_MODERN + ". No text, no logo (the game lays its logo over the sky).",
     "Repaint of the current picture; change only the Verdant Dump, the junk-farm at the right edge between the cake hills and the sunflowers. Today it "
     "shows rusted pick-up trucks and cars, a steel crane, a steel wind-pump with metal blades and a red barn with a tin roof: all too modern. Paint in "
     "its place a green, overgrown heap of fairy-tale junk: " + FAIRY_JUNK + ", under moss, vines and flowers; one patched wooden windmill with four cloth "
     "sails on top; a mossy thatched shack with a lantern; two goats on the heap and a raccoon or two just visible. Keep the sunflowers, the fence and the "
     "little path in front of it. Same size on the picture, same warm evening light.",
     "1672x941 now (16:9). Please make it 1920x1080 or larger, 16:9.",
     "Approved_KeyArt/TITLE-KEYART (the picture to repaint; the corner to change is shown in docs/art_requests/refs/batch25_TITLE-KEYART_dump_corner_to_repaint.jpg); "
     "the new LOAD-DUMP of this batch for the look of the heaps; zone kit DUMP-PROP-WINDMILL, DUMP-PROP-CARGOAT",
     "The title screen of the game, behind the logo and the menu, until the story is finished. The most-seen picture in the game. Also used on the Steam page.",
     "", "Requested"],

    ["TITLE-KEYART-NIGHT", "Title screen picture (after the story is finished)",
     "Must stay the same picture as TITLE-KEYART in every other detail (it is the same view after the kingdom is freed: the castle with four Path banners, "
     "a rising sun). Change only the Verdant Dump corner, and make it identical to the new TITLE-KEYART corner. No text, no logo.",
     "Repaint of the current picture; change only the Verdant Dump at the right edge, exactly as in the new TITLE-KEYART of this batch: remove the rusted "
     "trucks and cars, the steel crane, the steel wind-pump and the tin-roofed barn, and paint the same overgrown heap of fairy-tale junk with the patched "
     "wooden cloth-sail windmill, the thatched shack, goats and raccoons. Everything else stays.",
     "1672x941 now (16:9). Same size as the new TITLE-KEYART.",
     "Approved_KeyArt/TITLE-KEYART-NIGHT (the picture to repaint); the new TITLE-KEYART of this batch (copy its Dump corner)",
     "The title screen after the player has finished the story.", "", "Requested"],

    ["STORY-CLENCH-THRONE", "Story picture: Clench on his throne, Flex in chains",
     "Must look like the same room, the same guards and the same moment as STORY-FLEX, which follows it on screen one click later. Flex keeps his robes ON "
     "in this picture (the next picture is the surprise). Characters match their portraits. " + STYLE,
     "Paint this scene again so that it matches STORY-FLEX. The place: the House of Gains throne hall exactly as in STORY-FLEX: golden sandstone, open "
     "arches with blue sky and cloud behind, red banners with a gold lion head, golden lion statues, racks of big round iron weights, a red carpet up "
     "golden steps to a red-and-gold throne. The guards are the ones in STORY-FLEX: dark bronze armour, red plumed helmets, spears; only four or five of "
     "them, each standing differently (today's picture has seven guards in one identical pose, two of them the same man twice). Chancellor Clench sits on "
     "the throne at the right, large enough to read his face: a huge, square-jawed bodybuilder with short brown hair, white uniform with red and gold "
     "trim and medals, curling a golden lion-headed dumbbell, sneering. In the left foreground, Grandmaster Flex: an old lion with a huge pale mane, eyes "
     "closed, calm, hands pressed together, wrapped in bulky torn red-and-cream robes with sun patterns, iron shackles and a chain on his wrists. Beside "
     "him the Wanderer seen from behind and a little to the side. " + WANDERER + " (today his cloak is plain green: wrong). Low evening light from the left.",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-CLENCH-THRONE (the scene and who stands where); Approved_KeyArt/STORY-FLEX (the room, the guards, the light: copy these); "
     "Approved_Characters/NPC-CLENCH, NPC-FLEX, NPC-PLAYER; Approved_KeyArt/STORY-WAKE-NIGHT (the Wanderer's cloak)",
     "Behind the first two lines of the scene where Flex is brought before Clench in the House of Gains, just before STORY-FLEX.", "", "Requested"],

    ["STORY-PRIMM-FALL", "Story picture: Primm after his fall",
     "Primm, the broken model on the floor, the cracked mirrors, the dove and the light stay as they are. Only the Wanderer changes. " + STYLE,
     "Repaint of the current picture; change only the Wanderer, the standing figure at the right. Today he wears a green cloak with gold leaf embroidery, "
     "dark leather armour, fingerless gloves and a dagger, and his face is older and sharper: he looks like a different person from the two pictures shown "
     "just before this one (STORY-PRIMM-P1 and STORY-PRIMM-P2). Repaint him as in those two pictures, same height and place, hood up, looking down at "
     "Primm with a calm, sad face. " + WANDERER + ". No armour, no gloves, no weapon. Also repaint his small reflection in the mirror behind him in the "
     "same teal cloak.",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-PRIMM-FALL (the picture to repaint); Approved_KeyArt/STORY-PRIMM-P2 (the Wanderer to copy); Approved_Characters/NPC-PLAYER",
     "Behind the last scene with Primm after the final fight (he gives up the crown).", "", "Requested"],

    ["LOAD-GAINLANDS", "Loading picture: The Gainlands",
     "Keep the place, the colours and the energy: the giant wooden hamster wheels, mills, waterfalls, floating islands, blue sky. The bottom fifth stays "
     "calm for the loading tip. Hurl must match his portrait. " + STYLE,
     "Repaint of the current picture; change two things. 1) The thrower: today he is a human strongman, but in the game the one who throws travellers to "
     "the floating islands is Big Hurl, a huge friendly stone troll. Repaint him as Big Hurl in the same throwing pose: grey boulder-like stone skin with "
     "patches of moss, a mossy beard, a wide happy grin, enormous stone hands, a red-and-cream striped vest with leather straps. 2) The Wanderer flying "
     "through the air at the top: today the top edge of the picture cuts off his eyes and hair. Move him down and make him a little smaller so his whole "
     "head shows, laughing and alarmed, arms out. " + WANDERER + ".",
     "1536x864 now (16:9). Please make it 1920x1080 or larger, 16:9.",
     "Approved_KeyArt/LOAD-GAINLANDS (the picture to repaint); Approved_Characters/NPC-HURL, NPC-PLAYER; Approved_KeyArt/STORY-WAKE-NIGHT (the Wanderer)",
     "The loading screen every time the player enters the Gainlands.", "", "Requested"],

    ["STORY-WONDER", "Story picture: the true Chef's dish",
     "The true Grand Chef in the middle, Basil the rabbit on the left, the golden kitchen and the cheering cooks stay. " + STYLE,
     "Repaint of the current picture; change three things. 1) The figure on the right is the former impostor, who lost her borrowed face in STORY-DOPPEL. "
     "Today she is painted with wild black-and-red smoke for hair and black hands, which does not match. Repaint her as in STORY-DOPPEL: the same white "
     "and gold chef's coat and tall hat, grey curled hair, and where the face should be a smooth, blank, white porcelain oval with a faint violet glow at "
     "its edge; pale porcelain hands. She holds a golden spoon in both hands, shy, head a little bowed, standing half a step back. 2) The dish: the story "
     "says a plain golden dish, large enough to share, that smells of butter and warm bread. Repaint the food as one big, simple, golden-brown baked pie "
     "or loaf, steaming, in a plain round copper pan (today it is a jewelled feast in an ornate gold pan). 3) Remove the half blue-skinned cook cut off "
     "by the left edge.",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-WONDER (the picture to repaint); Approved_KeyArt/STORY-DOPPEL (the faceless impostor to copy); Approved_Characters/NPC-ESCOFFINA, "
     "NPC-DOPPEL, NPC-BASIL",
     "Behind the scene after the Test Kitchen boss, when the real Grand Chef bakes the dish that breaks the Buffet's spell.", "", "Requested"],

    ["STORY-EPI-FILE-COMPLETE", "Ending picture: File Complete",
     "The four leaders, the table, the four Path banners and the fountain stay. The lettering on the paper stays exactly as it is and stays readable: "
     "HEIR: ALIVE (red stamp) and FILE COMPLETE (black). Only Agnes changes. " + STYLE,
     "Repaint of the current picture; change only Agnes Overdue, the ghost bringing down the stamp. Today she is a solid green lady with a green glow. Her "
     "approved look is now a real ghost: pale blue-white and see-through, with a soft white-blue glow, her body fading into a wisp of mist below the "
     "waist (no legs), floating a little above the table. Same face, round gold glasses on a chain, pearls, cameo brooch, knitted cardigan (seen in "
     "pale blue-grey through the ghost colour), same pose with the brass stamp. The banner behind her must show faintly through her.",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-EPI-FILE-COMPLETE (the picture to repaint); Approved_Characters/NPC-AGNES-GHOST (her approved look); Approved_KeyArt/STORY-GRAVESIDE "
     "(Agnes painted the right way)",
     "The ending, the beat called File Complete: the four leaders meet and Agnes stamps the heir's file.", "", "Requested"],

    ["STORY-VACANCY", "Story picture: Agnes takes the office",
     "Mortimer the skeleton, Gerald the young ghost at the door, the desk, the lamp and the evening light stay. Only Agnes changes. " + STYLE,
     "Repaint of the current picture; change only Agnes Overdue, sitting at the desk on the left. Today she is a solid green lady in a purple cardigan. "
     "Repaint her as her approved ghost look: pale blue-white and see-through with a soft white-blue glow, the books and the window faintly visible "
     "through her, her lower body fading to mist. Same face and cross expression, round gold glasses on a chain, pearls, cameo brooch, same pose handing "
     "the small blank number ticket to Mortimer. Gerald at the door may stay grey-green (he is a different ghost).",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-VACANCY (the picture to repaint); Approved_Characters/NPC-AGNES-GHOST; Approved_Characters/NPC-MORTIMER, NPC-GERALD",
     "Behind the scene after the Hall of Final Approvals boss, when the office passes to Agnes.", "", "Requested"],

    ["STORY-EPI-TOGETHER", "Ending picture: Together",
     "No text on the sign (the game's words say what it reads). Four people, one from each Path, each in their Path's colour; none of them is a named "
     "leader. " + STYLE,
     "New picture to match the words of this ending beat. (Today's picture shows the four leaders' hands stacked together, which belonged to a beat that "
     "was removed; the words now on screen describe a different moment.) The scene: the Capital's sunny plaza, pale stone and wisteria. Four ordinary "
     "people from the four Paths are putting up a wooden sign together and cheerfully arguing about where it goes. A big muscular Beefcake in red holds "
     "a wooden ladder steady with both hands. On the ladder a thin pale Necrocrat clerk in dark purple checks the sign against a long paper form, "
     "frowning. A round Gourmand cook in white and gold reaches up to pass him a hammer. A Refusemancer in mossy green patchwork, crouching, has just "
     "caught a falling nail in her cupped hand and is smiling at it. The blank wooden sign hangs crooked. A few townspeople watch, amused. Warm late "
     "afternoon light, long soft shadows. Every hand has five fingers.",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-EPI-DECREE and STORY-EPI-WRINKLES (the plaza, the light and how ordinary people of the Paths are dressed); "
     "Approved_KeyArt/STORY-EPI-TOGETHER (the picture this replaces)",
     "The ending, the beat called Together.", "", "Requested"],

    ["STORY-EPI-DECREE", "Ending picture: The New Decree",
     "The wall, the paper, the four happy young people, the plaza and the wisteria stay. The lettering stays hand-painted in four different hands and "
     "colours and must be spelled exactly. " + STYLE,
     "Repaint of the current picture; change only the paper on the wall. It must read, top to bottom: DIFFERENT PATHS MAY MIX AGAIN (red; the word MAY "
     "crossed out), then SHOULD (gold; crossed out), then WILL, IF THEY FEEL LIKE IT. (the word WILL in purple and NOT crossed out; IF THEY FEEL LIKE IT "
     "in green; a full stop at the end). Today WILL is crossed out too, which is wrong: remove that strike-through line. Also move the white pigeon from "
     "the top of the wall so that it sits on the paper's bottom edge, right on the full stop.",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-EPI-DECREE (the picture to repaint)",
     "The ending, the beat called The New Decree.", "", "Requested"],

    ["STORY-WAKE-NIGHT", "Story picture: waking in the forest (night)",
     "The Wanderer, his pose, face, cloak, the glow in his hand, the moonlit ruin, the fireflies and the night colours stay exactly as they are. "
     "Elowen's face must stay hidden. " + STYLE,
     "Repaint of the current picture; add one thing. The words under this picture say that someone in a hood is kneeling beside him, shaking his shoulder, "
     "their face in shadow; today nobody is there. Add her at the right side of the picture, kneeling just behind his raised shoulder, leaning in, one "
     "gloved hand on his shoulder: a young woman in a moss-green hooded cloak with a pale trim, hood pulled low, a dark wine-red scarf over her nose and "
     "mouth, her face lost in shadow (only a hint of an eye), one dark braid falling out of the hood, a white coat under the cloak. She is lit only by "
     "the moon and the four-colour glow. Remove the bluebird on the branch at the right if it is in her way.",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-WAKE-NIGHT (the picture to repaint); Approved_Characters/NPC-RESCUER (the hooded stranger, masked); Approved_KeyArt/STORY-CAPTURE "
     "(her cloak and satchel)",
     "The first story picture of the game: the player wakes in the forest, with three caption lines under it.", "", "Requested"],

    ["STORY-CREDITS-PANORAMA", "Credits picture: the kingdom at dusk",
     "Do not change anything except the Verdant Dump corner at the right edge. The Wanderer and Maren on the road, the town, the river, the castle and "
     "lanterns, the sky all stay. " + NO_MODERN + ". No text.",
     "Repaint of the current picture; change only the Verdant Dump at the right edge (the same junk-farm as on the title picture). Remove the rusted "
     "trucks and cars, the steel crane, the steel wind-pump and the tin-roofed barn, and paint the same overgrown heap of fairy-tale junk as in the new "
     "TITLE-KEYART of this batch: " + FAIRY_JUNK + ", under moss and flowers, with the patched wooden cloth-sail windmill, a thatched shack with a "
     "lantern, goats and a raccoon. Keep the sunflowers and the fence.",
     "3072x1024 (3:1); it pans slowly behind the credits, so keep this exact shape",
     "Approved_KeyArt/STORY-CREDITS-PANORAMA (the picture to repaint; the corner is shown in docs/art_requests/refs/batch25_CREDITS-PANORAMA_dump_corner_to_repaint.jpg); "
     "the new TITLE-KEYART of this batch (copy its Dump corner)",
     "Behind the scrolling credits at the end of the game, panning left to right.", "", "Requested"],

    ["STORY-RESCUE", "Story picture: Flex in his cell",
     "Flex, the cell, the tally marks, the blue light from the window and the water bowl stay. " + STYLE,
     "Repaint of the current picture; change only the small figure of the Wanderer in the doorway at the left. Today he wears a green cloak with a big "
     "gold sun on its back (the sun is Flex's sign, not his). Repaint the cloak as a dark teal hooded cloak with a gold geometric border and no emblem, "
     "as in STORY-WAKE-NIGHT. He still holds the lantern.",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-RESCUE (the picture to repaint); Approved_KeyArt/STORY-WAKE-NIGHT (the cloak)",
     "Behind the scene where the player finds Grandmaster Flex in the cells under the House of Gains.", "", "Requested"],

    ["STORY-MEMORY-4", "Memory picture 4: A Name",
     "The boy's pose and glow, Maren on the bench, the king and queen at the door, the crest of four signs over the door and the flowers stay. " + STYLE,
     "Repaint of the current picture; change three small things. 1) The iron weight on the ground in front of the boy is a modern six-sided gym dumbbell: "
     "replace it with an old round stone lifting weight with an iron ring handle, or a small wooden practice shield. 2) The boy is eleven in this "
     "memory: make his face rounder and younger and his body a little smaller, so he reads as a child and not a teenager. 3) It is a cold day: add a "
     "little frost on the paving and his breath showing, and make his cloak look thin and worn.",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-MEMORY-4 (the picture to repaint); Approved_KeyArt/STORY-MEMORY-3 (the boy at the right age); Approved_Characters/NPC-KING, "
     "NPC-QUEEN, NPC-ELDER",
     "Behind the fourth memory at Maren's house, when the player learns his name.", "", "Requested"],

    ["STORY-MEMORY-2", "Memory picture 2: The Cells",
     "The view from inside the cell through the bars, the hand scratching a tally mark, the people in white coats with their faces out of the picture, "
     "and the four glowing tanks stay. " + STYLE,
     "Repaint of the current picture; change three things so that it fits a fairy-tale kingdom and the words. 1) The ceiling has modern flat electric "
     "light panels: replace them with cold white glowing crystal lamps in iron cages. 2) The steel trolley, the steel cupboard on the left and the plain "
     "modern mug become old laboratory things: a wooden cart with brass fittings, a wooden cabinet, a pewter cup. 3) The words say white rooms and a "
     "white light that never changes: make the walls and floor pale white stone and the light whiter and colder, keeping the four coloured tanks as the "
     "only strong colour.",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-MEMORY-2 (the picture to repaint); Approved_KeyArt/STORY-CELL-4 (the same cell seen years later: white tiles); "
     "Approved_Characters/NPC-SIPHON (how the Path-ologists dress)",
     "Behind the second memory at Maren's house.", "", "Requested"],

    ["STORY-SEVER", "Story picture: letting the seed die",
     "Compostella, the Wanderer, the great tree, the raccoons and the sunset stay. " + STYLE,
     "Repaint of the current picture; change only the hands in the middle. Compostella's two hands and the Wanderer's two hands are cupped together "
     "around the small black seed, and today the fingers run into each other so that you cannot count them. Repaint them clearly: her two older, "
     "vine-wrapped hands underneath, his two hands with leather wrist wraps resting over hers, five fingers on each hand, the seed visible between them.",
     "1792x1008 (16:9)",
     "Approved_KeyArt/STORY-SEVER (the picture to repaint)",
     "Behind the scene at the Rotheart where Compostella and the player let the deathless seed die.", "", "Requested"],

    # ---- Verdant Dump kit pieces that plainly show a car or another modern object ----
    ["DUMP-HERO-JUNK-MOUNTAIN", "Verdant Dump landmark: Junk Mountain",
     "Replaces the same file. Same size, same outline and footprint as far as possible, transparent background, same light (warm, from the upper left), "
     "goat on top stays. " + NO_MODERN + ".",
     "Repaint of the current cut-out; keep its shape and the goat on the summit with the plank sign. CHANGE: the rusted car in the middle becomes a big "
     "broken wooden farm wagon lying on its side with one wheel in the air; the rubber tyres become wooden cart wheels and barrel hoops; the white "
     "bathtub becomes a wooden wash tub; the metal bed frame becomes a carved wooden bed head. Around them: barrels, crates, clay pots, a copper kettle, "
     "an old shield, lanterns with fireflies. All overgrown with moss, vines, daisies and yellow flowers as now.",
     "1499x1507, transparent background",
     "Approved_ZoneKits/VerdantDump/DUMP-HERO-JUNK-MOUNTAIN (the piece to repaint); DUMP-PROP-CARGOAT (the cart and goat style)",
     "The big junk hill landmark in the Verdant Dump's junk peaks (a standing painted card in the 3D world).", "", "Requested"],

    ["DUMP-HERO-THRONE-DUMPSTER", "Verdant Dump landmark: the raccoon king's throne box",
     "Replaces the same file. Same size, same outline (a big open box with a raised lid and a plank ramp up the front), transparent background, the "
     "paw-print flag and the little glowing eyes inside stay. " + NO_MODERN + ".",
     "Repaint of the current cut-out; change what the big box is. Today it is a modern green steel dumpster. Make it a giant old wooden travelling "
     "chest or wagon box of the same shape and size: dark green painted planks with iron bands and big iron hinges, its heavy lid propped open, moss and "
     "ivy over it. The bunting of bottle caps becomes bunting of small painted wooden discs and buttons; the car hub cap on the right becomes a round "
     "shield; the tin cans become clay jars. The plank ramp, flowers, flag and eyes stay.",
     "1362x1140, transparent background",
     "Approved_ZoneKits/VerdantDump/DUMP-HERO-THRONE-DUMPSTER (the piece to repaint)",
     "Stands behind the raccoon king on the Trash Panda Throne in the Verdant Dump.", "", "Requested"],

    ["DUMP-PROP-TYRE", "Verdant Dump prop: stacked planters",
     "Replaces the same file. Same size and outline (three rings stacked like a little tower), transparent background, the vegetables and flowers stay. "
     + NO_MODERN + ".",
     "Repaint of the current cut-out; change only what the planters are made of. Today they are black rubber car tyres. Make them old wooden half-barrels "
     "and round woven baskets stacked the same way, with iron hoops and moss, planted with the same lettuce, tomatoes, carrots, herbs and daisies.",
     "980x921, transparent background",
     "Approved_ZoneKits/VerdantDump/DUMP-PROP-TYRE (the piece to repaint); DUMP-PLANT-WILD (the crate style)",
     "Garden props all over the Verdant Dump (tyre gardens, the tyre wall, stacks at fence ends).", "", "Requested"],

    ["DUMP-TREE-BIRCH", "Verdant Dump tree: birch in a planter",
     "Replaces the same file. Same size, same tree, transparent background, trunk base at the bottom centre. " + NO_MODERN + ".",
     "Repaint of the current cut-out; change only the ring at the foot of the tree. Today the birch grows through a rubber car tyre. Make it an old "
     "wooden cart wheel lying flat, or a broken half-barrel, with the same lupins and yellow flowers around it. The birch itself stays.",
     "968x1511, transparent background",
     "Approved_ZoneKits/VerdantDump/DUMP-TREE-BIRCH (the piece to repaint)",
     "Tree cards in the healthy parts of the Verdant Dump and in the woods around it.", "", "Requested"],

    ["DUMP-PROP-SCRAPPILE", "Verdant Dump prop: scrap pile",
     "Replaces the same file. Same size and outline, transparent background. " + NO_MODERN + ".",
     "Repaint of the current cut-out; change the modern pieces only. The rubber tyre on the left becomes a wooden cart wheel; the two bent plumbing "
     "pipes become a broken barrel and a dented helmet; the tin bucket stays as a wooden bucket. Keep the copper kettle, the crate, the cog wheels "
     "(old mill gears), the moss and the yellow flowers.",
     "995x754, transparent background",
     "Approved_ZoneKits/VerdantDump/DUMP-PROP-SCRAPPILE (the piece to repaint)",
     "Junk piles all over the Verdant Dump.", "", "Requested"],
]

for n, r in enumerate(rows, 1):
    assert len(r) == 9, r[0]
    r[7] = str(n)

with open(OUT, "w", encoding="utf-8-sig", newline="") as f:
    w = csv.writer(f, quoting=csv.QUOTE_ALL, lineterminator="\n")
    w.writerow(HEAD)
    w.writerows(rows)
print(len(rows), [r[0] for r in rows])

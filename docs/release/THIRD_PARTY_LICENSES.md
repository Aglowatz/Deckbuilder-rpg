# The Wayward Path - third-party assets, tools and licences

Checked on Dec 3 2026 against what is in the repository and in the build (`CREDITS.md` has the file-by-file history).
The game is by Alex Glowatz. Everything not listed here (the game's code, design, text, the procedural 3D scenery) is original.
A copy of this page, with the licence texts it names, is shipped in the build as `THIRD_PARTY_LICENSES.txt`; the in-game
Credits screen (title menu > Credits, and after the ending) shows the same credits and the engine's full notices.

## What is in the build

| What | Author | Licence | Notice required? | Where the notice is |
|---|---|---|---|---|
| **Godot Engine 4.7.2** (the game's engine, the `.exe`) | Godot Engine contributors; Juan Linietsky, Ariel Manzur | MIT | **Yes**: the copyright line and the MIT text | In-game Credits ("Made with Godot Engine", full text); `THIRD_PARTY_LICENSES.txt` |
| Godot's own third-party parts (FreeType, HarfBuzz, ICU, mbed TLS, ENet, zlib, libpng and others) | their authors | FreeType Licence, MIT, BSD, zlib, Unicode, Apache 2.0 and others | **Yes** for several (FreeType asks for a credit; the BSD and MIT ones for their texts) | In-game Credits: the engine's own list (`Engine.get_copyright_info()` and every licence text), printed in full after the game's credits |
| **Cinzel** (title font) | The Cinzel Project Authors (Natanael Gama) | SIL Open Font Licence 1.1 | **Yes**: the copyright line and the OFL text travel with the font | In-game Credits ("Fonts"); the OFL text in `THIRD_PARTY_LICENSES.txt` |
| **Alegreya Sans** (body font) | The Alegreya Sans Project Authors (Juan Pablo del Peral, Huerta Tipografica) | SIL Open Font Licence 1.1 | **Yes**, as above | as above |
| **game-icons.net icons** (rule icons, item and equipment icons, UI glyphs: white silhouettes) | Lorc, Delapouite, Sbed, Skoll, Carl Olsen, Cathelineau, Faithtoken, Caro Asercion, Darkzaitzev | CC BY 3.0 | **Yes**: attribution by name | In-game Credits ("3D models and icons"); `THIRD_PARTY_LICENSES.txt` |
| **KayKit** model packs (Medieval Hexagon, Adventurers, Dungeon Remastered, Halloween Bits, Restaurant Bits) | Kay Lousberg | CC0 1.0 | No (credited anyway) | In-game Credits |
| **Kenney** 3D kits (Furniture, Graveyard, Food, Nature, Survival, Car, Cube Pets) | Kenney (kenney.nl) | CC0 1.0 | No (credited anyway) | In-game Credits |
| **Kenney** sound packs (UI Audio, Interface Sounds, Impact Sounds, RPG Audio, Casino Audio, Music Jingles) | Kenney | CC0 1.0 | No (credited anyway) | In-game Credits |
| **Freesound** sound effects (374 of the 415 files in `assets/audio/sfx`; every one filtered to CC0 and checked on its own page; per-file source and author in `docs/audio/sfx_sources.md`) | 77 Freesound members, named in the Credits | CC0 1.0 | No (the authors are thanked by name anyway) | In-game Credits ("Sound effects") |
| 35 sound effects generated with ffmpeg for this game | original | - | - | - |
| **The music** (over 140 cues and stings): original scores written as code, rendered to audio with FluidSynth and the **FluidR3_GM** soundfont | scores: the creator, with AI assistance. Soundfont: Frank Wen (2000-2002, 2008), Toby Smithe (2008) | Soundfont: MIT | The soundfont itself is **not** in the build, only audio made with it. Its notice is given anyway | In-game Credits ("Music"); `THIRD_PARTY_LICENSES.txt` |
| **The paintings** (cards, characters, places, story pictures, interface art) | generated with ChatGPT image generation (OpenAI) from the creator's descriptions, chosen and edited by the creator | OpenAI's terms assign the output to the user | No licence notice. itch.io asks for an **AI disclosure** (see the flags) | In-game Credits ("Tools", "About the art, music and writing") |

## Tools used to make the game (not in the build, no notice needed)

| Tool | Licence | Used for |
|---|---|---|
| Godot Engine editor 4.7.2 | MIT | building and exporting the game |
| GUT (Godot Unit Test) 9, by Butch Wesley | MIT | the test suite (`addons/gut`, excluded from the export) |
| FluidSynth 2.6.1 | LGPL-2.1 | rendering the music (a separate program; nothing of it is linked into or shipped with the game) |
| ffmpeg | LGPL/GPL build | converting and levelling audio; generating 35 sound effects |
| Python 3 (with Pillow and NumPy), Node.js | PSF, HPND, BSD, MIT | import and check scripts |
| Claude and Claude Code (Anthropic) | - | programming, the music's score code, writing assistance, testing |
| ChatGPT (OpenAI) | - | the paintings; a dialogue editing pass |

## Flags: what to look at before going public

1. **Two icon authors were missing from the in-game credits: fixed today.** Icons by **Caro Asercion** (rotary phone, stapler, VHS tape) and **Darkzaitzev** (cauldron) are in the build under CC BY 3.0, which requires attribution by name. `CREDITS.md` named them; the Credits screen's list did not. `data/credits/credits.txt` now names all nine.
2. **`CREDITS.md` still described the old soundtrack** (LMMS with VSCO 2 CE samples, Oct 12). Every cue was re-made in the three music passes of Oct 31 with FluidSynth and FluidR3_GM; the in-game Credits already said so. `CREDITS.md` is corrected. Nothing from the old renders is in the build, so nothing is owed for them (they were CC0 in any case).
3. **FluidR3_GM's licence is MIT according to the Debian package it came from** (`fluid-soundfont-gm_3.1-6`, whose copyright file is kept beside the soundfont). The original download site is gone, so Debian's record is the evidence. MIT allows commercial use; the build ships only audio made with it. *Not unclear enough to block; recorded so you know what the claim rests on.*
4. **The paintings are AI-generated.** That is not a third-party licence, but: (a) itch.io requires the AI disclosure on the project page (`docs/release/itch_page.md` has the paragraph; checklist step 20); (b) in several countries AI-generated pictures get little or no copyright protection, so others could reuse them. Your decision, already made; nothing to fix.
5. **The fonts' licence text was not in the build** (the `.ttf` files are packed inside the game; their `OFL.txt` files were not exported). The OFL asks that the copyright notice and the licence go with every copy. `THIRD_PARTY_LICENSES.txt` now ships beside the `.exe` with both.
6. **Nothing else is unclear.** Every model pack and sound is CC0 with its licence file in its folder; no NC (non-commercial), ND or unknown-licence asset was found in `assets/` (the asset policy in `CLAUDE.md` forbids them). No library is linked into the game besides the engine.

## The notices

### Godot Engine

Copyright (c) 2014-present Godot Engine contributors. Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation
files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy,
modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software
is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES
OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE
LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR
IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Godot Engine includes third-party components (FreeType, HarfBuzz, ICU, mbed TLS, ENet and others). Their copyright notices and
licence texts are shown in full in the game: title menu > Credits, at the end of the list. Portions of this software are
copyright (c) The FreeType Project (www.freetype.org). All rights reserved.

### FluidR3_GM soundfont (the music was rendered with it; the soundfont is not part of the game)

Copyright (c) 2000-2002, 2008 Frank Wen. Copyright (c) 2008 Toby Smithe. MIT License: the same text as above.

### game-icons.net

Icons made by Lorc, Delapouite, Sbed, Skoll, Carl Olsen, Cathelineau, Faithtoken, Caro Asercion and Darkzaitzev from
https://game-icons.net, under CC BY 3.0 (https://creativecommons.org/licenses/by/3.0/). Shown as white silhouettes; not
otherwise changed.

### Fonts

Cinzel: Copyright 2020 The Cinzel Project Authors (https://github.com/NDISCOVER/Cinzel).
Alegreya Sans: Copyright 2013 The Alegreya Sans Project Authors (https://github.com/huertatipografica/Alegreya-Sans).
Both are licensed under the SIL Open Font License, Version 1.1; the build's `THIRD_PARTY_LICENSES.txt` ends with its full text
(in the repository: `assets/fonts/Cinzel/OFL.txt`, `assets/fonts/AlegreyaSans/OFL.txt`).

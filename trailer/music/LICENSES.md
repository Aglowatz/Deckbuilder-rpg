# Licences of what the trailer music is made with

Every sound library used for a trailer score is listed here with its name, source, licence and URL (docs/trailer/v6_brief.md).
No paid service and no AI music service was used for any trailer score. The compositions are original (written as code in this
folder) and are built on the game's own main theme.

## Trailer V6 ("Storybook", `trailer/music/v6/`)

| Library | Author | Licence | Source | Used for |
|---|---|---|---|---|
| **Versilian Studios Chamber Orchestra 2: Community Edition** (VSCO 2 CE), version 1.1.0 | Versilian Studios LLC / Sam Gossner (with Ivy Audio / Simon Dalzell) | **CC0 1.0 Universal** (public domain dedication); the library's readme: "You are permitted to use these samples for ANY purpose", "both educational and commercial" | https://github.com/sgossner/VSCO-2-CE (home page, as the readme gives it: http://vis.versilstudios.net/vsco-community.html); licence text https://creativecommons.org/publicdomain/zero/1.0/ | every note of the V6 score: harp, glockenspiel, marimba, flute, piccolo, oboe, clarinet, bassoon, horn, violin / viola / cello sections (bowed, bounced, plucked), solo contrabass (plucked), timpani, bass drum, snare, cymbals, tambourine, triangle, sleigh bells, claves, bell tree |

- Checked on 2 January 2027: the GitHub repository's licence file reads "CC0 1.0 Universal" and GitHub reports `CC0-1.0`.
- CC0 asks for no credit. The library's readme asks, as a courtesy, for a credit to Versilian Studios / Sam Gossner and a link
  to the VSCO: CE home page; both are given in `CREDITS.md`.
- The samples are **not** in this repository or in any build. `trailer/music/v6/sampler.py` reads them from a folder on the
  machine that renders the score (`C:\Dev\music_tools\vsco2`, or the folder named by the `VSCO2_CE` environment variable):
  the 893 WAV files of the instruments listed above, downloaded from the GitHub repository, with its `LICENSE` and readme.
- The hall reverb is computed by `sampler.py` (a synthetic impulse response); no recorded reverb was used.

## Sounds that are not music

The card sounds, hits, the victory sound and the rubber stamp in a trailer are the game's own effect files
(`assets/audio/sfx/`, credited in `CREDITS.md` under "Audio") or the sound of the filmed game itself.

## Earlier trailers

Trailer V2, V4 and V5 scores were rendered with FluidSynth and the FluidR3_GM soundfont (MIT licence, Frank Wen), as the game's
own soundtrack is: see `CREDITS.md`, "Music and stings". V6 does not use it.

# Trailer V6 score ("Storybook")

One continuous piece for trailer V6 (`docs/trailer/v6_brief.md`, "Music and sound"): a storybook-adventure arrangement of the
game's main theme (the Crossroads motif, `MUS-TITLE`: D A G F E | A, and its answer). One tempo, one key area (D minor, through
F major, to D major), one band from start to end: the only "change" is which instrument carries the tune.

**Nobody has heard these files.** They were written and checked by measurement only (`v6/verify_v6.py`). Listen before release.

```
python trailer/music/v6/trailer_v6.py [master|teaser] [a|b]    render (about 20 s each)
python trailer/music/v6/verify_v6.py trailer/music/out/v6 V6-MASTER-A     levels per section, the silence, the chords per bar
python trailer/music/v6/sampler.py --check                     every instrument's range and tuning as the sampler plays it
```

**132 BPM, 4/4, a beat = 0.4545 s = 300/11 frames.** Time 0 = the first frame of the trailer. The cut table
(`trailer/scripts/v6/build_v6.py`) is written in the same beats.

## Instruments

Not the game's soundfont: real recorded instruments from **VSCO 2 Community Edition** (Versilian Studios, CC0 1.0; see
`LICENSES.md`), played by `v6/sampler.py`, a small sampler written for this score. It measures every sample once (where the note
starts, its true pitch, its level), picks the nearest sample for each note, tunes it to equal temperament, and adds a computed
hall. The samples live outside the repository (`C:\Dev\music_tools\vsco2`, or the folder in the `VSCO2_CE` variable).

## The two arrangements (same notes, same tempo, same cut)

| | A "orchestra" (`V6-*-A-*`) | B "chamber" (`V6-*-B-*`) |
|---|---|---|
| Tune at "Master the cards" | violins in octaves, flute, oboe, horn | flute, oboe, clarinet in three octaves, glockenspiel |
| Weight | horn, timpani, cymbals, bass drum, snare roll | none of those: marimba doubles the plucked bass, sleigh bells for the rolls |
| Character | a small film orchestra; the ending is the biggest moment | a woodwind-and-harp band; lighter and drier throughout |

## The arc (master, 143 beats, 65.0 s)

| Beats | Seconds | Section | What plays |
|---|---|---|---|
| 0-3 | 0.0-1.4 | pickup | a harp run and a breath of strings |
| 3-15 | 1.4-6.8 | Welcome | the motif on flute with glockenspiel, harp arpeggios, plucked bass |
| 15-27 | 6.8-12.3 | Set-up (the lift) | the strings come in under an oboe tune; four bells for the four Path icons (beat 19.5) |
| 27-35 | 12.3-15.9 | Choose | clarinet asks the motif as a question over a held A; one bell on the pick (beat 32) |
| 35-47 | 15.9-21.4 | Beefcakes | the motif low on bassoon and plucked cellos, bass drum |
| 47-59 | 21.4-26.8 | Gourmands | the motif in F major on clarinet, oboe above, bells |
| 59-71 | 26.8-32.3 | Refusemancers | the motif scurrying in eighths on flute and piccolo |
| 71-83 | 32.3-37.7 | Necrocrats | bassoon on tiptoe over a clock; **stops on beat 76; silent 34.75-36.34 s; the stamp (sound design) is beat 78 = 35.45 s**; a plucked run climbs back from beat 80 |
| 83-107 | 37.7-48.6 | Build your collection | the motif in F major on flute and oboe, full pulse, a bell on each picture |
| 107-120 | 48.6-54.5 | Level up, gear up, combine | thirteen beats on the dominant, climbing, drums rolling up |
| 120-131 | 54.5-59.5 | Master the cards | the motif in D major, everyone; the cadence starts on the VICTORY (beat 128) |
| 131-143 | 59.5-65.0 | End card | the arrival, the motif's tag resolved on bells, harp and flute, a button on beat 139 |

The same pulse (plucked cellos and basses on 1 and 3, plucked violins and violas on 2 and 4) runs from the Welcome to the end,
which is what keeps the four faction sections from sounding like four pieces.

The teaser (66 beats, 30.0 s) is the same functions with shorter sections: pickup 0-2, Welcome 2-9, the four Paths 9-36 (stop
29.5, stamp 31, back 33), collection 36-44, Master the cards 44-55, end card 55-66.

## Files (`trailer/music/out/v6/`)

`V6-MASTER-A`, `V6-MASTER-B`, `V6-TEASER-A`, `V6-TEASER-B`, each as `-score.wav` / `-score.ogg`, four stems (`-melody`,
`-strings`, `-pulse`, `-percussion`; they sum to the score before its peak safety) and `-marks.json` (every landmark in beats,
seconds and frames, the silence, the instruments that play, levels). WAV = 32-bit PCM, 48 kHz stereo, about -18 LUFS: the final
mix (`trailer/scripts/v5/mix.py`) adds the game's sounds and masters to -14 LUFS. The WAVs are not committed; the OGGs are.

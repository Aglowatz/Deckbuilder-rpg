# Trailer V5 score ("Welcome to Pathordia")

One upbeat arrangement of the game's main theme (the Crossroads motif, `MUS-TITLE`) for trailer V5, following
`docs/trailer/v5_brief.md`. Two cuts on one grid: **150 BPM, 4/4, a beat = 0.400 s = 24 frames, a bar = 1.600 s = 96 frames,
time 0 = bar 1 beat 1**.

**Nobody has heard these files.** They were written and checked by measurement only (`verify_v5.py`). Listen before release.

This is the score only. The card sounds, hits, the level-up and the rubber stamp are the game's own and are added by the final
mix, which masters to about -14 LUFS. The V2 and V4 files are untouched.

```
python trailer/music/trailer_v5.py [steam|social]     render (about 40 s for both)
python trailer/music/verify_v5.py                     measure; writes out/v5/V5-checks.json; exits 1 if a check fails
```

## Files (`trailer/music/out/v5/`)

| File | What |
|---|---|
| `V5-STEAM-score.wav` / `.ogg` | Steam cut, 56 bars, 89.600 s, 4,300,800 samples |
| `V5-STEAM-melody.wav` | pitched lines and chords |
| `V5-STEAM-rhythm.wav` | plucked bass, kit and hand drums, timpani, taiko |
| `V5-STEAM-clock.wav` | the office clock only (woodblock) |
| `V5-SOCIAL-*.wav` / `.ogg` | the same four for the social cut, 19 bars, 30.400 s, 1,459,200 samples |
| `V5-*-melody.mid`, `-melody2.mid`, `-rhythm.mid`, `-clock.mid` | the stems as MIDI |
| `V5-*-marks.json` | every landmark in seconds and in frames, the silence, the instruments that play |
| `V5-checks.json` | what `verify_v5.py` measured |

WAV = 24-bit PCM, 48 kHz stereo; OGG = Vorbis q7. melody + rhythm + clock = score (error under -128 dB).

## What is different from V4

A dance pulse runs under nearly everything: kick, snare + clap on 2 and 4, 8th or 16th hats, plucked bass in 8ths with an octave
jump. V4 had long passages of bass and shaker only. There is **no brass and no bowed string sound at all** (V4 had muted trumpet,
horn, trombone, tuba and short strings); tunes are carried by marimba, xylophone, pizzicato, clarinet, flute, oboe, mandolin.

Instruments that play: plucked acoustic bass, room kit (with conga, bongo, tambourine, shaker, triangle, cowbell, claves),
timpani, taiko, woodblock; marimba, xylophone, glockenspiel, celesta; pizzicato (two sections); flute, piccolo, clarinet, oboe,
bassoon; mandolin, banjo, nylon guitar; harpsichord, organ (short chords only) and a bell.

## Steam cut (bars one-based)

| Bars | Time (s) | Section | What plays | Landmarks (accents to cut to) |
|---|---|---|---|---|
| 1-5 | 0.0 - 8.0 | Welcome | The band from the first sample. The motif (D A G F E, A) on marimba, pizzicato, xylophone, mandolin, flute; its answer on clarinet and flute from 3.2; a climbing turnaround and a fill in bar 5 | 0.0, **1.6** (the cut to the battle), 5.6 (splash: back to the world) |
| 6-11 | 8.0 - 17.6 | The story | Lower, storybook: kick on 1 and 3, rim and a soft clap, shaker, nylon guitar arpeggio. Clarinet tells the motif, oboe answers. The band lifts at 14.4 with the motif an octave up | 8.0, 11.2, **14.4** |
| 12-13 | 17.6 - 20.8 | Choose | A bass pedal on A, hats doubling up, rising pizzicato and mallets, one bright "pick" (glockenspiel, celesta, claves, clap), a two-beat fill | 17.6, **19.6** (the pick) |
| 14-17 | 20.8 - 27.2 | Beefcakes | E minor stomp: kick and floor tom on 1, snare + clap on 3, driving 8th bass, cowbell. The Gainlands motif low on bassoon, pizzicato, marimba. Bar 17: a set-up note, then the hit | **20.8**, **26.0** (the hit) |
| 18-21 | 27.2 - 33.6 | Gourmands | F major oom-pah: the Buffet showtune's head on clarinet, marimba, xylophone, piccolo; triangle | **27.2**, **32.0** (the ding: the Golem lands) |
| 22-25 | 33.6 - 40.0 | Refusemancers | E Dorian: the Dump jig as triplets on mandolin, banjo, pizzicato; kick on every beat, claps on 2 and 4, tambourine; flute joins | **33.6**, **38.4** (the payoff) |
| 26-27 | 40.0 - 43.2 | Necrocrats | The clock in 8ths, a short organ chord and a bell, the D.N.A. head on harpsichord and bassoon, ending on a diminished question | **40.0** |
| 28-29 | 43.2 - 45.6 | The stop | **Everything stops at 43.2.** All stems are digital zero from 43.245 to 45.598. The stamp (sound design) lands at **44.8** and rings alone | 43.2, **44.8** |
| 29-30 | 45.6 - 48.0 | Reply and pickup | A three-note shrug (harpsichord, pizzicato, glockenspiel) at 45.6, one low bassoon note; from 46.4 the clock, a walking bass and a snare roll that grows | **45.6**, 46.4 |
| 31-33 | 48.0 - 52.8 | Mix the Paths | The full band, 16th hats, the motif carried up to the dominant on everything plucked and struck | **48.0**, **50.4** |
| 34-40 | 52.8 - 64.0 | Your collection | F major, four on the floor, claps, glockenspiel sparkle; the motif in the major on marimba and mandolin; a two-note "pick" on each accent | **52.8**, **56.0**, **58.4**, **60.0**, **61.6**, **63.2** |
| 41-46 | 64.0 - 73.6 | Your adventure | The theme's answer phrase on clarinet, then oboe, over congas; an accent on every bar; a level-up run (glockenspiel, celesta, triangle) | 64.0, 65.6, 67.2, **68.8** (level-up), 70.4, 72.0 |
| 47-49 | 73.6 - 78.4 | What it is | Bass, drums and one low line (pizzicato + bassoon), so the text reads; it builds into a two-beat fill | 73.6, 75.2 |
| 50-52 | 78.4 - 83.2 | The call | The tutti: the motif in full on all the melody instruments, an accent on each bar | **78.4**, **80.0**, **81.6** |
| 53-56 | 83.2 - 89.6 | End card | D major hit at 83.2, a short ring; the resolved tag (D A G F# E F# D) on mallets and pizzicato over a light pulse at 84.8; the button at 87.2; silent from 89.55 | **83.2**, 84.8, **87.2** |

## Social cut

| Bars | Time (s) | What plays | Landmarks |
|---|---|---|---|
| 1-3 | 0.0 - 4.8 | Welcome: the motif, a turnaround bar | 0.0, 1.6 |
| 4-5 | 4.8 - 8.0 | Beefcakes | **4.8** |
| 6-7 | 8.0 - 11.2 | Gourmands | **8.0** |
| 8-9 | 11.2 - 14.4 | Refusemancers | **11.2** |
| 10 | 14.4 - 16.0 | Necrocrats: clock, organ, a short D.N.A. head | **14.4** |
| 11-12 | 16.0 - 19.2 | **Stop at 16.0**; digital zero 16.045 - 18.398; the stamp lands at **17.6**; a two-note shrug at 18.4; a one-beat pickup | 16.0, **17.6**, **18.4** |
| 13-15 | 19.2 - 24.0 | Collection: full band | **19.2**, **20.8**, **22.4** |
| 16 | 24.0 - 25.6 | The call: one tutti bar | **24.0** |
| 17-19 | 25.6 - 30.4 | End card: hit 25.6, tag 27.2, button 28.4, silent from 30.35 | **25.6**, 27.2, **28.4** |

## Game themes used

- **Crossroads motif / `MUS-TITLE`** (D A G F E A and its answer): welcome, story, mix, adventure (the answer), the call, the end
  tag (resolved to D major); in F major for the collection.
- **Gainlands motif** (`tools/music/lib/rock.py: MOTIF`), without guitars: Beefcakes.
- **`BUFFET_THEME`** bars 1-4: Gourmands. **`DUMP_JIG_1`** as triplets: Refusemancers.
- **D.N.A. theme head** (G C Eb D) and the clock woodblocks: Necrocrats.
- Toolkit: `tools/music/lib` (Song -> MIDI -> FluidSynth + FluidR3_GM, the hall, loudness and limiter code). No outside samples.

## Measured (`python trailer/music/verify_v5.py`, all checks pass)

| | Steam | Social |
|---|---|---|
| Length, all four files | 4,300,800 samples | 1,459,200 samples |
| Score loudness / true peak (WAV) | -18.5 LUFS / -6.5 dBTP | -18.5 LUFS / -6.5 dBTP |
| Score OGG | -18.5 LUFS / -6.2 dBTP | -18.5 LUFS / -6.3 dBTP |
| Stems LUFS (melody / rhythm / clock) | -20.3 / -23.1 / -39.1 | -20.4 / -22.9 / -39.5 |
| The stop, every stem | digital zero | digital zero |
| Landmark onsets in the rhythm stem | within 5 ms | within 5 ms |
| Peak limiter, deepest | 3.5 dB (78.4 s) | 2.4 dB |
| Last 0.05 s | digital zero | digital zero |

Listening proxies (also in `V5-checks.json`): every bar outside the stop and the end card is within 7 dB of the median bar; the
melody stem and the rhythm stem are both present in every such bar; each section's energy split (under 200 Hz / 200 Hz - 2 kHz /
over 2 kHz) is inside limits. Section levels, Steam (RMS dB): welcome -21.6, story -22.4, choose -22.5, Beefcakes -20.6, Gourmands
-21.8, Refusemancers -21.7, Necrocrats -23.2, mix -19.2, collection -20.8, adventure -20.9, what it is -22.2, the call -18.5.

## Two passes

The first render was measured and changed: accents were too heavy (the limiter took 4.9 dB off the hits; timpani, taiko and crash
were lightened and the floor tom removed), the story's middle bars were 4 dB under the welcome (a soft clap, pizzicato and a
marimba doubling of the oboe were added), Beefcakes had little above 2 kHz (tambourine, xylophone and pizzicato doubling), the
Choose bars had no rise in their second bar (a mallet run), and ghost snare notes were added to the busy grooves.

## What measurement cannot say

Whether it is fun. The soundfont is the project's FluidR3_GM; the owner has not approved how it sounds. The Beefcakes section is
the bass-heaviest (most of its energy under 200 Hz); if it is muddy on small speakers, lower the bass channel in `beefcakes()`.

# Trailer V4 score

A new, sparser arrangement of the V2 A theme for trailer V4, following the bar-by-bar table in
`docs/trailer/v4_package/01_Direction.md` ("Sound and music"). Two cuts on one grid: **150 BPM, 4/4, a beat = 0.400 s = 24 frames,
a bar = 1.600 s, time 0 = bar 1 beat 1**.

**Nobody has heard these files.** They were written and checked by measurement only (`verify_v4.py`). Listen before release.

This is the score only. The paper flick, contract snap, cloth rush, impact, barbell metal, plate taps, bites, the stamp and all
other sound design are not in it; the final mix adds them and masters to about -14 LUFS. The V2 files in `out/` are untouched.

## Files (`trailer/music/out/v4/`)

| File | What |
|---|---|
| `V4-STEAM-score.wav` / `.ogg` | Steam cut, 44 bars, 70.400 s, 3,379,200 samples |
| `V4-STEAM-melody.wav` | pitched lines and chords (woodwinds, pizzicato, mallets, muted brass, harpsichord, organ, mandolin) |
| `V4-STEAM-rhythm.wav` | plucked bass, drums and hand percussion, timpani, tuba, contrabass |
| `V4-STEAM-clock.wav` | the office clock only (woodblock tick-tock) |
| `V4-SOCIAL-*.wav` / `.ogg` | the same four for the social cut, 19 bars, 30.400 s, 1,459,200 samples |
| `V4-*-melody.mid`, `-melody2.mid`, `-rhythm.mid`, `-clock.mid` | the stems as MIDI (the melody stem is two MIDI files: more than 16 channels) |
| `V4-*-marks.json` | every landmark in seconds, the break and the dip |
| `V4-checks.json` | what `verify_v4.py` measured |

WAV = 24-bit PCM, 48 kHz stereo; OGG = Vorbis q7. melody + rhythm + clock = score (error under -128 dB).

## Steam cut (bars one-based)

| Bars | Time (s) | Section | What plays |
|---|---|---|---|
| 1-5 | 0.0 - 8.0 | Hook | Plucked bass and a low conga from the first sample. The motif (D A G F E, A) once in pizzicato with a marimba shadow, bars 1-2; no tune from 4.0 s, the drum tightens (shaker). Drum wind-up 6.0 - 6.4, **hole 6.4 - 6.5** (87 dB down), then one held low D and three celesta/glock notes to 8.0. The impact at 6.5 is the sound design's |
| 6-10 | 8.0 - 16.0 | Town | One clarinet plays the title phrase and its answer over off-beat pizzicato, bass on 1 and 3, tambourine. Muted trumpet answers in bar 9 (12.8 - 14.4) |
| 11-15 | 16.0 - 24.0 | Reward | Quiet bass and shaker pulse. The two-note signature (D-A, the motif's fifth) three times, heavier each time: **17.6** pizz + glock; **20.0** + marimba, horn; **21.6** + trombone, muted trumpet, xylophone, short strings, taiko. Tom pickup at 23.6 |
| 16-19 | 24.0 - 30.4 | Beefcake | E minor, halftime: kick on 1, snare + clap on 3; beats 2 and 4 are empty in the drums for the barbell metal. Gainlands motif low in bassoon + trombone |
| 20-23 | 30.4 - 36.8 | Gourmand | F major: the Buffet showtune's first four bars in muted trumpet + marimba, tuba oom-pah, rim and hat |
| 24-27 | 36.8 - 43.2 | Refusemancer | E Dorian: the Dump jig as triplets on mandolin + pizzicato, strummed nylon, one bass rhythm on every beat |
| 28-32 | 43.2 - 51.2 | Necrocrat | Clock ticks in 8ths from 43.2, a short organ chord and bell, the D.N.A. head on harpsichord 44.8 - 46.4 ending on a diminished question. **Stop at 46.4**; all three stems are digital silence 46.445 - 47.998. The clock alone returns at **48.0** (one soft plucked bass note at 48.0 and at 49.6); the beat before 51.2 is empty |
| 33-34 | 51.2 - 54.4 | Draft | The pulse restarts: bass 8ths, shaker, kick and rim; four two-note pizzicato picks |
| 35-36 | 54.4 - 57.6 | Puzzle | The clock again, a low bassoon climbing by half steps, pizzicato rising |
| 37-38 | 57.6 - 60.8 | Chain | Band back (bass, kit, short strings); two soft pitched replies at 58.4 and 60.0 (marimba, glock, pizzicato) |
| 39-41 | 60.8 - 65.6 | Attack | The only tutti: the motif in full (trumpet, horn, flute, xylophone, pizzicato, muted trumpet) over the kit and short strings. Accents on the bar lines 60.8, 62.4, 64.0 |
| 42-44 | 65.6 - 70.4 | Logo | D major hit at **65.6**, short ring. The comic reply (D A G F#, glockenspiel + pizzicato) at 67.2, its button at 68.4. Decay; silent from 70.35 |

## Social cut

| Bars | Time (s) | What plays |
|---|---|---|
| 1-5 | 0.0 - 8.0 | The hook, note for note the Steam hook (correlation of the two files over 0-8 s: 1.000) |
| 6-7 | 8.0 - 11.2 | Town: clarinet plays the motif, a short muted trumpet reply |
| 8-9 | 11.2 - 14.4 | Reward: signature at **11.2** (light) and **12.8** (medium) |
| 10-11 | 14.4 - 16.8 | Summon signature at **14.4** (heavy), a conga build to 16.8 |
| 11-13 | 16.8 - 19.6 | Office: clock + organ chord at 16.8; the D.N.A. head (three notes) on harpsichord from **18.4**; stop at **19.6** |
| 13-15 | 19.6 - 24.0 | Silence in all stems 19.645 - 20.798 (the stamp lands at 20.0). Clock alone from 20.8 (one soft bass note at 20.8 and 22.4), empty beat before 24.0 |
| 16 | 24.0 - 25.6 | Attack: one bar of the motif, tutti |
| 17-19 | 25.6 - 30.4 | Logo hit at **25.6**, reply at 27.2, button at 28.4, decay, silent from 30.35 |

## Game themes used

- **Crossroads motif / `MUS-TITLE`** (D A G F E A and its answer): hook, town clarinet, the two-note signature (its rising fifth),
  the attack, the logo reply (resolved, as V2's end tag, down a tone in D).
- **Gainlands motif** (`tools/music/lib/rock.py: MOTIF`), without guitars: Beefcake.
- **`BUFFET_THEME`** bars 1-4: Gourmand. **`DUMP_JIG_1`** (first 8 bars of 6/8 as four bars of triplets): Refusemancer.
- **D.N.A. theme head** (G C Eb D) and the clock woodblocks: Necrocrat.
- Toolkit: `tools/music/lib` (Song -> MIDI -> FluidSynth + FluidR3_GM, the hall reverb, loudness and limiter code). No outside samples.

## Measured (`python trailer/music/verify_v4.py`, all checks pass)

| | Steam | Social |
|---|---|---|
| Length, all four files | 3,379,200 samples | 1,459,200 samples |
| Score loudness / true peak (WAV) | -18.5 LUFS / -6.4 dBTP | -18.5 LUFS / -6.6 dBTP |
| Score OGG | -18.5 LUFS / -6.2 dBTP | -18.5 LUFS / -6.2 dBTP |
| Stems LUFS (melody / rhythm / clock) | -20.1 / -22.0 / -35.7 | -19.3 / -22.1 / -34.8 |
| Stems true peak (melody / rhythm / clock) | -4.0 / -6.1 / -16.2 | -6.3 / -6.6 / -15.8 |
| Break RMS, every stem | -140 dB (digital zero) | -140 dB (digital zero) |
| Clock re-entry | 48.0 s, -0.9 ms | 20.8 s, -0.9 ms |
| Hole 6.4 - 6.5 s | -87.5 dBFS, 67 dB under the bar before | the same |
| Last 0.05 s | digital zero | digital zero |

Onsets in the rhythm stem (ms after the landmark; a drum's rise reads 0 to +6 ms when it is placed exactly):
Steam: start 0.0 +3.6, pick 17.6 +9.9, deck 20.0 +3.4, summon 21.6 -0.8, Beefcake 24.0 -5.7, Gourmand 30.4 +3.4, Refusemancer 36.8
+3.2, office 43.2 +3.2, draft 51.2 +3.3, band back 57.6 +3.0, attack 60.8 +3.2, logo 65.6 +1.0.
Social: start +3.6, pick 11.2 +3.7, deck 12.8 +3.8, summon 14.4 -1.0, office 16.8 +0.1, attack 24.0 +3.1, logo 25.6 +1.0.

## Re-render

Python 3.12 with numpy, scipy, mido; ffmpeg on PATH; FluidSynth + FluidR3_GM in `C:\Dev\music_tools`. Nothing starts Godot.

```
cd /c/Dev/Deckbuilder-rpg
PY="$LOCALAPPDATA/Programs/Python/Python312/python.exe"
"$PY" trailer/music/trailer_v4.py            # both cuts, about 40 s; add "steam" or "social" for one; V4_DEBUG=1 lists limiter work
"$PY" trailer/music/verify_v4.py             # measures, writes out/v4/V4-checks.json, exits 1 if a check fails
```

Loudness target and peak limit: `TARGET_LUFS`, `PEAK_MAX` at the top of `trailer_v4.py`. Landmark times: `compose()`.

## Deviations and known weaknesses

- Delivered at **-18.5 LUFS**, not -18.0: the music is percussive and sparse, so its peaks sit high over its average. To hold the
  -6 dBTP limit, one look-ahead gain curve (computed on the sum, applied to all three stems alike) takes up to 5.7 dB off single
  hits (logo 65.6, attack 60.8 and 62.4, summon 21.6; social 24.0, 25.6, 28.4). It works on isolated transients only (5 ms
  look-ahead, 120 ms release), but those hits are slightly rounded; the final master may want them pushed again.
- The melody stem alone peaks at -4.0 dBTP on the Steam cut (the sum is -6.4).
- Unheard. FluidR3's muted trumpet, trumpet and bassoon are the most exposed timbres; the tutti trumpet is kept short and quiet.
- Social: the office organ chord enters at 16.8 while the conga build ends there, and the D.N.A. head has room for three notes only.
- The "pick" accent at 17.6 reads +9.9 ms (soft timpani attack); inside one frame.
- The clock is a General MIDI woodblock, not a recorded clock. The break is a 33 ms fade, not a natural release.
- No listening test, no test against picture or the stamp sound.

# Trailer v2 music

Two candidate scores for trailer v2, each as a 75.2 s cut and a 30.4 s teaser cut, all on one grid:
**150 BPM, 4/4, beat offset 0** (a beat = 0.400 s = 24 frames at 60 fps, a bar = 1.600 s; time 0 of every file is bar 1 beat 1).

Nobody has heard these files yet. They were written and checked by measurement only (no listening was possible in the session
that made them), so listen before you choose.

## The files (`trailer/music/out/`)

| File | What it is | Length | Loudness (WAV) |
|---|---|---|---|
| `TRAILER-V2-A.wav` / `.ogg` | Option A: a new cue composed for the trailer from the game's themes | 75.200 s | -13.0 LUFS, -1.8 dBTP |
| `TRAILER-V2-A-TEASER.wav` / `.ogg` | Option A, 30 s cut (rendered from the same score, not an audio edit) | 30.400 s | -13.0 LUFS, -1.8 dBTP |
| `TRAILER-V2-B.wav` / `.ogg` | Option B: `MUS-BEEF-DUN-BATTLE` cut to the same landmarks | 75.200 s | -13.0 LUFS, -1.8 dBTP |
| `TRAILER-V2-B-TEASER.wav` / `.ogg` | Option B, 30 s cut | 30.400 s | -13.0 LUFS, -1.8 dBTP |

WAV = 24-bit PCM, 48 kHz stereo. OGG = Vorbis q7, 48 kHz stereo (-13.1 to -13.2 LUFS, -1.1 to -1.5 dBTP after encoding).
`_full_*.mid` / `_teaser_*.mid` are option A's three stems as MIDI (orchestra, band, guitars).

Other files here: `cues.json` (the cue sheet and every measured check), `audition.md` (Task 1: all 126 game tracks measured and
ranked), `trailer_v2.py` (option A's score and renderer), `build_option_b.py` (option B's edit), `verify.py` (the checks),
`audition.py` + `audition.json` (the audition), `analysis.py` (shared measurements).

## Landmarks (both options)

| | 75 s cut | 30 s teaser |
|---|---|---|
| First hit | 0.0 | 0.0 |
| Stop dead | 46.4 | 17.6 |
| Silence (digital zero) | 46.55 - 48.0 | 17.75 - 19.2 |
| Rubber stamp goes at | 47.2 | 18.4 |
| Re-entry | 48.0 | 19.2 |
| Final hit | 70.4 | 25.6 |
| Ring-out ends, last 0.2 s silent | 75.0 / 75.2 | 30.2 / 30.4 |

### Option A, 75 s

| Bars | Time (s) | Section | What plays |
|---|---|---|---|
| 1-6 | 0.0 - 9.6 | Hook | Hit on the first sample, then the Crossroads tune (trumpets, horns, violins) over a galloping kit. Accents at 3.2 and 6.4 |
| 7-14 | 9.6 - 22.4 | Adventure | The town tune's B strain in flute + clarinet over an oom-pah bass and a light kit |
| 15-22 | 22.4 - 35.2 | Build | Drops to a pulse, the motif's head is tossed between instruments, layers stack; lift at 28.8; snare build, riser and tom fill from 32.0 |
| 23-24 | 35.2 - 38.4 | Gourmands | Buffet showtune, F major: muted trumpet, clarinet, xylophone, tuba, four on the floor |
| 25-26 | 38.4 - 41.6 | Beefcakes | Gainlands motif, E minor: amp-sim guitars, double kick, saw lead |
| 27-28 | 41.6 - 44.8 | Refusemancers | Dump jig, E Dorian, as triplets: fiddle, flute, strummed nylon guitar, tambourine |
| 29 | 44.8 - 46.4 | Necrocrats | D.N.A. theme head, C minor: organ, harpsichord, choir, bell, ticking woodblocks; ends on an unanswered dominant |
| 30 | 46.4 - 48.0 | (hole) | Silence from 46.55; the stamp at 47.2 answers the question |
| 31-36 | 48.0 - 57.6 | Finale | The tune in full, D minor, full kit, held guitars; accents at 51.2 and 54.4 |
| 37-42 | 57.6 - 67.2 | Finale lift | Up a tone to E minor, all four Paths' colours join (guitars, fiddle, organ, claps); accents at 60.8 and 64.0 |
| 43-44 | 67.2 - 70.4 | Run-up | bVI - bVII - V, snare into 32nds, brass triplets, string rip, riser |
| 45-47 | 70.4 - 75.2 | End card | E major hit and held chord; a small tag in glockenspiel + pizzicato from 72.8; a last soft button at 73.6 |

Teaser: Hook 0.0 - 6.4 (accent 3.2), Gourmands 6.4, Beefcakes 9.6, Refusemancers 12.8, Necrocrats 16.0, stop 17.6,
Finale 19.2 (the E minor lift, 2 bars, then the run-up from 22.4), final hit 25.6, tag 28.0, button 28.8.

### Option B, 75 s (source times in `MUS-BEEF-DUN-BATTLE.ogg`)

| Time (s) | Section | Source |
|---|---|---|
| 0.0 - 9.6 | Hook: riff hammered (lead guitar enters with the motif at 6.4) | 6.4 - 16.0 |
| 9.6 - 22.4 | Adventure: drop 1 | 32.0 - 44.8 |
| 22.4 - 28.8 | Build: second half of the half-time breakdown | 64.0 - 70.4 |
| 28.8 - 35.2 | Build: build 2 (snare roll, riser) | 70.4 - 76.8 |
| 35.2 - 46.4 | Four Paths: drop 2 (crashes at 35.2 and 41.6) | 76.8 - 88.0 |
| 48.0 - 70.4 | Finale: drop 3 complete (crashes at 48.0, 54.4, 60.8, 67.2) | 121.6 - 144.0 |
| 70.4 - 75.2 | Final hit: drop 3's first downbeat frozen into a hall tail | 121.6 |

No time-stretch: the source is exactly 150 BPM and starts on its downbeat, so every section has beat offset 0. Two joins (9.6 and
22.4), each a 10 ms equal-power crossfade that ends 2 ms before the bar line; 22.4 - 46.4 is one uncut stretch of the source.
Teaser: riff 0.0 - 6.4, drop 2 6.4 - 17.6, drop 3's first four bars 19.2 - 25.6, final hit 25.6.

## Which game themes are where (option A)

- **Crossroads motif / the `MUS-TITLE` tune** (D A G F E A, then its answer and climbing cadence): the Hook (bars 1-6) and the
  Finale (bars 31-36 in D minor, 37-42 in E minor). The run-up and the final tag are built from its head.
- **`MUS-TOWN` / `MUS-TOWN-BATTLE` B strain** (v1's own track): the Adventure melody and chords, note for note.
- **The motif head tossed between sections** (`MUS-TOWN-BATTLE` section C): the Build.
- **Gourmands**: `BUFFET_THEME` (lib/zones.py), first two bars, over the Buffet's four-on-the-floor.
- **Beefcakes**: the Gainlands rock motif and gallop chug (lib/rock.py), guitars through the game's amp sim.
- **Refusemancers**: `DUMP_JIG_1`, first four bars of 6/8 laid as two bars of triplets (as `MUS-PRIMM-02` does).
- **Necrocrats**: `DNA_THEME`, first four notes, one to a beat, with the D.N.A. clock woodblocks.
- Instruments, seating, hall reverb, amp sim, noise risers, loudness and limiter code are the game toolkit's (`tools/music/lib`).
  New for the trailer: three stems mixed together (orchestra kit + rock kit in one piece), a sine sub-drop under the big hits, a
  short dip just before three hits, soft bus saturation.

## Checks (all pass, WAV and OGG; numbers in `cues.json`)

- Onset at 0.0: attack starts 1-2 ms into the file.
- Option A accents at the listed times: 0-5 ms late (3.2 s measures 3-11 ms depending on the detector).
- Hole: digital silence (RMS -140 dBFS in the WAV; OGG peak under -86 dBFS). Tail after the stop: 110 ms.
- Re-entry and final hit: within 3 ms.
- True peak: -1.8 dBTP (WAV), -1.1 to -1.5 dBTP (OGG). Length: 3,609,600 and 1,459,200 samples exactly.
- Option B's first hit and final hit start within 2 ms, but their cymbal takes about 22 ms to bloom, so the high-frequency
  detector reads 22 ms there; the full-band detector is the one that passes.

Against v1's music (`MUS-TOWN-BATTLE` from 7.27 s), option A 75 s:

| | Onsets per second | Spectral flux (loudness-matched) | Short-term loudness, loudness-matched | As delivered |
|---|---|---|---|---|
| Hook 0 - 9.6 s | 3.96 vs 1.04 (x3.8) | x2.1 | -1.3 LU | +5.7 LU |
| Finale 48 - 70.4 s | 4.91 vs 1.65 (x3.0) | x2.9 | +2.8 LU | +9.8 LU |
| Whole | 4.04 vs 1.54 (x2.6) | x1.9 | 0 (matched) | +7.0 LU |

The hook is quieter than v1 once the two are loudness-matched because A saves its level for the finale (hook about -14 LUFS,
finale about -10.7, final hit bar -7.8); its drive comes from density, not level. Option B: hook x3.4 onsets and x2.0 flux,
finale x2.4 onsets, x2.3 flux and +1.4 LU.

## Re-render

Needs Python 3.12 with numpy, scipy, mido; ffmpeg on PATH; FluidSynth + FluidR3_GM in `C:\Dev\music_tools` (the game toolkit's
paths, `WP_MUSIC_TOOLS` overrides). Nothing starts Godot.

```
cd /c/Dev/Deckbuilder-rpg
PY="$LOCALAPPDATA/Programs/Python/Python312/python.exe"
"$PY" trailer/music/trailer_v2.py            # option A, both cuts (about 50 s); add "full" or "teaser" for one
"$PY" trailer/music/build_option_b.py        # option B, both cuts, from assets/audio/music/MUS-BEEF-DUN-BATTLE.ogg
"$PY" trailer/music/verify.py                # measures all four, rewrites cues.json, exits 1 if a check fails
"$PY" trailer/music/audition.py              # re-measures all game tracks (3 min); --from-json only rewrites audition.md
```

Mix levels are the `lv` dict in `trailer_v2.py: render()`; loudness target and ceiling are `TARGET_LUFS` / `CEILING` at the top.
The files are not wired into any edit: `trailer/edits/*.json` still points at `MUS-TOWN-BATTLE`.

## Opinion: A is the stronger option

A was written to the picture: every landmark has its own musical event, the four Paths each get their own sound for two bars,
the stop is an unanswered question that the stamp resolves, and the finale is the game's main theme with a key lift. It has
real dynamics (loudness range 8.5 LU) and the highest energy where it matters. B is exciting from the first bar and is real
game music with no synthetic joins to worry about, but it is one colour (Beefcake hard rock) for a game about four Paths, it
is a wall of sound (range 4 LU), its finale is barely louder than its second section, and nothing in it marks the Gourmand,
Refusemancer or Necrocrat cuts. B is the safe fallback if A sounds too synthetic.

## Known weaknesses

Option A
- Unheard. FluidR3 brass and 16th-note strings at 150 BPM may sound mechanical, and the General MIDI guitars are the weakest
  timbre; if they grate, lower `gtr` in `lv`.
- The finale lift at 57.6 s is only about +1 LU; the key change, gallop guitars and tambourine carry it more than level does.
- The Adventure section sits about 4 LU under the hook. That is intended contrast, but it may read as a dip under fast cuts.
- The Necrocrat colour is one bar, in 4/4 rather than the D.N.A. waltz; the jig is squeezed into triplets at 7.5 notes a second.
- The stop is a 90 ms choke, not a natural release. The sub-drops and risers are synthesised, not samples.
- The end tag resolves the motif (E B A G# E). The score bible keeps the resolved motif for FREED tracks; change `tag` in
  `end_card()` if that rule should hold for the trailer too.
- OGG true peak is -1.1 dBTP on the 75 s cut: inside the limit, with little room.

Option B
- No accents at 38.4 or 44.8, and the 41.6 crash is the only Path cut it marks after 35.2.
- The final hit is a frozen downbeat with a generated hall tail, since the track is a loop with no ending.
- The opening is the riff at its normal level (first 50 ms at -15 dBFS against A's -8), so it starts strongly but not with a bang.
- The second join (22.4 s) goes from a full drop straight into the half-time breakdown: clean on the grid, abrupt in feel.

## Not done

- No listening test, and no test against the picture or the stamp sound effect.
- Option B was built from the one top-ranked track only. `MUS-PANDA-BATTLE` (146 BPM, orchestral, closer in tone) would need a
  2.7 % stretch and was not cut.

"""Task 1: measure every game track and rank the candidates for an upbeat 75 s trailer. Writes audition.md + audition.json.
    python trailer/music/audition.py               measure all tracks (about 3 minutes), then write the report
    python trailer/music/audition.py --from-json   only rewrite audition.md from audition.json

Measured per track (ffmpeg decode -> numpy/scipy, see analysis.py):
  bpm        autocorrelation of the spectral-flux onset envelope, pulse searched in 95-190 BPM (so a slow track reports its double, and
             a 6/8 track a 2:3 relative of its dotted-quarter tempo); "score" is the tempo written in the track's score
  onsets/s   peak-picked onsets per second (rhythmic density)
  flux       mean spectral flux (how much the sound changes per 10 ms: drive / busyness). All tracks sit at -20 LUFS, so it is comparable
  hi         4-12 kHz band level relative to the whole (brightness: cymbals, hats, guitars)
  pulse      strength of the beat (autocorrelation at the tempo and its multiples)
  best 75 s  the loudest 75 s window (mean short-term loudness) and where it starts
  energy     0.30 z(onsets/s) + 0.30 z(flux) + 0.15 z(hi) + 0.15 z(pulse) + 0.10 z(best 75 s)
  fit        energy - 0.04 per BPM away from 150 - 0.75 if outside 138-162 (more than 8 % stretch) - 1.0 if not in 4/4
"""
import glob
import sys
import json
import os

import numpy as np

import analysis as A

def analyse():
    music = os.path.join(A.REPO, 'assets', 'audio', 'music')
    reports = os.path.join(A.REPO, 'tools', 'music', 'reports')
    rows = []
    for path in sorted(glob.glob(os.path.join(music, 'MUS-*.ogg'))):
        id = os.path.basename(path)[:-4]
        x = A.decode(path)
        f = A.features(x)
        rep = {}
        rp = os.path.join(reports, id + '.json')
        if os.path.exists(rp):
            rep = json.load(open(rp, encoding='utf-8'))
        # best 75 s window: the highest mean short-term loudness over any 75 s span (where a trailer would be cut from)
        st_t, st = f.pop('st_t'), f.pop('st')
        n75 = int(75 / 0.5)
        if len(st) > n75:
            c = np.concatenate([[0], np.cumsum(st)])
            m = (c[n75:] - c[:-n75]) / n75
            k = int(np.argmax(m))
            f['best75_start'], f['best75_st'] = float(st_t[k]), float(m[k])
        else:
            f['best75_start'], f['best75_st'] = 0.0, float(st.mean())
        f.update(id=id, score_bpm=rep.get('bpm'), meter=rep.get('meter'), key=rep.get('key'), profile=rep.get('profile'),
                 sections=' / '.join(f"{s['section']} {s['start_s']:.0f}s" for s in rep.get('sections', [])))
        rows.append(f)
        print(f"{id:26s} bpm {f['bpm']:6.2f} (score {f['score_bpm']}) on/s {f['onsets_per_s']:.2f} flux {f['flux']:.1f} cen {f['centroid']:.0f} "
              f"low {f['low_db']:.1f} hi {f['high_db']:.1f} st90 {f['st_p90']:.1f} st10 {f['st_p10']:.1f}", flush=True)
    json.dump(rows, open(os.path.join(A.HERE, 'audition.json'), 'w'), indent=1)


TOP5 = [
    ('MUS-BEEF-DUN-BATTLE', 'Exactly 150 BPM in 4/4, so it drops on the trailer grid with no stretch. The most sustained drive of the tracks that '
     'fit (16th double kick, amp-sim guitars, bright top end), and three build -> drop arcs that map onto Build -> Four Paths and '
     'stop -> Finale. The Crossroads motif is its lead tune. Weak point: one colour (hard rock, E minor), a wall of sound. USED FOR OPTION B.'),
    ('MUS-PANDA-BATTLE', '146 BPM (+2.7 % to reach 150). An orchestral reel in D Dorian (the home key): the closest in tone to a funny fantasy '
     'adventure, 4.8 onsets/s throughout, and a real tutti (85-112 s, about 4 LU louder). Less punch and top end than the rock set.'),
    ('MUS-MINIGAME-REF', 'Exactly 150 BPM, A major, 48 bars = 76.8 s: the brightest and most cheerful tune here (flute and fiddle reel, '
     'the steadiest pulse of all). Too light to carry a finale: no bass weight, no climax (1.8 LU between its quiet and loud parts).'),
    ('MUS-LAB-EXP', 'Exactly 150 BPM with two clean drops (64 s, 115 s) and, by the numbers, more energy than anything else at this tempo. '
     'Cold laboratory techno in A minor with a dark spectrum: exciting, but the wrong tone for this trailer.'),
    ('MUS-REF-BATTLE', '144 BPM (+4.2 %). The Refusemancer reel in A Dorian: nimble, folk-coloured, with a strong tutti at 87 s. '
     'A lighter cousin of MUS-PANDA-BATTLE; quieter low end.'),
]
PASSED = ('Ranked high by numbers alone but passed over: MUS-SIPHON-BOSS (170 BPM, by far the busiest track, but a dark C minor boss cue and '
          '13 % too fast), MUS-LAB-BATTLE (160 BPM, the same cold techno as MUS-LAB-EXP), MUS-SHUFFLE-BATTLE / -BOSS (172 / 184 BPM casino '
          'synth, too fast to stretch), MUS-SWOLY-BATTLE and MUS-BEEF-BATTLE (146 / 140 BPM rock: the same family as the winner, but need '
          'stretching). The arena tracks (MUS-ARENA-BATTLE 140, MUS-ARENA-ELITE 148) are the right mood, but measure calm: 1.5-1.7 onsets/s, '
          'about the same as v1.')


def report(rows):
    def z(k):
        v = np.array([r[k] for r in rows], float)
        return (v - np.nanmean(v)) / np.nanstd(v)
    zs = {k: z(k) for k in ('onsets_per_s', 'flux', 'high_db', 'pulse', 'best75_st')}
    for i, r in enumerate(rows):
        r['energy'] = float(0.3 * zs['onsets_per_s'][i] + 0.3 * zs['flux'][i] + 0.15 * zs['high_db'][i] + 0.15 * zs['pulse'][i] + 0.1 * zs['best75_st'][i])
        b = r['score_bpm'] or r['bpm']
        r['fit'] = r['energy'] - 0.04 * abs(b - 150) - (0 if r['meter'] == '4/4' else 1.0) - (0 if 138 <= b <= 162 else 0.75)
    by = {r['id']: r for r in rows}
    v1 = by['MUS-TOWN-BATTLE']
    L = ['# Trailer v2 music audition', '',
         'Every `assets/audio/music/MUS-*.ogg` measured with `trailer/music/audition.py` (how each number is made is in that file\'s header). '
         'All tracks are mastered to -20 LUFS, so the energy numbers compare the music, not the level.', '',
         f"For reference, v1's track MUS-TOWN-BATTLE: {v1['bpm']:.0f} BPM, {v1['onsets_per_s']:.2f} onsets/s, flux {v1['flux']:.1f}, "
         f"energy {v1['energy']:+.2f}, fit {v1['fit']:+.2f} (rank {sorted(rows, key=lambda r: -r['fit']).index(v1) + 1} of {len(rows)} by fit).", '',
         '## The five best candidates for an upbeat 75-second trailer', '',
         'Ranked by what suits this trailer: the measured fit first, then tone (adventure with a wink, not grim or cold). The fit column shows where I overrode the numbers (MUS-LAB-EXP measures highest but is fourth).', '',
         '| # | Track | BPM measured (score) | Meter, key | Onsets/s | Flux | Hi dB | Energy | Fit | Why |', '|---|---|---|---|---|---|---|---|---|---|']
    for n, (id, why) in enumerate(TOP5, 1):
        r = by[id]
        L.append(f"| {n} | {id} | {r['bpm']:.2f} ({r['score_bpm']}) | {r['meter']}, {r['key']} | {r['onsets_per_s']:.2f} | {r['flux']:.1f} | "
                 f"{r['high_db']:.1f} | {r['energy']:+.2f} | {r['fit']:+.2f} | {why} |")
    L += ['', PASSED, '', '## All analysed tracks (sorted by fit)', '',
          '| Track | BPM measured | BPM score | Meter | Key | Style | Onsets/s | Flux | Centroid Hz | Low dB | Hi dB | Pulse | Best 75 s (LUFS @ start s) '
          '| Short-term range LU | Energy | Fit | Shape (section starts) |', '|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|']
    for r in sorted(rows, key=lambda r: -r['fit']):
        L.append(f"| {r['id']} | {r['bpm']:.2f} | {r['score_bpm']} | {r['meter']} | {r['key']} | {r['profile']} | {r['onsets_per_s']:.2f} | {r['flux']:.1f} | "
                 f"{r['centroid']:.0f} | {r['low_db']:.1f} | {r['high_db']:.1f} | {r['pulse']:.2f} | {r['best75_st']:.1f} @ {r['best75_start']:.0f} | "
                 f"{r['st_p90'] - r['st_p10']:.1f} | {r['energy']:+.2f} | {r['fit']:+.2f} | {r['sections']} |")
    open(os.path.join(A.HERE, 'audition.md'), 'w', encoding='utf-8').write('\n'.join(L) + '\n')
    print('wrote audition.md,', len(rows), 'tracks')


if __name__ == '__main__':
    if '--from-json' not in sys.argv:
        analyse()
    report(json.load(open(os.path.join(A.HERE, 'audition.json'))))

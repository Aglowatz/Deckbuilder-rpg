"""TRAILER V5 score ("Welcome to Pathordia"): one upbeat arrangement of the game's main theme (the Crossroads motif, MUS-TITLE) for
the V5 Steam trailer (56 bars, 89.6 s) and the social cut (19 bars, 30.4 s). 150 BPM, 4/4, a beat = 0.4 s = 24 frames, a bar =
1.6 s = 96 frames, time 0 = bar 1 beat 1. Bars in this file count from 0.

    python trailer/music/trailer_v5.py            both cuts
    python trailer/music/trailer_v5.py steam      only the 89.6 s score
    python trailer/music/trailer_v5.py social     only the 30.4 s score

Direction: docs/trailer/v5_brief.md ("Sound") and docs/prompts/fable_jan01_trailer_v5.md (Step 4). A steady dance pulse (kick,
clap, 8th-note plucked bass, hats) runs under nearly everything; the tunes are the game's own. Short, punchy instruments only:
plucked bass, room kit and hand drums, pizzicato, marimba / xylophone / glockenspiel, woodwinds, mandolin and nylon guitar,
harpsichord / organ / a bell for the office. No brass and no bowed strings anywhere (verify_v5.py checks the instrument list).
The Necrocrat section stops dead for "File..."; the rubber stamp is the sound design's and lands in the silence.

Stems (rendered separately, summed): melody (pitched lines and chords), rhythm (bass, kit, hand drums, timpani, taiko) and clock
(the office woodblock). Written to trailer/music/out/v5/ as V5-<CUT>-score|melody|rhythm|clock.wav (24-bit, 48 kHz) and
V5-<CUT>-score.ogg. Delivered un-mastered: about -18.5 LUFS, true peak under -6 dBFS; the final mix adds the game's sounds.
"""
import json
import os
import subprocess
import sys
import tempfile

import numpy as np
import scipy.io.wavfile as wf
import scipy.signal as ss

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(REPO, 'tools', 'music'))
from lib import m, p, voice, bass_note, transpose  # noqa: E402
from lib import Song  # noqa: E402
from lib import render as R  # noqa: E402
from lib import rock  # noqa: E402
from lib.zones import BUFFET_THEME, DUMP_JIG_1  # noqa: E402

SR = R.SR
BPM = 150
BEAT = 60.0 / BPM
OUT = os.path.join(HERE, 'out', 'v5')
TARGET_LUFS = -18.5
PEAK_MAX = -6.3

# ---------------------------------------------------------------- the tunes (the game's)
MOT = m('D4:1 A4:.5 G4:.5 F4:1.5 E4:.5 | A4:3 C5:.5 D5:.5')            # the Crossroads motif (MUS-TITLE bars 1-2): D A G F E A
ANS = m('E5:1.5 D5:.5 C5:1 A4:1 | Bb4:1 A4:.5 G4:.5 A4:2')             # its answer
MOT_FULL = MOT[:5] + m('A4:2 C5:.5 D5:.5 E5:.5 F5:.5') + m('G5:1 F5:.5 E5:.5 A5:1 C#6:1')   # the motif carried up to the dominant
MOT_MAJ = m('F4:1 C5:.5 Bb4:.5 A4:1.5 G4:.5 | C5:2 r:.5 A4:.5 C5:.5 F5:.5')                  # the motif in F major (the collection)
MAJ_ANS = m('G5:1.5 F5:.5 E5:1 C5:1 | D5:1 C5:.5 Bb4:.5 C5:1 E5:1')
DNA_HEAD = m('G4:1 C5:1 Eb5:1 D5:1')                                    # the D.N.A. theme, first four notes
JIG4 = [(n, d * 2 / 3) for n, d in DUMP_JIG_1[:48]]                     # the Dump jig, 8 bars of 6/8 as four bars of triplets
BEEF = transpose(rock.MOTIF[:6], -12)                                   # the Gainlands motif (E B A G F# B), an octave down

# General MIDI percussion (room kit)
KICK, RIM, SNARE, HAT, OHAT, LTOM, MTOM, HTOM = 36, 37, 38, 42, 46, 43, 47, 50
CONGA_LO, CONGA_HI, CONGA_MUTE, BONGO_LO, BONGO_HI = 64, 63, 62, 61, 60
TAMB, SHAKER, CLAVES, TRI, CRASH, SPLASH, RIDE_BELL, CLAP, COWBELL = 54, 70, 75, 81, 49, 55, 53, 39, 56

MELODY = (('fl', 'flute', 48, 70, 100), ('picc', 'piccolo', 40, 70, 84), ('cl', 'clarinet', 74, 65, 104), ('ob', 'oboe', 58, 65, 90),
          ('bsn', 'bassoon', 80, 55, 104), ('pizz', 'pizz', 44, 60, 112), ('pizzlo', 'pizz', 84, 55, 112),
          ('mar', 'marimba', 70, 50, 112), ('xylo', 'xylophone', 50, 55, 96), ('glock', 'glock', 44, 80, 82),
          ('hpsi', 'harpsichord', 46, 60, 106))
MELODY2 = (('organ', 'organ', 60, 80, 88), ('mand', 'mandolin', 38, 50, 114), ('nylon', 'nylon', 84, 45, 108),
           ('cel', 'celesta', 52, 80, 88), ('bell', 'church_bell', 64, 95, 84), ('banjo', 'banjo', 30, 45, 96))
RHYTHM = (('kit', 'room_kit', 64, 40, 116), ('bass', 'ac_bass', 64, 20, 122), ('timp', 'timpani', 64, 60, 106),
          ('taiko', 'taiko', 64, 50, 108))
FORBIDDEN = ('trumpet', 'trombone', 'tuba', 'muted_tpt', 'horn', 'brass', 'synth_brass', 'synth_brass2', 'strings', 'slow_strings',
             'orch_pad', 'synth_strings', 'synth_strings2', 'violin', 'slow_violin', 'viola', 'cello', 'contrabass', 'tremolo')


class Stems:
    def __init__(self, bars, seed):
        self.bars = bars
        me = self.m = Song('melody', BPM, bars, seed=seed, jitter=0.006)
        for name, inst, pan, rev, vol in MELODY:
            me.channel(name, inst, pan=pan, reverb=rev, vol=vol)
        ex = self.x = Song('melody2', BPM, bars, seed=seed + 3, jitter=0.006)
        for name, inst, pan, rev, vol in MELODY2:
            ex.channel(name, inst, pan=pan, reverb=rev, vol=vol)
        r = self.r = Song('rhythm', BPM, bars, seed=seed + 1, jitter=0.003)
        for name, inst, pan, rev, vol in RHYTHM:
            r.channel(name, inst, pan=pan, reverb=rev, vol=vol)
        r.stack_drums = True
        c = self.c = Song('clock', BPM, bars, seed=seed + 2, jitter=0.0)
        c.channel('tick', 'woodblock', pan=58, reverb=50, vol=110)
        self.silences = []    # (from beat, to beat): digital silence in every stem
        self.marks = {}       # cue name -> beat

    def song(self, ch):
        return self.x if ch in self.x.ch else self.m


def mel(S, ch, bar, line, vel, **kw):
    S.song(ch).line(ch, bar, line, vel, **kw)


def mnote(S, ch, t, dur, pitch, vel, human=True):
    S.song(ch).note(ch, t, dur, p(pitch), max(1, min(127, int(vel))), human=human)


def mchord(S, ch, t, dur, notes, vel, **kw):
    S.song(ch).chord(ch, t, dur, notes, max(1, min(127, int(vel))), **kw)


def drum(S, t, note, vel, dur=.2):
    S.r.note('kit', t, dur, note, max(1, min(127, int(vel))), human=False)


def bass(S, t, dur, pitch, vel, human=True):
    S.r.note('bass', t, dur, p(pitch), max(1, min(127, int(vel))), human=human)


def tick(S, t, strong, vel=96):
    S.c.note('tick', t, .12, p('E5') if strong else p('B4'), vel if strong else vel - 16, human=False)


def accent(S, name, t, weight=1.0, root='D2', crash=True):
    """An unhumanised accent exactly on a landmark (a cut point): kick + timpani, a crash or splash, taiko and floor tom when heavy."""
    S.marks[name] = t
    v = lambda x: max(1, min(127, int(x * weight)))  # noqa: E731
    S.r.note('timp', t, 1.0, p(root), v(74), human=False)
    drum(S, t, KICK, v(104))
    if crash:
        drum(S, t, CRASH if weight >= 0.8 else SPLASH, v(76), 2)
    if weight >= 0.9:
        S.r.note('taiko', t, .8, p('C3'), v(66), human=False)


def groove(S, t, sym, vel=100, beats=4, kick=(0, 1.5, 2, 3.5), back=(1, 3), hat=2, clap=True, octave=True, snare=True, bass_on=True, ghost=False):
    """The dance pulse for `beats` beats from t: kick, a snare + clap backbeat, 8th or 16th hats, plucked bass in 8ths that jumps
    the octave on the last 8th of each half bar."""
    r = bass_note(sym, 'E1') + 12
    for b in kick:
        if b < beats:
            drum(S, t + b, KICK, vel + (6 if b in (0, 2) else -8))
    for b in back:
        if b < beats:
            if snare:
                drum(S, t + b, SNARE, vel - 6)
            if clap:
                drum(S, t + b, CLAP, vel - 22)
            if ghost and snare and b + .75 < beats:                       # a ghost note after the backbeat: the kit breathes
                drum(S, t + b + .75, SNARE, vel - 58)
    n = int(beats * hat)
    for k in range(n):
        pos = k / hat
        strong = abs(pos - round(pos)) < 1e-6
        drum(S, t + pos, OHAT if (hat == 2 and k % 8 == 7) else HAT, vel - 46 + (12 if strong else 0) + (4 if k % 2 == 0 else 0))
    if bass_on:
        for k in range(int(beats * 2)):
            up = 12 if (octave and k % 4 == 3) else (7 if (octave and k % 8 == 5) else 0)
            bass(S, t + k * .5, .38, r + up, vel - 4 + (8 if k % 2 == 0 else -6))


def comp(S, t, sym, vel=70, beats=4, ch='pizz', low='F3', pattern=(.5, 1.5, 2.5, 3.5)):
    """Short chords on the off-beats."""
    tn = voice(sym, low, 3)
    for b in pattern:
        if b < beats:
            mchord(S, ch, t + b, .22, tn, vel + (6 if int(b * 2) % 4 == 3 else 0))


def fill(S, t, beats=1.0, v0=70, v1=108, toms=True):
    """A 16th-note fill of `beats` beats ENDING at t (snare into toms)."""
    n = int(beats * 4)
    for k in range(n):
        f = k / max(1, n - 1)
        note = SNARE if (not toms or k < n // 2) else (HTOM if k < 3 * n // 4 else LTOM)
        drum(S, t - beats + k * .25, note, v0 + (v1 - v0) * f)


def pick(S, t, lo, hi, vel=84, heavy=False):
    """A bright two-note 'pick': glockenspiel, celesta and pizzicato (marimba and xylophone when heavy)."""
    for ch, tr, v in (('glock', 12, vel - 18), ('cel', 12, vel - 10), ('pizz', 0, vel + 8)) + ((('mar', 0, vel), ('xylo', 12, vel - 12)) if heavy else ()):
        mnote(S, ch, t, .3, p(lo) + tr, v, human=False)
        mnote(S, ch, t + .5, .7, p(hi) + tr, v + 6)


# ---------------------------------------------------------------- sections (b0 = first bar, 0-based)
def welcome(S, b0, nbars):
    """Steam 5 bars (0-8.0 s), social 3 bars (0-4.8 s): the band from the first sample, the motif at once; an accent on the cut
    to the card battle (1.6 s)."""
    t0 = b0 * 4
    S.marks['start'] = t0
    prog = ['Dm', 'F', 'C', 'Gm A', 'A'] if nbars >= 5 else ['Dm', 'F', 'A']
    for i, spec in enumerate(prog):
        syms = spec.split()
        q = 4.0 / len(syms)
        for j, sym in enumerate(syms):
            t = t0 + i * 4 + j * q
            groove(S, t, sym, 100 + i, beats=q, kick=(0, 1.5, 2, 3.5) if q == 4 else (0, 1.5), hat=4, ghost=True)
            comp(S, t, sym, 68, beats=q, ch='nylon', low='A3')
            comp(S, t, sym, 60, beats=q, ch='pizzlo', low='D3', pattern=(1, 3))
        for k in range(4):
            drum(S, t0 + i * 4 + k + .5, TAMB, 50)
    drum(S, t0, SPLASH, 84, 2)
    accent(S, 'battle_cut', t0 + 4, 0.85, root='F2')                       # 1.6 s: the hard cut to the card battle
    # the motif: marimba + pizzicato + xylophone, flute on top; the answer in clarinet + flute
    for ch, tr, v, lg in (('mar', 12, 104, .6), ('pizz', 12, 96, .5), ('xylo', 12, 70, .45), ('fl', 24, 66, .8), ('mand', 12, 76, .7)):
        mel(S, ch, b0, MOT, v, tr=tr, legato=lg, role='mel' if ch == 'mar' else None)
    last = b0 + nbars - 1
    if nbars >= 5:
        for ch, tr, v, lg in (('cl', 0, 104, .85), ('fl', 12, 76, .85), ('mar', 0, 84, .5), ('glock', 12, 50, .6)):
            mel(S, ch, b0 + 2, ANS, v, tr=tr, legato=lg, role='mel' if ch == 'cl' else None)
        S.marks['world_again'] = t0 + 14                                   # 5.6 s: back to the world
        drum(S, t0 + 14, SPLASH, 70, 1.5)
    # the turnaround bar: a climbing line on the dominant and a fill into the next section
    for ch, tr, v in (('pizz', 12, 96), ('mar', 12, 92), ('cl', 12, 80)):
        mel(S, ch, last, m('A4:.5 C#5:.5 E5:.5 A5:.5 G5:.5 E5:.5 C#5:.5 E5:.5'), v, tr=tr - 12, legato=.5)
    fill(S, (b0 + nbars) * 4, 1.0, 72, 104)
    return b0 + nbars


def story(S, b0):
    """6 bars, 8.0-17.6 s: the storybook colour, the pulse still walking. Clarinet tells the motif over nylon guitar and pizzicato;
    oboe answers; the band lifts at 14.4 s ("Bring the Paths together")."""
    t0 = b0 * 4
    accent(S, 'story', t0, 0.7, root='D2', crash=False)
    prog = ['Dm', 'F', 'C', 'Gm A', 'Dm', 'A']
    for i, spec in enumerate(prog):
        lift = i >= 4
        syms = spec.split()
        q = 4.0 / len(syms)
        for j, sym in enumerate(syms):
            t = t0 + i * 4 + j * q
            if lift:
                groove(S, t, sym, 98, beats=q, kick=(0, 1.5, 2, 3.5) if q == 4 else (0, 1.5))
                comp(S, t, sym, 70, beats=q, ch='pizz', low='A3')
            else:
                groove(S, t, sym, 88, beats=q, kick=(0, 2) if q == 4 else (0,), snare=False, clap=False, octave=False)
                for b in (1, 3):
                    if b < q:
                        drum(S, t + b, RIM, 84)
                        drum(S, t + b, CLAP, 58)
                comp(S, t, sym, 58, beats=q, ch='pizz', low='A3')
            tn = voice(sym, 'A3', 3)
            for k in range(int(q * 2)):                                     # nylon guitar arpeggio in 8ths
                mnote(S, 'nylon', t + k * .5, .4, tn[(k * 2) % 3] + (12 if k % 4 == 3 else 0), 72 + (8 if k % 2 == 0 else 0))
        for k in range(8):
            drum(S, t0 + i * 4 + k * .5, SHAKER, 44 + (10 if k % 2 == 0 else 0))
    mel(S, 'cl', b0, MOT, 104, tr=12, legato=.86, role='mel')
    mel(S, 'bsn', b0, m('D3:1 r:1 A3:1 r:1 | F3:1 r:1 C4:1 r:1'), 76, legato=.6)
    accent(S, 'story_2', t0 + 8, 0.6, root='C2', crash=False)               # 11.2 s
    mel(S, 'ob', b0 + 2, ANS, 108, legato=.86, role='mel')
    mel(S, 'cl', b0 + 2, ANS, 84, tr=-12, legato=.8)
    mel(S, 'mar', b0 + 2, ANS, 84, legato=.5)
    mel(S, 'mar', b0, MOT, 70, tr=12, legato=.5)
    mel(S, 'glock', b0 + 3, m('r:2 A5:.5 C#6:.5 E6:1'), 56, legato=.7)
    accent(S, 'story_lift', t0 + 16, 0.85, root='D2')                       # 14.4 s: the lift
    for ch, tr, v, lg in (('mar', 12, 104, .6), ('pizz', 12, 98, .5), ('fl', 24, 76, .85), ('cl', 12, 92, .85), ('xylo', 24, 60, .4)):
        mel(S, ch, b0 + 4, MOT[:5] + m('A4:1 C5:.5 D5:.5 E5:1 C#5:1'), v, tr=tr, legato=lg)
    return b0 + 6


def choose(S, b0):
    """2 bars, 17.6-20.8 s: anticipation on the dominant: a bass pedal, ticking hats that double up, a rising pizzicato line, one
    bright 'pick' at 19.6 s, a fill into the Paths."""
    t0 = b0 * 4
    accent(S, 'choose', t0, 0.7, root='A1', crash=False)
    for k in range(16):
        bass(S, t0 + k * .5, .35, 'A1', 84 + 2 * k)
    for k in range(8):
        drum(S, t0 + k * .5, HAT, 58 + (10 if k % 2 == 0 else 0))
    for k in range(12):
        drum(S, t0 + 4 + k * .25, HAT, 56 + 2 * k)
    for b in (0, 2, 4, 5, 6):
        drum(S, t0 + b, KICK, 96)
    for b in (1, 3):
        drum(S, t0 + b, RIM, 84)
    for k, nn in enumerate(('A3', 'C#4', 'E4', 'G4', 'A4', 'C#5', 'E5', 'G5')):
        mnote(S, 'pizz', t0 + k * .5, .3, nn, 70 + 4 * k)
        mnote(S, 'mar', t0 + k * .5, .3, nn, 56 + 4 * k)
    mel(S, 'cl', b0, m('r:2 E5:1 G5:1'), 84, legato=.85)
    for k, nn in enumerate(('A4', 'C#5', 'E5', 'G5', 'A5', 'C#6', 'E6', 'G6')):
        mnote(S, 'xylo', t0 + 6 + k * .25, .2, nn, 62 + 5 * k)
        mnote(S, 'mar', t0 + 6 + k * .25, .2, p(nn) - 12, 70 + 5 * k)
    S.marks['pick'] = t0 + 5                                                # 19.6 s: the cursor picks
    pick(S, t0 + 5, 'A4', 'E5', 92, heavy=True)
    drum(S, t0 + 5, CLAVES, 96)
    drum(S, t0 + 5, CLAP, 84)
    fill(S, t0 + 8, 2.0, 60, 112)
    return b0 + 2


def beefcakes(S, b0, nbars):
    """Steam 4 bars (20.8-27.2 s), social 2: E minor, a heavy stomp (kick and floor tom on 1, snare + clap on 3) over driving 8th
    bass; the Gainlands motif low and blunt. Steam: a stop and the big hit at 26.0 s."""
    t0 = b0 * 4
    accent(S, 'beefcakes', t0, 1.0, root='E2')
    roots = ['E2', 'E2', 'C2', 'D2'][:nbars] if nbars == 4 else ['E2', 'D2']
    for i, rt in enumerate(roots):
        t = t0 + i * 4
        hitbar = nbars == 4 and i == 3
        for b in ((0, 1.5, 2.5) if not hitbar else (0, 1)):
            drum(S, t + b, KICK, 112 if b == 0 else 98)
        if not hitbar:
            drum(S, t + 2, SNARE, 110)
            drum(S, t + 2, CLAP, 92)
            drum(S, t, LTOM, 90)
            drum(S, t + 3.5, LTOM, 84)
            for k in range(8):
                drum(S, t + k * .5, HAT, 60 + (14 if k % 2 == 0 else 0))
                bass(S, t + k * .5, .4, p(rt) + (12 if k in (3, 7) else 0), 106 + (8 if k % 2 == 0 else -8))
            S.r.note('taiko', t, .8, p('C3'), 88, human=False)
            for b in (1, 3):
                drum(S, t + b, COWBELL, 58)
            for k in range(8):
                drum(S, t + k * .5 + .25, TAMB, 52)
    line = BEEF if nbars == 4 else BEEF[:5] + m('D3:1 A3:.5 G3:.5 F#3:1 B3:1')
    for ch, tr, v, lg in (('bsn', 0, 112, .7), ('pizzlo', 0, 104, .45), ('mar', 0, 100, .5), ('banjo', 12, 78, .5), ('xylo', 24, 66, .4), ('pizz', 12, 84, .45)):
        mel(S, ch, b0, line, v, tr=tr, legato=lg, role='mel' if ch == 'bsn' else None)
    if nbars == 4:
        second = m('C3:1 G3:.5 F#3:.5 E3:1 G3:.5 B3:.5')
        for ch, tr, v, lg in (('bsn', 0, 112, .7), ('pizzlo', 0, 104, .45), ('mar', 0, 100, .5), ('xylo', 24, 70, .4), ('cl', 12, 84, .7)):
            mel(S, ch, b0 + 2, second, v, tr=tr, legato=lg)
        # the last bar: two set-up hits, then THE hit at 26.0 s (beat 2 of the bar), a fill out
        t = t0 + 12
        for ch in ('bsn', 'pizzlo', 'mar'):
            mnote(S, ch, t, .4, 'D3', 108)
        bass(S, t, .4, 'D2', 112, human=False)
        accent(S, 'beef_hit', t + 1, 1.0, root='E2')
        for ch, notes, v in (('pizz', ['E3', 'B3', 'E4', 'G4'], 110), ('pizzlo', ['E2', 'B2'], 110), ('mar', ['E3', 'B3', 'E4'], 108),
                             ('xylo', ['E5', 'B5'], 84), ('bsn', ['E2'], 112), ('hpsi', ['E3', 'B3', 'E4'], 90)):
            mchord(S, ch, t + 1, .7, notes, v)
        bass(S, t + 1, 1.2, 'E1', 118, human=False)
        drum(S, t + 1, SNARE, 112)
        fill(S, t + 4, 1.5, 70, 110)
    else:
        fill(S, t0 + 8, 1.0, 74, 106)
    return b0 + nbars


def gourmands(S, b0, nbars):
    """Steam 4 bars (27.2-33.6 s), social 2: F major, bouncy: the Buffet showtune's head on clarinet and marimba over an oom-pah
    (bass and bassoon on the beats, pizzicato on the off-beats). Steam: a 'ding' at 32.0 s, where the Golem lands."""
    t0 = b0 * 4
    accent(S, 'gourmands', t0, 0.85, root='F2')
    prog = ['F', 'Dm', 'Bb', 'C7'] if nbars == 4 else ['F', 'C7']
    for i, sym in enumerate(prog):
        t = t0 + i * 4
        r = bass_note(sym, 'E1') + 12
        tn = voice(sym, 'A3', 3)
        for k in range(4):
            nn = r + (7 if k % 2 else 0)
            bass(S, t + k, .4, nn, 104)
            bass(S, t + k + .5, .2, nn + 12, 72)
            mnote(S, 'bsn', t + k, .35, nn + 12, 84)
            mchord(S, 'pizz', t + k + .5, .22, tn, 76)
            mchord(S, 'nylon', t + k + .5, .2, tn, 62)
            drum(S, t + k, HAT, 62)
            drum(S, t + k + .5, HAT, 74)
            if k % 2 == 1:
                drum(S, t + k, SNARE, 92)
                drum(S, t + k, CLAP, 78)
        for b in (0, 2, 3.5):
            drum(S, t + b, KICK, 110 if b == 0 else 100)
        drum(S, t + 1.5, TRI, 60)
        drum(S, t + 3.5, TRI, 64)
    theme = BUFFET_THEME[:21] if nbars == 4 else BUFFET_THEME[:6] + m('G5:.5 E5:.5 C5:1 E5:.5 G5:.5 C6:1')
    for ch, tr, v, lg in (('cl', 0, 108, .75), ('mar', 12, 96, .5), ('xylo', 12, 64, .4), ('picc', 12, 56, .7)):
        mel(S, ch, b0, theme, v, tr=tr, legato=lg, role='mel' if ch == 'cl' else None)
    if nbars == 4:
        mel(S, 'glock', b0 + 2, theme[11:21], 56, tr=24, legato=.6)
        t = t0 + 12                                                         # 32.0 s: the Golem lands
        accent(S, 'golem_lands', t, 0.8, root='C2')
        for ch, notes, v in (('glock', ['C6', 'E6', 'G6'], 84), ('cel', ['C5', 'E5', 'G5', 'C6'], 88), ('mar', ['C4', 'E4', 'G4'], 92)):
            mchord(S, ch, t, 1.2, notes, v)
        drum(S, t, TRI, 100, 1.5)
    fill(S, (b0 + nbars) * 4, .75, 70, 100, toms=False)
    return b0 + nbars


def refusemancers(S, b0, nbars):
    """Steam 4 bars (33.6-40.0 s), social 2: E Dorian, scrappy and quick: the Dump jig as plucked triplets (mandolin, banjo,
    pizzicato), kick on every beat and claps on 2 and 4. Steam: a payoff accent at 38.4 s."""
    t0 = b0 * 4
    accent(S, 'refusemancers', t0, 0.85, root='E2')
    prog = ['Em', 'D', 'Em', 'A', 'Em', 'D', 'G', 'A'][:nbars * 2]
    for i, sym in enumerate(prog):
        t = t0 + i * 2
        r = bass_note(sym, 'E1') + 12
        tn = voice(sym, 'E3', 3)
        for k in range(2):
            tt = t + k
            bass(S, tt, .5, r + (7 if k else 0), 106)
            bass(S, tt + 2 / 3, .25, r + (7 if k else 0), 80)
            mchord(S, 'nylon', tt + 1 / 3, .2, tn, 68, spread=.008)
            mchord(S, 'nylon', tt + 2 / 3, .2, tn[1:], 74, spread=.008)
            drum(S, tt, KICK, 104 if k == 0 else 94)
            drum(S, tt, CONGA_LO if k == 0 else BONGO_LO, 84 if k == 0 else 70)
            if (i * 2 + k) % 2 == 1:
                drum(S, tt, CLAP, 86)
                drum(S, tt, RIM, 90)
            for q in range(3):
                drum(S, tt + q / 3, TAMB, 66 if q == 0 else 46)
    jig = JIG4 if nbars == 4 else JIG4[:24]
    for ch, tr, v, lg in (('mand', 0, 110, .8), ('banjo', 0, 84, .6), ('pizz', 0, 84, .45)):
        mel(S, ch, b0, jig, v, tr=tr, legato=lg, role='mel' if ch == 'mand' else None)
    if nbars == 4:
        mel(S, 'fl', b0 + 2, JIG4[24:], 80, tr=12, legato=.7)
        mel(S, 'xylo', b0 + 3, JIG4[36:], 66, tr=12, legato=.4)
        accent(S, 'recycle_payoff', t0 + 12, 0.8, root='G2')                # 38.4 s
        pick(S, t0 + 12, 'G4', 'D5', 88, heavy=True)
    drum(S, (b0 + nbars) * 4 - 1, LTOM, 96)
    drum(S, (b0 + nbars) * 4 - .5, LTOM, 104)
    bass(S, (b0 + nbars) * 4 - 1, .8, 'E2', 104)
    return b0 + nbars


def necrocrats(S, t0, stop, stamp, reply, end):
    """The office, from beat t0: the clock ticks in 8ths, a short organ chord and a bell, the D.N.A. head on harpsichord, rim on 2
    and 4. EVERYTHING stops at `stop` ("File..."); digital silence to `reply` (the stamp, the sound design's, lands at `stamp`
    inside it); a small comic reply at `reply`; a pickup that launches the next section at `end`."""
    accent(S, 'necrocrats', t0, 0.85, root='C2', crash=False)
    mchord(S, 'organ', t0, 1.5, ['C3', 'G3', 'C4', 'Eb4', 'G4'], 88)
    mnote(S, 'bell', t0, 3, 'C4', 80, human=False)
    for k in range(int(round((stop - t0) * 2))):
        tick(S, t0 + k * .5, k % 2 == 0, 104)
    for k in range(int(stop - t0)):
        bass(S, t0 + k, .45, 'C2' if k % 2 == 0 else 'G1', 96)
        if k % 2 == 1:
            drum(S, t0 + k, RIM, 84)
        else:
            drum(S, t0 + k, KICK, 92)
        mchord(S, 'pizzlo', t0 + k + .5, .2, ['Eb3', 'G3', 'C4'], 62)
    beats = stop - t0
    bar, beat = divmod(t0, 4)
    head = DNA_HEAD if beats >= 8 else m('G4:.5 C5:.5 Eb5:.5 D5:1')
    for tr, v in ((12, 106), (0, 92)):
        mel(S, 'hpsi', int(bar), head, v, tr=tr, legato=.8, beat=beat, role='mel' if tr == 12 else None)
    mel(S, 'bsn', int(bar), head, 86, tr=-12, legato=.7, beat=beat)
    if beats >= 8:
        second = m('Ab4:1 C5:1 F5:1 Eb5:.5')
        for tr, v in ((12, 106), (0, 92)):
            mel(S, 'hpsi', int(bar) + 1, second, v, tr=tr, legato=.8, beat=beat)
        mel(S, 'bsn', int(bar) + 1, second, 86, tr=-12, legato=.7, beat=beat)
        mchord(S, 'organ', t0 + 4, 1.0, ['F3', 'Ab3', 'C4', 'F4'], 76)
    q = stop - .5                                                           # the question left hanging: a diminished climb
    for k, nn in enumerate(('D5', 'F5', 'Ab5', 'B5')):
        mnote(S, 'hpsi', q + k * .125, .12, nn, 104)
    S.silences.append((stop, reply))
    S.marks['stop'] = stop
    S.marks['stamp'] = stamp
    S.marks['reply'] = reply
    # the reply: a small shrug on harpsichord, pizzicato and glockenspiel, and one low bassoon note
    span = end - reply
    shrug = (('G4', 0), ('B4', .5), ('C5', 1)) if span >= 4 else (('G4', 0), ('C5', .5))
    for nn, dt in shrug:
        mnote(S, 'hpsi', reply + dt, .3, nn, 100, human=False)
        mnote(S, 'pizz', reply + dt, .3, nn, 96, human=False)
        mnote(S, 'glock', reply + dt, .4, p(nn) + 24, 64, human=False)
    tick(S, reply, True, 96)
    if span >= 4:
        mnote(S, 'bsn', reply + 1.5, .4, 'C2', 96)
        bass(S, reply + 1.5, .4, 'C2', 96)
    # the pickup: the clock, a walking bass up to D and a snare roll that grows into the next section
    pk = reply + (2 if span >= 4 else 1)
    n = end - pk
    k = 0
    tt = pk
    while tt < end - 1e-6:
        tick(S, tt, k % 2 == 0, 96)
        tt += .5
        k += 1
    walk = ('A1', 'A1', 'B1', 'C#2') if n >= 4 else ('A1', 'C#2')
    for k, nn in enumerate(walk[-int(n):] if n < len(walk) else walk):
        bass(S, end - len(walk[-int(n):] if n < len(walk) else walk) + k, .6, nn, 96 + 4 * k)
    steps = int(n * 4)
    for k in range(steps):
        f = k / max(1, steps - 1)
        drum(S, pk + k * .25, SNARE if k < steps - 4 else (HTOM if k < steps - 2 else LTOM), 44 + 66 * f)
    for k, nn in enumerate(('A3', 'C#4', 'E4', 'A4')[-int(min(4, n * 1)):]):
        mnote(S, 'pizz', end - min(4, int(n)) * .5 + k * .5, .25, nn, 80 + 6 * k)


def mix_paths(S, b0):
    """3 bars, 48.0-52.8 s: the full band back, the biggest so far: the motif carried up, everyone plucked and struck."""
    t0 = b0 * 4
    accent(S, 'mix', t0, 0.9)
    for i, spec in enumerate(['Dm', 'F', 'Gm A']):
        syms = spec.split()
        q = 4.0 / len(syms)
        for j, sym in enumerate(syms):
            t = t0 + i * 4 + j * q
            groove(S, t, sym, 106, beats=q, hat=4, kick=(0, 1, 2, 3, 3.5) if q == 4 else (0, 1, 1.5), ghost=True)
            comp(S, t, sym, 80, beats=q, ch='pizzlo', low='D3')
            comp(S, t, sym, 70, beats=q, ch='nylon', low='A3')
            comp(S, t, sym, 62, beats=q, ch='hpsi', low='D4', pattern=(0, 1.5, 3))
    accent(S, 'mix_combo', t0 + 6, 0.9, root='F2')                          # 50.4 s: the combo pays off
    for ch, tr, v, lg in (('mar', 12, 108, .6), ('xylo', 12, 84, .45), ('fl', 24, 80, .85), ('cl', 12, 96, .85), ('pizz', 12, 100, .5),
                          ('mand', 12, 88, .7), ('glock', 24, 52, .6)):
        mel(S, ch, b0, MOT_FULL, v, tr=tr, legato=lg, role='mel' if ch == 'mar' else None)
    fill(S, t0 + 12, 1.0, 76, 110)
    return b0 + 3


def collection(S, b0, nbars, accents):
    """Steam 7 bars (52.8-64.0 s), social 3: bright and quick, F major: four on the floor, claps, 16th hats, the motif in the
    major on mallets and mandolin with glockenspiel sparkle; a 'pick' on each accent (pack, cards, deck, draft, puzzle)."""
    t0 = b0 * 4
    prog = (['F', 'C', 'Dm', 'Bb', 'F', 'C', 'A'] if nbars == 7 else ['F', 'C', 'A'])
    for i, sym in enumerate(prog):
        t = t0 + i * 4
        groove(S, t, sym, 102, hat=4, kick=(0, 1, 2, 3), ghost=True)
        comp(S, t, sym, 74, ch='pizz', low='A3')
        comp(S, t, sym, 62, ch='nylon', low='A3')
        tn = voice(sym, 'F5', 3)
        for k in range(8):                                                  # sparkle: a broken chord in 8ths
            mnote(S, 'glock', t + k * .5, .25, tn[(k * 2) % 3] + 12, 40 + (8 if k % 4 == 0 else 0))
    names = ['pack', 'cards', 'deck', 'draft', 'puzzle', 'count'] if nbars == 7 else ['collection', 'collection_2', 'collection_3']
    for k, beat in enumerate(accents):
        sym = prog[min(len(prog) - 1, int(beat // 4))]
        rt = bass_note(sym, 'E1') + 12
        accent(S, names[k], t0 + beat, 0.9 if k == 0 else 0.72, root=rt)
        tn = voice(sym, 'F4', 3)
        pick(S, t0 + beat, tn[0], tn[2], 86, heavy=(k % 2 == 0))
    if nbars == 7:
        for ch, tr, v, lg in (('mar', 12, 104, .6), ('mand', 12, 96, .7), ('xylo', 12, 70, .45)):
            mel(S, ch, b0, MOT_MAJ, v, tr=tr, legato=lg, role='mel' if ch == 'mar' else None)
            mel(S, ch, b0 + 4, MOT_MAJ, v + 2, tr=tr, legato=lg)
        for ch, tr, v, lg in (('cl', 0, 100, .85), ('fl', 12, 84, .85), ('mar', 0, 80, .5)):
            mel(S, ch, b0 + 2, MAJ_ANS, v, tr=tr, legato=lg)
        for ch, tr, v in (('pizz', 12, 100), ('mar', 12, 100), ('fl', 12, 84), ('cl', 12, 90)):
            mel(S, ch, b0 + 6, m('A4:.5 C#5:.5 E5:.5 A5:.5 G5:.5 E5:.5 C#5:.5 E5:.5'), v, tr=tr - 12, legato=.5)
    else:
        for ch, tr, v, lg in (('mar', 12, 104, .6), ('mand', 12, 96, .7), ('xylo', 12, 70, .45), ('fl', 24, 72, .85)):
            mel(S, ch, b0, MOT_MAJ, v, tr=tr, legato=lg, role='mel' if ch == 'mar' else None)
        for ch, tr, v in (('pizz', 12, 100), ('mar', 12, 100), ('fl', 12, 84), ('cl', 12, 90)):
            mel(S, ch, b0 + 2, m('A4:.5 C#5:.5 E5:.5 A5:.5 G5:.5 E5:.5 C#5:.5 E5:.5'), v, tr=tr - 12, legato=.5)
    fill(S, (b0 + nbars) * 4, 1.0, 74, 108)
    return b0 + nbars


def adventure(S, b0):
    """6 bars, 64.0-73.6 s: travelling: the theme's answer phrase on clarinet and flute over a rolling bass and hand drums; an
    accent on every bar (six quick shots); a level-up flourish at 68.8 s."""
    t0 = b0 * 4
    prog = ['C', 'Gm A', 'Bb', 'C', 'Dm', 'A']
    for i, spec in enumerate(prog):
        syms = spec.split()
        q = 4.0 / len(syms)
        for j, sym in enumerate(syms):
            t = t0 + i * 4 + j * q
            groove(S, t, sym, 100, beats=q, kick=(0, 1.5, 2, 3.5) if q == 4 else (0, 1.5), ghost=True)
            comp(S, t, sym, 72, beats=q, ch='pizz', low='A3')
            comp(S, t, sym, 64, beats=q, ch='nylon', low='A3', pattern=(0, .5, 1.5, 2, 2.5, 3.5))
        for b, n in ((.5, CONGA_HI), (1.5, CONGA_LO), (2.5, CONGA_HI), (3, CONGA_MUTE), (3.5, CONGA_LO)):
            drum(S, t0 + i * 4 + b, n, 70)
        accent(S, f'adventure_{i + 1}', t0 + i * 4, 0.9 if i == 0 else 0.7, root=bass_note(spec.split()[0], 'E1') + 12, crash=(i in (0, 3)))
    for ch, tr, v, lg in (('cl', 0, 106, .86), ('fl', 12, 84, .86), ('mar', 0, 84, .5)):
        mel(S, ch, b0, ANS, v, tr=tr, legato=lg, role='mel' if ch == 'cl' else None)
    second = m('F5:1.5 E5:.5 D5:1 Bb4:1 | C5:1 Bb4:.5 A4:.5 G4:1 E5:1')
    for ch, tr, v, lg in (('ob', 0, 98, .86), ('fl', 12, 84, .86), ('mar', 0, 84, .5), ('mand', 0, 80, .7)):
        mel(S, ch, b0 + 2, second, v, tr=tr, legato=lg)
    t = t0 + 12                                                             # 68.8 s: the level-up flourish
    S.marks['level_up'] = t
    for k, nn in enumerate(('C5', 'E5', 'G5', 'C6', 'E6', 'G6', 'C7')):
        mnote(S, 'glock', t + k * .125, .5, nn, 64 + 4 * k, human=False)
        mnote(S, 'cel', t + k * .125, .5, p(nn) - 12, 70 + 4 * k, human=False)
    mchord(S, 'xylo', t + 1, .4, ['C6', 'E6', 'G6'], 80)
    drum(S, t + 1, TRI, 96, 1.5)
    third = MOT[:5] + m('A4:1 C5:.5 D5:.5 E5:.5 G5:.5 A5:1')
    for ch, tr, v, lg in (('cl', 12, 100, .86), ('mar', 12, 100, .6), ('pizz', 12, 96, .5), ('fl', 24, 76, .86)):
        mel(S, ch, b0 + 4, third, v, tr=tr, legato=lg)
    return b0 + 6


def what_it_is(S, b0):
    """3 bars, 73.6-78.4 s: down to bass, drums and one line (low pizzicato + bassoon on the motif's head) so the text reads;
    it builds: hats double, a snare roll and a rising line into the call."""
    t0 = b0 * 4
    accent(S, 'what_it_is', t0, 0.75, crash=False)
    for i, sym in enumerate(['Dm', 'Bb', 'A']):
        t = t0 + i * 4
        groove(S, t, sym, 92 + 4 * i, kick=(0, 2) if i == 0 else (0, 1.5, 2, 3.5), snare=(i > 0), clap=(i > 0), hat=2 if i < 2 else 4)
        for k in range(8):
            drum(S, t + k * .5 + .25, SHAKER, 56 + 4 * i)
        if i == 0:
            for b in (1, 3):
                drum(S, t + b, RIM, 84)
    accent(S, 'what_it_is_2', t0 + 4, 0.6, root='Bb1', crash=False)         # 75.2 s: the second line of text
    line = m('D3:1 A3:.5 G3:.5 F3:1 r:1 | D3:1 Bb3:.5 A3:.5 G3:1 r:1 | A2:.5 C#3:.5 E3:.5 A3:.5 C#4:.5 E4:.5 A4:.5 C#5:.5')
    mel(S, 'pizzlo', b0, line, 100, legato=.5, role='mel')
    mel(S, 'bsn', b0, line, 88, legato=.6)
    mel(S, 'mar', b0 + 2, line[-8:], 92, legato=.5)
    fill(S, t0 + 12, 2.0, 56, 102)
    return b0 + 3


def tutti_bar(S, t, sym, vel, beats=4):
    groove(S, t, sym, vel, beats=beats, hat=4, kick=(0, .75, 1.5, 2, 2.75, 3.5) if beats == 4 else (0, .75, 1.5), ghost=True)
    for b in (0, 1.5, 3):
        if b < beats:
            mchord(S, 'pizzlo', t + b, .3, voice(sym, 'D3', 3), vel - 22)
            mchord(S, 'hpsi', t + b, .3, voice(sym, 'D4', 3), vel - 28)
            mchord(S, 'organ', t + b, .3, voice(sym, 'D4', 3), vel - 30)
    comp(S, t, sym, vel - 24, beats=beats, ch='nylon', low='A3', pattern=(0, .5, 1.5, 2, 2.5, 3.5))
    for k in range(int(beats)):
        drum(S, t + k + .5, TAMB, vel - 36)


def call(S, b0, nbars):
    """The tutti (Steam 3 bars, 78.4-83.2 s, an accent on each bar line; social 1 bar): the motif in full, everyone."""
    t0 = b0 * 4
    accent(S, 'call', t0, 0.85)
    if nbars >= 3:
        prog, line = ['Dm', 'F', 'Gm A'], MOT_FULL
    else:
        prog, line = ['Dm A'], m('D4:1 A4:.5 G4:.5 F4:.5 E4:.5 A4:.5 C#5:.5')
    for i, spec in enumerate(prog):
        syms = spec.split()
        q = 4.0 / len(syms)
        for j, sym in enumerate(syms):
            tutti_bar(S, t0 + i * 4 + j * q, sym, 104, beats=q)
        if i > 0:
            accent(S, f'call_{i + 1}', t0 + i * 4, 0.8, root=bass_note(syms[0], 'E1') + 12)
    for ch, tr, v, lg in (('mar', 12, 112, .6), ('xylo', 12, 90, .45), ('fl', 24, 88, .85), ('picc', 24, 64, .8), ('cl', 12, 102, .85),
                          ('ob', 12, 84, .85), ('pizz', 12, 104, .5), ('mand', 12, 96, .7), ('glock', 24, 60, .6), ('banjo', 12, 72, .5)):
        mel(S, ch, b0, line, v, tr=tr, legato=lg, role='mel' if ch == 'mar' else None)
    fill(S, (b0 + nbars) * 4, 1.0, 76, 104)
    return b0 + nbars


def end_card(S, b0, nbars):
    """The hit with the logo (D major), a short ring, the motif's resolved tag on mallets and pizzicato over a light pulse, a
    button, then decay. Steam 4 bars (83.2-89.6 s): tag 84.8, button 87.2. Social 3 bars (25.6-30.4 s): tag 27.2, button 28.4."""
    t = b0 * 4
    accent(S, 'end_card', t, 0.9)
    drum(S, t, SNARE, 88)
    bass(S, t, 2.5, 'D1', 92, human=False)
    for ch, notes, v, d in (('pizz', ['D4', 'A4', 'D5', 'F#5'], 110, .6), ('pizzlo', ['D3', 'A3'], 108, .6), ('mar', ['D4', 'F#4', 'A4', 'D5'], 108, .8),
                            ('xylo', ['D6', 'F#6'], 84, .4), ('glock', ['D6', 'A6'], 70, 1.5), ('cel', ['D5', 'F#5', 'A5'], 80, 1.5),
                            ('hpsi', ['D3', 'A3', 'D4', 'F#4'], 92, 1.0), ('organ', ['D3', 'A3', 'D4', 'F#4', 'A4'], 90, 1.4),
                            ('fl', ['D6'], 76, 1.0), ('cl', ['A4'], 84, 1.0), ('bsn', ['D2'], 100, 1.2), ('nylon', ['D3', 'A3', 'D4', 'F#4'], 90, .8)):
        mchord(S, ch, t, d, notes, v - 12)
    mnote(S, 'bell', t, 3, 'D4', 78, human=False)
    tag_at = t + 4
    S.marks['tag'] = tag_at
    tag = m('D5:.5 A5:.5 G5:.5 F#5:.5 E5:.5 F#5:.5 D5:1')
    for ch, tr, v, lg in (('glock', 12, 84, .9), ('pizz', 0, 106, .5), ('mar', 0, 100, .6), ('xylo', 12, 66, .4), ('mand', 0, 84, .7)):
        mel(S, ch, b0 + 1, tag, v, tr=tr, legato=lg, arc=False, role='mel' if ch == 'mar' else None)
    for k in range(4):
        bass(S, tag_at + k, .4, 'D2' if k % 2 == 0 else 'A1', 92)
        drum(S, tag_at + k, KICK, 84)
        drum(S, tag_at + k + .5, SHAKER, 60)
        if k % 2 == 1:
            drum(S, tag_at + k, CLAP, 70)
    tb = t + (10 if nbars >= 4 else 7)
    S.marks['button'] = tb
    if nbars >= 4:                                                          # Steam: two soft plucks walk to the button
        for k, nn in enumerate(('A4', 'C#5')):
            mnote(S, 'pizz', tb - 1 + k * .5, .3, nn, 84)
            bass(S, tb - 1 + k * .5, .3, 'A1', 84)
    mchord(S, 'pizz', tb, .4, ['D3', 'A3', 'D4', 'F#4', 'D5'], 104)
    mchord(S, 'mar', tb, .4, ['D4', 'F#4', 'D5'], 96)
    mnote(S, 'glock', tb, 1, 'D6', 88)
    bass(S, tb, .5, 'D2', 110, human=False)
    S.r.note('timp', tb, .8, p('D2'), 90, human=False)
    drum(S, tb, KICK, 104)
    drum(S, tb, CLAP, 80)
    return b0 + nbars


def compose(kind):
    if kind == 'steam':
        S = Stems(56, seed=5011)
        b = welcome(S, 0, 5)                                  # bars 1-5     0.0 -  8.0
        b = story(S, b)                                       # bars 6-11    8.0 - 17.6
        b = choose(S, b)                                      # bars 12-13  17.6 - 20.8
        b = beefcakes(S, b, 4)                                # bars 14-17  20.8 - 27.2
        b = gourmands(S, b, 4)                                # bars 18-21  27.2 - 33.6
        b = refusemancers(S, b, 4)                            # bars 22-25  33.6 - 40.0
        necrocrats(S, b * 4, stop=108, stamp=112, reply=114, end=120)   # bars 26-30 40.0 - 48.0; stop 43.2, stamp 44.8, reply 45.6
        b = mix_paths(S, b + 5)                               # bars 31-33  48.0 - 52.8
        b = collection(S, b, 7, (0, 8, 14, 18, 22, 26))       # bars 34-40  52.8 - 64.0; accents 52.8 56.0 58.4 60.0 61.6 63.2
        b = adventure(S, b)                                   # bars 41-46  64.0 - 73.6
        b = what_it_is(S, b)                                  # bars 47-49  73.6 - 78.4
        b = call(S, b, 3)                                     # bars 50-52  78.4 - 83.2
        b = end_card(S, b, 4)                                 # bars 53-56  83.2 - 89.6
    else:
        S = Stems(19, seed=5011)
        b = welcome(S, 0, 3)                                  # bars 1-3     0.0 -  4.8
        b = beefcakes(S, b, 2)                                # bars 4-5     4.8 -  8.0
        b = gourmands(S, b, 2)                                # bars 6-7     8.0 - 11.2
        b = refusemancers(S, b, 2)                            # bars 8-9    11.2 - 14.4
        necrocrats(S, b * 4, stop=40, stamp=44, reply=46, end=48)       # bars 10-12 14.4 - 19.2; stop 16.0, stamp 17.6, reply 18.4
        b = collection(S, b + 3, 3, (0, 4, 8))                # bars 13-15  19.2 - 24.0; accents 19.2 20.8 22.4
        b = call(S, b, 1)                                     # bar 16      24.0 - 25.6
        b = end_card(S, b, 3)                                 # bars 17-19  25.6 - 30.4
    assert b == S.bars, (b, S.bars)
    return S


def instruments(S):
    """Every channel that plays at least one note, with its instrument name."""
    table = {name: inst for name, inst, *_ in MELODY + MELODY2 + RHYTHM}
    table['tick'] = 'woodblock'
    used = {}
    for song in (S.m, S.x, S.r, S.c):
        for ch, events in song.events.items():
            if events:
                used[ch] = table[ch]
    return used


# ---------------------------------------------------------------- render
def gate(S, n, ramp=True):
    """1 everywhere, 0 in each printed silence (from 45 ms after the stop to 2 ms before the return)."""
    g = np.ones(n)
    for s0, s1 in S.silences:
        a = int((s0 * BEAT + 0.012) * SR)
        b = int((s0 * BEAT + 0.045) * SR)
        c = int((s1 * BEAT - 0.002) * SR)
        g[a:b] *= 0.5 * (1 + np.cos(np.linspace(0, np.pi, b - a)))
        g[b:c] = 0
    return g


def shape(x, S, N):
    g = gate(S, len(x))
    e0, e1 = N - int(0.4 * SR), N - int(0.05 * SR)
    g[e0:e1] *= 0.5 * (1 + np.cos(np.linspace(0, np.pi, e1 - e0)))
    g[e1:] = 0
    return x * g[:, None]


def write_wav(x, path, ff):
    tmpf = path + '_f32.wav'
    wf.write(tmpf, SR, x.astype(np.float32))
    subprocess.run([ff, '-v', 'error', '-y', '-i', tmpf, '-c:a', 'pcm_s24le', '-ar', str(SR), path], check=True)
    os.remove(tmpf)


def render(kind):
    S = compose(kind)
    sf, fs, ff = R.tool_paths()
    N = int(round(S.bars * 4 * BEAT * SR))
    os.makedirs(OUT, exist_ok=True)
    tag = 'V5-STEAM' if kind == 'steam' else 'V5-SOCIAL'
    raw = {}
    with tempfile.TemporaryDirectory() as tmp:
        for name, song, kw in (('melody', S.m, dict(gain=0.5, room=0.5, damp=0.4, level=0.28, polyphony=512)),
                               ('melody2', S.x, dict(gain=0.5, room=0.5, damp=0.4, level=0.28, polyphony=512)),
                               ('rhythm', S.r, dict(gain=0.5, room=0.4, damp=0.4, level=0.2, polyphony=512)),
                               ('clock', S.c, dict(gain=0.5, room=0.4, damp=0.4, level=0.22, polyphony=128))):
            mid = os.path.join(tmp, name + '.mid')
            song.to_midi(mid, tail_seconds=3.0)
            song.to_midi(os.path.join(OUT, f'{tag}-{name}.mid'))
            raw[name] = R.synth(mid, os.path.join(tmp, name + '.wav'), sf, fs, **kw)
    # FluidSynth's lead-in: where the first (unhumanised) drum hit at beat 0 really starts in the rhythm stem; the same for all
    env = np.abs(raw['rhythm']).max(axis=1)
    first = int(np.nonzero(env > 10 ** (-50 / 20))[0][0])
    lead = max(0, first - int(0.001 * SR))

    def fit(x):
        x = x[lead:]
        x = np.vstack([x, np.zeros((max(0, N + SR - len(x)), 2))])[: N + SR]
        return x * gate(S, len(x))[:, None]       # the stop, before the hall: no tail runs under the break and comes back after it

    melody = R.hall(fit(raw['melody']) + fit(raw['melody2']), seed=3, length=1.2, dry=0.95, wet=0.12)[:N]
    rhythm = R.hall(fit(raw['rhythm']), seed=5, length=0.8, dry=0.97, wet=0.06)[:N]
    clock = R.hall(fit(raw['clock']), seed=7, length=0.7, dry=0.97, wet=0.08)[:N] * 0.9
    hp_b, hp_a = ss.butter(2, 28 / (SR / 2), 'high')
    stems = {'melody': shape(ss.lfilter(hp_b, hp_a, melody, axis=0) * 1.0, S, N),
             'rhythm': shape(ss.lfilter(hp_b, hp_a, rhythm, axis=0) * 1.15, S, N),
             'clock': shape(clock, S, N)}
    # one gain for all three stems: the sum at the target loudness. If a peak would pass the limit, ONE look-ahead gain curve
    # (computed on the sum) is applied to all three stems alike, so the stems still add up to the score.
    limited_db = 0.0
    for attempt in range(4):
        mix = stems['melody'] + stems['rhythm'] + stems['clock']
        g = 10 ** ((TARGET_LUFS - R.lufs(mix)) / 20)
        stems = {k: v * g for k, v in stems.items()}
        mix = mix * g
        tp = R.true_peak_db(mix)
        if tp <= PEAK_MAX:
            break
        pad = np.zeros((int(0.2 * SR), 2))
        lim = R.limit(np.vstack([pad, mix, pad]), PEAK_MAX - 0.3, circular=False, release=0.12)[len(pad):len(pad) + len(mix)]
        num = np.abs(lim).max(axis=1)
        den = np.abs(mix).max(axis=1)
        env = np.where(den > 1e-5, num / np.maximum(den, 1e-9), 1.0)
        env = np.minimum(1.0, env)
        limited_db = max(limited_db, float(-20 * np.log10(env.min())))
        if os.environ.get('V5_DEBUG'):
            red = -20 * np.log10(np.maximum(env, 1e-6))
            for k in range(0, len(red), int(0.4 * SR)):
                r = red[k:k + int(0.4 * SR)].max()
                if r > 1.5:
                    print(f'   limiter {r:4.1f} dB at {k / SR:6.2f} s (beat {k / SR / BEAT:.0f})')
        stems = {k: v * env[:, None] for k, v in stems.items()}
    stems = {k: shape(v, S, N) for k, v in stems.items()}
    mix = stems['melody'] + stems['rhythm'] + stems['clock']
    write_wav(mix, os.path.join(OUT, f'{tag}-score.wav'), ff)
    for k, v in stems.items():
        write_wav(v, os.path.join(OUT, f'{tag}-{k}.wav'), ff)
    subprocess.run([ff, '-v', 'error', '-y', '-i', os.path.join(OUT, f'{tag}-score.wav'), '-c:a', 'libvorbis', '-q:a', '7', '-ar', str(SR),
                    os.path.join(OUT, f'{tag}-score.ogg')], check=True)
    marks = {k: round(v * BEAT, 4) for k, v in sorted(S.marks.items(), key=lambda kv: kv[1])}
    info = dict(cut=kind, bars=S.bars, bpm=BPM, samples=N, seconds=N / SR, lead_in_samples=lead, limiter_max_reduction_db=round(limited_db, 2),
                silences=[[round(a * BEAT + 0.045, 4), round(b * BEAT - 0.002, 4)] for a, b in S.silences], marks=marks,
                frames={k: int(round(v * 60)) for k, v in marks.items()}, instruments=instruments(S))
    with open(os.path.join(OUT, f'{tag}-marks.json'), 'w', encoding='utf8') as f:
        json.dump(info, f, indent=1)
    print(f'{tag}: {N / SR:.3f} s ({N} samples), lead-in trimmed {lead} samples, {R.lufs(mix):.2f} LUFS, TP {R.true_peak_db(mix):.2f} dB, '
          f'limiter reduction at most {limited_db:.1f} dB')
    return S, mix


if __name__ == '__main__':
    kinds = [a for a in sys.argv[1:] if a in ('steam', 'social')] or ['steam', 'social']
    for k in kinds:
        render(k)

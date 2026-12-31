"""TRAILER V4 score: a fresh, sparse arrangement of the V2 A theme for the V4 Steam trailer (44 bars, 70.4 s) and the social
teaser (19 bars, 30.4 s). 150 BPM, 4/4, a beat = 0.4 s = 24 frames, time 0 = bar 1 beat 1. Bars in this file count from 0.

    python trailer/music/trailer_v4.py            both cuts
    python trailer/music/trailer_v4.py steam      only the 70.4 s score
    python trailer/music/trailer_v4.py social     only the 30.4 s score

Direction: docs/trailer/v4_package/01_Direction.md, "Sound and music". Plucked bass, hand drums, pizzicato, woodwinds, muted
brass, mallets, harpsichord / organ and a woodblock clock; short notes, varied velocities, one tutti (the giant's attack). No
guitars, no sustained string pads, no sound effects (the paper, contract snap, impacts and the stamp are the sound design's).

Three stems are rendered separately with the game's toolkit (tools/music/lib -> MIDI -> FluidSynth + FluidR3_GM, the hall) and
summed: melody (pitched lines and chords), rhythm (bass, drums, percussion, timpani, tuba) and clock (the office woodblock).
Written to trailer/music/out/v4/ as V4-<CUT>-score|melody|rhythm|clock.wav (24-bit, 48 kHz) and V4-<CUT>-score.ogg.
The score is delivered un-mastered: about -18 LUFS, true peak under -6 dBFS; the final mix adds the sound design and masters.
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
OUT = os.path.join(HERE, 'out', 'v4')
TARGET_LUFS = -18.5
PEAK_MAX = -6.3

# ---------------------------------------------------------------- the tunes (the game's)
MOT = m('D4:1 A4:.5 G4:.5 F4:1.5 E4:.5 | A4:3 C5:.5 D5:.5')            # the Crossroads motif (MUS-TITLE bars 1-2): D A G F E A
ANS = m('E5:1.5 D5:.5 C5:1 A4:1 | Bb4:1 A4:.5 G4:.5 A4:2')             # its answer
DNA_HEAD = m('G4:1 C5:1 Eb5:1 D5:1')                                    # the D.N.A. theme, first four notes
JIG4 = [(n, d * 2 / 3) for n, d in DUMP_JIG_1[:48]]                     # the Dump jig, 8 bars of 6/8 as four bars of triplets
BEEF = transpose(rock.MOTIF[:6], -12)                                   # the Gainlands motif (E B A G F# B), an octave down

# General MIDI percussion (room kit)
KICK, RIM, SNARE, HAT, OHAT, LTOM, MTOM, HTOM = 36, 37, 38, 42, 46, 43, 47, 50
CONGA_LO, CONGA_HI, CONGA_MUTE, BONGO_LO, BONGO_HI = 64, 63, 62, 61, 60
TAMB, SHAKER, CLAVES, TRI, CRASH, RIDE_BELL, CLAP = 54, 70, 75, 81, 49, 53, 39


class Stems:
    def __init__(self, bars, seed):
        self.bars = bars
        me = self.m = Song('melody', BPM, bars, seed=seed, jitter=0.007)
        for name, inst, pan, rev, vol in (
                ('fl', 'flute', 48, 80, 100), ('cl', 'clarinet', 74, 75, 100), ('ob', 'oboe', 58, 75, 92), ('bsn', 'bassoon', 80, 65, 100),
                ('pizz', 'pizz', 44, 70, 108), ('pizzlo', 'pizz', 84, 65, 108), ('spic', 'strings', 40, 70, 92),
                ('mtpt', 'muted_tpt', 56, 70, 104), ('tpt', 'trumpet', 60, 80, 96), ('hn', 'horn', 76, 85, 100), ('tbn', 'trombone', 88, 75, 100),
                ('mar', 'marimba', 70, 60, 104), ('xylo', 'xylophone', 50, 65, 90), ('glock', 'glock', 44, 85, 80),
                ('hpsi', 'harpsichord', 46, 70, 104)):
            me.channel(name, inst, pan=pan, reverb=rev, vol=vol)
        ex = self.x = Song('melody2', BPM, bars, seed=seed + 3, jitter=0.007)      # the melody stem's second set of channels
        for name, inst, pan, rev, vol in (('organ', 'organ', 60, 95, 92), ('mand', 'mandolin', 38, 60, 112), ('nylon', 'nylon', 84, 55, 104),
                                          ('cel', 'celesta', 52, 85, 84), ('bell', 'church_bell', 64, 100, 84)):
            ex.channel(name, inst, pan=pan, reverb=rev, vol=vol)
        r = self.r = Song('rhythm', BPM, bars, seed=seed + 1, jitter=0.004)
        for name, inst, pan, rev, vol in (('kit', 'room_kit', 64, 45, 112), ('bass', 'ac_bass', 64, 25, 120), ('tuba', 'tuba', 88, 60, 96),
                                          ('timp', 'timpani', 64, 70, 108), ('taiko', 'taiko', 64, 60, 110), ('cb', 'contrabass', 90, 50, 100)):
            r.channel(name, inst, pan=pan, reverb=rev, vol=vol)
        r.stack_drums = True
        c = self.c = Song('clock', BPM, bars, seed=seed + 2, jitter=0.0)
        c.channel('tick', 'woodblock', pan=58, reverb=55, vol=110)
        self.silences = []    # (from beat, to beat, clock too): digital silence
        self.dips = []        # (from seconds, to seconds): near-silence before a hit
        self.marks = {}       # cue name -> beat (the landmarks verify_v4.py measures)

    def song(self, ch):
        return self.x if ch in self.x.ch else self.m


def mel(S, ch, bar, line, vel, **kw):
    S.song(ch).line(ch, bar, line, vel, **kw)


def mnote(S, ch, t, dur, pitch, vel, human=True):
    S.song(ch).note(ch, t, dur, p(pitch), vel, human=human)


def mchord(S, ch, t, dur, notes, vel, **kw):
    S.song(ch).chord(ch, t, dur, notes, vel, **kw)


def drum(S, t, note, vel, dur=.2):
    S.r.note('kit', t, dur, note, max(1, min(127, int(vel))), human=False)


def bass(S, t, dur, pitch, vel, human=True):
    S.r.note('bass', t, dur, p(pitch), vel, human=human)


def tick(S, t, strong, vel=96):
    """The office clock: tick (high) and tock (low) woodblock."""
    S.c.note('tick', t, .12, p('E5') if strong else p('B4'), vel if strong else vel - 16, human=False)


def landmark(S, name, t, weight=1.0, root='D2'):
    """An unhumanised low accent exactly on a landmark: timpani + kick (+ taiko and a floor tom when heavy)."""
    S.marks[name] = t
    v = lambda x: max(1, min(127, int(x * weight)))  # noqa: E731
    S.r.note('timp', t, 1.2, p(root), v(90), human=False)
    drum(S, t, KICK, v(96))
    if weight >= 0.9:
        S.r.note('taiko', t, .8, p('C3'), v(80), human=False)
        drum(S, t, LTOM, v(74))


# ---------------------------------------------------------------- sections (b0 = first bar, 0-based)
def hook(S, b0):
    """5 bars, 0-8 s: plucked bass and a low hand drum; the motif in pizzicato, stripped from 4.0 s; a hole before the 6.5 s hit."""
    t0 = b0 * 4
    S.marks['start'] = t0
    drum(S, t0, CONGA_LO, 98)
    bass(S, t0, .9, 'D2', 100, human=False)
    for bar in range(4):
        t = t0 + bar * 4
        root = ['D2', 'D2', 'Bb1', 'A1'][bar]
        for b, d, up, v in ((0, .9, 0, 108), (1.5, .4, 0, 84), (2, .8, 7, 96), (3, .4, 12, 80), (3.5, .4, 10, 76)):
            if bar == 0 and b == 0:
                continue
            if bar == 3 and b >= 3:
                continue
            bass(S, t + b, d, p(root) + up, v + bar * 3)
        for b, n, v in ((0, CONGA_LO, 100), (1, CONGA_MUTE, 62), (1.5, CONGA_HI, 74), (2.5, CONGA_LO, 86), (3, CONGA_MUTE, 60), (3.5, CONGA_HI, 70)):
            if bar == 0 and b == 0:
                continue
            drum(S, t + b, n, v + bar * 4)
        if bar >= 2:                                     # under the Yeet: the drum tightens, no tune
            for k in range(8):
                drum(S, t + k * .5 + .25, SHAKER, 44 + 4 * bar + (8 if k % 2 == 0 else 0))
    # the motif, once, small: pizzicato with a marimba shadow (bars 1-2), gone by 4.0 s
    mel(S, 'pizz', b0, MOT[:5], 96, tr=12, legato=.5, role='mel')
    mel(S, 'mar', b0, MOT[:5], 70, legato=.5)
    mel(S, 'pizz', b0 + 1, m('A4:1 r:1 A4:.5 C5:.5 D5:.5'), 90, tr=12, legato=.5)
    mel(S, 'pizzlo', b0 + 2, m('D3:.5 r:.5 D3:.5'), 84, legato=.5)
    # bar 4 (4.8-6.4 s): a drum wind-up that ends before the hole; the hit at 6.5 s is the sound design's
    t = t0 + 12
    for k, v in enumerate((70, 76, 82, 88, 94, 102)):
        drum(S, t + 3 + k * .125, CONGA_HI if k % 2 else CONGA_LO, v)
    drum(S, t + 3.75, LTOM, 96)
    S.dips.append((6.4, 6.5))
    # after the impact: one held low note and a little shimmer; Victory breathes
    t = t0 + 16.25
    S.marks['impact'] = t
    S.r.note('cb', t, 3.2, p('D2'), 70, human=False)
    bass(S, t, 3, 'D1', 84, human=False)
    mnote(S, 'cel', t + .75, 1.5, 'A5', 52)
    mnote(S, 'cel', t + 1.75, 1.5, 'D6', 46)
    mnote(S, 'glock', t + 2.75, 1, 'A6', 40)
    return b0 + 5


def town(S, b0, nbars):
    """Market walk: one clarinet plays the title phrase over light pizzicato; a muted trumpet answers the challenger."""
    t0 = b0 * 4
    S.marks['town'] = t0
    prog = ['Dm', 'F', 'C', 'Gm', 'A'][:nbars]
    for i, sym in enumerate(prog):
        t = t0 + i * 4
        r = bass_note(sym, 'E1')
        tn = voice(sym, 'F3', 3)
        for k in range(4):
            if k in (0, 2):
                bass(S, t + k, .6, r + 12 + (7 if k == 2 else 0), 88)
            for n in tn[1:]:
                mnote(S, 'pizz', t + k + .5, .25, n + 12, 62 + (6 if k % 2 else 0))
            drum(S, t + k + .5, TAMB, 40 + (8 if k % 2 else 0))
        drum(S, t, CONGA_LO, 70)
        drum(S, t + 2.5, CONGA_HI, 56)
    if nbars >= 5:
        mel(S, 'cl', b0, MOT + ANS[:4], 100, tr=12, legato=.86, role='mel')
        # bar 4 of the walk (one-based bar 9): the muted trumpet's reply, a little rude
        mel(S, 'mtpt', b0 + 3, m('r:1 Bb4:.5 A4:.5 G4:.5 A4:.5 r:.5 D4:.5'), 96, legato=.6)
        mel(S, 'bsn', b0 + 3, m('r:3 r:.5 D3:.5'), 84, legato=.6)
        mel(S, 'cl', b0 + 4, m('E5:.5 C#5:.5 A4:1'), 84, legato=.8)
        mel(S, 'fl', b0 + 4, m('r:2 A5:.25 C#6:.25 E6:.5'), 70, legato=.7)
    else:
        mel(S, 'cl', b0, MOT, 100, tr=12, legato=.86, role='mel')
        mel(S, 'mtpt', b0 + 1, m('r:2.5 A4:.5 G4:.5 A4:.5'), 84, legato=.6)
    return b0 + nbars


def signature(S, t, weight, name, key='D'):
    """The two-note signature (the motif's rising fifth, D-A): pick, sleeve, summon. Weight 1, 2, 3."""
    lo, hi = (p('D4'), p('A4')) if key == 'D' else (p('E4'), p('B4'))
    for ch, tr, v in (('pizz', 12, 100), ('glock', 24, 62)):
        mnote(S, ch, t, .4, lo + tr, v, human=False)
        mnote(S, ch, t + .5, 1.2, hi + tr, v + 6)
    if weight >= 2:
        for ch, tr, v in (('mar', 0, 88), ('hn', 0, 78)):
            mnote(S, ch, t, .4, lo + tr, v, human=False)
            mnote(S, ch, t + .5, 1.5, hi + tr, v + 4)
        mnote(S, 'pizzlo', t, .5, lo - 12, 96)
    if weight >= 3:
        for ch, tr, v in (('tbn', -12, 92), ('mtpt', 0, 96), ('xylo', 12, 76)):
            mnote(S, ch, t, .4, lo + tr, v, human=False)
            mnote(S, ch, t + .5, 1.4, hi + tr, v + 4)
        mchord(S, 'spic', t + .5, .4, [lo, hi, lo + 12], 78)
    landmark(S, name, t, weight=(0.62, 0.8, 1.0)[weight - 1], root='D2' if key == 'D' else 'E2')
    bass(S, t, .5, 'D2', 84 + 8 * weight, human=False)
    bass(S, t + .5, 1.4, 'A1', 84 + 8 * weight)


def pulse(S, t, beats, root, vel, shaker=True, conga=True):
    """A quiet travelling pulse: plucked bass on the beats (root, fifth), shaker 8ths, a conga on the off-beat."""
    r = p(root)
    for k in range(int(beats)):
        bass(S, t + k, .5, r + (7 if k % 4 == 2 else 0), vel + (8 if k % 4 == 0 else 0))
        if shaker:
            drum(S, t + k, SHAKER, vel - 46)
            drum(S, t + k + .5, SHAKER, vel - 38)
        if conga and k % 2 == 1:
            drum(S, t + k + .5, CONGA_HI, vel - 32)


def reward(S, b0):
    """5 bars, 16-24 s: the signature three times with rising weight - pick 17.6, deck 20.0, summon 21.6."""
    t0 = b0 * 4
    pulse(S, t0, 4, 'D2', 84)
    mel(S, 'bsn', b0, m('D3:.5 r:.5 F3:.5 r:.5 A3:.5 r:.5 C4:.5 r:.5'), 72, legato=.6)
    pulse(S, t0 + 4, 4, 'D2', 82, conga=False)
    signature(S, t0 + 4, 1, 'pick')                    # 17.6 s
    mel(S, 'cl', b0 + 1, m('r:2.5 F5:.5 E5:.5 D5:.5'), 70, legato=.7)
    pulse(S, t0 + 8, 2, 'Bb1', 86)
    signature(S, t0 + 10, 2, 'deck')                   # 20.0 s
    pulse(S, t0 + 12, 2, 'C2', 90)
    drum(S, t0 + 13, CONGA_LO, 84)
    drum(S, t0 + 13.5, CONGA_LO, 96)
    signature(S, t0 + 14, 3, 'summon')                 # 21.6 s
    # bar 5 of the section (22.4-24.0): the landing rings, then a three-drum pickup into the gym
    t = t0 + 16
    bass(S, t, 1.5, 'D2', 92)
    mnote(S, 'hn', t, 2, 'D4', 70)
    for k, (n, v) in enumerate(((MTOM, 76), (MTOM, 82), (LTOM, 88), (LTOM, 94))):
        drum(S, t + 3 + k * .25, n, v)
    return b0 + 5


def beefcake(S, b0):
    """4 bars, 24-30.4 s, E minor, halftime: kick on 1, snare on 3; beats 2 and 4 are left for the barbell metal."""
    t0 = b0 * 4
    landmark(S, 'beefcake', t0, 0.9, root='E2')
    for i, rt in enumerate(['E2', 'E2', 'C2', 'D2']):
        t = t0 + i * 4
        drum(S, t, KICK, 104)
        drum(S, t + 2, SNARE, 98)
        drum(S, t + 2, CLAP, 70)
        drum(S, t + 2.75, KICK, 88)
        if i % 2 == 1:
            drum(S, t + 3.5, KICK, 92)
        for k in (0, 2):
            drum(S, t + k, RIDE_BELL, 54)
        for b, d, up, v in ((0, 1.2, 0, 112), (1.5, .4, 0, 84), (2, .9, 0, 100), (3.5, .4, 7, 84)):
            bass(S, t + b, d, p(rt) + up, v)
        S.r.note('tuba', t, .8, p(rt), 84)
    # the Gainlands motif, low and blunt: bassoon + trombone, short; a trumpet lifts the second half
    mel(S, 'bsn', b0, BEEF, 104, legato=.7, role='mel')
    mel(S, 'tbn', b0, BEEF, 92, legato=.6)
    mel(S, 'pizzlo', b0, BEEF, 88, legato=.4)
    mel(S, 'tbn', b0 + 2, m('C3:1 G3:.5 F#3:.5 E3:1 r:1 | D3:1 A3:.5 G3:.5 F#3:1'), 96, legato=.6)
    mel(S, 'bsn', b0 + 2, m('C3:1 G3:.5 F#3:.5 E3:1 r:1 | D3:1 A3:.5 G3:.5 F#3:1'), 100, legato=.7)
    mel(S, 'mtpt', b0 + 3, m('r:1 A4:.5 G4:.5 F#4:1 B4:.75'), 92, legato=.7)
    for k, v in enumerate((80, 86, 94)):
        drum(S, t0 + 15.25 + k * .25, LTOM, v)
    return b0 + 4


def gourmand(S, b0):
    """4 bars, 30.4-36.8 s, F major: the Buffet showtune's head in muted trumpet and marimba over a tuba oom-pah."""
    t0 = b0 * 4
    landmark(S, 'gourmand', t0, 0.7, root='F2')
    theme = BUFFET_THEME[:21]
    mel(S, 'mtpt', b0, theme, 100, legato=.72, role='mel')
    mel(S, 'mar', b0, theme, 84, tr=12, legato=.5)
    mel(S, 'glock', b0 + 2, theme[11:21], 46, tr=24, legato=.6)
    for i, sym in enumerate(['F', 'Dm', 'Bb', 'C7']):
        t = t0 + i * 4
        r = bass_note(sym, 'E1')
        tn = voice(sym, 'A3', 3)
        for k in range(4):
            S.r.note('tuba', t + k, .4, r + 12 + (7 if k % 2 else 0), 86)
            bass(S, t + k, .4, r + 12 + (7 if k % 2 else 0), 80)
            mchord(S, 'pizz', t + k + .5, .22, tn, 64)
            drum(S, t + k + .5, HAT, 52)
            if k % 2 == 1:
                drum(S, t + k, RIM, 78)
        drum(S, t, KICK, 92)
        drum(S, t + 2, KICK, 80)
    mel(S, 'cl', b0 + 3, m('r:2 C5:.5 D5:.5 E5:.5 G5:.5'), 76, legato=.7)
    return b0 + 4


def refusemancer(S, b0):
    """4 bars, 36.8-43.2 s, E Dorian: the Dump jig as plucked triplets (mandolin, pizzicato), one bass rhythm throughout."""
    t0 = b0 * 4
    landmark(S, 'refusemancer', t0, 0.7, root='E2')
    mel(S, 'mand', b0, JIG4, 104, legato=.8, role='mel')
    mel(S, 'pizz', b0, JIG4, 76, legato=.45)
    mel(S, 'fl', b0 + 2, JIG4[24:], 70, tr=12, legato=.7)
    for i, sym in enumerate(['Em', 'D', 'Em', 'A', 'Em', 'D', 'G', 'A']):
        t = t0 + i * 2
        r = bass_note(sym, 'E1')
        tn = voice(sym, 'E3', 3)
        for k in range(2):
            tt = t + k
            bass(S, tt, .5, r + 12 + (7 if k else 0), 96)                  # the same rhythm every beat: bass, then two plucks
            bass(S, tt + 2 / 3, .25, r + 12 + (7 if k else 0), 70)
            mchord(S, 'nylon', tt + 1 / 3, .2, tn, 60, spread=.008)
            mchord(S, 'nylon', tt + 2 / 3, .2, tn[1:], 66, spread=.008)
            drum(S, tt, CONGA_LO if k == 0 else BONGO_LO, 84 if k == 0 else 70)
            for q in range(3):
                drum(S, tt + q / 3, TAMB, 56 if q == 0 else 38)
    drum(S, t0 + 15, LTOM, 90)
    bass(S, t0 + 15, .8, 'E2', 98)
    return b0 + 4


def office(S, t0, stop, back, end, name='office', organ_beats=2.5, head_at=None):
    """The Necrocrat office from beat t0: clock ticks and a brief organ chord; the D.N.A. head on harpsichord; a dead stop at
    `stop`; the clock alone returns at `back` and runs to `end` minus one dry beat."""
    S.marks[name] = t0
    S.r.note('timp', t0, 1, p('C2'), 96, human=False)
    drum(S, t0, KICK, 100)
    mchord(S, 'organ', t0, organ_beats, ['C3', 'G3', 'C4', 'Eb4', 'G4'], 84)
    mnote(S, 'bell', t0, 3, 'C4', 76, human=False)
    n = int(round((stop - t0) * 2))
    for k in range(n):
        tick(S, t0 + k * .5, k % 2 == 0, 100)
    for k in range(int(stop - t0)):
        if k % 2 == 0:
            bass(S, t0 + k, .6, 'C2' if k % 4 == 0 else 'G1', 86)
    if head_at is not None:
        beats = stop - head_at
        head = DNA_HEAD if beats >= 4 else DNA_HEAD[:3]
        bar, beat = divmod(head_at, 4)
        for tr, v in ((12, 104), (0, 90)):
            mel(S, 'hpsi', int(bar), head, v, tr=tr, legato=.8, beat=beat, role='mel' if tr == 12 else None)
        mel(S, 'bsn', int(bar), head, 84, tr=-12, legato=.7, beat=beat)
        mel(S, 'organ', int(bar), head, 66, legato=.9, beat=beat)
        q = stop - .5                                                       # the question left hanging: a diminished climb
        for k, nn in enumerate(('D5', 'F5', 'Ab5', 'B5')):
            mnote(S, 'hpsi', q + k * .125, .12, nn, 100)
    S.silences.append((stop, back))
    S.marks['stop'] = stop
    S.marks['clock_back'] = back
    k = 0
    t = back
    while t < end - 1 - 1e-6:                                               # the last beat stays empty and dry
        tick(S, t, k % 2 == 0, 92)
        t += .5
        k += 1
    for tt in np.arange(back, end - 2, 4):
        bass(S, tt, .5, 'C2', 72)


def modes(S, b0):
    """6 bars, 51.2-60.8 s: Draft restarts the pulse (2 bars), the Puzzle is the clock (2 bars), the band is back at 57.6 for
    the chain with two soft pitched replies (2 bars)."""
    t0 = b0 * 4
    landmark(S, 'draft', t0, 0.7)
    for i, rt in enumerate(['D2', 'Bb1']):
        t = t0 + i * 4
        for k in range(8):
            bass(S, t + k * .5, .35, p(rt) + (12 if k % 4 == 3 else 0), 92 + (8 if k % 2 == 0 else -6))
            drum(S, t + k * .5, SHAKER, 50 + (8 if k % 2 == 0 else 0))
        drum(S, t, KICK, 96)
        drum(S, t + 2, KICK, 84)
        drum(S, t + 1, RIM, 70)
        drum(S, t + 3, RIM, 74)
    for k, (lo, hi) in enumerate((('D5', 'A5'), ('F5', 'A5'), ('D5', 'Bb5'), ('F5', 'C6'))):     # three choices and a swap
        mnote(S, 'pizz', t0 + k * 2, .3, lo, 84)
        mnote(S, 'pizz', t0 + k * 2 + .5, .3, hi, 88)
        mnote(S, 'mar', t0 + k * 2 + .5, .3, hi, 66)
    # the Puzzle: the clock, a low bassoon thinking, pizzicato climbing by half steps
    t = t0 + 8
    S.marks['puzzle'] = t
    for k in range(16):
        tick(S, t + k * .5, k % 2 == 0, 88)
    S.r.note('timp', t, 1, p('D2'), 80, human=False)
    for k, nn in enumerate(('D3', 'Eb3', 'E3', 'F3')):
        bass(S, t + k * 2, .8, p(nn) - 12, 84)
        mnote(S, 'bsn', t + k * 2, 1.4, nn, 76)
    for k, nn in enumerate(('A4', 'Bb4', 'B4', 'C5', 'C#5', 'D5', 'Eb5', 'E5')):
        mnote(S, 'pizz', t + k + .5, .25, nn, 60 + 4 * k)
    for k, v in enumerate((76, 84, 94, 106)):
        drum(S, t + 7 + k * .25, CONGA_HI if k < 2 else CONGA_LO, v)
    # the band is back (57.6): bass, kit, and two soft pitched replies
    t = t0 + 16
    landmark(S, 'band_back', t, 0.9)
    for i, rt in enumerate(['D2', 'A1']):
        tt = t + i * 4
        for b in (0, 1.5, 2, 3.5):
            drum(S, tt + b, KICK, 106 if b == 0 else 92)
        for b in (1, 3):
            drum(S, tt + b, SNARE, 98)
        for k in range(8):
            drum(S, tt + k * .5, HAT, 54 + (10 if k % 2 == 0 else 0))
            bass(S, tt + k * .5, .4, p(rt) + (12 if k % 4 == 3 else 0), 100 + (6 if k % 2 == 0 else -6))
        mchord(S, 'spic', tt, .3, voice('Dm' if i == 0 else 'A', 'D3', 3), 76)
        mchord(S, 'spic', tt + 1.5, .3, voice('Dm' if i == 0 else 'A', 'D3', 3), 70)
    for tt, lo, hi in ((t + 2, 'F5', 'A5'), (t + 6, 'E5', 'A5')):           # the two replies
        for ch, tr, v in (('mar', 0, 80), ('glock', 12, 52), ('pizz', 0, 80)):
            mnote(S, ch, tt, .4, p(lo) + tr, v)
            mnote(S, ch, tt + .5, .8, p(hi) + tr, v + 4)
    for k in range(8):                                                       # the pickup into the giant
        drum(S, t + 7 + k * .125, MTOM if k < 4 else LTOM, 54 + 3 * k)
    mel(S, 'tbn', b0 + 5, m('r:3 A3:.5 C#4:.5'), 96, legato=.7)
    return b0 + 6


def tutti_bar(S, t, sym, vel, beats=4):
    r = bass_note(sym, 'E1')
    for b in (0, .75, 1.5, 2, 2.75, 3.5):
        if b < beats:
            drum(S, t + b, KICK, vel + (4 if b in (0, 2) else -10))
    for b in (1, 3):
        if b < beats:
            drum(S, t + b, SNARE, vel)
    for k in range(int(beats * 2)):
        drum(S, t + k * .5, OHAT if k % 4 == 3 else HAT, vel - 46 + (10 if k % 2 == 0 else 0))
        bass(S, t + k * .5, .4, r + 12 + (12 if k % 4 == 3 else 0), vel - 8 + (6 if k % 2 == 0 else -6))
    S.r.note('tuba', t, .9, r + 12, vel - 18)
    tn = voice(sym, 'D4', 3)
    for k in range(int(beats)):                                             # short strings: an 8th and two 16ths, never held
        mnote(S, 'spic', t + k, .3, tn[2] if k % 2 == 0 else tn[1], vel - 26)
        mnote(S, 'spic', t + k + .5, .15, tn[0], vel - 38)
        mnote(S, 'spic', t + k + .75, .15, tn[0], vel - 34)
    for b, d in ((0, .8), (1.5, .4)):
        if b < beats:
            mchord(S, 'tbn', t + b, d, voice(sym, 'D3', 3), vel - 22)
    mchord(S, 'pizzlo', t, .4, voice(sym, 'D3', 3), vel - 20)


def attack(S, b0, nbars):
    """The only tutti: the motif in full over the army (3 bars on Steam: 60.8-65.6; 1 bar on social: 24.0-25.6)."""
    t0 = b0 * 4
    landmark(S, 'attack', t0, 0.9)
    drum(S, t0, CRASH, 84, 2)
    if nbars >= 3:
        prog = ['Dm', 'F', 'Gm A']
        line = MOT[:5] + m('A4:2 C5:.5 D5:.5 E5:.5 F5:.5') + m('G5:1 F5:.5 E5:.5 A5:1 C#6:1')
    else:
        prog = ['Dm A']
        line = m('D4:1 A4:.5 G4:.5 F4:.5 E4:.5 A4:.5 C#5:.5')
    for i, spec in enumerate(prog):
        syms = spec.split()
        q = 4.0 / len(syms)
        for j, sym in enumerate(syms):
            tutti_bar(S, t0 + i * 4 + j * q, sym, 98, beats=q)
        if i > 0:
            landmark(S, f'attack_bar{i + 1}', t0 + i * 4, 0.75, root=bass_note(syms[0], 'D2'))
    for ch, tr, v, lg in (('tpt', 12, 80, .8), ('hn', 0, 84, .85), ('fl', 24, 72, .8), ('xylo', 12, 66, .5), ('pizz', 12, 88, .5), ('mtpt', 12, 70, .7)):
        mel(S, ch, b0, line, v, tr=tr, legato=lg, role='mel' if ch == 'tpt' else None)
    last = t0 + nbars * 4
    for k in range(8):
        drum(S, last - 1 + k * .125, SNARE if k % 2 == 0 else MTOM, 62 + 3 * k)
    return b0 + nbars


def logo(S, b0):
    """3 bars: the hit with the logo (D major), a short ring, the small comic reply in glockenspiel + pizzicato, then decay."""
    t = b0 * 4
    landmark(S, 'logo', t, 0.88)
    drum(S, t, CRASH, 92, 3)
    drum(S, t, SNARE, 90)
    bass(S, t, 2.5, 'D1', 96, human=False)
    S.r.note('cb', t, 2.5, p('D2'), 88, human=False)
    S.r.note('tuba', t, 1.5, p('D2'), 84, human=False)
    for ch, notes, v, d in (('tpt', ['A4', 'D5', 'F#5'], 80, 1.0), ('hn', ['D4', 'F#4', 'A4'], 84, 2.5), ('tbn', ['D3', 'A3', 'D4'], 82, 1.4),
                            ('spic', ['D4', 'A4', 'D5', 'F#5'], 80, .6), ('pizz', ['D4', 'A4', 'D5', 'F#5'], 86, .5),
                            ('pizzlo', ['D3', 'A3'], 86, .5), ('xylo', ['D6'], 70, .4), ('glock', ['D6', 'A6'], 60, 1.5), ('fl', ['D6'], 70, 1.0)):
        mchord(S, ch, t, d, notes, v)
    mnote(S, 'bell', t, 3, 'D4', 80, human=False)
    S.m.ramp('hn', b0 + .25, .45, 127, 40)
    # the comic reply (one bar later): D A G F# ... and a button
    tag = m('D5:.5 A5:.5 G5:.5 F#5:.5')
    S.m.set_cc('hn', t + 3.9, 100)
    mel(S, 'glock', b0 + 1, tag, 88, tr=12, legato=.9, arc=False, role='mel')
    mel(S, 'pizz', b0 + 1, tag, 104, legato=.5, arc=False)
    mel(S, 'xylo', b0 + 1, tag, 70, legato=.4, arc=False)
    tb = (b0 + 1) * 4 + 3
    S.marks['reply'] = (b0 + 1) * 4
    S.marks['button'] = tb
    mchord(S, 'pizz', tb, .4, ['D3', 'A3', 'D4', 'F#4', 'D5'], 96)
    mnote(S, 'glock', tb, 1, 'D6', 84)
    bass(S, tb, .5, 'D2', 104, human=False)
    S.r.note('timp', tb, .8, p('D2'), 84, human=False)
    drum(S, tb, KICK, 96)
    return b0 + 3


def compose(kind):
    if kind == 'steam':
        S = Stems(44, seed=4031)
        b = hook(S, 0)                              # bars 1-5    0.0 -  8.0
        b = town(S, b, 5)                           # bars 6-10   8.0 - 16.0
        b = reward(S, b)                            # bars 11-15 16.0 - 24.0
        b = beefcake(S, b)                          # bars 16-19 24.0 - 30.4
        b = gourmand(S, b)                          # bars 20-23 30.4 - 36.8
        b = refusemancer(S, b)                      # bars 24-27 36.8 - 43.2
        office(S, b * 4, stop=116, back=120, end=128, head_at=112)      # bars 28-32 43.2 - 51.2; stop 46.4, clock back 48.0
        b = modes(S, b + 5)                         # bars 33-38 51.2 - 60.8
        b = attack(S, b, 3)                         # bars 39-41 60.8 - 65.6
        b = logo(S, b)                              # bars 42-44 65.6 - 70.4
    else:
        S = Stems(19, seed=4031)             # the same seed: the hook is note for note the Steam hook
        b = hook(S, 0)                              # bars 1-5    0.0 -  8.0 (the same material as the Steam cut)
        b = town(S, b, 2)                           # bars 6-7    8.0 - 11.2
        t = b * 4
        pulse(S, t, 8, 'D2', 84)                    # bars 8-9   11.2 - 14.4: the reward
        signature(S, t, 1, 'pick')                  # 11.2
        signature(S, t + 4, 2, 'deck')              # 12.8
        signature(S, t + 8, 3, 'summon')            # 14.4 (bar 10)
        pulse(S, t + 10, 4, 'D2', 92, conga=False)  # a build to 16.8
        for k in range(8):
            drum(S, t + 12 + k * .25, CONGA_HI if k % 2 else CONGA_LO, 66 + 6 * k)
        mel(S, 'bsn', b + 2, m('r:2 D3:.5 E3:.5 | F3:.5 G3:.5'), 84, legato=.6)
        office(S, 42, stop=49, back=52, end=60, head_at=46)             # office 16.8, spell 18.4, break 19.6, clock back 20.8
        b = attack(S, 15, 1)                        # bar 16     24.0 - 25.6
        b = logo(S, b)                              # bars 17-19 25.6 - 30.4
    assert b == S.bars, (b, S.bars)
    return S


# ---------------------------------------------------------------- render
def shape(x, S, N, clock=False):
    """The printed breaks: digital silence in each stop window (from 45 ms after the stop), the dip before the impact, and the
    decay to silence over the last 0.4 s."""
    g = np.ones(len(x))
    for s0, s1 in S.silences:
        a = int((s0 * BEAT + 0.012) * SR)
        b = int((s0 * BEAT + 0.045) * SR)
        c = int((s1 * BEAT - 0.002) * SR)
        g[a:b] *= 0.5 * (1 + np.cos(np.linspace(0, np.pi, b - a)))
        g[b:c] = 0
    if not clock:
        for a_s, b_s in S.dips:                      # down 30 dB over 30 ms, held, open again exactly at the hit
            a = int((a_s - 0.03) * SR)
            b = int(a_s * SR)
            c = int(b_s * SR)
            g[a:b] *= np.linspace(1, 0.03, b - a)
            g[b:c] *= 0.03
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
    tag = 'V4-STEAM' if kind == 'steam' else 'V4-SOCIAL'
    raw = {}
    with tempfile.TemporaryDirectory() as tmp:
        for name, song, kw in (('melody', S.m, dict(gain=0.5, room=0.6, damp=0.4, level=0.34, polyphony=512)),
                               ('melody2', S.x, dict(gain=0.5, room=0.6, damp=0.4, level=0.34, polyphony=512)),
                               ('rhythm', S.r, dict(gain=0.5, room=0.45, damp=0.4, level=0.24, polyphony=512)),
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
        g = np.ones(len(x))                           # the stop, before the hall: no tail runs under the break and comes back after it
        for s0, s1 in S.silences:
            a0, b0 = int((s0 * BEAT + 0.012) * SR), int((s0 * BEAT + 0.045) * SR)
            g[a0:b0] *= 0.5 * (1 + np.cos(np.linspace(0, np.pi, b0 - a0)))
            g[b0:int((s1 * BEAT - 0.002) * SR)] = 0
        return x * g[:, None]

    melody = R.hall(fit(raw['melody']) + fit(raw['melody2']), seed=3, length=1.5, dry=0.94, wet=0.16)[:N]
    rhythm = R.hall(fit(raw['rhythm']), seed=5, length=0.9, dry=0.97, wet=0.07)[:N]
    clock = R.hall(fit(raw['clock']), seed=7, length=0.7, dry=0.97, wet=0.08)[:N] * 0.9
    hp_b, hp_a = ss.butter(2, 28 / (SR / 2), 'high')
    stems = {'melody': shape(ss.lfilter(hp_b, hp_a, melody, axis=0) * 1.0, S, N),
             'rhythm': shape(ss.lfilter(hp_b, hp_a, rhythm, axis=0) * 1.1, S, N),
             'clock': shape(clock, S, N, clock=True)}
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
        pad = np.zeros((int(0.2 * SR), 2))                # padded, so the limiter's smoothing has no edge at time 0
        lim = R.limit(np.vstack([pad, mix, pad]), PEAK_MAX - 0.3, circular=False, release=0.12)[len(pad):len(pad) + len(mix)]
        num = np.abs(lim).max(axis=1)
        den = np.abs(mix).max(axis=1)
        env = np.where(den > 1e-5, num / np.maximum(den, 1e-9), 1.0)
        env = np.minimum(1.0, env)
        limited_db = max(limited_db, float(-20 * np.log10(env.min())))
        if os.environ.get('V4_DEBUG'):
            red = -20 * np.log10(np.maximum(env, 1e-6))
            for k in range(0, len(red), int(0.4 * SR)):
                r = red[k:k + int(0.4 * SR)].max()
                if r > 1.5:
                    print(f'   limiter {r:4.1f} dB at {k / SR:6.2f} s (beat {k / SR / BEAT:.0f})')
        stems = {k: v * env[:, None] for k, v in stems.items()}
    stems = {k: shape(v, S, N, clock=(k == 'clock')) for k, v in stems.items()}
    mix = stems['melody'] + stems['rhythm'] + stems['clock']
    write_wav(mix, os.path.join(OUT, f'{tag}-score.wav'), ff)
    for k, v in stems.items():
        write_wav(v, os.path.join(OUT, f'{tag}-{k}.wav'), ff)
    subprocess.run([ff, '-v', 'error', '-y', '-i', os.path.join(OUT, f'{tag}-score.wav'), '-c:a', 'libvorbis', '-q:a', '7', '-ar', str(SR),
                    os.path.join(OUT, f'{tag}-score.ogg')], check=True)
    marks = {k: round(v * BEAT, 4) for k, v in sorted(S.marks.items(), key=lambda kv: kv[1])}
    info = dict(cut=kind, bars=S.bars, samples=N, seconds=N / SR, lead_in_samples=lead, limiter_max_reduction_db=round(limited_db, 2),
                silences=[[round(a * BEAT, 4), round(b * BEAT, 4)] for a, b in S.silences], dips=S.dips, marks=marks)
    with open(os.path.join(OUT, f'{tag}-marks.json'), 'w', encoding='utf8') as f:
        json.dump(info, f, indent=1)
    print(f'{tag}: {N / SR:.3f} s ({N} samples), lead-in trimmed {lead} samples, {R.lufs(mix):.2f} LUFS, TP {R.true_peak_db(mix):.2f} dB, '
          f'limiter reduction at most {limited_db:.1f} dB')
    return S, mix


if __name__ == '__main__':
    kinds = [a for a in sys.argv[1:] if a in ('steam', 'social')] or ['steam', 'social']
    for k in kinds:
        render(k)

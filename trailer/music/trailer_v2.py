"""TRAILER-V2-A: the new trailer cue for The Wayward Path, and its 30 s teaser cut. 150 BPM, 4/4 (a beat = 0.4 s = 24 frames).

    python trailer/music/trailer_v2.py            render both (out/TRAILER-V2-A.wav/.ogg, out/TRAILER-V2-A-TEASER.wav/.ogg)
    python trailer/music/trailer_v2.py full       only the 75.2 s cue
    python trailer/music/trailer_v2.py teaser     only the 30.4 s cue

Written with the game's own score toolkit (tools/music/lib: Song/Score -> MIDI -> FluidSynth + FluidR3_GM, the hall, the rock amp sim)
and the game's own themes:
  * the Crossroads motif / MUS-TITLE tune (D A G F E A ...) - hook and finale (finale second half up a tone, E minor)
  * the MUS-TOWN / MUS-TOWN-BATTLE B strain - the Adventure section
  * the motif head tossed between sections (MUS-TOWN-BATTLE section C) - the Build
  * Gourmand: BUFFET_THEME (showtune + four-on-the-floor); Beefcake: the Gainlands rock motif (lib/rock.py, amp-sim guitars);
    Refusemancer: the Verdant Dump jig (DUMP_JIG_1, as 12/8 triplets); Necrocrat: the D.N.A. theme head (organ, harpsichord, clock ticks)

Three stems (orchestra / band / guitars) are rendered separately and mixed here, so the piece can use two drum kits and more than 16
channels. Time 0 of the file is bar 1 beat 1. Bars in this file count from 0.
"""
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
from lib import Song, m, p, voice, bass_note, transpose, Scale, motif_head, KIT  # noqa: E402
from lib import render as R  # noqa: E402
from lib import rock  # noqa: E402
from lib.zones import BUFFET_THEME, DUMP_JIG_1  # noqa: E402

SR = R.SR
BPM = 150
BEAT = 60.0 / BPM
OUT = os.path.join(HERE, 'out')
TARGET_LUFS = -13.0
CEILING = -1.6          # limiter ceiling (dBTP); the Vorbis encode adds a few tenths, the delivered files stay under -1.0

# ---------------------------------------------------------------- the tunes
MOT = m('D4:1 A4:.5 G4:.5 F4:1.5 E4:.5 | A4:3 C5:.5 D5:.5')            # MUS-TITLE tune bars 1-2 (the Crossroads motif + pickup)
ANS = m('E5:1.5 D5:.5 C5:1 A4:1 | Bb4:1 A4:.5 G4:.5 A4:2')             # bars 3-4
CAD = m('D5:1 E5:.5 F5:.5 G5:1.5 F5:.5 | E5:2 C#5:1 A4:1')             # bars 7-8 (the climbing cadence)
F1_END = m('F4:1 C5:.5 Bb4:.5 A4:1.5 G4:.5 | A4:1 B4:1 D#5:1 F#5:1')   # bar 5 of the tune, then a B7 climb into E minor
TOWN_B = m('F4:1 Bb4:1 D5:2 | C5:1 A4:1 F4:2 | G4:1 Bb4:1 D5:1 C5:1 | C5:1.5 D5:.5 E5:2 '
           '| D5:1 F5:1 E5:1 D5:1 | C5:1 A4:.5 C5:.5 F5:2 | D5:1 C5:1 Bb4:1 G4:1 | A4:2 C#5:1 E5:1')   # MUS-TOWN-BATTLE MEL_B
TOWN_B_PROG = ['Bb', 'F/A', 'Gm', 'C', 'Bb', 'F', 'Gm7', 'A']
DNA_HEAD = m('G4:1 C5:1 Eb5:1 D5:1')                                    # D.N.A. theme, first four notes, one to a beat
JIG = [(n, d * 2 / 3) for n, d in DUMP_JIG_1[:24]]                      # the Dump jig's first 4 bars of 6/8 as two bars of triplets


def parts(spec):
    syms = spec.split()
    q = 4.0 / len(syms)
    return [(i * q, q, sym) for i, sym in enumerate(syms)]


# ---------------------------------------------------------------- stems
class Stems:
    def __init__(self, bars, seed):
        self.bars = bars
        o = self.o = Song('orch', BPM, bars, seed=seed, jitter=0.006)
        for name, inst, pan, rev, vol in (
                ('vln', 'strings', 40, 90, 100), ('spic', 'strings', 30, 70, 92), ('vc', 'cello', 82, 70, 92),
                ('cb', 'contrabass', 90, 60, 104), ('hn', 'horn', 76, 90, 104), ('tpt', 'trumpet', 60, 85, 96),
                ('tbn', 'trombone', 88, 85, 100), ('tuba', 'tuba', 92, 70, 96), ('fl', 'flute', 50, 80, 96),
                ('cl', 'clarinet', 72, 80, 96), ('timp', 'timpani', 64, 70, 112), ('choir', 'choir', 64, 100, 78),
                ('pizz', 'pizz', 70, 60, 100), ('glock', 'glock', 44, 85, 74), ('xylo', 'xylophone', 48, 70, 84),
                ('perc', 'orch_kit', 64, 70, 104)):
            o.channel(name, inst, pan=pan, reverb=rev, vol=vol)
        b = self.b = Song('band', BPM, bars, seed=seed + 1, jitter=0.004)
        for name, inst, pan, rev, vol in (
                ('kit', 'power_kit', 64, 45, 120), ('bass', 'fingered_bass', 64, 20, 116), ('sub', 'synth_bass', 64, 10, 100),
                ('saw', 'saw_lead', 54, 60, 70), ('pad', 'warm_pad', 64, 90, 70), ('hit', 'orch_hit', 64, 80, 92),
                ('organ', 'organ', 58, 95, 96), ('hpsi', 'harpsichord', 46, 70, 100), ('bell', 'church_bell', 64, 100, 100),
                ('fid', 'violin', 36, 75, 110), ('nylon', 'nylon', 80, 55, 104), ('mtpt', 'muted_tpt', 56, 70, 104),
                ('taiko', 'taiko', 64, 70, 118), ('brass', 'brass', 72, 80, 96), ('piano', 'bright_piano', 60, 60, 92)):
            b.channel(name, inst, pan=pan, reverb=rev, vol=vol)
        b.stack_drums = True
        g = self.g = Song('gtr', BPM, bars, seed=seed + 2, jitter=0.004)
        g.channel('gtrL', 30, pan=20, reverb=40, vol=110)
        g.channel('gtrR', 30, pan=108, reverb=40, vol=110)
        g.channel('lead', 29, pan=64, reverb=80, vol=112)
        self.risers = []      # (beat, beats, level)
        self.booms = []       # (beat, power)
        self.stop = None      # (stop beat, re-entry beat)
        self.breaths = []     # (beat, seconds): a short dip just before a hit so it lands harder
        self.marks = {}       # cue name -> beat


# ---------------------------------------------------------------- drum and accompaniment helpers
def kick(S, t, vel=120):
    S.b.note('kit', t, .2, 36, vel, human=False)


def snare(S, t, vel=114):
    S.b.note('kit', t, .2, 38, vel, human=False)


def hat(S, t, vel=70, opened=False):
    S.b.note('kit', t, .15, 46 if opened else 42, vel, human=False)


def toms(S, t, beats, v0=96, v1=120):
    """A tom fill in 16ths running down the kit."""
    n = int(beats * 4)
    for i in range(n):
        S.b.note('kit', t + i * .25, .2, [50, 50, 48, 48, 47, 47, 45, 43][min(7, i * 8 // n)], int(v0 + (v1 - v0) * i / max(1, n - 1)), human=False)


def impact(S, t, sym, power=1.0, boom=True, crash=True):
    """The accent every landmark uses: kick + crash (both kits) + concert bass drum + timpani + taiko + orchestra hit (+ a sub boom)."""
    v = lambda x: max(1, min(127, int(x * power)))  # noqa: E731
    root = bass_note(sym, 'D2')
    kick(S, t, v(127))
    if crash:
        S.b.note('kit', t, 3, 49, v(118), human=False)
        S.o.note('perc', t, 4, KIT['crash'], v(112), human=False)
    S.o.note('perc', t, .5, KIT['bd'], v(124), human=False)
    S.o.note('timp', t, 1.5, root, v(122), human=False)
    S.b.note('taiko', t, 1.0, p('C3'), v(120), human=False)
    S.b.chord('hit', t, .5, [root + 12, root + 19, root + 24], v(104))
    if boom:
        S.booms.append((t, power))


def groove(S, bar, style, vel=112, hats=True):
    t = bar * 4
    if style == 'drive':            # hook: kick 1, 2&, 3, 4&; backbeat; 8th hats
        for b in (0, 1.5, 2, 3.5):
            kick(S, t + b, vel + (6 if b == 0 else -4))
        for b in (1, 3):
            snare(S, t + b, vel)
        for i in range(8):
            hat(S, t + i * .5, vel - 44 + (10 if i % 2 == 0 else 0))
    elif style == 'full':           # finale: a pushing kick, backbeat, 16th hats with open off-beats
        for b in (0, .75, 1.5, 2, 2.75, 3.5):
            kick(S, t + b, vel + (8 if b in (0, 2) else -6))
        for b in (1, 3):
            snare(S, t + b, vel + 4)
        for i in range(16):
            if i % 4 == 2:
                hat(S, t + i * .25, vel - 34, opened=True)
            else:
                hat(S, t + i * .25, vel - 46 + (10 if i % 4 == 0 else 0))
    elif style == 'four':           # four on the floor, claps, open hats off the beat (Buffet / build)
        for b in range(4):
            kick(S, t + b, vel)
            hat(S, t + b + .5, vel - 30, opened=True)
            if hats:
                hat(S, t + b + .25, vel - 48)
                hat(S, t + b + .75, vel - 48)
            if b % 2 == 1:
                S.b.note('kit', t + b, .2, 39, vel - 6, human=False)
                snare(S, t + b, vel - 16)
    elif style == 'light':          # adventure: kick 1 and 3, side stick 2 and 4, 8th hats
        for b in (0, 2, 2.5):
            kick(S, t + b, vel - 14 - (10 if b == 2.5 else 0))
        for b in (1, 3):
            S.b.note('kit', t + b, .2, 37, vel - 8, human=False)
            snare(S, t + b, vel - 34)
        for i in range(8):
            hat(S, t + i * .5, vel - 46 + (10 if i % 2 == 0 else 0))
    elif style == 'double':         # Gainlands: 16th double kick under a backbeat, ride on the beats
        for k in range(16):
            kick(S, t + k * .25, vel - (0 if k % 4 == 0 else 14))
        for b in (1, 3):
            snare(S, t + b, vel + 6)
        for b in range(4):
            S.b.note('kit', t + b, .1, 51, vel - 30, human=False)
    else:
        raise ValueError(style)


def osnare(S, bar, vel):
    """Orchestral snare gallop (dum, da-da) - the adventure-march engine."""
    for k in range(4):
        t = bar * 4 + k
        S.o.note('perc', t, .1, KIT['snare'], vel + (8 if k % 2 == 1 else 0), human=False)
        S.o.note('perc', t + .5, .1, KIT['snare'], vel - 14, human=False)
        S.o.note('perc', t + .75, .1, KIT['snare'], vel - 8, human=False)


def osti(S, t, beats, sym, vel, low='D4', pat='gallop', ch='spic'):
    """Spiccato string engine from absolute beat t: 'gallop' (8th + two 16ths) or '16' (running 16ths)."""
    tn = voice(sym, low, 3)
    for k in range(int(beats)):
        if pat == 'gallop':
            S.o.note(ch, t + k, .3, tn[2] if k % 2 == 0 else tn[1], vel + 8)
            S.o.note(ch, t + k + .5, .15, tn[0], vel - 8)
            S.o.note(ch, t + k + .75, .15, tn[0], vel - 4)
        else:
            for i, ix in enumerate((0, 2, 1, 2)):
                S.o.note(ch, t + k + i * .25, .16, tn[ix], vel + (8 if i == 0 else -6))


def bass8(S, t, beats, sym, vel, orch=True, band=True, sub=False, pop=True):
    """Driving 8th-note bass on the root (octave pops on the last 8th of each half bar)."""
    r = bass_note(sym, 'E1')
    for i in range(int(beats * 2)):
        up = 12 if (pop and i % 4 == 3) else 0
        acc = 8 if i % 2 == 0 else -4
        if orch:
            S.o.note('cb', t + i * .5, .4, r + 12 + up if r + 12 <= p('E2') else r + up, vel + acc)
            if i % 2 == 0:
                S.o.note('vc', t + i * .5, .4, r + 24 if r + 24 <= p('A2') else r + 12, vel - 6)
        if band:
            S.b.note('bass', t + i * .5, .42, r + up, vel + acc)
        if sub:
            S.b.note('sub', t + i * .5, .3, r + 12, vel - 12, human=False)


def stabs(S, t, sym, vel, beats=(0, 1.5, 3), durs=(.9, .4, .6), tpt=False, section=True):
    """Low-brass (and brass-section) chord stabs."""
    for b, d in zip(beats, durs):
        for n in voice(sym, 'D3', 3):
            S.o.note('tbn', t + b, d, n, vel + (6 if b == 0 else 0))
        S.o.note('tuba', t + b, d, bass_note(sym, 'E1') + 12, vel)
        if section:
            S.b.chord('brass', t + b, d, voice(sym, 'G3', 3), vel - 8)
        if tpt:
            S.o.chord('tpt', t + b, d, voice(sym, 'A4', 3), vel - 10)


def tune(S, bar, mel, vel, tpt=12, hn=0, vln=(12,), fl=None, gtr=None, saw=None, fid=None, glock=None, legato=.92, beat=0.0):
    """The melody in unison/octaves. Each argument is a transposition in semitones (None = that voice rests)."""
    if tpt is not None:
        S.o.line('tpt', bar, mel, vel, tr=tpt, legato=legato, beat=beat, role='mel')
    if hn is not None:
        S.o.line('hn', bar, mel, vel - 2, tr=hn, legato=legato, beat=beat)
    for i, tr in enumerate(vln or ()):
        S.o.line('vln', bar, mel, vel - 4 - 10 * i, tr=tr, legato=.98, beat=beat)
    if fl is not None:
        S.o.line('fl', bar, mel, vel - 10, tr=fl, legato=legato, beat=beat)
    if gtr is not None:
        S.g.line('lead', bar, mel, vel - 6, tr=gtr, legato=.97, beat=beat)
    if saw is not None:
        S.b.line('saw', bar, mel, vel - 20, tr=saw, legato=.9, beat=beat)
    if fid is not None:
        S.b.line('fid', bar, mel, vel - 8, tr=fid, legato=.95, beat=beat)
    if glock is not None:
        S.o.line('glock', bar, mel, vel - 30, tr=glock, legato=.9, beat=beat)


# ---------------------------------------------------------------- sections
def hook(S, b0, nbars=6):
    """Bars 1-6: the hit and the Crossroads tune over a galloping drive. Accents on bars 3 and 5."""
    prog = ['Dm', 'Bb', 'C', 'Gm A', 'Gm', 'A'][:nbars]
    S.marks['hook'] = b0 * 4
    impact(S, b0 * 4, 'Dm', 1.0)
    for i, spec in enumerate(prog):
        bar = b0 + i
        for off, beats, sym in parts(spec):
            t = bar * 4 + off
            bass8(S, t, beats, sym, 104)
            osti(S, t, beats, sym, 88, low='D4')
            S.o.chord('choir', t, beats, voice(sym, 'D4', 3), 66)
            if beats == 4:
                stabs(S, t, sym, 96)
            else:
                stabs(S, t, sym, 96, beats=(0, 1.5), durs=(.9, .4))
        groove(S, bar, 'drive', 114)
        osnare(S, bar, 70)
        if i in (2, 4):
            impact(S, bar * 4, spec.split()[0], 0.86, boom=False)
        S.o.note('timp', bar * 4 + 2.5, .5, bass_note(spec.split()[-1], 'D2'), 84)
        S.o.note('timp', bar * 4 + 3, .5, bass_note(spec.split()[-1], 'D2'), 92)
    tune(S, b0, MOT + ANS, 108, tpt=12, hn=0, vln=(12, 0), fl=12)
    if nbars >= 6:
        tune(S, b0 + 4, CAD, 110, tpt=0, hn=-12, vln=(12, 0), fl=12)
    # the last bar hands over: tom fill and a snare push
    last = (b0 + nbars - 1) * 4
    toms(S, last + 3, 1, 96, 122)
    S.o.snare_roll(last + 2, 2, 60, 108, rate=4)
    return b0 + nbars


def adventure(S, b0):
    """Bars 7-14: the town tune's B strain travelling - woodwinds forward, oom-pah bass, light kit, the pulse kept."""
    S.marks['adventure'] = b0 * 4
    fills = {0: m('F5:.5 D5:.5 Bb4:.5'), 1: m('C5:.5 A4:.5 C5:.5'), 3: m('G5:.5 E5:.5 C5:.5'), 5: m('A5:.5 F5:.5 C5:.5')}
    S.o.note('perc', b0 * 4, 3, KIT['crash2'], 84, human=False)
    kick(S, b0 * 4, 118)
    S.o.note('timp', b0 * 4, 1, p('Bb2'), 96, human=False)
    for i, sym in enumerate(TOWN_B_PROG):
        bar = b0 + i
        t = bar * 4
        second = i >= 4
        r = bass_note(sym, 'E1')
        tn = voice(sym, 'F3', 3)
        for k in range(4):                          # oom-pah: bass on the beat, chord on the off-beat
            bn = r + (7 if k == 2 else 0)
            S.o.note('tuba', t + k, .45, bn + 12, 84)
            S.o.note('cb', t + k, .45, bn + 12, 86)
            S.b.note('bass', t + k, .45, bn, 92)
            for n in tn:
                S.o.note('pizz', t + k + .5, .3, n + 12, 80)
            S.b.chord('piano', t + k + .5, .25, [n + 12 for n in tn], 62)
            S.o.note('perc', t + k + .5, .1, KIT['tamb'], 70 if second else 58, human=False)
        groove(S, bar, 'light', 110 if second else 104)
        if second:
            osti(S, t, 4, sym, 70, low='F4')
            osnare(S, bar, 52)
            S.o.chord('hn', t, 4, voice(sym, 'F3', 3)[:2], 64)
        if i in fills:
            S.o.line('xylo', bar, fills[i], 86, beat=2.5, legato=.6)
            S.o.line('pizz', bar, fills[i], 80, beat=2.5, tr=-12, legato=.6)
    S.o.line('fl', b0, TOWN_B, 104, tr=12, legato=.9, role='mel')
    S.o.line('cl', b0, TOWN_B, 98, legato=.9)
    S.o.line('glock', b0, TOWN_B[:10], 62, tr=24, legato=.8)
    half = TOWN_B[10:]
    S.o.line('vln', b0 + 4, half, 86, tr=12, legato=.97)
    S.o.line('xylo', b0 + 4, half, 72, tr=12, legato=.5)
    S.o.line('glock', b0 + 4, half, 66, tr=24, legato=.8)
    S.o.line('tpt', b0 + 6, half[-8:], 78, legato=.9)
    S.o.note('perc', (b0 + 4) * 4, 3, KIT['crash2'], 70, human=False)
    end = (b0 + 7) * 4
    S.o.snare_roll(end + 2, 2, 50, 96, rate=4)
    S.o.run('fl', b0 + 7, 'E5', 'A6', Scale('D4', 'harmonic'), 80, step=.125, beat=2.625, crescendo=20)
    return b0 + 8


def build(S, b0):
    """Bars 15-22: drops to a pulse and stacks layers (the motif head tossed around); lift at bar 19; riser and fill in bar 22."""
    S.marks['build'] = b0 * 4
    prog = ['Dm', 'C', 'Bb', 'A', 'Bb', 'C', 'Dsus4', 'A']
    heads = [('hn', 'D4', 'minor'), ('cl', 'C5', 'major'), ('tpt', 'Bb4', 'major'), ('fl', 'A5', 'major'),
             ('tpt', 'Bb4', 'major'), ('tpt', 'C5', 'major'), ('tpt', 'D5', 'minor')]
    kick(S, b0 * 4, 122)
    S.o.note('timp', b0 * 4, 1.5, p('D2'), 110, human=False)
    S.b.note('taiko', b0 * 4, 1, p('C3'), 110, human=False)
    for i, sym in enumerate(prog):
        bar = b0 + i
        t = bar * 4
        lvl = i / 7.0
        lift = i >= 4
        bass8(S, t, 4, sym, int(84 + 24 * lvl), sub=lift)
        osti(S, t, 4, sym, int(64 + 26 * lvl), low='D4' if lift else 'D3', pat='16')
        for k in range(4):                           # the kit grows: kick -> + hats -> + backbeat -> full
            kick(S, t + k, int(96 + 22 * lvl))
            hat(S, t + k + .5, int(54 + 24 * lvl), opened=lift)
            if i >= 1:
                hat(S, t + k + .25, int(40 + 20 * lvl))
                hat(S, t + k + .75, int(40 + 20 * lvl))
        if i >= 2 and i < 6:
            for b in (1, 3):
                snare(S, t + b, int(88 + 26 * lvl))
        if i >= 2:
            osti(S, t, 4, sym, int(60 + 24 * lvl), low='D3' if lift else 'D2', pat='gallop', ch='pizz')
            S.o.chord('hn', t, 4, voice(sym, 'F3', 3), int(60 + 30 * lvl))
        if i < 4:                                    # collecting: glockenspiel coins on the off-beats
            tn = voice(sym, 'D6', 3)
            for k, b in enumerate((.5, 1.5, 2.5, 3.5) if i else (1.5, 3.5)):
                S.o.note('glock', t + b, .2, tn[k % 3], 66)
                S.o.note('glock', t + b + .25, .2, tn[(k + 1) % 3], 58)
        if lift:
            S.o.chord('tbn', t, 4, voice(sym, 'D3', 3), int(70 + 34 * lvl))
            S.b.chord('brass', t, 4, voice(sym, 'G3', 3), int(60 + 36 * lvl))
            S.o.chord('choir', t, 4, voice(sym, 'D4', 3), int(60 + 20 * lvl))
            S.o.note('timp', t, 1, bass_note(sym, 'D2'), int(90 + 20 * lvl), human=False)
            S.o.note('timp', t + 2, 1, bass_note(sym, 'D2'), int(80 + 20 * lvl), human=False)
            for k in range(16):
                S.o.note('perc', t + k * .25, .1, KIT['tamb'], 56 + (14 if k % 4 == 0 else 0), human=False)
        if i < len(heads):
            ch, tonic, mode = heads[i]
            hd = motif_head(tonic, mode, rhythm=(1, .5, 2.5))
            S.o.line(ch, bar, hd, int(88 + 20 * lvl), legato=.92, role='mel')
            if lift:
                S.o.line('vln', bar, hd, int(84 + 20 * lvl), tr=12, legato=.97)
                S.o.line('hn', bar, hd, int(80 + 20 * lvl), tr=-12, legato=.92)
    lift_t = (b0 + 4) * 4
    S.marks['build_lift'] = lift_t
    impact(S, lift_t, 'Bb', 0.9, boom=False)
    # bars 21-22: snare build, timpani roll, noise riser, string rip, tom fill
    t6 = (b0 + 6) * 4
    for k in range(8):
        snare(S, t6 + k * .5, 80 + 3 * k)
    for k in range(8):
        snare(S, t6 + 4 + k * .25, 96 + 2 * k)
    for k in range(16):
        snare(S, t6 + 6 + k * .125, min(127, 104 + k * 1.5))
    toms(S, t6 + 7, 1, 104, 126)
    S.o.timp_roll(t6 + 4, 4, 'A2', 60, 124)
    S.o.snare_roll(t6 + 4, 4, 50, 116, rate=8)
    S.o.line('vln', b0 + 7, m('A5:2'), 100, legato=1.0)
    S.o.run('vln', b0 + 7, 'A4', 'A6', Scale('D4', 'harmonic'), 92, step=.125, beat=2.125, crescendo=30)
    S.o.run('fl', b0 + 7, 'A5', 'A6', Scale('D4', 'harmonic'), 86, step=.25, beat=2.0, crescendo=24)
    S.o.ramp('tbn', b0 + 6, 2, 84, 127)
    S.o.set_cc('tbn', (b0 + 8) * 4, 100)
    S.risers.append((t6, 8, 0.9))
    S.breaths.append(((b0 + 8) * 4, 0.07))
    return b0 + 8


def paths(S, b0):
    """Bars 23-30: four 2-bar colours (Gourmand, Beefcake, Refusemancer, Necrocrat), then the dead stop on bar 30 beat 1."""
    # ---- Gourmand: the Buffet showtune (F major) over four on the floor, tuba oom-pah, muted trumpet + clarinet + xylophone
    g = b0
    S.marks['gourmand'] = g * 4
    impact(S, g * 4, 'F', 0.95)
    mel = BUFFET_THEME[:11]
    S.b.line('mtpt', g, mel, 112, legato=.85, role='mel')
    S.o.line('cl', g, mel, 104, legato=.85)
    S.o.line('xylo', g, mel, 92, tr=12, legato=.5)
    S.o.line('tpt', g, mel, 92, legato=.8)
    S.o.line('glock', g, mel, 60, tr=24, legato=.7)
    for i, sym in enumerate(['F', 'Dm']):
        t = (g + i) * 4
        groove(S, g + i, 'four', 116)
        r = bass_note(sym, 'E1')
        tn = voice(sym, 'A3', 3)
        for k in range(4):
            S.o.note('tuba', t + k, .45, r + 12 + (7 if k % 2 else 0), 96)
            S.b.note('bass', t + k, .45, r + (7 if k % 2 else 0), 104)
            S.b.note('sub', t + k + .5, .3, r + 12, 96, human=False)
            S.b.chord('piano', t + k + .5, .25, tn, 84)
            S.o.chord('pizz', t + k + .5, .25, tn, 80)
        for b, d in ((0, .4), (2.5, .3), (3, .5)):      # big-band hits
            S.b.chord('brass', t + b, d, voice(sym, 'A3', 4), 104)
            S.o.chord('tbn', t + b, d, voice(sym, 'F3', 3), 96)
    toms(S, (g + 1) * 4 + 3.5, .5, 108, 120)

    # ---- Beefcake: the Gainlands motif (E minor) - amp-sim guitars, double kick, saw lead, brass hits
    k0 = b0 + 2
    S.marks['beefcake'] = k0 * 4
    impact(S, k0 * 4, 'Em', 1.0)
    lead = transpose(rock.MOTIF[:6], 12)
    S.g.line('lead', k0, lead, 118, legato=.97, role='mel')
    S.b.line('saw', k0, lead, 96, legato=.9)
    S.o.line('tpt', k0, lead, 100, legato=.9)
    S.o.line('hn', k0, lead, 100, tr=-12, legato=.9)
    for bar, half in ((k0, [('E', 4)]), (k0 + 1, [('C', 2), ('D', 2)])):
        groove(S, bar, 'double', 108)
        off = 0.0
        for rt, beats in half:
            t = bar * 4 + off
            pat = [h for h in rock.GALLOP if h[0] < beats]
            for tt, d, acc in pat:
                notes = rock.power(rt) if acc else [rock.root(rt), rock.root(rt) + 7]
                for ch, o2 in (('gtrL', 0.0), ('gtrR', 0.012)):
                    S.g.chord(ch, t + tt + o2, d * (0.95 if acc else 0.45), notes, 94 + (14 if acc else -6))
                S.b.note('bass', t + tt, d * .9, rock.root(rt) - 12 if rock.root(rt) - 12 >= p('E1') else rock.root(rt), 112)
            S.b.chord('brass', t, .6, rock.BRASS_HITS[rt], 108)
            S.o.chord('tbn', t, .6, rock.BRASS_HITS[rt][:3], 100)
            off += beats
    S.b.note('kit', k0 * 4 + 4, 2, 49, 110, human=False)
    toms(S, (k0 + 1) * 4 + 3, 1, 108, 124)

    # ---- Refusemancer: the Dump jig (E Dorian) as triplets - fiddle + flute, strummed nylon, tambourine, pizzicato, chimes
    j = b0 + 4
    S.marks['refusemancer'] = j * 4
    impact(S, j * 4, 'Em', 0.95)
    S.b.note('bell', j * 4, 2, p('E5'), 96, human=False)
    S.b.line('fid', j, JIG, 118, legato=.9, role='mel')
    S.o.line('fl', j, JIG, 104, tr=12, legato=.85)
    S.o.line('xylo', j, JIG, 74, legato=.5)
    for i, sym in enumerate(['Em', 'D', 'Em', 'A']):
        t = j * 4 + i * 2
        r = bass_note(sym, 'E1')
        tn = voice(sym, 'E3', 4)
        for k in range(2):
            tt = t + k
            S.o.note('cb', tt, .4, r + 12 + (7 if k else 0), 96)
            S.o.note('pizz', tt, .4, r + 24 + (7 if k else 0), 96)
            S.b.note('bass', tt, .4, r + (7 if k else 0), 96)
            kick(S, tt, 110 if k == 0 else 96)
            S.o.note('perc', tt, .3, KIT['bd'], 92, human=False)
            S.b.chord('nylon', tt, .3, tn, 100, spread=.01)                # strum: down, (rest), up
            S.b.chord('nylon', tt + 2 / 3, .25, tn[1:], 84, spread=.008)
            for q in range(3):
                S.o.note('perc', tt + q / 3, .1, KIT['tamb'], 84 if q == 0 else 62, human=False)
            S.b.note('kit', tt + 2 / 3, .1, 37, 84, human=False)
        S.o.chord('hn', t, 2, voice(sym, 'E3', 3)[:2], 70)
    S.b.note('kit', j * 4 + 4, .3, 38, 100, human=False)

    # ---- Necrocrat: the D.N.A. theme head (C minor) - organ, harpsichord, choir, low brass, a ticking clock. One bar, then nothing.
    n0 = b0 + 6
    t = n0 * 4
    S.marks['necrocrat'] = t
    impact(S, t, 'Cm', 0.95, crash=False)
    S.b.note('bell', t, 3, p('C4'), 118, human=False)
    S.b.note('bell', t, 3, p('C3'), 110, human=False)
    for q in range(8):
        S.o.note('perc', t + q * .5, .1, 76 if q % 2 == 0 else 77, 104 if q % 2 == 0 else 84, human=False)
    for tr, v in ((0, 118), (12, 104), (-12, 104)):
        S.b.line('organ', n0, DNA_HEAD, v, tr=tr, legato=.9, role='mel')
    S.b.line('hpsi', n0, DNA_HEAD, 112, tr=12, legato=.8)
    S.o.line('choir', n0, DNA_HEAD, 92, legato=.95)
    S.o.line('cl', n0, DNA_HEAD, 96, tr=-12, legato=.9)
    for b, sym in ((0, 'Cm'), (1, 'Cm'), (2, 'Cm'), (3, 'G7')):
        r = bass_note(sym, 'G1')
        if b in (0, 3):
            S.o.note('tuba', t + b, .8, r, 108)
            S.o.note('cb', t + b, .8, r, 108)
            S.b.note('bass', t + b, .8, r, 108)
            S.o.note('timp', t + b, .8, r + 12, 110, human=False)
            kick(S, t + b, 116)
        else:
            S.b.chord('organ', t + b, .5, voice(sym, 'G3', 3), 84)
            S.o.chord('pizz', t + b, .3, voice(sym, 'G3', 3), 90)
        S.o.chord('tbn', t + b, .7, voice(sym, 'C3', 3), 96 if b in (0, 3) else 70)
    S.b.line('hpsi', n0, m('D5:.25 F5:.25 Ab5:.25 B5:.25'), 110, beat=3, legato=.8)      # the question left hanging
    S.stop = (t + 4, t + 8)
    S.marks['stop'] = t + 4
    return b0 + 8


def theme_bar(S, t, beats, sym, vel, lift=False, low='D4', held=False):
    """One finale chord slot: bass, 16th strings, stabs, choir, timpani (+ the Path colours after the lift)."""
    bass8(S, t, beats, sym, vel, sub=True)
    osti(S, t, beats, sym, vel - 14, low=low, pat='16')
    S.o.chord('choir', t, beats, voice(sym, 'D4', 4), vel - 30)
    S.b.chord('pad', t, beats, voice(sym, 'D4', 3), vel - 34)
    if beats == 4:
        stabs(S, t, sym, vel, tpt=False)
        S.o.note('timp', t + 2.5, .5, bass_note(sym, 'D2'), vel - 14)
        S.o.note('timp', t + 3, .5, bass_note(sym, 'D2'), vel - 8)
    else:
        stabs(S, t, sym, vel, beats=(0, 1.5), durs=(.9, .4))
    S.o.note('timp', t, 1, bass_note(sym, 'D2'), vel, human=False)
    S.b.note('taiko', t, .8, p('C3'), vel - 4, human=False)
    if held:                                        # finale, first half: held power chords under the orchestra
        rt = bass_note(sym, 'E2')
        for ch, o2 in (('gtrL', 0.0), ('gtrR', 0.015)):
            S.g.chord(ch, t + o2, beats - .05, [rt, rt + 7, rt + 12], 88)
    if lift:
        rt = bass_note(sym, 'E2')
        for tt, d, acc in [h for h in rock.GALLOP if h[0] < beats]:
            notes = [rt, rt + 7, rt + 12] if acc else [rt, rt + 7]
            for ch, o2 in (('gtrL', 0.0), ('gtrR', 0.012)):
                S.g.chord(ch, t + tt + o2, d * (0.95 if acc else 0.45), notes, 100 + (12 if acc else -6))
        S.b.chord('organ', t, beats, voice(sym, 'D4', 3), 72)
        for b in range(int(beats)):
            if b % 2 == 1:
                S.b.note('kit', t + b, .2, 39, vel - 10, human=False)


def finale_a(S, b0):
    """6 bars, D minor: the tune in full (trumpets, horns, violins in octaves) over the full kit."""
    prog = ['Dm', 'Bb', 'C', 'Gm A', 'F', 'B7']
    impact(S, b0 * 4, 'Dm', 1.0)
    for i, spec in enumerate(prog):
        bar = b0 + i
        for off, beats, sym in parts(spec):
            theme_bar(S, bar * 4 + off, beats, sym, 116, held=True)
        groove(S, bar, 'full', 120)
        osnare(S, bar, 70)
        if i in (2, 4):
            impact(S, bar * 4, spec.split()[0], 0.84, boom=False)
    tune(S, b0, MOT + ANS, 118, tpt=12, hn=0, vln=(12, 0), fl=12)
    tune(S, b0 + 4, F1_END, 118, tpt=12, hn=0, vln=(12, 0), fl=12)
    last = (b0 + 5) * 4
    toms(S, last + 2, 2, 100, 126)
    S.o.timp_roll(last + 2, 2, 'B2', 80, 124)
    S.o.run('vln', b0 + 5, 'B5', 'E7', Scale('E4', 'harmonic'), 96, step=.125, beat=2.75, crescendo=24)
    S.risers.append((last, 4, 0.55))
    S.breaths.append(((b0 + 6) * 4, 0.05))
    return b0 + 6


def finale_b(S, b0, nbars=6):
    """The lift, E minor (up a tone): the tune again with all four Paths' colours joined in - guitars, fiddle, organ, claps."""
    prog = ['Em', 'C', 'D', 'Am B', 'Am7', 'B'][:nbars]
    S.marks['lift'] = b0 * 4
    impact(S, b0 * 4, 'Em', 1.0)
    for i, spec in enumerate(prog):
        bar = b0 + i
        for off, beats, sym in parts(spec):
            theme_bar(S, bar * 4 + off, beats, sym, 122, lift=True, low='E4')
        groove(S, bar, 'full', 124)
        osnare(S, bar, 78)
        for k in range(16):
            S.o.note('perc', bar * 4 + k * .25, .1, KIT['tamb'], 60 + (14 if k % 4 == 0 else 0), human=False)
        if i in (2, 4):
            impact(S, bar * 4, spec.split()[0], 0.86, boom=False)
    mel = transpose(MOT + ANS, 2)[: len(MOT + ANS) if nbars >= 4 else len(MOT)]
    tune(S, b0, mel, 122, tpt=12, hn=0, vln=(12, 0), fl=12, gtr=12, saw=12, fid=12, glock=24)
    if nbars >= 6:
        tune(S, b0 + 4, transpose(CAD, 2), 124, tpt=0, hn=-12, vln=(12, 0), fl=12, gtr=12, saw=12, fid=12, glock=24)
    return b0 + nbars


def run_up(S, b0):
    """2 bars: bVI - bVII, then the dominant with everything rolling upward into the final hit."""
    t = b0 * 4
    S.marks['run_up'] = t
    impact(S, t, 'C', 0.9, boom=False)
    for off, beats, sym in parts('C D'):
        theme_bar(S, t + off, beats, sym, 118, lift=True, low='E4')
    groove(S, b0, 'full', 122)
    osnare(S, b0, 78)
    tune(S, b0, m('G5:.5 C6:.5 B5:.5 G5:.5 A5:.5 D6:.5 C6:.5 A5:.5'), 118, tpt=0, hn=-12, vln=(0,), fl=0, gtr=0, fid=0, glock=12)
    t2 = t + 4
    sym = 'B'
    bass8(S, t2, 4, sym, 120, sub=True, pop=False)
    osti(S, t2, 4, 'B7', 104, low='F#4', pat='16')
    S.o.chord('choir', t2, 4, voice('B7', 'D#4', 4), 92)
    rt = bass_note(sym, 'E2')
    for k in range(16):
        for ch, o2 in (('gtrL', 0.0), ('gtrR', 0.012)):
            S.g.chord(ch, t2 + k * .25 + o2, .22, [rt, rt + 7] if k % 4 else [rt, rt + 7, rt + 12], 100 + k)
    for k in range(8):                              # kick + snare together in 8ths, then 16ths, then 32nds: the wind-up
        kick(S, t2 + k * .5, 118)
    for k in range(8):
        snare(S, t2 + k * .25, 96 + 2 * k)
    for k in range(16):
        snare(S, t2 + 2 + k * .125, min(127, 106 + k * 1.4))
    toms(S, t2 + 3, 1, 110, 127)
    S.b.note('kit', t2, 2, 49, 112, human=False)
    S.o.timp_roll(t2, 4, 'B2', 84, 127)
    S.o.snare_roll(t2, 4, 70, 124, rate=8)
    # brass: rising triplet fanfare on the B major triad; strings and flute rip up the scale
    fan = [('B3', 1 / 3)] * 3 + [('D#4', 1 / 3)] * 3 + [('F#4', 1 / 3)] * 3 + [('A4', 1 / 3), ('B4', 1 / 3), ('D#5', 1 / 3)]
    S.o.line('tpt', b0 + 1, fan, 112, tr=12, legato=.8, arc=False, role='mel')
    S.o.line('hn', b0 + 1, fan, 108, legato=.8, arc=False)
    S.o.line('tbn', b0 + 1, fan, 104, tr=-12, legato=.8, arc=False)
    S.b.line('brass', b0 + 1, fan, 100, legato=.8, arc=False)
    S.o.line('vln', b0 + 1, m('B5:2'), 108, legato=1.0)
    S.o.run('vln', b0 + 1, 'B4', 'D#7', Scale('E4', 'harmonic'), 96, step=.125, beat=2.0, crescendo=30)
    S.o.run('fl', b0 + 1, 'B5', 'D#7', Scale('E4', 'harmonic'), 90, step=.25, beat=2.0, crescendo=24)
    S.g.line('lead', b0 + 1, m('B4:1 D#5:1 F#5:1 A5:.5 B5:.5'), 112, legato=.97)
    S.risers.append((t, 8, 1.0))
    S.breaths.append(((b0 + 2) * 4, 0.08))
    return b0 + 2


def end_card(S, b0):
    """The final hit (E major) on bar 1 beat 1 of the card, a ring-out, and a small wink: the motif head, resolved, in glock + pizzicato."""
    t = b0 * 4
    S.marks['final_hit'] = t
    impact(S, t, 'E', 1.0)
    S.b.note('kit', t, 4, 57, 120, human=False)
    S.o.note('perc', t, 4, KIT['crash2'], 116, human=False)
    hold = 5.5
    E = ['E2', 'B2', 'E3', 'G#3', 'B3', 'E4', 'G#4', 'B4', 'E5']
    S.o.chord('vln', t, hold, ['E5', 'G#5', 'B5', 'E6'], 116)
    S.o.chord('spic', t, hold, ['B3', 'E4', 'G#4'], 108)
    S.o.chord('hn', t, hold, ['E4', 'G#4', 'B4'], 112)
    S.o.chord('tpt', t, hold, ['B4', 'E5', 'G#5'], 112)
    S.o.chord('tbn', t, hold, ['E3', 'B3', 'E4'], 112)
    S.o.note('tuba', t, hold, p('E2'), 112)
    S.o.note('cb', t, hold, p('E2'), 116)
    S.o.note('vc', t, hold, p('E3'), 110)
    S.o.chord('choir', t, hold, ['E4', 'G#4', 'B4', 'E5'], 100)
    S.b.chord('brass', t, hold, ['E4', 'G#4', 'B4'], 108)
    S.b.chord('organ', t, hold, E[2:7], 84)
    S.b.note('bass', t, hold, p('E1'), 118)
    S.b.note('sub', t, 2.0, p('E2'), 104)
    for ch, o2 in (('gtrL', 0.0), ('gtrR', 0.012)):
        S.g.chord(ch, t + o2, hold, ['E2', 'B2', 'E3'], 112)
    S.g.note('lead', t, hold, p('E5'), 110)
    S.b.note('bell', t, 4, p('E4'), 104, human=False)
    S.o.timp_roll(t + .5, 4.5, 'E2', 122, 60)
    for k in range(18):                             # cymbal roll under the held chord
        S.o.note('perc', t + .5 + k * .25, .5, KIT['crash'], int(96 - 3 * k), human=False)
    S.b.note('kit', t + 2, 3, 49, 104, human=False)
    for name in ('vln', 'spic', 'hn', 'tpt', 'tbn', 'tuba', 'cb', 'vc', 'choir'):
        S.o.set_cc(name, t - .05, 127)
        S.o.ramp(name, b0 + .5, .875, 127, 70)
    for name in ('brass', 'organ', 'bass'):
        S.b.set_cc(name, t - .05, 127)
        S.b.ramp(name, b0 + .5, .875, 127, 70)
    for name in ('gtrL', 'gtrR', 'lead'):
        S.g.ramp(name, b0, 1.375, 115, 50)
    # the wink (bar 2 of the card, beat 3): E B A G# ... E
    tag = m('E5:.5 B5:.5 A5:.5 G#5:.5')
    S.o.set_cc('fl', t + 5.9, 100)
    S.o.line('glock', b0 + 1, tag, 96, tr=12, beat=2, legato=.9, arc=False)
    S.o.line('pizz', b0 + 1, tag, 110, beat=2, legato=.6, arc=False)
    S.o.line('xylo', b0 + 1, tag, 84, beat=2, legato=.5, arc=False)
    tb = (b0 + 2) * 4
    S.marks['button'] = tb
    S.o.chord('pizz', tb, .5, ['E3', 'B3', 'E4', 'G#4', 'E5'], 118)
    S.o.note('glock', tb, 1, p('E6'), 100)
    S.o.note('glock', tb, 1, p('E7'), 84)
    S.o.set_cc('cb', tb - .1, 110)
    S.o.set_cc('timp', tb - .1, 100)
    S.o.note('cb', tb, .5, p('E2'), 112)
    S.o.note('timp', tb, 1, p('E2'), 100, human=False)
    S.b.set_cc('bass', tb - .1, 110)
    S.b.note('bass', tb, .5, p('E1'), 110)
    S.b.note('bell', tb, 2, p('E5'), 70, human=False)
    kick(S, tb, 108)
    return b0 + 3


def compose(kind):
    if kind == 'full':
        S = Stems(47, seed=2031)
        b = hook(S, 0, 6)
        b = adventure(S, b)
        b = build(S, b)
        b = paths(S, b)
        S.marks['finale'] = b * 4
        b = finale_a(S, b)
        b = finale_b(S, b, 6)
        b = run_up(S, b)
        b = end_card(S, b)
    else:
        S = Stems(19, seed=2032)
        b = hook(S, 0, 4)
        b = paths(S, b)
        S.marks['finale'] = b * 4
        b = finale_b(S, b, 2)
        b = run_up(S, b)
        b = end_card(S, b)
    assert b == S.bars, (b, S.bars)
    return S


# ---------------------------------------------------------------- render and mix
def boom(power):
    """A sub drop for the big hits: a sine falling 95 -> 36 Hz with a fast attack and a half-second decay."""
    n = int(0.9 * SR)
    t = np.arange(n) / SR
    f = 36 + 59 * np.exp(-t * 9)
    ph = 2 * np.pi * np.cumsum(f) / SR
    y = np.sin(ph) * np.exp(-t * 5.5) * np.minimum(1, t / 0.002)
    return y * power


def gate(x, S, pre_only=False):
    """The dead stop: fade out over 90 ms from 20 ms after the stop, digital silence until 3 ms before the re-entry."""
    if not S.stop:
        return x
    s0, s1 = S.stop
    a = int((s0 * BEAT + 0.02) * SR)
    b = int((s0 * BEAT + 0.11) * SR)
    c = int((s1 * BEAT - 0.003) * SR)
    d = int(s1 * BEAT * SR)
    g = np.ones(len(x))
    g[a:b] = 0.5 * (1 + np.cos(np.linspace(0, np.pi, b - a)))
    g[b:c] = 0
    g[c:d] = np.linspace(0, 1, d - c) if not pre_only else 0
    return x * g[:, None]


def render(kind, levels=None, keep_stems=False, quiet=False):
    lv = dict(orch=1.0, band=1.15, gtr=0.26, boom=0.30, riser=0.10)
    lv.update(levels or {})
    S = compose(kind)
    sf, fs, ff = R.tool_paths()
    N = int(round(S.bars * 4 * BEAT * SR))
    with tempfile.TemporaryDirectory() as tmp:
        raw = {}
        for name, song, kw in (('orch', S.o, dict(gain=0.5, room=0.7, damp=0.35, level=0.42, polyphony=768)),
                               ('band', S.b, dict(gain=0.5, room=0.55, damp=0.35, level=0.36, polyphony=768)),
                               ('gtr', S.g, dict(gain=0.5, room=0.6, damp=0.35, level=0.25, polyphony=512))):
            mid = os.path.join(tmp, name + '.mid')
            song.to_midi(mid, tail_seconds=3.0)
            song.to_midi(os.path.join(OUT, f'_{kind}_{name}.mid'))
            raw[name] = R.synth(mid, os.path.join(tmp, name + '.wav'), sf, fs, **kw)
    # FluidSynth's lead-in: where the first drum hit (beat 0, unhumanised) really starts in the band stem
    env = np.abs(raw['band']).max(axis=1)
    first = int(np.nonzero(env > 10 ** (-50 / 20))[0][0])
    lead = max(0, first - int(0.001 * SR))
    stems = {}
    for name, x in raw.items():
        x = x[lead:]
        x = np.vstack([x, np.zeros((max(0, N + SR - len(x)), 2))])[: N + SR]
        stems[name] = gate(x, S, pre_only=False)
    orch = R.hall(stems['orch'], length=1.9, dry=0.92, wet=0.20)[: N + SR]
    band = R.hall(stems['band'], seed=5, length=1.2, dry=0.95, wet=0.10)[: N + SR]
    gtr = R.hall(R.amp_sim(stems['gtr']), seed=7, length=1.2, dry=0.95, wet=0.10)[: N + SR]
    mix = orch * lv['orch'] + band * lv['band'] + gtr * lv['gtr']
    for beat, power in S.booms:
        y = boom(power) * lv['boom']
        i = int(beat * BEAT * SR)
        e = min(len(mix), i + len(y))
        mix[i:e] += y[: e - i, None]
    mix = R.add_risers(mix, [(b * BEAT, L * BEAT) for b, L, _ in S.risers], level=lv['riser'])
    for beat, secs in S.breaths:                     # the breath before a hit: down 14 dB over `secs`, back up in the last 2 ms
        e = int(beat * BEAT * SR)
        a = e - int(secs * SR)
        k = int(0.002 * SR)
        g = np.ones(e - a)
        n1 = (e - a) - k
        g[:n1] = 1 - 0.8 * (np.linspace(0, 1, n1) ** 0.5)
        g[n1:] = np.linspace(0.2, 1, k)
        mix[a:e] *= g[:, None]
    mix = gate(mix, S)
    b_, a_ = ss.butter(2, 28 / (SR / 2), 'high')
    mix = ss.lfilter(b_, a_, mix, axis=0)
    mix = gate(mix, S)
    mix = mix[:N]
    # ring-out: silent from 0.2 s before the end
    e0, e1 = N - int(0.9 * SR), N - int(0.2 * SR)
    mix[e0:e1] *= (0.5 * (1 + np.cos(np.linspace(0, np.pi, e1 - e0))))[:, None]
    mix[e1:] = 0
    out = master(mix)
    out = gate(out, S)
    out[e1:] = 0
    if keep_stems:
        for nm, x in (('orch', orch * lv['orch']), ('band', band * lv['band']), ('gtr', gtr * lv['gtr'])):
            wf.write(os.path.join(OUT, f'_{kind}_stem_{nm}.wav'), SR, x[:N].astype(np.float32))
    name = 'TRAILER-V2-A' if kind == 'full' else 'TRAILER-V2-A-TEASER'
    write_audio(out, os.path.join(OUT, name), ff)
    if not quiet:
        print(f'{name}: {len(out) / SR:.3f} s, synth lead-in trimmed {lead} samples ({1000 * lead / SR:.2f} ms), '
              f'{R.lufs(out):.2f} LUFS, TP {R.true_peak_db(out):.2f} dB')
    return S, out, lead


def master(x, target=TARGET_LUFS, ceiling=CEILING, drive=1.1):
    """Bus glue: soft saturation (tanh knee), loudness to the target, look-ahead limiter to the ceiling."""
    x = x * 10 ** ((-16.0 - R.lufs(x)) / 20)
    pk = np.percentile(np.abs(x), 99.999) + 1e-9
    x = np.tanh(x / pk * drive) / np.tanh(drive) * pk
    for k in range(6):
        x = x * 10 ** ((target - R.lufs(x)) / 20)
        if k == 0:
            print(f'   master: true peak before the limiter {R.true_peak_db(x):+.2f} dB (ceiling {ceiling})')
        if R.true_peak_db(x) <= ceiling + 0.05:
            break
        x = R.limit(x, ceiling - 0.2, circular=False, release=0.12)
    if R.true_peak_db(x) > ceiling + 0.05:
        x = R.limit(x, ceiling - 0.1, circular=False, release=0.12)
    return x


def write_audio(x, base, ff):
    """<base>.wav (24-bit PCM, 48 kHz stereo) and <base>.ogg (Vorbis q7)."""
    tmpf = base + '_f32.wav'
    wf.write(tmpf, SR, x.astype(np.float32))
    subprocess.run([ff, '-v', 'error', '-y', '-i', tmpf, '-c:a', 'pcm_s24le', '-ar', str(SR), base + '.wav'], check=True)
    subprocess.run([ff, '-v', 'error', '-y', '-i', tmpf, '-c:a', 'libvorbis', '-q:a', '7', '-ar', str(SR), base + '.ogg'], check=True)
    os.remove(tmpf)


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    kinds = [a for a in sys.argv[1:] if a in ('full', 'teaser')] or ['full', 'teaser']
    for k in kinds:
        render(k, keep_stems='--stems' in sys.argv)

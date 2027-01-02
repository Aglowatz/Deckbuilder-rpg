"""TRAILER V6 score: "Storybook" - one continuous piece on the game's main theme (the Crossroads motif, MUS-TITLE), for the 65 s
master and the 30 s teaser (docs/trailer/v6_brief.md, "Music and sound").

    python trailer/music/v6/trailer_v6.py                 all four files
    python trailer/music/v6/trailer_v6.py master a        one cut, one arrangement

132 BPM, 4/4: a beat = 0.4545 s = 27.27 frames. Time 0 = the first frame of the trailer. The piece starts with a three-beat
pickup, so its first downbeat (the cut from the world to the first battle) is beat 3.

Two arrangements of the same notes:
    a  "orchestra": harp, flute, oboe, clarinet, bassoon, pizzicato and bowed strings, glockenspiel, horn, timpani, cymbals
    b  "chamber":   the same tune on woodwinds, harp, pizzicato, glockenspiel and marimba; no horn, timpani, cymbals or snare

Instruments: Versilian Studios Chamber Orchestra 2 Community Edition (CC0), played by trailer/music/v6/sampler.py.
Written without being heard: trailer/music/v6/verify_v6.py measures what it can (length, the silence, levels, tuning).
"""
import json
import os
import subprocess
import sys

import numpy as np
import scipy.io.wavfile as wf

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from sampler import SR, Bank, Mix  # noqa: E402

BPM = 132.0
BEAT = 60.0 / BPM
LIBRARY = os.environ.get('VSCO2_CE', 'C:/Dev/music_tools/vsco2')
OUT = os.environ.get('V6_MUSIC_OUT', os.path.join(HERE, '..', 'out', 'v6'))
TARGET_LUFS = -18.0
NOTE = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}


def p(name):
    acc = name[1:-1]
    return NOTE[name[0]] + (1 if acc == '#' else -1 if acc == 'b' else 0) + 12 * (int(name[-1]) + 1)


def parse(text):
    """'D5:1 A5:.5 r:1 | ...' -> [(midi or None, beats)]"""
    out = []
    for token in text.replace('|', ' ').split():
        name, dur = token.split(':')
        out.append((None if name == 'r' else p(name), float(dur)))
    return out


CHORDS = {  # bass note, the chord's tones (voiced around middle C by the players below)
    'Dm': ('D2', ['D4', 'F4', 'A4']), 'D': ('D2', ['D4', 'F#4', 'A4']), 'F': ('F2', ['C4', 'F4', 'A4']), 'Bb': ('Bb1', ['D4', 'F4', 'Bb4']),
    'C': ('C2', ['C4', 'E4', 'G4']), 'C/E': ('E2', ['C4', 'E4', 'G4']), 'C7': ('C2', ['E4', 'G4', 'Bb4']), 'Gm': ('G2', ['D4', 'G4', 'Bb4']),
    'Gm7': ('G2', ['D4', 'F4', 'Bb4']), 'G': ('G2', ['D4', 'G4', 'B4']), 'A': ('A1', ['C#4', 'E4', 'A4']), 'A7': ('A1', ['C#4', 'E4', 'G4']),
    'Asus': ('A1', ['D4', 'E4', 'A4']), 'Bm': ('B1', ['D4', 'F#4', 'B4']), 'F/A': ('A1', ['C4', 'F4', 'A4']), 'Dm/F': ('F2', ['D4', 'F4', 'A4']),
    'Em': ('E2', ['E4', 'G4', 'B4']),
}


class Score:
    def __init__(self, bank, beats, arrangement, seed):
        self.beats = beats
        self.arr = arrangement
        self.full = arrangement == 'a'
        self.mix = Mix(bank, beats * BEAT + 1.0, seed=seed)
        m = self.mix
        # the leads
        m.track('flute', 'flute', gain_db=-1.0, pan=-0.22, send_db=-9, release=0.14, advance=0.03, stem='melody')
        m.track('flute_st', 'flute_st', gain_db=-2.0, pan=-0.22, send_db=-9, ring=0.35, stem='melody')
        m.track('picc', 'picc_st', gain_db=-9.0, pan=-0.3, send_db=-8, ring=0.3, stem='melody')
        m.track('oboe', 'oboe', gain_db=-3.0, pan=0.12, send_db=-9, release=0.12, advance=0.01, stem='melody')
        m.track('clar', 'clar', gain_db=-1.0, pan=-0.08, send_db=-9, release=0.14, advance=0.05, stem='melody')
        m.track('clar_st', 'clar_st', gain_db=-3.0, pan=-0.08, send_db=-9, ring=0.3, stem='melody')
        m.track('bsn', 'bsn', gain_db=-1.0, pan=0.25, send_db=-10, release=0.12, advance=0.02, stem='melody')
        m.track('bsn_st', 'bsn_st', gain_db=-1.0, pan=0.25, send_db=-10, ring=0.4, stem='melody')
        m.track('horn', 'horn', gain_db=-5.0, pan=-0.3, send_db=-7, release=0.2, advance=0.04, stem='melody')
        m.track('glock', 'glock', gain_db=-9.0, pan=0.3, send_db=-7, ring=1.6, stem='melody')
        m.track('harp', 'harp', gain_db=-3.0, pan=-0.38, send_db=-9, ring=1.8, stem='melody')
        m.track('marimba', 'marimba', gain_db=-5.0, pan=0.35, send_db=-10, ring=0.8, stem='melody')
        # bowed strings
        m.track('vln', 'vln', gain_db=-3.0, pan=-0.45, send_db=-8, release=0.28, advance=0.09, attack=0.03, stem='strings')
        m.track('vla', 'vla', gain_db=-6.0, pan=0.15, send_db=-8, release=0.3, advance=0.09, attack=0.04, stem='strings')
        m.track('vc', 'vc', gain_db=-5.0, pan=0.42, send_db=-8, release=0.3, advance=0.09, attack=0.04, stem='strings')
        m.track('vln_spic', 'vln_spic', gain_db=-5.0, pan=-0.45, send_db=-9, ring=0.4, stem='strings')
        m.track('vla_spic', 'vla_spic', gain_db=-6.0, pan=0.15, send_db=-9, ring=0.4, stem='strings')
        m.track('vc_spic', 'vc_spic', gain_db=-5.0, pan=0.42, send_db=-9, ring=0.4, stem='strings')
        # the pulse
        m.track('vln_pizz', 'vln_pizz', gain_db=-3.0, pan=-0.42, send_db=-9, ring=0.9, stem='pulse')
        m.track('vla_pizz', 'vla_pizz', gain_db=-4.0, pan=0.15, send_db=-9, ring=0.9, stem='pulse')
        m.track('vc_pizz', 'vc_pizz', gain_db=-1.0, pan=0.4, send_db=-10, ring=1.0, stem='pulse')
        m.track('cb_pizz', 'cb_pizz', gain_db=0.0, pan=0.3, send_db=-13, ring=1.0, stem='pulse')
        # percussion
        m.track('tamb', 'tamb', gain_db=-11.0, pan=0.25, send_db=-8, jitter=0.004, stem='percussion')
        m.track('tri', 'tri', gain_db=-13.0, pan=-0.3, send_db=-7, ring=1.2, jitter=0.003, stem='percussion')
        m.track('sleigh', 'sleigh', gain_db=-13.0, pan=0.35, send_db=-8, jitter=0.004, stem='percussion')
        m.track('claves', 'claves', gain_db=-12.0, pan=0.3, send_db=-7, jitter=0.0, stem='percussion')
        m.track('snare', 'snare', gain_db=-14.0, pan=0.1, send_db=-8, jitter=0.002, stem='percussion')
        m.track('bdrum', 'bdrum', gain_db=-6.0, pan=0.0, send_db=-9, ring=1.5, jitter=0.0, stem='percussion')
        m.track('timp', 'timp', gain_db=-6.0, pan=0.1, send_db=-8, ring=1.6, jitter=0.0, stem='percussion')
        m.track('cym', 'cym', gain_db=-12.0, pan=-0.1, send_db=-7, ring=3.0, jitter=0.0, stem='percussion')
        m.track('swell', 'swell', gain_db=-12.0, pan=-0.1, send_db=-7, jitter=0.0, stem='percussion')
        m.track('belltree', 'belltree', gain_db=-16.0, pan=0.35, send_db=-6, jitter=0.0, stem='percussion')
        self.marks = {}
        self.silence = None

    # ---- primitives (times in beats)
    def n(self, track, beat, dur, midi, vel, human=True):
        if midi is None:
            return
        self.mix.note(track, beat * BEAT, dur * BEAT, midi, vel, human=human)

    def line(self, track, beat, text, vel, length=1.0, shape=None, octave=0, short=None, short_under=0.75):
        """A tune. `length` scales each note's sounding time; notes under `short_under` beats go to the `short` track (a staccato
        twin of a held instrument) when one is given. `shape` (from, to) bends the loudness along the line."""
        notes = parse(text)
        total = sum(d for _, d in notes)
        at = 0.0
        for midi, dur in notes:
            v = vel if shape is None else vel * (shape[0] + (shape[1] - shape[0]) * at / max(total, 1e-9))
            if midi is not None:
                if short is not None and dur < short_under:
                    self.n(short, beat + at, dur * 0.8, midi + octave, v)
                else:
                    self.n(track, beat + at, dur * length, midi + octave, v)
            at += dur
        return beat + total

    def chord(self, tracks, beat, dur, name, vel, spread=0.0):
        bass, tones = CHORDS[name]
        for i, (track, tone) in enumerate(zip(tracks, tones)):
            self.n(track, beat + i * spread, dur, p(tone), vel)

    def pulse(self, beat, beats, chords, vel=78, bass=True, offbeat=True, marimba=None):
        """The storybook pulse: plucked cellos and basses on 1 and 3 (root, then fifth), plucked violins and violas answering on 2
        and 4. `chords` gives one chord name per beat (or per bar when shorter)."""
        marimba = (not self.full) if marimba is None else marimba
        for i in range(int(beats)):
            name = chords[i] if len(chords) >= beats else chords[i // 4]
            root, tones = CHORDS[name]
            low = p(root)
            if i % 2 == 0:
                if bass:
                    note = low if i % 4 == 0 or name != (chords[i - 2] if len(chords) >= beats else chords[(i - 2) // 4]) else low + 7
                    self.n('cb_pizz', beat + i, 0.9, note if note >= 26 else note + 12, vel + 6)
                    self.n('vc_pizz', beat + i, 0.9, note + 12, vel)
                    if marimba:
                        self.n('marimba', beat + i, 0.5, note + 24, vel - 10)
            elif offbeat:
                self.n('vla_pizz', beat + i, 0.5, p(tones[0]), vel - 8)
                self.n('vln_pizz', beat + i, 0.5, p(tones[1]), vel - 8)
                self.n('vln_pizz', beat + i, 0.5, p(tones[2]), vel - 10)
                if marimba:
                    self.n('marimba', beat + i, 0.4, p(tones[1]) + 12, vel - 16)

    def harp_arp(self, beat, beats, chords, vel=66, step=0.5, up=True):
        """Harp arpeggios in eighths: root, fifth, octave and the chord's tones, rising through each beat pair."""
        k = 0
        for i in range(int(round(beats / step))):
            b = beat + i * step
            name = chords[int(i * step)] if len(chords) >= beats else chords[int(i * step) // 4]
            root, tones = CHORDS[name]
            ladder = [p(root) + 12, p(root) + 19, p(tones[0]), p(tones[1]), p(tones[2]), p(tones[0]) + 12, p(tones[1]) + 12, p(tones[2]) + 12]
            pos = int((i * step * 2) % 8)
            order = [0, 2, 3, 4, 5, 4, 3, 2] if up else [5, 4, 3, 2, 0, 2, 3, 4]
            self.n('harp', b, 1.5, ladder[order[pos]], vel - (0 if pos % 4 == 0 else 8))
            k += 1

    def pad(self, beat, beats, name, vel, high=False):
        bass, tones = CHORDS[name]
        self.n('vc', beat, beats, p(bass) + 12, vel)
        self.n('vla', beat, beats, p(tones[0]), vel - 4)
        self.n('vln', beat, beats, p(tones[1]) + (12 if high else 0), vel - 2)
        if high:
            self.n('vln', beat, beats, p(tones[2]), vel - 8)

    def gliss(self, beat, beats, low, high, vel=70, scale=(0, 2, 4, 5, 7, 9, 11), root=2):
        """A harp glissando up the scale from `low` to `high`, landing just before beat + beats."""
        notes = [k for k in range(low, high + 1) if (k - root) % 12 in scale]
        for i, k in enumerate(notes):
            self.n('harp', beat + beats * i / len(notes), 1.2, k, vel * (0.7 + 0.3 * i / len(notes)), human=False)

    def roll(self, track, beat, beats, midi, vel_from, vel_to, rate=0.25):
        count = int(round(beats / rate))
        for i in range(count):
            self.mix.note(track, (beat + i * rate) * BEAT, rate * BEAT, midi, vel_from + (vel_to - vel_from) * i / max(1, count - 1), human=False)

    def ping(self, beat, midi, vel=84):
        """A bright mark on a picture cut: glockenspiel and a triangle."""
        self.n('glock', beat, 1.0, midi, vel, human=False)
        self.mix.note('tri', beat * BEAT, 1.0, None, vel - 14, human=False)

    def perc(self, track, beat, vel, midi=None):
        self.mix.note(track, beat * BEAT, 0.5, midi, vel, human=track in ('tamb', 'sleigh'))

    # ---- the sections ------------------------------------------------------------------------------------------------------
    def pickup(self, b, beats=3):
        """A harp run up the D minor chord and a breath of strings into the first downbeat."""
        run = ['A3', 'D4', 'F4', 'A4', 'D5', 'F5'][-int(beats * 2):]
        for i, name in enumerate(run):
            self.n('harp', b + i * 0.5, 1.5, p(name), 58 + i * 5)
        self.n('vla', b, beats, p('A3'), 52)
        self.n('vc', b, beats, p('D3'), 52)
        self.line('flute_st', b + beats - 0.5, 'B5:.25 C#6:.25', 62)
        self.mix.note('belltree', (b + beats - 1) * BEAT, 1.0, None, 60, human=False)

    def welcome(self, b, bars3=True):
        """The motif, plain and warm: flute with the glockenspiel an octave above, harp arpeggios, plucked bass."""
        self.marks['welcome'] = b
        tune = 'D5:1 A5:.5 G5:.5 F5:1.5 E5:.5 | A5:2.5 r:.5 C6:.5 D6:.5' + (' | E6:1.5 D6:.5 C6:1 A5:1' if bars3 else '')
        if not bars3:
            tune = 'D5:1 A5:.5 G5:.5 F5:1.5 E5:.5 | A5:2 C6:.5 D6:.5'
        end = self.line('flute', b, tune, 88, length=1.0, short='flute_st', short_under=0.4)
        for midi, dur, at in self._timed(tune):
            if midi is not None and dur >= 1:
                self.n('glock', b + at, 1.0, midi + 12, 62)
        chords = ['Dm'] * 4 + ['F'] * 4 + (['C', 'C', 'A7', 'A7'] if bars3 else [])
        beats = 12 if bars3 else 7
        self.harp_arp(b, beats, (chords + ['F'] * 4)[:beats + 1], vel=62)
        self.pulse(b, beats, chords + ['F'] * 4, vel=70, offbeat=False)
        self.n('clar', b + 4, 3.5, p('F4'), 56)
        self.n('clar', b + 4, 3.5, p('C4'), 50) if self.full else None
        if bars3:
            self.n('clar', b + 8, 2, p('G4'), 56)
            self.n('clar', b + 10, 2, p('E4'), 58)
        self.mix.note('tri', b * BEAT, 1.0, None, 62, human=False)
        if self.full:
            self.n('timp', b, 1.0, p('D2'), 60, human=False)
        return end

    def _timed(self, text):
        at = 0.0
        for midi, dur in parse(text):
            yield midi, dur, at
            at += dur

    def setup(self, b):
        """The lift: the strings come in under an oboe tune that climbs where the motif fell."""
        self.marks['setup'] = b
        tune = 'F5:1.5 E5:.5 D5:1 Bb4:1 | C5:1 D5:.5 E5:.5 G5:2 | F5:1 E5:.5 D5:.5 E5:2'
        self.line('oboe', b, tune, 84, shape=(0.9, 1.08))
        self.line('clar', b + 4, 'E4:1 F4:.5 G4:.5 Bb4:2 | A4:1 G4:.5 F4:.5 C#5:2', 64)
        chords = ['Bb'] * 4 + ['C'] * 4 + ['Dm', 'Dm', 'A', 'A']
        self.pad(b, 4, 'Bb', 58)
        self.pad(b + 4, 4, 'C', 62)
        self.pad(b + 8, 2, 'Dm', 64)
        self.pad(b + 10, 2, 'A', 66)
        self.harp_arp(b, 12, chords, vel=60)
        self.pulse(b, 12, chords, vel=66, offbeat=False)
        # the four Path icons arrive together on the second bar's downbeat, give or take: four bells, then a sparkle
        self.marks['icons'] = b + 4.5
        for i, name in enumerate(['D6', 'F6', 'A6', 'D7']):
            self.n('glock', b + 4.5 + i * 0.25, 1.0, p(name), 70 + i * 3, human=False)
        self.mix.note('belltree', (b + 4.5) * BEAT, 1.0, None, 66, human=False)

    def choose(self, b):
        """Waiting on the dominant: a clarinet turns the motif's head into a question; plucked strings climb; one bell for the pick."""
        self.marks['choose'] = b
        self.line('clar', b, 'A4:1 E5:.5 D5:.5 C#5:1.5 B4:.5 | E5:3', 78, short='clar_st', short_under=0.4)
        self.n('vc', b, 8, p('A2'), 56)
        self.n('vla', b, 4, p('E4'), 50)
        self.n('vla', b + 4, 4, p('G4'), 54)
        self.n('vln', b + 4, 4, p('C#5'), 52)
        climb = ['A3', 'B3', 'C#4', 'D4', 'E4', 'F#4', 'G4', 'A4', 'B4', 'C#5', 'D5', 'E5']
        for i, name in enumerate(climb):
            self.n('vln_pizz' if i >= 6 else 'vla_pizz', b + 2 + i * 0.5, 0.5, p(name), 58 + i * 2)
        self.pulse(b, 8, ['Asus'] * 4 + ['A7'] * 4, vel=62, offbeat=False)
        self.marks['pick'] = b + 5
        self.ping(b + 5, p('A6'), 86)
        self.gliss(b + 7, 1.0, p('A3'), p('E6'), vel=66, scale=(0, 2, 4, 5, 7, 9, 10), root=2)

    def beef(self, b, beats=12):
        """Beefcakes: the motif low and sturdy on bassoon and plucked cellos, the drum on the downbeats."""
        self.marks['beef'] = b
        tune = 'D3:1 A3:.5 G3:.5 F3:1.5 E3:.5 | A3:2 r:.5 A3:.5 C4:.5 D4:.5 | E4:1 D4:1 C#4:1 A3:1' if beats == 12 else 'D3:1 A3:.5 G3:.5 F3:1.5 E3:.5 | A3:1 C#4:1'
        self.line('bsn', b, tune, 96, short='bsn_st', short_under=0.75)
        self.line('vc_pizz', b, tune, 80, octave=0)
        if self.full:
            self.line('horn', b, 'D3:4 | A3:4 | A3:2 A3:2' if beats == 12 else 'D3:4 | A3:2', 58)
        chords = (['Dm'] * 4 + ['Bb', 'Bb', 'C', 'C'] + ['Dm', 'Dm', 'A7', 'A7']) if beats == 12 else (['Dm'] * 4 + ['A7', 'A7'])
        self.pulse(b, beats, chords, vel=84)
        for i in range(0, beats, 4):
            self.mix.note('bdrum', (b + i) * BEAT, 1.0, None, 84, human=False)
            if self.full:
                self.n('timp', b + i, 1.0, p(CHORDS[chords[i]][0]) + (12 if p(CHORDS[chords[i]][0]) < 41 else 0), 78, human=False)
        for i in range(1, beats, 2):
            self.perc('tamb', b + i, 64)
        self.ping(b, p('D6'), 78)
        self.ping(b + 2, p('A6'), 70)

    def gour(self, b, beats=12):
        """Gourmands: the motif in the major, sweet, on clarinet with the oboe a third above at the cadence; bells on top."""
        self.marks['gour'] = b
        tune = 'F4:1 C5:.5 Bb4:.5 A4:1.5 G4:.5 | C5:2 r:.5 A4:.5 C5:.5 F5:.5 | G5:1 F5:.5 E5:.5 E5:1 C#5:1' if beats == 12 else 'F4:1 C5:.5 Bb4:.5 A4:1.5 G4:.5 | C5:1 E5:1'
        self.line('clar', b, tune, 92, short='clar_st', short_under=0.4)
        if beats == 12:
            self.line('oboe', b + 8, 'Bb5:1 A5:.5 G5:.5 G5:1 E5:1', 70)
        chords = (['F'] * 4 + ['Bb', 'Bb', 'C', 'C'] + ['C7', 'C7', 'A7', 'A7']) if beats == 12 else (['F'] * 4 + ['A7', 'A7'])
        self.pulse(b, beats, chords, vel=76)
        self.harp_arp(b, beats, chords + chords[-1:], vel=56)
        for i, name in enumerate(['F6', 'A6', 'C7'] if beats == 12 else ['F6', 'A6']):
            self.n('glock', b + 4 + i * 0.5 if beats == 12 else b + 2 + i, 1.0, p(name), 66)
        for i in range(1, beats, 2):
            self.perc('tamb', b + i, 56)
        self.ping(b, p('F6'), 78)
        self.ping(b + 2, p('C7'), 68)

    def refuse(self, b, beats=12):
        """Refusemancers: the motif scurrying in eighths on flute and piccolo over the plucked strings."""
        self.marks['refuse'] = b
        tune = ('D5:.5 A5:.5 G5:.5 A5:.5 F5:.5 G5:.5 E5:.5 F5:.5 | D5:.5 F5:.5 A5:.5 D6:.5 C6:.5 A5:.5 G5:.5 E5:.5 | F5:.5 E5:.5 D5:.5 C#5:.5 E5:1 A5:1'
                if beats == 12 else 'D5:.5 A5:.5 G5:.5 A5:.5 F5:.5 G5:.5 E5:.5 F5:.5 | E5:1 A5:1')
        self.line('flute_st', b, tune, 90)
        self.line('picc', b, tune, 66, octave=12)
        self.line('vln_pizz', b, tune, 56, octave=-12)
        chords = (['Dm'] * 4 + ['Bb', 'Bb', 'C', 'C'] + ['Dm', 'Dm', 'A7', 'A7']) if beats == 12 else (['Dm'] * 4 + ['A7', 'A7'])
        self.pulse(b, beats, chords, vel=76)
        for i in range(beats * 2):
            self.perc('sleigh' if not self.full else 'tamb', b + i * 0.5, 50 if i % 2 else 60)
        self.ping(b, p('D7'), 78)
        self.ping(b + 2, p('A6'), 68)

    def necro(self, b, stop, stamp, back, end):
        """Necrocrats: bassoon on tiptoe over an office clock; it stops dead on the leading note at `stop`; the stamp (sound design)
        falls alone at `stamp`; a plucked run from `back` climbs into the next section at `end`."""
        self.marks['necro'] = b
        self.marks['stop'] = stop
        self.marks['stamp'] = stamp
        self.marks['back'] = back
        tip = [('D3', 0), ('A2', 1), ('D3', 2), ('F3', 2.5), ('E3', 3), ('D3', 4), ('C#3', stop - b - 0.5)]
        for name, at in tip:
            if at < stop - b:
                self.n('bsn_st', b + at, 0.4, p(name), 88)
                self.n('cb_pizz', b + at, 0.5, p(name) - 12 if p(name) - 12 >= 26 else p(name), 74)
        at = 0.5
        while b + at < stop - 0.01:
            self.perc('claves', b + at, 58 if int(at * 2) % 4 == 1 else 50)
            at += 1.0
        self.n('glock', b, 1.0, p('D6'), 70, human=False)
        self.n('glock', b + 2, 1.0, p('A5') + 12, 60, human=False)
        self.silence = (stop + 0.45, back - 0.05)
        # the way back: a C7 arpeggio in plucked strings and bassoon, a little louder with every step
        run = ['C3', 'E3', 'G3', 'Bb3', 'C4', 'E4', 'G4', 'Bb4', 'C5', 'E5']
        span = end - back
        count = int(round(span * 2))
        for i in range(count):
            name = run[i % len(run)]
            self.n('vc_pizz' if i < 4 else 'vla_pizz' if i < 7 else 'vln_pizz', back + i * 0.5, 0.5, p(name), 64 + i * 4)
            if i < 6:
                self.n('bsn_st', back + i * 0.5, 0.4, p(name), 70 + i * 3)
        self.roll('snare' if self.full else 'sleigh', end - 1.5, 1.5, None, 40, 84)
        self.gliss(end - 1.0, 1.0, p('C4'), p('C6'), vel=64, scale=(0, 2, 4, 5, 7, 9, 10), root=5)

    def collection(self, b, bars=6, cuts=()):
        """Build your collection: the motif in F major on flute and oboe, the pulse and the harp under it, a bell on every picture."""
        self.marks['collection'] = b
        tune6 = ('F5:1 C6:.5 Bb5:.5 A5:1.5 G5:.5 | C6:2.5 r:.5 A5:.5 C6:.5 | D6:1.5 C6:.5 A5:1 F5:1 | G5:1 F5:.5 D5:.5 F5:2 | '
                 'G5:1 A5:.5 Bb5:.5 D6:1.5 C6:.5 | C6:2 E6:2')
        tune2 = 'F5:1 C6:.5 Bb5:.5 A5:1.5 G5:.5 | C6:2 E6:1 C#6:1'
        tune = tune6 if bars == 6 else tune2
        chords6 = ['F'] * 4 + ['C/E'] * 4 + ['Dm'] * 4 + ['Bb'] * 4 + ['Gm7'] * 4 + ['C', 'C', 'C7', 'C7']
        chords2 = ['F'] * 4 + ['C', 'C', 'A7', 'A7']
        chords = chords6 if bars == 6 else chords2
        self.line('flute', b, tune, 90, short='flute_st', short_under=0.4)
        self.line('oboe', b, tune, 72, octave=-12)
        self.pulse(b, bars * 4, chords, vel=80)
        self.harp_arp(b, bars * 4, chords + chords[-1:], vel=60)
        for i in range(bars):
            name = chords[i * 4]
            self.pad(b + i * 4, 4, name, 54 + i * 3)
            self.mix.note('tri', (b + i * 4) * BEAT, 1.0, None, 58, human=False)
        for i in range(1, bars * 4, 2):
            self.perc('tamb', b + i, 58 + i // 2)
        for i, cut in enumerate(cuts):
            self.ping(cut, p(['F6', 'A6', 'C7', 'F6', 'A6', 'C7'][i % 6]), 80)

    def build(self, b, cuts=()):
        """Level up, gear up, combine: thirteen beats on the dominant of D major. The motif's head climbs step by step on clarinet
        and oboe, the strings start to bounce, the drums roll up into the arrival."""
        self.marks['build'] = b
        self.line('clar', b, 'A4:1 E5:.5 D5:.5 C#5:1.5 B4:.5 | C#5:1 G5:.5 F#5:.5 E5:1.5 D5:.5 | E5:1 A5:.5 G5:.5 F#5:1 G5:1 A5:1', 86, shape=(0.9, 1.15), short='clar_st', short_under=0.4)
        self.line('oboe', b + 4, 'E5:1 B5:.5 A5:.5 G5:1.5 F#5:.5 | G5:1 C#6:.5 B5:.5 A5:1 B5:1 C#6:1', 78, shape=(0.9, 1.15))
        self.pulse(b, 13, ['Asus'] * 4 + ['A7'] * 9, vel=80)
        self.harp_arp(b, 13, ['Asus'] * 4 + ['A7'] * 10, vel=60)
        self.n('vc', b, 13, p('A2'), 62)
        self.n('vla', b, 4, p('E4'), 56)
        self.n('vla', b + 4, 9, p('G4'), 62)
        # bouncing strings from the second bar, eighths
        for i in range(18):
            beat = b + 4 + i * 0.5
            vel = 52 + i * 2.4
            self.n('vln_spic', beat, 0.4, p('E5') if i % 2 == 0 else p('C#5'), vel)
            self.n('vla_spic', beat, 0.4, p('A4') if i % 2 == 0 else p('G4'), vel - 4)
        if self.full:
            self.n('horn', b + 8, 5, p('E4'), 66)
            self.roll('timp', b + 9, 4, p('A2'), 46, 100, rate=0.25)
            self.roll('snare', b + 10, 3, None, 40, 96, rate=0.25)
            self.mix.note('swell', (b + 13) * BEAT - 3.2, 3.2, None, 90, human=False)
        else:
            self.roll('sleigh', b + 10, 3, None, 44, 86, rate=0.25)
        for i in range(1, 13, 2):
            self.perc('tamb', b + i, 56 + i * 2)
        for i, cut in enumerate(cuts):
            self.ping(cut, p(['A6', 'C#7', 'E7'][i % 3]), 82)
        self.gliss(b + 12, 1.0, p('A3'), p('A6'), vel=72, scale=(0, 2, 4, 6, 7, 9, 11), root=2)

    def climax(self, b, victory=8):
        """Master the cards: the motif in D major on everything that sings, eleven beats; the last three are the cadence (the
        winning blow's VICTORY falls on its first)."""
        self.marks['climax'] = b
        self.marks['victory'] = b + victory
        tune = 'D5:1 A5:.5 G5:.5 F#5:1.5 E5:.5 | A5:2.5 r:.5 B5:.5 C#6:.5 | E6:1 D6:1 C#6:1'
        if self.full:
            self.line('vln', b, tune, 100)
            self.line('vln', b, tune, 84, octave=12)
            self.line('flute', b, tune, 90, octave=12, short='flute_st', short_under=0.4)
            self.line('horn', b, tune, 84, octave=-12)
            self.line('oboe', b, tune, 80)
            self.line('clar', b, 'F#4:4 | D5:2 E5:2 | G5:1 F#5:1 E5:1', 74)
        else:
            self.line('flute', b, tune, 98, octave=12, short='flute_st', short_under=0.4)
            self.line('oboe', b, tune, 92)
            self.line('clar', b, tune, 90, octave=-12, short='clar_st', short_under=0.4)
            self.line('vln', b, 'F#5:4 | D5:2 E5:2 | G5:1 F#5:1 E5:1', 70)
            for midi, dur, at in self._timed(tune):
                if midi is not None:
                    self.n('glock', b + at, 1.0, midi + 12, 66)
        chords = ['D'] * 4 + ['G', 'G', 'A', 'A'] + ['G', 'Asus', 'A7']
        self.pulse(b, 11, chords, vel=92)
        self.harp_arp(b, 11, chords + ['A7'], vel=70)
        self.n('vc', b, 4, p('D3'), 84)
        self.n('vla', b, 4, p('A3'), 78)
        self.n('vc', b + 4, 2, p('G2'), 84)
        self.n('vla', b + 4, 2, p('B3'), 78)
        self.n('vc', b + 6, 2, p('A2'), 86)
        self.n('vla', b + 6, 2, p('C#4'), 80)
        self.n('vc', b + 8, 1, p('G2'), 88)
        self.n('vc', b + 9, 2, p('A2'), 90)
        self.n('vla', b + 8, 1, p('B3'), 82)
        self.n('vla', b + 9, 2, p('C#4'), 84)
        for i in range(22):
            beat = b + i * 0.5
            name = chords[int(i * 0.5)]
            tones = CHORDS[name][1]
            self.n('vla_spic', beat, 0.4, p(tones[1]), 70)
            self.n('vc_spic', beat, 0.4, p(tones[0]) - 12, 70)
        for i in range(1, 11, 2):
            self.perc('tamb', b + i, 78)
        for i in range(0, 11):
            self.mix.note('tri', (b + i) * BEAT, 0.5, None, 56, human=False) if i % 2 == 0 else None
        self.ping(b, p('D7'), 90)
        if self.full:
            self.n('timp', b, 1.0, p('D3'), 104, human=False)
            self.mix.note('cym', b * BEAT, 2.0, None, 100, human=False)
            self.mix.note('bdrum', b * BEAT, 1.0, None, 100, human=False)
            self.n('timp', b + 4, 1.0, p('G2'), 92, human=False)
            self.n('timp', b + 6, 1.0, p('A2'), 94, human=False)
            self.n('timp', b + victory, 1.0, p('G2'), 104, human=False)
            self.mix.note('cym', (b + victory) * BEAT, 2.0, None, 96, human=False)
            self.mix.note('bdrum', (b + victory) * BEAT, 1.0, None, 96, human=False)
            self.roll('timp', b + 9, 2, p('A2'), 70, 108, rate=0.25)
            self.roll('snare', b + 9, 2, None, 56, 100, rate=0.25)
        else:
            self.ping(b + victory, p('G6'), 88)
            self.roll('sleigh', b + 9, 2, None, 50, 90, rate=0.25)
        self.gliss(b + 10, 1.0, p('A3'), p('D7'), vel=76, scale=(0, 2, 4, 6, 7, 9, 11), root=2)

    def ending(self, b, beats=12):
        """The end card: the D major arrival, the motif's tag resolved (A G F# E, D) on bells, harp and flute, and a button."""
        self.marks['end'] = b
        self.marks['button'] = b + 8
        for track, name, vel in (('vln', 'F#5', 84), ('vln', 'A5', 76), ('vla', 'A4', 76), ('vla', 'D4', 72), ('vc', 'D3', 84), ('vc', 'A2', 70)):
            self.n(track, b, 7.5, p(name), vel if self.full else vel - 14)
        if self.full:
            self.n('horn', b, 6, p('D4'), 70)
            self.n('timp', b, 1.0, p('D3'), 110, human=False)
            self.mix.note('cym', b * BEAT, 3.0, None, 104, human=False)
            self.mix.note('bdrum', b * BEAT, 1.0, None, 104, human=False)
        self.n('cb_pizz', b, 1.5, p('D2'), 96)
        self.ping(b, p('D7'), 94)
        self.mix.note('belltree', b * BEAT, 1.0, None, 72, human=False)
        tag = 'r:1 A5:.5 G5:.5 F#5:1 E5:1 | D5:2 F#5:1 A5:1'
        self.line('flute', b, tag, 80, short='flute_st', short_under=0.4)
        self.line('harp', b, tag, 76)
        for midi, dur, at in self._timed(tag):
            if midi is not None:
                self.n('glock', b + at, 1.0, midi + 12, 68)
        for i, name in enumerate(['D3', 'A3', 'D4', 'F#4', 'A4', 'D5', 'F#5', 'A5']):
            self.n('harp', b + 4 + i * 0.5, 2.0, p(name), 58 + i * 2)
        # the button
        for track, name, vel in (('cb_pizz', 'D2', 100), ('vc_pizz', 'D3', 96), ('vla_pizz', 'A3', 90), ('vln_pizz', 'F#4', 90), ('vln_pizz', 'D5', 92),
                                 ('harp', 'D4', 84), ('harp', 'D5', 84), ('glock', 'D7', 86), ('bsn_st', 'D2', 80), ('flute_st', 'D6', 78)):
            self.n(track, b + 8, 1.0, p(name), vel, human=False)
        if self.full:
            self.n('timp', b + 8, 1.0, p('D3'), 92, human=False)
        self.mix.note('tri', (b + 8) * BEAT, 2.0, None, 70, human=False)


# ---- the two cuts (beats) ---------------------------------------------------------------------------------------------------
MASTER = {'beats': 143, 'pickup': 0, 'welcome': 3, 'setup': 15, 'choose': 27, 'beef': 35, 'gour': 47, 'refuse': 59, 'necro': 71, 'stop': 76, 'stamp': 78,
          'back': 80, 'collection': 83, 'collection_cuts': (83, 88, 92, 95, 99, 102), 'build': 107, 'build_cuts': (107, 111, 115), 'climax': 120, 'end': 131}
TEASER = {'beats': 66, 'pickup': 0, 'welcome': 2, 'beef': 9, 'gour': 15, 'refuse': 21, 'necro': 27, 'stop': 29.5, 'stamp': 31, 'back': 33, 'collection': 36,
          'collection_cuts': (36, 40), 'climax': 44, 'end': 55}


def write_master(S):
    c = MASTER
    S.pickup(c['pickup'], 3)
    S.welcome(c['welcome'])
    S.setup(c['setup'])
    S.choose(c['choose'])
    S.beef(c['beef'])
    S.gour(c['gour'])
    S.refuse(c['refuse'])
    S.necro(c['necro'], c['stop'], c['stamp'], c['back'], c['collection'])
    S.collection(c['collection'], 6, c['collection_cuts'])
    S.build(c['build'], c['build_cuts'])
    S.climax(c['climax'])
    S.ending(c['end'], 12)


def write_teaser(S):
    c = TEASER
    S.pickup(c['pickup'], 2)
    S.welcome(c['welcome'], bars3=False)
    S.beef(c['beef'], 6)
    S.gour(c['gour'], 6)
    S.refuse(c['refuse'], 6)
    S.necro(c['necro'], c['stop'], c['stamp'], c['back'], c['collection'])
    S.collection(c['collection'], 2, c['collection_cuts'])
    S.climax(c['climax'])
    S.ending(c['end'], 11)


def lufs(path):
    out = subprocess.run(['ffmpeg', '-hide_banner', '-nostats', '-i', path, '-af', 'ebur128=peak=true', '-f', 'null', '-'], capture_output=True, text=True).stderr
    tail = out[out.rfind('Summary:'):]
    import re
    grab = lambda key: float(re.search(key + r'\s+(-?[\d.]+)', tail).group(1))  # noqa: E731
    return grab('I:'), grab('Peak:')


def write_wav(path, data):
    wf.write(path, SR, (np.clip(data, -1.0, 1.0) * (2 ** 31 - 1)).astype(np.int32))


def render(cut, arrangement, bank):
    plan = MASTER if cut == 'master' else TEASER
    S = Score(bank, plan['beats'], arrangement, seed=11 if cut == 'master' else 23)
    (write_master if cut == 'master' else write_teaser)(S)
    total = int(round(plan['beats'] * BEAT * SR))
    stems = S.mix.render()
    stems = {name: data[:total].copy() for name, data in stems.items()}
    # the stop before the stamp: every stem closes (a 30 ms ramp) from a little after the last note to the run back
    if S.silence:
        a, z = int(S.silence[0] * BEAT * SR), int(S.silence[1] * BEAT * SR)
        ramp = int(0.03 * SR)
        env = np.ones(total)
        env[a:z] = 0.0
        env[a - ramp:a] = np.linspace(1, 0, ramp)
        env[z:z + ramp] = np.linspace(0, 1, ramp)
        for name in stems:
            stems[name] *= env[:, None]
    fade = int(0.06 * SR)
    for name in stems:
        stems[name][-fade:] *= np.linspace(1, 0, fade)[:, None]
    score = sum(stems.values())
    os.makedirs(OUT, exist_ok=True)
    base = os.path.join(OUT, f"V6-{cut.upper()}-{arrangement.upper()}")
    peak = np.max(np.abs(score))
    write_wav(base + '-score.wav', score * (0.5 / peak))
    loud, _ = lufs(base + '-score.wav')
    gain = (0.5 / peak) * 10 ** ((TARGET_LUFS - loud) / 20)
    if np.max(np.abs(score * gain)) > 0.89:                     # a peak over -1 dBFS: a soft knee, so the level holds
        over = score * gain
        score_out = np.tanh(over / 0.89) * 0.89 if np.max(np.abs(over)) > 0.98 else over
    else:
        score_out = score * gain
    write_wav(base + '-score.wav', score_out)
    for name, data in stems.items():
        write_wav(f'{base}-{name}.wav', data * gain)
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', base + '-score.wav', '-c:a', 'libvorbis', '-q:a', '7', base + '-score.ogg'], check=True)
    loud, peak_db = lufs(base + '-score.wav')
    marks = {name: {'beat': beat, 'seconds': round(beat * BEAT, 4), 'frame': int(round(beat * BEAT * 60))} for name, beat in sorted(S.marks.items(), key=lambda kv: kv[1])}
    info = {'cut': cut, 'arrangement': arrangement, 'bpm': BPM, 'beats': plan['beats'], 'seconds': round(plan['beats'] * BEAT, 4), 'samples': total, 'lufs': loud, 'peak_db': peak_db,
            'silence_seconds': [round(S.silence[0] * BEAT, 4), round(S.silence[1] * BEAT, 4)] if S.silence else None, 'marks': marks,
            'tracks': {name: len(tr['notes']) for name, tr in S.mix.tracks.items() if tr['notes']},
            'stem_rms_db': {name: round(float(20 * np.log10(max(1e-9, np.sqrt(np.mean((data * gain) ** 2))))), 1) for name, data in stems.items()}}
    json.dump(info, open(base + '-marks.json', 'w'), indent=1)
    print(f"{os.path.basename(base)}: {info['seconds']} s, {loud} LUFS, peak {peak_db} dBFS, tracks {len(info['tracks'])}, stems {info['stem_rms_db']}")
    return info


if __name__ == '__main__':
    args = [a for a in sys.argv[1:]]
    cuts = [a for a in args if a in ('master', 'teaser')] or ['master', 'teaser']
    arrs = [a for a in args if a in ('a', 'b')] or ['a', 'b']
    bank = Bank(LIBRARY)
    for cut in cuts:
        for arr in arrs:
            render(cut, arr, bank)

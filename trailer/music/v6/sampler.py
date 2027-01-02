"""A small sample player for the Versilian Studios Chamber Orchestra 2 Community Edition (VSCO 2 CE, CC0).

The library is plain WAV files whose names carry the note ("..._A#3_v2_rr1.wav"). Several sections are named an octave off,
some samples are tens of cents out, levels differ by 40 dB and sustained notes start after a long breath. So every sample is
measured once (onset, real pitch, level) and the player uses the measurements: it picks the nearest sample, resamples it to the
exact pitch, trims the breath, levels it, shapes the note, pans it and sends it to one shared hall.

    bank = Bank(r'C:/Dev/music_tools/vsco2')          # measures on first use, cached in <root>/_index_v6.json
    mix = Mix(seconds)
    mix.note('flute', t, dur, midi, vel)
    audio = mix.render()                               # float64 stereo, 48 kHz

Nothing here is heard by the script. `python sampler.py --check` renders a scale on every instrument and measures its tuning.
"""
import glob
import json
import os
import re
import sys
import warnings
from fractions import Fraction

import numpy as np
import scipy.io.wavfile as wf
import scipy.signal as ss

warnings.simplefilter('ignore')
SR = 48000
NOTE = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}
NAMES = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B']

# name: folder, file pattern, kind, the instrument's sounding range (MIDI) used to settle the octave of each sample
#   kind 'sus'  : a held note (breath trimmed, a release when the note ends)
#   kind 'short': a short note or a pluck (rings out on its own, cut softly if a ring limit is given)
INSTRUMENTS = {
    'harp':      ('Strings/Harp', 'KSHarp_*.wav', 'short', (24, 103)),
    'glock':     ('Percussion/Glock', 'glock_*.wav', 'short', (72, 108)),
    'marimba':   ('Percussion/Marimba', 'Marimba_*.wav', 'short', (36, 96)),
    'xylo':      ('Percussion/Xylo', 'Xylo_*.wav', 'short', (60, 108)),
    'vln_pizz':  ('Strings/Violin Section/Pizz', '*.wav', 'short', (55, 96)),
    'vla_pizz':  ('Strings/Viola Section/pizz', '*.wav', 'short', (48, 88)),
    'vc_pizz':   ('Strings/Cello Section/pizzT', '*.wav', 'short', (36, 76)),
    'cb_pizz':   ('Strings/Solo Contrabass/Pizz', '*.wav', 'short', (24, 60)),
    'vln_spic':  ('Strings/Violin Section/Spic', '*.wav', 'short', (55, 96)),
    'vla_spic':  ('Strings/Viola Section/spic', '*.wav', 'short', (48, 88)),
    'vc_spic':   ('Strings/Cello Section/spic', '*.wav', 'short', (36, 76)),
    'vln':       ('Strings/Violin Section/susVib', '*.wav', 'sus', (55, 96)),
    'vla':       ('Strings/Viola Section/susvib', '*.wav', 'sus', (48, 88)),
    'vc':        ('Strings/Cello Section/susvib', '*.wav', 'sus', (36, 76)),
    'flute':     ('Woodwinds/Flute/susvib', '*.wav', 'sus', (59, 96)),
    'flute_st':  ('Woodwinds/Flute/stac', '*.wav', 'short', (59, 96)),
    'clar':      ('Woodwinds/Clarinet/susLong', '*.wav', 'sus', (50, 91)),
    'clar_st':   ('Woodwinds/Clarinet/stac', '*.wav', 'short', (50, 91)),
    'bsn':       ('Woodwinds/Bassoon/sus', '*.wav', 'sus', (34, 72)),
    'bsn_st':    ('Woodwinds/Bassoon/stac', '*.wav', 'short', (34, 72)),
    'oboe':      ('Woodwinds/Oboe/Sus', '*.wav', 'sus', (58, 91)),
    'oboe_st':   ('Woodwinds/Oboe/Stacc', '*.wav', 'short', (58, 91)),
    'picc_st':   ('Woodwinds/Piccolo/Stac', '*.wav', 'short', (74, 108)),
    'horn':      ('Brass/F Horn/sus', '*.wav', 'sus', (34, 77)),
}
# unpitched percussion: name -> file pattern (velocity layers sorted by their measured level, round robins alternate)
PERCUSSION = {
    'tamb':     'Percussion/Tamb1-Hit_*.wav',
    'tamb_shake': 'Percussion/Tamb1-Shake_*.wav',
    'tri':      'Percussion/Triangle3-Hit_*.wav',
    'tri_mute': 'Percussion/Triangle3-HitM_*.wav',
    'bdrum':    'Percussion/BDrumNewhit_*.wav',
    'cym':      'Percussion/susCymb1-hit_*.wav',
    'crash':    'Percussion/cymbal-crash1_*.wav',
    'swell':    'Percussion/susCymb1-cresc-*.wav',
    'sleigh':   'Percussion/Sleighbells_*.wav',
    'snare':    'Percussion/Snare2-taps_*.wav',
    'claves':   'Percussion/Claves1_*.wav',
    'belltree': 'Percussion/BellTree_*.wav',
    'timp':     'Percussion/Timpani/Timpani?_Hit_*.wav',
}


def read_wav(path):
    sr, x = wf.read(path)
    if x.dtype.kind == 'i':
        x = x.astype(np.float64) / float(np.iinfo(x.dtype).max)
    elif x.dtype.kind == 'u':
        x = (x.astype(np.float64) - 128.0) / 128.0
    else:
        x = x.astype(np.float64)
    if x.ndim == 1:
        x = np.stack([x, x], axis=1)
    return sr, x[:, :2]


def named_class(name):
    found = re.search(r'_([A-G]#?)(-?\d)(?=[_.])', name)
    if not found:
        return None
    return NOTE[found.group(1)[0]] + (1 if '#' in found.group(1) else 0)


def onset_of(mono, sr, part=0.06):
    """The sample where the note starts: the envelope first passes `part` of its peak, stepped back 4 ms."""
    env = np.abs(mono)
    win = max(1, int(0.004 * sr))
    total = np.concatenate([[0.0], np.cumsum(env)])
    smooth = (total[win:] - total[:-win]) / win       # smooth[i] covers env[i:i+win]
    peak = smooth.max()
    if peak <= 0:
        return 0
    first = int(np.argmax(smooth > peak * part))
    return max(0, first - int(0.004 * sr))


def acf_pitch(seg, sr, candidates):
    """The candidate frequency the segment really has: the normalised autocorrelation near each candidate's period; the highest
    candidate within 85 % of the best score wins (a period's multiples score as well as the period itself)."""
    seg = seg - seg.mean()
    n = len(seg)
    spec = np.fft.rfft(seg * np.hanning(n), 2 * n)
    acf = np.fft.irfft(np.abs(spec) ** 2)[:n]
    if acf[0] <= 0:
        return None, 0.0
    acf = acf / acf[0]
    scored = []
    for f in candidates:
        lag = sr / f
        lo, hi = int(np.floor(lag / 1.045)), int(np.ceil(lag * 1.045))
        if lo < 2 or hi >= n - 2:
            continue
        k = lo + int(np.argmax(acf[lo:hi + 1]))
        # parabolic refinement
        if 1 <= k < n - 1:
            a, b, c = acf[k - 1], acf[k], acf[k + 1]
            shift = 0.5 * (a - c) / (a - 2 * b + c) if (a - 2 * b + c) != 0 else 0.0
        else:
            shift = 0.0
        scored.append((acf[k], sr / (k + shift), f))
    if not scored:
        return None, 0.0
    best = max(s[0] for s in scored)
    good = [s for s in scored if s[0] >= 0.85 * best]
    top = max(good, key=lambda s: s[1])
    return top[1], top[0]


def measure(path, kind, span):
    sr, x = read_wav(path)
    mono = x.mean(axis=1)
    start = onset_of(mono, sr)
    body = mono[start:]
    seconds = len(body) / sr
    # level: the loudest 300 ms (held notes) or 80 ms (short ones), as RMS
    win = int((0.3 if kind == 'sus' else 0.08) * sr)
    win = max(64, min(win, len(body)))
    head = body[:int(3.0 * sr)]                      # the loudest part of a note is in its first seconds
    win = max(64, min(win, len(head)))
    total = np.concatenate([[0.0], np.cumsum(head ** 2)])
    power = (total[win:] - total[:-win]) / win
    rms = float(np.sqrt(power.max())) if len(power) else 0.0
    entry = {'file': path.replace('\\', '/'), 'sr': sr, 'start': start, 'seconds': round(seconds, 3), 'rms': rms, 'peak': float(np.max(np.abs(mono)))}
    pc = named_class(os.path.basename(path))
    if pc is not None and span is not None:
        a = int((0.10 if kind == 'sus' else 0.03) * sr)
        b = a + int((0.40 if kind == 'sus' else 0.22) * sr)
        seg = body[a:min(b, len(body))]
        cands = [440.0 * 2 ** ((k - 69) / 12) for k in range(span[0] - 2, span[1] + 3) if k % 12 == pc]
        if len(seg) > 0.05 * sr and cands:
            f, score = acf_pitch(seg, sr, cands)
            if f:
                exact = 69 + 12 * np.log2(f / 440.0)
                entry['midi'] = float(exact)
                entry['score'] = round(float(score), 3)
    layer = re.search(r'_v(\d)', os.path.basename(path))
    entry['layer'] = int(layer.group(1)) if layer else 1
    return entry


class Bank:
    def __init__(self, root):
        self.root = root
        self.cache = {}
        index_path = os.path.join(root, '_index_v6.json')
        if os.path.exists(index_path):
            self.index = json.load(open(index_path))
        else:
            self.index = self._build()
            json.dump(self.index, open(index_path, 'w'), indent=1)
        self.rr = {}

    def _build(self):
        index = {'pitched': {}, 'perc': {}}
        for name, (folder, pattern, kind, span) in INSTRUMENTS.items():
            entries = []
            for path in sorted(glob.glob(os.path.join(self.root, folder, pattern))):
                entry = measure(path, kind, span)
                if 'midi' in entry and entry.get('score', 0) >= 0.5:
                    entries.append(entry)
            index['pitched'][name] = entries
        for name, pattern in PERCUSSION.items():
            entries = [measure(path, 'short', None) for path in sorted(glob.glob(os.path.join(self.root, pattern)))]
            if name == 'timp':
                for entry in entries:
                    sr, x = read_wav(entry['file'])
                    mono = x.mean(axis=1)[entry['start'] + int(0.05 * sr):][:int(0.5 * sr)]
                    f, score = acf_pitch(mono, sr, [440.0 * 2 ** ((k - 69) / 12) for k in range(36, 62)])
                    entry['midi'] = float(69 + 12 * np.log2(f / 440.0)) if f else None
                    entry['score'] = round(float(score), 3)
            index['perc'][name] = entries
        return index

    def audio(self, entry):
        key = entry['file']
        if key not in self.cache:
            sr, x = read_wav(key)
            self.cache[key] = x[entry['start']:]
        return self.cache[key]

    def pick(self, name, midi, vel):
        entries = self.index['pitched'][name]
        # nearest sample in pitch; among those within 0.6 semitone of the nearest, the velocity layer that fits, round robins in turn
        dist = [abs(e['midi'] - midi) for e in entries]
        nearest = min(dist)
        group = [e for e, d in zip(entries, dist) if d <= nearest + 0.6]
        layers = sorted({e['layer'] for e in group})
        want = layers[min(len(layers) - 1, int(vel / 128.0 * len(layers)))]
        group = [e for e in group if e['layer'] == want]
        turn = self.rr.get((name, round(midi)), 0)
        self.rr[(name, round(midi))] = turn + 1
        return group[turn % len(group)]

    def pick_perc(self, name, vel, midi=None):
        entries = self.index['perc'][name]
        if midi is not None:
            entries = [e for e in entries if e.get('midi')]
            nearest = min(abs(e['midi'] - midi) for e in entries)
            entries = [e for e in entries if abs(e['midi'] - midi) <= nearest + 0.5]
        entries = sorted(entries, key=lambda e: e['rms'])
        # loudness layers: split the sorted list by velocity, neighbours alternate
        pos = min(len(entries) - 1, int(vel / 128.0 * len(entries)))
        turn = self.rr.get((name, pos), 0)
        self.rr[(name, pos)] = turn + 1
        lo = max(0, pos - 1)
        pool = entries[lo:pos + 1]
        return pool[turn % len(pool)]


def resample(x, ratio):
    """x played `ratio` times faster (pitch up for ratio > 1), band-limited."""
    frac = Fraction(1.0 / ratio).limit_denominator(480)
    if frac.numerator == frac.denominator:
        return x
    return ss.resample_poly(x, frac.numerator, frac.denominator, axis=0)


def make_hall(seconds=1.9, seed=7, predelay=0.018, bright=5200.0):
    """A synthetic hall: sparse early reflections and an exponentially decaying, darkening noise tail, decorrelated left and right."""
    rng = np.random.default_rng(seed)
    n = int(seconds * SR)
    t = np.arange(n) / SR
    out = np.zeros((n + int(predelay * SR), 2))
    for ch in range(2):
        noise = rng.standard_normal(n)
        decay = 10 ** (-3.0 * t / seconds)            # -60 dB at `seconds`
        tail = noise * decay
        # the tail darkens with time: mix of a bright and a dark copy
        b1, a1 = ss.butter(2, bright / (SR / 2))
        b2, a2 = ss.butter(2, 1400.0 / (SR / 2))
        bright_part = ss.lfilter(b1, a1, tail)
        dark_part = ss.lfilter(b2, a2, tail)
        blend = np.clip(t / (seconds * 0.6), 0, 1)
        tail = bright_part * (1 - blend) + dark_part * blend
        tail *= np.clip(t / 0.03, 0, 1)                # the tail fades in over 30 ms, after the early reflections
        early = np.zeros(n)
        for k in range(9):
            at = int((0.006 + 0.0075 * k + rng.uniform(0, 0.004)) * SR)
            early[at] += rng.choice([-1, 1]) * 0.55 * (0.82 ** k)
        ir = early + tail * 0.5
        bh, ah = ss.butter(1, 180.0 / (SR / 2), btype='high')
        ir = ss.lfilter(bh, ah, ir)
        out[int(predelay * SR):, ch] = ir
    return out / np.sqrt(np.sum(out ** 2) / 2)


class Mix:
    """Notes are collected, then rendered onto per-instrument buses (dry + send), the sends convolved with the hall once."""

    def __init__(self, bank, seconds, seed=1):
        self.bank = bank
        self.n = int(seconds * SR) + SR * 4
        self.seconds = seconds
        self.tracks = {}
        self.rng = np.random.default_rng(seed)
        self.hall = make_hall()

    def track(self, name, inst, gain_db=0.0, pan=0.0, send_db=-12.0, release=0.16, ring=None, advance=0.0, attack=0.004, jitter=0.006, stem='melody'):
        self.tracks[name] = {'inst': inst, 'gain': 10 ** (gain_db / 20), 'pan': pan, 'send': 10 ** (send_db / 20), 'release': release, 'ring': ring,
                             'advance': advance, 'attack': attack, 'jitter': jitter, 'stem': stem, 'notes': []}

    def note(self, track, t, dur, midi, vel=90, human=True):
        self.tracks[track]['notes'].append((float(t), float(dur), midi, float(vel), human))

    def _place(self, bus, audio, at, gain, pan):
        if at < 0:
            audio = audio[-at:]
            at = 0
        end = min(len(bus), at + len(audio))
        if end <= at:
            return
        left = np.cos((pan + 1) * np.pi / 4)
        right = np.sin((pan + 1) * np.pi / 4)
        # the sample's own stereo picture is kept and leaned toward the pan
        seg = audio[:end - at]
        bus[at:end, 0] += seg[:, 0] * gain * left * 1.414
        bus[at:end, 1] += seg[:, 1] * gain * right * 1.414

    def render_track(self, name):
        tr = self.tracks[name]
        bus = np.zeros((self.n, 2))
        inst = tr['inst']
        pitched = inst in INSTRUMENTS
        kind = INSTRUMENTS[inst][2] if pitched else 'short'
        for t, dur, midi, vel, human in tr['notes']:
            if human:
                t += self.rng.normal(0, tr['jitter'])
                vel *= 1 + self.rng.normal(0, 0.04)
            vel = float(np.clip(vel, 1, 127))
            if pitched:
                entry = self.bank.pick(inst, midi, vel)
                ratio = 2 ** ((midi - entry['midi']) / 12) * entry['sr'] / SR
            else:
                entry = self.bank.pick_perc(inst, vel, midi)
                ratio = entry['sr'] / SR
                if midi is not None and entry.get('midi'):
                    ratio *= 2 ** ((midi - entry['midi']) / 12)
            src = self.bank.audio(entry)
            if kind == 'sus':
                src = src[:max(256, int((dur + tr['release'] + 0.05) * SR * ratio) + 64)]
            elif tr['ring'] is not None:
                src = src[:int((max(dur, 0.05) + tr['ring']) * SR * ratio) + 64]
            audio = resample(src, ratio).copy()
            # level: every sample to one reference, then the velocity curve
            level = (0.1 / max(entry['rms'], 1e-5)) * (vel / 100.0) ** 1.7
            n_att = max(1, int(tr['attack'] * SR))
            audio[:n_att] *= np.linspace(0, 1, n_att)[:, None]
            if kind == 'sus':
                hold = int(dur * SR)
                rel = int(tr['release'] * SR)
                audio = audio[:hold + rel]
                if len(audio) > hold:
                    tail = len(audio) - hold
                    audio[hold:] *= (np.linspace(1, 0, tail) ** 1.6)[:, None]
                else:
                    fade = min(len(audio), int(0.03 * SR))
                    audio[-fade:] *= np.linspace(1, 0, fade)[:, None]
            else:
                limit = len(audio) if tr['ring'] is None else min(len(audio), int((max(dur, 0.05) + tr['ring']) * SR))
                audio = audio[:limit]
                fade = min(len(audio), int((0.05 if tr['ring'] is None else min(tr['ring'], 0.25)) * SR))
                if fade > 0:
                    audio[-fade:] *= np.linspace(1, 0, fade)[:, None]
            at = int(round((t - tr['advance']) * SR))
            self._place(bus, audio, at, level * tr['gain'], tr['pan'])
        return bus

    def render(self, stems=None):
        """-> {stem name: stereo audio}, each with its share of the hall."""
        names = sorted({tr['stem'] for tr in self.tracks.values()})
        out = {}
        for stem in names:
            dry = np.zeros((self.n, 2))
            send = np.zeros((self.n, 2))
            for name, tr in self.tracks.items():
                if tr['stem'] != stem or not tr['notes']:
                    continue
                bus = self.render_track(name)
                dry += bus
                send += bus * tr['send']
            wet = np.stack([ss.fftconvolve(send[:, ch], self.hall[:, ch])[:self.n] for ch in range(2)], axis=1)
            out[stem] = dry + wet
        return out


def check(root):
    bank = Bank(root)
    print('pitched instruments:')
    for name, entries in bank.index['pitched'].items():
        mids = sorted(e['midi'] for e in entries)
        cents = [abs((m - round(m)) * 100) for m in mids]
        print(f"  {name:10s} {len(entries):3d} samples, {NAMES[int(round(mids[0])) % 12]}{int(round(mids[0])) // 12 - 1} to {NAMES[int(round(mids[-1])) % 12]}{int(round(mids[-1])) // 12 - 1}, "
              f"off by {np.mean(cents):.0f} cents on average (max {max(cents):.0f}), score min {min(e['score'] for e in entries):.2f}")
    print('percussion:')
    for name, entries in bank.index['perc'].items():
        extra = ''
        if name == 'timp':
            extra = ' pitches ' + ' '.join(sorted({f"{NAMES[int(round(e['midi'])) % 12]}{int(round(e['midi'])) // 12 - 1}" for e in entries if e.get('midi')}))
        print(f'  {name:10s} {len(entries):3d} samples{extra}')
    # tuning of what the player puts out: a chromatic run on each instrument, measured
    print('rendered tuning (cents off, mean abs / max):')
    for name, (folder, pattern, kind, span) in INSTRUMENTS.items():
        mids = sorted(e['midi'] for e in bank.index['pitched'][name])
        lo, hi = int(np.ceil(mids[0])), int(np.floor(mids[-1]))
        mix = Mix(bank, (hi - lo + 1) * 0.8 + 1)
        mix.track('t', name, send_db=-90, jitter=0.0)
        for i, k in enumerate(range(lo, hi + 1)):
            mix.note('t', i * 0.8, 0.5, k, 90, human=False)
        audio = mix.render()['melody'].mean(axis=1)
        errs = []
        for i, k in enumerate(range(lo, hi + 1)):
            a = int((i * 0.8 + (0.1 if kind == 'sus' else 0.03)) * SR)
            seg = audio[a:a + int(0.3 * SR)]
            f, score = acf_pitch(seg, SR, [440.0 * 2 ** ((k + d - 69) / 12) for d in (-12, 0, 12)])
            if f and score > 0.4:
                errs.append(abs(1200 * np.log2(f / (440.0 * 2 ** ((k - 69) / 12)))))
        errs = np.array(errs)
        octave = int(np.sum(errs > 600))
        fine = errs[errs <= 600]
        print(f'  {name:10s} {len(errs):3d} notes: {fine.mean():5.1f} / {fine.max():5.1f}' + (f'   OCTAVE ERRORS: {octave}' if octave else ''))


if __name__ == '__main__':
    if '--check' in sys.argv:
        check(sys.argv[sys.argv.index('--check') + 1] if len(sys.argv) > sys.argv.index('--check') + 1 else 'C:/Dev/music_tools/vsco2')

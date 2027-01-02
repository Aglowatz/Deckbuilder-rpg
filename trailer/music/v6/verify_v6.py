"""Measure a rendered V6 score (it was written without being heard): level per section and per stem, the silence before the stamp,
and the strongest pitch classes per bar against the chords the score asks for.

    python verify_v6.py <out dir> V6-MASTER-A
"""
import json
import os
import sys

import numpy as np
import scipy.io.wavfile as wf

NAMES = ['C', 'C#', 'D', 'Eb', 'E', 'F', 'F#', 'G', 'Ab', 'A', 'Bb', 'B']


def load(path):
    sr, data = wf.read(path)
    return sr, data.astype(np.float64) / (2 ** 31 - 1)


def db(x):
    return 20 * np.log10(max(1e-9, float(np.sqrt(np.mean(x ** 2)))))


def chroma(mono, sr):
    n = len(mono)
    if n < 2048:
        return np.zeros(12)
    spec = np.abs(np.fft.rfft(mono * np.hanning(n))) ** 2
    freqs = np.fft.rfftfreq(n, 1 / sr)
    keep = (freqs > 60) & (freqs < 2000)
    midi = 69 + 12 * np.log2(freqs[keep] / 440.0)
    out = np.zeros(12)
    np.add.at(out, np.round(midi).astype(int) % 12, spec[keep])
    return out / max(out.sum(), 1e-12)


def main(folder, base):
    info = json.load(open(os.path.join(folder, base + '-marks.json')))
    sr, score = load(os.path.join(folder, base + '-score.wav'))
    beat = 60.0 / info['bpm']
    marks = sorted(((m['beat'], name) for name, m in info['marks'].items()))
    sections = [(b, name) for b, name in marks if name in ('welcome', 'setup', 'choose', 'beef', 'gour', 'refuse', 'necro', 'collection', 'build', 'climax', 'end')]
    sections = [(0, 'pickup')] + sections + [(info['beats'], 'END')]
    stems = {name: load(os.path.join(folder, f'{base}-{name}.wav'))[1] for name in ('melody', 'strings', 'pulse', 'percussion')}
    print(f"{base}: {len(score) / sr:.3f} s, {info['lufs']} LUFS, peak {info['peak_db']} dBFS")
    print('section        beats     all   melody strings  pulse   perc   crest')
    for (a, name), (z, _) in zip(sections, sections[1:]):
        i, j = int(a * beat * sr), int(z * beat * sr)
        part = score[i:j]
        crest = 20 * np.log10(np.max(np.abs(part)) + 1e-9) - db(part)
        print(f"  {name:11s} {a:5.1f}-{z:5.1f} {db(part):6.1f}  " + '  '.join(f"{db(stems[s][i:j]):6.1f}" for s in stems) + f"  {crest:5.1f}")
    if info.get('silence_seconds'):
        a, z = info['silence_seconds']
        part = score[int((a + 0.05) * sr):int((z - 0.02) * sr)]
        print(f"silence {a:.2f}-{z:.2f} s ({z - a:.2f} s): {db(part):.1f} dB RMS, peak {20 * np.log10(np.max(np.abs(part)) + 1e-9):.1f} dB")
    print('strongest pitch classes per bar (4 beats from the first downbeat):')
    first = info['marks'].get('welcome', {'beat': 0})['beat']
    mono = score.mean(axis=1)
    b = first
    row = []
    while b + 2 <= info['beats']:
        seg = mono[int(b * beat * sr):int(min(info['beats'], b + 4) * beat * sr)]
        c = chroma(seg, sr)
        top = np.argsort(c)[::-1][:4]
        row.append(f"{b:5.1f}: " + ' '.join(f"{NAMES[k]}{int(c[k] * 100):02d}" for k in top))
        b += 4
    for i in range(0, len(row), 3):
        print('   ' + '   |   '.join(row[i:i + 3]))
    # short-term loudness curve, one value per 2 beats (for a look at the arc)
    curve = []
    b = 0
    while b < info['beats']:
        curve.append(db(score[int(b * beat * sr):int((b + 2) * beat * sr)]))
        b += 2
    print('level every 2 beats:', ' '.join(f"{v:.0f}" for v in curve))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])

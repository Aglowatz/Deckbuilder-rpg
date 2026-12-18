"""TRAILER-V2-B: the trailer edit of an EXISTING game track, cut to the same landmarks as TRAILER-V2-A.

    python trailer/music/build_option_b.py          (writes out/TRAILER-V2-B.wav/.ogg and out/TRAILER-V2-B-TEASER.wav/.ogg)

Source: assets/audio/music/MUS-BEEF-DUN-BATTLE.ogg (House of Gains battle, E minor, techno hard rock). It is exactly 150 BPM and its
file starts on bar 1 beat 1, so every cut is on a bar line of the 0.4 s beat grid with NO time-stretch (beat offset 0 everywhere).
Each join is a 10 ms equal-power crossfade that ends 2 ms before the bar line, so the downbeat's attack is always the incoming section's.
The dead stop is a 90 ms fade from 20 ms after the stop; the hole is digital silence; the re-entry starts 3 ms before its downbeat.
The final hit is the source's biggest downbeat (drop 3, bar 77) frozen into a hall tail (the game's own reverb code): the track is a
loop and has no ending of its own.
"""
import os
import subprocess
import sys

import numpy as np
import scipy.io.wavfile as wf
import scipy.signal as ss

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import analysis as A  # noqa: E402

SR = A.SR
R = A.R
SOURCE_ID = 'MUS-BEEF-DUN-BATTLE'
SOURCE = os.path.join(A.REPO, 'assets', 'audio', 'music', SOURCE_ID + '.ogg')
BAR = 1.6                      # seconds, 150 BPM 4/4
TARGET_LUFS = -13.0
CEILING = -1.6
OUT = os.path.join(HERE, 'out')

# Source bars (counted from 0): intro 0-3, riff hammered 4-15, build 1 16-19, drop 1 20-35, breakdown 36-43, build 2 44-47,
# drop 2 48-71, build 3 72-75, drop 3 76-89, outro riff 90-91, outro 92-95.
# An edit = list of (target bar, source bar, bars, label). Bars count from 0; times = bar * 1.6 s.
EDITS = {
    'TRAILER-V2-B': dict(
        bars=47, stop_bar=29, reentry_bar=30, hit_bar=44,
        segs=[(0, 4, 6, 'Hook: riff hammered (crash on the first frame)'),
              (6, 20, 8, 'Adventure: drop 1 (the motif and its answer on the lead guitar)'),
              (14, 40, 4, 'Build: second half of the half-time breakdown (the lick)'),
              (18, 44, 4, 'Build: build 2 (kick pulse, snare roll, riser)'),
              (22, 48, 7, 'Four Paths: drop 2 (crashes every 4 bars), stops dead after 7 bars'),
              (30, 76, 14, 'Finale: drop 3 complete')]),
    'TRAILER-V2-B-TEASER': dict(
        bars=19, stop_bar=11, reentry_bar=12, hit_bar=16,
        segs=[(0, 4, 4, 'Hook: riff hammered'),
              (4, 48, 7, 'Four Paths: drop 2, stops dead after 7 bars'),
              (12, 76, 4, 'Finale: drop 3, first 4 bars')]),
}
HIT_SOURCE_BAR = 76            # the downbeat frozen for the final hit


def final_hit(src):
    """The source's biggest downbeat, held: 0.45 s of the hit (fading from 0.15 s) + a 4.6 s hall tail of it."""
    a = int(HIT_SOURCE_BAR * BAR * SR) - int(0.003 * SR)
    n = int(0.45 * SR)
    dry = src[a:a + n].copy()
    env = np.ones(n)
    f0 = int(0.153 * SR)
    env[f0:] = 0.5 * (1 + np.cos(np.linspace(0, np.pi, n - f0)))
    env[: int(0.003 * SR)] = np.linspace(0, 1, int(0.003 * SR))
    dry *= env[:, None]
    rng = np.random.default_rng(11)
    L = int(4.7 * SR)
    t = np.arange(L) / SR
    ir = rng.standard_normal((L, 2)) * np.exp(-t * 6.9 / 4.6)[:, None]
    sos = ss.butter(2, [70 / (SR / 2), 6500 / (SR / 2)], 'band', output='sos')
    ir = ss.sosfilt(sos, ir, axis=0)
    ir[: int(0.010 * SR)] = 0
    ir /= np.sqrt((ir ** 2).sum(axis=0))
    wet = np.stack([ss.fftconvolve(dry[:, c], ir[:, c]) for c in range(2)], axis=1)
    out = np.zeros_like(wet)
    out[:n] += dry
    out += wet * 2.2
    return out, int(0.003 * SR)          # audio, pre-roll samples before the downbeat


def build(name):
    e = EDITS[name]
    src = A.decode(SOURCE)
    N = int(round(e['bars'] * BAR * SR))
    out = np.zeros((N + 5 * SR, 2))
    xf, gap = int(0.010 * SR), int(0.002 * SR)
    pre = int(0.003 * SR)
    joins = []
    for i, (tb, sb, nb, label) in enumerate(e['segs']):
        t0, s0, n = int(round(tb * BAR * SR)), int(round(sb * BAR * SR)), int(round(nb * BAR * SR))
        prev = e['segs'][i - 1] if i else None
        contiguous_target = prev is not None and prev[0] + prev[2] == tb
        contiguous_source = contiguous_target and prev[1] + prev[2] == sb
        if i == 0:
            out[t0:t0 + n] = src[s0:s0 + n]
        elif contiguous_source:
            out[t0:t0 + n] = src[s0:s0 + n]                       # uncut in the source: no join at all
        elif contiguous_target:
            # equal-power crossfade over [t0 - gap - xf, t0 - gap): outgoing = what is already there, incoming = the source before s0
            a = t0 - gap - xf
            th = np.linspace(0, np.pi / 2, xf)
            out[a:a + xf] = out[a:a + xf] * np.cos(th)[:, None] + src[s0 - gap - xf:s0 - gap] * np.sin(th)[:, None]
            out[a + xf:t0] = src[s0 - gap:s0]
            out[t0:t0 + n] = src[s0:s0 + n]
            joins.append({'at_s': round(tb * BAR, 3), 'from_source_s': round((prev[1] + prev[2]) * BAR, 3), 'to_source_s': round(sb * BAR, 3),
                          'crossfade_ms': 10})
        else:
            # after the silence: a 3 ms fade-in just before the downbeat
            out[t0 - pre:t0] = src[s0 - pre:s0] * np.linspace(0, 1, pre)[:, None]
            out[t0:t0 + n] = src[s0:s0 + n]
    # the dead stop
    st = int(round(e['stop_bar'] * BAR * SR))
    re = int(round(e['reentry_bar'] * BAR * SR))
    a, b = st + int(0.02 * SR), st + int(0.11 * SR)
    # the bar after the stop is not in the edit, but let the stopped chord's first 110 ms come from the source so the cut is a choke
    last = [s for s in e['segs'] if s[0] + s[2] == e['stop_bar']][0]
    s_end = int(round((last[1] + last[2]) * BAR * SR))
    out[st:b] = src[s_end:s_end + (b - st)]
    g = np.ones(b - a)
    g[:] = 0.5 * (1 + np.cos(np.linspace(0, np.pi, b - a)))
    out[a:b] *= g[:, None]
    out[b:re - pre] = 0
    # the final hit and its ring-out
    hb = int(round(e['hit_bar'] * BAR * SR))
    hit, hpre = final_hit(src)
    # a 60 ms breath before the hit (down 12 dB) so it lands harder, then the hit replaces everything
    k = int(0.06 * SR)
    out[hb - k:hb - hpre] *= (1 - 0.75 * np.linspace(0, 1, k - hpre) ** 0.5)[:, None]
    out[hb - hpre:] = 0
    m = min(len(hit), len(out) - (hb - hpre))
    out[hb - hpre:hb - hpre + m] = hit[:m] * 1.25
    out = out[:N]
    e0, e1 = N - int(1.2 * SR), N - int(0.2 * SR)
    out[e0:e1] *= (0.5 * (1 + np.cos(np.linspace(0, np.pi, e1 - e0))))[:, None]
    out[e1:] = 0
    # loudness and ceiling (the source is already bus-glued: gain + look-ahead limiter only)
    for _ in range(6):
        out *= 10 ** ((TARGET_LUFS - R.lufs(out)) / 20)
        if R.true_peak_db(out) <= CEILING + 0.05:
            break
        out = R.limit(out, CEILING - 0.2, circular=False, release=0.12)
    out[b:re - pre] = 0
    out[e1:] = 0
    base = os.path.join(OUT, name)
    tmpf = base + '_f32.wav'
    wf.write(tmpf, SR, out.astype(np.float32))
    subprocess.run([A.FF, '-v', 'error', '-y', '-i', tmpf, '-c:a', 'pcm_s24le', '-ar', str(SR), base + '.wav'], check=True)
    subprocess.run([A.FF, '-v', 'error', '-y', '-i', tmpf, '-c:a', 'libvorbis', '-q:a', '7', '-ar', str(SR), base + '.ogg'], check=True)
    os.remove(tmpf)
    print(f'{name}: {len(out) / SR:.3f} s, {R.lufs(out):.2f} LUFS, TP {R.true_peak_db(out):.2f} dB, joins {joins}')
    return joins


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for nm in EDITS:
        build(nm)

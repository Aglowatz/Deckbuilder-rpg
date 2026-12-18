"""Shared audio measurements for the trailer music (audition, verification). numpy/scipy + ffmpeg only."""
import os
import shutil
import subprocess
import sys

import numpy as np
import scipy.signal as ss

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(REPO, 'tools', 'music'))
from lib import render as R  # noqa: E402  (the game's own loudness / true-peak code)

SR = 48000
FF = shutil.which('ffmpeg') or 'ffmpeg'


def decode(path, start=None, dur=None):
    cmd = [FF, '-v', 'error']
    if start is not None:
        cmd += ['-ss', f'{start}']
    if dur is not None:
        cmd += ['-t', f'{dur}']
    cmd += ['-i', path, '-f', 'f32le', '-ac', '2', '-ar', str(SR), '-']
    raw = subprocess.run(cmd, capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).reshape(-1, 2).astype(np.float64)


HOP = 480          # 10 ms
WIN = 2048


def spectrogram(x):
    mono = x.mean(axis=1)
    f, t, Z = ss.stft(mono, SR, window='hann', nperseg=WIN, noverlap=WIN - HOP, boundary=None, padded=False)
    return f, np.abs(Z)


def onset_env(x):
    """Spectral flux (log-compressed, half-wave rectified), one value per 10 ms."""
    f, S = spectrogram(x)
    L = np.log1p(100 * S)
    d = np.diff(L, axis=1)
    return np.concatenate([[0], np.maximum(d, 0).sum(axis=0)]), f, S


def tempo(env, lo=95, hi=190):
    """BPM by autocorrelation of the onset envelope, harmonic-summed; returns (bpm, strength) and the candidate list."""
    e = env - env.mean()
    n = len(e)
    ac = ss.fftconvolve(e, e[::-1])[n - 1:]
    ac /= ac[0] + 1e-12
    fps = SR / HOP
    best = []
    for bpm in np.arange(lo, hi + 0.01, 0.25):
        lag = 60.0 / bpm * fps
        sc = 0.0
        for k, w in ((1, 1.0), (2, 0.8), (4, 0.6), (8, 0.4)):
            i = lag * k
            if i + 1 < len(ac):
                i0 = int(i)
                sc += w * (ac[i0] * (1 - (i - i0)) + ac[i0 + 1] * (i - i0))
        best.append((sc, bpm))
    best.sort(reverse=True)
    return best[0][1], best[0][0], best[:5]


def onset_times(env, thresh=1.4):
    """Peak-picked onsets (seconds): local maxima above a moving median * thresh + floor."""
    from scipy.ndimage import median_filter, maximum_filter1d
    med = median_filter(env, size=31)
    floor = 0.08 * np.percentile(env, 99)
    pk = (env == maximum_filter1d(env, size=7)) & (env > med * thresh + floor)
    return np.nonzero(pk)[0] * HOP / SR


def short_term(x, win=3.0, hop=0.5):
    """Short-term loudness (LUFS, 3 s windows)."""
    z, starts = R._block_power(x, block=win, hop=hop)
    return starts / SR, -0.691 + 10 * np.log10(z + 1e-12)


def momentary(x):
    z, starts = R._block_power(x, block=0.4, hop=0.1)
    return starts / SR, -0.691 + 10 * np.log10(z + 1e-12)


def band_db(x, lo, hi):
    sos = ss.butter(4, [lo / (SR / 2), hi / (SR / 2)], 'band', output='sos')
    y = ss.sosfilt(sos, x.mean(axis=1))
    return float(10 * np.log10(np.mean(y ** 2) + 1e-12))


def features(x):
    env, f, S = onset_env(x)
    bpm, strength, cands = tempo(env)
    on = onset_times(env)
    P = (S ** 2).sum(axis=1)
    centroid = float((f * P).sum() / (P.sum() + 1e-12))
    st_t, st = short_term(x)
    full = 10 * np.log10(np.mean(x ** 2) + 1e-12)
    return {
        'bpm': float(bpm), 'pulse': float(strength), 'cands': [(float(b), round(float(s), 3)) for s, b in cands],
        'onsets_per_s': len(on) / (len(x) / SR), 'flux': float(env.mean()),
        'centroid': centroid, 'low_db': band_db(x, 30, 150) - full, 'high_db': band_db(x, 4000, 12000) - full,
        'lufs': R.lufs(x), 'st_max': float(st.max()), 'st_min': float(st.min()), 'st_p10': float(np.percentile(st, 10)),
        'st_p90': float(np.percentile(st, 90)), 'st_t': st_t, 'st': st, 'seconds': len(x) / SR,
    }


def onset_near(x, t, search=0.045):
    """Locate the attack nearest to grid time t. The signal is high-passed at 2.5 kHz (stick / cymbal / pick transients), its power
    smoothed over 2 ms; the attack is where that envelope first crosses half-way between the level just before the search window and the
    peak inside it. Returns (offset_ms, rise_db): rise = full-band level in the 40 ms after t over the 40 ms before t - 5 ms."""
    sos = ss.butter(4, 2500 / (SR / 2), 'high', output='sos')
    a0 = max(0, int((t - 0.2) * SR))
    seg = x[a0:int((t + 0.2) * SR)]
    hp = ss.sosfilt(sos, seg, axis=0)
    pw = (hp ** 2).sum(axis=1)
    k = int(0.002 * SR)
    sm = np.convolve(pw, np.ones(k) / k, mode='same')
    c = int(round(t * SR)) - a0
    a, b = max(0, c - int(search * SR)), min(len(sm), c + int(search * SR))
    pre = sm[max(0, a - int(0.03 * SR)):max(1, a)].mean() if a > 0 else 0.0
    pk = sm[a:b].max()
    thr = pre + 0.5 * (pk - pre)
    idx = np.nonzero(sm[a:b] >= thr)[0]
    ti = (a + int(idx[0]) - k // 2) / SR + a0 / SR if len(idx) else t
    w = int(0.04 * SR)
    cc = int(round(t * SR))
    post = x[cc:cc + w]
    prex = x[max(0, cc - w - int(0.005 * SR)):max(1, cc - int(0.005 * SR))] if cc > 0 else np.zeros((1, 2))
    rise = 10 * np.log10(np.mean(post ** 2) + 1e-12) - 10 * np.log10(np.mean(prex ** 2) + 1e-12)
    return 1000 * (ti - t), float(rise)


def flux_peak(x, t, env=None):
    """How much the spectral-flux onset strength at t (best frame within +-15 ms) stands above the median of the 2 s around it."""
    if env is None:
        env, _, _ = onset_env(x)
    off = (WIN // 2) / SR                      # frame centres
    i = int(round((t - off) * SR / HOP))
    lo, hi = max(0, i - 2), min(len(env), i + 4)
    j = lo + int(np.argmax(env[lo:hi]))
    a, b = max(0, i - 100), min(len(env), i + 100)
    med = np.median(env[a:b]) + 1e-9
    p90 = np.percentile(env[a:b], 90) + 1e-9
    return float(env[j] / med), float(env[j] / p90), 1000 * ((j * HOP / SR + off) - t)


def rms_dbfs(x, t0, t1):
    seg = x[int(t0 * SR):int(t1 * SR)]
    return float(10 * np.log10(np.mean(seg ** 2) + 1e-14)) if len(seg) else -140.0


def peak_dbfs(x, t0, t1):
    seg = x[int(t0 * SR):int(t1 * SR)]
    return float(20 * np.log10(np.max(np.abs(seg)) + 1e-9)) if len(seg) else -180.0


def attack_broadband(x, t):
    """Where the hit at grid time t really starts, full band, 1 ms resolution: the first millisecond in [t - 8 ms, t + 25 ms] whose peak
    level is at least 3 dB over the loudest millisecond of [t - 25 ms, t - 8 ms] and within 12 dB of the loudest of [t, t + 25 ms].
    Returns (offset_ms or None when the music before is as loud as the hit, pre_db, post_db)."""
    step = SR // 1000
    c = int(round(t * SR))
    a = c - 25 * step
    seg = np.abs(x[max(0, a):c + 25 * step]).max(axis=1)
    if a < 0:
        seg = np.concatenate([np.zeros(-a), seg])
    e = 20 * np.log10(seg[: len(seg) // step * step].reshape(-1, step).max(axis=1) + 1e-7)     # 50 values, index 25 = t
    pre = float(e[:17].max())
    post = float(e[25:].max())
    thr = max(pre + 3.0, post - 12.0)
    if pre + 3.0 > post:
        return None, pre, post
    idx = np.nonzero(e[17:] >= thr)[0]
    return (float(17 + idx[0] - 25) if len(idx) else None), pre, post

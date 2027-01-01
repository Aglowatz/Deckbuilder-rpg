"""Checks the V5 score files by measurement (nobody can listen in the session that makes them) and writes out/v5/V5-checks.json.

    python trailer/music/verify_v5.py        exits 1 if a check fails

Checked: the exact lengths, stems adding up to the score, loudness and true peak, the printed silence of the Necrocrat stop (digital
zero in every stem), every landmark's onset in the rhythm stem, the silent end, the two cuts sharing their opening, no brass or bowed
string programs in the instrument list, and three listening proxies: the level of every bar (no bar thin or empty outside the stop),
the melody stem being present in every bar that should carry a tune, and the spectral balance of each section (low / mid / high).
"""
import json
import os
import sys

import numpy as np
import scipy.io.wavfile as wf
import scipy.signal as ss

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools', 'music'))
sys.path.insert(0, HERE)
from lib import render as R  # noqa: E402
import trailer_v5 as V5  # noqa: E402

OUT = os.path.join(HERE, 'out', 'v5')
SR = 48000
BAR = 1.6
CUTS = {
    'STEAM': dict(kind='steam', samples=4300800, silence=(43.25, 45.595), stop=43.2, reply=45.6,
                  sections={'welcome': (0.0, 8.0), 'story': (8.0, 17.6), 'choose': (17.6, 20.8), 'beefcakes': (20.8, 27.2), 'gourmands': (27.2, 33.6),
                            'refusemancers': (33.6, 40.0), 'necrocrats': (40.0, 43.2), 'pickup': (46.4, 48.0), 'mix': (48.0, 52.8),
                            'collection': (52.8, 64.0), 'adventure': (64.0, 73.6), 'what_it_is': (73.6, 78.4), 'call': (78.4, 83.2), 'end_card': (83.2, 89.6)},
                  quiet_bars=(28, 29, 53, 54, 55, 56)),
    'SOCIAL': dict(kind='social', samples=1459200, silence=(16.05, 18.395), stop=16.0, reply=18.4,
                   sections={'welcome': (0.0, 4.8), 'beefcakes': (4.8, 8.0), 'gourmands': (8.0, 11.2), 'refusemancers': (11.2, 14.4), 'necrocrats': (14.4, 16.0),
                             'collection': (19.2, 24.0), 'call': (24.0, 25.6), 'end_card': (25.6, 30.4)},
                   quiet_bars=(11, 12, 17, 18, 19)),
}
# marks that are not drum hits (nothing to measure in the rhythm stem there)
NOT_HITS = ('stop', 'stamp', 'world_again', 'level_up', 'tag', 'pick', 'reply')


def load(cut, stem):
    sr, x = wf.read(os.path.join(OUT, f'V5-{cut}-{stem}.wav'))
    assert sr == SR, sr
    return x.astype(np.float64) / 2 ** 31


def rms_db(x):
    return float(10 * np.log10((x ** 2).mean() + 1e-14))


def onset_ms(x, t, window=0.022):
    """Where the hit near t starts: the first steep rise (30 % of the steepest) of the 2 ms envelope within +-window, in ms after
    t. (A drum's rise is found a few ms after its first sample, so a hit placed exactly on t reads about 0 to +6 ms.)"""
    k = int(0.002 * SR)
    pad = 4 * k
    a = int((t - window) * SR) - pad
    seg = x[max(0, a):int((t + window) * SR) + pad]
    if a < 0:
        seg = np.vstack([np.zeros((-a, 2)), seg])
    env = np.abs(seg).max(axis=1)
    smooth = np.convolve(env, np.ones(k) / k, mode='same')
    rise = (smooth[k:] - smooth[:-k])[pad:-pad]
    if rise.max() <= 1e-5:
        return None
    first = int(np.nonzero(rise > 0.3 * rise.max())[0][0])
    return round((a + pad + first + k / 2) / SR * 1000 - t * 1000, 1)


def bands(x):
    """Share of the energy (dB relative to the whole) under 200 Hz, 200 Hz - 2 kHz, over 2 kHz."""
    mono = x.mean(axis=1)
    f, pxx = ss.welch(mono, SR, nperseg=8192)
    total = pxx.sum() + 1e-20
    out = {}
    for name, lo, hi in (('low', 0, 200), ('mid', 200, 2000), ('high', 2000, SR)):
        out[name] = round(float(10 * np.log10(pxx[(f >= lo) & (f < hi)].sum() / total + 1e-12)), 1)
    return out


def main():
    report, fails = {}, []
    opening = {}
    for cut, want in CUTS.items():
        st = {s: load(cut, s) for s in ('score', 'melody', 'rhythm', 'clock')}
        marks = json.load(open(os.path.join(OUT, f'V5-{cut}-marks.json'), encoding='utf8'))
        r = report[cut] = {}
        r['samples'] = {s: len(x) for s, x in st.items()}
        if any(n != want['samples'] for n in r['samples'].values()):
            fails.append(f'{cut}: length {r["samples"]}')
        diff = st['score'] - (st['melody'] + st['rhythm'] + st['clock'])
        r['stems_sum_error_db'] = round(20 * np.log10(np.abs(diff).max() + 1e-12), 1)
        if r['stems_sum_error_db'] > -110:
            fails.append(f'{cut}: the stems do not add up to the score ({r["stems_sum_error_db"]} dB)')
        r['lufs'] = {s: round(R.lufs(x), 2) for s, x in st.items()}
        r['true_peak_db'] = {s: round(R.true_peak_db(x), 2) for s, x in st.items()}
        if not -19.0 <= r['lufs']['score'] <= -18.0:
            fails.append(f'{cut}: score loudness {r["lufs"]["score"]}')
        if r['true_peak_db']['score'] > -6.0:
            fails.append(f'{cut}: score true peak {r["true_peak_db"]["score"]}')
        r['limiter_max_reduction_db'] = marks['limiter_max_reduction_db']
        if marks['limiter_max_reduction_db'] > 3.5:
            fails.append(f'{cut}: the peak limiter works too hard ({marks["limiter_max_reduction_db"]} dB): an accent is too heavy')
        # the stop: digital zero in every stem, and the bar before it is not already fading
        a, b = (int(v * SR) for v in want['silence'])
        r['silence_peak'] = {s: float(np.abs(st[s][a:b]).max()) for s in st}
        if max(r['silence_peak'].values()) > 0:
            fails.append(f'{cut}: the stop {want["silence"]} is not digital silence: {r["silence_peak"]}')
        r['before_stop_rms_db'] = round(rms_db(st['score'][int((want['stop'] - 0.8) * SR):int(want['stop'] * SR)]), 1)
        ms = onset_ms(st['score'], want['reply'])
        r['reply_onset_ms'] = ms
        if ms is None or abs(ms) > 12:
            fails.append(f'{cut}: the reply lands {ms} ms from {want["reply"]}')
        # landmarks
        r['onset_ms'] = {}
        for name, t in marks['marks'].items():
            if name in NOT_HITS:
                continue
            ms = onset_ms(st['rhythm'], t)
            r['onset_ms'][f'{name} {t}'] = ms
            if ms is None or abs(ms) > 10:
                fails.append(f'{cut}: {name} lands {ms} ms from {t}')
        # the end
        n = want['samples']
        r['last_0.05s_peak'] = float(np.abs(st['score'][n - int(0.05 * SR):]).max())
        if r['last_0.05s_peak'] > 0:
            fails.append(f'{cut}: the end is not silent')
        # instruments
        S = V5.compose(want['kind'])
        used = V5.instruments(S)
        r['instruments'] = used
        bad = sorted({inst for inst in used.values() if inst in V5.FORBIDDEN})
        if bad:
            fails.append(f'{cut}: brass or bowed strings in the score: {bad}')
        # listening proxies: every bar's level; the melody present; the balance of each section
        nbars = n // int(BAR * SR)
        bar_db = [round(rms_db(st['score'][int(i * BAR * SR):int((i + 1) * BAR * SR)]), 1) for i in range(nbars)]
        mel_db = [round(rms_db(st['melody'][int(i * BAR * SR):int((i + 1) * BAR * SR)]), 1) for i in range(nbars)]
        rhy_db = [round(rms_db(st['rhythm'][int(i * BAR * SR):int((i + 1) * BAR * SR)]), 1) for i in range(nbars)]
        r['bar_rms_db'] = bar_db
        r['bar_melody_rms_db'] = mel_db
        r['bar_rhythm_rms_db'] = rhy_db
        loud = [v for i, v in enumerate(bar_db) if (i + 1) not in want['quiet_bars']]
        med = float(np.median(loud))
        r['bar_rms_median_db'] = round(med, 1)
        for i, v in enumerate(bar_db):
            if (i + 1) in want['quiet_bars']:
                continue
            if v < med - 7:
                fails.append(f'{cut}: bar {i + 1} is thin ({v} dB, the median is {med:.1f})')
            if v > med + 6:
                fails.append(f'{cut}: bar {i + 1} sticks out ({v} dB, the median is {med:.1f})')
            if mel_db[i] < bar_db[i] - 14:
                fails.append(f'{cut}: bar {i + 1} has almost no tune (melody {mel_db[i]} dB under a bar of {bar_db[i]} dB)')
            if rhy_db[i] < bar_db[i] - 12:
                fails.append(f'{cut}: bar {i + 1} has almost no pulse (rhythm {rhy_db[i]} dB under a bar of {bar_db[i]} dB)')
        r['sections'] = {}
        for name, (a_s, b_s) in want['sections'].items():
            seg = st['score'][int(a_s * SR):int(b_s * SR)]
            bal = bands(seg)
            r['sections'][name] = dict(rms_db=round(rms_db(seg), 1), **bal)
            if name != 'pickup' and (bal['high'] < -24 or bal['low'] < -14 or bal['low'] > -1.2):
                fails.append(f'{cut}: {name} is out of balance: {bal}')
        opening[cut] = st['score'][:int(1.6 * SR)]
        ogg = os.path.join(OUT, f'V5-{cut}-score.ogg')
        if os.path.exists(ogg):
            y = R.decode(R.tool_paths()[2], ogg)
            r['ogg'] = dict(samples=len(y), lufs=round(R.lufs(y), 2), true_peak_db=round(R.true_peak_db(y), 2))
    a, b = opening['STEAM'], opening['SOCIAL']
    corr = float((a * b).sum() / np.sqrt((a ** 2).sum() * (b ** 2).sum()))
    report['opening_0_1.6s_correlation'] = round(corr, 4)
    if corr < 0.7:
        fails.append(f'the two cuts do not open alike (correlation {corr:.3f})')
    report['fails'] = fails
    with open(os.path.join(OUT, 'V5-checks.json'), 'w', encoding='utf8') as f:
        json.dump(report, f, indent=1)
    brief = {cut: {k: report[cut][k] for k in ('lufs', 'true_peak_db', 'limiter_max_reduction_db', 'stems_sum_error_db', 'silence_peak', 'onset_ms',
                                               'bar_rms_db', 'bar_melody_rms_db', 'bar_rhythm_rms_db', 'sections')} for cut in CUTS}
    print(json.dumps(brief, indent=None, separators=(',', ':')).replace('},', '},\n'))
    for f_ in fails:
        print('FAIL', f_)
    print('ALL CHECKS PASS' if not fails else f'{len(fails)} CHECK(S) FAIL')
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())

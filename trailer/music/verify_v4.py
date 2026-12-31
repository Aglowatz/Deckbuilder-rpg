"""Checks the V4 score files by measurement (nobody can listen in the session that makes them) and writes out/v4/V4-checks.json.

    python trailer/music/verify_v4.py        exits 1 if a check fails
"""
import json
import os
import sys

import numpy as np
import scipy.io.wavfile as wf

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools', 'music'))
from lib import render as R  # noqa: E402

OUT = os.path.join(HERE, 'out', 'v4')
SR = 48000
CUTS = {
    'STEAM': dict(samples=3379200,
                  onsets={'start': 0.0, 'pick': 17.6, 'deck': 20.0, 'summon': 21.6, 'beefcake': 24.0, 'gourmand': 30.4, 'refusemancer': 36.8,
                          'office': 43.2, 'draft': 51.2, 'band_back': 57.6, 'attack': 60.8, 'logo': 65.6},
                  silence=(46.45, 47.995), clock_back=48.0, clock_gap=(50.85, 51.2), dip=(6.4, 6.5), impact=6.5, reply=(67.2, 68.8)),
    'SOCIAL': dict(samples=1459200,
                   onsets={'start': 0.0, 'pick': 11.2, 'deck': 12.8, 'summon': 14.4, 'office': 16.8, 'attack': 24.0, 'logo': 25.6},
                   silence=(19.65, 20.795), clock_back=20.8, clock_gap=(23.65, 24.0), dip=(6.4, 6.5), impact=6.5, reply=(27.2, 28.8)),
}


def load(cut, stem):
    sr, x = wf.read(os.path.join(OUT, f'V4-{cut}-{stem}.wav'))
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


def main():
    report, fails = {}, []
    hooks = {}
    for cut, want in CUTS.items():
        st = {s: load(cut, s) for s in ('score', 'melody', 'rhythm', 'clock')}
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
        if not -19.0 <= r['lufs']['score'] <= -17.0:
            fails.append(f'{cut}: score loudness {r["lufs"]["score"]}')
        if r['true_peak_db']['score'] > -6.0:
            fails.append(f'{cut}: score true peak {r["true_peak_db"]["score"]}')
        a, b = (int(v * SR) for v in want['silence'])
        r['silence_rms_db'] = {s: round(rms_db(st[s][a:b]), 1) for s in ('score', 'melody', 'rhythm', 'clock')}
        if max(r['silence_rms_db'].values()) > -100:
            fails.append(f'{cut}: the break {want["silence"]} is not silent: {r["silence_rms_db"]}')
        ms = onset_ms(st['clock'], want['clock_back'])
        r['clock_back_ms'] = ms
        if ms is None or abs(ms) > 12:
            fails.append(f'{cut}: clock re-entry {ms} ms from {want["clock_back"]}')
        a, b = (int(v * SR) for v in want['clock_gap'])
        r['dry_beat_clock_peak_db'] = round(20 * np.log10(np.abs(st['clock'][a:b]).max() + 1e-12), 1)
        a, b = (int(v * SR) for v in want['dip'])
        before = rms_db(st['score'][int(4.8 * SR):a])
        r['dip_rms_db'] = round(rms_db(st['score'][a:b]), 1)
        r['dip_below_previous_bar_db'] = round(before - r['dip_rms_db'], 1)
        if r['dip_below_previous_bar_db'] < 20:
            fails.append(f'{cut}: the hole before the impact is only {r["dip_below_previous_bar_db"]} dB down')
        r['after_impact_rms_db'] = round(rms_db(st['score'][int(6.5 * SR):int(8.0 * SR)]), 1)
        r['onset_ms'] = {}
        for name, t in want['onsets'].items():
            ms = onset_ms(st['rhythm'], t)
            r['onset_ms'][f'{name} {t}'] = ms
            if ms is None or abs(ms) > 12:
                fails.append(f'{cut}: {name} lands {ms} ms from {t}')
        a, b = (int(v * SR) for v in want['reply'])
        r['reply_melody_rms_db'] = round(rms_db(st['melody'][a:b]), 1)
        n = want['samples']
        r['last_0.4s_rms_db'] = round(rms_db(st['score'][n - int(0.4 * SR):]), 1)
        r['last_0.05s_peak'] = float(np.abs(st['score'][n - int(0.05 * SR):]).max())
        if r['last_0.05s_peak'] > 0:
            fails.append(f'{cut}: the end is not silent')
        hooks[cut] = st['score'][:int(8.0 * SR)]
        sr, ogg_len = SR, None
        ogg = os.path.join(OUT, f'V4-{cut}-score.ogg')
        if os.path.exists(ogg):
            y = R.decode(R.tool_paths()[2], ogg)
            r['ogg'] = dict(samples=len(y), lufs=round(R.lufs(y), 2), true_peak_db=round(R.true_peak_db(y), 2))
    a, b = hooks['STEAM'], hooks['SOCIAL']
    corr = float((a * b).sum() / np.sqrt((a ** 2).sum() * (b ** 2).sum()))
    report['hook_0_8s_correlation'] = round(corr, 4)
    if corr < 0.98:
        fails.append(f'the two cuts do not share the hook (correlation {corr:.3f})')
    report['fails'] = fails
    with open(os.path.join(OUT, 'V4-checks.json'), 'w', encoding='utf8') as f:
        json.dump(report, f, indent=1)
    print(json.dumps(report, indent=1))
    print('ALL CHECKS PASS' if not fails else f'{len(fails)} CHECK(S) FAIL')
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())

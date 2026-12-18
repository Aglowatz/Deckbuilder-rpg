"""Measure the four trailer cues against their landmark sheets and write cues.json.
    python trailer/music/verify.py
Every time is checked on the delivered WAV and again on the delivered OGG. Two attack detectors are used (analysis.py):
  hf  = where the >2.5 kHz transient energy crosses half-way up to its peak (good inside busy music; late on cymbal-only hits, whose
        highs take ~20 ms to bloom)
  bb  = the first millisecond the full-band peak level jumps (exact for hits out of silence or out of a breath)
A landmark passes when either detector puts the attack within +-15 ms of the grid time; both numbers are stored.
"""
import json
import os

import numpy as np

import analysis as A

SR = A.SR
R = A.R
OUT = os.path.join(A.HERE, 'out')
BEAT = 0.4
BAR = 1.6
TOL_MS = 15.0

A_FULL = dict(
    file='out/TRAILER-V2-A', kind='new composition (option A)', bpm=150, meter='4/4', beat_offset=0.0, length=75.2,
    sections=[('Hook', 0.0), ('Adventure', 9.6), ('Build', 22.4), ('Four Paths', 35.2), ('(silence)', 46.4), ('Finale', 48.0), ('End card', 70.4)],
    sub_sections=[('Hook accent bar 3', 3.2), ('Hook accent bar 5', 6.4), ('Build lift (bar 19)', 28.8), ('Build riser + fill (bar 22)', 33.6),
                  ('Gourmands', 35.2), ('Beefcakes', 38.4), ('Refusemancers', 41.6), ('Necrocrats', 44.8),
                  ('Finale lift, up a tone (bar 37)', 57.6), ('Run-up (bars 43-44)', 67.2), ('Tag: the wink (glock + pizz)', 72.8), ('Button', 73.6)],
    accents=[0.0, 3.2, 6.4, 9.6, 22.4, 28.8, 35.2, 38.4, 41.6, 44.8, 48.0, 51.2, 54.4, 57.6, 60.8, 64.0, 67.2, 70.4, 73.6],
    required=[0.0, 3.2, 6.4, 28.8, 35.2, 38.4, 41.6, 44.8, 48.0, 57.6, 70.4],
    stop=46.4, silence=(46.55, 48.0), silence_check=(46.6, 47.95), stamp=47.2, reentry=48.0, final_hit=70.4,
    hook=(0.0, 9.6), finale=(48.0, 70.4))
A_TEASER = dict(
    file='out/TRAILER-V2-A-TEASER', kind='new composition (option A), 30 s cut', bpm=150, meter='4/4', beat_offset=0.0, length=30.4,
    sections=[('Hook', 0.0), ('Four Paths', 6.4), ('(silence)', 17.6), ('Finale', 19.2), ('End card', 25.6)],
    sub_sections=[('Hook accent bar 3', 3.2), ('Gourmands', 6.4), ('Beefcakes', 9.6), ('Refusemancers', 12.8), ('Necrocrats', 16.0),
                  ('Run-up', 22.4), ('Tag: the wink', 28.0), ('Button', 28.8)],
    accents=[0.0, 3.2, 6.4, 9.6, 12.8, 16.0, 19.2, 22.4, 25.6, 28.8],
    required=[0.0, 6.4, 9.6, 12.8, 16.0, 19.2, 25.6],
    stop=17.6, silence=(17.75, 19.2), silence_check=(17.8, 19.15), stamp=18.4, reentry=19.2, final_hit=25.6,
    hook=(0.0, 6.4), finale=(19.2, 25.6))
SRC = 'assets/audio/music/MUS-BEEF-DUN-BATTLE.ogg'
B_FULL = dict(
    file='out/TRAILER-V2-B', kind='edit of an existing track (option B)', source=SRC, stretch='none (source is exactly 150 BPM)',
    bpm=150, meter='4/4', beat_offset=0.0, length=75.2,
    sections=[('Hook: riff hammered (source 6.4 s)', 0.0), ('Adventure: drop 1 (source 32.0 s)', 9.6),
              ('Build: breakdown, 2nd half (source 64.0 s)', 22.4), ('Build: build 2, snare roll + riser (source 70.4 s)', 28.8),
              ('Four Paths: drop 2 (source 76.8 s)', 35.2), ('(silence)', 46.4), ('Finale: drop 3 complete (source 121.6 s)', 48.0),
              ('End card: frozen downbeat + hall tail', 70.4)],
    sub_sections=[('Lead guitar enters with the motif', 6.4)],
    beat_offset_per_section=[('all sections', 0.0)],
    joins=[(9.6, 16.0, 32.0), (22.4, 44.8, 64.0), (48.0, None, 121.6), (70.4, None, 121.6)],
    accents=[0.0, 6.4, 9.6, 16.0, 35.2, 41.6, 48.0, 54.4, 60.8, 67.2, 70.4],
    required=[0.0, 48.0, 70.4],
    stop=46.4, silence=(46.55, 48.0), silence_check=(46.6, 47.95), stamp=47.2, reentry=48.0, final_hit=70.4,
    hook=(0.0, 9.6), finale=(48.0, 70.4))
B_TEASER = dict(
    file='out/TRAILER-V2-B-TEASER', kind='edit of an existing track (option B), 30 s cut', source=SRC, stretch='none',
    bpm=150, meter='4/4', beat_offset=0.0, length=30.4,
    sections=[('Hook: riff hammered (source 6.4 s)', 0.0), ('Four Paths: drop 2 (source 76.8 s)', 6.4), ('(silence)', 17.6),
              ('Finale: drop 3, first 4 bars (source 121.6 s)', 19.2), ('End card: frozen downbeat + hall tail', 25.6)],
    sub_sections=[], beat_offset_per_section=[('all sections', 0.0)],
    joins=[(6.4, 12.8, 76.8), (19.2, None, 121.6), (25.6, None, 121.6)],
    accents=[0.0, 6.4, 12.8, 19.2, 25.6],
    required=[0.0, 19.2, 25.6],
    stop=17.6, silence=(17.75, 19.2), silence_check=(17.8, 19.15), stamp=18.4, reentry=19.2, final_hit=25.6,
    hook=(0.0, 6.4), finale=(19.2, 25.6))


def energy(x, t0, t1, env=None, onsets=None):
    seg = x[int(t0 * SR):int(t1 * SR)]
    if env is None:
        env, _, _ = A.onset_env(x)
        onsets = A.onset_times(env)
    full = 10 * np.log10(np.mean(seg ** 2) + 1e-12)
    return {'lufs': round(R.lufs(seg), 2), 'onsets_per_s': round(float(((onsets >= t0) & (onsets < t1)).sum() / (t1 - t0)), 2),
            'flux': round(float(env[int(t0 * 100):int(t1 * 100)].mean()), 2),
            'low_30_150_db_rel': round(A.band_db(seg, 30, 150) - full, 1), 'high_4k_12k_db_rel': round(A.band_db(seg, 4000, 12000) - full, 1)}


def landmark(x, t, env):
    hf, rise = A.onset_near(x, t)
    bb, pre, post = A.attack_broadband(x, t)
    fp = A.flux_peak(x, t, env)
    ok = bool(abs(hf) <= TOL_MS or (bb is not None and abs(bb) <= TOL_MS))
    return {'t': t, 'hf_ms': round(hf, 1), 'bb_ms': None if bb is None else round(bb, 1), 'rise_db_40ms': round(rise, 1),
            'flux_over_median': round(fp[0], 2), 'pass': ok}


def measure(spec, v1):
    res = {}
    for ext in ('wav', 'ogg'):
        path = os.path.join(A.HERE, spec['file'] + '.' + ext)
        x = A.decode(path)
        env, _, _ = A.onset_env(x)
        on = A.onset_times(env)
        loud = R.ffmpeg_loudness(A.FF, path)
        n_expected = int(round(spec['length'] * SR))
        lm = {f'{t:.1f}': landmark(x, t, env) for t in spec['accents']}
        s0, s1 = spec['silence_check']
        hole_rms = A.rms_dbfs(x, s0, s1)
        hole_peak = A.peak_dbfs(x, spec['silence'][0], spec['silence'][1] - 0.005)
        tail_rms = A.rms_dbfs(x, spec['length'] - 0.2, spec['length'])
        req = {f'{t:.1f}': lm[f'{t:.1f}'] for t in spec['required']}
        strong0 = bool(A.rms_dbfs(x, 0, 0.05) > -20 and (lm['0.0']['bb_ms'] is not None and abs(lm['0.0']['bb_ms']) <= 5))
        checks = {
            'a_strong_onset_at_0': {'pass': strong0, 'attack_ms': lm['0.0']['bb_ms'], 'rms_first_50ms_dbfs': round(A.rms_dbfs(x, 0, 0.05), 1),
                                    'peak_first_5ms_dbfs': round(A.peak_dbfs(x, 0, 0.005), 1)},
            'b_accents_within_15ms': {'pass': bool(all(v['pass'] for v in req.values())), 'accents': req},
            'c_silence_hole': {'pass': bool(hole_rms < -60 and hole_peak < -60), 'window_s': [s0, s1], 'rms_dbfs': round(hole_rms, 1),
                               'peak_dbfs_whole_hole': round(hole_peak, 1),
                               'tail_after_stop_rms_dbfs': round(A.rms_dbfs(x, spec['stop'] + 0.02, spec['silence'][0]), 1)},
            'd_reentry_and_final_hit': {'pass': bool(lm[f"{spec['reentry']:.1f}"]['pass'] and lm[f"{spec['final_hit']:.1f}"]['pass']),
                                        'reentry': lm[f"{spec['reentry']:.1f}"], 'final_hit': lm[f"{spec['final_hit']:.1f}"]},
            'e_no_clipping': {'pass': bool(loud['true_peak'] <= -1.0 and np.max(np.abs(x)) < 0.999), 'true_peak_dbtp': loud['true_peak'],
                              'sample_peak_dbfs': round(float(20 * np.log10(np.max(np.abs(x)))), 2)},
            'f_length_exact': {'pass': bool(len(x) == n_expected), 'samples': int(len(x)), 'expected': n_expected,
                               'seconds': round(len(x) / SR, 6), 'last_0.2s_rms_dbfs': round(tail_rms, 1)},
            'loudness_in_range': {'pass': bool(-14.2 <= loud['lufs'] <= -11.8), 'integrated_lufs': loud['lufs']},
        }
        res[ext] = {'integrated_lufs': loud['lufs'], 'true_peak_dbtp': loud['true_peak'], 'lra': loud['lra'],
                    'all_pass': bool(all(c['pass'] for c in checks.values())), 'checks': checks,
                    'all_accents': lm if ext == 'wav' else None}
        if ext == 'wav':
            # energy against v1's music (MUS-TOWN-BATTLE from 7.27 s), loudness-matched so the comparison is of the music, not the gain
            g = 10 ** ((loud['lufs'] - R.lufs(v1)) / 20)
            vm = v1[: len(x)] * g
            venv, _, _ = A.onset_env(vm)
            von = A.onset_times(venv)
            cmp = {}
            for nm, (t0, t1) in (('whole', (0.0, spec['length'])), ('hook', spec['hook']), ('finale', spec['finale'])):
                a, b = energy(x, t0, t1, env, on), energy(vm, t0, t1, venv, von)
                cmp[nm] = {'window_s': [t0, t1], 'this': a, 'v1_same_window_loudness_matched': b,
                           'short_term_loudness_gain_lu': round(a['lufs'] - b['lufs'], 1),
                           'onset_density_ratio': round(a['onsets_per_s'] / max(b['onsets_per_s'], 1e-6), 2),
                           'flux_ratio': round(a['flux'] / max(b['flux'], 1e-6), 2)}
            cmp['as_delivered_level_gain_db'] = round(loud['lufs'] - R.lufs(v1), 1)
            res['energy_vs_v1'] = cmp
            t, st = A.short_term(x, win=1.6, hop=1.6)
            res['loudness_per_bar_lufs'] = [round(float(v), 1) for v in st]
            f = A.features(x)
            res['measured_bpm'] = f['bpm']
    return res


def main():
    v1 = A.decode(os.path.join(A.REPO, 'assets', 'audio', 'music', 'MUS-TOWN-BATTLE.ogg'), 7.27, 75.2)
    out = {'generated_by': 'trailer/music/verify.py', 'grid': {'bpm': 150, 'beat_s': 0.4, 'bar_s': 1.6, 'frames_per_beat_60fps': 24},
           'tolerance_ms': TOL_MS, 'v1_reference': 'MUS-TOWN-BATTLE from 7.27 s (132 BPM)', 'cues': []}
    ok = True
    for spec in (A_FULL, A_TEASER, B_FULL, B_TEASER):
        m = measure(spec, v1)
        cue = {
            'file_wav': 'trailer/music/' + spec['file'] + '.wav', 'file_ogg': 'trailer/music/' + spec['file'] + '.ogg', 'kind': spec['kind'],
            'bpm': spec['bpm'], 'meter': spec['meter'], 'beat_offset': spec['beat_offset'], 'length': spec['length'],
            'sections': [{'name': n, 'start': t, 'bar': int(round(t / BAR)) + 1} for n, t in spec['sections']],
            'sub_sections': [{'name': n, 'start': t, 'bar': round(t / BAR + 1, 2)} for n, t in spec['sub_sections']],
            'accent_times': spec['accents'], 'stop_time': spec['stop'], 'silence_window': list(spec['silence']), 'stamp_time': spec['stamp'],
            'reentry_time': spec['reentry'], 'final_hit_time': spec['final_hit'],
            'integrated_lufs': m['wav']['integrated_lufs'], 'true_peak_dbtp': m['wav']['true_peak_dbtp'],
            'ogg_integrated_lufs': m['ogg']['integrated_lufs'], 'ogg_true_peak_dbtp': m['ogg']['true_peak_dbtp'],
            'measured_bpm': m['measured_bpm'], 'checks_wav': m['wav'], 'checks_ogg': m['ogg'], 'energy_vs_v1': m['energy_vs_v1'],
            'loudness_per_bar_lufs': m['loudness_per_bar_lufs'],
        }
        for k in ('source', 'stretch'):
            if k in spec:
                cue[k] = spec[k]
        if 'joins' in spec:
            cue['beat_offset_per_section'] = [{'section': n, 'beat_offset': o} for n, o in spec['beat_offset_per_section']]
            cue['joins'] = [{'at': t, 'source_out': a, 'source_in': b} for t, a, b in spec['joins']]
        out['cues'].append(cue)
        for ext in ('wav', 'ogg'):
            c = m[ext]
            ok = ok and c['all_pass']
            print(f"{spec['file']}.{ext}: {'PASS' if c['all_pass'] else 'FAIL'}  {c['integrated_lufs']} LUFS, TP {c['true_peak_dbtp']} dBTP")
            for k, v in c['checks'].items():
                short = {kk: vv for kk, vv in v.items() if kk not in ('pass', 'accents', 'reentry', 'final_hit')}
                print(f"    {'ok  ' if v['pass'] else 'FAIL'} {k} {short}")
                for kk in ('accents',):
                    if kk in v:
                        print('         ' + '  '.join(f"{t}: hf {d['hf_ms']} bb {d['bb_ms']}{'' if d['pass'] else ' FAIL'}" for t, d in v[kk].items()))
                for kk in ('reentry', 'final_hit'):
                    if kk in v:
                        print(f"         {kk} {v[kk]['t']}: hf {v[kk]['hf_ms']} ms, bb {v[kk]['bb_ms']} ms, rise {v[kk]['rise_db_40ms']} dB")
        e = m['energy_vs_v1']
        print('    vs v1 (loudness-matched): ' + '; '.join(
            f"{nm}: {e[nm]['short_term_loudness_gain_lu']:+.1f} LU, onsets x{e[nm]['onset_density_ratio']}, flux x{e[nm]['flux_ratio']}"
            for nm in ('whole', 'hook', 'finale')) + f"; delivered level {e['as_delivered_level_gain_db']:+.1f} dB")
    json.dump(out, open(os.path.join(A.HERE, 'cues.json'), 'w', encoding='utf-8'), indent=1)
    print('ALL PASS' if ok else 'SOME CHECKS FAILED')
    return 0 if ok else 1


if __name__ == '__main__':
    raise SystemExit(main())

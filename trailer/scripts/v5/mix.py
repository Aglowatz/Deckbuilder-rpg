"""Trailer V5: the sound of a cut, as stems and a mix.

    python trailer/scripts/v5/mix.py <placements.json> <out_dir>

`placements.json` is written by render_v5.mjs: the edit (with its `v5` block) and where each clip sits (start frame, frames, the take's
file, the second the clip starts in the take, speed). Five stems, each exactly the cut's length, 48 kHz stereo:

    score      the V5 score (trailer/music/trailer_v5.py), dipped a few dB under the cues listed in `v5.ducks`
    ambience   the takes' own sound for world clips (footsteps, the town, the zones)
    ui         the takes' own sound for fights and menus: every card, click and hit the game itself played, in sync by construction
    hits       sounds laid by hand from the game's own effect files (`v5.sounds` with stem "hits")
    stamp      the rubber stamp (`v5.sounds` with stem "stamp")

`mix.wav` is their sum, set to the edit's loudness (integrated, BS.1770 through ffmpeg's ebur128) with a look-ahead limiter under the
ceiling. `mix.json` holds every measurement. Nothing here is heard by the script: all checks are measurements.
"""
import json
import os
import subprocess
import sys

import numpy as np
import scipy.io.wavfile as wf
import scipy.signal as ss

SR = 48000
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))


def db(x):
    return 10.0 ** (x / 20.0)


def read_audio(path, start=0.0, seconds=None, speed=1.0):
    """Any sound file (or a take's film) as float32 stereo at 48 kHz."""
    args = ['ffmpeg', '-v', 'error']
    if start > 0:
        args += ['-ss', f'{start:.5f}']
    if seconds is not None:
        args += ['-t', f'{seconds * speed:.5f}']
    args += ['-i', path, '-vn']
    if abs(speed - 1.0) > 1e-6:
        args += ['-af', f'atempo={speed:.5f}']
    args += ['-ar', str(SR), '-ac', '2', '-f', 'f32le', '-']
    raw = subprocess.run(args, capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.float32).reshape(-1, 2).astype(np.float64)


def place(bus, sound, at_sample, gain=1.0):
    if at_sample < 0:
        sound = sound[-at_sample:]
        at_sample = 0
    end = min(len(bus), at_sample + len(sound))
    if end > at_sample:
        bus[at_sample:end] += sound[:end - at_sample] * gain


def fade(sound, fade_in=0.008, fade_out=0.012):
    n_in = min(len(sound) // 2, int(fade_in * SR))
    n_out = min(len(sound) // 2, int(fade_out * SR))
    if n_in > 0:
        sound[:n_in] *= np.linspace(0.0, 1.0, n_in)[:, None]
    if n_out > 0:
        sound[-n_out:] *= np.linspace(1.0, 0.0, n_out)[:, None]
    return sound


def write_wav(path, data):
    wf.write(path, SR, (np.clip(data, -1.0, 1.0) * (2 ** 31 - 1)).astype(np.int32))


def loudness(path):
    """(integrated LUFS, true peak dBTP, loudness range) of a file, by ffmpeg's ebur128."""
    out = subprocess.run(['ffmpeg', '-hide_banner', '-nostats', '-i', path, '-vn', '-af', 'ebur128=peak=true', '-f', 'null', '-'],
                         capture_output=True, text=True).stderr
    tail = out[out.rfind('Summary:'):]

    def num(key):
        import re
        m = re.search(key + r'\s+(-?[\d.]+)', tail)
        return float(m.group(1)) if m else float('nan')
    return num('I:'), num('Peak:'), num('LRA:')


def true_peak(data):
    up = ss.resample_poly(data, 4, 1, axis=0)
    return 20.0 * np.log10(max(1e-12, float(np.max(np.abs(up)))))


def limiter(data, ceiling_db, lookahead=0.004, release=0.080):
    """A look-ahead peak limiter: the gain is the smallest needed over the next few ms, smoothed, so no sample passes the ceiling."""
    ceiling = db(ceiling_db)
    peak = np.max(np.abs(ss.resample_poly(data, 4, 1, axis=0)).reshape(-1, 4, 2), axis=(1, 2))[:len(data)]
    need = np.minimum(1.0, ceiling / np.maximum(peak, 1e-9))
    n = int(lookahead * SR)
    # the minimum over a window that looks ahead (and a little behind), then a smoothing that never rises above it
    from scipy.ndimage import minimum_filter1d, uniform_filter1d
    held = minimum_filter1d(need, size=2 * n + 1, mode='nearest')
    rel = int(release * SR)
    smooth = uniform_filter1d(held, size=n, mode='nearest')
    smooth = np.minimum(smooth, held)
    # release: the gain recovers no faster than `release`
    out = np.empty_like(smooth)
    g = 1.0
    step = 1.0 / max(1, rel)
    for i in range(len(smooth)):
        g = min(smooth[i], g + step * (1.0 - g) * 4.0)
        out[i] = g
    return data * out[:, None], float(20 * np.log10(out.min()))


def duck_curve(total, ducks):
    """The score's gain over the cut: each duck dips `db` with a 50 ms lead-in and a 180 ms recovery after its hold."""
    gain_db = np.zeros(total)
    for duck in ducks:
        at = int(duck['at'] * SR)
        depth = float(duck.get('db', -4.0))
        lead = int(float(duck.get('lead', 0.05)) * SR)
        hold = int(float(duck.get('hold', 0.25)) * SR)
        rec = int(float(duck.get('recover', 0.18)) * SR)
        shape = np.concatenate([np.linspace(0, depth, lead), np.full(hold, depth), np.linspace(depth, 0, rec)])
        start = at - lead
        a, b = max(0, start), min(total, start + len(shape))
        if b > a:
            gain_db[a:b] = np.minimum(gain_db[a:b], shape[a - start:b - start])
    return 10.0 ** (gain_db / 20.0)


def main():
    placements = json.load(open(sys.argv[1], encoding='utf8'))
    out_dir = sys.argv[2]
    os.makedirs(out_dir, exist_ok=True)
    edit = placements['edit']
    v5 = edit.get('v6') or edit.get('v5', {})   # a V6 edit (trailer/scripts/v6) carries the same settings in its `v6` block
    fps = edit['fps']
    total = int(round(placements['total_frames'] * SR / fps))
    stems = {name: np.zeros((total, 2)) for name in ('score', 'ambience', 'ui', 'hits', 'stamp')}

    # score
    score = read_audio(os.path.join(REPO, v5['score']))
    score = score[:total] if len(score) >= total else np.vstack([score, np.zeros((total - len(score), 2))])
    curve = duck_curve(total, v5.get('ducks', []))
    stems['score'] = score * curve[:, None] * db(float(v5.get('score_gain_db', 0.0)))

    # the takes' own sound
    game_gain = float(v5.get('game_gain_db', 0.0))
    for clip in placements['clips']:
        if not clip.get('file'):
            continue
        own = (clip.get('v5') or {})
        level = float(clip.get('volume', 1.0))
        if level <= 0:
            continue
        seconds = clip['frames'] / fps
        sound = read_audio(clip['file'], clip['source_in'], seconds, clip.get('speed', 1.0))
        want = int(round(seconds * SR))
        sound = sound[:want] if len(sound) >= want else np.vstack([sound, np.zeros((want - len(sound), 2))])
        sound = fade(sound.copy(), float(own.get('fade_in', 0.012)), float(own.get('fade_out', 0.03)))
        stem = own.get('stem', 'ui')
        place(stems[stem], sound, int(round(clip['start'] * SR / fps)), level * db(game_gain + float(own.get('gain_db', 0.0))))

    # sounds laid by hand
    for sound in v5.get('sounds', []):
        data = read_audio(os.path.join(REPO, sound['file']), float(sound.get('start', 0.0)), sound.get('for'))
        data = fade(data.copy(), float(sound.get('fade_in', 0.002)), float(sound.get('fade_out', 0.03)))
        # `at` is where the sound's attack lands; `onset` is how far into the file that attack is
        at = int(round((float(sound['at']) - float(sound.get('onset', 0.0))) * SR))
        place(stems[sound.get('stem', 'hits')], data, at, db(float(sound.get('gain_db', 0.0))))

    # silences printed into the mix (the break before the stamp): every stem but the stamp is closed there
    for gap in v5.get('silences', []):
        a, b = int(gap['from'] * SR), int(gap['to'] * SR)
        ramp = int(0.02 * SR)
        for name in gap.get('stems', ['score', 'ambience', 'ui', 'hits']):
            env = np.ones(total)
            env[a:b] = 0.0
            env[max(0, a - ramp):a] = np.linspace(1, 0, min(ramp, a))
            env[b:min(total, b + ramp)] = np.linspace(0, 1, min(ramp, total - b))
            stems[name] *= env[:, None]

    # the last frames: nothing rings past the end
    tail = int(0.05 * SR)
    for name in stems:
        stems[name][-tail:] *= np.linspace(1.0, 0.0, tail)[:, None]

    mix = sum(stems.values())
    raw_path = os.path.join(out_dir, '_premaster.wav')
    write_wav(raw_path, mix * 0.5)
    measured, _, _ = loudness(raw_path)
    target = float(edit.get('loudness', -14.0))
    ceiling = float(v5.get('ceiling_db', -2.2))
    gain = db(target - (measured + 6.0206))
    report = {'target_lufs': target, 'premaster_lufs': round(measured + 6.0206, 2), 'gain_db': round(target - (measured + 6.0206), 2)}
    # two rounds: the limiter takes a little loudness off, so the gain is topped up once and limited again
    master = mix * gain
    for attempt in range(3):
        limited, deepest = limiter(master, ceiling)
        write_wav(os.path.join(out_dir, 'mix.wav'), limited)
        got, peak, lra = loudness(os.path.join(out_dir, 'mix.wav'))
        report.update({'mix_lufs': got, 'mix_true_peak_db': round(true_peak(limited), 2), 'ffmpeg_peak_db': peak, 'lra': lra, 'limiter_deepest_db': round(deepest, 2)})
        if abs(got - target) <= 0.15:
            break
        master = master * db(target - got)
        gain *= db(target - got)
    os.remove(raw_path)
    report['stems'] = {}
    for name, data in stems.items():
        path = os.path.join(out_dir, f'{name}.wav')
        write_wav(path, data * gain)   # the stems carry the master gain, so they sum to the mix before the limiter
        level = 20 * np.log10(max(1e-12, float(np.sqrt(np.mean(data ** 2))))) + 20 * np.log10(gain)
        report['stems'][name] = {'rms_db': round(level, 1), 'peak_db': round(20 * np.log10(max(1e-12, float(np.max(np.abs(data * gain))))), 1)}
    report['samples'] = total
    report['seconds'] = total / SR
    # mono check: how much level the mono fold-down loses against stereo (a large loss means phase trouble)
    mono = limited.mean(axis=1)
    report['mono_rms_minus_stereo_db'] = round(20 * np.log10(np.sqrt(np.mean(mono ** 2)) / np.sqrt(np.mean(limited ** 2))), 2)
    json.dump(report, open(os.path.join(out_dir, 'mix.json'), 'w', encoding='utf8'), indent=2)
    print(json.dumps(report))


main()

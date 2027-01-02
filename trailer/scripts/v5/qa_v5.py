"""Trailer V5: the acceptance checks of one finished MP4, and the files to look at.

    python trailer/scripts/v5/qa_v5.py <edit name> [--suffix=_square] [--micro] [--small] [--version=v6]

Reads builds/trailers/v5/<edit name><suffix>.mp4 and trailer/_capture/placements_<edit name>.json (written by render_v5.mjs).
Writes into builds/trailers/v5/qa/<edit name><suffix>/:
    cuts_NN.jpg      every cut, four frames each: 6 before, the last frame before, the first frame after, 6 after
    small_360.mp4    with --small: a 640x360 copy with no sound (does it read small and silent?)
    micro_A/B/C.mp4  with --micro: three trial loops of six one-second samples, as Steam's automatic micro trailer takes them
    micro_*.jpg      the first frame of each sample of each loop
    qa.json          frames counted by decoding, frame rate, codecs, loudness, true peak, the cut list
Nothing here is watched or heard by the script; the sheets are for looking at.
"""
import json
import os
import subprocess
import sys

from PIL import Image, ImageDraw

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))


def run(args, **more):
    return subprocess.run(args, capture_output=True, text=True, **more)


def frame(video, index, width=480):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-ss', f'{index / 60:.5f}', '-i', video, '-frames:v', '1', '-vf', f'scale={width}:-2', '-f', 'image2pipe', '-vcodec', 'png', '-'],
                         capture_output=True).stdout
    from io import BytesIO
    return Image.open(BytesIO(raw)).convert('RGB')


def sheet(images, labels, cols, path):
    w, h = images[0].size
    rows = (len(images) + cols - 1) // cols
    out = Image.new('RGB', (cols * w, rows * h), (0, 0, 0))
    draw = ImageDraw.Draw(out)
    for i, (image, label) in enumerate(zip(images, labels)):
        x, y = (i % cols) * w, (i // cols) * h
        out.paste(image, (x, y))
        draw.rectangle([x, y, x + 9 * len(label) + 8, y + 16], fill=(0, 0, 0))
        draw.text((x + 4, y + 2), label, fill=(255, 255, 80))
    out.save(path, quality=88)


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    flags = {a.split('=')[0][2:]: (a.split('=')[1] if '=' in a else True) for a in sys.argv[1:] if a.startswith('--')}
    name = args[0]
    suffix = flags.get('suffix', '') or ''
    version = flags.get('version', 'v5') or 'v5'     # builds/trailers/<version>: v5, or v6 for the V6 cuts
    video = os.path.join(REPO, 'builds', 'trailers', version, f'{name}{suffix}.mp4')
    out_dir = os.path.join(REPO, 'builds', 'trailers', version, 'qa', f'{name}{suffix}')
    os.makedirs(out_dir, exist_ok=True)
    placements = json.load(open(os.path.join(REPO, 'trailer', '_capture', f'placements_{name}.json'), encoding='utf8'))
    total = placements['total_frames']
    cuts = [clip['start'] for clip in placements['clips'] if clip['start'] > 0]

    probe = json.loads(run(['ffprobe', '-v', 'error', '-count_frames', '-show_streams', '-show_format', '-of', 'json', video]).stdout)
    v = next(s for s in probe['streams'] if s['codec_type'] == 'video')
    a = next(s for s in probe['streams'] if s['codec_type'] == 'audio')
    loud = run(['ffmpeg', '-hide_banner', '-nostats', '-i', video, '-af', 'ebur128=peak=true', '-f', 'null', '-']).stderr
    loud = loud[loud.rfind('Summary:'):]
    import re

    def number(key, unit):
        found = re.search(key + r':\s+(-?[\d.]+) ' + unit, loud)
        return float(found.group(1)) if found else None

    result = {
        'file': os.path.relpath(video, REPO).replace('\\', '/'),
        'frames_decoded': int(v['nb_read_frames']),
        'frames_wanted': total,
        'size': f"{v['width']}x{v['height']}",
        'r_frame_rate': v['r_frame_rate'],
        'avg_frame_rate': v['avg_frame_rate'],
        'video': f"{v['codec_name']} {v['pix_fmt']}",
        'audio': f"{a['codec_name']} {a['sample_rate']} Hz {a['channels']} ch",
        'seconds': float(probe['format']['duration']),
        'mb': round(int(probe['format']['size']) / 1e6, 1),
        'lufs': number('I', 'LUFS'),
        'lra': number('LRA', 'LU'),
        'true_peak_dbfs': number('Peak', 'dBFS'),
        'cuts': cuts,
    }

    images, labels = [], []
    for cut in cuts:
        for index in (cut - 6, cut - 1, cut, cut + 6):
            index = max(0, min(total - 1, index))
            images.append(frame(video, index, 384))
            labels.append(f'f{index}')
    per = 24
    for n in range(0, len(images), per):
        sheet(images[n:n + per], labels[n:n + per], 4, os.path.join(out_dir, f'cuts_{n // per + 1:02d}.jpg'))

    if flags.get('small'):
        small = os.path.join(out_dir, 'small_360.mp4')
        run(['ffmpeg', '-y', '-v', 'error', '-i', video, '-an', '-vf', 'scale=640:360:flags=lanczos', '-c:v', 'libx264', '-crf', '20', '-pix_fmt', 'yuv420p', small])
        result['small_360'] = os.path.relpath(small, REPO).replace('\\', '/')
        step = total // 30
        frames = [frame(small, i, 640) for i in range(step // 2, total, step)][:30]
        sheet(frames, [f'f{i}' for i in range(step // 2, total, step)][:30], 5, os.path.join(out_dir, 'small_360_sheet.jpg'))

    if flags.get('micro'):
        seconds = total / 60
        result['micro'] = {}
        for letter, offset in (('A', 0.08), ('B', 0.42), ('C', 0.75)):
            # six samples spread evenly over the trailer, each loop starting at another point of its sixth
            starts = [round((k + offset) * seconds / 6, 2) for k in range(6)]
            starts = [min(s, seconds - 1.05) for s in starts]
            parts = ''.join(f'[0:v]trim=start={s}:duration=1,setpts=PTS-STARTPTS[v{k}];' for k, s in enumerate(starts))
            graph = parts + ''.join(f'[v{k}]' for k in range(6)) + 'concat=n=6:v=1:a=0,scale=640:-2[out]'
            target = os.path.join(out_dir, f'micro_{letter}.mp4')
            done = run(['ffmpeg', '-y', '-v', 'error', '-i', video, '-filter_complex', graph, '-map', '[out]', '-an', '-c:v', 'libx264', '-crf', '20', '-pix_fmt', 'yuv420p', target])
            if done.returncode != 0:
                raise SystemExit(done.stderr)
            sheet([frame(video, round(s * 60) + 30, 480) for s in starts], [f'{s:.1f}s' for s in starts], 6, os.path.join(out_dir, f'micro_{letter}.jpg'))
            result['micro'][letter] = starts

    with open(os.path.join(out_dir, 'qa.json'), 'w', encoding='utf8') as handle:
        json.dump(result, handle, indent=1)
    print(json.dumps(result))


if __name__ == '__main__':
    main()

"""Trailer V4: a contact sheet for reviewing footage.
    python trailer/scripts/v4/sheet.py out.jpg --video file.mp4 --frames 0,30,60 [--cols 4] [--width 640]
    python trailer/scripts/v4/sheet.py out.jpg --images a.jpg b.jpg ... [--cols 4] [--width 640]
    python trailer/scripts/v4/sheet.py out.jpg --video file.mp4 --range 100:400:20      (from:to:step, frames)
Each tile is labelled with its frame number (or file name)."""
import argparse, os, subprocess, sys, tempfile
from PIL import Image, ImageDraw

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('out'); ap.add_argument('--video'); ap.add_argument('--frames'); ap.add_argument('--range')
    ap.add_argument('--images', nargs='*'); ap.add_argument('--cols', type=int, default=4); ap.add_argument('--width', type=int, default=640)
    ap.add_argument('--crop')  # x,y,w,h of the source frame
    a = ap.parse_args()
    tiles = []
    if a.video:
        frames = [int(f) for f in a.frames.split(',')] if a.frames else list(range(*[int(v) for v in a.range.split(':')]))
        fps = 60.0
        tmp = tempfile.mkdtemp()
        for f in frames:
            p = os.path.join(tmp, f'{f}.jpg')
            subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-ss', f'{f / fps:.4f}', '-i', a.video, '-frames:v', '1', '-q:v', '3', p], check=True)
            tiles.append((str(f), p))
    else:
        tiles = [(os.path.basename(p).rsplit('.', 1)[0][-6:], p) for p in a.images]
    ims = []
    for label, p in tiles:
        im = Image.open(p).convert('RGB')
        if a.crop:
            x, y, w, h = [int(v) for v in a.crop.split(',')]
            im = im.crop((x, y, x + w, y + h))
        im = im.resize((a.width, round(im.height * a.width / im.width)), Image.LANCZOS)
        d = ImageDraw.Draw(im); d.rectangle((0, 0, 8 + 9 * len(label), 18), fill=(0, 0, 0)); d.text((4, 3), label, fill=(255, 255, 0))
        ims.append(im)
    rows = (len(ims) + a.cols - 1) // a.cols
    h = ims[0].height
    sheet = Image.new('RGB', (a.cols * a.width, rows * h))
    for i, im in enumerate(ims):
        sheet.paste(im, ((i % a.cols) * a.width, (i // a.cols) * h))
    sheet.save(a.out, quality=88)
    print(a.out, sheet.size)

main()

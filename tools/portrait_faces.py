#!/usr/bin/env python3
"""Nov 29 (Part B.2): where the face is in every portrait, for the small NPC icons.

The small icons (the Shuffle House's "who might sit down" row, a draft rival's plate in battle, the Bestiary's squares of the people)
showed the MIDDLE of a 2:3 portrait, or its top square: heads cut off, or a face lost in a wide crop. This tool finds the head in
every picture under assets/art/portraits/ and writes one square per picture to data/npcs/portrait_faces.json
(`PortraitFace` reads it). A square is [left, top, side]: left and side as shares of the picture's width, top as a share of its height.

  python tools/portrait_faces.py                 fill in the pictures that have no entry yet (new art)
  python tools/portrait_faces.py --refresh       measure every picture again (entries marked "manual" are kept)
  python tools/portrait_faces.py --sheet=DIR     also write contact sheets of every icon (b2_portrait_faces_N.jpg) into DIR

A picture the measurement gets wrong is fixed by hand in the JSON: set its square and add "manual": true.
How it measures: the head is the top of the figure. The first row with paint on it is the top of the hair or the hat; the middle of
the paint in the band just under it is the middle of the head; the square is HEAD_SHARE of the picture's width, a little air above.
"""
import io
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, 'assets', 'art', 'portraits')
DATA = os.path.join(ROOT, 'data', 'npcs', 'portrait_faces.json')
HEAD_SHARE = 0.60     # the square's side as a share of the picture's width
BAND = 0.20           # the band under the top of the figure whose paint places the head (a share of the figure's height)
AIR = 0.05            # air above the top of the head, as a share of the square
ABOUT = ("Nov 29 (Part B.2): the square round the face in every portrait (PortraitFace; written by tools/portrait_faces.py). "
         "[left, top, side]: left and side are shares of the picture's width, top a share of its height. An entry with "
         "\"manual\": true was set by hand and is never measured again.")


def measure(path):
    image = Image.open(path).convert('RGBA')
    width, height = image.size
    alpha = np.asarray(image)[:, :, 3] > 96
    rows = np.where(alpha.sum(axis=1) >= max(3, width // 100))[0]
    if rows.size == 0:
        side = min(width, height)
        return [0.0, 0.0, round(side / width, 4)]
    top = int(rows[0])
    bottom = int(rows[-1])
    band = alpha[top:top + max(8, int((bottom - top) * BAND)), :]
    columns = np.where(band.sum(axis=0) > 0)[0]
    weights = band.sum(axis=0).astype(float)
    centre = float((weights * np.arange(width)).sum() / max(1.0, weights.sum())) if columns.size else width / 2.0
    side = min(width, height) * HEAD_SHARE
    left = min(max(centre - side / 2.0, 0.0), width - side)
    upper = min(max(top - side * AIR, 0.0), height - side)
    return [round(left / width, 4), round(upper / height, 4), round(side / width, 4)]


def crop(path, square, size):
    image = Image.open(path).convert('RGBA')
    width, height = image.size
    left = square[0] * width
    top = square[1] * height
    side = square[2] * width
    return image.crop((int(left), int(top), int(left + side), int(top + side))).resize((size, size), Image.LANCZOS)


def sheets(entries, folder):
    os.makedirs(folder, exist_ok=True)
    names = sorted(entries.keys())
    cell = 150
    label = 24
    columns = 10
    per_page = columns * 6
    made = []
    for page, start in enumerate(range(0, len(names), per_page)):
        chunk = names[start:start + per_page]
        rows_needed = (len(chunk) + columns - 1) // columns
        sheet = Image.new('RGB', (columns * (cell + 10) + 10, rows_needed * (cell + label + 10) + 10), (22, 18, 40))
        draw = ImageDraw.Draw(sheet)
        for index, name in enumerate(chunk):
            x = 10 + (index % columns) * (cell + 10)
            y = 10 + (index // columns) * (cell + label + 10)
            tile = Image.new('RGBA', (cell, cell), (10, 8, 26, 255))
            face = crop(os.path.join(ART, name + '.webp'), entries[name]['square'], cell)
            tile.alpha_composite(face)
            sheet.paste(tile.convert('RGB'), (x, y))
            draw.rectangle((x - 1, y - 1, x + cell, y + cell), outline=(201, 162, 39))
            draw.text((x + 2, y + cell + 4), name.replace('NPC-', '').replace('CUT-', 'cut:')[:22], fill=(240, 232, 214))
        out = os.path.join(folder, 'b2_portrait_faces_%d.jpg' % (page + 1))
        sheet.save(out, quality=88)
        made.append(out)
    return made


def main():
    refresh = '--refresh' in sys.argv
    sheet_dir = ''
    for arg in sys.argv[1:]:
        if arg.startswith('--sheet='):
            sheet_dir = arg.split('=', 1)[1]
    entries = {}
    if os.path.exists(DATA):
        entries = json.load(io.open(DATA, encoding='utf-8')).get('faces', {})
    measured = 0
    for file_name in sorted(os.listdir(ART)):
        if not file_name.endswith('.webp'):
            continue
        name = file_name[:-5]
        old = entries.get(name)
        if old is not None and (old.get('manual') or not refresh):
            continue
        entries[name] = {'square': measure(os.path.join(ART, file_name))}
        measured += 1
    for name in list(entries.keys()):
        if not os.path.exists(os.path.join(ART, name + '.webp')):
            del entries[name]
    os.makedirs(os.path.dirname(DATA), exist_ok=True)
    text = json.dumps({'_about': ABOUT, 'faces': {k: entries[k] for k in sorted(entries)}}, indent='\t', ensure_ascii=False) + '\n'
    io.open(DATA, 'w', encoding='utf-8', newline='\n').write(text)
    print('portrait_faces: %d pictures, %d measured now, %d set by hand' % (len(entries), measured, sum(1 for e in entries.values() if e.get('manual'))))
    if sheet_dir:
        for path in sheets(entries, sheet_dir if os.path.isabs(sheet_dir) else os.path.join(ROOT, sheet_dir)):
            print('portrait_faces: sheet %s' % os.path.relpath(path, ROOT))


if __name__ == '__main__':
    main()

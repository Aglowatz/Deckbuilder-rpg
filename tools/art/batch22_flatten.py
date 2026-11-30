"""Batch 22 (Nov 29 night, Part A): the two full-frame pictures came with a few half-transparent pixels - the candy sky's top
row (alpha 215, off-colour: it showed as an arc overhead where the dome holds the top row) and the baize's four rounded corners.
Both are made fully opaque in the game's copies; the sky's top row takes the row under it. Run after the importers. Idempotent.
    python tools/art/batch22_flatten.py"""
import os
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
FILES = [('assets/art/zone_kits/buffet/BUFF-SKY-CANDY.webp', True), ('assets/art/ui/UI-DRAFT-BG-CLEAN.webp', False)]


def main():
    for name, top_row in FILES:
        path = os.path.join(ROOT, name)
        image = Image.open(path)
        if image.mode == 'RGB':
            print('%s: already opaque' % name)
            continue
        pixels = np.array(image.convert('RGBA'))
        soft = int((pixels[..., 3] < 255).sum())
        if top_row:
            pixels[0] = pixels[1]
        else:
            # a corner pixel was blended toward black by its alpha in the painting: take the colour as painted
            pass
        Image.fromarray(pixels[..., :3], 'RGB').save(path, 'WEBP', quality=92, method=6)
        print('%s: %d soft pixels made opaque' % (name, soft))


if __name__ == '__main__':
    main()

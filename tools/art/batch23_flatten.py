"""Batch 23 (Dec 5 night, Part B): the three token pictures and the Gainlands' loading screen came with a one-pixel border that is
slightly transparent (alpha 222 to 248). The game's copies are made fully opaque, straight from the approved PNGs (one encode,
the colours as painted). Run after the importers. Idempotent.
    python tools/art/batch23_flatten.py"""
import os
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
DRIVE = 'G:/My Drive/Card Game Art'
FILES = [('Approved/TOK-BLASTDOOR.png', 'assets/art/cards/TOK-BLASTDOOR.webp'), ('Approved/TOK-SAFETYBAR.png', 'assets/art/cards/TOK-SAFETYBAR.webp'),
    ('Approved/TOK-GYMGOLEM.png', 'assets/art/cards/TOK-GYMGOLEM.webp'), ('Approved_KeyArt/LOAD-GAINLANDS.png', 'assets/art/keyart/LOAD-GAINLANDS.webp')]


def main():
    for source, target in FILES:
        path = os.path.join(ROOT, target)
        now = Image.open(path)
        if now.mode == 'RGB':
            print('%s: already opaque' % target)
            continue
        painted = Image.open('%s/%s' % (DRIVE, source)).convert('RGB')  # the colour as painted, the alpha dropped
        if painted.size != now.size:
            painted = painted.resize(now.size, Image.LANCZOS)
        painted.save(path, 'WEBP', quality=90, method=6)
        print('%s: made opaque (%dx%d)' % (target, painted.size[0], painted.size[1]))


if __name__ == '__main__':
    main()

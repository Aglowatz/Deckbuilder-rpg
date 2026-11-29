#!/usr/bin/env python3
"""Nov 29 (Part C.2): where the pack's megabytes are, beyond what tools/build_audit.js prints.
  - duplicate asset files (the same bytes under two names);
  - how the big art folders are imported (compress mode, high quality, mipmaps) and what each group weighs in .godot/imported.
    python tools/nov29_size_scan.py
"""
import collections
import hashlib
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODES = {'0': 'lossless', '1': 'lossy', '2': 'VRAM', '3': 'uncompressed', '4': 'basis'}


def main():
    os.chdir(ROOT)
    by_hash = collections.defaultdict(list)
    for folder, _, files in os.walk('assets'):
        for name in files:
            if name.endswith(('.import', '.uid', '.md', '.txt')):
                continue
            path = os.path.join(folder, name).replace(os.sep, '/')
            by_hash[hashlib.md5(open(path, 'rb').read()).hexdigest()].append(path)
    groups = sorted(((os.path.getsize(v[0]) * (len(v) - 1), v) for v in by_hash.values() if len(v) > 1), reverse=True)
    print('duplicate groups: %d, %.1f MB of source bytes held twice' % (len(groups), sum(g[0] for g in groups) / 1048576.0))
    for wasted, paths in groups[:25]:
        print('  %.2f MB x%d  %s = %s' % (os.path.getsize(paths[0]) / 1048576.0, len(paths), paths[0], ', '.join(os.path.basename(p) for p in paths[1:3])))
    count = collections.Counter()
    size = collections.Counter()
    for base in ['assets/art/zone_kits', 'assets/art/textures', 'assets/art/env_kit', 'assets/art/world_test', 'assets/art/icons', 'assets/art/cards', 'assets/art/ui']:
        for folder, _, files in os.walk(base):
            for name in files:
                if not name.endswith('.import'):
                    continue
                text = open(os.path.join(folder, name), encoding='utf-8').read()
                mode = re.search(r'compress/mode=(\d)', text)
                high = re.search(r'compress/high_quality=(\w+)', text)
                mips = re.search(r'mipmaps/generate=(\w+)', text)
                packed = 0
                for path in set(re.findall(r'"res://(\.godot/imported/[^"]+)"', text)):
                    if os.path.exists(path):
                        packed += os.path.getsize(path)
                key = (base.replace('assets/art/', ''), MODES.get(mode.group(1), '?') if mode else '?', 'high quality (BC7)' if high and high.group(1) == 'true' else 'standard', 'mipmaps' if mips and mips.group(1) == 'true' else 'no mipmaps')
                count[key] += 1
                size[key] += packed
    print('')
    print('| Folder | Compression | Quality | Mipmaps | Files | MB |')
    print('|---|---|---|---|---:|---:|')
    for key in sorted(size, key=size.get, reverse=True):
        print('| %s | %s | %s | %s | %d | %.1f |' % (key[0], key[1], key[2], key[3], count[key], size[key] / 1048576.0))


if __name__ == '__main__':
    main()

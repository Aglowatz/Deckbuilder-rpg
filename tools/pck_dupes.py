"""Dec 6 (Part C.3): files stored more than once in an exported .pck (same bytes under different names), from the pack's own
directory (every entry carries the MD5 of its bytes). Prints the bytes that are pure repetition, the largest groups, and the
totals by kind.

  python tools/pck_dupes.py builds/_export/TheWaywardPath.pck [--top=25] [--md=docs/perf/dec06_pck_dupes.md]
"""
import collections
import struct
import sys


def entries(path):
    with open(path, 'rb') as pck:
        head = pck.read(40)
        if head[:4] != b'GDPC':
            raise SystemExit('not a standalone pck')
        version = struct.unpack_from('<I', head, 4)[0]
        if version >= 3:
            pck.seek(struct.unpack_from('<Q', head, 32)[0])
        else:
            pck.seek(4 + 4 * 5 + 8 + 16 * 4)
        count = struct.unpack('<I', pck.read(4))[0]
        for _ in range(count):
            length = struct.unpack('<I', pck.read(4))[0]
            name = pck.read(length).rstrip(b'\0').decode('utf-8').replace('res://', '')
            _offset, size = struct.unpack('<QQ', pck.read(16))
            md5 = pck.read(16).hex()
            pck.read(4)
            yield name, size, md5


def kind(name):
    if name.startswith('.godot/imported/'):
        return name.rsplit('.', 1)[-1]
    return name.rsplit('.', 1)[-1] if '.' in name.rsplit('/', 1)[-1] else '(none)'


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    opts = dict(a[2:].split('=', 1) for a in sys.argv[1:] if a.startswith('--') and '=' in a)
    if not args:
        raise SystemExit(__doc__)
    top = int(opts.get('top', 25))
    groups = collections.defaultdict(list)
    total = 0
    count = 0
    by_kind = collections.Counter()
    for name, size, md5 in entries(args[0]):
        total += size
        count += 1
        by_kind[kind(name)] += size
        if size > 0:
            groups[(md5, size)].append(name)
    repeated = {key: names for key, names in groups.items() if len(names) > 1}
    wasted = sum(size * (len(names) - 1) for (_md5, size), names in repeated.items())
    waste_kind = collections.Counter()
    for (_md5, size), names in repeated.items():
        waste_kind[kind(names[0])] += size * (len(names) - 1)
    mb = lambda value: value / 1000000.0  # decimal MB, like the zip's size everywhere else
    lines = ['# Files stored more than once in the pack - Dec 6', '',
             '`%s`: %d entries, %.1f MB. **%d groups of identical files, %.2f MB of pure repetition** (the bytes a pack with one copy of each would not hold).' % (args[0], count, mb(total), len(repeated), mb(wasted)), '',
             '| Kind | Repeated bytes |', '|---|---:|']
    for name, size in waste_kind.most_common(10):
        lines.append('| %s | %.2f MB |' % (name, mb(size)))
    lines += ['', '## The largest groups', '', '| Copies | Each | Wasted | Files |', '|---:|---:|---:|---|']
    ranked = sorted(repeated.items(), key=lambda item: -item[0][1] * (len(item[1]) - 1))
    for (_md5, size), names in ranked[:top]:
        shown = ', '.join('`%s`' % n.replace('.godot/imported/', '') for n in names[:3]) + (' ... (+%d)' % (len(names) - 3) if len(names) > 3 else '')
        lines.append('| %d | %.0f KB | %.0f KB | %s |' % (len(names), size / 1000.0, size * (len(names) - 1) / 1000.0, shown))
    lines += ['', '## The pack by kind', '', '| Kind | Size |', '|---|---:|']
    for name, size in by_kind.most_common(14):
        lines.append('| %s | %.1f MB |' % (name, mb(size)))
    text = '\n'.join(lines) + '\n'
    if 'md' in opts:
        with open(opts['md'], 'w', encoding='utf-8', newline='\n') as handle:
            handle.write(text)
    print(text)


if __name__ == '__main__':
    main()

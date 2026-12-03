#!/usr/bin/env python3
"""Sets entries of tools/card_audit/status.json (one line per card, order kept).
   python tools/card_audit/set_status.py <file.json>      the file maps a card id to {"status": ..., "note": ...}; null removes it."""
import io
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PATH = os.path.join(HERE, 'status.json')


def main():
    status = json.load(io.open(PATH, encoding='utf-8'))
    changes = json.load(io.open(sys.argv[1], encoding='utf-8'))
    for key, value in changes.items():
        if value is None:
            status.pop(key, None)
        else:
            status[key] = value
    lines = ['\t%s: %s' % (json.dumps(k, ensure_ascii=False), json.dumps(v, ensure_ascii=False)) for k, v in status.items()]
    io.open(PATH, 'w', encoding='utf-8', newline='\n').write('{\n' + ',\n'.join(lines) + '\n}\n')
    print('status.json: %d entries' % len(status))


if __name__ == '__main__':
    main()

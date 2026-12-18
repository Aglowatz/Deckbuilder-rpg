"""Dec 17 night (the trailer generator): writes a shot list or an edit file back in the house layout
(one field per line, lists on one line), so a change made by a script stays easy to read and to diff.
    python trailer/scripts/shots_format.py [file ...]        (default: trailer/shots/shots.json)
Also a module: load(path), save(path, data)."""
import json
import sys


def _inline(value):
    return json.dumps(value, ensure_ascii=False, separators=(", ", ": "))


def _entry(item, pad):
    if not isinstance(item, dict):
        return pad + _inline(item)
    lines = []
    for key, value in item.items():
        if key == "captions" and isinstance(value, list) and value:
            inner = ",\n".join(pad + "    " + _inline(caption) for caption in value)
            lines.append(f'{pad}  {json.dumps(key)}: [\n{inner}\n{pad}  ]')
        else:
            lines.append(f"{pad}  {json.dumps(key)}: {_inline(value)}")
    return pad + "{\n" + ",\n".join(lines) + "\n" + pad + "}"


def dumps(data):
    lines = []
    for key, value in data.items():
        if isinstance(value, list) and value and isinstance(value[0], dict):
            lines.append(f"  {json.dumps(key)}: [\n" + ",\n".join(_entry(item, "    ") for item in value) + "\n  ]")
        else:
            lines.append(f"  {json.dumps(key)}: {_inline(value)}")
    return "{\n" + ",\n".join(lines) + "\n}\n"


def load(path):
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)


def save(path, data):
    text = dumps(data)
    assert json.loads(text) == data
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(text)


if __name__ == "__main__":
    for target in sys.argv[1:] or ["trailer/shots/shots.json"]:
        save(target, load(target))
        print("formatted", target)

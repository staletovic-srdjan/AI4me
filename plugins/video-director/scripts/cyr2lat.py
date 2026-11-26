#!/usr/bin/env python3
"""Convert Serbian Cyrillic to Serbian Latin (gajica) in text, SRT, VTT and JSON files.

Usage:
    cyr2lat.py FILE [FILE ...]          convert in place, keep original as FILE.cyr.EXT
    cyr2lat.py --stdout FILE            print converted text, change nothing
    echo "Европска унија" | cyr2lat.py -  read stdin, write stdout

Digraphs follow the standard: Љ -> Lj, Њ -> Nj, Џ -> Dž. A capital digraph
inside an ALL-CAPS word becomes LJ / NJ / DŽ (ЉУБАВ -> LJUBAV, Љубав -> Ljubav).
Only the standard library is used.
"""
import json
import pathlib
import sys

LOWER = {
    "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "ђ": "đ", "е": "e",
    "ж": "ž", "з": "z", "и": "i", "ј": "j", "к": "k", "л": "l", "љ": "lj",
    "м": "m", "н": "n", "њ": "nj", "о": "o", "п": "p", "р": "r", "с": "s",
    "т": "t", "ћ": "ć", "у": "u", "ф": "f", "х": "h", "ц": "c", "ч": "č",
    "џ": "dž", "ш": "š",
}
UPPER = {k.upper(): v.capitalize() for k, v in LOWER.items()}
DIGRAPH_UPPER = {"Љ": "LJ", "Њ": "NJ", "Џ": "DŽ"}


def _is_upper_letter(ch: str) -> bool:
    return ch.isalpha() and ch.isupper()


def convert(text: str) -> str:
    out = []
    n = len(text)
    for i, ch in enumerate(text):
        if ch in LOWER:
            out.append(LOWER[ch])
        elif ch in DIGRAPH_UPPER:
            prev_up = i > 0 and _is_upper_letter(text[i - 1])
            next_up = i + 1 < n and _is_upper_letter(text[i + 1])
            out.append(DIGRAPH_UPPER[ch] if (prev_up or next_up) else UPPER[ch])
        elif ch in UPPER:
            out.append(UPPER[ch])
        else:
            out.append(ch)
    return "".join(out)


def _convert_json(obj):
    if isinstance(obj, str):
        return convert(obj)
    if isinstance(obj, list):
        return [_convert_json(x) for x in obj]
    if isinstance(obj, dict):
        return {k: _convert_json(v) for k, v in obj.items()}
    return obj


def convert_file_text(path: pathlib.Path) -> str:
    raw = path.read_text(encoding="utf-8")
    if path.suffix.lower() == ".json":
        return json.dumps(_convert_json(json.loads(raw)), ensure_ascii=False, indent=2)
    return convert(raw)


def main(argv):
    if not argv or argv[0] in ("-h", "--help"):
        print(__doc__)
        return 0
    if argv[0] == "-":
        sys.stdout.write(convert(sys.stdin.read()))
        return 0
    to_stdout = argv[0] == "--stdout"
    files = argv[1:] if to_stdout else argv
    for name in files:
        path = pathlib.Path(name)
        new = convert_file_text(path)
        if to_stdout:
            sys.stdout.write(new)
            continue
        backup = path.with_name(f"{path.stem}.cyr{path.suffix}")
        if not backup.exists():
            backup.write_text(path.read_text(encoding="utf-8"), encoding="utf-8")
        path.write_text(new, encoding="utf-8")
        print(f"latin: {path}  (cyrillic kept as {backup.name})")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

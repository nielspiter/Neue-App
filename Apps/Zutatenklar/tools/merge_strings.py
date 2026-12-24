#!/usr/bin/env python3
"""Texte in allen acht Sprachen ändern: neue Schlüssel anhängen, vorhandene ersetzen, unbenutzte entfernen.

    python3 tools/merge_strings.py aenderungen.json

aenderungen.json: {"set": {"schlüssel": {"de": "…", "en": "…", … alle acht}}, "remove": ["schlüssel", …]}
Danach immer `python3 scripts/check_strings.py` im Wurzelordner."""
import json
import pathlib
import re
import sys

LANGS = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
RES = pathlib.Path(__file__).resolve().parent.parent / "Resources"
LINE = re.compile(r'^"((?:[^"\\]|\\.)+)"\s*=\s*"')


def escape(text):
    return text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def main():
    change = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
    new, gone = change.get("set", {}), set(change.get("remove", []))
    for key, texts in new.items():
        missing = [lang for lang in LANGS if not texts.get(lang)]
        if missing:
            sys.exit(f"{key}: fehlt in {missing}")
    for lang in LANGS:
        path = RES / f"{lang}.lproj" / "Localizable.strings"
        out, seen = [], set()
        for line in path.read_text(encoding="utf-8").splitlines():
            match = LINE.match(line)
            key = match.group(1) if match else None
            if key in gone:
                continue
            if key in new:
                line = f'"{key}" = "{escape(new[key][lang])}";'
                seen.add(key)
            out.append(line)
        out += [f'"{key}" = "{escape(texts[lang])}";' for key, texts in new.items() if key not in seen]
        path.write_text("\n".join(out).rstrip("\n") + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

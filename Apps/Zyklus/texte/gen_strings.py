#!/usr/bin/env python3
"""Schreibt Resources/<sprache>.lproj/Localizable.strings und InfoPlist.strings für DE, EN, FR, ES, IT, PT, NL, PL
aus de_en.py (DE, EN) und uebersetzt.json (übrige Sprachen). Aufruf: python3 Apps/Zyklus/texte/gen_strings.py"""
import json
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from de_en import S  # noqa: E402

RES = HERE.parent / "Resources"
LANGS = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
PH = re.compile(r"%(?:\d+\$)?[@dfs]")

tr = json.loads((HERE / "uebersetzt.json").read_text(encoding="utf-8"))
tables = {"de": {k: v[0] for k, v in S.items()}, "en": {k: v[1] for k, v in S.items()}}
for lang in LANGS[2:]:
    tables[lang] = tr[lang]

errors = []
for lang, t in tables.items():
    missing, extra = set(S) - set(t), set(t) - set(S)
    if missing or extra:
        errors.append(f"{lang}: fehlt {sorted(missing)[:5]} zu viel {sorted(extra)[:5]}")
    for k in set(S) & set(t):
        if sorted(PH.findall(t[k].replace("1$", "").replace("2$", ""))) != sorted(PH.findall(S[k][1].replace("1$", "").replace("2$", ""))):
            errors.append(f"{lang}: Platzhalter {k}")
        if '"' in t[k] or "\n" in t[k]:
            errors.append(f"{lang}: Zeichen {k}")
if errors:
    sys.exit("\n".join(errors))


def esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')


for lang in LANGS:
    d = RES / f"{lang}.lproj"
    d.mkdir(parents=True, exist_ok=True)
    lines = [f'/* Calendula – {lang} (erzeugt von texte/gen_strings.py, nicht von Hand ändern) */']
    lines += [f'"{k}" = "{esc(tables[lang][k])}";' for k in S]
    (d / "Localizable.strings").write_text("\n".join(lines) + "\n", encoding="utf-8")
    # InfoPlist.strings enthält auch den von Apple verlangten Kameratext: nur anlegen, nie überschreiben.
    if not (d / "InfoPlist.strings").exists():
        (d / "InfoPlist.strings").write_text('"CFBundleDisplayName" = "Calendula";\n', encoding="utf-8")
print("geschrieben:", ", ".join(LANGS), f"je {len(S)} Texte")

#!/usr/bin/env python3
"""Prüft Übersetzungen: Jeder benutzte Schlüssel ist in allen Sprachen vorhanden,
alle Sprachen haben dieselben Schlüssel und dieselben Platzhalter."""
import re, sys, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
ENTRY = re.compile(r'^"((?:[^"\\]|\\.)+)"\s*=\s*"((?:[^"\\]|\\.)*)";\s*$')
PLACEHOLDER = re.compile(r'%(?:\d+\$)?[@dfs]')

def parse(path):
    out = {}
    for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        line = line.strip()
        if not line or line.startswith("/*") or line.startswith("//"):
            continue
        m = ENTRY.match(line)
        if not m:
            sys.exit(f"{path}:{n}: kaputte Zeile: {line}")
        if m.group(1) in out:
            sys.exit(f"{path}:{n}: doppelter Schlüssel {m.group(1)}")
        out[m.group(1)] = m.group(2)
    return out

def placeholders(s):
    return sorted(p.replace("$", "")[-1] + (p[1] if p[1].isdigit() else "") for p in PLACEHOLDER.findall(s))

errors = []
targets = [(ROOT / "Packages/PhotoCore/Sources/PhotoCore", ROOT / "Packages/PhotoCore/Sources/PhotoCore/Resources", r'\bL\("([A-Za-z0-9_.]+)"')]
for app in sorted((ROOT / "Apps").glob("*")):
    if (app / "Resources").exists():
        targets.append((app / "Sources", app / "Resources", r'\bT\("([A-Za-z0-9_.]+)"'))

for src, res, pattern in targets:
    tables = {p.parent.name: parse(p) for p in res.glob("*.lproj/Localizable.strings")}
    if not tables:
        errors.append(f"{res}: keine Übersetzungen gefunden")
        continue
    used = set()
    for f in src.rglob("*.swift"):
        used |= set(re.findall(pattern, f.read_text(encoding="utf-8")))
    base = tables.get("de.lproj") or next(iter(tables.values()))
    for lang, table in tables.items():
        for key in sorted(used - table.keys()):
            errors.append(f"{res.relative_to(ROOT)}/{lang}: fehlt {key}")
        for key in sorted(set(base) ^ set(table)):
            errors.append(f"{res.relative_to(ROOT)}/{lang}: Schlüssel nicht in allen Sprachen: {key}")
        for key in set(base) & set(table):
            if placeholders(base[key]) != placeholders(table[key]):
                errors.append(f"{res.relative_to(ROOT)}/{lang}: Platzhalter passen nicht bei {key}")
    unused = set(base) - used
    for key in sorted(unused):
        print(f"Hinweis: unbenutzt in {res.relative_to(ROOT)}: {key}")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print("Übersetzungen OK")

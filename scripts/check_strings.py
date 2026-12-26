#!/usr/bin/env python3
"""Prüft Übersetzungen: Jeder benutzte Schlüssel ist in allen Sprachen vorhanden,
alle Sprachen haben dieselben Schlüssel und dieselben Platzhalter.
Warnt außerdem vor pauschalen Datenschutz-Sätzen ("Alles bleibt auf deinem iPhone"): Das Foto geht
zur Auswertung an den KI-Dienst, also darf kein Text behaupten, Fotos, Daten oder alles blieben auf dem Gerät.
Erlaubt ist: "Ergebnisse und Verlauf bleiben auf deinem iPhone" (docs/MESSLATTE.md, A17)."""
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

# Pauschale Sätze, die nicht stimmen, weil das Foto (und nötige Angaben) an den KI-Dienst gehen.
BLANKET = re.compile(
    r"\b(alles|deine daten|daten|fotos?|bilder|everything|your data|data|photos?|pictures|nothing|nichts)\b"
    r"[^.!?]{0,40}\b(bleib\w*|verl[aä]ss\w*|stays?|leaves?|kept)\b[^.!?]{0,30}\b(iphone|ger[aä]t|device|phone)\b", re.I)
ALLOWED = re.compile(r"\b(ergebnis\w*|verlauf|results?|history)\b[^.!?]{0,40}\b(bleib\w*|stays?|kept)\b", re.I)

def blanket_privacy(text):
    return any(BLANKET.search(part) and not ALLOWED.search(part) for part in re.split(r"[.!?]", text))

def placeholders(s):
    return sorted(p.replace("$", "")[-1] + (p[1] if p[1].isdigit() else "") for p in PLACEHOLDER.findall(s))

errors = []
warnings = []
targets = [(ROOT / "Packages/PhotoCore/Sources/PhotoCore", ROOT / "Packages/PhotoCore/Sources/PhotoCore/Resources", r'\bL\("([A-Za-z0-9_.]+)"')]
for app in sorted((ROOT / "Apps").glob("*")):
    # Ordner ohne project.yml sind keine App (z. B. Apps/Restitu: nur eine Daten-Datei zum Nachladen).
    if (app / "Resources").exists() and (app / "project.yml").exists():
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
    for lang, table in tables.items():
        for key in sorted(table):
            if blanket_privacy(table[key]):
                warnings.append(f"Warnung: pauschaler Datenschutz-Satz in {res.relative_to(ROOT)}/{lang}: {key} = {table[key][:80]}")
    unused = set(base) - used
    for key in sorted(unused):
        print(f"Hinweis: unbenutzt in {res.relative_to(ROOT)}: {key}")

if warnings:
    print("\n".join(warnings))
    print(f"{len(warnings)} Texte behaupten pauschal, dass Fotos oder Daten auf dem Gerät bleiben. Bitte ehrlich umformulieren (docs/MESSLATTE.md, A17).")
if errors:
    print("\n".join(errors))
    sys.exit(1)
print("Übersetzungen OK")

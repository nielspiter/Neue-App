import pathlib, re, sys
RES = pathlib.Path("/home/user/Neue-App/Apps/Haltungscheck/Resources")
LANGS = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
ENTRY = re.compile(r'^"((?:[^"\\]|\\.)+)"\s*=\s*"((?:[^"\\]|\\.)*)";\s*$')
ids = re.findall(r'^\s*x\("([a-z_]+)"', pathlib.Path("/home/user/Neue-App/Apps/Haltungscheck/Sources/Training/ExerciseLibrary.swift").read_text(), re.M)
errors, tables = [], {}
for l in LANGS:
    p = RES / f"{l}.lproj/Instructions.strings"
    t = {}
    for n, line in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
        s = line.strip()
        if not s or s.startswith("/*") or s.startswith("//"): continue
        m = ENTRY.match(s)
        if not m: errors.append(f"{p}:{n}: kaputte Zeile (Anführungszeichen?)"); continue
        if m.group(1) in t: errors.append(f"{p}:{n}: doppelt {m.group(1)}")
        if not m.group(2).strip(): errors.append(f"{p}:{n}: leer")
        if "%" in m.group(2): errors.append(f"{p}:{n}: Prozentzeichen")
        t[m.group(1)] = m.group(2)
    tables[l] = t
base = set(tables["de"])
for l, t in tables.items():
    for k in sorted(base ^ set(t)): errors.append(f"{l}: Schlüssel nicht in allen Sprachen: {k}")
for i in ids:
    for k in (f"lift.howto.{i}.1", f"lift.howto.{i}.2", f"lift.howto.{i}.3", f"lift.howto.{i}.mistake"):
        if k not in base: errors.append(f"fehlt {k}")
for k in base:
    if k.split(".")[2] not in ids: errors.append(f"unbekannte Kennung {k}")
print("\n".join(errors) or f"OK: {len(ids)} Übungen, {len(base)} Schlüssel je Sprache, {len(LANGS)} Sprachen")
sys.exit(1 if errors else 0)

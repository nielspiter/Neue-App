import importlib.util, pathlib, re, sys
HERE = pathlib.Path(__file__).parent
RES = pathlib.Path("/home/user/Neue-App/Apps/Haltungscheck/Resources")
LANGS = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
src = (pathlib.Path("/home/user/Neue-App/Apps/Haltungscheck/Sources/Training/ExerciseLibrary.swift")).read_text()
ids = re.findall(r'^\s*x\("([a-z_]+)"', src, re.M)
assert len(ids) == 120, len(ids)
def load(l):
    spec = importlib.util.spec_from_file_location(l, HERE / f"{l}.py"); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m); return m.D
def esc(s): return s.replace("\\", "\\\\").replace('"', '\\"')
for l in LANGS:
    D = load(l)
    assert set(D) == set(ids) and len(D) == len(ids), (l, set(ids) ^ set(D))
    lines = ["/* Kurz-Anleitungen je Übung der Bibliothek (LiftDetailView, Karte „So geht's“). Schlüssel: lift.howto.<id>.<schritt>, .mistake, .safety. Allgemeine Hinweise, keine medizinische Beratung. */"]
    for i in ids:
        steps, mistake, safety = D[i]
        assert 3 <= len(steps) <= 4
        for n, s in enumerate(steps, 1):
            lines.append(f'"lift.howto.{i}.{n}" = "{esc(s)}";')
        lines.append(f'"lift.howto.{i}.mistake" = "{esc(mistake)}";')
        if safety:
            lines.append(f'"lift.howto.{i}.safety" = "{esc(safety)}";')
    (RES / f"{l}.lproj" / "Instructions.strings").write_text("\n".join(lines) + "\n", encoding="utf-8")
print("ok", len(ids))

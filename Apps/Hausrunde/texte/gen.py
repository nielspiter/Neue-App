import sys, pathlib
sys.path.insert(0, '.')
from strings1 import S
from strings2 import S2
from strings3 import S3
from strings4 import S4, INFO
allS = {}
for d in (S, S2, S3, S4):
    for k in d:
        assert k not in allS, k
        allS[k] = d[k]
langs = ["de","en","fr","es","it","pt","nl","pl"]
root = pathlib.Path(sys.argv[1])
def esc(s): return s.replace('\\','\\\\').replace('"','\\"')
for i, l in enumerate(langs):
    p = root / f"{l}.lproj"; p.mkdir(parents=True, exist_ok=True)
    lines = ["/* Hausrunde – Texte (%s). Erzeugt aus einer gemeinsamen Tabelle, alle Sprachen gleiche Schlüssel. */" % l]
    for k, v in allS.items():
        assert len(v) == 8, k
        lines.append(f'"{k}" = "{esc(v[i])}";')
    (p / "Localizable.strings").write_text("\n".join(lines) + "\n", encoding="utf-8")
    info = [f'"{k}" = "{esc(v[i])}";' for k, v in INFO.items()]
    (p / "InfoPlist.strings").write_text("\n".join(info) + "\n", encoding="utf-8")
print(len(allS), "Schlüssel")

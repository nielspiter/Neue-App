#!/usr/bin/env python3
"""Erzeugt Resources/<sprache>.lproj/Localizable.strings und InfoPlist.strings aus texte/de_en.py und texte/<sprache>.json."""
import json, pathlib, sys
HERE = pathlib.Path(__file__).resolve().parent
RES = HERE.parent / "Resources"
sys.path.insert(0, str(HERE))
from de_en import T  # noqa: E402

CAMERA = {
    "de": "Sepalio fotografiert die Pflanze, um sie zu bestimmen und Pflege, Giftigkeit und Krankheiten einzuschätzen. Der Lichtmesser schätzt mit der Kamera, wie hell der Platz ist.",
    "en": "Sepalio photographs the plant to identify it and assess care, toxicity and diseases. The light meter uses the camera to estimate how bright a spot is.",
}

# Nur Polnisch hat eine eigene Form für 2–4; überall sonst gilt die gewöhnliche Mehrzahl.
FEW = ["garden.summary.today", "garden.summary.day", "herbar.count", "profile.toxic", "profile.mild", "profile.unknown"]
for key in FEW:
    T[key + ".few"] = T[key]

def esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")

def write(lang, table, camera):
    d = RES / f"{lang}.lproj"
    d.mkdir(parents=True, exist_ok=True)
    lines = [f'"{k}" = "{esc(v)}";' for k, v in sorted(table.items())]
    (d / "Localizable.strings").write_text("\n".join(lines) + "\n", encoding="utf-8")
    (d / "InfoPlist.strings").write_text(f'"NSCameraUsageDescription" = "{esc(camera)}";\n', encoding="utf-8")

write("de", {k: v[0] for k, v in T.items()}, CAMERA["de"])
write("en", {k: v[1] for k, v in T.items()}, CAMERA["en"])
for f in sorted(HERE.glob("*.json")):
    data = json.loads(f.read_text(encoding="utf-8"))
    lang = f.stem
    camera = data.pop("NSCameraUsageDescription", CAMERA["en"])
    for key in FEW:
        data.setdefault(key + ".few", data[key])
    missing = set(T) - set(data)
    if missing:
        sys.exit(f"{f.name}: fehlen {sorted(missing)[:10]} …")
    write(lang, {k: data[k] for k in T}, camera)
print("Texte erzeugt")

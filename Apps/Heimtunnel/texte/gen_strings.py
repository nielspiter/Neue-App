#!/usr/bin/env python3
"""Schreibt Resources/<sprache>.lproj/Localizable.strings und InfoPlist.strings aus texte_a/b/c/d/e.py.
Aufruf: python3 Apps/Heimtunnel/texte/gen_strings.py"""
import importlib.util
import pathlib
import sys

HIER = pathlib.Path(__file__).resolve().parent
RES = HIER.parent / "Resources"
SPRACHEN = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

texte = {}
for teil in ("texte_a", "texte_b", "texte_c", "texte_d", "texte_e"):
    spec = importlib.util.spec_from_file_location(teil, HIER / f"{teil}.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    for k, v in mod.T.items():
        if k in texte:
            sys.exit(f"doppelt: {k}")
        if len(v) != len(SPRACHEN):
            sys.exit(f"{k}: {len(v)} statt {len(SPRACHEN)} Sprachen")
        texte[k] = v

def esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")

for i, lang in enumerate(SPRACHEN):
    ordner = RES / f"{lang}.lproj"
    ordner.mkdir(parents=True, exist_ok=True)
    zeilen = [f"/* Homevia (Heimtunnel) – {lang}. Erzeugt von texte/gen_strings.py, nicht von Hand ändern. */"]
    for k in sorted(texte):
        zeilen.append(f'"{k}" = "{esc(texte[k][i])}";')
    (ordner / "Localizable.strings").write_text("\n".join(zeilen) + "\n", encoding="utf-8")
    (ordner / "InfoPlist.strings").write_text('"CFBundleDisplayName" = "Homevia";\n', encoding="utf-8")
print(f"{len(texte)} Schlüssel in {len(SPRACHEN)} Sprachen geschrieben")

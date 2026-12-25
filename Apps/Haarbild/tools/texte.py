#!/usr/bin/env python3
"""Erzeugt alle Texte von Haarbild (App, Kamera-Hinweis, Widget) in acht Sprachen aus texte_a.py und texte_b.py.
Aufruf: python3 tools/texte.py. Anrede überall persönlich (du/tu/tú/je). „<schlüssel>.one“ gilt, wenn die erste Zahl 1 ist."""
import pathlib, re, sys
sys.dont_write_bytecode = True
import texte_a, texte_b

L = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
APP = pathlib.Path(__file__).resolve().parent.parent
PH = re.compile(r"%(?:\d+\$)?[@dfs]")

def check(table):
    for key, texts in table.items():
        assert len(texts) == 8, f"{key}: {len(texts)} statt 8 Texte"
        for lang, text in zip(L, texts):
            assert PH.findall(text) == PH.findall(texts[0]), f"{key}/{lang}: Platzhalter"
            assert "\n" not in text and '"' not in text and text.strip(), f"{key}/{lang}: Zeichen"

double = texte_a.S.keys() & texte_b.S.keys()
assert not double, double
texts = {**texte_a.S, **texte_b.S}
for table, folder, name in [(texts, "Resources", "Localizable"), (texte_b.INFO, "Resources", "InfoPlist"),
                            (texte_b.WIDGET, "Widget", "Localizable")]:
    check(table)
    for i, lang in enumerate(L):
        path = APP / folder / f"{lang}.lproj" / f"{name}.strings"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("/* Erzeugt mit tools/texte.py */\n" + "".join(f'"{k}" = "{v[i]}";\n' for k, v in table.items()), encoding="utf-8")
print(len(texts), "Texte in", len(L), "Sprachen")

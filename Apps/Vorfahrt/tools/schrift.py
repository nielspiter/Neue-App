#!/usr/bin/env python3
"""Lockert in Nata Sans das Unterschneiden von „T“ vor h, i, k, n: Im Original rückt „h“ so weit unter das „T“, dass „Th“ in Titeln
(„Theorie“, „Themen“) zu einem Zeichen verschmilzt. Keine Ligatur, also hilft kein Abschalten von Ligaturen.
Die SIL OFL 1.1 erlaubt die Änderung, ein geschützter Schriftname ist nicht eingetragen. Mehrfach ausführbar."""
import os
from fontTools.ttLib import TTFont

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Resources", "Fonts")
for name, kern in (("Light", -14), ("Regular", -10), ("SemiBold", 10)):
    path = os.path.join(HERE, f"NataSans-{name}.ttf")
    font = TTFont(path, recalcTimestamp=False)
    for sub in font["GPOS"].table.LookupList.Lookup[0].SubTable:
        sub = getattr(sub, "ExtSubTable", sub)
        if sub.Format != 2 or "T" not in sub.Coverage.glyphs:
            continue
        value = sub.Class1Record[sub.ClassDef1.classDefs["T"]].Class2Record[sub.ClassDef2.classDefs["h"]].Value1
        print(name, "T vor h:", value.XAdvance, "->", kern)
        value.XAdvance = kern
    font.save(path)

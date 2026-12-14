#!/usr/bin/env python3
"""Wandelt die gemeinfreien Bibeltexte (BibleNLP/ebible, ein Vers je Zeile + vref.txt) in die App-Dateien um.

Aufruf: python3 -I bibel_umwandeln.py <vref.txt> <text.txt> <ausgabe.tsv>
Ausgabe: je Zeile "BUCH<TAB>KAPITEL<TAB>VERS<TAB>TEXT", nur die 66 Bücher (keine Spätschriften), leere Verse weggelassen.
Quelle und Lizenz: Apps/BibelGlaube/LIZENZ.md. Der Wortlaut wird nicht verändert (nur Leerraum am Rand entfernt).
"""
import sys

KANON = ("GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST JOB PSA PRO ECC SNG ISA JER LAM EZK DAN "
         "HOS JOL AMO OBA JON MIC NAM HAB ZEP HAG ZEC MAL MAT MRK LUK JHN ACT ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI "
         "2TI TIT PHM HEB JAS 1PE 2PE 1JN 2JN 3JN JUD REV").split()

def main(vref, text, out):
    refs = open(vref, encoding="utf-8-sig").read().splitlines()
    lines = open(text, encoding="utf-8-sig").read().splitlines()
    assert len(refs) == len(lines), "Zeilenzahl passt nicht"
    n = 0
    with open(out, "w", encoding="utf-8") as f:
        for ref, t in zip(refs, lines):
            book, cv = ref.split(" ")
            if book not in KANON:
                continue
            t = t.strip()
            if not t or t == "<range>":
                continue
            c, v = cv.split(":")
            f.write(f"{book}\t{c}\t{v}\t{t}\n")
            n += 1
    print(out, n, "Verse")

if __name__ == "__main__":
    main(*sys.argv[1:4])

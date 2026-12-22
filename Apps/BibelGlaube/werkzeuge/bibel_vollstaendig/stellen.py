#!/usr/bin/env python3
"""Letzter Schritt der Bibel-Aufbereitung: zieht die Spalte „örtliche Stelle“ aus den Textdateien in eine kleine
Tabelle Resources/Bibel/stellen.txt (Übersetzung, Buch, Kapitel, Vers von, Vers bis, örtliches Kapitel, örtlicher Vers).
Danach haben die Textdateien vier Spalten: Buch, Kapitel, Vers, Text; Vers 0 ist eine Psalm-Überschrift."""
import glob, os, pathlib
R = pathlib.Path(__file__).resolve().parents[2] / "Resources/Bibel"
zeilen = []
for f in sorted(glob.glob(str(R / "*.txt"))):
    name = os.path.basename(f)[:-4]
    if name == "stellen":
        continue
    cur, neu = None, []
    for l in open(f, encoding="utf-8"):
        p = l.rstrip("\n").split("\t")
        neu.append("\t".join(p[:4]))
        if len(p) < 5:
            cur = None
            continue
        c, v = int(p[1]), int(p[2])
        lc, lv = map(int, p[4].split(":"))
        if cur and cur[1] == p[0] and cur[2] == c and cur[4] == v - 1 and cur[5] == lc and cur[6] + v - cur[3] == lv:
            cur[4] = v
        else:
            cur = [name, p[0], c, v, v, lc, lv]
            zeilen.append(cur)
    if any(len(l.rstrip("\n").split("\t")) == 5 for l in open(f, encoding="utf-8")):
        open(f, "w", encoding="utf-8").write("\n".join(neu) + "\n")
# Eine falsch zugeordnete Stelle: Hiob 41,9 (gemeinsame Zählung) ist in der Lutherbibel 41,1, nicht 40,1.
zeilen = [z for z in zeilen if z != ["luther1912", "JOB", 41, 9, 9, 40, 1]]
for z in zeilen:
    if z == ["luther1912", "JOB", 41, 10, 34, 41, 2]:
        z[3], z[6] = 9, 1
if zeilen:
    (R / "stellen.txt").write_text("\n".join("\t".join(map(str, z)) for z in zeilen) + "\n", encoding="utf-8")
print(len(zeilen), "Bereiche")

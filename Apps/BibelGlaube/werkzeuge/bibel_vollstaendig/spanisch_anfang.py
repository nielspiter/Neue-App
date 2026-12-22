#!/usr/bin/env python3
"""Nachlauf für Resources/Bibel/rv1909.txt: Die Quelle druckt das erste Wort vieler Abschnitte als Zierde groß („Y HABÍA un
hombre“). `fertig.py` erfasste nur Anfänge ohne „Y“, „O“, „E“. Eigennamen erkennt der Lauf daran, dass das Wort im übrigen
Text großgeschrieben vorkommt und klein nicht. Mehrfaches Laufen ändert nichts mehr."""
import collections, pathlib, re, sys
P = pathlib.Path(__file__).resolve().parents[2] / "Resources/Bibel/rv1909.txt"
G = "A-ZÁÉÍÓÚÑÜ"
zeilen = P.read_text(encoding="utf-8").split("\n")
klein, gross = collections.Counter(), collections.Counter()
for z in zeilen:
    t = z.split("\t", 3)[-1]
    klein.update(re.findall(r"\b[a-záéíóúñü]{2,}\b", t))
    gross.update(re.findall(rf"\b[{G}][a-záéíóúñü]+\b", t))
muster = re.compile(rf"^([¡¿(«]*)((?:[YOEAÁÉÓ]|Y [ÁA]) )?([{G}]{{2,}}(?: [{G}]{{2,}})*)(?![\w])")
neu, wechsel = [], []
for z in zeilen:
    teile = z.split("\t", 3)
    if len(teile) < 4 or teile[2] == "0":
        neu.append(z); continue
    m = muster.match(teile[3])
    if not m or m[3] == "JAH":
        neu.append(z); continue
    worte = []
    for i, w in enumerate(m[3].split(" ")):
        name = gross[w.capitalize()] > 0 and klein[w.lower()] == 0 and w not in ("MOSTRÓME", "TORNÉME")
        worte.append(w.capitalize() if name or w in ("DIOS", "SEÑOR", "ACHAB") or (i == 0 and not m[2]) else w.lower())
    teile[3] = m[1] + (m[2] or "").replace(" Á", " á").replace(" A", " a") + " ".join(worte) + teile[3][m.end():]
    wechsel.append(teile[3][:32]); neu.append("\t".join(teile))
P.write_text("\n".join(neu), encoding="utf-8")
print(len(wechsel), "Anfänge geändert")
if "-t" in sys.argv: print("\n".join(wechsel))

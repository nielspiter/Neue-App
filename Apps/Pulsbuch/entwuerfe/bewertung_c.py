#!/usr/bin/env python3
"""Bewertung Satz C: Claude (dieser Chat) + blinder zweiter Bewerter (Claude-Unter-Agent ohne Vorwissen, 14.12.2026).
Gewichte SOLL.md 17:15: A25 B20 C15 D10 E20 F10. Schreibt Punkte in c/entwuerfe.json und bewertung.md."""
import json, pathlib
G = dict(A=.25, B=.2, C=.15, D=.1, E=.2, F=.1)
# Reihenfolge je Bildschirm: Varianten 1..4 (ohne Marktführer) in Reihenfolge von gen_c.py
CLAUDE = {1: [(4,4,4,4,5,4),(3,4,4,3,4,4),(5,4,5,4,4,4),(3,4,3,3,4,3)],
          2: [(5,4,4,5,4,4),(3,5,4,3,4,4),(2,3,4,2,4,3),(3,2,4,3,3,3)],
          3: [(4,3,4,4,4,3),(4,3,4,4,2,3),(5,4,4,4,4,4),(3,2,4,1,5,1)],
          4: [(4,4,5,4,4,4),(3,3,4,3,4,3),(2,2,3,3,3,2),(3,3,4,4,3,3)],
          5: [(4,4,4,4,5,3),(4,3,5,4,4,4),(2,3,3,2,4,4),(3,4,2,3,4,4)],
          6: [(4,4,5,4,4,4),(3,4,4,2,5,3),(3,3,3,4,1,4),(4,4,4,5,2,5)]}
ZWEIT = {1: [(4,4,4,4,4,3),(2,3,4,3,3,3),(5,4,5,4,4,4),(3,4,2,3,4,2)],
         2: [(5,4,4,5,3,4),(2,5,4,3,4,4),(2,3,4,2,4,3),(3,1,4,2,4,2)],
         3: [(4,3,4,4,3,2),(4,3,4,4,2,3),(4,4,4,4,4,4),(3,2,4,1,5,1)],
         4: [(4,4,4,4,4,3),(2,3,4,2,4,3),(2,2,3,3,3,2),(3,3,4,4,3,3)],
         5: [(4,3,4,4,4,3),(4,3,5,4,4,4),(2,3,3,1,4,4),(3,4,2,3,4,4)],
         6: [(4,4,5,4,4,4),(3,4,5,3,5,3),(2,4,3,2,3,2),(4,4,3,5,2,5)]}
def summe(t): return round(sum(v*G[k] for k, v in zip("ABCDEF", t)), 2)
p = pathlib.Path(__file__).parent / "c/entwuerfe.json"
d = json.loads(p.read_text())
md = ["# Pulsbuch · Bewertung Entwurfssatz C (14.12.2026)", "",
      "Gewichte A25 B20 C15 D10 E20 F10 (SOLL.md 17:15). Bewerter 1: dieser Chat. Bewerter 2: Claude-Unter-Agent ohne Vorwissen,",
      "Varianten gemischt und ohne Namen, Marktführer nicht markiert (hat ihn auf allen 6 Blättern selbst erkannt). Mittel zählt.",
      "Astra (Runde 1, blind) läuft: `frage-design-pulsbuch-1` → Ergebnis in `abstimmung.md`.", ""]
for i, b in enumerate(d["bildschirme"], 1):
    eig = [v for v in b["varianten"] if v["marke"] != "marktfuehrer"]
    md += [f"## {i} · {b['titel']}", "", "| Variante | Claude A–F | Summe | Bewerter 2 A–F | Summe | Mittel |", "|---|---|---|---|---|---|"]
    best = None
    for v, c, z in zip(eig, CLAUDE[i], ZWEIT[i]):
        m = round((summe(c) + summe(z)) / 2, 2)
        v["bewertung"] = {"claude": dict(zip("ABCDEF", c), summe=summe(c)), "zweit": dict(zip("ABCDEF", z), summe=summe(z)), "mittel": m}
        md.append(f"| {v['name']}{' **(Platz 1)**' if v['marke']=='empfehlung' else ''} | {' '.join(map(str,c))} | {summe(c)} | {' '.join(map(str,z))} | {summe(z)} | {m} |")
        if best is None or m > best[1]: best = (v, m)
    assert best[0]["marke"] == "empfehlung", (b["titel"], best[0]["name"])
    md.append("")
pathlib.Path(p).write_text(json.dumps(d, ensure_ascii=False, indent=1))
(pathlib.Path(__file__).parent / "bewertung.md").write_text("\n".join(md) + "\n")
print("ok")

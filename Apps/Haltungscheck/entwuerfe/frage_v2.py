#!/usr/bin/env python3
"""Schreibt die Entwurfs-Frage v2 (koordination/projektseite/fragen/training-entwuerfe-v2.json) aus bauen3.py. Aufruf: python3 frage_v2.py <ziel.json>"""
import json, sys, importlib.util, pathlib
D = pathlib.Path(__file__).parent
spec = importlib.util.spec_from_file_location('b3', D / 'bauen3.py'); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
Z = "claude/training-leitbild"; P = "Apps/Haltungscheck/entwuerfe/bilder/"
stile = {"titel": "Grundstile v2 (leicht und modern)", "varianten": [
    {"name": f'Grundstil „{g["name"]}“', "bild_repo": P + f'grundstil-{g["id"]}.png', "zweig": Z,
     "text": f'{g["satz"]} Schrift {g["schrift"]}, Akzent {g["v"]["ac"]}, Hintergrund {g["v"]["bg"]}.', "marke": "empfehlung" if g["empf"] else ""} for g in m.GRUND]}
bs = [stile]
for s in m.SCREENS:
    vs = []
    for n, v in enumerate(s["v"], 1):
        vs.append({"name": ("So macht es der Marktführer (Hevy): " if n == 1 else "") + v["name"], "bild_repo": P + f'{v["id"]}.png', "zweig": Z,
                   "text": v["text"], "marke": "marktfuehrer" if n == 1 else ("empfehlung" if v.get("empf") else "")})
    bs.append({"titel": s["name"], "varianten": vs})
q = {"id": "training-entwuerfe-v2", "projekt": "training", "art": "entscheidung",
     "titel": "Satzbuch: Grundstile und Bildschirme v2 (leicht & modern)",
     "text": "Nach Ihren Vorgaben vom 14.12. (22:55 leicht und modern wie Cal AI, 23:00 kein Beige/Papier) ist das bisherige Aussehen „Wettkampfscheibe“ (dunkel, Gelb/Rot) ersetzt. "
             "Neu: drei leichte Grundstile von Claude (Astra entwirft mindestens drei eigene und bewertet blind mit), alle sieben Bildschirme in je fünf Varianten im empfohlenen Stil „Limette“ (Platz 1 beim blinden Zweitbewerter). "
             "Die Empfehlung wird ohne Rückfrage eingebaut; alte Entwürfe liegen in Apps/Haltungscheck/entwuerfe/alt/.",
     "frage": "Zum Ansehen (vorab freigegeben): Passt die Richtung – Grundstil „Limette“ und je Bildschirm die markierte Empfehlung?",
     "optionen": ["Passt, weiter so (Empfehlung)", "Anderen Stil oder andere Variante (bitte im Kommentar nennen)"], "empfehlung": 0, "prio": 3,
     "status": "offen", "quelle": "Apps/Haltungscheck/entwuerfe/README.md", "erstellt": "2026-12-14T22:40:00Z", "zweig": Z, "bildschirme": bs}
pathlib.Path(sys.argv[1]).write_text(json.dumps(q, ensure_ascii=False, indent=1) + "\n")
print(sum(len(b["varianten"]) for b in bs), "Bilder")

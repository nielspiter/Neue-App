#!/usr/bin/env python3
"""Erzeugt design-elemente/VORTEILE.md aus leitstand/vorteile.json (dort pflegen). Aufruf im Ordner koordination/."""
import json, collections
V = sorted(json.load(open('leitstand/vorteile.json')), key=lambda v: v['app'].lower())
KR = ['Ergebnis', 'Schnell am Ziel', 'Verwirrung', 'Funktionen', 'Design', 'Wiederkommen', 'Bezahlseite', 'Vertrauen']
al = [x for v in V for x in v['vorteile']]; st = collections.Counter(x['stand'] for x in al)
o = ['# Schwächen der Marktführer und unsere Vorteile (Teil des Soll-Konzepts, bindend)', '',
 f"Auftrag des Inhabers, 28.12.2026. {len(V)} Apps, {len(al)} Vorteile: {st['vorhanden']} vorhanden, {st['ausbauen']} ausbauen, {st['neu']} neu. Quelle: `../leitstand/vorteile.json`, erzeugt mit `../werkzeuge/wettbewerb/bau.py`; nicht von Hand ändern.", '',
 '**Regel:** Reine Verbesserungen und einfache Zusatzfunktionen mit klarem Mehrwert umsetzen. Was überfrachtet, verwirrt, den Stil bricht oder extrem viel Aufwand kostet, weglassen. Platz 2 und 3 sind Anregung, keine Vorlage zum Kopieren.', '',
 '**Reihenfolge je App:** zuerst „klein“, dann „mittel“; „groß“ nur nach Abwägung. „Ja nötig“ heißt: erst nach ausdrücklichem Ja des Inhabers. Steht eine Kennung (FM…) dabei, ist es dieselbe Aufgabe wie in `funktion-messung/<App>.json`.', '',
 '**Grenzen:** Nutzerbewertungen aus dem App Store (hilfreichste, DE und US) zeigen, was stört, nicht wie oft. Vorschläge von Claude, Wirkung nicht gemessen. Vor dem Bau am heutigen Programm prüfen, ob es den Vorteil schon gibt.', '',
 'Belegte Schwächen der Marktführer: ' + ', '.join(f"{k} {sum(any(s['krit'] == k and s['was'] for s in v['schwaechen']) for v in V)}" for k in KR) + '.', '']
for v in V:
    o += [f"## {v['app']} gegen {v['fuehrer']}", '', f"Platz 2: {v['silber']} · Platz 3: {v['bronze']}", '', f"**Warum wir:** {v['satz']}", '', '**Schwächen des Marktführers**', '']
    o += [f"- {s['krit']}: {s['was']} *({s['beleg']})*" for s in v['schwaechen'] if s['was']]
    n = [s['krit'] for s in v['schwaechen'] if not s['was']]
    if n: o.append('- Nichts belegt: ' + ', '.join(n))
    o += ['', '**Besser bei Platz 2 und 3**', ''] + [f"- {b['wer']}: {b['was']} *({b['beleg']})*" for b in v['besser']]
    o += ['', '**Unsere Vorteile**', ''] + [f"{i}. **{x['titel']}** [{x['stand']}, {x['aufwand']}{', ' + x['fm'] if x['fm'] else ''}{', Ja nötig' if x['ja_noetig'] else ''}] {x['was']} Antwort auf: {x['gegen']}. Abnahme: {x['abnahme']}" for i, x in enumerate(v['vorteile'], 1)]
    o += ['', '**Weglassen**', ''] + [f"- {w['was']}: {w['warum']}" for w in v['weglassen']] + ['']
open('design-elemente/VORTEILE.md', 'w').write('\n'.join(o))
print(len(V), len(al), dict(st))

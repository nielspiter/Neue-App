#!/usr/bin/env python3
"""Erzeugt design-elemente/VORTEILE.md aus leitstand/vorteile.json (dort pflegen). Aufruf im Ordner koordination/."""
import json, collections
V = sorted(json.load(open('leitstand/vorteile.json')), key=lambda v: v['app'].lower())
KR = ['Ergebnis', 'Schnell am Ziel', 'Verwirrung', 'Funktionen', 'Design', 'Wiederkommen', 'Bezahlseite', 'Vertrauen']
ARTEN = [('echt', 'Echte Schwächen des Marktführers (machen wir besser)'), ('gewollt', 'Stört Nutzer, bringt aber Geld (nicht als Mangel behandeln)'), ('grenze', 'Täuschend oder gegen Regeln (nie übernehmen)'), ('unklar', 'Unklar (testen)')]
al = [x for v in V for x in v['vorteile']]; st = collections.Counter(x['stand'] for x in al)
o = ['# Schwächen der Marktführer und unsere Vorteile (Teil des Soll-Konzepts, bindend)', '',
 f"Auftrag des Inhabers, 28.12.2026. {len(V)} Apps, {len(al)} Vorteile: {st['vorhanden']} vorhanden, {st['ausbauen']} ausbauen, {st['neu']} neu. Quelle: `../leitstand/vorteile.json`, erzeugt mit `../werkzeuge/wettbewerb/bau.py`; nicht von Hand ändern.", '',
 '**Regel:** Reine Verbesserungen und einfache Zusatzfunktionen mit klarem Mehrwert umsetzen. Was überfrachtet, verwirrt, den Stil bricht oder extrem viel Aufwand kostet, weglassen. Platz 2 und 3 sind Anregung, keine Vorlage zum Kopieren.', '',
 '**Beschwerde ist nicht gleich Schwäche:** Einordnung nach `../werkzeuge/wettbewerb/WIRTSCHAFT.md`. Sie ist eine Einschätzung; ob eine frühe Bezahlseite bei uns mehr bringt, zeigt erst ein Test mit echten Nutzern.', '',
 '**Reihenfolge je App:** zuerst „klein“, dann „mittel“; „groß“ nur nach Abwägung. „Ja nötig“ heißt: erst nach ausdrücklichem Ja des Inhabers. Steht eine Kennung (FM…) dabei, ist es dieselbe Aufgabe wie in `funktion-messung/<App>.json`.', '',
 '**Grenzen:** Nutzerbewertungen aus dem App Store (hilfreichste, DE und US) zeigen, was stört, nicht wie oft. Vorschläge von Claude, Wirkung nicht gemessen. Vor dem Bau am heutigen Programm prüfen, ob es den Vorteil schon gibt.', '',
 'Belegte Schwächen der Marktführer: ' + ', '.join(f"{k} {sum(any(s['krit'] == k and s['was'] for s in v['schwaechen']) for v in V)}" for k in KR) + '.', '']
for v in V:
    o += [f"## {v['app']} gegen {v['fuehrer']}", '', f"Platz 2: {v['silber']} · Platz 3: {v['bronze']}", '', f"**Wo wir stehen:** {v['stand']}", '', f"**Warum wir:** {v['satz']}", '', 'Bewertung der Top 3 (App Store, mehr Stimmen aus DE oder US): ' + ', '.join(f'{n} {str(b).replace(".", ",")} bei {z} Stimmen' if z else f'{n} ohne Bewertungen' for n, b, z in v['top3']), '']
    for art, kopf in ARTEN:
        L = [s for s in v['schwaechen'] if s['was'] and s['art'] == art]
        if L: o += [f'**{kopf}**', ''] + [f"- {s['krit']}: {s['was']} Einordnung: {s['grund']} *({s['beleg']})*" for s in L] + ['']
    n = [s['krit'] for s in v['schwaechen'] if not s['was']]
    if n: o.append('- Nichts belegt: ' + ', '.join(n))
    li = lambda L, l='': [f"- {x['was']}{' [' + x['art'] + ']' if x.get('art') else ''} *({x['beleg']})*" for x in L] or [f'- {l or "nichts belegt"}']
    o += [f"**Vorteile des Marktführers** ({v['kern']})", ''] + li(v['m_plus'])
    for nr, k, nm in ((2, 'p2', v['silber']), (3, 'p3', v['bronze'])):
        o += ['', f"**Platz {nr}, {nm}** ({v[k]['kern']})", '', 'Vorteile:', ''] + li(v[k].get('plus', []), v[k].get('luecke')) + ['', 'Nachteile:', ''] + li(v[k].get('minus', []), v[k].get('luecke'))
    W = {'M': v['fuehrer'], 'P2': v['silber'], 'P3': v['bronze']}; c = lambda s: s.replace('|', '/')
    o += ['', '**Soll-Konzept: aus Nachteilen werden Stärken**', '', '| Nachteil | bei | Das machen wir | Unsere Stärke | Vorteil Nr. |', '|---|---|---|---|---|'] + [f"| {c(s['nachteil'])} | {', '.join(c(W[x]) for x in s['aus'])} | {c(s['antwort'])} | {c(s['staerke'])} | {s['v'] + 1} |" for s in v['soll']]
    o += ['', '**Hier nachziehen**', ''] + [f"- {x['was']} (von {x['von']})" for x in v['lernen']]
    if v['offen']: o += ['', '**Bewusst offen**', ''] + [f"- {x['was']}: {x['warum']}" for x in v['offen']]
    o += ['', '**Unsere Vorteile**', ''] + [f"{i}. **{x['titel']}** [{x['stand']}, {x['aufwand']}{', ' + x['fm'] if x['fm'] else ''}{', Ja nötig' if x['ja_noetig'] else ''}] {x['was']} Antwort auf: {x['gegen']}. Abnahme: {x['abnahme']}" for i, x in enumerate(v['vorteile'], 1)]
    o += ['', '**Übernehmen wir bewusst, trotz Kritik**', ''] + [f"- {u['was']}: {u['warum']}" for u in v['uebernehmen']]
    o += ['', '**Weglassen**', ''] + [f"- {w['was']}: {w['warum']}" for w in v['weglassen']] + ['']
open('design-elemente/VORTEILE.md', 'w').write('\n'.join(o))
print(len(V), len(al), dict(st))

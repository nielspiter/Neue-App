#!/usr/bin/env python3
"""Schreibt koordination/FUNKTION_STAND.md neu: je App Zweig, letzter Commit, Nachprüfung, Mac-Test, offene Punkte.
Quellen: Zweige claude/funktion-*, funktion-messung/<App>.json, funktion-messung/pruefung/<App>.md, mac.json, offen.json (von Hand pflegen).
Vorher: git fetch origin '+refs/heads/claude/funktion-*:refs/remotes/origin/claude/funktion-*'. Aufruf im Wurzelordner dieses Zweigs."""
import json, os, subprocess
K = 'koordination/'; Z = K + 'werkzeuge/funktion/'
g = lambda *a: subprocess.run(['git', *a], capture_output=True, text=True).stdout.strip()
names = json.load(open(K + 'leitstand/daten.json')); names = names.get('apps', names) if isinstance(names, dict) else names
name = {x['ordner'].split('/')[-1]: x.get('name', x.get('app', '')) for x in names if isinstance(x, dict) and x.get('ordner')}
mac = json.load(open(Z + 'mac.json')); offen = json.load(open(Z + 'offen.json'))
rows = []; n = [0, 0, 0]
for f in sorted(os.listdir(K + 'funktion-messung')):
    if not f.endswith('.json'): continue
    a = f[:-5]; d = json.load(open(K + 'funktion-messung/' + f))
    sha = g('rev-parse', '-q', '--verify', f'refs/remotes/origin/claude/funktion-{a.lower()}')
    auf = d.get('aufgaben', []); ich = [x['id'] for x in auf if x.get('braucht_inhaber')]
    p = K + f'funktion-messung/pruefung/{a}.md'; t = open(p).read() if os.path.exists(p) else ''
    pr = '–' if not t else 'nicht bestanden' if 'icht bestanden' in t[:400] and 'Nachkontrolle' not in t and '**Bestanden' not in t[:400] else 'bestanden'
    m = mac.get(a, {}); s = m.get('sha', '')
    mt = '–' if not m else ('grün' if m['ok'] else 'rot') + (' (letzter Stand)' if sha and s == sha else f' (älterer Stand {s[:9]})')
    if sha: n[0] += 1; n[1] += pr == 'bestanden'; n[2] += bool(m) and m['ok'] and s == sha
    rows.append(f"| {a}{' (' + name[a] + ')' if name.get(a) and name[a] != a else ''} | {'`' + sha[:9] + '`' if sha else 'kein Umbau'} | {pr} | {mt} | {offen.get(a, '')}{' · Ja des Inhabers: ' + ', '.join(ich) if ich else ''} |")
open(K + 'FUNKTION_STAND.md', 'w').write(open(Z + 'stand-kopf.md').read().replace('{n}', str(n[0])).replace('{p}', str(n[1])).replace('{m}', str(n[2])) + '\n'.join(rows) + '\n')
print(n)

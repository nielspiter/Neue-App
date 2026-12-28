import json,sys
K=['Ergebnis','Schnell am Ziel','Verwirrung','Funktionen','Design','Wiederkommen','Bezahlseite','Vertrauen']
L=json.load(open(sys.argv[1]));f=[]
for x in L:
    a=x.get('app')
    if [s['krit'] for s in x['schwaechen']]!=K:f.append((a,'Kriterien'))
    for s in x['schwaechen']:
        if s['was'] and not s.get('beleg'):f.append((a,'ohne Beleg',s['krit']))
        if s['was'] and len(s['was'].split())>32:f.append((a,'lang',s['krit']))
    if not 3<=len(x['vorteile'])<=5:f.append((a,'Vorteile',len(x['vorteile'])))
    for v in x['vorteile']:
        for k in('titel','krit','gegen','was','anregung','stand','aufwand','abnahme','fm','ja_noetig'):
            if k not in v:f.append((a,'fehlt',k))
        if v['stand'] not in('vorhanden','ausbauen','neu') or v['aufwand'] not in('klein','mittel','groß') or v['krit'] not in K:f.append((a,'Wert',v['titel']))
        if len(v['was'].split())>45:f.append((a,'lang',v['titel']))
    if not 2<=len(x['weglassen'])<=3 or not x['satz'] or not x['besser']:f.append((a,'weglassen/satz/besser'))
print(len(L),[x['app'] for x in L]);print('FEHLER' if f else 'OK',f)

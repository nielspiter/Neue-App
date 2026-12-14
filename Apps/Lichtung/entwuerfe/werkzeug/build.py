import json, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from gen_styles import STILE, REC
import gen_s12 as a, gen_s34 as b, gen_s567 as c

OUT = '/home/user/Neue-App/Apps/Lichtung/entwuerfe'
REPO = 'Apps/Lichtung/entwuerfe'
ZWEIG = 'claude/speicher-leitbild'
MFN = 'So macht es der Marktführer (Cleanup): '
W = dict(A=.25, B=.20, C=.15, D=.10, E=.20, F=.10)

# (slug, titel, [(fn, name, text, marke, (A,B,C,D,E,F))], aufbau a-f fuer Platz 1, gegenprobe)
SCREENS = [
 ('start', 'Lichtung (Start)', [
   (a.s1_mf, MFN + 'Speicherring mit Kacheln', 'Nachzeichnung: Speicherring oben, 2×2-Kacheln mit Zahl und Größe, großer runder Knopf „Smart-Clean starten“. Nur zum Vergleich, wird nie gebaut.', 'marktfuehrer', (84, 80, 45, 95, 20, 92)),
   (a.s1_rec, 'MB-Bilanz mit Maßstab und Ablauf-Stempeln', 'Große Megabyte-Zahl links, darunter der MB-Maßstab (Bereiche als Streifen nach Größe), dann die Reihe abgelaufener Screenshots mit Stempel, dann die übrigen Bereiche als Liniensätze mit Längenbalken.', 'empfehlung', (92, 88, 95, 80, 92, 85)),
   (a.s1_film, 'Bereiche als Filmstreifen', 'Jeder Bereich ist ein Filmstreifen mit echten Vorschaubildern, Megabyte rechts groß; Abgelaufenes oben mit Fettstift-Rahmen; dunkle Leiste unten führt direkt hinein.', '', (80, 78, 90, 75, 88, 78)),
   (a.s1_cols, 'Säulen nach Monat', 'Wie viel weg kann, als Säulen je Monat (Abgelaufenes rot obenauf); Knopf „November lichten“ oben rechts; darunter die drei ältesten Abläufe mit Stempel.', '', (72, 76, 90, 65, 84, 80)),
   (a.s1_next, 'Nächster Schritt zuerst', 'Ein einziger kräftiger Kasten „Als Nächstes“ mit Stempel-Stapel und Knopf, darunter die übrigen Bereiche als nummerierte Reihenfolge.', '', (88, 86, 90, 80, 76, 88)),
 ], dict(a='anders', b='anders', c='anders', d='anders', e='anders', f='gleich')),
 ('abgelaufen', 'Abgelaufen', [
   (a.s2_mf, MFN + 'Screenshot-Raster', 'Nachzeichnung: alle Screenshots im 3er-Raster, fast alle vorausgewählt, „Alle abwählen“, großer runder Löschknopf.', 'marktfuehrer', (70, 62, 35, 92, 20, 92)),
   (a.s2_rec, 'Liste nach Art mit Stempel', 'Gruppen Reisen/Pakete/Tickets mit Reitern oben; jede Zeile: Kästchen, Mini-Screenshot, Titel, Grund, Stempel „ABGELAUFEN 3.11.“, MB. Unsichere Erkennung gestrichelt „vermutlich“ und nicht vorausgewählt. Leiste unten mit Hinweis auf iOS-Rückfrage.', 'empfehlung', (92, 88, 96, 85, 88, 86)),
   (a.s2_time, 'Zeitachse nach Ablaufdatum', 'Senkrechte Zeitachse links mit großen Daten, Screenshots hängen an der Achse; Noch-Gültiges wird ausdrücklich nicht vorgeschlagen.', '', (78, 80, 92, 70, 86, 78)),
   (a.s2_board, 'Abflugtafel', 'Tabelle Datum · Was · Status wie an der Abflugtafel, auch „HEUTE“ und „GÜLTIG“ sichtbar; zwei eckige Knöpfe unten.', '', (84, 84, 94, 78, 84, 88)),
   (a.s2_single, 'Einzelprüfung mit Fundstelle', 'Ein Screenshot groß, erkanntes Datum markiert, „Warum?“ darunter, zwei große Knöpfe Behalten/Weg.', '', (76, 86, 96, 82, 78, 86)),
 ], dict(a='anders', b='anders', c='anders', d='anders', e='anders', f='gleich')),
 ('serie', 'Serie', [
   (b.s3_mf, MFN + 'Gruppe mit stummer Vorauswahl', 'Nachzeichnung: Gruppe als Schattenkarte, erstes Bild „Bestes“ ohne Grund, Rest mit roten Haken, runder Knopf „6 löschen“.', 'marktfuehrer', (78, 74, 40, 92, 20, 90)),
   (b.s3_rec, 'Bestes Bild mit Messwerten', 'Bestes Bild groß mit Stempel „SCHÄRFSTES · AUGEN OFFEN“, darunter Messbalken (Schärfe, Augen, Belichtung) gegen den Serien-Schnitt, dann der Rest als Streifen mit Kreuz und kurzem Grund.', 'empfehlung', (90, 86, 96, 82, 88, 84)),
   (b.s3_duel, 'Zweikampf A gegen B', 'Bildschirm geteilt: zwei Kandidaten übereinander, dazwischen die Vergleichstabelle und zwei Behalten-Knöpfe.', '', (74, 80, 92, 68, 84, 82)),
   (b.s3_rank, 'Rangliste mit Schnittlinie', 'Alle sieben Bilder als Rangliste nach Schärfe mit Balken; gestrichelte Linie „ab hier weg“; Löschknopf oben.', '', (82, 82, 94, 72, 80, 86)),
   (b.s3_sheet, 'Kontaktbogen mit Fettstift', 'Die Serie als echter Kontaktbogen: Kreis um das beste Bild, Kreuze über dem Rest, handschriftlicher Grund.', '', (78, 72, 88, 70, 94, 76)),
 ], dict(a='anders', b='anders', c='anders', d='gleich', e='anders', f='anders')),
 ('durchgang', 'Durchgang', [
   (b.s4_mf, MFN + 'Wischkarte mit Kreisknöpfen', 'Nachzeichnung: runde Karte mit Schatten in der Mitte, drei Kreisknöpfe darunter, Zähler oben.', 'marktfuehrer', (80, 78, 50, 95, 20, 92)),
   (b.s4_rec, 'Monat mit Ablaufband und Wischfeldern', 'Kopf mit „November · noch 112“ und Maßband-Fortschritt, Bild randlos mit Grund-Stempel, darunter zwei halbe Felder „← Weg“ / „Behalten →“, Weg-Stapel mit MB und „gesammelt löschen“.', 'empfehlung', (90, 86, 92, 84, 86, 86)),
   (b.s4_side, 'Warteschlange am Rand', 'Links ein Filmstreifen mit den nächsten Bildern, rechts das aktuelle Bild mit Grund, Knöpfe untereinander.', '', (78, 78, 88, 72, 82, 80)),
   (b.s4_grid, 'Seitenweise im Raster', '12 Bilder je Seite, antippen kreuzt an, unten „Weiter zu Seite 5“.', '', (80, 78, 86, 70, 78, 88)),
   (b.s4_piles, 'Zwei Stapel', 'Aktuelles Bild in der Mitte, darunter die zwei wachsenden Stapel Weg und Behalten mit Zählern.', '', (76, 80, 86, 80, 76, 82)),
 ], dict(a='anders', b='anders', c='anders', d='anders', e='gleich', f='anders')),
 ('bilanz', 'Bilanz nach dem Löschen', [
   (c.s5_mf, MFN + 'Haken und Glückwunsch', 'Nachzeichnung: großer grüner Haken, „2,4 GB freigegeben“ (obwohl noch in ‚Zuletzt gelöscht‘), Sterne-Bitte, runder Knopf.', 'marktfuehrer', (60, 84, 15, 92, 20, 95)),
   (c.s5_rec, 'Ehrliche Bilanz mit Weg dorthin', 'Große Zahl „1,9 GB gelöscht“, Maßstab „jetzt frei 12 MB / frei nach Leeren 1,9 GB“ (schraffiert), Weg in vier Kästen zu ‚Zuletzt gelöscht‘, November-Bilanz frei gegen dazu.', 'empfehlung', (92, 84, 98, 76, 88, 86)),
   (c.s5_receipt, 'Beleg mit Stempel', 'Bilanz als Kassenbeleg: Posten je Bereich, Summe, Stempel „GELÖSCHT 14.12.“, Fußnote zu den 30 Tagen.', '', (80, 80, 94, 72, 90, 86)),
   (c.s5_cols, 'Monatssäulen frei gegen dazu', 'Säulenpaare je Monat (gelöscht / neu dazu), November hervorgehoben, Hinweiskasten „Noch nicht frei“.', '', (78, 80, 94, 70, 80, 84)),
   (c.s5_before, 'Vorher – jetzt – nach Leeren', 'Drei senkrechte Speicher-Säulen zeigen, dass sich bis zum Leeren nichts ändert.', '', (74, 76, 98, 66, 82, 86)),
 ], dict(a='anders', b='anders', c='anders', d='anders', e='anders', f='gleich')),
 ('videos', 'Große Videos', [
   (c.s6_mf, MFN + 'Videokarten mit Komprimieren', 'Nachzeichnung: Schattenkarten je Video mit Größe, Länge, Knopf „Komprimieren“ und rundem Auswahlpunkt, großer Löschknopf.', 'marktfuehrer', (78, 76, 55, 94, 20, 90)),
   (c.s6_rec, 'Größenbalken am MB-Maßstab', 'Große Summe oben, dann jede Zeile mit Länge im Vorschaubild, Qualität, Datum und einem Balken am gemeinsamen MB-Maßstab; Hinweis zu iCloud-Videos.', 'empfehlung', (90, 86, 92, 84, 84, 86)),
   (c.s6_tree, 'Flächen nach Megabyte', 'Flächen-Diagramm: jedes Video so groß wie seine Datei, ausgewähltes umrandet, zwei Knöpfe unten.', '', (80, 72, 88, 62, 90, 72)),
   (c.s6_focus, 'Ein Video, Megabyte je Minute', 'Ein Video groß, darunter Säulen „MB je Minute“ und der Grund, Behalten/Weg nebeneinander.', '', (72, 82, 92, 74, 82, 80)),
   (c.s6_table, 'Tafel mit Sortierung', 'Kompakte Tabelle Größe · Länge · Video · Datum, Sortier-Schalter oben.', '', (82, 82, 88, 78, 76, 90)),
 ], dict(a='anders', b='gleich', c='anders', d='anders', e='anders', f='gleich')),
 ('ich', 'Ich + Bezahlseite', [
   (c.s7_mf, MFN + 'Bezahlseite mit Wochenabo', 'Nachzeichnung: blasses Schließen-Kreuz, Wochenabo mit „3 Tage gratis“ als BELIEBT hervorgehoben, Probezeit-Schalter, runder Knopf „Weiter“.', 'marktfuehrer', (66, 78, 10, 92, 20, 92)),
   (c.s7_rec, 'Bilanz, Gratis-Zähler, zwei ungleiche Angebote', 'Oben die eigene Bilanz (6,1 GB seit September), der Gratis-Zähler als Maßstab, dann Jahr (breit, empfohlen) und Einmalkauf (schmal) nebeneinander, Kündigungsweg klar, Einstellungen darunter.', 'empfehlung', (90, 84, 98, 82, 86, 88)),
   (c.s7_table, 'Gratis-oder-Voll-Tabelle', 'Vergleichstabelle zeigt: einziger Unterschied ist die Zahl der Löschungen; zwei Knöpfe für Jahr und Einmal.', '', (82, 84, 98, 78, 76, 90)),
   (c.s7_tickets, 'Zwei Abreiß-Karten', 'Angebote als Fahrkarten mit Abriss; Kennzahlen oben, Einstellungen unten.', '', (80, 80, 96, 74, 86, 84)),
   (c.s7_sheet, 'Einstellungen mit Blatt bei Limit', 'Ich-Seite ist ruhig; die Bezahlseite erscheint nur als halbes Blatt, wenn das Monatslimit erreicht ist, mit „Später“.', '', (78, 82, 96, 80, 74, 86)),
 ], dict(a='anders', b='anders', c='gleich', d='anders', e='anders', f='anders')),
]

def score(t):
    return round(sum(v * W[k] for k, v in zip('ABCDEF', t)))

def vars_css(st):
    return ';'.join(f'{k}:{v}' for k, v in st['vars'].items())

def main():
    os.makedirs(OUT + '/bilder', exist_ok=True)
    bild, bew, abst, renders = [], [], [], []
    for si, (slug, titel, vs, aufbau, *_) in enumerate(SCREENS):
        vlist, blist = [], []
        for n, (fn, name, text, marke, t) in enumerate(vs, 1):
            html = fn()
            img = f'bilder/{slug}-{n}.jpg'
            vlist.append(dict(name=name, text=text, html=html, marke=marke, bild_repo=f'{REPO}/{img}', zweig=ZWEIG))
            s = score(t)
            blist.append(dict(name=name.replace(MFN, ''), claude=s, teil=dict(zip('ABCDEF', t)), marke=marke))
            renders.append(dict(file=f'{OUT}/{img}', html=html, style=REC))
        best = max((x for x in blist if x['marke'] != 'marktfuehrer'), key=lambda x: x['claude'])
        mfs = [x for x in blist if x['marke'] == 'marktfuehrer'][0]
        assert best['claude'] > mfs['claude'], slug
        bild.append(dict(titel=titel, varianten=vlist))
        bew.append(dict(bildschirm=titel, platz1=best['name'], varianten=[{k: x[k] for k in ('name', 'claude', 'teil')} for x in blist]))
        abst.append(dict(bildschirm=titel, aufbau=aufbau, gegenprobe='Gegenprobe: … (Graustufen-Blindvergleich steht aus)'))
        assert sum(1 for v in aufbau.values() if v == 'anders') >= 3
    for i, st in enumerate(STILE):
        renders.append(dict(file=f'{OUT}/bilder/stile-{i+1}.jpg', html=SCREENS[0][2][1][0](), style=i))
    q = dict(
        id='speicher-entwuerfe', projekt='speicher', art='auswahl',
        frage='Lichtung (Speicher aufräumen): Welcher Grundstil und welche Variante je Bildschirm gefallen Ihnen? Oben den Stil wählen – alle Bildschirme färben sich sofort um.',
        warum='Fünf eigene Stilwelten aus der Welt der App (Kontaktbogen aus der Dunkelkammer, Aktenregistratur, Forst-Markierung, Abflugtafel, Waldlichtung im Mittagslicht). Je Bildschirm zeigt eine Variante, wie es der Marktführer Cleanup macht (nur zum Vergleich, wird nie gebaut), vier sind eigene mit anderem Aufbau. Bis zu Ihrer Antwort baue ich mit den Empfehlungen weiter.',
        stile=STILE, bildschirme=bild,
        optionen=['Die Empfehlungen passen', 'Ich wähle anders (bitte im Kommentar, z. B. „Stil Abflugtafel, Start 3, Serie 5“)', 'Ich schaue es mir später an'],
        empfehlung=0, prio=2, status='offen',
        quelle=f'{REPO} (Zweig {ZWEIG})',
        vorschau=[f'{REPO}/bilder/stile-{i+1}.jpg' for i in range(5)],
        zweig=ZWEIG, erstellt='2026-12-14T20:30:00Z', bewertung=bew,
        abstand=dict(
            sichtbar=dict(farbwelt='anders', schrift='anders', formen='anders', symbole='anders', startanordnung='anders', wortwahl='anders'),
            bildschirme=abst,
            markenzeichen=['Ablauf-Stempel-Reihe: abgelaufene Screenshots als Miniaturen mit schräg gedrucktem Stempel („ABGELAUFEN 3.11.“, „FRIST 30.11.“, „VORBEI 12.5.“)',
                           'MB-Maßstab: Megabyte als Lineal mit Teilstrichen, Bereiche als Streifen nach echter Größe (Start, Bilanz, Videos, Gratis-Zähler)'],
            gegenprobe_gesamt='Gegenprobe: … (zweites Modell / Graustufen steht aus)', ki_look='Agentur (Selbsteinschätzung, Gegenprobe steht aus)'),
        bewertung_datei=f'{REPO}/bewertung.md (Zweig {ZWEIG})')
    json.dump(q, open(OUT + '/lichtung-entwuerfe.json', 'w'), ensure_ascii=False, indent=1)
    json.dump([dict(r, css=vars_css(STILE[r['style']]), fonts=STILE[r['style']]['fonts']) for r in renders], open(os.path.dirname(__file__) + '/renders.json', 'w'), ensure_ascii=False)
    write_auswahl(q)
    write_bewertung(q)

def write_auswahl(q):
    st = STILE
    fonts = ''.join(s['fonts'] for s in st)
    btns = ''.join(f'<button data-i="{i}" style="font:600 13px system-ui;padding:8px 12px;border:1px solid #999;background:#fff;cursor:pointer;margin:0 6px 6px 0">{s["name"]}{" ★" if s["marke"]=="empfehlung" else ""}</button>' for i, s in enumerate(st))
    secs = ''
    for b_ in q['bildschirme']:
        cells = ''
        for v in b_['varianten']:
            lab = {'marktfuehrer': '<b style="color:#a00">Marktführer (nur Vergleich)</b>', 'empfehlung': '<b style="color:#060">★ Empfehlung</b>'}.get(v['marke'], '&nbsp;')
            cells += (f'<figure style="margin:0 14px 24px 0;width:176px;display:inline-block;vertical-align:top"><div style="width:176px;height:380px;overflow:hidden;outline:1px solid #bbb">'
                      f'<div style="transform:scale(.45);transform-origin:0 0">{v["html"]}</div></div>'
                      f'<figcaption style="font:12px/1.35 system-ui;margin-top:6px">{lab}<br>{v["name"]}</figcaption></figure>')
        secs += f'<section><h2 style="font:700 18px system-ui;margin:28px 0 10px">{b_["titel"]}</h2>{cells}</section>'
    js = ('const S=' + json.dumps([s['vars'] for s in st]) + ';function set(i){const r=document.getElementById("w");for(const[k,v]of Object.entries(S[i]))r.style.setProperty(k,v);'
          'document.querySelectorAll("button[data-i]").forEach(b=>b.style.background=b.dataset.i==i?"#222":"#fff");document.querySelectorAll("button[data-i]").forEach(b=>b.style.color=b.dataset.i==i?"#fff":"#000")}'
          'document.querySelectorAll("button[data-i]").forEach(b=>b.onclick=()=>set(+b.dataset.i));set(' + str(REC) + ')')
    info = ''.join(f'<p style="font:13px/1.4 system-ui;margin:4px 0"><b>{s["name"]}</b> – {s["hauptfarbe"]} auf {s["hintergrund"]} · {s["schrift"]}</p>' for s in st)
    html = (f'<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Lichtung – Entwürfe</title>{fonts}</head>'
            f'<body style="margin:0;background:#e9e9e9;color:#111"><div id="w" style="padding:16px"><h1 style="font:800 24px system-ui;margin:0 0 6px">Lichtung – Entwürfe</h1>'
            f'<p style="font:14px system-ui;margin:0 0 10px">Grundstil wählen (★ = Empfehlung). Alle Bildschirme färben sich um.</p>{btns}{info}{secs}</div><script>{js}</script></body></html>')
    open(OUT + '/auswahl.html', 'w').write(html)

def write_bewertung(q):
    L = ['# Lichtung – Bewertung der Entwürfe', '', 'Stand 14.12.2026. Punktzahl Claude (0–100) = A Hauptaufgabe 25 % + B Lesbarkeit 20 % + C Ehrlich 15 % + D vertrauter Ablauf 10 % + E Eigenständig inkl. kein KI-Look 20 % + F baubar 10 %.',
         'Marktführer-Varianten (Cleanup) sind nur zum Vergleich und können nicht Platz 1 werden. Prüfer-Wertung und Gegenprobe stehen noch aus.', '']
    for b_, ab in zip(q['bewertung'], q['abstand']['bildschirme']):
        L += [f'## {b_["bildschirm"]} – Platz 1: {b_["platz1"]}', '', '| Variante | A | B | C | D | E | F | Claude |', '|---|---|---|---|---|---|---|---|']
        for v in b_['varianten']:
            t = v['teil']
            L.append(f'| {v["name"]} | {t["A"]} | {t["B"]} | {t["C"]} | {t["D"]} | {t["E"]} | {t["F"]} | **{v["claude"]}** |')
        au = ab['aufbau']
        L += ['', 'Aufbau Platz 1 gegen Marktführer: ' + ' · '.join(f'{k} {au[k]}' for k in 'abcdef') + f' ({sum(v=="anders" for v in au.values())} von 6 anders)', '']
    L += ['## Abstand sichtbar (gesamt)', '', '| Punkt | Urteil |', '|---|---|'] + [f'| {k} | {v} |' for k, v in q['abstand']['sichtbar'].items()]
    L += ['', 'a Hauptelement · b Anordnung · c Diagrammart · d Knöpfe · e Gruppierung · f Bildschirm-Aufteilung', '', '## Markenzeichen (Start)', ''] + [f'- {m}' for m in q['abstand']['markenzeichen']]
    open(OUT + '/bewertung.md', 'w').write('\n'.join(L) + '\n')

if __name__ == '__main__':
    main()

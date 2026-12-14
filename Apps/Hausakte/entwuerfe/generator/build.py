import json, os, html as H
from s1 import *
from s2 import *

OUT = '/home/user/Neue-App/Apps/Hausakte/entwuerfe'
CZ = '/tmp/claude-0/s/031537369159/scratchpad/cz/koordination'
os.makedirs(OUT + '/bilder', exist_ok=True)

def fl(*fams):
    return '<link href="https://fonts.googleapis.com/css2?' + '&'.join('family=' + f for f in fams) + '&display=swap" rel="stylesheet">'

STILE = [
    {'name': 'Registratur',
     'inspiration': 'Hängeregistratur im Stahlschrank und Leitz-Ordnerrücken im Bürogeschäft: Rückenschild, Griffloch, farbige Reiter, Aktenzeichen.',
     'text': 'Wer Papiere ordnet, denkt in Ordnern und Reitern – deshalb sieht die Akte aus wie ein gut geführtes Regal: kühles Stahlgrau, Graphit, '
             'harte 2-px-Linien, Ordnerrücken mit Griffloch und schmale Versal-Titel wie auf Rückenschildern. Übernommen: Rückenschild, Griffloch, Reiterfarben, '
             'Aktenzeichen in Schreibmaschinen-Schrift. Eigen: kein Papier-Beige und keine Nostalgie, Zinnober nur für Reiter und Markierungen, Fristrot nur für Fristen. '
             'Gegenprobe durch ein zweites Modell steht aus.',
     'form': 'Ecken 3 px, Linien 2 px in Graphit statt Schatten, Flächen flach; Ordnerrücken senkrecht beschriftet, Reiter als 6-px-Farbkante, '
             'Aktenzeichen und Daten in Monospace, Titel schmal und groß in Versalien; bewusst ungleich: Frist groß, Ablage klein.',
     'fonts': fl('Big+Shoulders+Display:wght@600;800', 'Hanken+Grotesk:wght@400;600;700;800', 'JetBrains+Mono:wght@400;700'),
     'vars': {'--bg': '#E8EAED', '--card': '#FFFFFF', '--ink': '#1B1E24', '--sub': '#525966', '--line': '#1B1E24', '--hair': '#C9CED5',
              '--ac': '#1B1E24', '--onac': '#FFFFFF', '--ac2': '#E0562A', '--warn': '#C21F3A', '--ok': '#1E7A55', '--tint': '#FBE6DD',
              '--radius': '3px', '--rule': '2px', '--font': "'Hanken Grotesk', 'Trebuchet MS', sans-serif",
              '--font-head': "'Big Shoulders Display', 'Arial Narrow', sans-serif", '--font-num': "'JetBrains Mono', ui-monospace, monospace"},
     'marke': 'empfehlung'},
    {'name': 'Nachttresor',
     'inspiration': 'Bankschließfach und Dokumententresor: dunkler Stahl, Papierweiß im Licht, ein Lavendel-Siegel.',
     'text': 'Für die wichtigsten Papiere passt das Gefühl „sicher verwahrt“: dunkles Nachtblau-Schwarz, Papiere leuchten hell, Titel in einer ruhigen Zeitungs-Antiqua. '
             'Übernommen: die Ruhe und Strenge eines Tresorraums, Fächer mit Nummern. Eigen: kein Messing, kein Gold, keine Glas-Effekte – '
             'Lavendel als einzige Akzentfarbe, Knöpfe in Papierweiß. Gegenprobe steht aus.',
     'form': 'Ecken 10 px, Haarlinien 1 px, keine Schatten, viel Abstand; Zahlen in schmaler Monospace wie Fachnummern.',
     'fonts': fl('Newsreader:opsz,wght@6..72,500;6..72,700', 'Spline+Sans:wght@400;600;700', 'Fragment+Mono'),
     'vars': {'--bg': '#0F131B', '--card': '#181E2A', '--ink': '#ECEEF2', '--sub': '#9AA3B4', '--line': '#58627A', '--hair': '#283042',
              '--ac': '#E9E3D4', '--onac': '#0F131B', '--ac2': '#B9A4FF', '--warn': '#FF8A65', '--ok': '#7FD1A8', '--tint': '#232B3D',
              '--radius': '10px', '--rule': '1px', '--font': "'Spline Sans', sans-serif",
              '--font-head': "'Newsreader', Georgia, serif", '--font-num': "'Fragment Mono', ui-monospace, monospace"},
     'marke': ''},
    {'name': 'Hängeregister bunt',
     'inspiration': 'Bunte Hängemappen mit Kunststoff-Reitern im Schubfach eines Schreibtischs.',
     'text': 'Für Familien, die schnell die richtige Mappe greifen wollen: jede Mappe hat ihre kräftige Reiterfarbe, Titel in breiter Grotesk. '
             'Übernommen: farbige Reiter und Einschub-Etiketten. Eigen: Weiß mit Violett und Reitergelb statt Weiß-Türkis, breite Titelschrift Unbounded, '
             'keine runden Symbolkreise. Gegenprobe steht aus.',
     'form': 'Ecken 6 px, Linien 2 px schwarz, Reiter als Flächen in 4 Farben, große Titel, lockere Dichte.',
     'fonts': fl('Unbounded:wght@600;800', 'Kumbh+Sans:wght@400;600;700;800'),
     'vars': {'--bg': '#FFFFFF', '--card': '#F2F3F5', '--ink': '#15161A', '--sub': '#5B5F6A', '--line': '#15161A', '--hair': '#DCDFE4',
              '--ac': '#6A2BDB', '--onac': '#FFFFFF', '--ac2': '#FFB31A', '--warn': '#E63A1E', '--ok': '#109E63', '--tint': '#EFE7FD',
              '--radius': '6px', '--rule': '2px', '--font': "'Kumbh Sans', sans-serif",
              '--font-head': "'Unbounded', sans-serif", '--font-num': "'Kumbh Sans', sans-serif"},
     'marke': ''},
    {'name': 'Amtsvordruck',
     'inspiration': 'Behörden-Formular mit Kästchen, Pflichtfeld-Rot und mit Kugelschreiber eingetragenen Werten.',
     'text': 'Hausakte-Papiere sind meist Formulare – die App spricht ihre Sprache: dünne schwarze Linien, Feldnummern, Rot für Pflicht und Fristen, '
             'Kugelschreiberblau für erkannte Werte. Übernommen: Feldraster, Kästchen, Nummerierung. Eigen: flach und grafisch statt grau-bürokratisch, '
             'schmale Titelschrift. Gegenprobe steht aus.',
     'form': 'Ecken 0 px, Linien 1,5 px, Felder mit kleiner Nummer, Werte in Blau, keine Flächen außer dem Hauptknopf.',
     'fonts': fl('Reddit+Sans:wght@400;600;700;800', 'Reddit+Sans+Condensed:wght@700;800', 'Reddit+Mono:wght@400;700'),
     'vars': {'--bg': '#EEF1F3', '--card': '#FFFFFF', '--ink': '#10141A', '--sub': '#4F5865', '--line': '#10141A', '--hair': '#B9C1CB',
              '--ac': '#C8243C', '--onac': '#FFFFFF', '--ac2': '#2846B5', '--warn': '#C8243C', '--ok': '#1D7A4E', '--tint': '#E6ECF8',
              '--radius': '0px', '--rule': '1.5px', '--font': "'Reddit Sans', sans-serif",
              '--font-head': "'Reddit Sans Condensed', 'Arial Narrow', sans-serif", '--font-num': "'Reddit Mono', ui-monospace, monospace"},
     'marke': ''},
    {'name': 'Etikettendrucker',
     'inspiration': 'Beschriftungsgerät für Ordner: schwarze Schrift auf weißem Band, rotes Prägeband für das Wichtige.',
     'text': 'Ordnung heißt beschriften – deshalb sind Titel wie gedruckte Etiketten in Monospace-Versalien, alles andere ruhig und weiß. '
             'Übernommen: Bandstreifen, Versalien, Prägeband-Rot. Eigen: sehr gut lesbare Grundschrift Inclusive Sans für 60+, kaum Farbe, '
             'Rot nur für Fristen. Gegenprobe steht aus.',
     'form': 'Ecken 2 px, Linien 1 px, Titel als schwarze Etikettenstreifen, sehr viel Weiß, wenig Farbe.',
     'fonts': fl('Inclusive+Sans:wght@400', 'Sometype+Mono:wght@400;700'),
     'vars': {'--bg': '#F5F6F6', '--card': '#FFFFFF', '--ink': '#111111', '--sub': '#5E6266', '--line': '#111111', '--hair': '#D6D8DA',
              '--ac': '#111111', '--onac': '#FFFFFF', '--ac2': '#E5231B', '--warn': '#D4380D', '--ok': '#2F8F4E', '--tint': '#ECEDEE',
              '--radius': '2px', '--rule': '1px', '--font': "'Inclusive Sans', sans-serif",
              '--font-head': "'Sometype Mono', ui-monospace, monospace", '--font-num': "'Sometype Mono', ui-monospace, monospace"},
     'marke': ''},
]

MF = 'So macht es der Marktführer (CamScanner): '
W = {'A': 25, 'B': 20, 'C': 15, 'D': 10, 'E': 20, 'F': 10}
# (funktion, name, text, marke, punkte A-F)
SCREENS = [
    ('1 · Akte (Start)', [
        (akte_mf, MF + 'Liste „Zuletzt“', MF + 'Startseite als Liste der zuletzt gescannten Dokumente mit Vorschaubild, darüber Suchfeld und eine Reihe Werkzeug-Symbole in Farbkreisen, Werbezeile, runder Kamera-Knopf in der Mitte der Leiste.', 'marktfuehrer', '332514'),
        (akte_regal, 'Regal mit Fristenleiste', 'Statt einer Scan-Liste stehen oben die nächsten drei Fristen auf einem Zeitstrahl und darunter die sieben Mappen als Ordnerrücken mit Vollständigkeits-Check; Zuletzt-Abgelegtes ist nur noch klein.', 'empfehlung', '545454'),
        (akte_frist_gross, 'Eine Frist groß', 'Die nächste Frist füllt die obere Hälfte wie ein Merkzettel mit Textstelle und Erinnern-Knopf; Regal und Suche rücken nach unten.', '', '455444'),
        (akte_kartei, 'Karteikasten', 'Die Mappen liegen als Karteikarten mit versetzten Reitern untereinander, jede mit ihrem wichtigsten Satz; Fristen nur als schmale Laufleiste oben.', '', '444443'),
        (akte_plan, 'Aktenplan', 'Alles als nüchterne Aktenplan-Tabelle mit Nummer, Stand und Stückzahl je Mappe – wie ein Registraturplan, ohne Bilder.', '', '444435'),
    ]),
    ('2 · Scannen', [
        (scan_mf, MF + 'Kamera mit Modus-Leiste', MF + 'Vollbild-Kamera mit Modus-Leiste (Ausweis, Dokument, Buch, Tafel, Text), runder Auslöser in der Mitte, Vorschaubild mit Zahl links, „Fertig“ rechts.', 'marktfuehrer', '432514'),
        (scan_streifen, 'Kamera mit Seitenstreifen', 'Statt rundem Auslöser und Modus-Leiste: breiter beschrifteter Knopf, sichtbarer Seitenstreifen mit großem Zähler und der Satz „Alles bleibt auf diesem iPhone“ direkt unter dem Bild.', 'empfehlung', '554444'),
        (scan_reiter, 'Ziel-Mappe vorab', 'Oben wählt man die Mappe vorher als Reiter; der Auslöser ist eine hohe Leiste rechts für den Daumen.', '', '434343'),
        (scan_ausweis, 'Ausweis-Schablone', 'Für Ausweise eine Schablone mit Vorder- und Rückseite als Abhak-Schritte statt eines Modus in der Leiste.', '', '445344'),
        (scan_stapel, 'Stapel neben dem Bild', 'Die aufgenommenen Seiten liegen als Papierstapel rechts neben dem Kamerabild, die Seitenzahl steht groß darüber.', '', '444443'),
    ]),
    ('3 · Ablegen', [
        (ablegen_mf, MF + 'Filter und Speichern', MF + 'nach der Aufnahme eine große Seite mit Filterleiste (Original, Verbessert, Schwarzweiß, Graustufen) und Werkzeugreihe; Ablegen heißt nur „Speichern“ unter einem Datum-Namen.', 'marktfuehrer', '232514'),
        (ablegen_laufzettel, 'Laufzettel', 'Statt Filterleiste ein Laufzettel mit Art, Mappe, Person und Frist samt markierter Textstelle; ein Tipp auf „So ablegen“ bestätigt alles.', 'empfehlung', '555453'),
        (ablegen_regal, 'Ins Regal schieben', 'Der Vorschlag erscheint als hervorgehobener Ordnerrücken im Regal – man sieht, in welche Mappe das Papier wandert.', '', '444353'),
        (ablegen_fragen, 'Drei Ja-Fragen', 'Der Vorschlag als drei kurze Fragen untereinander, jede mit großen Antwortknöpfen einzeln korrigierbar.', '', '355445'),
        (ablegen_stempel, 'Stempel auf der Seite', 'Die Seite bleibt groß; der Vorschlag liegt als Stempel darauf und die Fundstelle der Frist ist direkt im Papier markiert.', '', '434353'),
    ]),
    ('4 · Dokument', [
        (dok_mf, MF + 'Seitenraster mit Werkzeugen', MF + 'Seiten als Raster, unten eine Werkzeugreihe (Teilen, PDF, Text erkennen gegen Aufpreis, Signieren, Mehr), Titel ist ein Datum.', 'marktfuehrer', '332514'),
        (dok_deckblatt, 'Deckblatt', 'Statt Werkzeugreihe ein Deckblatt: Aktenzeichen, Frist mit Textstelle, Seitenstreifen und erkannter Text oben, Teilen als ein breiter Knopf, KI-Auslesen nur als freiwilliger Zusatz.', 'empfehlung', '545453'),
        (dok_randnotiz, 'Seite mit Randnotiz', 'Die Seite steht groß in der Mitte, die Frist hängt als Randnotiz genau an der Fundstelle.', '', '445353'),
        (dok_text, 'Text zuerst', 'Der erkannte Text in großer Schrift ist die Hauptansicht (mit Vorlesen); die Seitenbilder sind nur klein oben.', '', '354344'),
        (dok_reiter, 'Vier Reiter', 'Vier Aktenreiter teilen Seiten, Text, Frist und Teilen; man sieht immer nur einen Teil.', '', '344444'),
    ]),
    ('5 · Fristen', [
        (frist_mf, MF + 'Ordner-Raster ohne Fristen', MF + 'keine Fristen-Ansicht; man sieht nur ein Ordner-Raster mit Sortierung nach Änderungsdatum und müsste Ablaufdaten selbst im Kalender eintragen.', 'marktfuehrer', '132414'),
        (frist_zeitstrahl, 'Senkrechter Zeitstrahl', 'Alle Fristen auf einem senkrechten Zeitstrahl mit sichtbaren Lücken, jede mit Textstelle und Erinnerungsdatum; nicht Erkanntes steht ehrlich darunter.', 'empfehlung', '545453'),
        (frist_monate, 'Monatsreiter', 'Monate als Reiter oben mit Zahl der Fristen; darunter nur die Fristen des gewählten Monats.', '', '344443'),
        (frist_dringend, 'Nach Dringlichkeit', 'Drei Gruppen „Bald“, „2027“, „Später“ – die dringenden in größerer Schrift, ohne Zeitachse.', '', '454535'),
        (frist_jahresband, 'Jahresband', 'Ein Band aus 12 Monatsfeldern zeigt, wo sich Fristen häufen; darunter die Reihe als Liste.', '', '444353'),
    ]),
    ('6 · Notfallmappe', [
        (not_mf, MF + 'PDF zusammenfügen', MF + 'Werkzeug „PDF zusammenfügen“: Dokumente einzeln im Raster ankreuzen, dann „Zusammenfügen“; kein Inhaltsverzeichnis, keine Vorlage für Angehörige.', 'marktfuehrer', '232514'),
        (not_inhalt, 'Mappen ankreuzen mit Inhaltsverzeichnis', 'Ganze Mappen statt einzelner Dokumente ankreuzen, das Inhaltsverzeichnis erscheint sofort als Papier-Vorschau, ein Knopf zum Teilen – drei Tipps.', 'empfehlung', '535454'),
        (not_fuerwen, 'Für wen?', 'Zuerst wählt man, für wen die Mappe ist (Familie, Hausarzt, Nachbarin); die passenden Mappen sind vorausgewählt.', '', '544344'),
        (not_deckblatt, 'Deckblatt groß', 'Die erste Seite der Notfallmappe steht groß oben, die Mappen sind darunter nur Schalter.', '', '445344'),
        (not_regal, 'Rücken einpacken', 'Oben das Regal, unten die Notfallmappe als Kiste: angetippte Ordnerrücken wandern hinein.', '', '434353'),
    ]),
    ('7 · Ich', [
        (ich_mf, MF + 'Konto und Wolke', MF + 'oben Anmelden/Registrieren und „Premium holen“, Wolken-Speicherbalken, Einstellungen als Liste mit Symbolen in Farbkreisen.', 'marktfuehrer', '331514'),
        (ich_haushalt, 'Haushaltsblatt', 'Statt Konto-Banner und Wolkenspeicher: die Personen des Haushalts als Namensschilder, Face-ID-Sperre, ehrlicher Preis und ein Datenschutz-Stempel „Nur auf diesem iPhone“.', 'empfehlung', '445454'),
        (ich_datenschutz, 'Datenschutz zuerst', 'Ein großer Kasten „Nichts verlässt dieses iPhone“ mit Speicherzahl steht ganz oben, Einstellungen darunter als schlichte Liste.', '', '445444'),
        (ich_klingel, 'Klingelschild', 'Die Personen stehen wie auf einem Klingelschild untereinander; der Rest ist eine kurze Liste.', '', '354344'),
        (ich_plan, 'Einstellungen als Aktenplan', 'Alle Einstellungen nummeriert wie ein Aktenplan (A1, A2 …), ohne Symbole.', '', '443435'),
    ]),
]

AUFBAU = {  # a Hauptelement, b Anordnung, c Diagrammart, d Hauptknöpfe, e Gruppierung, f Aufteilung
    '1 · Akte (Start)': ('anders', 'anders', 'anders', 'anders', 'anders', 'anders'),
    '2 · Scannen': ('anders', 'anders', 'gleich', 'anders', 'anders', 'gleich'),
    '3 · Ablegen': ('anders', 'anders', 'gleich', 'anders', 'anders', 'anders'),
    '4 · Dokument': ('anders', 'anders', 'gleich', 'anders', 'anders', 'anders'),
    '5 · Fristen': ('anders', 'anders', 'anders', 'gleich', 'anders', 'anders'),
    '6 · Notfallmappe': ('anders', 'anders', 'gleich', 'gleich', 'anders', 'anders'),
    '7 · Ich': ('anders', 'anders', 'anders', 'gleich', 'anders', 'gleich'),
}
AUFBAU_GRUND = {
    '1 · Akte (Start)': 'a Regal + Zeitstrahl statt Scan-Liste · b Fristen oben, Mappen Mitte, Zuletzt klein unten · c Zeitstrahl (Marktführer: keins) · d beschrifteter Scannen-Knopf in der Leiste statt rundem Kamera-Knopf · e nach Mappen statt nach Datum · f Mappen auf dem Start statt eigenem Dateien-Reiter',
    '2 · Scannen': 'a Seitenstreifen mit Zähler statt Modus-Leiste · b Bild oben, Datenschutz-Satz, Streifen, Knöpfe unten · c keine Diagramme (gleich) · d zwei breite beschriftete Knöpfe statt rundem Auslöser · e Seitenzahl und Hinweis statt Modi · f Kamera bleibt eigener Bildschirm (gleich)',
    '3 · Ablegen': 'a Laufzettel statt Filterleiste · b Vorschlag oben, Knopf unten · c keine Diagramme (gleich) · d ein breiter „So ablegen“-Knopf statt „Speichern“ oben rechts · e Art, Mappe, Person, Frist zusammen · f Filter und Ablage in einem Schritt (Marktführer: Speichern, später in Ordner verschieben)',
    '4 · Dokument': 'a Deckblatt statt Seitenraster · b Frist und Text vor den Seiten · c keine Diagramme (gleich) · d breiter Teilen-Knopf statt Werkzeugsymbolreihe · e Frist, Text, Seiten auf einen Blick · f erkannter Text ohne eigenen Bezahl-Bildschirm',
    '5 · Fristen': 'a Zeitstrahl statt Ordner-Raster · b zeitlich statt nach Änderung · c Zeitstrahl mit Lücken (Marktführer: keins) · d keine Hauptknöpfe in beiden (gleich) · e Frist + Textstelle + Erinnerung je Eintrag · f eigener Fristen-Bildschirm, den der Marktführer nicht hat',
    '6 · Notfallmappe': 'a Mappen-Liste + Inhaltsverzeichnis statt Dokument-Raster · b Auswahl oben, Vorschau, Knopf · c keine Diagramme (gleich) · d breiter Knopf unten in beiden (gleich) · e ganze Mappen statt Einzeldokumente · f Auswählen, Vorschau und Teilen auf einem Bildschirm',
    '7 · Ich': 'a Personen des Haushalts statt Konto-Banner · b Personen, Einstellungen, Datenschutz · c Datenschutz-Stempel statt Wolken-Speicherbalken · d Liste mit Pfeilen in beiden (gleich) · e Haushalt statt Konto/Premium · f gleiche Aufteilung (gleich)',
}

def summe(s):
    return round(sum(int(c) * w for c, w in zip(s, W.values())) / 5, 1)

bildschirme, bewertung, ab_bs = [], [], []
for titel, vs in SCREENS:
    varianten, bw = [], []
    for fn, name, text, marke, pts in vs:
        varianten.append({'name': name, 'text': text, 'html': fn(), 'marke': marke})
        e = {'name': name, **{k: int(c) for k, c in zip(W, pts)}, 'summe': summe(pts)}
        if marke == 'marktfuehrer':
            e['hinweis'] = 'Marktführer-Nachzeichnung, nie Platz 1'
        bw.append(e)
    eigene = [b for b, v in zip(bw, vs) if v[3] != 'marktfuehrer']
    best = max(eigene, key=lambda b: (b['summe'], b['A']))
    emp = [v[1] for v in vs if v[3] == 'empfehlung'][0]
    assert best['name'] == emp, (titel, best, emp)
    bildschirme.append({'titel': titel, 'varianten': varianten})
    bewertung.append({'bildschirm': titel, 'platz1': emp, 'bewerter': 'App-Chat (Claude); zweiter Bewerter steht aus', 'varianten': bw})
    a = AUFBAU[titel]
    ab_bs.append({'bildschirm': titel, 'aufbau': dict(zip('abcdef', a)), 'anders': f'{a.count("anders")} von 6',
                  'begruendung': AUFBAU_GRUND[titel], 'gegenprobe': 'steht aus (Graustufen-Vergleich durch zweites Modell)'})
    assert a.count('anders') >= 3

abstand = {
    'sichtbar': {'farbwelt': 'anders', 'schrift': 'anders', 'formen': 'anders', 'symbole': 'anders', 'startanordnung': 'anders', 'wortwahl': 'anders'},
    'sichtbar_begruendung': 'Farbwelt: Stahlgrau/Graphit mit Zinnober-Reitern statt Weiß-Türkis · Schrift: Big Shoulders + Hanken Grotesk + JetBrains Mono statt System-Grotesk · '
                            'Formen: 2-px-Linien, 3-px-Ecken, Ordnerrücken statt runder Flächen und runder Kamera-Knopf · Symbole: eigene Strich-Symbole ohne Farbkreise · '
                            'Startanordnung: Fristen-Zeitstrahl und Regal statt Zuletzt-Liste · Wortwahl: Akte, Mappe, Laufzettel, Frist statt Dokumente, Werkzeuge, Dateien.',
    'bildschirme': ab_bs,
    'markenzeichen': ['Fristen-Zeitstrahl „Nächste Fristen“ oben auf dem Start (3 Fristen mit Monatsachse, nächste in Fristrot)',
                      'Ordnerrücken-Regal der 7 Mappen mit Stückzahl, Griffloch und Vollständigkeits-Check („1 fehlt“, „Übergabeprotokoll fehlt“)'],
    'gegenprobe_gesamt': 'steht aus',
}

json.dump({'app': 'Hausakte', 'stand': '2026-12-14', 'stile': STILE, 'bildschirme': bildschirme, 'bewertung': bewertung, 'abstand': abstand},
          open(OUT + '/entwuerfe.json', 'w'), ensure_ascii=False, indent=1)

frage = {
    'id': 'scanner-entwuerfe', 'projekt': 'scanner', 'art': 'auswahl',
    'frage': 'Hausakte (Scanner für die wichtigen Papiere): Welcher Grundstil und welche Variante je Bildschirm gefallen Ihnen? Oben den Stil wählen – alle Bildschirme färben sich sofort um.',
    'warum': 'Fünf eigene Stilwelten aus der Welt der Ablage (Registratur, Nachttresor, Hängeregister bunt, Amtsvordruck, Etikettendrucker). Je Bildschirm zeigt eine Variante, '
             'wie es der Marktführer CamScanner macht (nur zum Vergleich, wird nie gebaut), vier sind eigene. Markenzeichen auf dem Start: Fristen-Zeitstrahl und Regal der Ordnerrücken '
             'mit Vollständigkeits-Check. Bis zu Ihrer Antwort wird mit den Empfehlungen weitergebaut.',
    'stile': STILE, 'bildschirme': bildschirme,
    'optionen': ['Die Empfehlungen passen (Stil Registratur, je Bildschirm Platz 1)', 'Ich wähle anders (bitte im Kommentar, z. B. „Stil Nachttresor, Akte 3, Fristen 4“)',
                 'Ich schaue es mir später an'],
    'empfehlung': 0, 'prio': 2, 'status': 'offen',
    'quelle': 'Apps/Hausakte/entwuerfe (Zweig claude/scanner-leitbild)',
    'vorschau': [f'Apps/Hausakte/entwuerfe/bilder/stil{i}.jpg' for i in range(1, 6)],
    'zweig': 'claude/scanner-leitbild', 'erstellt': '2026-12-14',
    'bewertung': bewertung, 'abstand': abstand,
    'bewertung_datei': 'Apps/Hausakte/entwuerfe/bewertung.md (Zweig claude/scanner-leitbild)',
}
os.makedirs(CZ + '/projektseite/fragen', exist_ok=True)
json.dump(frage, open(CZ + '/projektseite/fragen/scanner-entwuerfe.json', 'w'), ensure_ascii=False, indent=1)

# ---------- auswahl.html ----------
def esc(s): return H.escape(s, quote=True)
fonts = ''.join(s['fonts'] for s in STILE)
stiljs = json.dumps([s['vars'] for s in STILE], ensure_ascii=False)
root = ';'.join(f'{k}:{v}' for k, v in STILE[0]['vars'].items())
knoepfe = ''.join(f'<button data-i="{i}" class="{"on" if i == 0 else ""}"><b>{esc(s["name"])}</b>{" · Empfehlung" if s["marke"] else ""}'
                  f'<small>{esc(s["inspiration"])}</small></button>' for i, s in enumerate(STILE))
sek = ''
for b in bildschirme:
    sek += f'<section><h2>{esc(b["titel"])}</h2><div class="reihe">'
    for i, v in enumerate(b['varianten'], 1):
        m = {'marktfuehrer': '<span class="mk mf">So macht es der Marktführer</span>', 'empfehlung': '<span class="mk em">Empfehlung</span>'}.get(v['marke'], '')
        nm = v['name'].replace(MF, '')
        sek += f'<figure><div class="fr">{v["html"]}</div><figcaption>{m}<b>{i} · {esc(nm)}</b>{esc(v["text"])}</figcaption></figure>'
    sek += '</div></section>'
page = f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Hausakte Entwürfe</title>{fonts}
<style>:root{{{root}}}
body{{margin:0;background:#DCDDE0;color:#16181C;font-family:'Hanken Grotesk',system-ui,sans-serif}}
header{{padding:20px 16px 8px;max-width:1200px;margin:0 auto}}h1{{margin:0 0 4px;font-size:28px}}
.st{{display:flex;flex-wrap:wrap;gap:8px;margin:12px 0}}.st button{{flex:1 1 200px;text-align:left;border:2px solid #16181C;background:#fff;padding:10px 12px;cursor:pointer;font:inherit}}
.st button.on{{background:#16181C;color:#fff}}.st small{{display:block;font-size:12px;opacity:.8;margin-top:3px}}
.hinweis{{font-size:14px;line-height:1.5;max-width:900px}}
section{{max-width:1200px;margin:0 auto;padding:10px 16px 24px}}h2{{font-size:20px;border-bottom:2px solid #16181C;padding-bottom:4px}}
.reihe{{display:flex;gap:16px;overflow-x:auto;padding-bottom:8px}}figure{{margin:0;width:215px;flex:none}}
.fr{{width:215px;height:465px;overflow:hidden;outline:1px solid #9a9da3}}.fr>div{{transform:scale(.55);transform-origin:0 0}}
figcaption{{font-size:12.5px;line-height:1.4;padding-top:8px}}figcaption b{{display:block;font-size:14px;margin-bottom:3px}}
.mk{{display:inline-block;font-size:11px;font-weight:800;padding:2px 6px;margin-bottom:4px;text-transform:uppercase;letter-spacing:.04em}}
.mf{{background:#fff;border:1px dashed #16181C}}.em{{background:#16181C;color:#fff}}</style></head><body>
<header><h1>Hausakte · Entwürfe</h1><div class="hinweis">Grunddesign wählen – alle Bildschirme färben sich sofort um:</div>
<div class="st">{knoepfe}</div>
<p class="hinweis"><b>„So macht es der Marktführer“</b> zeigt nachgezeichnet, wie CamScanner den Bildschirm aufbaut – nur zum Vergleich, wird nie gebaut (eigene Farben, keine Logos).
<b>„Empfehlung“</b> ist Platz 1 der Bewertung (A–F) und klar anders als der Marktführer. Alle Namen und Papiere sind erfunden (Familie Berger).</p></header>
{sek}
<script>var S={stiljs};document.querySelectorAll('.st button').forEach(function(b){{b.onclick=function(){{var v=S[+b.dataset.i];
for(var k in v)document.documentElement.style.setProperty(k,v[k]);document.querySelectorAll('.st button').forEach(function(x){{x.classList.toggle('on',x===b)}});}};}});</script>
</body></html>'''
open(OUT + '/auswahl.html', 'w').write(page)

# Einzelseiten fuer Bilder
for i, s in enumerate(STILE, 1):
    rv = ';'.join(f'{k}:{v}' for k, v in s['vars'].items())
    open(f'/tmp/claude-0/s/031537369159/scratchpad/hausakte/stil{i}.html', 'w').write(
        f'<!doctype html><html><head><meta charset="utf-8">{s["fonts"]}<style>:root{{{rv}}}body{{margin:0}}</style></head><body>{bildschirme[0]["varianten"][1]["html"]}</body></html>')
for bi, b in enumerate(bildschirme, 1):
    rv = ';'.join(f'{k}:{v}' for k, v in STILE[0]['vars'].items())
    open(f'/tmp/claude-0/s/031537369159/scratchpad/hausakte/screen{bi}.html', 'w').write(
        f'<!doctype html><html><head><meta charset="utf-8">{STILE[0]["fonts"]}<style>:root{{{rv}}}body{{margin:0;display:flex;gap:10px;background:#888}}</style></head><body>'
        + ''.join(v['html'] for v in b['varianten']) + '</body></html>')

# ---------- bewertung.md ----------
md = ['# Hausakte: Bewertung A–F und Abstand zum Marktführer (CamScanner)', '',
      'Stand 14.12.2026 · Entwürfe `entwuerfe/entwuerfe.json`, Ansicht `entwuerfe/auswahl.html` · Grundstil-Empfehlung: **Registratur**.',
      'Kriterien (koordination/SOLL.md, Nachträge 17:00/17:15/17:30): A Hauptaufgabe schnell 25 · B gut lesbar 20 · C ehrlich 15 · D vertrauter Ablauf 10 · '
      'E eigenständig, kein KI-Look 20 · F gut baubar (8 Sprachen, große Schrift) 10. Summe = Σ Punkte × Gewicht / 5 (höchstens 100).',
      'Bewerter: App-Chat (Claude). Zweiter Bewerter ohne Vorwissen und Graustufen-Gegenprobe **stehen aus**. Die Marktführer-Nachzeichnung kann nie Platz 1 werden.', '']
for t, b, a in zip([s[0] for s in SCREENS], bewertung, ab_bs):
    md += [f'## {t}', '', '| Var. | Name | A | B | C | D | E | F | Summe |', '|---|---|---|---|---|---|---|---|---|']
    for i, v in enumerate(b['varianten'], 1):
        n = v['name'].replace(MF, '')
        if v.get('hinweis'): n += ' (Marktführer, nie Platz 1)'
        if n == b['platz1']: n = f'**{n} – Platz 1**'
        md.append(f'| {i} | {n} | ' + ' | '.join(str(v[k]) for k in W) + f' | {v["summe"]} |')
    md += ['', f'Aufbau-Abstand Platz 1: ' + ', '.join(f'{k} {x}' for k, x in a['aufbau'].items()) + f' → **{a["anders"]} anders** (nötig 3).',
           a['begruendung'] + '.', '']
md += ['## Sichtbarer Abstand (Grundstil Registratur gegen CamScanner)', '', '| Punkt | gleich/anders |', '|---|---|']
md += [f'| {k} | {v} |' for k, v in abstand['sichtbar'].items()]
md += ['', '6 von 6 anders (nötig 4). ' + abstand['sichtbar_begruendung'], '', '## Markenzeichen auf dem Start', '']
md += [f'- {m}' for m in abstand['markenzeichen']]
md += ['', '## Offen', '', '- Zweiter Bewerter ohne Vorwissen (Mittelwert) und Graustufen-Gegenprobe „dieselbe App / Kopie / klar andere App“.',
       '- Gegenprobe der 5 Grundstile auf „generisch / KI-typisch“ und Ähnlichkeit zum Stilregister.', '']
open(OUT + '/bewertung.md', 'w').write('\n'.join(md))

for b in bildschirme:
    for v in b['varianten']:
        print(f'{len(v["html"].encode()):6d}  {b["titel"][:12]:12s} {v["name"][:50]}')

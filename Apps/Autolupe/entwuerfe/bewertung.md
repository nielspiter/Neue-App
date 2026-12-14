# Autolupe – Bewertung der Entwürfe (14.12.2026)

Regeln: SOLL.md §8/§9, Koordination Nachträge 15:40–18:35. Gewichte A25 B20 C15 D10 E20 F10; Summe auf 100 (alle Kriterien 5 = 100).
Bewerter 1: App-Chat (Claude, kennt die Entwürfe). Bewerter 2: blinder Prüfer ohne Vorwissen – eigener `claude -p`-Lauf (frischer Kontext,
nur Lese-Werkzeug), sah nur die 35 Bilder mit gemischten Buchstaben je Bildschirm (ohne Namen, ohne Marke „Marktführer“/„Empfehlung“),
die 7 Graustufen-Gegenüberstellungen (A = Platz 1, B = Marktführer, ohne Namen) und die Stil-Übersicht ohne Stern.
Zuordnung Buchstabe → Nr.: pruefer_zuordnung.json; Rohantwort: pruefer_runde*_roh.txt; Werte: pruefer.json. Gezählt wird der Mittelwert.
Sperren vor der Punktwertung: Marktführer-Nachzeichnung nie Platz 1; A im Mittel < 4; KI-Look laut Prüfer; Gegenprobe ≠ „klar andere App“.

Prüfer-Art: blinder Unter-Agent ohne Vorwissen (eigener `claude -p`-Lauf, nur Lese-Werkzeug); Runde 1: alle 35 Varianten + 7 Graustufen + Stile; Runde 2 (frischer Prüfer): Bildschirme 4, 6, 7 nach Verbesserung; Runde 3/4 (frische Prüfer): nur Grundstile mit Bildvergleich zu Wegbuch

## Übersicht Platz 1

| Bildschirm | Platz 1 | Claude | Prüfer | Mittel | Abstand sichtbar / Aufbau | Gegenprobe (Graustufen) | KI-Look (Prüfer) |
|---|---|---|---|---|---|---|---|
| 1 Garage (Start) | Nr. 2 Prüfakte mit Draufsicht | 92.0 | 84.0 | **88.0** | 6/6 / 6/6 | klar andere App | Agentur |
| 2 Rundgang (Foto-Station) | Nr. 2 Sucher mit Lagekarte | 92.0 | 90.0 | **91.0** | 6/6 / 4/6 | klar andere App | Agentur |
| 3 Prüfbericht | Nr. 2 Urteil zuerst | 92.0 | 84.0 | **88.0** | 6/6 / 5/6 | klar andere App | Agentur |
| 4 Menüleiste (auf „Checklisten“) | Nr. 2 Beschrifteter Knopf über der Leiste | 92.0 | 81.0 | **86.5** | 6/6 / 4/6 | klar andere App | Agentur |
| 5 Berichte / Vergleich | Nr. 2 Gegenüberstellung | 92.0 | 84.0 | **88.0** | 6/6 / 6/6 | klar andere App | Agentur |
| 6 Fahrgestellnummer (Ergebnis) | Nr. 2 Entschlüsselt mit Abgleich | 92.0 | 77.0 | **84.5** | 6/6 / 5/6 | klar andere App | Agentur |
| 7 Profil | Nr. 2 Kein Konto – alles auf dem iPhone | 87.0 | 77.0 | **82.0** | 6/6 / 4/6 | klar andere App | Agentur |

## 1 Garage (Start)

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel | KI-Look (Prüfer) |
|---|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (carVertical) | marktfuehrer | 3 4 3 5 1 4 = 62.0 | 2 4 2 5 1 4 = 54.0 | **58.0** (Nachzeichnung, wird nie gebaut) | KI-Standard |
| 2 | Prüfakte mit Draufsicht | empfehlung | 5 4 5 4 5 4 = 92.0 | 5 3 5 4 5 2 = 84.0 | **88.0** | Agentur |
| 3 | Werkstattauftrag | – | 3 5 4 4 4 3 = 77.0 | 4 4 4 4 4 3 = 78.0 | **77.5** (gesperrt: A im Mittel 3.5 (< 4)) | Agentur |
| 4 | Prüf-Zeitleiste | – | 3 4 4 4 3 3 = 69.0 | 4 4 3 3 4 4 = 75.0 | **72.0** (gesperrt: A im Mittel 3.5 (< 4)) | Agentur |
| 5 | Draufsicht groß | – | 4 4 4 3 4 4 = 78.0 | 4 4 3 3 5 3 = 77.0 | **77.5** | Agentur |

**Platz 1: Nr. 2 „Prüfakte mit Draufsicht“.** Höchstes Mittel ohne Marktführer/gesperrte: Nr. 2 (88.0) – stimmt überein.
Abstand zum Marktführer: sichtbar 6/6 anders, Aufbau 6/6 anders (a anders, b anders, c anders, d anders, e anders, f anders).
Gegenprobe (Graustufen, ohne Namen, Runde 1): **klar andere App** – Links ist das Hauptelement ein Fahrzeug-Schema mit Befundliste und Fortschrittsleiste, rechts ein Eingabefeld mit Symbol-Liste in einer Schattenkarte. Auch Menüleiste (5 Tabs mit Mittelknopf vs. 3 Tabs) und Typografie unterscheiden sich.
Beste laut Prüfer: Nr. 2 (= Platz 1). Vorschlag des Prüfers: Die Legende zur Fahrgestellnummer hinter einen Tipp legen und die gewonnene Fläche für größere Befundzeilen nutzen. Die 400–700 € ausdrücklich als 'geschätzt' kennzeichnen.

## 2 Rundgang (Foto-Station)

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel | KI-Look (Prüfer) |
|---|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (carVertical) | marktfuehrer | 4 4 3 5 1 4 = 67.0 | 4 4 3 5 1 5 = 69.0 | **68.0** (Nachzeichnung, wird nie gebaut) | KI-Standard |
| 2 | Sucher mit Lagekarte | empfehlung | 5 4 5 4 5 4 = 92.0 | 5 4 5 4 5 3 = 90.0 | **91.0** | Agentur |
| 3 | Prüfpunkte je Station | – | 3 5 4 4 4 3 = 77.0 | 4 5 4 4 4 4 = 84.0 | **80.5** (gesperrt: A im Mittel 3.5 (< 4)) | Agentur |
| 4 | Rundweg ums Auto | – | 4 3 4 4 4 3 = 74.0 | 3 3 3 3 4 3 = 64.0 | **69.0** (gesperrt: A im Mittel 3.5 (< 4)) | Agentur |
| 5 | Vollbild-Sucher | – | 4 4 3 4 3 3 = 71.0 | 5 4 3 5 4 4 = 84.0 | **77.5** | Agentur |

**Platz 1: Nr. 2 „Sucher mit Lagekarte“.** Höchstes Mittel ohne Marktführer/gesperrte: Nr. 2 (91.0) – stimmt überein.
Abstand zum Marktführer: sichtbar 6/6 anders, Aufbau 4/6 anders (a anders, b anders, c anders, d gleich, e anders, f gleich).
Gegenprobe (Graustufen, ohne Namen, Runde 1): **klar andere App** – Gleich ist nur die gestrichelte Kotflügel-Schablone im dunklen Feld. Links gibt es einen Sucher im Vollbild mit Stationskarte, Segmentleiste, Prüfpunkten und rundem Auslöser, rechts einen Schritt-Assistenten mit Fortschrittsbalken, Hinweiskarte und breitem Knopf.
Beste laut Prüfer: Nr. 2 (= Platz 1). Vorschlag des Prüfers: Die Liste 'Worauf achten' auf mindestens 17 pt vergrößern und 'Foto 1 von bis zu 4' durch eine klare Angabe wie '1 von 4 Fotos' ersetzen. Den Auslöser auf großen Displays näher an den Daumen rücken.

## 3 Prüfbericht

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel | KI-Look (Prüfer) |
|---|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (carVertical) | marktfuehrer | 3 4 3 4 1 4 = 60.0 | 3 4 2 5 1 4 = 59.0 | **59.5** (Nachzeichnung, wird nie gebaut) | KI-Standard |
| 2 | Urteil zuerst | empfehlung | 5 4 5 4 5 4 = 92.0 | 5 3 5 3 5 3 = 84.0 | **88.0** | Agentur |
| 3 | Prüfprotokoll-Tabelle | – | 4 5 5 4 4 3 = 85.0 | 3 3 4 3 4 2 = 65.0 | **75.0** (gesperrt: A im Mittel 3.5 (< 4)) | Agentur |
| 4 | Schadenkarte zuerst | – | 4 4 4 4 4 4 = 80.0 | 4 4 4 4 5 3 = 82.0 | **81.0** | Agentur |
| 5 | Verhandlungszettel | – | 5 3 4 3 4 3 = 77.0 | 5 4 4 4 5 4 = 89.0 | **83.0** | Agentur |

**Platz 1: Nr. 2 „Urteil zuerst“.** Höchstes Mittel ohne Marktführer/gesperrte: Nr. 2 (88.0) – stimmt überein.
Abstand zum Marktführer: sichtbar 6/6 anders, Aufbau 5/6 anders (a anders, b anders, c anders, d anders, e anders, f gleich).
Gegenprobe (Graustufen, ohne Namen, Runde 1): **klar andere App** – Links stehen ein Urteils-Satz, Balken für Spanne, Reifen und Kilometer sowie Befunde mit Preisen. Rechts gibt es ein Liniendiagramm in einer Karte und gestapelte Kartenzeilen mit Symbolkreisen und Pfeilen.
Beste laut Prüfer: Nr. 2 (= Platz 1). Vorschlag des Prüfers: Reifen- und Kilometer-Balken einklappbar machen, damit die Befunde mit größerer Mindestschrift oben bleiben. Den Hinweis 'Einschätzung, kein Gutachten' direkt an die Verhandlungsspanne setzen.

## 4 Menüleiste (auf „Checklisten“)

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel | KI-Look (Prüfer) |
|---|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (carVertical) | marktfuehrer | 3 4 4 5 1 5 = 67.0 | 1 3 2 4 1 4 = 43.0 | **55.0** (Nachzeichnung, wird nie gebaut) | KI-Standard |
| 2 | Beschrifteter Knopf über der Leiste | empfehlung | 5 4 5 4 5 4 = 92.0 | 4 4 5 4 4 3 = 81.0 | **86.5** | Agentur |
| 3 | Startband | – | 4 4 5 4 4 4 = 83.0 | 5 4 4 3 4 4 = 83.0 | **83.0** | Agentur |
| 4 | Nur Wörter | – | 3 3 3 4 3 3 = 62.0 | 3 3 4 2 4 2 = 63.0 | **62.5** (gesperrt: A im Mittel 3.0 (< 4)) | Agentur |
| 5 | Startblock mit Zahl | – | 4 3 4 4 4 3 = 74.0 | 4 4 4 3 4 3 = 76.0 | **75.0** | Agentur |

**Platz 1: Nr. 2 „Beschrifteter Knopf über der Leiste“.** Höchstes Mittel ohne Marktführer/gesperrte: Nr. 2 (86.5) – stimmt überein.
Abstand zum Marktführer: sichtbar 6/6 anders, Aufbau 4/6 anders (a anders, b gleich, c gleich, d anders, e anders, f anders).
Gegenprobe (Graustufen, ohne Namen, Runde 2): **klar andere App** – A hat eine Abhak-Liste mit Reitern, Fortschrittssegmenten, eckigen Rahmen, schmaler Großbuchstaben-Überschrift und 5 Reitern mit mittigem Startknopf. B ist eine einfache FAQ-Liste mit abgerundeter Karte und 3 Reitern (Start, Meine Berichte, Konto); auch Aufbau und Hauptelement sind anders.
Beste laut Prüfer: Nr. 2 (= Platz 1). Vorschlag des Prüfers: Der mittige Knopf 'Besichtigung starten' ist schon auf Deutsch randvoll und bricht in Sprachen mit langen Wörtern. Besser: ein festes Symbol mit kurzem Wort ('Start') oder ein breiterer Knopf, dessen Schrift bei großer Systemschrift schrumpfen darf; dazu den aktiven Reiter deutlicher markieren als nur mit der dünnen roten Linie.
Runde 1 (Prüfer A; bei FIN und Profil vor der Verbesserung) zum Vergleich: Nr. 1 = 49.0, Nr. 2 = 79.0, Nr. 3 = 85.0, Nr. 4 = 59.0, Nr. 5 = 72.0.

## 5 Berichte / Vergleich

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel | KI-Look (Prüfer) |
|---|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (carVertical) | marktfuehrer | 3 4 3 5 1 4 = 62.0 | 2 4 2 5 1 5 = 56.0 | **59.0** (Nachzeichnung, wird nie gebaut) | KI-Standard |
| 2 | Gegenüberstellung | empfehlung | 5 4 5 4 5 4 = 92.0 | 5 3 5 4 5 2 = 84.0 | **88.0** | Agentur |
| 3 | Ankreuzen und vergleichen | – | 4 4 4 4 4 3 = 78.0 | 4 4 3 5 3 5 = 77.0 | **77.5** | Agentur |
| 4 | Rangliste nach Kosten | – | 4 4 4 4 4 4 = 80.0 | 4 4 3 4 4 4 = 77.0 | **78.5** | Agentur |
| 5 | Karteireiter | – | 3 4 3 3 4 3 = 68.0 | 3 4 3 4 4 3 = 70.0 | **69.0** (gesperrt: A im Mittel 3.0 (< 4)) | Agentur |

**Platz 1: Nr. 2 „Gegenüberstellung“.** Höchstes Mittel ohne Marktführer/gesperrte: Nr. 2 (88.0) – stimmt überein.
Abstand zum Marktführer: sichtbar 6/6 anders, Aufbau 6/6 anders (a anders, b anders, c anders, d anders, e anders, f anders).
Gegenprobe (Graustufen, ohne Namen, Runde 1): **klar andere App** – Links ein Vergleich in drei Spalten mit Fahrzeug-Schemata und Werttabelle, rechts eine einfache Kartenliste mit Fahrgestellnummer und 'Bericht ansehen'. Gruppierung und Hauptelement sind grundverschieden.
Beste laut Prüfer: Nr. 2 (= Platz 1). Vorschlag des Prüfers: Bei kleinen iPhones und großer Schrift auf zwei Spalten plus seitliches Wischen umschalten, statt drei Spalten zu quetschen. Die Zeile 'Realistisch €' als Schätzung mit Begründung kennzeichnen.

## 6 Fahrgestellnummer (Ergebnis)

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel | KI-Look (Prüfer) |
|---|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (carVertical) | marktfuehrer | 3 4 2 5 1 3 = 57.0 | 2 4 2 4 1 4 = 52.0 | **54.5** (Nachzeichnung, wird nie gebaut) | KI-Standard |
| 2 | Entschlüsselt mit Abgleich | empfehlung | 5 4 5 4 5 4 = 92.0 | 4 3 5 4 4 3 = 77.0 | **84.5** | Agentur |
| 3 | Stellen-Tabelle | – | 3 5 4 4 4 4 = 79.0 | 4 4 4 3 4 2 = 74.0 | **76.5** (gesperrt: A im Mittel 3.5 (< 4)) | Agentur |
| 4 | Typenschild | – | 3 4 4 4 4 3 = 73.0 | 5 4 4 4 5 4 = 89.0 | **81.0** | Agentur |
| 5 | Ein Satz | – | 4 3 4 3 4 4 = 74.0 | 5 4 4 4 4 3 = 83.0 | **78.5** | Agentur |

**Platz 1: Nr. 2 „Entschlüsselt mit Abgleich“.** Höchstes Mittel ohne Marktführer/gesperrte: Nr. 2 (84.5) – stimmt überein.
Abstand zum Marktführer: sichtbar 6/6 anders, Aufbau 5/6 anders (a anders, b anders, c anders, d anders, e anders, f gleich).
Gegenprobe (Graustufen, ohne Namen, Runde 2): **klar andere App** – A entschlüsselt die Nummer in Einzelzeichen-Kästchen, gleicht sie mit dem Inserat ab und führt mit einem großen Knopf direkt zum Rundgang. B ist ein Bezahlschranken-Teaser mit Schloss-Symbolen, schwebender Fahrzeugkarte und 'Bericht holen'. Hauptelement, Handlungsziel und Menüleiste unterscheiden sich.
Beste laut Prüfer: Nr. 2 (= Platz 1). Vorschlag des Prüfers: Der Inhalt ist sehr dicht, und die kleinen grauen Texte ('Inserat: VW', die Hinweise unter KBA) sind draußen in der Sonne kaum lesbar. Gegenprobe und KBA-Rückrufe als aufklappbare Zeile hinter die Abgleichstabelle legen und die Nebentexte auf mindestens 13 pt mit stärkerem Kontrast setzen.
Runde 1 (Prüfer A; bei FIN und Profil vor der Verbesserung) zum Vergleich: Nr. 1 = 56.0, Nr. 2 = 79.0, Nr. 3 = 78.0, Nr. 4 = 84.0, Nr. 5 = 96.0.

## 7 Profil

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel | KI-Look (Prüfer) |
|---|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (carVertical) | marktfuehrer | 3 4 3 5 1 3 = 60.0 | 2 4 1 4 1 4 = 49.0 | **54.5** (Nachzeichnung, wird nie gebaut) | KI-Standard |
| 2 | Kein Konto – alles auf dem iPhone | empfehlung | 4 4 5 4 5 4 = 87.0 | 4 3 5 4 4 3 = 77.0 | **82.0** | Agentur |
| 3 | Gruppen | – | 4 4 4 4 3 3 = 74.0 | 4 4 4 5 2 5 = 76.0 | **75.0** (gesperrt: KI-Look laut Prüfer) | KI-Standard |
| 4 | Prüfheft | – | 4 3 4 4 4 4 = 76.0 | 4 4 4 4 5 4 = 84.0 | **80.0** | Agentur |
| 5 | Kompakt | – | 4 4 3 3 3 3 = 69.0 | 3 4 3 4 3 4 = 68.0 | **68.5** (gesperrt: A im Mittel 3.5 (< 4)) | Agentur |

**Platz 1: Nr. 2 „Kein Konto – alles auf dem iPhone“.** Höchstes Mittel ohne Marktführer/gesperrte: Nr. 2 (82.0) – stimmt überein.
Abstand zum Marktführer: sichtbar 6/6 anders, Aufbau 4/6 anders (a anders, b anders, c gleich, d anders, e anders, f gleich).
Gegenprobe (Graustufen, ohne Namen, Runde 2): **klar andere App** – A stellt 'Kein Konto' als Schlagzeile an den Anfang, zeigt Abo-Optionen in einem gerahmten Kasten und hat einen km/Meilen-Umschalter. B ist eine klassische Kontoseite mit Avatar-Kreis, E-Mail-Adresse, Guthaben-Karte und Abmelden. Die Gruppierung und das Datenschutz-Versprechen widersprechen sich sogar.
Beste laut Prüfer: Nr. 2 (= Platz 1). Vorschlag des Prüfers: Die Preisknöpfe in der Festbreitenschrift sehen wie Eingabefelder aus, und der Kündigungstext ist zu klein. Die Knöpfe als klar auswählbare Optionen mit Gesamtpreis und Probezeit in normaler Textgröße zeigen und 'Alles löschen' deutlich abgesetzt ganz ans Ende rücken.
Runde 1 (Prüfer A; bei FIN und Profil vor der Verbesserung) zum Vergleich: Nr. 1 = 56.0, Nr. 2 = 85.0, Nr. 3 = 78.0, Nr. 4 = 84.0, Nr. 5 = 64.0.

## Kein KI-Look (Gesamturteil des Prüfers)

**Agentur** – gesehene Muster: Eckige Rahmen statt Schattenkarten in der Hauptfamilie; Schmale Versal-Überschriften und Monospace-Zahlen; Fahrzeug-Schema mit nummerierten Stationen als wiederkehrendes Hauptelement; Segment-Fortschrittsleiste statt Fortschrittsring; Konkurrenz-Familie: runde Schattenkarten, Symbol im grauen Kreis, Chevron-Listen, 3-Tab-Leiste, Liniendiagramm in Karte; runde Schattenkarten (nur in 4S, 6P, 7T); Initialen-Avatar im farbigen Kreis (7T); schwebende weiße Karte auf Grau (6P, 7T); Statistik-Kachel mit großen Zahlen (7R, Ansatz); gruppierte Einstellungslisten im iOS-Stil (7S); keine Verläufe, keine 2x2-Kacheln, kein Fortschrittsring.
Die Hauptfamilie wirkt durch eigenes Bildelement, Typo-Kontrast, Zollstock-/Etiketten-Raster und klare Datensprache gestaltet. Typische KI-Muster wie Verläufe, 2x2-Kacheln oder Fortschrittsringe fehlen. Nur die erkennbar nachgezeichnete Konkurrenz-Variante zeigt den generischen Karten-und-Symbolkreis-Look. / Runde 2: Die meisten Varianten setzen auf harte 1-px-Rahmen, schmale Großbuchstaben-Überschriften, Einzelzeichen-Kästchen für die Fahrgestellnummer, Segment-Fortschritt und einen einzigen Signalfarbton. Das wirkt wie eine bewusste Entscheidung, nicht wie eine Standard-Vorlage. Typische KI-Muster tauchen fast nur in der nachgezeichneten Konkurrenz-Variante (Start/Meine Berichte/Konto) und vereinzelt in 7S und 7R auf. Als Schwäche wiederholt sich der Mittelknopf mit Textumbruch.

## Grundstile (Prüfer: generisch/KI-typisch? ähnelt einer anderen App?)

R1/R2: Frage „ähnelt er einem dieser Stile?“ mit Textliste (gab fast immer den nächsten Farbton an). R3/R4: frische Prüfer mit Bild der Wegbuch-Stile und der Regel „verwechselbar = gleiche Farbfamilie UND ähnliche Schrift UND ähnliche Form“. Nach R1–R3 geändert: Prüfbericht (fast weiß statt Hellgrau, roteres Zinnober), Technikzeichnung (Jost auf Raster statt Syncopate, R2: generisch), Kennzeichen (Weiß, breite Tektur statt schmaler Pathway Gothic, R3: wie Wegweiser). R4 prüfte den Endstand.
- **Prüfbericht** (Empfehlung): R1: eigenständig / nah an d – Grau mit Signal-Orange und schmaler Versal-Schrift wirkt eigenständig und werkzeughaft, nahe am Leitplanken-Stil. R2: eigenständig / nah an d – Rot-Orange auf hellem Grau mit schmaler League-Gothic-artiger Schrift – eigenständig und gut lesbar, aber sehr nah am vorhandenen Leitplanken-Stil. R3: eigenständig – Signalrot auf hellem Grau mit fetter Condensed-Grotesk und eckigen Kästen wirkt eigenständig. Am nächsten kommt das Grading-Etikett (Signalrot + Blau auf Acrylgrau, Encode Sans), dort fehlt aber das Blau, und Kassenbuch ist zwar rot, hat aber eine andere, nicht schmale Schrift. R4: eigenständig – Stil 1 hat ein rotes Signal-Orange auf hellem Grau und eine schmale, fette Grotesk mit harten Kanten; er erinnert an „Leitplanke“, dort ist die Farbe aber klar Orange statt Rot, und der Grading-Etikett-Stil kombiniert Rot mit Blau, beides reicht nach der Regel nicht für eine Verwechslung.
- **Nachtgarage**: R1: eigenständig / nah an a – Schwarz mit Gelb und breiter technischer Schrift erinnert an einen Zollstock. Stark bei Sonne, abends aber etwas grell. R2: eigenständig / nah an a – Schwarz mit Signalgelb und breiter technischer Schrift: stark für abends in der Garage, deckt sich aber fast mit dem Zollstock-Stil. R3: eigenständig – Gelb auf Schwarz mit breit gesperrter, geometrischer Versalschrift ist kein Zufallstreffer. Mit Zollstock (Schwarz auf Weiß), Straßenatlas (hell, Condensed) und Paketstation (Limette statt Gelb) passt jeweils nur ein Merkmal, nie alle drei zugleich. R4: generisch – Stil 2 ist ein Dunkelmodus mit gelbem Akzent und breiter, gesperrter Versal-Überschrift, die übliche „Werkstatt-Dark-Mode“-Vorlage; die Farbe ist dieselbe wie beim Zollstock, durch den schwarzen Hintergrund und die andere Schrift wird er aber nicht verwechselt.
- **Plakette**: R1: eigenständig / nah an e – Pink mit kursiver, verspielter Grotesk und Pillen-Knopf ist auffällig, wirkt aber am stärksten trendig und am wenigsten nach Werkzeug. R2: eigenständig / nah an e – Pink mit kursiver, eigenwilliger Grotesk und rosa gefülltem Auto, verspielt und markant, für einen ehrlichen Prüfbericht aber etwas zu verspielt. R3: eigenständig – Pink auf Weiß gehört zur selben Farbfamilie wie die Etiketten-App, aber die schwere, kursive Display-Schrift und die runden Pillen-Buttons unterscheiden sich deutlich von Bricolage Grotesque. Daher besteht keine Verwechslungsgefahr, die Farbnähe sollte man aber im Blick behalten. R4: eigenständig – Stil 3 hat dieselbe Farbfamilie wie die Etiketten-Pink-App (Pink auf Weiß), unterscheidet sich aber deutlich durch die schwere, kursive Display-Schrift und die abgerundeten Pillen-Buttons statt Bricolage Grotesque.
- **Technikzeichnung**: R1: eigenständig / nah an f – Breite, gedehnte Versalien mit rotem Magenta wirken wie ein Grading-Etikett, kosten aber viel Platz für lange Modellnamen. R2: generisch – Sehr breite Display-Schrift mit Magenta auf blassblauem Grund wirkt wie ein beliebiges Startup-Theme; die Überschrift bricht schon auf Deutsch auf zwei Zeilen. R3: eigenständig – Das Karopapier als Hintergrund und die geometrische Futura-artige Schrift machen den Stil eigenständig. Pink auf Weiß teilt er zwar mit der Etiketten-App, Schrift und Formensprache sind aber anders. R4: eigenständig – Stil 4 hat Magenta auf Karopapier mit dünner, weit gesperrter geometrischer Versalschrift, eine eigene Messblatt-Anmutung; trotz der Pink-Nähe zur Etiketten-App fehlen ähnliche Schrift und ähnliche Formen.
- **Kennzeichen**: R1: eigenständig / nah an b – Kräftiges Blau mit schmaler Grotesk erinnert an Autobahn-Wegweiser und ist vertrauenswürdig, liegt aber nah an üblichen Blau-Apps. R2: eigenständig / nah an b – Wegweiser-Blau mit schmaler Grotesk auf blaugrauem Grund – ruhig und vertrauenswürdig, entspricht aber dem vorhandenen Autobahn-Stil. R3: eigenständig / nah an Wegweiser – Kräftiges Blau auf hellem Grund, eine fette Condensed-Grotesk und harte, eckige Rahmen entsprechen fast genau dem Fahrtenbuch-Stil Wegweiser. Zusätzlich liegt er nah an der Versandetikett-App (Ultramarin, Archivo Narrow), es treffen also Farbe, Schrift und Form zugleich zu. R4: eigenständig – Stil 5 hat Ultramarin auf Weiß wie die Versandetikett-App, nutzt aber eine extrabreite, eckige Schrift statt der schmalen Archivo Narrow und unterscheidet sich auch von „Wegweiser“ durch Schrift und Formen.

## Markenzeichen auf dem Start

1. Draufsicht-Schadenkarte: das Auto von oben mit 12 nummerierten Stationen; ausgefüllt = auffällig, gestrichelt = nachsehen, Linie = ohne Befund.
2. Fahrgestellnummer-Streifen: die 17 Zeichen in Kästen, gruppiert, darunter die offline entschlüsselten Felder (Hersteller, Typ, Modelljahr, Werk); hervorgehoben, was zum Inserat passen muss.

## Verlauf der Runden

1. Runde 1 (Prüfer A, alle 35 Varianten): Platz 1 überall „Agentur“ und Gegenprobe „klar andere App“; aber bei Bildschirm 6 hatte „Ein Satz“ (Nr. 5) im Mittel mehr Punkte als Platz 1. Verbessert nach den Vorschlägen: FIN-Ergebnis Nr. 2 (Abgleich nach oben, Erklärung zum Prüfzeichen gekürzt, nur noch eine Hauptaktion „Rundgang starten“, „In die Garage“ als Textzeile; Claude-Punkte A 4 → 5), Profil Nr. 2 (Preis nach der Probezeit ausgeschrieben, „Alles löschen“ abgesetzt mit Rückfrage), dazu kleine Änderungen auf Platz 1 von Garage/Bericht/Berichte („geschätzt“ an allen Euro-Spannen) und Rundgang (Hinweise 16 px, „1 von 4 Fotos“, letzte Auswertung als Zeile).
2. Runde 2 (Prüfer B, frisch, Bildschirme 4, 6, 7 neu gemischt): Platz 1 bleibt bei allen dreien vorn (Mittel), Prüfer B nennt jeweils dieselbe Variante als beste. Gegenprobe dreimal „klar andere App“, Gesamturteil „Agentur“.
3. Stile: R1/R2 nannten zu jedem Stil den nächsten Farbton der Registerliste; R2 hielt „Technikzeichnung“ für generisch, R3 (Bildvergleich) „Kennzeichen“ für verwechselbar mit „Wegweiser“ (Wegbuch). Beide überarbeitet; R4 (frischer Prüfer, Endstand): alle fünf ohne Verwechslungsgefahr, „Nachtgarage“ einmal als generischer Dunkelmodus eingestuft (3 von 4 Prüfungen eigenständig – Mehrheit bestanden; nicht die Empfehlung).
4. Offen gelegt: Die Claude-Punkte wurden vor Runde 1 vergeben; nur FIN Nr. 2 (A) wurde nach der Verbesserung angepasst. Die Graustufen-Bilder der Bildschirme 1, 2, 3, 5 zeigen den Stand von Runde 1 (danach nur Wortänderungen).
5. Umsetzungshinweise der Prüfer für den Bau (ohne Einfluss auf die Wahl): Knopf „Besichtigung starten“ darf bei langen Sprachen/großer Schrift schrumpfen bzw. die Kurzform „Besichtigen“ zeigen; Vergleich auf kleinen iPhones mit großer Schrift als 2 Spalten + Wischen; Reifen-/Kilometer-Streifen im Bericht einklappbar; Nebentexte ≥ 13 pt.


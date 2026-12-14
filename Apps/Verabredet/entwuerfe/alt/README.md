# Verabredet: Entwürfe – Grundstile und Varianten je Bildschirm

Stand 14.12.2026 · Runde 1. `auswahl.html` öffnen (eine Datei, ohne Script): oben einen der 5 Grundstile antippen, alle Handy-Ansichten färben sich über CSS-Variablen um. Darunter 7 Bildschirme mit je 5 Varianten: (1) Nachzeichnung, wie es der Marktführer Tinder macht (nur Vergleich, Fotos als graue Flächen, ohne Logo, wird nie gebaut), (2–5) eigene Varianten. Beispielinhalte erfunden (Wien/Berlin), Personen nur als Silhouetten.

Dateien: `entwuerfe.json` (Entwurfs-Frage `partnersuche-entwuerfe`, Stile, Bildschirme, Varianten-HTML, Bewertung, Abstand), `auswahl.html`, `bewertung.md`, `bilder/<bildschirm>-<n>.png` (jede Variante im empfohlenen Stil, 390×844), `gen/` (Erzeugung: `python3 gen/build.py`, Bilder mit `node gen/render.js`).

Regeln je Variante: statisches HTML 390×844, kein Script, höchstens 8 KB, Farben/Schriften/Ecken nur über `--bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num`.

## Grundstile

### Programmheft · **Empfehlung**

Inspiration: Wochenprogramm einer Stadtzeitung / Kinoprogramm-Heft (Spalten nach Tag, Uhrzeit vorne, Haarlinien, Leuchtmarker). Schriften: DM Sans / DM Serif Display (+ Fragment Mono). Formen: 0 px, doppelte Kopflinie (2 px + Haarlinie), Tages-Randspalte, Leuchtmarker-Balken, Stempelrahmen, keine Schatten.

Wie das Programm einer Stadtzeitung: Tage als linke Randspalte, Uhrzeit groß in Festbreite, Titel in einer Zeitungs-Antiqua, Person nur klein darunter. Flaschengrün als Zusage-Farbe („geht klar“), gelber Leuchtmarker nur für das, was diese Woche zählt. 0-px-Ecken, doppelte Kopflinie, keine Schatten. Weit weg vom Rot/Pink des Marktführers und von runden Foto-Karten.

Warum: Die Startseite ist ein Wochenprogramm – genau die Idee „erst der Plan“. Man liest es wie ein gewohntes Heft, große Uhrzeiten sind auch mit großer Schrift lesbar, Grün und Gelb haben in der Dating-Kategorie niemand.

| bg | card | ink | sub | line | hair | ac | onac | ac2 | warn | ok | tint | radius |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `#EEF0F1` | `#FFFFFF` | `#101214` | `#50565D` | `#101214` | `#C8CDD2` | `#0B6E4F` | `#FFFFFF` | `#FFE03A` | `#B3261E` | `#0B6E4F` | `#E2EFE9` | `0px` |

### Eintrittskarte

Inspiration: Theater- und Konzertkarte mit Abriss (Abschnitt, Perforation, Reihe/Platz-Felder). Schriften: Jost / Antonio. Formen: 6 px, Kartenabriss mit Lochreihe und Halbkreis-Kerben, Reihe/Platz-Felder, Bernstein nur als Saallicht-Akzent.

Jeder Plan ist eine Karte mit Abriss: links das Datum im Abschnitt, rechts das Programm, dazwischen eine Lochreihe. Dunkler Saal (Anthrazit), Bernstein wie Saallicht, schmale hohe Antonio-Ziffern für Uhrzeiten, Jost für Text.

Warum: Ein Treffen fühlt sich wie eine Karte für einen Abend an; dunkel ist abends angenehm.

| bg | card | ink | sub | line | hair | ac | onac | ac2 | warn | ok | tint | radius |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `#16181D` | `#23262E` | `#F2F0EB` | `#A7AAB2` | `#F2F0EB` | `#3A3E48` | `#FFB020` | `#16181D` | `#7FD1FF` | `#FF6B5E` | `#6FD39A` | `#3A2F14` | `6px` |

### Abfahrtsplan

Inspiration: Gelber Abfahrtsplan am Bahnsteig (Aushangfahrplan: Uhrzeit-Spalte, Ziel, Gleis, Hinweise). Schriften: Reddit Sans / Reddit Mono. Formen: 0 px, nur Tabellenlinien 1 px, schwarze Kopfbalken, Rot nur für Hinweise.

Vollgelbe Fläche wie der Aushang am Bahnsteig, schwarze Tabellenlinien, Uhrzeit links in Monospace, Ziel fett, Hinweise in Rot. Keine Ecken, keine Karten – alles Zeilen.

Warum: Sofort erkennbar und sehr gut lesbar; ungewöhnlich laut für eine Partnersuche.

| bg | card | ink | sub | line | hair | ac | onac | ac2 | warn | ok | tint | radius |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `#F8E45C` | `#FFF5B0` | `#141414` | `#4A4520` | `#141414` | `#C9B73A` | `#141414` | `#F8E45C` | `#D7261E` | `#D7261E` | `#1D6B2E` | `#FFF5B0` | `0px` |

### Tanzkarte

Inspiration: Wiener Ball-Tanzkarte (Damenspende) mit Tanzfolge, Goldschnitt-Linie und Kordel. Schriften: Josefin Sans / Playfair Display. Formen: 18 px ovale Knöpfe, Goldlinie doppelt, Sperrsatz-Etiketten, Kursiv-Titel.

Weiße Karte mit feiner Goldlinie und Tanzfolge-Liste: Playfair kursiv für Titel, Josefin Sans in Sperrsatz für Etiketten, Tiefpetrol als Hauptfarbe. Ovale Knöpfe wie Kordel-Ösen.

Warum: Erwachsen, festlich, wienerisch; die Tanzfolge passt zur Wochenfolge.

| bg | card | ink | sub | line | hair | ac | onac | ac2 | warn | ok | tint | radius |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `#FFFFFF` | `#F4F5F8` | `#1B1A24` | `#5E5C6B` | `#1B1A24` | `#DCDDE6` | `#0D5C63` | `#FFFFFF` | `#B08D2E` | `#A4262C` | `#2E7D4F` | `#E3F0F1` | `18px` |

### Postkarte

Inspiration: Ansichtskarte mit Briefmarkenfeld, Wellen-Poststempel und Adresslinien. Schriften: Nunito Sans / Vollkorn. Formen: 3 px, harte 2-px-Ränder, Markenfeld mit Zackenrand, Wellenstempel, Adresslinien.

Himmelgraue Fläche, weiße Karten mit hartem 2-px-Rand, rechts oben ein Markenfeld, Wellenstempel als Datum. Vollkorn für Titel, Nunito Sans für Text, Poststempel-Blau mit Ziegel-Orange.

Warum: Freundlich und persönlich, wie eine Einladung per Karte.

| bg | card | ink | sub | line | hair | ac | onac | ac2 | warn | ok | tint | radius |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `#DDE6EC` | `#FFFFFF` | `#182430` | `#4D5E6E` | `#182430` | `#B3C2CE` | `#2B50C8` | `#FFFFFF` | `#E06A2C` | `#B5321F` | `#2F7A4B` | `#E8EEFB` | `3px` |

## Bildschirme (Variante 1 = Marktführer-Nachzeichnung)

### 1 · Start „Wochenblatt“

1. So macht es der Marktführer (Tinder) **(Marktführer)** – Nachzeichnung: Vollbild-Foto-Karte im Stapel mit Name, Alter, Entfernung und einem Satz; fünf runde Knöpfe unten (Zurück, Nein, Super-Like, Like, Boost). Hauptobjekt ist die Person. (Mittel 64) · `bilder/start-1.png`
2. Programmspalte (Wochenblatt wie Stadtzeitung) **(Empfehlung)** · Platz 1 – Kopf wie eine Zeitung mit Kalenderwoche und schrägem Kontingent-Stempel „noch 4 Bewerbungen“; darunter Do–So als linke Randspalte, Uhrzeit groß in Festbreite, Plan als Titel, Person nur klein mit Silhouette und Echt-Zeichen. Samstag mit Leuchtmarker. (Mittel 92) · `bilder/start-2.png`
3. Vier Tagesspalten (Wochenplaner) – Do, Fr, Sa, So als vier gleich breite Spalten wie ein Wandplaner; jeder Plan ist ein kleiner Zettel mit Uhrzeit, drei Worten und Ort · Vorname. Kontingent unten als fünf Kästchen (1 verbraucht). (Mittel 69) · `bilder/start-3.png`
4. Abreißzettel (Aushang) – Tag wird oben als große Datumszahl gewählt; jeder Plan ist ein angepinnter Aushang mit Abreiß-Streifen – abgerissene Streifen zeigen, wie viele sich schon beworben haben. Kontingent als „4 Zettel übrig“. (Mittel 70) · `bilder/start-4.png`
5. Tages-Zeitstrahl – Ein Tag als senkrechte Stundenleiste 10–22 Uhr; Pläne stehen dort, wo sie stattfinden (Länge = Dauer). Oben Kontingent als Satz und vier Tages-Schalter mit Anzahl. (Mittel 78) · `bilder/start-5.png`

### 2 · Plan ansehen + Bewerben

1. So macht es der Marktführer (Tinder) **(Marktführer)** – Nachzeichnung: Profil-Ansicht mit großem Foto oben, Name/Alter/Entfernung, „Über mich“, Interessen-Pillen und drei runden Knöpfen darüber. Es gibt keinen Plan, nur die Person. (Mittel 60) · `bilder/plan-1.png`
2. Aushang mit einem Satz **(Empfehlung)** · Platz 1 – Oben der Plan wie ein Programmeintrag: Wochentag klein, Uhrzeit sehr groß, Titel in der Zeitungsschrift, darunter Stadtteil/Treffpunkt/Dauer als Haarlinien-Tabelle. Die Person nur als eine Zeile. Unten genau ein Satz mit Zähler 0/200 und ein breiter Knopf mit Kontingent. (Mittel 92) · `bilder/plan-2.png`
3. Eintrittskarte mit Abriss – Der Plan als Karte mit Abschnitt (Tag, Datum, Uhrzeit) und Feldern Bezirk · Dauer · Plätze. Darunter die Gastgeberin klein, dann direkt das Eingabefeld mit Tastatur und kleinem Knopf „Bewerben“. (Mittel 75.5) · `bilder/plan-3.png`
4. Was · Wann · Wo · Wer – Der Plan als vierzeilige Steckbrief-Tabelle (Was groß, Wer klein), darunter Satzanfänge zum Antippen und das Satzfeld; unten Merken und „Satz senden (noch 4)“ nebeneinander. (Mittel 80.5) · `bilder/plan-4.png`
5. Antwort als Postkarte – Die Bewerbung als Karte: oben das Markenfeld mit Tag und Uhrzeit, das Zitat des Plans, darunter auf Schreiblinien „Liebe Mara, …“ mit Zeichenzähler. Unten „Karte abschicken“. (Mittel 79) · `bilder/plan-5.png`

### 3 · Vorschlagen (4 Tipps)

1. So macht es der Marktführer (Tinder) **(Marktführer)** – Nachzeichnung: Einen Treffen-Vorschlag gibt es dort nicht; der nächste Schritt nach dem Wischen ist der „It's a Match“-Bildschirm mit zwei runden Fotos, Nachrichtenfeld und „Weiter wischen“. (Mittel 55) · `bilder/vorschlagen-1.png`
2. Lückensatz in vier Tipps **(Empfehlung)** · Platz 1 – Der Vorschlag ist ein einziger großer Satz mit Lücken („Ich gehe … am … in … Wer kommt mit?“). Oben die vier Schritte als Zeitungs-Leiste, unten nur die Auswahl für die aktuelle Lücke (Tag, Uhrzeit). Jeder Tipp füllt eine Lücke. (Mittel 86) · `bilder/vorschlagen-2.png`
3. Vier nummerierte Zeilen – Ein Formular aus vier großen Nummern-Zeilen (Was, Wann, Stadtteil, Senden); erledigte Zeilen mit grüner Nummer, die offene Zeile klappt ihre Auswahl direkt auf. (Mittel 80) · `bilder/vorschlagen-3.png`
4. Aus Vorlagen wählen – Fünf Vorlagen mit eigenen Strich-Symbolen (Tasse, Ort, Blatt, Uhr, Stift) und Beispiel; darunter Zeit- und Bezirk-Knöpfe in einer Reihe. Schnell, aber weniger eigen. (Mittel 79) · `bilder/vorschlagen-4.png`
5. Fahrschein entwerten – Die drei Angaben stehen auf einem Schein mit Nummern-Abschnitten; der vierte Tipp ist ein großes quadratisches Entwerter-Feld rechts unten (Daumenbereich). (Mittel 74.5) · `bilder/vorschlagen-5.png`

### 4 · Treffen (Chat nur mit Termin)

1. So macht es der Marktführer (Tinder) **(Marktführer)** – Nachzeichnung: Reiter „Chats“ mit Suchfeld, Reihe „Neue Matches“ mit Fotos und Nachrichtenliste mit runden Fotos. Chat ohne Termin, unbegrenzt. (Mittel 65) · `bilder/treffen-1.png`
2. Nächstes Treffen groß, Gespräch darunter **(Empfehlung)** · Platz 1 – Oben das nächste Treffen mit riesiger Uhrzeit und Datum, die Person nur eine Zeile. Darunter eine Linienleiste: An Vertrauensperson teilen (Hauptknopf), Absagen, Melden – je ein Tipp. Das Gespräch hängt am Treffen und zeigt, wann es schließt; noch nicht zugesagte Treffen haben ein Schloss. (Mittel 90) · `bilder/treffen-2.png`
3. Fahrplan-Tabelle der Treffen – Alle Treffen als Tabelle WANN · WAS/MIT WEM · STATUS; das zugesagte Treffen ist aufgeklappt mit der letzten Nachricht, Ablaufzeit und „Teilen“. Bewerbungen auf eigene Pläne stehen als „auswählen“ dazwischen. (Mittel 80) · `bilder/treffen-3.png`
4. Gespräch mit Termin-Kopf – Das Gespräch füllt den Bildschirm, oben angeheftet der Termin mit Uhrzeit und ein Ablaufbalken bis 48 Std. nach dem Treffen; Teilen oben rechts. (Mittel 83) · `bilder/treffen-4.png`
5. Treffen-Begleiter zuerst – Der Bildschirm „Jemand soll Bescheid wissen“: fertiger Text zum Teilen, Rückfrage-Erinnerung um 17:00 auf dem Gerät, großer Teilen-Knopf und „Ich bin gut angekommen“. (Mittel 84.5) · `bilder/treffen-5.png`

### 5 · Echtheits-Prüfung per Selfie

1. So macht es der Marktführer (Tinder) **(Marktführer)** – Nachzeichnung: zentrierte runde Abbildung mit blauem Haken, Titel „Bist du es wirklich?“, Werbesatz „mehr Matches“, runder Pillen-Knopf „Weiter“. Ergebnis nur Haken oder nichts. (Mittel 64) · `bilder/echtheit-1.png`
2. Prüf-Protokoll mit Stempel **(Empfehlung)** · Platz 1 – Wie ein Prüfprotokoll: Datum, Selfie = Foto 1/2/4 (Gruppenbild ausgenommen), schräger Stempel „Echt geprüft“ mit Gültigkeit, Sicherheitsstufe als dreiteilige Skala, Begründung in drei Zeilen und ein ehrlicher Satz, dass die KI sich irren kann. (Mittel 87) · `bilder/echtheit-2.png`
3. Sucher mit Oval – Vollbild-Kamera mit Oval und Eckmarken, Anleitung in zwei Sätzen, eckiger Auslöser; das Ergebnis folgt auf dem nächsten Bildschirm. (Mittel 81) · `bilder/echtheit-3.png`
4. Ehrlicher Zwischenstand – Zeigt den schwierigen Fall: „Noch nicht bestätigt“ mit Sicherheitsstufe niedrig, zwei Gründe mit Strich-Symbolen und konkretem Rat; nie das Wort „Fake“. (Mittel 84) · `bilder/echtheit-4.png`
5. Ausweis mit Stempel und Lineal – Ein kleiner Ausweis mit rundem Stempel, darunter die Sicherheitsstufe als Lineal (84 von 100) und der Verlauf aller Prüfungen. (Mittel 73) · `bilder/echtheit-5.png`

### 6 · Ich / Profil

1. So macht es der Marktführer (Tinder) **(Marktführer)** – Nachzeichnung: rundes Profilfoto in der Mitte mit Vollständigkeits-Ring, drei runde Knöpfe (Einstellungen, Medien, Bearbeiten) und eine Werbe-Karte für das teuerste Abo mit Punkten. (Mittel 59) · `bilder/ich-1.png`
2. Steckbrief mit Foto-Rat **(Empfehlung)** · Platz 1 – Ein Bild groß, vier klein mit Nummern (ein freier Platz), Name/Stadt und Echt-Zeichen in einer Zeile, drei nummerierte Sätze auf Haarlinien, Absicht als Zweier-Schalter, Foto-Rat mit Leuchtmarker-Kante und Begründung, Sprache als letzte Zeile. (Mittel 88) · `bilder/ich-2.png`
3. Vorschau „wie andere mich sehen“ – Das Profil wird so gezeigt, wie es unter einem eigenen Plan erscheint (Plan groß, Person klein); darunter schlichte Zeilen zu Fotos, Foto-Rat, Sprache, Plus. (Mittel 82) · `bilder/ich-3.png`
4. Foto-Rat als Liste – Jedes eigene Foto mit Etikett „passt“/„Hinweis“ und einem Satz Begründung; oben die Grenze des Rats (nie Aussehen oder Körper). (Mittel 80.5) · `bilder/ich-4.png`
5. Karteikarte mit Reitern – Profil als Karteikarte mit drei Reitern (Steckbrief, Fotos, Konto); Feldname links, Wert rechts, Fotos als Reihe. (Mittel 79) · `bilder/ich-5.png`

### 7 · Bezahlseite

1. So macht es der Marktführer (Tinder) **(Marktführer)** – Nachzeichnung: dunkler Kopf mit Funktions-Karussell, drei Laufzeit-Kästen mit „Beliebt“ und „Spare %“, runder Knopf „Weiter“, Kleingedrucktes unten. Preise nur pro Monat umgerechnet. (Mittel 60) · `bilder/bezahlen-1.png`
2. Gratis gegen Plus, Zeile für Zeile **(Empfehlung)** · Platz 1 – Eine ehrliche Vergleichstabelle Gratis | Plus mit echten Zahlen (1/3 Pläne, 2/5 Bewerbungen) und der Zeile „Weiter oben im Wochenblatt: nein / nein“. Zwei Preise als Liste mit Umrechnung, Knopf nennt den Jahrespreis, Kleingedrucktes in normaler Größe. (Mittel 91) · `bilder/bezahlen-2.png`
3. Drei Karten mit Abschnitt – Gratis, Plus Jahr und Plus Monat als drei Karten mit Preis im Abschnitt; darunter, was es nicht gibt (Boost, Vorrang, Wochenabo). (Mittel 85.5) · `bilder/bezahlen-3.png`
4. Rechnung zum Nachrechnen – Eine Quittung: Jahrespreis, Monatspreis, Ersparnis als Summe; darunter „Du bekommst“ und „Du bekommst nicht“ (Vorrang, Boost). Monatsabo als zweite Zeile. (Mittel 88) · `bilder/bezahlen-4.png`
5. Kästchen statt Versprechen – Was Plus ändert, als gefüllte Kästchen (2 von 5 Bewerbungen, 1 von 3 Plänen gegen alle); zwei Preis-Felder nebeneinander unten. (Mittel 78.5) · `bilder/bezahlen-5.png`


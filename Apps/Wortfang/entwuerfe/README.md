# Wortfang: Entwürfe (Grundstile und Bildschirme)

Stand 14.12.2026 · Regeln: koordination/SOLL.md Nachträge 15:40–18:35 · Leitbild: `../LEITBILD.md` (Duolingo) · Soll: `../SOLL.md`.

## Grundstile (`stile.json`)

| Nr. | Stil | Hauptfarbe | Schrift | Formensprache | Marke |
|---|---|---|---|---|---|
| 1 | Karteikasten | #FFE15C Karteikarten-Gelb (mit Tinte #16181D) | Kumbh Sans / Anonymous Pro | Ecken 2 px, 1,5-px-Linien in Tinte statt Schatten, Karteikarten mit roter Kopflinie und blauer Linierung, Reiter (Registerkarten) für Bereiche, Fächer-Stapel als Fortschrittsbild, Schreibmaschinen-Etiketten für Wörter | empfehlung |
| 2 | Fallblatt | #FFC83D Anzeige-Gelb | Radio Canada / Antonio | Klappen-Kacheln (3 px Ecken) mit waagerechter Mittelfuge, Haarlinien, Uhrzeit-Spalte links, Versalien-Schmalschrift | – |
| 3 | Wörterbuch-Druck | #C8202F Stichwort-Rot | Alegreya / Alegreya Sans SC | 0 px Ecken, Haarlinien und Spaltenlinien, Daumenregister-Reiter am rechten Rand, zweispaltiger Satz, Kapitälchen-Etiketten | – |
| 4 | Prägeband | #1747A6 Prägeband-Blau (+ #D7261E Rot) | Reddit Sans / Bebas Neue | Bandstreifen mit schrägem Anschnitt, Versalien in Schmalschrift, 3 px Ecken, dicke Tinte-Linien, Etiketten auf Fotos | – |
| 5 | Ansichtskarte | #1B6CCB Adria-Blau (+ #FFD447 Sonnengelb) | Josefin Sans / Shrikhand | Vollfläche Meerblau, Briefmarken mit Zackenrand, runde Stempel, 10 px Ecken, Schwung-Titel, weiße Haarlinien | – |

Vorschau je Stil: `bilder/stil-1.jpg` … `bilder/stil-5.jpg` (Startbildschirm Platz 1).

## Bildschirme

Je Bildschirm 5 Varianten: V1 = „So macht es der Marktführer“ (Nachzeichnung, nie gebaut), V2–V5 eigene, eine davon Empfehlung. HTML in `quellen/<bildschirm>-<n>.html` (390×844, ohne Script, Farben/Schriften nur über CSS-Variablen), Bild in `bilder/<bildschirm>-<n>.jpg`.

### Heute (Start)

- V1 [So macht es der Marktführer (Duolingo): Lernpfad](bilder/heute-1.jpg) · Marktführer (64 Punkte): Nachzeichnung: Kopfzeile mit Kursflagge, Serie, Edelsteinen und Energie; farbiger Einheiten-Kopf; senkrechter Pfad aus runden Stationen im Zickzack, aktuelle Station mit „Start“-Blase, Truhe im Pfad; Menüleiste mit 5 Symbolen ohne Text.
- V2 [Karteikasten-Kopf](bilder/heute-2.jpg) · **Platz 1** (92 Punkte): Oben die Tagesrunde in einem Tipp (14 Karten, ca. 4 Min.), darunter der Karteikasten mit den fünf Fächern 1–3–7–14–30 Tage als Fortschrittsbild, dann die eigenen Foto-Szenen mit Wort-Etiketten und der Reise-Streifen bis Bologna. Serie als 7 Striche mit freiem Tag.
- V3 [Abfahrtstafel](bilder/heute-3.jpg) (83 Punkte): Der Tag als Abfahrtstafel: oben die nächste „Abfahrt“ (Tagesrunde jetzt), darunter weitere Zeilen mit Uhrzeit (Wiederholung abends, Reise-Szenen, morgen). Rechts groß die Serie. Ein Tipp auf die gelbe Zeile startet.
- V4 [Foto zuerst](bilder/heute-4.jpg) (76 Punkte): Die jüngste eigene Szene füllt die obere Hälfte, die Wörter hängen als Etiketten an den Dingen. Darunter die Tagesrunde als breiter Knopf und eine Zeile mit Serie und Reise.
- V5 [Wochenzettel](bilder/heute-5.jpg) (78 Punkte): Die Woche als sieben Spalten, jede mit dem Kartenstapel des Tages; heute hervorgehoben, Sonntag als freier Tag. Darunter Szenen als Textliste und unten breit „Runde starten“.

### Tagesrunde (eine Aufgabe)

- V1 [So macht es der Marktführer (Duolingo): Satz übersetzen](bilder/runde-1.jpg) · Marktführer (64 Punkte): Nachzeichnung: Schließen-X, durchgehender Fortschrittsbalken und Energie oben; Auftrag „Übersetze diesen Satz“; Sprechblase mit dem Satz (Figur weggelassen); Antwortlinien; Wortkacheln mit Unterkante; großer Knopf „Überprüfen“ unten.
- V2 [Karte aus der eigenen Küche](bilder/runde-2.jpg) · **Platz 1** (92 Punkte): Eine Karteikarte mit dem Ausschnitt aus dem eigenen Foto und einer Markierung am Gegenstand; drei Antwort-Streifen mit Artikel in eigener Spalte; Anhören-Knopf; Zähler „Karte 5 von 14“ und Kartenkanten als Rest-Stapel. Fehler verschieben die Karte nur auf morgen.
- V3 [Satz aus Prägeband legen](bilder/runde-3.jpg) (78 Punkte): Satz legen mit Wort-Streifen wie geprägte Etiketten: oben der deutsche Satz, darunter die Leiste, in die die Streifen gezogen werden; unten die übrigen Streifen und der Prüfen-Knopf. Zähler als Zahl.
- V4 [Karte umdrehen](bilder/runde-4.jpg) (89 Punkte): Klassische Lernkarte: vorn das Wort, umgedreht Übersetzung und Beispielsatz. Zwei breite Knöpfe nebeneinander sagen, wann die Karte wiederkommt (morgen oder in 7 Tagen) – der Plan wird sichtbar.
- V5 [Hören und Lücke](bilder/runde-5.jpg) (80 Punkte): Hören-Aufgabe: großer Abspielknopf oben, darunter ein Satz aus der eigenen Bar-Szene mit Lücke; vier Wörter als schmale Liste, keine Kacheln. Fortschritt als Zahl in der Ecke.

### Fangen (Ergebnis nach dem Foto)

- V1 [So macht es der Marktführer (Duolingo): Neue-Wörter-Liste](bilder/fangen-1.jpg) · Marktführer (59 Punkte): Der Marktführer hat keine Foto-Erkennung; nachgezeichnet ist, wie er neue Wörter zeigt: großer zentrierter Titel, runde Wortkarten untereinander mit rundem Lautsprecher-Knopf, großer Weiter-Knopf unten, kein Menü.
- V2 [Nummern am Foto + Karteiliste](bilder/fangen-2.jpg) · **Platz 1** (92 Punkte): Oben das eigene Foto mit nummerierten Markierungen an den Dingen; darunter je Wort eine Zeile wie auf einer Karteikarte: Artikel und Wort groß, Übersetzung, Beispielsatz, Sicherheit als Wort; unsichere Wörter mit Stempel „bitte prüfen“ und Stift. Unten Szenen-Name und breiter Knopf „Als Szene sichern“ – Foto bis Szene in 3 Tipps.
- V3 [Etiketten am Bild](bilder/fangen-3.jpg) (81 Punkte): Das Foto bleibt groß; jedes erkannte Ding bekommt ein Etikett mit Artikel und Wort direkt am Gegenstand, unsichere Etiketten gestrichelt. Unten eine schmale Leiste mit Name und Sichern-Knopf; Antippen eines Etiketts öffnet Beispielsatz.
- V4 [Text-Foto: Speisekarte Zeile für Zeile](bilder/fangen-4.jpg) (81 Punkte): Für Text-Fotos (Speisekarte, Schild): Zeile für Zeile Original und Übersetzung untereinander, rechts ein Kästchen „merken“. Oben ein schmaler Streifen vom Foto. Unten „5 Wörter merken“ als Szene „Bar Centrale“.
- V5 [Wörterbuch-Einträge](bilder/fangen-5.jpg) (81 Punkte): Jedes erkannte Wort als Wörterbuch-Eintrag: Stichwort mit Artikel, Lautschrift, Mehrzahl, Beispielsatz; die Sicherheit als drei Striche. Kleines Foto oben rechts neben dem Szenen-Namen.

### Szenen (eigene + Startpaket)

- V1 [So macht es der Marktführer (Duolingo): Abschnitte-Übersicht](bilder/szenen-1.jpg) · Marktführer (62 Punkte): Nachzeichnung der Kurs-Übersicht: Kopfzeile mit Flagge/Serie/Edelsteinen/Energie, große runde Abschnitts-Karten untereinander mit Niveau, Fortschrittsbalken und Weiter-Knopf; gesperrte Abschnitte grau mit Schloss.
- V2 [Registerkarten + Szenen-Liste](bilder/szenen-2.jpg) · **Platz 1** (89 Punkte): Reiter wie im Karteikasten: „Meine 6“, „Startpaket 12“, „Reise Bologna“. Jede Szene als Zeile mit Foto-Ausschnitt, Name, Wortzahl, fällig heute und Datum; rechts ein Mini-Stapel. Das Startpaket als schlichte zweispaltige Textliste.
- V3 [Kontaktbogen](bilder/szenen-3.jpg) (76 Punkte): Alle Szenen als Kontaktbogen in ungleichen Feldern: die meistgeübte groß, die anderen klein, darunter je Name und Wortzahl. Startpaket als letzte Reihe mit gestricheltem Rand.
- V4 [Nach Orten gruppiert](bilder/szenen-4.jpg) (82 Punkte): Szenen nach Orten: Zuhause, Unterwegs, Bologna (Reise). Jeder Ort als Überschrift mit Linie, darunter Textzeilen mit Wortzahl und kleinem Fälligkeits-Strich. Ohne Bilder, sehr dicht.
- V5 [Szenen als Abfahrten](bilder/szenen-5.jpg) (78 Punkte): Szenen wie Zeilen einer Abfahrtstafel: links die Zahl fälliger Wörter in einer Klappe, Mitte Name und Ort, rechts das letzte Übungsdatum. Das Startpaket als eigene Tafel darunter.

### Wörter (Sammlung + Wiederholungsplan)

- V1 [So macht es der Marktführer (Duolingo): Üben-Reiter mit Wortliste](bilder/woerter-1.jpg) · Marktführer (67 Punkte): Nachzeichnung des Üben-Reiters: Kopfzeile, große runde Karte „Persönliche Übung“ mit Knopf, darunter Zeile „Wörter“ mit Zahl, dann Wortliste mit rundem Lautsprecher je Zeile.
- V2 [Karteikasten-Fächer + Plan](bilder/woerter-2.jpg) · **Platz 1** (92 Punkte): Das Fortschrittsbild: fünf Fächer 1–3–7–14–30 Tage, jedes mit seinem Kartenstapel in eigener Farbe und Zahl. Darunter eine Zeile „heute 14 · morgen 9 · diese Woche 41“, dann die Wortliste mit Fach und nächstem Termin; unsichere Wörter gestempelt.
- V3 [Fälligkeits-Streifen 30 Tage](bilder/woerter-3.jpg) (78 Punkte): Ein waagerechter Streifen über die nächsten 30 Tage: je Tag ein senkrechter Strich, so hoch wie die Zahl fälliger Wörter; heute markiert. Darunter die Wörter nach Termin gruppiert.
- V4 [Wörterbuch A–Z mit Daumenregister](bilder/woerter-4.jpg) (67 Punkte): Alle Wörter alphabetisch in zwei Spalten wie ein Wörterbuch, am rechten Rand ein Daumenregister A–Z. Hinter jedem Wort ein kleiner Punkt-Code für das Fach (1–5).
- V5 [Etiketten-Wand](bilder/woerter-5.jpg) (73 Punkte): Wörter als Prägeband-Etiketten in fließender Anordnung; die Bandfarbe zeigt das Fach (1 bis 5), die Länge ergibt sich aus dem Wort. Oben ein Filter nach Szene, unten die Zahl fälliger Wörter mit Knopf.

### Ich (Profil, Sprache, Serie)

- V1 [So macht es der Marktführer (Duolingo): Profil mit Statistik-Kacheln](bilder/ich-1.jpg) · Marktführer (62 Punkte): Nachzeichnung des Profils: große Fläche mit Profilbild oben, Name, Nutzername und „Dabei seit“, Folge-Zahlen, dann „Statistik“ als 2×2-Kacheln (Serie, XP, Liga, Top-3), darunter Erfolge mit Balken. Sprachwahl versteckt in den Einstellungen (Zahnrad).
- V2 [Lernausweis](bilder/ich-2.jpg) · **Platz 1** (92 Punkte): Oben ein Lernausweis wie eine Karteikarte: Lernsprache, Niveau, Anlass mit Reisedatum, Minuten je Tag. Darunter die Serie als 7 Kästchen der Woche mit dem freien Tag (1 je Woche, ohne Bezahlen). Dann die App-Sprache direkt sichtbar: „Wie das iPhone“ + 8 Sprachen in zwei Spalten. Zuletzt Datenschutz-Zeile.
- V3 [Einstellungs-Liste mit Kopfzahl](bilder/ich-3.jpg) (80 Punkte): Oben groß die Serie als Zahl mit Satz „davon 1 freier Tag diese Woche noch offen“; darunter eine dichte Einstellungs-Liste mit Werten rechts (Lernsprache, App-Sprache, Niveau, Minuten, Reise, Daten).
- V4 [Sprachen-Tafel](bilder/ich-4.jpg) (76 Punkte): Die Sprachwahl als Tafel aus 9 Klappen (Wie das iPhone + 8), die gewählte gelb. Darüber Lernsprache und Serie in einer Zeile, darunter Reise-Modus und Daten. Für Menschen, die häufig umstellen.
- V5 [Jahres-Kalenderblatt](bilder/ich-5.jpg) (80 Punkte): Die Serie als Kalenderblatt Dezember: geübte Tage schwarz, freier Tag schraffiert, heute gelb. Darunter Profil-Zeilen und die Sprachwahl als aufklappbare Zeile.

### Bezahlseite

- V1 [So macht es der Marktführer (Duolingo): Super-Angebot mit Vergleichstabelle](bilder/bezahl-1.jpg) · Marktführer (64 Punkte): Nachzeichnung: farbige Vollfläche, großer Titel „7 Tage kostenlos testen“, Vergleichstabelle Gratis gegen Abo mit Häkchen, Zeitleiste Heute/Tag 5/Tag 7, großer Knopf unten, darunter klein „Nein danke“.
- V2 [Beleg mit Abbuchungstag](bilder/bezahl-2.jpg) · **Platz 1** (92 Punkte): Ruhige Seite wie ein Beleg: oben, was gratis bleibt (zuerst!), dann was „Voll“ dazu bringt; zwei Preis-Zeilen (Jahr vorausgewählt mit Monatswert, Monat); darunter der Ablauf mit echten Daten: heute 0,00 €, Erinnerung am 19.12., Abbuchung am 21.12.2026. Breiter Knopf, Kündigen-Hinweis, Wiederherstellen.
- V3 [Zwei Spalten gratis/voll](bilder/bezahl-3.jpg) (79 Punkte): Zwei gleich breite Spalten nebeneinander: links „gratis“, rechts „Voll“, jede mit ihrer Liste; darunter die Preise als zwei Knöpfe nebeneinander und eine Zeile mit Abbuchungstag.
- V4 [Zeitleiste zuerst](bilder/bezahl-4.jpg) (87 Punkte): Die Seite beginnt mit dem Ablauf als senkrechter Linie: heute, 19.12. Erinnerung, 21.12. Abbuchung. Danach erst Preise und was gratis bleibt; für Menschen, die Abo-Fallen fürchten.
- V5 [Preisschild-Etiketten](bilder/bezahl-5.jpg) (78 Punkte): Die beiden Preise als große Etiketten (Prägeband), daneben in einem Satz, was sie bedeuten. Oben eine Liste „gratis für immer“, unten Abbuchungstag und Knopf.

## Werkzeug

- `werkzeug/gen.py` erzeugt `quellen/`, `stile.json` und `werkzeug/daten.json`.
- `werkzeug/render.js` rendert alle Quellen mit Playwright (deviceScaleFactor 1) nach `bilder/`, Graustufen nach `bilder/grau/`.
- `werkzeug/ausgabe.py` schreibt `bewertung.md`, diese Datei und die Entwurfs-Frage für die Projektseite.
- `gegenprobe/`: Material für den blinden Prüfer (Graustufen-Paare, gemischte Varianten).


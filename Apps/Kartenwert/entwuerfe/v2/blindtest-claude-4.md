# Blindtest Claude Runde 4 (Stand ist4)

Prüfer: unabhängige Design-Sicht, nur die acht Bilder in `ist4/` gesehen, keine anderen Dateien.
Maßstab: aktuelle Spitzen-Apps wie Cal AI (weiß/kühl-heller Grund, feine Karten, moderne Grotesk, viel Luft, ein frischer Akzent, leicht und menschlich).
Bestanden nur mit (a) **ja** und (b) **menschlich**.

Hinweis: Die Bilder sind HTML-Nachbauten mit Inter statt SF Pro. Abgeschnittene Texte („Torjäger 1996, R…“, „Weißer Himmels…“, „Top: Funkenv…“) können daran liegen; sie werden genannt, aber kaum gewichtet. Graue Platzhalter statt echter Kartenbilder werden ebenfalls nicht bestraft.

---

## 1 · Start (`1-start.jpg`)

- (a) eher ja
- (b) eher KI
- (c) **70 / 100**

Was gut ist: Die Wertkarte oben mit großer, dünner Zahl „1.740–1.900 €“ ist ruhig und hochwertig, genau die Cal-AI-Richtung. Der fette Name „Valtago“ gegen die dünne Zahl ergibt einen schönen Kontrast. Der schwarze runde Kamera-Knopf in der Mitte der Menüleiste sitzt gut.

Probleme und Lösungen:
1. **Drei lose Textzeilen unter der Wertkarte** („Karte vorn fotografieren.“, „Zustand schätzen ›“, „Noch 3 von 5 Auswertungen gratis“) schweben ohne Rahmen und ohne Ordnung. Das ist das typische KI-Muster „Hinweis + Link + Kleingedrucktes untereinander“. Lösung: zu **einer** Aktionskarte zusammenfassen (weiß, Radius 20, Innenabstand 16): links ein 44-pt-Kreis mit Kamera-Symbol, daneben „Karte fotografieren“ (17 pt halbfett) und darunter „Vorderseite, gerades Licht“ (14 pt, grau #6B7280), rechts ein Pfeil. „Noch 3 von 5 gratis“ als kleine Pille (12 pt, Grund #F1F2F6) oben rechts in diese Karte. „Zustand schätzen“ entfernen oder ins Ergebnis verschieben.
2. **„Zuletzt bestimmt“ ohne Bilder.** Eine Sammel-App, deren Liste nur Text zeigt, wirkt wie ein Formular. Lösung: links je ein Vorschaubild 40 × 56 pt (Karten, Radius 6) bzw. 44 pt Kreis (Münzen); Zeilenhöhe 64 pt.
3. **Preise uneinheitlich**: „3–5 €“, „etwa 10–16 €“, „48 €“ in gleich fetter Schrift. „etwa“ macht die Spalte unruhig. Lösung: „etwa“ weglassen und Unsicherheit über Farbe zeigen (Spanne in #6B7280, sicherer Einzelpreis in #0B0B0F), alle 17 pt halbfett, rechtsbündig mit tabellarischen Ziffern.
4. **Unterer Bereich leer** (ca. 180 pt Leerraum über der Menüleiste) – wirkt unfertig, nicht luftig. Lösung: Liste auf 4–5 Einträge erweitern oder darunter eine kleine Karte „Größter Sprung diese Woche“ ergänzen.
5. **Strich unter dem aktiven Reiter** (blauer Balken unter „Start“) ist kein iOS-Muster und wirkt wie Web. Lösung: Balken entfernen, aktiven Reiter nur durch gefülltes Symbol + Schwarz zeigen, inaktive #9CA3AF.
6. **Umschalter Karte/Münze oben rechts** konkurriert mit dem App-Namen. Lösung: unter den Namen setzen (volle Breite, Höhe 36) oder in den Kamera-Ablauf verlegen.
7. Daten: Start zeigt 1.740–1.900 €, Ordner und Wert zeigen 1.680–1.800 €. Für einen Wert-Bildschirm muss die Zahl überall gleich sein.

## 2 · Ausgabe wählen (`2-ausgabe.jpg`)

- (a) eher nein
- (b) KI
- (c) **52 / 100**

Probleme und Lösungen:
1. **Kein Bild der Karte.** Die Frage „Siehst du das: 1. Auflage · Rare Holo?“ ist ohne Bild kaum beantwortbar. Lösung: oben dein Foto und das Vergleichsbild nebeneinander (je ca. 150 × 210 pt), mit Kreis um die Stelle, auf die es ankommt (z. B. das „1. Auflage“-Zeichen).
2. **Kopfzeile klebt / überlappt**: „Erkannt“ ist halb unter „Schließen“ abgeschnitten. Lösung: Kopf mit eigenem Grund (#F5F6F8) und 8 pt Abstand, oder echter Titel „Ausgabe prüfen“ mittig.
3. **Zu viel Text vor der Frage**: Erkannt-Zeile, Warnsatz, Frage-Überschrift, Frage-Karte – vier Ebenen. Lösung: Warnsatz streichen, die Überschrift „Welche Ausgabe liegt vor dir?“ als einzige große Zeile (26 pt fett), darunter direkt die Bilder und die Frage.
4. **Fragetext holprig** („Siehst du das: 1. Auflage · Rare Holo?“, „DE Dann ist es: Glutdrache ex“). Lösung: „Ist links unten das Zeichen ‚1. Auflage‘ zu sehen?“ – eine konkrete, sichtbare Sache pro Frage.
5. **Zwei blaue Textlinks untereinander** plus „Preis kommt danach“ als Waisenzeile – klassisches KI-Layout. Lösung: „Weiß nicht“ als dritter, gleichwertiger grauer Knopf neben/unter Ja/Nein; „Selbst eintragen“ in ein „…“-Menü oben rechts; „Preis kommt danach“ entfernen (der Fortschritt „1 von 3“ reicht).
6. **Seltenheit und Zustand gehören nicht auf diesen Schritt**, und die Zustandskarte („NM“) wird von der unteren Leiste halb verdeckt. Lösung: auf diesem Schritt nur Frage + Antworten; Seltenheit/Zustand erst im Ergebnis.
7. **„In die Sammlung“ ist hier zu früh** – die Ausgabe ist noch unklar. Lösung: unten nur ein Fortschritt (3 Punkte) bis die Fragen beantwortet sind; Anzahl-Feld ebenfalls erst im Ergebnis.
8. Ja/Nein-Knöpfe (grau, 48 pt) sind gut; Höhe auf 52 pt und Schrift 17 pt halbfett erhöhen.

## 3 · Sammlung, Raster (`3-menue.jpg`)

- (a) eher ja
- (b) eher menschlich
- (c) **66 / 100**

Probleme und Lösungen:
1. **Kein Titel**: oben nur eine leere Fläche mit dünner Linie und dem Teilen-Symbol. Wirkt wie ein Fehler beim Scrollen. Lösung: großer Titel „Sammlung“ (34 pt fett) wie bei Profil und Wert, oder bei gescrolltem Zustand kleiner mittiger Titel 17 pt halbfett.
2. **Raster steckt in einer weißen Karte** auf grauem Grund – Karte in Karte, verschwendet je 16 pt Rand und wirkt eng. Lösung: Karte entfernen, Raster direkt auf den Grund (#F5F6F8), Kartenbilder mit Radius 10 und feinem Schatten (0 1 2 rgba(0,0,0,.06)).
3. **„Seite 1 … etwa 214–226 € (+1 ohne Preis)“** ist eine Statuszeile in 13 pt ohne Gewicht. Lösung: in die Kopfzeile verschieben („214 Karten · 214–226 €“) und „+1 ohne Preis“ als kleine Pille.
4. **Filter-Pillen**: aktive Pille „Alle“ in blassem Blau mit blauer Schrift wirkt farblos. Lösung: aktiv = Schwarz #0B0B0F mit weißer Schrift (passt zu den schwarzen Knöpfen), inaktiv weiß mit 1 pt Rand #E5E7EB, Höhe 34.
5. **Zustandsmarken (NM/EX/GD)** unten links auf jedem Bild sind gut, aber der Stern oben links und die „×4“-Marke oben rechts machen drei Markenarten. Lösung: Stern und Anzahl beide oben rechts in einer Pille bündeln.
6. Grauer Preistext „etwa 10–16 €“ und „kein Beleg“ – gut gedacht, aber „kein Beleg“ klingt technisch. Lösung: „Preis fehlt“ oder ein Strich „–“.
7. Abgeschnittene Namen: wohl Schrift-Nachbau; trotzdem zweizeilige Namen (13 pt) erlauben.

## 4 · Mein Ordner, Liste (`4-sammlung.jpg`)

- (a) eher ja
- (b) eher menschlich
- (c) **73 / 100**

Was gut ist: klare Hierarchie, großer Titel, sauberer Umschalter, Suchfeld, große dünne Summe, „Als Nächstes“-Karte mit Bild ist eine gute, menschliche Idee.

Probleme und Lösungen:
1. **Zwei Bildschirme für denselben Reiter** (Bild 3 und Bild 4, beide „Sammlung“) mit unterschiedlichem Aufbau. Lösung: eine Sammlung mit Umschalter Liste/Seiten; das Raster aus Bild 3 ist dann die Ansicht „Seiten“ bzw. die Ordner-Detailansicht.
2. **„Füllstand letzte Seite“ + Mini-Balken + „letzte Seite 4 von 9“** – drei Zeichen für eine Nebensache, schwer verständlich. Lösung: weglassen oder durch „120 Karten · 9 Seiten“ in der Unterzeile ersetzen.
3. **Ordner-Symbol** als dünnes Linien-Icon wirkt leer. Lösung: kleines Vorschaubild der Top-Karte (32 × 44 pt) statt Symbol.
4. **„Wie gerechnet?“** in 15 pt Schwarz mit Pfeil konkurriert mit der Summe. Lösung: 13 pt grau #6B7280 mit ⓘ, kein Pfeil.
5. **„Als Nächstes · Offene Karten: 1“** ist inhaltlich gut, aber der Doppelpunkt-Titel klingt nach System. Lösung: „1 Karte wartet auf dich“ und Unterzeile „Bestätigen, dann gibt es einen Wert.“
6. Abstand zwischen Suchfeld und Summenkarte (16) gleich wie zwischen den Karten – Gruppen fehlen. Lösung: nach dem Suchfeld 20 pt, zwischen Karten 12 pt, vor „4 Ordner“ 28 pt.

## 5 · Ergebnis Karte (`5-ergebnis.jpg`)

- (a) eher ja
- (b) eher menschlich
- (c) **74 / 100**

Was gut ist: Kopf-Karte mit Bild, Name, Set und „●●● Recht sicher“ ist klar und freundlich. Der Rat „Einzeln verkaufen lohnt sich knapp …“ ist menschlich und nützlich.

Probleme und Lösungen:
1. **Dreifach-Tabelle „Ecken / Kanten / Fläche“** mit Rasterlinien wirkt wie eine Tabellenkalkulation und ist eng (Text stößt an die Linien). Lösung: drei kleine Kacheln ohne Linien, je Wort oben (12 pt grau) und Bewertung darunter (15 pt halbfett), oder eine einzige Zeile „Zustand: Near Mint“ mit Pfeil zu den Details.
2. **„Geschätzt“ mit Scan-Symbol, „KI-Schätzung aus dem Foto ⓘ“ und „Echte Verkäufe ansehen ↗“** – drei Kleinzeilen um eine Zahl. Lösung: „Geschätzt“ streichen (die Spanne sagt es schon), Hinweis und Link in eine Zeile: links „Aus dem Foto geschätzt ⓘ“, rechts „Verkäufe ›“.
3. **„etwa“ vor einer Spanne** ist doppelt. Lösung: nur „10–16 €“.
4. **„Deutsch … ändern“** sieht aus wie eine Einstellungszeile in der Kopfkarte. Lösung: als kleine Pille „DE ▾“ neben den Set-Namen.
5. Unten werden Seltenheit und Leiste überdeckt; der Übergang ist hart. Lösung: weicher Verlauf (24 pt) von Grund zu transparent über der unteren Leiste.
6. Anzahl-Stepper und schwarzer Knopf sind gut; den Stepper auf 32 pt Höhe und weißen Grund mit Rand setzen, damit er leichter wirkt.

## 6 · Profil (`6-profil.jpg`)

- (a) eher ja
- (b) eher KI
- (c) **64 / 100**

Probleme und Lösungen:
1. **Kamera-Knopf fehlt in der Menüleiste**, dadurch klafft eine Lücke zwischen „Sammlung“ und „Wert“. Lösung: Knopf überall gleich anzeigen.
2. **„kein Wochenabo“** oben rechts ist ein seltsamer, negativer Hinweis. Lösung: entfernen.
3. **Abo-Karte**: „Premium ansehen“ als blauer Textlink mit zu viel Luft darunter (ca. 30 pt). Lösung: als kleiner schwarzer Knopf (Höhe 40, volle Breite) oder als Zeile mit Pfeil; unteren Innenabstand auf 16 pt.
4. **„Kosten pro Grading 35 € [− +]“** – Fachwort und Stepper für Geld wirken technisch. Lösung: Zeile „Grading-Kosten · 35 € ›“, Eingabe auf eigener Seite; Erklärung kürzen auf „Für die Rechnung ‚Lohnt sich Grading?‘“.
5. **„Fragen neu beantworten“** als blauer Link innerhalb der Sammlungs-Gruppe gehört nicht dorthin. Lösung: eigene Zeile mit Pfeil in einer Gruppe „Persönlich“.
6. **Lange Fußnoten** („Gilt sofort für diese App. Einige allgemeine Bereiche …“) wirken wie KI-Absicherung. Lösung: streichen.
7. Großer Leerraum über „Profil“ (ca. 70 pt). Lösung: wie iOS-Standard ca. 52 pt ab Statusleiste.

## 7 · Wert (`7-wert.jpg`)

- (a) eher ja
- (b) eher menschlich
- (c) **71 / 100**

Was gut ist: ruhige Summenkarte, grüner Zuwachs, Säulen mit einer betonten letzten Säule – modern und lesbar.

Probleme und Lösungen:
1. **Drei verschiedene Zahlen** (1.680–1.800 €, 1.120 €, +45 bis +80 €, +38 €) – man versteht nicht, was wozu gehört. Lösung: Diagramm-Kopf „Karten mit Marktpreis: 1.120 €“ streichen, stattdessen nur „+38 € seit August“ groß über dem Diagramm (22 pt halbfett, grün #16A34A).
2. **Säulen fast gleich hoch** – das Diagramm zeigt kaum etwas. Lösung: Y-Achse nicht bei 0 beginnen lassen oder Linie statt Säulen, Höhe 160 pt; Achsenbeschriftung rechts weglassen, nur Wert der letzten Säule beschriften.
3. **Lavendel-Säulen** (#DDE0FB) wirken blass-pastell, eher Vorlage. Lösung: frühere Säulen in neutralem Grau #E6E8EE, nur die aktuelle im Akzent.
4. **„Seit Kauf etwa +45 € bis +80 €“** – Spanne bei einem Gewinn ist schwer lesbar. Lösung: „+60 € seit Kauf“ mit ⓘ zur Spanne.
5. „Wert nach Art“ wird von der Leiste verdeckt – nur Nachbau, aber den Verlauf wie bei 5 einsetzen.

## 8 · Ergebnis Münze (`8-muenze.jpg`)

- (a) ja
- (b) menschlich
- (c) **79 / 100** – **bestanden**

Was gut ist: runder Platzhalter für die Münze, klare Kopfkarte, die Erhaltungsstufen-Tabelle mit „Sehr schön · deine“ in Fettdruck ist der beste Einzelbaustein der ganzen Reihe – sofort verständlich, ehrlich, menschlich.

Restpunkte:
1. „Wert“ als kleine Überschrift über „3–5 €“ ist überflüssig. Lösung: streichen.
2. „KI-Schätzung aus dem Foto ⓘ“ + „Echte Verkäufe ansehen ↗“ zusammenlegen (wie bei 5).
3. Anzahl-Stepper fehlt hier, bei der Karte ist er da. Lösung: einheitlich in beiden Ergebnissen.
4. Kopfzeile „Deutschland · 2006 · Prägezeichen A“ bricht unschön um. Lösung: „Deutschland 2006 · A“ in einer Zeile.
5. „deine“-Pille: Grund #EEF0FF statt Grau, damit sie als Markierung zu deinem Stück erkennbar ist (einziger Akzent-Einsatz auf diesem Bildschirm).

---

## Gesamt

| Bildschirm | (a) | (b) | Punkte | Bestanden |
|---|---|---|---|---|
| 1 Start | eher ja | eher KI | 70 | nein |
| 2 Ausgabe | eher nein | KI | 52 | nein |
| 3 Sammlung Raster | eher ja | eher menschlich | 66 | nein |
| 4 Mein Ordner | eher ja | eher menschlich | 73 | nein |
| 5 Ergebnis Karte | eher ja | eher menschlich | 74 | nein |
| 6 Profil | eher ja | eher KI | 64 | nein |
| 7 Wert | eher ja | eher menschlich | 71 | nein |
| 8 Ergebnis Münze | ja | menschlich | 79 | ja |

**Gesamtpunktzahl: 69 / 100. Bestanden: 1 von 8.**

Der Grundton stimmt bereits (heller Grund, weiße Karten, dünne große Zahlen, schwarze Hauptknöpfe). Was die Bildschirme noch nach KI aussehen lässt, ist fast immer dasselbe: lose Kleinzeilen und blaue Textlinks rund um jeden Baustein, Erklärsätze statt Bilder, und kleine Unstimmigkeiten zwischen Bildschirmen.

## Top 8 Verbesserungen (nach Wirkung)

1. **Blaue Textlinks und lose Kleinzeilen abbauen.** Pro Bildschirm höchstens ein Textlink; alles andere als Zeile mit Pfeil in einer Karte, als Pille oder streichen (Start, Ausgabe, Ergebnis, Profil).
2. **Ausgabe-Bildschirm neu bauen: Bild zuerst.** Dein Foto und Vergleichsbild nebeneinander, eine konkrete Frage, drei Antworten (Ja / Nein / Weiß nicht), nichts anderes auf dem Schritt; „In die Sammlung“ erst danach.
3. **Bilder in jede Liste.** „Zuletzt bestimmt“ und die Ordner-Liste mit Vorschaubildern statt reinem Text bzw. Linien-Symbol.
4. **Zahlen überall gleich und ohne „etwa“ vor Spannen.** Gesamtwert auf Start, Ordner und Wert identisch; Unsicherheit über Grau statt über Wörter zeigen.
5. **Sammlung vereinheitlichen.** Ein Reiter, ein Aufbau: Titel „Sammlung“, Umschalter Liste/Seiten; Raster ohne umgebende Karte direkt auf dem Grund.
6. **Menüleiste festigen.** Kamera-Knopf auf jedem Reiter (fehlt im Profil), blauen Strich unter dem aktiven Reiter entfernen, aktiv = gefülltes Symbol in Schwarz.
7. **Wert-Diagramm aussagekräftig machen.** Eine Kernzahl („+38 € seit August“), Säulen grau mit nur der aktuellen im Akzent, Achse nicht bei 0, Achsentexte weg.
8. **Startbildschirm füllen und ordnen.** Eine Aktionskarte „Karte fotografieren“ mit Gratis-Pille, Umschalter Karte/Münze unter den Namen, unten keinen ungenutzten Leerraum.

## Meinung zum Akzent (#3B4CF5 mit fast schwarzen Knöpfen)

Schwarze Hauptknöpfe sind richtig – genau das macht Cal AI und es wirkt erwachsen. Das Blau #3B4CF5 ist dagegen ein sattes Indigo-Ultramarin, sehr nah an den Standardfarben von Web-Baukästen und KI-Oberflächen (Tailwind-Indigo, viele Chat-Apps). In Verbindung mit vielen blauen Textlinks ist es der stärkste einzelne Grund, warum die Bildschirme „nach Vorlage“ aussehen. Außerdem gibt es damit zwei Hauptfarben (Schwarz für Handlungen, Blau für Links und Daten), die miteinander konkurrieren.

Empfehlung: Schwarz bleibt die Handlungsfarbe. Den Akzent nur noch für Daten und Auswahl einsetzen (aktuelle Säule, Seltenheitsbalken, „deine“-Markierung), nicht mehr für Links – Links werden schwarz mit Pfeil. Wenn der Akzent eigener wirken soll, Farbton verschieben: entweder ein kühleres, helleres Blau mit etwas Grün (z. B. #2F6BFF) oder ein frisches Smaragd/Petrol (z. B. #0FA37F), das zu „Wert/Geld“ passt und sich klar vom Gewinn-Grün absetzen müsste (dann Gewinn in Schwarz mit „+“ zeigen). So wird der Akzent seltener, aber erkennbarer – und die App wirkt weniger wie ein Standard.

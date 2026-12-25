# Folenda: Meisterentwurf der Hauptseiten, Runde 3 (gebaut)
**Neu in Runde 3, gilt vor allem Folgenden:** 01 Aussage oben, Papier 308 breit, Datum 30. 02 „Importieren“ als Pille mit Wort, Vorschauen 107 × 59 auf den Papierkopf zugeschnitten, drei Spalten, „Frist eintragen“ unter der Mappe. 05 ohne Papierausschnitt, nach Jahren, jede Zeile mit Pfeil. 06 höchstens fünf Papiere, Klammer 182 breit, „Gratis bleibt: …“. 07 in den Größen der App (Obergrenze AX2 bleibt), Erinnerungsdatum ganz sichtbar. Ausweise mit neutraler Fläche statt Porträt.

Bilder in `bilder/`, Übersicht `tafel.png`, Maße in `entwurf.html`. Alle Beispieldaten stehen dort in EINEM Objekt (`AKTE`, Quelle `quelle/daten.js`); Fristtage, Erinnerungen, Resttage und Zählungen werden daraus gerechnet. Heute ist der 11.01.2027 (wie `AppClock.demo`). Messung: `node quelle/mess.js`. Maße in pt für 393 × 852. BAU.md gilt weiter, wo hier nichts anderes steht.

## Der eine Gedanke
**Eine Klammer je Seite: das echte Papier, darin die eine Zeile, daneben groß und dünn das Datum.** Überall dieselbe Reihenfolge: Name und Verb, darunter Datum.

| Bild | Satz in drei Sekunden | Große Stelle |
|---|---|---|
| 01 Einstieg | Folenda findet Fristen in Ihren Papieren. | Brief mit Klammer, Aussage direkt über dem Knopf |
| 02 Akte | Hausrat bis 15. Februar kündigen; darunter alle Papiere. | Datum |
| 03 Ablegen | Diese Frist habe ich gefunden, bitte vergleichen und ablegen. | Datum |
| 04 Abgelegt | Haftpflicht ist abgelegt, Folenda erinnert am 3. Dezember 2027. | Papier, dann Erinnerungsdatum |
| 05 Fristen | Hausrat zuerst; beim Auto fehlt eine Frist; der Rest kommt später. | nächste Frist |
| 06 Bezahlseite | Alle meine Papiere, ohne Grenze. | Fächer mit Klammer |
| 07 größte Schrift | wie 02 | Datum |

Stand der Daten: 02, 03, 07 vor dem Ablegen (10 Papiere), 04, 05, 06 danach (11 Papiere, noch 4 gratis).

## Was die drei Urteile verlangten
| Punkt | Lösung |
|---|---|
| 04 „vollständig“ (alle drei) | „Haftpflicht ist abgelegt“, darunter das Erinnerungsdatum groß |
| 05 zu voll, Klammern ungleich (alle drei) | ein großer Eintrag mit Klammer; Folgeeinträge Name, Datum 25 und Vorschau 62 × 44 ohne Klammer. „Frist fehlt, Eintragen“ steht direkt darunter |
| 01 Strom mit 3 Monaten (rechtlich falsch) | 1 Monat, Laufzeit 1 Jahr: Brief 02.12.2026, Laufzeit bis 31.12.2027, kündbar bis 30.11.2027 (§ 309 Nr. 9 BGB). Bewusst nicht 31.12.2028: das wären ab Vertragsschluss mehr als zwei Jahre |
| 03 Prüfhinweis, Datum änderbar, erste Zeile ohne Beschriftung | „Bitte mit dem Papier vergleichen.“ (Text `name.compare` gibt es schon), Winkel am Datum, Zeile „Papier“ |
| 04 Textreste hinter der Klammer | hinteres Blatt schaut nur mit leerem Rand hervor |
| 02, 06 Platzhalterfigur, gleichförmige Papiere | Ausweis und Pass als Karte mit weich gezeichnetem Graustufen-Porträt (erfunden, keine echte Person); jedes Papier mit eigenem Kopf, eigener Farbe und Schrift |
| 02 Importieren im Raster | runder Knopf 44 oben rechts, VoiceOver „Importieren“, gleiches Menü wie heute |
| 06 Kanten hinter dem Fächer, zu viel Text | Fächer spiegelgleich um das vorderste Blatt, unten auslaufend; drei Textzeilen |
| 07 Leiste wächst nicht mit | wie bei iOS; langes Drücken zeigt sie groß, gibt es schon (`RootView.swift:234`) |

## Feste Bedeutungen
- Violette Klammer: genau diese Stelle steht im Papier, höchstens einmal je Seite. Violette Fläche: Scannen. Sonst kein Violett.
- Rot: Frist fehlt, abgelaufen oder höchstens 7 Tage. Schwarz gefüllt: der eine Schritt weiter.

## Maße
- Rand 20. Runder Kopfknopf 44, Oberkante 59. Titel 32, auf 01 34. Hauptknopf 56, unten 38.
- Datum Hanken Light: 68 (02), 60 (03, 05), 44 (04), 40 (01), 25 (05 Folgeeinträge), 112 (07, Kurzform „15. Feb“). Jahr nur, wenn nicht das laufende; auf 01, 03, 04 immer.
- Klammer immer gleich gebaut: weiße Platte mit Tönung 7,5 %, volle Breite 369 × 48, Schenkel 11, Strich 3, Ecke 6. Verkleinert (04: 298 × 38, 06: 250 × 36): Schenkel 7, Strich 2,25. Text beidseitig 22 (verkleinert 13 bis 14) eingerückt.
- 02: Vorschau 76 × 54, Radius 5; zweites Papier dahinter mittig, 88 %, 9 höher, nichts gedreht. Vier Spalten, Reihenabstand 20.
- 03: Papier 353 × 318, läuft unten auf 38 weich aus. Zeilen 48, Beschriftung 88.
- 05: Klammerblock 102 hoch, fehlende Frist 44, Folgeeinträge je 66.
- 06: vorderes Blatt 150, dahinter je drei links und rechts um 6,4°, 12,7°, 19° (Drehpunkt 420 unter der Oberkante), unten 18 % auslaufend. Tarife 64.
- Leiste 98: Scannen 60 × 32, 8 Luft nach oben, alle Beschriftungen auf einer Grundlinie.
- Farben unverändert nach BAU.md.

## Belege im Code (Ordner `Apps/Hausakte/Sources`)
- 15 Papiere gratis: `Model/DocStore.swift:11`, Sperre `:62`. Alle Notfallmappen nur mit „Voll“: `Views/EmergencyView.swift:35`. Fristen ohne Bezahlprüfung: `Views/DeadlinesView.swift`. Preise 9,99 € und 19,99 €: `Recipe.swift` und `Views/FullAccessView.swift` (`current`), echte Beträge kommen von Apple.
- Erinnerung 28 Tage vor Kündigung, 90 vor Ablauf, 30 vor Prüfung: `Model/Models.swift` (`defaultLeadDays`). Datum, Menü für Mappe, Person und Vorlauf: `Views/FilingView.swift`. Import Fotos und Dateien: `Views/ArchiveView.swift` (`importMenu`).
- „Gelesen wird direkt auf dem iPhone“: kein KI-Dienst, `Recipe.swift` (`appID`), `Logic/Scanning.swift`.

## Bewegung (bei „Bewegung reduzieren“ sofort im Endzustand)
- 01, 03: Papier öffnet sich, Klammer fährt zu (0,3 s), dann erscheint das Datum. Beim Lesen ist der Platz für Papier und Datum schon frei, nichts springt.
- 03 nach 04: Das Papier schrumpft von 353 auf 280 und dreht sich in 0,35 s auf −1,5°, das vorhandene schiebt sich dahinter; dann Überschrift. Ein leichter Stoß beim Auflegen (`Haptics.success`, wie heute).
- 02 nach Mappe: Der Stapel öffnet sich in die zwei Spalten (`matchedGeometryEffect`, 0,3 s).
- 06: Fächer geht einmal in 0,5 s auf.

## Was sich im Code ändert
- **`Paper.swift`**: neu `PaperPreview(doc, width)`: Kopf der ersten Seite im Verhältnis 76 : 54. Weißen Rand vorher abschneiden, denn `PDFMaker.pdf` setzt jeden Scan auf A4 (`Scanning.swift:137`), Ausweise wären sonst kleine Karten auf leerem Blatt. Neu `PaperPile` (höchstens zwei) und `PaperFan` (sieben neueste Papiere; bei 3 bis 6 so viele wie da sind, darunter Musterpapiere mit „Beispiel“). Vorderstes Blatt: das neueste mit Fundstelle; gibt es keins, ohne Klammer.
- **`FoundLayout`**: `.top` beginnt immer am Blattrand, der Briefkopf ist ganz. Auf 03 unten Verlauf statt Kante.
- **`WelcomeView`**: Satz des Beispiels von `q.sample` trennen: Strom „Kündigungsfrist 1 Monat zum %@“. `WelcomeSample.make` nimmt heute den 31.12. des NÄCHSTEN Jahres; künftig das laufende Jahr, ab November das nächste. Briefdatum, Lieferbeginn und Laufzeit müssen dazu passen (höchstens zwei Jahre ab Briefdatum). `q.sample` mit 3 Monaten bleibt für Hausrat und Haftpflicht. Für die anderen sieben Sprachen ebenfalls 1 Monat.
- **`ArchiveView`**: Reihenfolge Frist, Erinnerung, Suche, Mappen. `importMenu` bleibt oben rechts, rund 44. `folderList` als `LazyVGrid`, feste Reihenfolge statt `foldersByNeed`. `nextHead`, `allRow`, `recentList` entfallen. Bei Suche rückt das Feld unter den Titel. VoiceOver der Mappe nennt weiter den Stand.
- **`FilingView`**: rundes X („Verwerfen“, Rückfrage bleibt). Datum mit Winkel, darunter immer der Hinweis zum Vergleichen, die Rechenzeile entfällt (steht in der Klammer). Zeile „Papier“ mit Titel und Absender, zweizeilig erlaubt. „Mappe“ öffnet Mappe und Person zusammen.
- **Neu `FiledView`** nach `file()`: Überschrift „%@ ist abgelegt“ mit dem ersten Titelteil. „Folenda erinnert Sie am“ und Datum NUR, wenn sie wirklich geplant ist (`ReminderStatus.on` und `ReminderPlanner.date`); sonst `ReminderLine` mit „Einschalten“ oder „Erlauben“, ohne Datum. Papier ohne Frist: nur die Überschrift, bei erwarteter Frist „Frist fehlt, Eintragen“. Nie „vollständig“.
- **`DeadlinesView`**: erste Frist groß mit `FoundLine`, `missingList` direkt darunter, danach Folgeeinträge ohne Jahresköpfe. Abgelaufenes bleibt ganz oben. Mehr als zwei fehlende: zwei zeigen, dann „Alle %d“. Listen zeigen den ersten Titelteil, den Absender nur, wenn zwei Papiere sonst gleich hießen. Unsicher gelesene Fristen behalten „Bitte prüfen“ in Rot. Sind Erinnerungen aus oder unvollständig geplant, steht `ReminderLine` unter dem Titel. „noch 5 Wochen“ nur bei der nächsten Frist (bis 13 Tage in Tagen, bis 59 in Wochen, dann Monate).
- **`FullAccessView`**: `places` wird `PaperFan`; `access.full`, `access.free` und `paywall.places` durch die drei Zeilen ersetzt. Keine freien Plätze mehr: „Die 15 kostenlosen Plätze sind belegt, mit Folenda Voll passen beliebig viele Papiere dazu.“ Bei Einmalkauf wechseln Bedingung und Knopf wie heute. Kleine iPhones: Fächer 170 hoch, danach rollt die Seite.
- **`DemoPaper`**: neue Köpfe und Farben je Papier wie in `quelle/docs.js`, Porträts als kleine Bilder ins Testpaket, Beleg als schmaler Bon („Halmbeck“, erfunden), Garantiezeile „Garantie 24 Monate ab 19.03.2025“.
- **`Brand.swift:10`**: `Typo.largest` ist heute `.accessibility2`, damit wächst die Schrift nur aufs Doppelte. Für 07 muss sie auf `.accessibility5`; das betrifft alle Seiten und gehört einzeln geprüft.

## Größte Schrift (07, AX5: Fließtext 53, Titel 60)
Reihenfolge wie 02, alles rollt; danach folgen Suche und Mappen als Zeilen, „Frist fehlt“ unter dem Mappennamen. Das Zitat ist 44, damit „Kündigungsfrist“ ohne Trennung passt (`Typo.fitting`). 04: ohne Papiere. 05: Folgeeinträge ohne Vorschau, „Eintragen“ unter dem Namen. 06: ohne Fächer, Preise direkt unter dem Titel.

## Fehler aus geraet4.md
| Befund | Lösung |
|---|---|
| 02/41 Briefkopf durchgeschnitten | beginnt am Blattrand (Bild 03) |
| 05 Klammer fehlt fast | nächste Frist groß mit Klammer |
| „noch 824 Tage“ | Resttage nur noch bei der nächsten Frist, in Wochen |
| 04/45 zwei Linien über dem Knopf | keine Linie nach der letzten Zeile, Knopflinie nur bei rollendem Inhalt |
| 07 Kontaktseite angeschnitten, Schatten abgeschnitten | Notfallmappe: Deckblatt 138, übrige Seiten 33 breit ganz sichtbar; Schatten mit `scrollClipDisabled()` |
| 08 leerer Start | Bühne von Bild 01, „Legen Sie Ihr erstes Papier ab“, violetter Knopf, Importieren; kein „fehlt“, solange eine Mappe leer ist |
| 03 Namensfrage | „‚rn‘ und ‚m‘ sehen sich ähnlich. Was steht im Papier?“ |
| 36 fr winzige Papiere | Fächer, vorderes Blatt mindestens 120 |

## Messung
101 Texte: kleinster Kontrast 5,08; alle Tippflächen mindestens 44; kein Text kleiner als 11 außerhalb der Papiere; keine sichtbare Überlappung. Das Skript nennt noch Zeilenkästen der großen Datumszahl (optische Bündigkeit, sichtbar 6 bis 9 Luft) und auf 07 den gewollten Anschnitt.

## Offen
- Porträts sind gezeichnet, stark vergrößert erkennbar; in den gezeigten Größen (höchstens 28 hoch) wirken sie wie Kartenfotos.
- Nur Deutsch und nur hell gezeichnet; Dunkel, lange Sprachen und kleine iPhones sind beim Bau zu prüfen.

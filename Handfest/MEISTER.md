# Metriva (Handfest): Meisterentwurf „Maßband“

Quelle: `quelle/` (`daten.js` = einzige Datenquelle, `seiten.js`, `seiten.css`, `raum.py` = Raumbild, `bau.js` baut alles, `pruefen.js` misst und rechnet nach). Ergebnis: `entwurf.html`, `bilder/`, `tafel.png`. Codestellen: `Apps/Handfest/Sources`. Heute = Do 10.12.2026.

## Leitidee
Ein Maßband misst alles. Waagerecht misst es Meter (Wand), senkrecht Tage (Geld). Was gemessen oder bezahlt ist, wird Limette. Die Startseite ist kein Diagramm mit Liste darunter mehr: **Das Maßband ist die Liste.**

## Ein Satz je Seite
| Bild | Satz | groß | gestrichen |
|---|---|---|---|
| 01 Einstieg | Maße eintippen, Angebot fertig. | der Raum mit der grünen Wand | Rechenzeilen, Angebotssumme |
| 02 Rechnungen | So viel steht aus, und Lenz ist 9 Tage zu spät. | Maßband mit rotem Rückstand | Säulenbild, Gruppentitel, doppelte Beträge |
| 03 Aufmaß | 4,80 mal 2,50 minus Tür sind 10,11 m². | die Wand | Endmaße an der Skizze (stehen im Feld), „− 1,89“ in der Tür (dort steht „Abzug“, gestrichelt, weil die Lage nicht gemessen ist), „Entfernen“ |
| 04 Senden | Das geht an die Bäckerei Krüger. | Betrag, dann ein lesbarer Auszug; „Ganze Rechnung ansehen“ öffnet das Blatt | verkleinertes Blatt, grauer Grund, Schatten |
| 05 Bezahlt | Lenz hat bezahlt. | der grüne Block | Bogen, Pfeil, gestrichelte Säule |
| 06 Angebote | Zwei Angebote warten, zwei sind zugesagt und können berechnet werden. | Summe und Maßband | zweites „warten auf Antwort“, Achse über der Liste |
| 07 Bezahlseite | Rechnungen wie diese, ohne Limit. | Beispielrechnung vor der Wand | drei Haken-Zeilen, zweites „ohne Abo“ |
| 08 Größte Schrift | wie 02 | Betrag, Datum und erste Rechnung | Datum steht über dem Namen statt am Band, Suche bleibt |
| 09 Dichte Termine | Drei am selben Tag, einer am nächsten, 62 Tage zu spät | Regeln am Band | |

## Eine Bedeutung je Zeichen
Limette: gemessen (03, 01, 07) oder bezahlt (05), nie Knopf, nie Schrift. Rot: nur Tage über dem Ziel und fehlende Angaben. Schwarzer Balken am Band: Betrag, Länge im Verhältnis zum größten. Gestrichelter Balken: noch nicht gesendet. Schwarze Kapsel mit Linie: Heute. Schwarze Pille: die eine wichtigste Handlung. Pille mit Rand: weitere Handlung. Runder grauer Knopf 44: Kopfzeile, überall gleich.

## Maße (393 × 852)
- Rand 20. Titel 34/40 SemiBold bei y 60. Große Zahl Light 62/66 bei y 108, x 17. Unterzeile 17/22 bei y 175. Aussage (01, 05) Light 46/50. Hauptknopf 56 hoch, Pillen 44, Kopfknöpfe 44 bei y 56 bis 58.
- **Maßband:** x 0 bis 70, Beginn y 228, Grund #EEF0F3. Tagesstrich 9, Montag 15, je 1 pt, an der rechten Kante. Datum 15 SemiBold bei x 20. Balken 6 hoch (rechts neben der Unterzeile einmal erklärt: „Länge = Betrag“) ab x 70 bis höchstens x 373. Text ab x 84: Name 17/22 Medium 11 pt unter der Balkenmitte, Betrag rechts mit gleich breiten Ziffern, darunter 15/20.
- **Rückstand:** roter Streifen, 10 breit, vom Fälligkeitstag bis Heute, ein weißer Strich je Tag. Name und Tage stehen darin, „Erinnern“ 66 pt unter der Balkenmitte.
- **Heute:** Kapsel 62 × 26 bei x 10, Linie 1,5 über die ganze Breite. 02 und 05: y 424 und 19 pt je Tag. 06: y 242 und 8 pt je Tag.
- 03: 68 pt je Meter, Wand bei x 46, y 130. Zahl 64 Light. Felder 76 × 48, Radius 14, Ziffern 22.
- 04: Auszug in der Schrift der App (Name und Betrag 17, Menge 15), bis vier Positionen, sonst drei und „und 3 weitere Positionen“.
- 07: Bild 312 hoch, Karte 268 × 228 bei x 20, y 66, Radius 20, ohne Schatten, ganz auf der grünen Wand.

## Farben
Wie `AppRecipe.Palette`. Neu: Band #EEF0F3 (dunkel #1C1E24), Striche #8A919C (dunkel #6B7280), Linie #E4E7EB. Dunkel: Heute-Kapsel, Balken und Knopf hell mit dunkler Schrift; Limette und Rot wie bisher. Raumbild dunkel: dasselbe Bild, Verlauf nach #0B0B0F, Helligkeit −12 %.

## Regeln für echte Daten (02, 06)
- Reihenfolge ist immer das Datum. Eine Haltestelle ist nie niedriger als ihr Inhalt (rund 72, mit „Erinnern“ rund 126); reichen die Tage nicht, dehnt sich das Stück und die Tagesstriche verteilen sich gleichmäßig: ein Strich bleibt ein Tag. Lücken über 12 Tage sind auf sechs Tageshöhen gestaucht, ohne Striche, mit „⋯“. Unter „Heute“ bleiben mindestens 40 frei.
- Mehrere Überfällige: der rote Streifen beginnt beim ältesten, jede hat ihren Balken und ihr „Erinnern“; schwarz ist nur der Knopf der ältesten, die anderen haben den Rand.
- Mehrere am selben Tag: ein Datum, Balken und Zeilen untereinander.
- Nicht gesendete stehen gestrichelt an ihrem künftigen Fälligkeitstag, zählen nicht in die große Zahl und nicht für die Balkenlänge der anderen. Liegt der Tag schon zurück, stehen sie direkt unter Heute.
- „Zuletzt bezahlt“ und „Storniert“ folgen nach dem Ende des Bandes als gewöhnliche Zeilen wie bisher. Nichts offen: Band mit Heute und „Alles bezahlt, nichts steht aus“. Suche: flache Liste wie bisher.
- 05: Der grüne Block reicht vom Fälligkeitstag bis Heute, mindestens 132, höchstens 171 hoch (danach gestaucht mit „⋯“). Am Tag selbst oder früher bezahlt: 132 hoch über Heute, Text „genau am Fälligkeitstag“ oder „3 Tage vor Fälligkeit“, ohne Datum am Band.

## Bewegung
02: Band rollt in 0,4 s von oben ein, danach wachsen die Balken 0,3 s. 05: Startbild ist genau 02; der rote Streifen wird in 0,5 s von oben nach unten Limette und öffnet sich in 0,25 s nach rechts zum Block, dann der Haken und die Erfolgs-Haptik. „Fertig“ schließt den Block, das Band rückt nach. 03: Wand folgt jeder Eingabe in 0,2 s. „Bewegung reduzieren“: sofort das Endbild, weich eingeblendet.

## Rechnung (04), geprüft
Der Auszug zeigt genau die Zahlen des Dokuments, das verschickt wird (`SendExcerpt` aus `DocumentSums`); PDF, XRechnung, Steuer und Pflichtangaben bleiben unverändert. 10,11 × 78,00 = 788,58; + 189,00 + 35,00 = 1.012,58; 19 % = 192,39; Summe 1.204,97 €. „17 von 17“ zählt `Checklist.check` mit XRechnung.

## Was sich im Code ändert
| Seite | Datei / Ansicht |
|---|---|
| Band | neu `Views/Billing/TapeList.swift`; ersetzt in Rechnungen `DayScale`, in Angeboten `OfferRuler`, `OfferStrip`, `OfferAxis`. `TapeModel` rechnet Tage, Bündel, Mindesthöhen und Stauchung |
| 01 | `BusinessPlanView.swift` `WelcomeSheet` weicht der eigenen Seite `WelcomePage`: Bild `raum.jpg` (3-fach) in `Assets.xcassets`, darüber Zahl und Skala als echte Schrift. Der Kern bleibt unverändert |
| 02, 08 | `InvoiceListView.swift` `summary`, `section`, `overdueRow`, `link`: Überfällig, Offen, Noch nicht gesendet gehen im Band auf |
| 03 | `MeasureSheet.swift` `partRow`: eine Zeile je Fläche mit Ergebnis; `WallSketch.swift`: Endmaße und `drawDeduction` weg, Laibung 5 pt oben und links in der Öffnung. Entfernen: Wischen, langer Druck, Vorlesehilfe-Aktion; außerdem eine leere Zeile beim Verlassen. „netto“ unter den Betrag |
| 04 | `SendView.swift`: Auszug statt Bild des PDFs; `LetterPDF.swift` inhaltlich unverändert |
| 05 | `PaidView.swift`: `PaidHop` entfällt, nutzt das Band |
| 06 | `OfferListView.swift` `waitingRow`, `acceptedRow` |
| 07 | `MetrivaPaywall.swift` `WallToInvoice` (Bild `wand.jpg`, Rechnung mit MwSt. und Brutto), `headline`, `benefits` |
Nicht gezeichnet, weil es die App nicht kann: „Nachfragen“ bei Angeboten (geraet4 Nr. 1). Wäre ein eigener Auftrag.

## Belege für die Bezahlseite
3 Dokumente und 3 Fotovorschläge gratis: `APP.md`, `Recipe.swift` `freeScans: 3`. Aufmaß und XRechnung sind auch ohne Abo da und werden deshalb nicht als Plus-Vorteil verkauft. 134,99 / 12 = 11,25; 12 × 12,99 − 134,99 = 20,89. Probe bis 17.12.2026. Preise und Probezeit kommen weiter von Apple; der Satz zur Erinnerung (`paywall.trialNote`) bleibt, wenn Mitteilungen erlaubt sind.

## Fehler aus geraet4 und wie sie wegfallen
- 02 „4,80 m“ ragt über die Wand: Endmaße stehen nur noch im Feld, an der Skala nur ganze Meter.
- 07 doppeltes „warten auf Antwort“, Balken fern der Achse, „30.11.“ über dem Rand: ein Band, Datum immer bei x 20, Vergangenes entfällt.
- 10 Nutzen nach oben, Kostenloses eine Zeile: so gebaut.
- 13, 16, 19 gerollter Text unter der Statusleiste: Kopfzeile fest mit deckendem Grund bis y 108 und Haarlinie nur, solange gerollt ist.
- 03/04/22 Datumsschreibweisen: in der App überall ohne führende Null; PDF und XRechnung unverändert.
- 09 IBAN: Vierergruppen über einen gemeinsamen Formatierer. 10/20 „12 m²“ gegen „12,00 m²“: Flächen immer mit zwei Stellen.
- 23 „35 €“ und „70 €“: Zahlen an die Enden der Skala, gewählter Preis an den Strich (nicht neu gezeichnet).

## Größte Schrift
Text 53, Neben 48, Betrag 72, Band 28 breit, Rückstandsstreifen ohne Tagesmaßstab, aber mit einem Strich je Tag. Kapsel „Heute“ 56 hoch. Alles rollt, der Knopf „Erinnern“ gehört zur Zeile. Die Leiste wächst wie in iOS nicht mit.

## Raumbild
Eigenes Modell, gerechnet mit Blender (`raum.py`, keine fremden Bilder oder Texturen). Rückwand genau 4,80 × 2,50 m, Tür 0,90 × 2,10 m, frontal, 70 pt je Meter, damit Zahl und Skala exakt sitzen. Aufruf: `python raum.py aus.png wide 1179 1470 40 330` (nah: `nah 1179 960 64 290`), danach `jpg.py`, `node bau.js`.

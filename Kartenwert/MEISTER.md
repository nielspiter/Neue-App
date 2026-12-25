# Valtago (Kartenwert): Meisterentwurf, Runde 2

> **Stand Meisterbau 25.12.2026 (gilt vor allem Älteren unten):** 5 Mark ist eine eigene Angabe über 6 €, zusammen 229 €, 8 Stück. Bildfläche = Preis mal Anzahl, Münzen mit gleicher Fläche, keine Stapel. Namen und Beträge stehen unter den Stücken, mehrfache tragen „2×“. Ergebnis: zwei Rückseiten, Skala „Letzte 30 Tage“, Zustand mit „Ändern“, Platz nach Wert. Alter Stand: `runde2/`. In die App eingebaut (`ValueWall.swift`, `WelcomePage.swift`, `RevealedCard`, `BinderBook`, `CardPaywall`).

Leitidee: **Verdeckt heißt noch nicht bestimmt** (blaue Rückseite) und **so groß wie ihr Wert** (Bildfläche = Preis je Stück, mehrfache Stücke als Stapel). Beides trägt jetzt auch das Ergebnis.
Bauen: `bau.sh` (Daten `daten.js`, Seiten `seiten.js`, Stil `stil.css`, Fotos `szenen/`), Messen: `node pruef.js`. Maße in pt, 393 × 852. Schrift im Bild Inter, in der App SF Pro. Alter Stand: `runde1/`.

## Ein Satz je Seite
| Bild | Satz | Groß |
|---|---|---|
| 01 Einstieg | In deinem Karton liegen Karten und Münzen, fotografier sie. | aufgedeckte Karte zwischen verdeckten, Münze daneben |
| 02 Start | Deine 8 Stück sind 235 € wert, am meisten der Leuchtturm. | Bilder in Wertgröße |
| 03 Kamera | Karte in den Rahmen, auslösen. | Karte im Rahmen |
| 04 Ergebnis | Aufgedeckt: Vulcanus, 58 €, gilt für deine. | Karte auf dem verdeckten Stapel, 58 € |
| 05 Sammlung | Auf Seite 13 stecken 4 Karten, 5 fehlen. | Ordnerseite |
| 06 Bezahlseite | Fünf sind aufgedeckt, Premium deckt den Rest auf. | Fächer |
| 07 Start, größte Schrift | wie 02, untereinander, rollt | |

## Daten (eine Quelle: `daten.js`, Heute 25.12.2026)
Pharos Ignis 96, Vulcanus 58, Lacus Stella 2 × 21, 5 Mark 12, Ventus Viridis 3 × 9: zusammen 235 €, 8 Stück, 5 Bestimmungen. Vor dem Foto der fünften steht „1 gratis“, danach sind 5 von 5 verbraucht. 4 Solara-Karten von 180, Seite 13 von 20. Probe 7 Tage, Abbuchung 1. Januar 2027, Erinnerung Tag 5. Summe, Rang, Seite und Daten werden gerechnet.
Für echte Gerätefotos `ScreenshotSupport.samples` und `freeSampleNames` auf diese fünf Stücke umstellen (eine Reihe für alle Bilder). Dort heißt die Quelle bei den erfundenen Karten weiter „Beispiel-Datenbank“; das Bild 04 zeigt den echten Fall TCGdex.

## Am Code geprüft
| Aussage | Fundstelle |
|---|---|
| Quellen: Scryfall (Magic), TCGdex (Pokémon), YGOPRODeck (Yu-Gi-Oh!); sonst kein Marktpreis | `LivePrices.swift`, `isSupported`, `fetch` |
| Spanne nur bei TCGdex: kleinster und größter Wert aus Marktpreis und Schnitt von gestern, 7 und 30 Tagen; deshalb „30 Tage“ in der Mitte. Ohne Spanne entfällt die Skala | `LivePrices.tcgdexPrice` (avg1, avg7, avg30), Text `price.range.note` |
| Stand der Quelle, sonst „abgerufen am“ | `LiveQuote.stamp` |
| Marktpreis gilt für gut erhaltene Karten, „fast neu“ zählt dazu | `price.market.single`, `CardCondition.isLikeNew` |
| Münzen und Sportkarten haben keinen Marktpreis, nur die eigene Angabe (5 Mark: 12 € selbst eingetragen) | `Coins.swift` (`ownPrice`), `price.unknown.coin`, `isSupported` |
| Summe rechnet Preis × Anzahl | `Valuation.summary` |
| 5 gratis, 7 Tage Probe, 29,99 € und 5,99 € | `Recipe.config`, `AppConfig` (Vorgabe Jahrespreis) |
| Gezählt wird jede erfolgreiche Auswertung, Karte wie Münze; die Anzahl kostet nichts extra | `AccessGate.recordSuccessfulScan`, `Stepper` in `CardResultView` |
| Erinnerung nur, wenn erlaubt | `Reminders.trialReminderDay`, `paywall.trialNote.ask` |

## 04 Ergebnis (`CardResultView`, `CardHeader`, `PriceBlock`, `PriceScale`)
- Karte 208 ab x 20, y 116. Dahinter drei Rückseiten (`CardBack`), um 7, 14, 21 Grad gedreht (Punkt 20 % / 100 %), Versatz 10/8, 22/8, 34/6. Name 22 semibold y 436, Ausgabe 15 grau. Preis 88 light, links bündig; rechts Skala 128 breit, blauer Strich = Marktpreis.
- Zeile „Marktpreis laut TCGdex, Stand 25.12.2026 ›“, 15 schwarz, ganze Breite, 44 hoch, öffnet `PriceSourceSheet`. Neuer Text `quote.asOf.full` = „Marktpreis laut %1$@, Stand %2$@“, Gegenstück mit „abgerufen am“ (bricht um, wenn nötig).
- **Eine Aussage zu Zustand und Preis**, 17 semibold: `isLikeNew`: „Deine ist fast neu. Dafür gilt der Preis.“ (mint: „wie neu“). Sonst: „Deine hat sichtbare Spuren. Der Preis gilt für gut erhaltene.“ „Ohne Zustand gerechnet“ entfällt hier, die Erklärung bleibt im Quellenblatt.
- Darunter „Kommt auf Platz 2 / von 5 in deiner Sammlung“ mit allen Stücken in Wertgröße, die neue voll, die anderen 30 %. Rang nach Preis je Stück in der Währung der Summe, das neue Stück mitgezählt. NEU zu bauen, rein aus vorhandenen Daten (`Valuation`: Rang = 1 + Zahl teurerer Stücke). Mehr als fünf: das neue, bis zwei davor, bis zwei danach. Beim ersten Stück oder ohne Preis entfällt die Zeile.
- Ohne Preis: „Preis unbekannt“ 32 mit dem bisherigen Grund und „Verkaufte Karten ansehen“. Vier Noten, Anzahl, Verkäufe folgen beim Rollen; Hinweis zur Echtheit bleibt über der Aussage zum Zustand, Karte dann 154.
- Bewegung: Rückseite dreht sich zur Karte (0,45 s), Stapel fächert auf (0,25 s), Preis blendet ein, zuletzt schiebt sich die Karte auf ihren Platz. „Bewegung reduzieren“: Endbild.

## Übrige Seiten
- 01 (`WelcomePage`): Foto 393 × 532 (`foto-einstieg.jpg`), Titel aus `start.empty.title`. „Zu vielen Karten“, weil nicht jede einen Marktpreis hat.
- 02 (`StartView`): Breite = 192 × √(Preis ÷ höchster Preis), Münze mit gleicher Fläche. Stapelversatz 27 % der Breite, darunter Summe 17 und „2 × 21 €“ 13. Tippfläche je Stück mindestens 44, Mindestbreite 56 (dann nicht mehr maßstäblich). Zeile „8 Stück. Je größer das Bild, desto mehr wert.“ (`value.where.sub`). Fehlen Preise: „8 Stück, 2 ohne Preis ›“, der Größensatz entfällt; der Link öffnet die gefilterte Liste (Filter neu zu bauen). Mehr als sechs Stücke: letzte Gruppe „und 9 weitere, 41 €“.
- 03: Foto `foto-kamera.jpg`, unbeschädigte Ecke. „1 gratis“ rechts vom Auslöser wie im Kern (`CaptureView`); mit Abo leer.
- 05 (`BinderView`): Umschalter nur Karten und Münzen, Liste ins Menü „…“ (Suche öffnet sie weiter). Taschen 101, Preis je Stück 15 darunter. Seitenreihe: Felder 44 × 56 mit neun Taschen und Seitenzahl, wischbar, aktuelle Seite auf Grau. Antippbar sind nur Seiten mit Karten (`BinderPages`), die anderen zeigen, was fehlt; bei mehreren Sets blättert man wie bisher in das nächste.
- 06 (`CardPaywall`, `PieceFan`): Karten 108, neueste vorn, Schritt 37, dann acht Rückseiten im Schritt 12, Bogen ±15 Grad, Münze 66. „Ab 1. Januar 2027: 29,99 € im Jahr“ 15 schwarz über dem Knopf, wechselt mit der Auswahl. Noch Gratis übrig: `paywall.sub` statt „aufgebraucht“. Ohne Mitteilungen entfällt die Erinnerung.
- 07: Fließtext 53, Nebentext 49, Summe 92, Beträge 64. Bild und Betrag nebeneinander, Name darunter über die volle Breite. Leiste wächst bei iOS nicht mit, langes Drücken zeigt sie groß.

## Farbe und Zeichen
Blau #4F5BFF als Strich = gemessener Marktpreis; blaue Rückseite = noch nicht bestimmt. Auswahl schwarz. Pfeil nach rechts = öffnet etwas. Kein Trennpunkt.

## Messung
`pruef.js`: 7 Seiten, Rand, Überlappung, Kontrast 4,5:1, Tippflächen 44. Einzige Meldung ist der Zeilenkasten der Zahl in 07 (Schrift berührt sich nicht). Text auf Fotos (Uhr in 01, Hinweis in 03) von Hand angesehen.

# Boerse (Belego): Ergebnis Runde 6

- Zweig `claude/boerse-leitbild` · Commit `de338fdea1470a2105ea3217c1d84e908c7a8306` (Kern-Übernahme fc11be223, Hauptteil b06d68ee5, dann ad05e43e7)
- Bau und Tests: Lauf 51438120534, grün, 85 Tests ausgeführt, 0 Fehler, auf genau diesem Stand (Prüf-Commit 732782e1d). Der Prüfzweig weicht nur in `scripts/aktive_apps.txt` und in der Mac-Sorte ab (Ausweichweg `macos-26-intel`). Der Stand davor (ad05e43e7) lief auch auf dem gewöhnlichen Mac grün: Lauf 51357511989, 85 Tests.
- Fotos: alle 40 Bilder aus Lauf 51383643922 (Stand ad05e43e7); 9-en-depot, 9-fr-depot, 9-pl-depot, 9-pl-erfassen, 9-pl-ich, 7-ich-franzoesisch und 10-ich-pl danach neu aus Lauf 51438295389 (Endstand, zweiter Anlauf, weil der Intel-Mac beim ersten die Verbindung verlor). Seitdem geändert: Tausender-Abstand, Lage des Betrags bei umbrochener Marker-Zeile. Auf `claude/pruef-boerse` liegen in `docs/screenshots/` nur die zuletzt gemachten, alle übrigen unter `/tmp/claude-0/s/817574311366/scratchpad/bau/shots/Boerse/`.
- „Leeres Bildschirmfoto“: einmal, im Lauf 51438295389 auf dem langsameren Intel-Mac. Das Bild selbst ist danach richtig entstanden. Im Lauf auf dem gewöhnlichen Mac (51383643922) kam die Meldung nicht vor. Zeilen wörtlich:
  - `2026-12-24T00:14:48.7639990Z ##[warning]Leeres Bildschirmfoto Boerse-9-fr-depot (-shotStage 2 -seedDemo YES -app.language fr): App läuft, Ansicht bleibt leer`
  - `2026-12-24T00:14:52.9833250Z Leeres Foto Boerse-9-fr-depot: Rechenlast der App (Prozent, Laufzeit):  17.1   0:06.77`
  - `2026-12-24T00:20:36.1218580Z ##[group]Leeres Foto Boerse-9-fr-depot: Was die App gerade tut`
- Funktionsprüfung der Runde 5: entfällt laut Anweisung.

| Punkt (G.txt) | Stand | Beleg | Rest |
|---|---|---|---|
| Kern: Erinnerung zwei Tage vorher | umgesetzt | `Tarif.erinnerungsTag`, `erinnerung(ab:)`; Text nennt „in zwei Tagen“, 24 Stunden und „Ich“, „Abo verwalten oder kündigen“; `testTrialReminderDayMatchesTheNotification`; Foto 8 „Tag 5“ | echte Mitteilung nicht ausgelöst |
| 1, 3 Stapel, Papier, Marker, Belegliste | umgesetzt | `Blattkanten`, `Markerlage`, `BelegListenZeile`; `testStackShowsAtMostThreeSheets`, `testMarkerStaysUnderHalfTheDigits`; Fotos 3, 3-dunkel | Flimmern in einfacher Auflösung nur am verkleinerten Foto angesehen |
| 2 Farben | umgesetzt | alle in `Stil.swift` | Kontrast nicht nachgemessen |
| 4 Depot | umgesetzt | Fotos 3a, 3, 11-depot, 9-en/-fr/-pl; `testBalanceBarMatchesTheRows` mit den Prüfwerten | „n weitere“ ab sechs Positionen auf keinem Foto |
| 4 Unterschied zum Kaufpreis nur bei vollständigen Belegen und jüngerem Kurs | umgesetzt | `Depotblatt.unterschiedZumKaufpreis`; `testDifferenceNeedsCompleteSlipsAndNewerPrices` prüft jede Bedingung einzeln, `testFirstSlipShowsNoDifference`, `testDemoSumsAddUp` (5.225,50 €) | – |
| 4 Steuerzeile nur bei Steuerland Deutschland | umgesetzt | `testTaxLineOnlyForGermany`; Fotos 3-depot-oesterreich, 3-depot-schweiz | – |
| 5 Belege (neuer Bildschirm) | umgesetzt | `BelegeView`; `testSlipsAreGroupedByYear`; Fotos 3f, 3b | – |
| 6 Eine Position | umgesetzt | Fotos 3e, 3e-dunkel, 10-position; `testLongHistoryStartsWithThree` | Kennung steht jetzt zusätzlich unter „Angaben und Buchungen“, weil sie bei größter Schrift oben entfällt |
| 7 Auswertung | umgesetzt | Fotos 3d, 3d-auswertung-oesterreich; `testCountryGroupsDoNotOverlap` | Quelle und Stand blieben als kleine Zeile am Ende |
| 8 Erfassen | umgesetzt | Fotos 4, 9-pl-erfassen, 4b | Leeres Kontingent auf keinem Foto. Die Fotos zeigen den Weg mit Kamera, obwohl der Simulator keine hat |
| 9 Erträge, Wissen, Ich | umgesetzt | Fotos 5, 6, 7; `testPayoutListAddsUpToTheYear` | – |
| 10 Einstieg, leeres Depot, erster Beleg | umgesetzt | Fotos 1, 2, 2-dunkel, 2c, 3a; `testBandHasNoGap`, `testSampleSlipIsReadCompletely` | – |
| 11 Bezahlseite | umgesetzt | Foto 8: alles bis „… immer frei.“ ohne Rollen | – |
| 12 Leiste | umgesetzt | eigene Leiste, Beschriftung einzeilig in de, en, fr, pl | – |
| 13 Bewegung | teilweise | Blatt gleitet unter, Zahl zählt um, Marker zieht sich, Band zieht sich; „Bewegung reduzieren“ zeigt den Endzustand (Code) | Belege öffnen sich mit dem gewöhnlichen Seitenwechsel statt mit auseinanderziehenden Blättern; G erlaubt das, wenn der Übergang nicht sauber gelingt, und ohne Gerät war er nicht zu beurteilen |
| 14 Größte Schrift | umgesetzt | sieben Fotos | Text endet bei Bedienungshilfen-Größe 2 (rund 33 pt, G erlaubt höchstens 36) |
| 15 VoiceOver | umgesetzt | Beschriftungen und Hinweise im Code | nicht vorgelesen gehört |
| 16 Texte in 8 Sprachen | umgesetzt | `check_strings.py` ohne Fehler | es, it, pt, nl auf keinem Foto |
| 17, 18 Beispieldaten, Fotos | umgesetzt | alle Bilder mit demselben Bestand und festem Tag 23.12.2026; `testDemoSumsAddUp` | – |
| „Heute“ nach Mitternacht oder in anderer Zeitzone | umgesetzt | `Tagesuhr.swift`; `testClockRedrawsAfterMidnightAndTimeZoneChange` (Silvester wird neues Steuerjahr) | – |

Eigene Entscheidungen:
- „Auswertung erst ab zwei Positionen“ gilt nur ohne Plus. Mit Plus steht sie auch bei einer Position da, sonst wären Ordergebühren und in Österreich und der Schweiz die Steuer nicht mehr erreichbar.
- Das Beispieldepot zeigt die Plus-Bereiche; mit dem ersten eigenen Beleg endet das.
- Zwei Anteilsklassen desselben Fonds behalten auf dem Depot ihren Zusatz („(Dist)“, „(Acc)“).

Nebenbei gefunden und behoben: Auf Englisch las „Ich“ den Freistellungsauftrag „1,000“ als 1 € und hätte das beim Öffnen gespeichert (aus dem Code geschlossen, nicht auf einem Gerät beobachtet; jetzt `ProfilView.betrag`, `testThousandsAreAlwaysSeparated`). Wer die App auf Englisch benutzt hat, kann dort noch „1“ stehen haben. Tausender-Abstand auf Französisch und Polnisch war in der großen Zahl zu breit.

## Funktionen vorher / nachher
| Funktion | vorher | nachher |
|---|---|---|
| Abrechnung per Kamera, Fotos, PDF, Teilen, von Hand; mehrere auf einmal | ja | ja |
| Prüfmaske, Dublette, fremde Währung, TER-Nachfrage | ja | ja, unverändert |
| Depotwert mit Rechenweg, Beträge ausblenden | ja | ja |
| Woher der Wert stammt | Text | eigener Bildschirm mit allen Belegen |
| Freistellungsauftrag / KESt / Verrechnungssteuer | Start | DE Start, AT und CH Auswertung |
| Gebühren der letzten 12 Monate | Start | Auswertung |
| Anteil je Position | Start | Position, per VoiceOver auch auf dem Start |
| Auswertung nach Land, Branche, Anbieter; Kosten je 100 € | ja | ja, Rechnung beim Tippen auf die Zahl |
| Verkaufte Positionen, fehlender Kauf, Reihenfolge am selben Tag | ja | ja |
| Position: Angaben, Buchungen korrigieren und löschen, Position löschen | ja | ja |
| Erträge: Jahre, Annahmen, Kennzahlen, Beleg je Zeile | ja | ja; Steuer je Zeile steht nur noch im Beleg, die Jahressumme oben |
| Wissen, Suche, eigener Beleg | ja | ja |
| Sperre, Sprache, CSV, Abo, Datenschutz, alles löschen | ja | ja |

Gespeicherte Daten: keine Felder geändert oder entfernt.

## Tests
Vorher 68, nachher 85, keiner fehlt (Namen verglichen). Neu: 17. Angepasst: `testDepotSourceSaysWhereTheValueComesFrom` (das Beispieldepot nennt jetzt neun Belege statt „Beispielwerte“) und `testBandAndColumnsAreTrueToScale` (Säulen 80 statt 96 hoch, weil das Bild 124 hoch sein soll).

## Nicht geprüft
Echtes iPhone, Kamera, echter Beleg, echter Kauf, Mitteilungen, VoiceOver, Bewegungen. „Zurück“ und „Schließen“ tragen den runden Hintergrund von iOS 26, G zeigt sie ohne.

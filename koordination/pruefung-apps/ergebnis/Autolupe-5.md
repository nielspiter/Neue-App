# Autolupe (Rondaro), Bau-Lauf 5 · 28.12.2026

**Stand:** Zweig `claude/fahrzeugcheck-leitbild`, Commit `0a2b51484389021296e799bcb6445de883661169` (vorher `cd7fbf244d70a99a60724c7fcd4d43ff2552c30a`).

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-autolupe5`, Commit `2bb545dc0df937a12e5a751b897f9d1b036dd381`, App-Stand wie oben, macos-26-intel, nur Autolupe.
  - **Bau und Tests: Lauf 52219643220**, Ergebnis offen.
  - **Voller Fotosatz: Lauf 52219642580**, Ergebnis offen, Fotos nicht angesehen.
- 52214600095 und 52214598162 abgebrochen; der App-Bau hatte dort noch nicht begonnen. **Die Oberfläche aus Lauf 1 bis 5 ist noch nirgends übersetzt**, nur auf Schreibfehler geprüft.
- **Linux (nur Logik und Texte):** 128 Tests, 0 Fehler (75 alte, 53 aus den Prüfläufen, davon 6 neu). Tests mit Oberfläche oder Kern liefen dort nicht.
- **Proxy:** 109 von 109 Tests auf einer Kopie, Typprüfung ohne Meldung. Kein echter KI-Aufruf.
- `check_strings.py`: Übersetzungen OK. `store/pruefen.py`: in Ordnung.
- **Gegenprobe:** 8 Änderungen einzeln zurückgebaut, jedes Mal scheitert mindestens ein Test.

## Je Punkt
| Nr. | Änderung | Test (`Tests/PruefungTests.swift`) |
|---|---|---|
| G1 | Kennung `seat_belt`: „Kein Mangel. Anschnallen, dann geht sie aus.“ Nicht in Urteil, Mängeln und PDF, auch ohne Kennung (Wortliste in acht Sprachen, auch „Cinto de segurança“, „Fasten belt“, „Anschnallen“). Airbag, Gurtstraffer und Rückhaltesystem bleiben „klären“. | `testSeatBeltIsNoDefect` |
| Lenkung | Kennung `steering` und Wortliste: Rot = Stopp, Gelb = klären, ohne Farbe beide Fälle erklärt. | `testSteeringGoesByColor` |
| G2 | Gleicher Name zweimal: Die ernstere Kennung und Farbe gilt, egal in welcher Reihenfolge. | `testSameNameKeepsTheMoreSeriousLamp` |
| G3 | Offene Frage (Handbuch oder Handbremse) steht samt Antwortknöpfen auf der Checkliste zur Probefahrt: „Bis zur Antwort keine Probefahrt“. Die Handbuch-Frage sagt jetzt auch „Ohne Handbuch: nicht fahren.“ | `testOpenLampQuestionStandsOnTheDriveList` (Regel; die Anzeige selbst ist nicht getestet) |
| G4 | „Servolenkung: Service nötig“, rot, Kennung Service: jetzt Stopp. | `testSteeringGoesByColor` |
| Fassung 7 | Neue Kennungen `seat_belt`, `steering`, `refill` (Kraftstoff, AdBlue, Wischwasser), `indicator` (Anzeige, kein Fehler), neue Farbe `green`. Alte App übergeht Unbekanntes und urteilt nach dem Namen; neue App kommt mit alten Antworten zurecht. | `testOldAndNewAnswersStaySafe`, `testKindsMatchTheRecipe`, Proxy-Tests |
| Nebenbei | „Motor zu heiß“ ohne Kennung war nur „klären“, jetzt Stopp. „Bremse treten“, „Ladekabel“, „Kühlmittel kalt“ sind ohne Kennung kein Stopp mehr. | `testEveryCommonLamp` |

## Alle üblichen Leuchten (82)
Liste aus eigenem Wissen über Bedienungsanleitungen zusammengestellt, nicht aus einem bestimmten Handbuch abgeschrieben. Der Test `testEveryCommonLamp` prüft jede Zeile bis zu Urteil und PDF.
Die Sollwerte stammen aus der Ausgabe des Programms, Zeile für Zeile durchgesehen; sie halten also das gewollte Verhalten fest, sind aber kein unabhängiger Maßstab.
**Stopp** = nicht weiterfahren. **Handbuch-Frage** = anhalten, erst nachsehen. **Klären** = Urteil „Erst klären“. **Hinweis** = kein Mangel, nicht im Urteil und PDF. Letzte Spalte: Rot / Gelb / Grün / ohne Farbe, wenn die Kennung fehlt.

| Leuchte | Kennung | Rot | Gelb | Grün | ohne Farbe | ohne Kennung |
|---|---|---|---|---|---|---|
| Öldruck | `oil_pressure` | Stopp | Stopp | Stopp | Stopp | gleich |
| Motorölstand niedrig | `service` | klären | klären | klären | klären | Stopp / klären / klären / klären |
| Kühlmitteltemperatur | `coolant` | Stopp | Stopp | Stopp | Stopp | gleich |
| Kühlmittelstand niedrig | `coolant` | Stopp | Stopp | Stopp | Stopp | gleich |
| Motor kalt | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Stopp / klären / Hinweis (Anzeige) / klären |
| Batterie | `battery` | Stopp | Stopp | Stopp | Stopp | gleich |
| Bremse | `brake` | Stopp | Stopp | Stopp | Stopp | gleich |
| Bremsflüssigkeit | `brake` | Stopp | Stopp | Stopp | Stopp | gleich |
| Handbremse | `parking_brake` | Frage Handbremse | Frage Handbremse | Frage Handbremse | Frage Handbremse | gleich |
| Elektrische Parkbremse gestört | `parking_brake` | Frage Handbremse | Frage Handbremse | Frage Handbremse | Frage Handbremse | gleich |
| Bremsbelag | `brake_pads` | Handbuch-Frage | klären | klären | klären | Stopp / klären / klären / klären |
| Bremslicht defekt | `brake_light_bulb` | klären | klären | klären | klären | gleich |
| Bremse treten | `indicator` | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | klären / klären / Hinweis (Anzeige) / klären |
| Auto Hold | `indicator` | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | klären / klären / Hinweis (Anzeige) / klären |
| Berganfahrhilfe | `indicator` | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | klären / klären / Hinweis (Anzeige) / klären |
| ABS | `other` | Handbuch-Frage | klären | klären | klären | Stopp / klären / klären / klären |
| ESP | `other` | Handbuch-Frage | klären | klären | klären | Stopp / klären / klären / klären |
| ESP aus | `indicator` | Handbuch-Frage | klären | klären | klären | Stopp / klären / klären / klären |
| Lenkung | `steering` | Stopp | klären | beide Fälle erklärt | beide Fälle erklärt | gleich |
| Lenkradschloss | `immobilizer` | klären | klären | klären | klären | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Airbag | `airbag` | klären | klären | klären | klären | gleich |
| Gurtstraffer | `airbag` | klären | klären | klären | klären | gleich |
| Beifahrer-Airbag aus | `indicator` | klären | klären | klären | klären | gleich |
| Gurt | `seat_belt` | Hinweis (Gurt) | Hinweis (Gurt) | Hinweis (Gurt) | Hinweis (Gurt) | gleich |
| Motorkontrollleuchte | `engine` | Handbuch-Frage | klären | klären | klären | Stopp / klären / klären / klären |
| Reduzierte Leistung | `engine` | Handbuch-Frage | klären | klären | klären | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Vorglühanlage | `indicator` | Handbuch-Frage | klären | klären | klären | Stopp / klären / klären / klären |
| Partikelfilter | `other` | Handbuch-Frage | klären | klären | klären | Stopp / klären / klären / klären |
| Abgastemperatur | `other` | Handbuch-Frage | klären | klären | klären | Stopp / klären / klären / klären |
| AdBlue nachfüllen | `refill` | Hinweis (nachfüllen) | Hinweis (nachfüllen) | Hinweis (nachfüllen) | Hinweis (nachfüllen) | Stopp / klären / klären / klären |
| Wasser im Kraftstofffilter | `other` | Handbuch-Frage | klären | klären | klären | Stopp / klären / klären / klären |
| Kraftstoffreserve | `refill` | Hinweis (nachfüllen) | Hinweis (nachfüllen) | Hinweis (nachfüllen) | Hinweis (nachfüllen) | Stopp / klären / klären / klären |
| Tankdeckel offen | `door` | Hinweis (offen) | Hinweis (offen) | Hinweis (offen) | Hinweis (offen) | gleich |
| Getriebe | `other` | Handbuch-Frage | beide Fälle erklärt | Hinweis (Anzeige) | beide Fälle erklärt | gleich |
| Getriebetemperatur | `other` | Stopp | Stopp | Stopp | Stopp | gleich |
| Allradantrieb | `other` | Handbuch-Frage | beide Fälle erklärt | Hinweis (Anzeige) | beide Fälle erklärt | gleich |
| Differenzialsperre | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Luftfederung | `other` | Handbuch-Frage | beide Fälle erklärt | Hinweis (Anzeige) | beide Fälle erklärt | gleich |
| Reifendruck | `tire_pressure` | Handbuch-Frage | klären | klären | klären | Stopp / klären / klären / klären |
| Tür offen | `door` | Hinweis (offen) | Hinweis (offen) | Hinweis (offen) | Hinweis (offen) | gleich |
| Motorhaube offen | `door` | Hinweis (offen) | Hinweis (offen) | Hinweis (offen) | Hinweis (offen) | gleich |
| Kofferraum offen | `door` | Hinweis (offen) | Hinweis (offen) | Hinweis (offen) | Hinweis (offen) | gleich |
| Schiebedach offen | `door` | Hinweis (offen) | Hinweis (offen) | Hinweis (offen) | Hinweis (offen) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Wegfahrsperre | `immobilizer` | klären | klären | klären | klären | gleich |
| Diebstahlwarnanlage | `immobilizer` | klären | klären | klären | klären | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Schlüssel nicht erkannt | `indicator` | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | klären / klären / Hinweis (Anzeige) / klären |
| Schlüsselbatterie schwach | `indicator` | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | klären / klären / Hinweis (Anzeige) / klären |
| Service fällig | `service` | klären | klären | klären | klären | gleich |
| Ölwechsel fällig | `service` | klären | klären | klären | klären | gleich |
| Inspektion fällig | `service` | klären | klären | klären | klären | gleich |
| Scheibenwaschwasser | `refill` | Hinweis (nachfüllen) | Hinweis (nachfüllen) | Hinweis (nachfüllen) | Hinweis (nachfüllen) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Glühlampe defekt | `other` | klären | klären | klären | klären | gleich |
| Abblendlicht | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Fernlicht | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Standlicht | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Fernlichtassistent | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Nebelscheinwerfer | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Nebelschlussleuchte | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Leuchtweitenregulierung | `other` | Handbuch-Frage | beide Fälle erklärt | Hinweis (Anzeige) | beide Fälle erklärt | gleich |
| Blinker | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Warnblinker | `indicator` | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | klären / klären / Hinweis (Anzeige) / klären |
| Anhängerblinker | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Kurvenlicht | `other` | Handbuch-Frage | beide Fälle erklärt | Hinweis (Anzeige) | beide Fälle erklärt | gleich |
| Tempomat | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Abstandsregeltempomat | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Abstandswarnung | `distance_warning` | klären | klären | klären | klären | gleich |
| Notbremsassistent | `distance_warning` | klären | klären | klären | klären | Stopp / klären / klären / klären |
| Notbremsassistent aus | `indicator` | Handbuch-Frage | klären | klären | klären | Stopp / klären / klären / klären |
| Spurhalteassistent | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Totwinkelwarner | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Müdigkeitswarnung | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Einparkhilfe | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Start-Stopp-Automatik | `indicator` | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | klären / klären / Hinweis (Anzeige) / klären |
| Eco-Modus | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Außentemperatur | `indicator` | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | klären / klären / Hinweis (Anzeige) / klären |
| Regensensor | `other` | Handbuch-Frage | beide Fälle erklärt | Hinweis (Anzeige) | beide Fälle erklärt | gleich |
| Heckscheibenheizung | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Ladekabel angeschlossen | `indicator` | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | klären / klären / Hinweis (Anzeige) / klären |
| Hochvoltsystem | `other` | Handbuch-Frage | beide Fälle erklärt | Hinweis (Anzeige) | beide Fälle erklärt | gleich |
| Fahrbereit | `indicator` | Handbuch-Frage | Hinweis (Anzeige) | Hinweis (Anzeige) | Hinweis (Anzeige) | Handbuch-Frage / beide Fälle erklärt / Hinweis (Anzeige) / beide Fälle erklärt |
| Allgemeine Warnung | `other` | Handbuch-Frage | beide Fälle erklärt | Hinweis (Anzeige) | beide Fälle erklärt | gleich |
| Warndreieck | `other` | Handbuch-Frage | beide Fälle erklärt | Hinweis (Anzeige) | beide Fälle erklärt | gleich |

## Geänderte Tests (aus Lauf 3 und 4)
- `testKindsComeFromTheAnswer`: doppelter Name mit zwei Kennungen ergab „keine“, jetzt die ernstere (G2).
- `testColorRaisesButNeverLowersADanger`, `testColorComesFromTheAnswerAndSurvives`, `testUnknownRedLampAsksForTheManual`: „Lenkung“ durch „Getriebe“ ersetzt, weil rote Lenkung jetzt ein Stopp ist.
- `testTheMoreCarefulSideWins`: „Lenkung“ durch „Getriebe“ ersetzt; bei der Kennung Lenkung entscheidet die Farbe (eigene Zeile).
- `testEveryLampNameFromLevelToLastAnswer`: „Gurtwarnung“ und „Seat belt“ ändern das Urteil nicht mehr (G1).
- `testKindsMatchTheRecipe` und Proxy-Test: neue Kennungen, Fassung 7.
- `testOpenBonnetIsNoDefect`, `testKindSettlesNamesTheListDoesNotKnow`: nur an den neuen Funktionsnamen angepasst.

## Entscheidungen
- Zwei Kennungen über den Auftrag hinaus (`refill`, `indicator`): Ohne sie hätten Tankreserve, Tempomat oder „Bremse treten“ weiter „Erst klären“ ausgelöst.
- Grün senkt nie eine bekannte Warnung; es zählt nur bei Namen, die die App nicht kennt. Die KI soll grüne, blaue und weiße Leuchten weiter weglassen.
- „ESP aus“, „Notbremsassistent aus“ und „Beifahrer-Airbag aus“ bleiben „klären“: Dahinter kann ein Fehler stecken. Beim Beifahrer-Airbag ist das oft unnötig vorsichtig.
- Rot bei einer sonst harmlosen Anzeige (z. B. Fernlicht) führt zur Handbuch-Frage, außer bei Leuchten, die üblich rot sind (Warnblinker, Gurt, Tür).

## Offen
- Ergebnis von Bau, Tests und Fotosatz.
- G4 ist nur für die Lenkung gelöst: Ein anderer unbekannter Name, rot, mit falscher harmloser Kennung (Service, Tür, Airbag, Nachfüllen) bleibt ohne Alarm.
- Ohne Kennung (alte Antworten) bleiben Kraftstoffreserve und AdBlue in Rot ein Stopp.
- **Vor dem Hochladen Pflicht (R8):** Fassung 7 auf den Sammelzweig bringen, veröffentlichen, mit `ki-dienst-pruefen.yml` prüfen; dort lag zuletzt Fassung 1.
- Wie zuverlässig die KI Farbe und Kennung liest, ist nicht gemessen; dafür braucht es echte Tacho-Fotos.
- Neue Texte in acht Sprachen nicht gegengelesen, Sicherheitshinweise fachlich nicht geprüft.

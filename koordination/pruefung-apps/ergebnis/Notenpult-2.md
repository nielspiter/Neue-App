# Notenpult (NotaVolta) – Ergebnis Runde 2
- Zweig `claude/instrument-leitbild`, Programmstand **90fb02731b37942ec12164c17459c92f05971f67** (Start 1508376ce). Kern nicht geändert, Proxy geändert, aber nicht veröffentlicht.
- **Bau und Tests:** Lauf 51569902063, Prüfstand d5070437da1e5eb7f693144d14c4699e7a0237ff, 108 Tests, 0 Fehler. Die ersten zwei der vier Läufe dieser Runde (51497192349, 51512011805) waren rot in `testTurnedSheetIsStraightenedAndTheTableIsGone`: Das gerichtete Blatt hatte einen dunklen Rand; der Fehler war echt und ist behoben, der Test unverändert. In `testEdgesMoveIntoTheWhiteSpace` (neu in dieser Runde) habe ich eine Erwartung geändert, weil die Kanten jetzt knapp an die Noten rücken. Der Prüfstand weicht nur in `scripts/aktive_apps.txt`, der Mac-Sorte (Intel) und den Zeitgrenzen der Fotos ab.
- **Proxy:** 96 Tests, 0 Fehler (lokal), Typprüfung ohne Befund.
- **Fotos:** Lauf 51570066320 auf demselben Prüfstand. Auf dem App-Zweig liegen 59 von 60 Bildern (Commit d1662e327edfd7a7118e3602e7d7091969d9f871, `docs/screenshots`): 54 aus diesem Lauf, fünf (5d, 7d, 7e, 8b, 9b) aus dem Lauf davor (51526941781, Programmstand c2421bcbd; diese Ansichten wurden danach nicht direkt geändert). **Der Satz ist damit nicht vollständig aus einem Stand.** Angesehen: der erste Satz ganz, danach die veränderten Bilder.
- Texte in 8 Sprachen: `scripts/check_strings.py` ohne Fehler.

T = Test, F = Foto, Q = nur am Quelltext.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| N1 Stimmgerät im Hintergrund | umgesetzt | Mikrofon stoppt, Metronom und bewusste Aufnahme laufen weiter, `APPREVIEW.md` nennt beides; T `testTunerLetsGoOfTheMicrophoneInTheBackground`, `testMetronomeAndRecordingContinueInTheBackground` | echtes iPhone |
| N2 Datenschutz | umgesetzt | Kamera, App, `STORE.md`, `docs/notenpult/privacy.html` | Kontaktangaben: Inhaber |
| N3 Tempo je Notenwert | umgesetzt | Wert wird gespeichert und ist änderbar („Klick auf“). Fehlt das Feld (alte Stücke), bleibt der bisherige Klick, damit sich eingeübte Tempi nicht ändern. Rezept-Feld `tempo_unit`; alte App-Fassungen übergehen es. T `testSixEightInDottedQuartersClicksTwicePerBar`, `testClicksPerBar`, `testOldPieceWithoutUnitKeepsItsClicks`, `testAnalysisCarriesTheUnit`, `proxy/test/sheetmusic.test.ts` | wirkt bei Fotos erst, wenn der Proxy veröffentlicht ist; Erkennung an echten Noten offen |
| K1 Starttempo | umgesetzt | T `testStartFollowsTheTargetOfANewPiece` | – |
| K2 Stimmgerät beim Üben | umgesetzt | Stimmgabel oben, eigenes Blatt, kein großer Knopf; F 5 | – |
| K3 Aufnahmezeit | umgesetzt | läuft im Kopf mit | Q |
| K4 Mikrofon abgelehnt | umgesetzt | Hinweis über den Knöpfen | Q |
| K5 Seiten entfernen, tauschen | teilweise | T `testRemovingAndSwappingPagesMovesTheBrackets` | „Seite entfernen“ lag im vorletzten Fotolauf unter dem Bildrand. Im Quelltext behoben (Rundung beim Umbruch), aber **auf keinem Foto bestätigt** |
| K6 Abschnitt wechseln | umgesetzt | Menü statt schmalem Band, 44 pt; F 5 | – |
| K7 Uhr bei Anruf | umgesetzt | T `testClockStopsWhenACallSilencesTheMetronomeInTheBackground` | echter Anruf |
| K8 Verbinden | umgesetzt | T `testRenamedSectionKeepsItsNameWhenMerged` | – |
| K9 Ladentext, Hilfe | umgesetzt | Test nur im Jahresabo, Knopfnamen stimmen | Q |
| D1 Üben | umgesetzt | zwei Zustände: vor und nach dem Spielen, Noten größer; F 5, 5e, 40, 50, 20-fr | – |
| D2 Notenblatt | umgesetzt | richtet und schneidet nur auf dem Gerät und nur bei sicherer Lage, sonst unverändertes Foto; Klammern werden umgerechnet; T `testTurnedSheetIsStraightenedAndTheTableIsGone`, `testAreasMoveWithTheSheet`, `testMappingThereAndBack`, `testUnclearPhotosStayUntouched`, `testEdgesMoveIntoTheWhiteSpace`, `testCardShowsWholeBracketsWithinItsLimit`; F 4, 7b | schon gespeicherte Fotos werden nicht nachträglich gerichtet; echte Handyfotos nicht geprüft |
| D3 größte Schrift | umgesetzt | Hauptknöpfe fest unten; F 30-gross-ueben, -metronom, -pult | auf der Begrüßung liegt das Ende des Untertitels noch unter dem Knopf (scrollbar) |
| D4 Einrichten | umgesetzt | Begrüßung und zwei Frageseiten, Antwort und Knopf klar getrennt; F 1b, 1c, 50 | – |
| D5 Fahrplan | umgesetzt | Tabelle nach Wochen; T `testPlanTableShowsWeeksAndSections`; F 7c | – |
| D6 Bezahlseite | umgesetzt | beide Preise und Gratis-Hinweis sichtbar; F 10, 50, 30 | Preise im Bild sind Beispielpreise |
| Beim Ansehen gefunden | umgesetzt | falsche Knöpfe nach dem Spielen, Reste fremder Noten und dunkler Rand am Blatt, Taktzahlen umbrochen, Titel bei großer Schrift und auf dem kleinen iPhone abgeschnitten, „Seite entfernen“ zu auffällig, Miniaturen zu kleinteilig, Blatt sprang im Ergebnis sichtbar gerade | „Seite entfernen“: siehe K5 |

## Offen nach vier Mac-Läufen (Grenze erreicht)
- Foto 5c-notenblatt fehlt. Im letzten Lauf wurden sechs Bilder zu früh aufgenommen (5c, 5d, 7d, 7e, 8b, 9b zeigen dort Pult oder Tagebuch). Ursache: die Verzögerung von 1,2 s beim Öffnen per Startargument in `RootView.prepare`; sie betrifft nur Bildschirmfotos, nicht Nutzer.
- Vorschlag für den nächsten Lauf: bis zum Öffnen eine leere Fläche zeigen (leere Bilder überspringt `scripts/screenshots.sh`), dann K5 auf 5c nachsehen.
- Dieselbe Verzögerung steckt in Quedo; dort sind alle 58 Bilder richtig.

## Nicht geprüft
Echtes iPhone (Ton bei gesperrtem Bildschirm, Anruf, Aufnahme, Stimmgerät mit Instrument, Kauf, VoiceOver beim Benutzen), echte Notenfotos durch die KI, Übersetzungen durch Muttersprachler.

## Braucht den Inhaber
Guthaben für die Probe mit echten Noten, Mithören beim Metronom und Stimmgerät, Preise, Name, Anschrift und E-Mail auf den Webseiten, Ja zum Veröffentlichen des Proxys.

# Stilfaden, Runde 1 nach der Nachprüfung vom 28.12.2026

- App-Zweig `claude/pruefung-stilfaden`, Ausgang `f0ee402b4dca5014a179cc5a2a43f593e094f6ee`, neuer Stand `5a48e2c8f11494761c1a9257bfd646d078988b5b` (gepusht; **noch nicht für das iPhone übersetzt**).
- Prüfzweig `claude/pruef-stilfaden1` (`4eec55e6093617c3be4f1847eeb0d9a195662887`): Prüflauf **52216157483**, voller Fotosatz **52216194935** (3 Macs, Teil 3 auf dem iPhone SE).
- Bei der Übergabe warteten beide Läufe noch auf einen Mac. Fertig war nur der Teil „Übersetzungen und Proxy“ (grün). Bau, App-Tests und Fotos stehen aus.
- Kern, Vermittler-Grundcode und gemeinsame Skripte auf dem App-Zweig unverändert. Grundstil vom 26.12. unverändert.

## Vor dem Hochladen zu veröffentlichen
**Rezept `outfit`** (`proxy/src/recipes/outfit.ts`, Fassung 2): auf den Sammelzweig `claude/project-thread-hebc7k` und danach den Vermittler neu veröffentlichen.
Ohne das fehlen: eigener Satz bei weiteren Prüfungen, Notiz, Namen ab dem zweiten Feld, Regeln für Kinder und mehrere Personen.

## Was geprüft ist
- 12.000 eigene Zufallsschränke (Alter 1 Tag, 3 Wochen, 60 Tage, 1 Jahr, gemischt 1 Tag bis 1 Jahr; alle Anlässe und Wetter), unter Linux mit dem Rechenteil der App. Gezählt wird nur, wenn eine ganz passende Kombi möglich ist:

| | vorher unpassend | jetzt unpassend |
| --- | --- | --- |
| Heute, erster Vorschlag | 8.600 von 14.383 | 0 von 14.383 |
| Heute, alle Vorschläge | 30.162 von 42.985 | 0 von 38.251 |
| Reise, Tage | 15.475 von 25.438 | 0 von 25.438 |
| Woche, Tage | 19.035 von 25.438 | 0 von 25.438 |

- `NachpruefungTests` (18 Tests) liefen unter Linux ohne Fehler, Vermittler 167 von 167, `check_strings.py` ohne Fehler. `NachpruefungAppTests`, `DataSheetTests` und die Oberfläche übersetzt nur der Prüflauf.
- Weil Unpassendes wegfällt, zeigt „Heute“ manchmal weniger als drei Kombis.

## Je Punkt
| Punkt | Änderung | Test |
| --- | --- | --- |
| M1 | Erst nur Teile, die zum Anlass passen, dann Wetter; der Zuschlag für lange nicht Getragenes ist höchstens 0,04 und entscheidet nur unter gleich passenden. Reise rechnet ihn nicht mit. Fehlt etwas, sagt „Heute“, was; Woche und Reise sagen „Nicht alles davon ist für diesen Anlass eingetragen“ | `testOldUnwornCloset…`, `testRandomClosets…`, `testMissingPiecesForAnOccasion…` |
| M2 | Blick in den Schrank: „noch keine“ nur ohne Jacke, sonst „Nimm eine Jacke dazu“ mit Knopf; ebenso Schuhe | `testMissingCoat…`, `testMissingShoes…`, `testCoatSentence…` |
| M3 | Das iPhone vergleicht mit dem ganzen Schrank und fragt „Ist das dein Teil …?“. Nicht vorausgewählt, Speichern erst nach Antwort; „Ja“ zählt beim vorhandenen Teil. Unter „Etwas stimmt nicht“ lässt sich ein eigenes Teil wählen | `testSimilarOwnPiece…`, `testSimilarPieceIsAsked…`, `testOwnedChoice…`, `testAllNamesGoOut…`, `testForgottenPieces…` |
| M4 | Genaue Art aus dem Namen (acht Sprachen), engere Farbgrenze bei Dunklem. Sagt der Name die Art nicht: höchstens „Farblich ähnlich“ | `testOnlyTheSameKind…` (sechs Paare) |
| M5 | Eigener Satz kommt über das Rezept zurück und geht bei jeder weiteren Prüfung mit; Notiz ist ein eigenes Feld; der Satz geht dem gewählten Anlass vor | `testOwnSentenceStays…`, zwei Vermittler-Tests |
| M6 | C617.1, Geräte-Kennung und sonstige Nutzerinhalte ergänzt | `testPrivacyManifest…` liest die Datei im Bau |
| K1 | Fragt nach, wenn die Wetterwahl älter als ein Tag ist | `testWeatherIsAsked…` |
| K2 | Blazer und leichte Jacken bei Mild; Taschen und Zubehör in der Bilanz mit eigener Zeile | `testLightJackets…`, `testBags…` |
| K3, K4 | Keine Sandalen bei Kalt, kein Strick zur kurzen Hose, wenn es anders geht; lieber dieselbe Hose als Unpassendes | `testNoSandals…`, `testRandomClosets…` |
| K5, K12, K13 | Kalendertage; Zeitzone des iPhones; Satz nur, wenn er für alle Teile stimmt | je ein Test |
| K6 | Neuer Tag beginnt mit der ersten Kombi | `testNewDay…` |
| K7 | Erinnerung mit anderem Satz, wenn es keine Kombi gibt | `testReminder…` |
| K8 | Kalender: Tag antippen, dann ändern, löschen, nachtragen; auch mehrere Kombis am Tag | drei Tests |
| K9 | Zusammenlegen erst nach einem Blatt mit beiden Bildern; Zähler bleiben | Zähler: vorhandener Test. Das Blatt selbst nur als Foto (76, 77d, 78d, klein-12) |
| K10 | Nur die Person in der Mitte, sonst Bitte um neues Foto; Körperfragen freundlich ablehnen; Kinder: nur Teile, keine Bewertung (Vermittler leert Wertendes zusätzlich) | zwei Vermittler-Tests, `testChildren…` |
| K11, Gesicht | Vor dem ersten Senden im Zustimmungs-Bildschirm: Gesicht wird mitgesendet und bleibt im Verlauf, und wie man es vermeidet. Auch an der Kamera, unter „Ich“, im Datenblatt und auf der Datenschutzseite | `testFaceIsMentioned…` in acht Sprachen |
| K14 | Ohne KI-Adresse sagt die App es vor der Kamera und bietet kein Abo an | `testWithoutService…` |
| Verlorene Funktion | „Das passt schon“ mit den Stärken steht wieder im Ergebnis | nur Fotos (29, 42, 52) |

## Entscheidungen
- Höchstens fünf Namensfelder (rund 75 Teile, reihum aus jeder Art, Meistgetragenes und Vergessenes abwechselnd). Mehr macht jede Prüfung teurer; wiedererkannt werden alle, denn das macht das iPhone.
- Das Wetter wiegt mehr als der Anlass: lieber feste Schuhe eines anderen Anlasses als Sandalen im Frost.
- „Serie fotografieren“ bleibt unverändert Teil für Teil mit „bitte ansehen“, ohne Nachfrage nach ähnlichen Teilen.
- Fotoliste: 38 neue Fotos plus die bisherigen; „klein-…“ entsteht nur im Prüfzweig auf dem iPhone SE.

## Offen
- Prüflauf und Fotos ansehen. Die Oberfläche ist nur auf Schreibfehler im Aufbau geprüft, nicht übersetzt; Übersetzungsfehler sind möglich.
- Echte KI-Antworten (mehrere Personen, Kinder, Körperfragen, eigener Satz) sind nicht geprüft.
- Inhaber: Name, Anschrift und Support-Adresse auf den Seiten in `docs/stilfaden/`; KI-Adresse; Store-Angaben zum Datenschutz wie in der Datenschutz-Datei ausfüllen.
- Gemeinsame Datei, nicht geändert: `testflight.yml` warnt ohne KI-Adresse nur, sollte abbrechen (Rest von K14).
- Wunsch an den Kern: den eigenen Satz im `ScanResult` mitgeben, dann entfällt der Umweg über das Rezept.

# Leichtraum, Lauf 3 (28.12.2026)

**Stand:** `claude/leichtraum-leitbild` `02568dcfda9871e6f395b608ff72aaecee25514a`, Prüfzweig `claude/pruef-leichtraum3` `3dfa13fb85539fe44ffaf339219c84c49c1fe7c1`.
**Läufe (gestartet, Ergebnis nicht abgewartet):** CI 52261996864, Bildschirmfotos (voller Satz, drei Teile) 52261996793.
Die alten Läufe 52220133515 und 52220132434 standen vor dem App-Bau noch in der Warteschlange und sind abgebrochen; Baufehler gab es daraus keine.

## Punkte

| Punkt | Änderung | Test, der ohne die Änderung fehlschlägt |
|---|---|---|
| M1-Rest | Feste Harmlos-Liste je Sprache (493 bis 835 Einträge) in `Care.json`. „Entsorgen“ und „Spenden“ bleiben nur bei Treffer dort und ohne Treffer in der Gefahrenliste, sonst steht der Satz zum Nachfragen da. Zusammengesetzte Wörter werden zerlegt (de, nl, en). Behälter nur, wenn klar leer oder für Essen und Trinken. Es zählt das Hauptwort („Boot wax“ ist Wachs). Gilt auch für Aufgaben. | `testNoneFromTheAIDoesNotClearUnknownThings`, `testTasksKeepTheWarningOfTheAI` |
| „Unsicher“ | Harmloser Treffer behält den Vorschlag, bei Dingen und Aufgaben. Der Vermittler lässt „unsicher“ dafür unverändert durch. | `testOldAndUnknownAnswersStaySafe`, `testTasksKeepTheWarningOfTheAI` |
| Munition | Eigene Gruppe, eigener Satz und Titel („police ou la gendarmerie“, „policía o a la Guardia Civil“). Gas- und Spray-Satz ohne Polizei. | `testAmmunitionHasItsOwnSentence` (Gegenprobe nicht gelaufen) |
| Titel für Gas | In allen acht Sprachen „Gas und Brennbares“. | derselbe |

## Messung

Allein die Wortlisten, die KI meldet „keine“, acht Sprachen. „Ohne Hinweis“ = gefährlich oder unklar ohne Satz, „unnötig“ = harmlos mit Satz.

| Probe (gefährlich / harmlos) | erste Messung ohne Hinweis | erste Messung unnötig | nach dem Ergänzen |
|---|---|---|---|
| Dritte (104 / 152), alter Stand | 99 | – | – |
| Dritte, neue Regel | 0 | 2 | 0 und 1 |
| Vierte (104 / 152) | 0 | **58 (38 %)** | 0 und 1 |
| Fünfte (96 / 152) | **7** | **16 (10,5 %)** | 0 und 3 |
| Sechste (96, gefährlich mit harmlosem Wort im Namen) | **14** | – | 0 |

**Beide Ziele sind nur für eingetragene Wörter erreicht, nicht für neue.** Die dritte Probe ist zu günstig: Ich kannte sie, als ich die Harmlos-Liste schrieb.
Die fünfte Probe entstand nach der Verbreiterung und ist für harmlose Dinge der ehrlichste Wert. Nach ihr kamen die Hauptwort-Regel und einzelne Wörter dazu.
Nach der letzten Ergänzung (aus der sechsten Probe) habe ich keine neue Probe mehr gemessen, der heutige Wert für neue Wörter ist also unbekannt.
Die dritte Probe steht in einem eigenen Commit vor der Liste (`967324dec`), die übrigen kamen zusammen mit der Änderung.

## Geprüft und nicht geprüft

- Regel-Tests unter Linux: 38 ohne Fehler, vollständig in jeder der acht App-Sprachen. Vermittler 176 von 176, Typprüfung und `check_strings.py` ohne Fehler, Satzbau aller Swift-Dateien geprüft.
- Gegenproben: Harmlos-Regel, „unsicher“ beim Ding, Hauptwort-Regel, unklare Wörter, Aufgabe unbekannt, Aufgabe unsicher einzeln zurückgebaut; jedes Mal schlägt ein Test fehl.
- Laufzeit: alle 38 Tests zusammen 39 bis 76 Sekunden unter Linux. Die drei Zufallstests laufen auf dem GitHub-Mac mit einem Viertel der Durchgänge; die Zeit dort ist noch nicht gemessen.
- **Nicht geprüft:** App und Ansichten in dieser Runde nicht übersetzt, das macht erst der Lauf. Keine echte KI-Antwort.

## Entscheidungen

- **Eigene Tests aus Lauf 2 nach Auftrag geändert:** „Unsicher“ bei Harmlosem behält den Vorschlag, „keine“ bei Unbekanntem nicht mehr. Im Vermittler behält „unsicher“ den Vorschlag, die App entscheidet. Kein Beispiel entfernt.
- „Glasflaschen“ aus der alten Harmlos-Liste bekommt jetzt den Satz (Behälter, Inhalt unbekannt).
- Unbekanntes mit „Behalten“ oder „Verkaufen“ bekommt keinen Satz.
- Will eine Aufgabe Unbekanntes wegwerfen, bleibt der Schritt im Wortlaut und der Satz steht dabei.
- `testKeepListCanBeSeenAndCleared` nutzt die Beispiele in der App-Sprache statt immer Deutsch; sonst scheitert er in anderen Sprachen an der neuen Liste.
- Vermittler `declutter` auf Fassung 5 erhöht.

## Offen

- **Vor dem Hochladen:** Vermittler `declutter` Fassung 5 veröffentlichen.
- An echten Fotos prüfen, ob die KI die Gruppen richtig meldet und wie oft der Satz unnötig kommt.
- Munition: Belege nur aus Suchauszügen (DE, CH, GB, FR, ES); AT, IT, PT, NL, PL, US nicht belegt. Neue Texte und Wortlisten nicht von Muttersprachlern gelesen.
- Aus Lauf 2: Nachher-Foto, Auswertung abbrechen, neues Foto am Gerät ansehen.

# Rotstift (Margino), Lauf 2, 28.12.2026

**Stand:** App-Zweig `claude/hausaufgaben-leitbild` `84dd649225c4e57aa499c4674805f5833fa64902`. Prüfzweig `claude/pruef-rotstift1` `e651bdec259f3bb6c2a7177d1c3ad2995a13f24b` (Unterschied zur App nur `ci.yml`, `screenshots.yml`, `aktive_apps.txt`).

**Läufe:** Prüflauf **52195976704**, voller Fotosatz **52196008042** (27 Bilder, neu `25-text-kind`). Beide beim Schreiben ohne Ergebnis. 52193451971 und 52193450477 warteten noch auf einen Mac und sind abgebrochen. Der normale Abbruch griff nicht und hielt die neuen Läufe auf, deshalb erzwungen.

**Noch kein Nachweis, dass dieser Stand baut und die Tests grün sind.** Geprüft ist nur:
- Texte in 8 Sprachen: `check_strings.py` OK.
- Schreibprüfung (`-parse`) aller App- und Testdateien ohne Fehler.
- 13 der 14 neuen Tests unter Linux mit dem echten Rechen-, Lesart- und Satzcode: 5507 Prüfungen, 0 Fehler. Nachgebaut waren Satztrennung, Randzeichen und Punktetext. Der Test zu P3 und die Oberfläche liefen nicht.

## Zahlen (Liste des Prüfers, 277 Aufgaben)

| | vorher | jetzt |
|---|---|---|
| falscher Haken bemerkt | 160 | **275** |
| falscher Haken unbemerkt | 117 | **2** („12:30 − 1:30 = 11“, „x² = 49, x = 7“) |
| falsches Kreuz bemerkt | 277 | 277 |
| richtiges Urteil unnötig offen | 20 | **12**, alle Teilen durch „1/2“ |
| richtiges Ergebnis rot oder ersetzt | Fehler P1 | 0 |

- Die 275 bestehen aus 219 selbst nachgerechneten und 56, bei denen nur Antwort und Lösung der KI verglichen werden. **Grenze:** Macht die KI in Antwort und Lösung denselben Fehler, werden 218 von 277 bemerkt.
- Ist die Lösung der KI falsch und das Kind bekommt dafür ein Kreuz, werden 232 von 277 bemerkt. Der Rest sind vor allem Einheiten und Prozent, die die App nicht rechnet. Dort kann weiter ein Fehlerzeichen an einer richtigen Antwort stehen.
- Dazu 80 neue Bruch- und gemischte Aufgaben, Werte unabhängig nachgerechnet: alle falschen Haken und Kreuze bemerkt, 3 offen wegen mehrdeutiger Schreibweise.

## Je Punkt

| Punkt | Änderung | Test (`Nachpruefung2Tests`) |
|---|---|---|
| P1 | Neuer Rechner `SumReader.swift`: genaue Brüche, „½“, „2 1/2“, Punkt vor Strich, Klammern, Rest. Mehrdeutig („6 : 1/2“): nicht gerechnet, offen. Eigene Werte kommen nie in Antwort oder Lösung. Widerspricht die Lösung der KI der Rechnung, steht statt „Richtig ist …“ ein Hinweis | `testNoRightResultIsMarkedWrongOrReplaced`, `testFractionsKeepAnswerAndSolution`, `testContradictedSolutionIsNamedNotReplaced` |
| P2 | Lesarten auch als Teil von Satz, Gleichung oder Zahl mit Einheit; nur diese Stelle wird ersetzt. Nicht sicher einsetzbar oder zu beurteilen: offen, „Gewählt: …“, kein Haken | `testReadingInsideASentence…`, `testReadingThatCannotBePlaced…`, `testDecisionAgainstTheReadTextIsNoted` (auch die Zeilen des PDF) |
| P3 | Fehlersammlung bei Texten: gelbe Stelle, Art, sichere Regel, Verbesserung auf Tippen | `testCollectionShowsTextSolutionsOnlyOnTap` |
| P4 | Gelesene Antwort bleibt, mit Vermerk „auf dem Blatt stimmt es aber nicht“; „3,4“ bei „17 : 5“ bleibt | `testReadAnswerIsNeverLost` |
| P5 | „0,88“ gilt als richtig gerundet und bleibt zu. „600“ wird offen, nach „Ist richtig“ bleibt 600 | `testRoundedAndEstimatedAnswersStay` |
| P6 | Auch ohne „=“, mit Lücke, Kästchen, „a)“, „mal“, „1.200“, „5 + __ = 12“ | `testWrongTicksAreNoticed`, `testSumsWithoutPlainEqualsSignAreChecked` |
| P7 | Lösungssatz aus dem berichtigten Text | `testRepeatedMistakeIsFixedEverywhere…` |
| P8 | „¿“ und „¡“ | `testSpanishQuestionMarks…` |
| P9 | Teilpunkte der KI als dritte Wahl | `testPartialPointsAreAThirdChoice` |

Feste Liste: `Tests/RechenListe.swift` (277 + 80).

## Entscheidungen

1. **„6 : 1/2“ ist wörtlich nach Auftrag offen, auch bei richtigem Urteil.** Folge: Ein Blatt nur mit Teilen durch Brüche ist ganz „bitte nachsehen“. Der Prüfer wollte diese Aufgaben unangetastet. Soll das so sein, genügt eine Zeile am Ende von `AnswerCheck.doubt`. „6 : ½“ und „5 : 2 1/2“ sind eindeutig und werden gerechnet.
2. „Ist richtig“ ohne Lesart im Hinweis (gelesen 1, Lösung 7) ist die Entscheidung eines Menschen: Haken bleibt, darunter „So gelesen, von Hand als richtig bestätigt“.
3. Zwei Erwartungen aus Lauf 1 in `testBothReadingsAreOfferedWhenTheRightOneWasRead` geändert, weil der Auftrag sie umkehrt: Lösung bleibt 54 statt 56, Antwort bleibt 56 statt „?“. Sonst kein Test geändert oder entfernt.
4. Zahlenvergleich von Antwort und Lösung gilt in allen Fächern. Gibt es mehrere richtige Zahlen („Nenne eine gerade Zahl“), kann eine Aufgabe unnötig offen werden.
5. Fotoliste: 27 statt der dort notierten 26 Bilder. Eine feste Grenze habe ich in den Skripten nicht gefunden.

Kern, Proxy und gemeinsame Skripte unverändert. Datenblatt, Bezahlseite und Store-Texte brauchten keine Änderung.

## Offen

- Ergebnis beider Läufe. Auf Fotos ansehen: `25-text-kind`, `18-sammlung`. Neue Vermerke, „Gewählt: …“ und Teilpunkte sind auf keinem Foto zu sehen.
- Übersetzungen der 8 neuen Texte hat noch niemand gegengelesen.
- Wie die KI Brüche wirklich schreibt, zeigen nur echte Blätter.
- **Vor dem Hochladen:** zuerst das KI-Rezept mit `mark` von diesem Zweig veröffentlichen; auf `870de4ef4` fehlt es (geprüft in Lauf 1), sonst bleiben die Blätter ohne Zeichen.

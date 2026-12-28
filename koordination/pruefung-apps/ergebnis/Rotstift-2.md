# Rotstift (Margino), Lauf 2, 28.12.2026

## Nachtrag: Q1 bis Q6 (gilt vor allem, was weiter unten steht)

**Stand:** App-Zweig `claude/hausaufgaben-leitbild` `b048eff028d8029b7c593eab640aa8211eb1d86e`. Prüfzweig `claude/pruef-rotstift2` `e61b1086e9f031db0a6a1fd56132aeb13c7521ae`. **Neuer Prüflauf: 52199022692.** Beim Schreiben ohne Ergebnis. Der **vorige Lauf 52196750967** ist durch: Stand `a00be14d3` (ohne Q1 bis Q6) baut, 167 Tests, 0 Fehler, es gab nichts zu beheben. Fotolauf 52196008042 nicht angefasst, läuft noch; er zeigt den Stand vor Q1 bis Q6, also ohne die neuen Sätze.

**Noch kein Nachweis, dass dieser Stand baut und die Tests grün sind.** Geprüft: Texte in 8 Sprachen OK, Schreibprüfung aller Dateien ohne Fehler, Tests unter Linux mit teils nachgebauter Umgebung 5867 Prüfungen, 0 Fehler (ohne P3, Q6 und Oberfläche). Beispielblätter unverändert.

| Punkt | Änderung | Test (`Nachpruefung2Tests`) |
|---|---|---|
| Q1 | Neu `FormCheck.swift`: erkennt gekürzt, Dezimalzahl, gemischte Zahl, Bruch und Einheit in 8 Sprachen. Stimmt der Wert und fehlt nur die Form, bleibt das Urteil der KI, darunter „Der Wert stimmt, gefragt war gekürzt.“ (Ergebnis, Mappe, PDF, Kind). Ohne verlangte Form: Rückfrage „Beide Schreibweisen haben denselben Wert …“ | `testMissingFormKeepsTheVerdictAndSaysWhy`, `testSameValueInAnotherWritingAsksNeutrally` |
| Q2 | Zu bleiben: gerundet (0,67 zu 2/3, 67 % zu 66,7 %), Länge, Gewicht und Inhalt bis 2,5 % Abstand, „Nenne eine …“ | `testRoundedMeasuredAndExampleAnswersAreLeftAlone` |
| Q3 | „So gelesen, von Hand als falsch gewertet.“ | `testSameValueInAnotherWritingAsksNeutrally` |
| Q4 | „10 : 3 = 3“, Uhrzeit mit Punkt, über Mitternacht, Nummer „3:“ vor der Aufgabe | `testClockWithPointWholeRoundingAndNumbersAreLeftAlone` |
| Q5 | Unsichere Ziffer in einer Zahl wählbar, wenn sie nur einmal vorkommt | `testSingleDigitInsideANumberCanBeChosen` |
| Q6 | Unter dem Lösungsweg des Kindes: „Die App kann sich irren. Frag im Zweifel nach.“ | `testWayNamesThatTheAppCanBeWrong` prüft nur, dass der Satz in allen Sprachen da ist, nicht die Anzeige |

**Geänderte Zahlen (277 Aufgaben), Preis von Q2 und Q4:**
- Falscher Haken bemerkt: **270** statt 275. Neu unbemerkt sind 5 gröber gerundete Antworten: „5 : 6 = 0,8“, „10 : 6 = 1,7“, „2 : 3 = 0,7“, „1 : 3 = 0,3“, „11 : 12 = 0,9“. Die Erwartung in `testWrongTicksAreNoticed` ist deshalb um genau diese 5 Aufgaben **gelockert**.
- Macht die KI in Antwort und Lösung denselben Fehler: **240** statt 248 bemerkt. Die 8 sind auf Ganze gerundete Teilungen wie „50 : 6 = 8“. War dort ein Rest gefragt, merkt die App das nicht.
- Unverändert: richtiges Urteil unnötig offen 0, falsches Kreuz bemerkt 277, falsche Lösung mit Kreuz 251, die 80 Bruchaufgaben alle bemerkt.

**Entscheidungen und Grenzen:**
- Bei verlangter Form bleibt das Urteil der KI, wie es ist; die App macht aus „falsch“ nicht selbst „teilweise“.
- Der Satz aus Q6 steht bei jedem Lösungsweg, nicht nur bei nicht nachgerechneten Aufgaben.
- Sagt die KI „richtig“, obwohl die Form fehlt, merkt die App es nicht.
- „3: 7 · 8“ kann Nummer oder Teilung sein. Deshalb wird dort nur geprüft, wenn Antwort und Lösung sich widersprechen.
- Nicht gemacht (vom Prüfer als „leicht nachzurüsten“ genannt): „24:6“ ohne „=“, „£“ und „$“ vor der Zahl, „por“, „²“.
- Die 7 neuen Texte und der geänderte aus Q3 sind in den Fremdsprachen nicht gegengelesen.

Ab hier der Bericht zum Stand davor (`a00be14d3`).

**Stand:** App-Zweig `claude/hausaufgaben-leitbild` `a00be14d372f15f1d06b854711fa7af896c5b583`. Prüfzweig `claude/pruef-rotstift1` `1bd6ed013dc12d934311f98d4f35fb179adcaebe` (Unterschied zur App nur `ci.yml`, `screenshots.yml`, `aktive_apps.txt`).

**Läufe:** Prüflauf **52196750967** auf diesem Stand. Voller Fotosatz **52196008042** (27 Bilder, neu `25-text-kind`), auftragsgemäß nicht angefasst: Er läuft noch auf dem Stand davor (`84dd64922`), danach änderten sich nur Rechenprüfung und ein Hinweistext. Beide beim Schreiben ohne Ergebnis. Abgebrochen, jeweils vor Beginn des App-Baus: 52195976704, 52193451971, 52193450477 (der normale Abbruch griff nicht, deshalb erzwungen).

**Noch kein Nachweis, dass dieser Stand baut und die Tests grün sind.** Geprüft ist nur:
- Texte in 8 Sprachen: `check_strings.py` OK.
- Schreibprüfung (`-parse`) aller App- und Testdateien ohne Fehler.
- 15 der 16 neuen Tests unter Linux mit dem echten Rechen-, Lesart- und Satzcode: 5726 Prüfungen, 0 Fehler. Nachgebaut waren Satztrennung, Randzeichen und Punktetext. Der Test zu P3 und die Oberfläche liefen nicht.

## Zahlen (Liste des Prüfers, 277 Aufgaben)

| | vorher | jetzt |
|---|---|---|
| falscher Haken bemerkt | 160 | **275** |
| falscher Haken unbemerkt | 117 | **2** („12:30 − 1:30 = 11“, „x² = 49, x = 7“) |
| falsches Kreuz bemerkt | 277 | 277 |
| richtiges Urteil unnötig offen | 20 | **0** |
| richtiges Ergebnis rot oder ersetzt | Fehler P1 | 0 |

- Die 275 bestehen aus 243 selbst nachgerechneten, 6 mit einer Zahl nur aus der anderen Lesart und 26, bei denen nur Antwort und Lösung der KI verglichen werden. **Grenze:** Macht die KI in Antwort und Lösung denselben Fehler, werden 248 von 277 bemerkt.
- Ist die Lösung der KI falsch und das Kind bekommt dafür ein Kreuz, werden **251** von 277 bemerkt (vor der Ergänzung 232). Neu gerechnet: „3 m = 300 cm“, „3 m + 45 cm“, „250 ml · 4“, „20 % von 50“, „1/4 = 25 %“. **26 bleiben unbemerkt**, dort kann ein Fehlerzeichen an einer richtigen Antwort stehen:
  - Uhrzeiten (5), Flächen (1), „200 + 10 %“ und „80 − 25 %“ (2)
  - Einheit steht nur in der Lösung, nicht in der Aufgabe, z. B. „7 · 8 = 56 cm“ (6)
  - gröber gerundete Lösung, z. B. „0,7“ statt „0,67“ (5): gilt als richtig gerundet
  - Buchstaben, Hochzahl, Runden (5), „2.125 + 1“ mit zwei Lesarten je Land, „7 · 8 = 54“ mit Antwort in der Aufgabe (2)
- Dazu 80 neue Bruch- und gemischte Aufgaben, Werte unabhängig nachgerechnet: alle falschen Haken, Kreuze und Lösungen bemerkt, keine unnötig offen.

## Je Punkt

| Punkt | Änderung | Test (`Nachpruefung2Tests`) |
|---|---|---|
| P1 | Neuer Rechner `SumReader.swift`: genaue Brüche, „½“, „2 1/2“, Punkt vor Strich, Klammern, Rest. Bei „6 : 1/2“ gilt die übliche Lesart (12): einig bleibt unangetastet, offen bei Widerspruch oder wenn eine Zahl nur zur anderen Lesart passt (3). Eigene Werte kommen nie in Antwort oder Lösung. Widerspricht die Lösung der KI der Rechnung, steht statt „Richtig ist …“ ein Hinweis | `testNoRightResultIsMarkedWrongOrReplaced`, `testFractionsKeepAnswerAndSolution`, `testUsualReadingOfFractionsCounts`, `testContradictedSolutionIsNamedNotReplaced` |
| P2 | Lesarten auch als Teil von Satz, Gleichung oder Zahl mit Einheit; nur diese Stelle wird ersetzt. Nicht sicher einsetzbar oder zu beurteilen: offen, „Gewählt: …“, kein Haken | `testReadingInsideASentence…`, `testReadingThatCannotBePlaced…`, `testDecisionAgainstTheReadTextIsNoted` (auch die Zeilen des PDF) |
| P3 | Fehlersammlung bei Texten: gelbe Stelle, Art, sichere Regel, Verbesserung auf Tippen | `testCollectionShowsTextSolutionsOnlyOnTap` |
| P4 | Gelesene Antwort bleibt, mit Vermerk „auf dem Blatt stimmt es aber nicht“; „3,4“ bei „17 : 5“ bleibt | `testReadAnswerIsNeverLost` |
| P5 | „0,88“ gilt als richtig gerundet und bleibt zu. „600“ wird offen, nach „Ist richtig“ bleibt 600 | `testRoundedAndEstimatedAnswersStay` |
| P6 | Auch ohne „=“, mit Lücke, Kästchen, „a)“, „mal“, „1.200“, „5 + __ = 12“ | `testWrongTicksAreNoticed`, `testSumsWithoutPlainEqualsSignAreChecked` |
| Zusatz | Einfache Größen und Prozent (`QuantityReader.swift`) | `testSimpleUnitsAndPercentAreChecked` |
| P7 | Lösungssatz aus dem berichtigten Text | `testRepeatedMistakeIsFixedEverywhere…` |
| P8 | „¿“ und „¡“ | `testSpanishQuestionMarks…` |
| P9 | Teilpunkte der KI als dritte Wahl | `testPartialPointsAreAThirdChoice` |

Feste Liste: `Tests/RechenListe.swift` (277 + 80).

## Entscheidungen

1. „6 : 1/2“ nach Entscheidung des Hauptstrangs. Betroffen sind 12 Aufgaben der Prüferliste und 3 der 80; geprüft mit richtiger Zahl, in jeder Lesart falscher Zahl und der Zahl der anderen Lesart (3 statt 12). Letztere ist immer offen, auch wenn die KI sie als falsch wertet. Kein Eingabefeld für das Kind bei diesen Aufgaben. „8 : 4 / 2“ hat keine übliche Lesart und bleibt offen.
2. „Ist richtig“ ohne Lesart im Hinweis (gelesen 1, Lösung 7) ist die Entscheidung eines Menschen: Haken bleibt, darunter „So gelesen, von Hand als richtig bestätigt“.
3. Zwei Erwartungen aus Lauf 1 in `testBothReadingsAreOfferedWhenTheRightOneWasRead` geändert, weil der Auftrag sie umkehrt: Lösung bleibt 54 statt 56, Antwort bleibt 56 statt „?“. Sonst kein Test geändert oder entfernt.
4. Zahlenvergleich von Antwort und Lösung gilt in allen Fächern. Gibt es mehrere richtige Zahlen („Nenne eine gerade Zahl“), kann eine Aufgabe unnötig offen werden.
5. Fotoliste: 27 statt der dort notierten 26 Bilder. Eine feste Grenze habe ich in den Skripten nicht gefunden.

Kern, Proxy und gemeinsame Skripte unverändert. Datenblatt, Bezahlseite und Store-Texte brauchten keine Änderung.

## Offen

- Ergebnis beider Läufe. Auf Fotos ansehen: `25-text-kind`, `18-sammlung`. Neue Vermerke, „Gewählt: …“ und Teilpunkte sind auf keinem Foto zu sehen.
- Übersetzungen der 8 neuen Texte (einer davon jetzt geändert) hat noch niemand gegengelesen.
- Wie die KI Brüche wirklich schreibt, zeigen nur echte Blätter.
- **Vor dem Hochladen:** zuerst das KI-Rezept mit `mark` von diesem Zweig veröffentlichen; auf `870de4ef4` fehlt es (geprüft in Lauf 1), sonst bleiben die Blätter ohne Zeichen.

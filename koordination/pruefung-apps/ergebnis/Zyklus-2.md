# Zyklus (Calendula), Lauf 2: M1, M2, K11 bis K15

Grundlage `da338a843`. Neuer Stand `cb213bc59fe14cfc0b74674ce9d05883cfda00eb` auf `claude/zyklus-leitbild`.
Prüfzweig `claude/pruef-zyklus1`: `858744374be1748404a5a969181d38ca172c96c9`.

## Belege
- **Xcode:** kein Ergebnis. Seit Beginn der Nachprüfung hat noch kein Bau mit Xcode stattgefunden. Prüflauf 52193076950 (Übersetzungen und Proxy grün, „App bauen“ wartet) und voller Fotosatz 52193934977 (angelaufen) gehören zu `858744374`; beide inzwischen abgebrochen, siehe „Nachbesserung“ unten. Die überholten Läufe 52190067927 und 52190558616 warteten noch und sind abgebrochen (erzwungen, weil der Baujob den normalen Abbruch übergeht).
- **Linux:** Rechen-, Tagebuch- und Berichtsteil (Datenbank als Liste nachgebildet): 124 Tests, 0 Fehler. `testOpeningTheAppLogsNothing` und 13 ältere Tests laufen dort nicht. Alle Quelldateien und Tests lassen sich syntaktisch lesen; die Ansichten sind damit **nicht** übersetzt.
- **Gegenprobe:** 13 Änderungen einzeln zurückgenommen, jedes Mal schlug mindestens ein passender Test an (M1 vier, M2 fünf, K12, K13, K14, K15 je eine).
- **Texte:** 8 Sprachen, `check_strings.py`: Übersetzungen OK. 7 neue Texte, 3 geänderte; Übersetzungen nicht von Muttersprachlern gegengelesen.

## Je Punkt
| Nr. | Änderung | Test (`NachpruefungTests`) |
|---|---|---|
| M1 | `CycleMath.verdicts`: Vergleich mit den letzten sechs gezählten Zyklen davor; zwei lange unter drei aufeinanderfolgenden zählen, auch über 60 Tagen. Rat aus allen Längen ohne positiven Test, auch den vermuteten: „Fehlt kein Eintrag, sprich mit deiner Frauenärztin“ | `testCyclesThatBecomeLongCount` (die vier Reihen; Mittel 50, 40, 55, 66), `testTransitionFromShortToLong`, `testForgottenPeriodsStayAGuess`, `testAdviceSeesSuspectedLengths` |
| M2 | Eigener Vermerk „Dauer nicht bekannt“. Kalender und Einlesen beenden nur geänderte Perioden. „Nein“ fragt nach dem letzten Tag (auch „Weiß ich nicht“). „1 Tag“ lässt sich am Tag im Kalender ändern, die Tabelle weist darauf hin | `testCalendarEndsOnlyWhatWasChanged`, `testCalendarKeepsTheRunningPeriod`, `testNoAsksForTheLastDay`, `testLastDayUnknownOrFirstDay`, `testOldOneDayCanBeChanged`, `testImportLeavesSingleDaysAsStart`, `testUndoOfTheStartKeepsUnknownLength` |
| K11 | Erster Start: derselbe erklärende Satz wie beim Nachtragen | **kein Test**, reine Anzeige; am Foto zu prüfen |
| K12 | Ohne zwei eigene Zyklen fruchtbare Tage drei Tage früher und später, je Zyklus voraus mehr | `testFertileDaysAreWiderWithoutHistory` |
| K13 | Kalender zeigt Umriss und blaue Fläche übereinander, auch vorgelesen | `testCalendarShowsBothSigns` |
| K14 | Eigene Spalte „Wohlbefinden“ (ruhig, glücklich, energiegeladen), Vorschau und PDF aus demselben Inhalt | `testReportSeparatesWellbeing` |
| K15 | Ende-Vermerk bleibt, wenn ein früherer Tag dazukommt; nur eine neue Blutung heute öffnet die Periode wieder | `testEarlierDayKeepsTheEnd` |

## Geänderte ältere Tests (bitte ansehen)
K12 widerspricht vier alten Tests, die sieben Tage auch ohne eigene Zyklen festschrieben. Dort stehen jetzt die neuen genauen Werte, kein Test ist entfernt: `testForecastWithoutHistoryUsesQuestionnaire`, `testProjectedCalendarDays`, `testUpcomingFertileShiftsPastWindow`, `testReminderDates`.

## Entscheidungen
- **Zwei nacheinander vergessene Perioden** ergeben einen Abstand von etwa 84 Tagen: bleibt Vermutung. Zwei einzeln vergessene kurz hintereinander (56, 56) sind von echten langen Zyklen nicht zu unterscheiden und zählen, wie beauftragt; der Rat sagt deshalb „Fehlt kein Eintrag“.
- Zwei lange gelten nur als Wiederholung, wenn der längere unter dem 1,75-Fachen des kürzeren liegt (50 und 100: Im zweiten fehlt eher eine Periode).
- Werden Zyklen allmählich länger, zählt auch der Vergleich mit dem letzten Zyklus.
- Ein einzelner nachgetragener Tag (Kalender, Eintrag, Sicherung) gilt als „nur der Beginn“. Wer eine längere Periode bewusst auf einen Tag kürzt, hat die Dauer angegeben.
- Eine Sicherung enthält keine Enden: Eine echte eintägige Periode steht nach dem Einlesen auf „–“ und lässt sich bestätigen.
- Beim ersten Start bleiben die üblichen Tage eingetragen (vom Prüfer als Möglichkeit genannt), jetzt mit Ansage.

## Offen
- Bau und Tests mit Xcode, Fotos; am Gerät: Auswahl des letzten Tages, Zeichen übereinander, fünf Spalten im PDF bei langen Wörtern (nl, fr).
- Die Musterseite im Verlauf (Premium) zählt weiter auch „ruhig“ und „glücklich“; ihr Titel ist neutral, die Store-Texte sprechen von „Beschwerden“. Nicht beauftragt, nicht geändert.
- Marke, Anschrift, Ja des Inhabers zu den fruchtbaren Tagen.

# Nachbesserung: M3, K16, K17

Grundlage `cb213bc59`. Neuer Stand `6b8a059a157f4c5f3b14a289f9c32783385de63d` auf `claude/zyklus-leitbild`. Prüfzweig `claude/pruef-zyklus2`: `e5438b1a9765b211add858bbb936df8ec56d65c2`. Wo sich dieser Abschnitt und der Teil oben widersprechen (einzelner Tag, Sicherung, Prüfläufe), gilt dieser.

## Belege
- **Xcode:** weiter kein Ergebnis. Prüflauf 52197324789 (Übersetzungen und Proxy grün, „App bauen“ wartet), voller Fotosatz 52197507623. Die Läufe 52193076950 und 52193934977 sind abgebrochen, ihr App-Bau hatte noch nicht begonnen.
- **Linux:** 135 Tests, 0 Fehler (14 laufen dort nicht). Ansichten nur syntaktisch gelesen, nicht übersetzt.
- **Gegenprobe:** 11 Änderungen einzeln zurückgenommen, jedes Mal schlug mindestens ein Test an.
- **Texte:** 8 Sprachen, `check_strings.py`: Übersetzungen OK; nicht von Muttersprachlern gelesen.

## Je Punkt
| Nr. | Änderung | Test |
|---|---|---|
| M3 | Nur `CycleMath.spans(periodDays:…)` entscheidet, ob eine Dauer bekannt ist: letzter Tag genannt oder am Folgetag „keine Blutung“/Schmierblutung. Sonst „–“, nicht im Durchschnitt, nicht in der üblichen Dauer. Ist die übliche Dauer erreicht, fragt die App einen Tag weiter, sonst erführe sie das Ende nie | `testTwoLoggedDaysAreNoLength` (Ablauf A), `testUnansweredQuestionIsNoLength` (B und C, fünf Monate), `testUnknownLengthKeepsTheAverage`, `testAsksOneDayBeyondTheUsualLength`, `testNextDayWithoutBleedingEndsThePeriod`, `testFilledDaysAreNoKnownLength`, `testOldEndsCarryAHint`, `testBackupKeepsKnownEnds`, `testRandomDiariesNeverInventALength` (60 Tagebücher mit je 25 Schritten) |
| K16 | Unbestätigte lange Zyklen: „56 **“ mit Erklärung in Bericht und Tabelle, im Verlauf „Periode nachtragen“, „Der Abstand stimmt“ und ein Satz, wie man nachträgt. Zählen unverändert | `testCountedLongCyclesStayMarked` |
| K17 | Musterseite und „An den Periodentagen“: Beschwerden zuerst, „Wohlbefinden“ als eigener Abschnitt | `testPatternsPutWellbeingApart` |

## Entscheidungen
- **Kalender fragt beim Speichern** „Hast du alle Tage der geänderten Periode eingetragen?“, aber nur, wenn eine Periode ein neues Ende bekommt. Erst „Ja, alle Tage“ macht die Dauer bekannt.
- **Tageseinträge** allein machen eine Dauer nicht bekannt, auch mehrere hintereinander. Das ist strenger als der Vorschlag des Prüfers, folgt aber der Vorgabe „nie wegen der Zahl der Tage“. Am Tag im Kalender lässt sich der letzte Tag mit einem Tipp nennen.
- **Erster Start:** Die aufgefüllten üblichen Tage bleiben eingetragen, ihre Dauer steht auf „–“.
- **Alte Daten:** Enden aus älteren Fassungen gelten weiter, mit „5 °“ und Hinweis. Ohne Vermerk: unbekannt. Kein Eintrag geht verloren.
- **Sicherung:** enthält jetzt am letzten Tag das bekannte Ende. Alte Sicherungen lassen sich weiter lesen, ihre Dauern sind dann unbekannt. Eine ältere Fassung der App liest solche Zeilen einer neuen Sicherung nicht; die App ist noch nicht veröffentlicht.
- Der Rat bei langer Blutung (über 7 Tage) zählt alle eingetragenen Tage, auch ohne bekanntes Ende: Kürzer war sie nicht.
- Im Verlauf stehen die Knöpfe für die letzten zwei langen Zyklen offen, für weitere nach dem Antippen des Stiels.

## Geänderte Tests (bitte ansehen)
- `testSuggestionUsesTheOwnLength` (Lauf 1): Das Ende der Vorperiode wird jetzt ausdrücklich genannt, die Erwartung ist gleich.
- Aus Lauf 2, wegen M3 mit neuer Erwartung: `testOldOneDayCanBeChanged` („1 °“ statt „1“), `testImportLeavesSingleDaysAsStart`, jetzt `testImportWithoutEndsKeepsTheLengthUnknown` („–“ statt „3“). Die Kalender-Tests nennen zusätzlich, ob alle Tage eingetragen sind.

## Neue Fotomotive
40 Satz beim ersten Start, 41 beide Kalenderzeichen, 42 Frage nach dem letzten Tag, 43 PDF (dazu fr, nl), 44 Berichtsvorschau, 45 Verlauf mit langen Zyklen, 46 Musterseite, 47 Tabelle.

## Offen
Bau und Tests mit Xcode, Fotos, Prüfung am Gerät; ob Motiv 42 den Auswahldialog zeigt, klärt erst das Foto. Marke, Anschrift, Ja des Inhabers zu den fruchtbaren Tagen.

# Nachtrag Lauf 4 (28.12.)

**Stand:** App-Zweig `55d0b6ff1c3d12b4e29ab4f7093b67c2365aaf71`, Prüfzweig `claude/pruef-zyklus3` `b0d9ad879036bfb26537bdeb71630798baf6a7ad`. Prüflauf 52262932720 („App bauen“ wartet) und voller Fotosatz 52263557454 laufen, Ergebnisse offen.

## Roter Prüflauf 52197324789
`NachpruefungTests.swift`, Zeilen 325 und 792: Aufruf direkt an einer Zahl. Das Xcode der CI lehnt das ab, das Swift 6.0.3 unter Linux nicht. Eingeklammert; in den anderen Testdateien kommt das Muster nicht vor. Weitere Fehler nur in Xcode sind möglich, der Bau brach dort ab.

## Belege
- **Linux:** 143 Tests, 0 Fehler (Rechen-, Tagebuch- und Berichtsteil wirklich übersetzt; Tests, die Ansichten brauchen, laufen dort nicht). Ansichten nur syntaktisch gelesen, nicht übersetzt.
- **Gegenprobe:** acht Änderungen gemeinsam zurückgenommen; für K18, K19, E1, E2 (Hinweis, Zahl), E4 und E5 schlug je der passende Test an. E3 schlug zuerst nicht an (Beispiel ohne Trennstelle); Test mit „Schlaflosigkeit“ verschärft, Gegenprobe wiederholt, jetzt schlägt er an.
- **Texte:** 8 Sprachen, `check_strings.py`: Übersetzungen OK; nicht von Muttersprachlern gelesen.

## Je Punkt
| Nr. | Änderung | Test |
|---|---|---|
| E1 | Kurze Frage („Hattest du vom 25. bis 28. Dez. noch deine Periode?“), zwei gleich breite Knöpfe „Ja“/„Nein“; der letzte Tag wird in einem Blatt von unten gefragt, ebenso bei „Periode beendet“ | `testOpenQuestionNamesTheDays` (nur Text) |
| E2 | Ein Hinweis unter dem Bild mit „Nachtragen“ und „Stimmt so“; „Ø 40“ rechts an der Linie, Zahlen ausgespart; Bild 20 pt niedriger. Ob „Nachtragen“ ohne Scrollen passt, zeigt erst Foto 45 | `testHistoryShowsOneHint`, `testAverageLabelMatchesTheHead` |
| E3 | Zwei Zeilen je Zyklus, umbrochen wird nur zwischen den Angaben; Kopfleiste deckend | `testPreviewLinesAreShort` (nur Text) |
| E4 | Ab zehn Tagen keine Ziffern in der Säule, nur Anfang und Ende mit Monat; Säule höher | `testFertileWindowNamesOnlyItsEnds` |
| E5 | Spalte „Beschwerden“, feste Spaltenbreiten. Die Leere über dem Titel kam vom Foto (ans Ende gerollt), nicht von der App; Motiv 47 rollt nicht mehr | `testTableColumnHoldsOnlySymptoms` |
| K18 | Einzeln und verspätet eingetragen: „Heute“ fragt bis sieben Tage nach dem letzten Tag nach dem Ende. Eingetragen wird nichts von selbst | `testDaysLoggedLateAreAskedAbout` |
| K19 | Die Zeile „Ø“ bleibt, Periode „–“, wenn keine Dauer bekannt ist | `testAverageRowStaysWithoutKnownLengths` |

## Entscheidungen
- Mehrere lange Zyklen: Der Hinweis nennt den jüngsten, nach der Antwort den nächsten. Der Rat zur Ärztin steht höchstens einmal darin.
- Fruchtbare Fenster unter zehn Tagen behalten ihre Ziffern. „Nicht zur Verhütung“ bleibt stehen.
- Notizen und Wohlbefinden stehen nicht mehr in der Tabelle; Notizen bleiben am Tag im Kalender.
- Nicht gebaut, weil nicht im Auftrag: Pfeil „Periode“ (Bericht A, D6), Kalender (Bericht C, D4).

## Geänderter Test (bitte ansehen)
`testRandomDiariesNeverInventALength` rechnet auf Apple-Geräten 12 statt 60 Tagebücher (Laufzeitregel), unter Linux weiter 60. Prüfungen und Schwellen sind gleich. Mit 12 lief er unter Linux in der Gegenprobe ohne Fehler.

## Offen
Bau und Tests mit Xcode, Fotos, Laufzeit der Tests auf dem Mac, Prüfung am Gerät, Marke, Anschrift, Ja des Inhabers zu den fruchtbaren Tagen.

# Nachtrag Lauf 5 (28.12.)

**Stand:** App-Zweig `7b366b8df8c635f3d3c8827e1790e36b245918a5`, Prüfzweig `claude/pruef-zyklus4` `72d6c4782ad430765cdaeaab92ebb70f8ff095dc`, nur Prüflauf 52279089731 (wartet, Ergebnis offen). Fotosatz 52263557454 läuft weiter auf dem Stand von Lauf 4; sichtbar hat sich für die acht Sprachen seither nichts geändert.

## Roter Prüflauf 52262932720 (App übersetzt, 154 von 157 Tests grün)
- **Ursache aller sechs Meldungen: der Test, nicht die App.** Der Mac der Prüfläufe ist englisch, die Tests suchten deutsche Wörter. Auch `testHistoryShowsOneHint`: Er zählt „Frauenärztin“, im englischen Text steht „gynaecologist“. Kein Datums- oder Zeitzonenfehler, alle Daten sind fest. Unter Linux mit Englisch genau so nachgestellt.
- **Behoben:** Die drei Tests geben Deutsch vor (`inLanguage`), Erwartungen unverändert oder strenger: „28. Dez.“ steht jetzt fest im Test; dazu ein englischer Fall.
- **Übrige Tests durchgesehen:** `testNeutralNotificationsNameNothingPrivate` suchte auf dem englischen Mac deutsche Wörter in englischem Text und konnte dort nie anschlagen. Prüft jetzt Deutsch und Englisch, auch kleingeschrieben. Sonst kein Fall: Die anderen vergleichen mit `T()`.

## Mischung in der App: ja, ein Fall, behoben
- Eingestellt „Wie das iPhone“ und das iPhone in einer Sprache, die die App nicht kennt (etwa Schwedisch): Die Sätze sind englisch, Datum und Zahlen richteten sich nach dem iPhone. Jetzt immer die Sprache der Texte, die Region bleibt (`AppLanguageChoice.locale`, Test `testDatesFollowTheLanguageOfTheTexts`). Mit der alten Regel schlägt er an.
- Andere Region als Sprache (Deutsch in den USA) mischte nicht.

## Belege
Linux: 144 Tests, 0 Fehler, je einmal auf Deutsch und auf Englisch. Ansichten nicht geändert. Offen: Bau und Tests mit Xcode, Fotos, Prüfung am Gerät.

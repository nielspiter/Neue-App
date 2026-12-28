# Zeilenweise (ManuLinea) – Bau nach der Prüfung vom 28.12., Runde 1

**Stand:** Zweig `claude/uebersetzer-leitbild`, Commit `5aff1c7a9c9057156aad761c9c342cf6050ccccf` (davor eigener Kern-Commit `d2bebb49e`, nur Q6). Ausgangsstand war b3d287f64.
**Prüfzweig:** `claude/pruef-zeilenweise1`, Commit `a15d24488a6877774483032946ea87bb68fdf7f5`.
**Läufe auf GitHub:** Kern-Tests, Bau und App-Tests 52209031230; voller Fotosatz 52208861067. Beide sind gestartet, ihr Ergebnis steht noch aus. (Der erste Lauf 52208675590 ließ die Kern-Tests aus; vor dem Bau abgebrochen und von Hand neu gestartet.)

## Was hier schon lief und was nicht
- Vermittler: Typprüfung ohne Fehler, 100 Tests ohne Fehler. `check_strings.py` ohne Fehler.
- Unter Linux übersetzt und ausgeführt: nur die reine Logik (Textausgabe, Fakten, Lesemodell, Wortsuche). `DoubtTests` ohne den PDF- und Foto-Teil 14, `CorrectionTests` 19, ohne Fehler. Datumsangaben liefen dort mit Ersatz-Formaten.
- Nicht übersetzt: Oberfläche, Kamera, Entwurf, PDF, Fotostreifen. Das zeigt erst der GitHub-Lauf; `DraftTests`, `DoubtExportTests`, `CaptureRotationTests` sind noch nie gelaufen.
- Dass die neuen Tests ohne die Änderung scheitern, ist nicht am alten Stand nachgefahren; die meisten benutzen neue Funktionen und ließen sich dort nicht einmal übersetzen.

## Je Punkt
| Punkt | Änderung | Test |
|---|---|---|
| Q1 | `Doubt.swift`: „[?]“ und „[unleserlich]“ an einer Stelle für Kopie, Teilen, PDF, Titel, Übersetzung, Liste; eine Zeile Erklärung, sobald ein Zeichen vorkommt. Steht das Wort nicht in der Übersetzung, wird es darunter genannt | `testOpenWordsCarryTheirSign…`, `testUnsureWordIsNamedBehind…`, `testGapsAreNamed…`, `testPDFCarriesTheSigns…` |
| Wächter | 400 Zufallsseiten, fester Startwert, alle Ebenen, vor und nach dem Entscheiden. Er vergleicht die offenen Wörter der App mit der Textausgabe. Das PDF nutzt dieselben Funktionen, geprüft an einem festen Beispiel | `testNoUnsureWordEverLosesItsSign` |
| Q2 | Zeile „unsicher“ ohne genanntes Wort: Hinweis in der Zeile, in der Leiste gezählt, in jeder Ausfuhr; nach Handänderung weg | `testUnsureLineWithoutAWord…` |
| Q3, K5 | Ereignis unsicher, solange Tag, Monat, Jahr oder Name offen ist; Name nach der Wahl entschieden | `testUnsureDayMakesTheEvent…`, `testDatePartsAreRecognised` |
| Q4 | Nur Lücken gelesen: eigener Hinweis, zählt nicht | `testAPageOfGapsIsNotUsable`, `testUnreadablePageDoesNotCount…` |
| Q5 | Rezept nennt linken und rechten Rand je Zeile; Nachbarspalte wird ausgeblendet; passt die Aufteilung nicht sicher, wird nichts markiert | `testWordOfTheLeftColumn…`, `testLineKnowsItsColumn`, `testStripOfAColumn…`, Vermittler-Tests |
| Q6 | Kern: Drehwinkel beim Auslösen auch auf dem iPhone, nur wenn es quer liegt. Vorschau, Hochformat und Entfernungs-Messung unverändert | `CaptureRotationTests` (nur die Rechnung) |
| Q7 | Ohne Adresse ehrliche Meldung; Beispiel als Ergebnis nur noch in Fotoläufen | `testWithoutAnAddress…` |
| Q8 | C617.1 im Datenblatt der App | `testPrivacyManifestNamesEverythingSent` |
| Q9 | Lesung, Berichtigungen und Fotos sofort als Entwurf; nach Neustart „Weiterlesen“ oder „Verwerfen“; beim Löschen aller Daten mit weg | `testDraftSurvivesARestart…`, `testDraftDisappears…`, `testDeletingAllData…` |
| K1 | „Übersetzung passt“ beim Ändern einer Zeile | `testTranslationCanBeConfirmed` |
| K2 | Seitenzahl auch in den PDF-Zeilennummern („2/1“) | `testLinesOfSeveralPages…`, PDF-Test |
| K3 | „1843-03“ und der alte 29. Februar werden ausgeschrieben | `testMonthAndOldLeapDay…` |
| K4 | Gelöschte Seite nimmt ihre zwischengespeicherte Antwort mit | `testDeletedPageLeavesNoCachedAnswer` |
| K6 | Scheitert das Ablegen, sagt die App es; Entwurf bleibt, kein halber Eintrag | `testFailedSavingKeepsTheDraft…` |
| K7 | Datenschutzseite nennt den richtigen Weg zum Löschen und den Entwurf | kein Test (Text) |

Beim Wächter-Test gefunden und behoben: War vorn in der Zeile eine kürzere oder längere Lesart gewählt, stand die Markierung eines späteren, nicht eindeutigen Worts daneben.

## Roter Lauf 51120941200
„Weiterlesen“ auf Seite 4 landete auf Seite 2: Das Nachrücken fiel mitten in den Bildaufbau und wurde zurückgenommen. Das ist im Ausgangsstand seit 24.12. in `ReadingDesk` geändert, dazu gibt es `testReadingPositionOnFourthPageWithLongLines`. In dieser Runde war daran nichts zu ändern; ob es hält, zeigt der neue Lauf.

## Entscheidungen
- Höchstens ein Entwurf; eine neue Lesung ersetzt ihn.
- Ohne bekannte Lage markiert die App vorsichtiger: von 32 Beispielzeilen 25 statt 32. Mit Lage alle 32. Zwei nebeneinanderliegende Zeilen kamen in 1 von 310 Paaren trotzdem durch. Ältere Seiten in der Mappe haben keine Lage und zeigen daher seltener Wortausschnitte.
- „Neu übersetzen“ bleibt aus.
- Bestehende Test-Erwartung „[unlesbar]“ auf „[unleserlich]“ geändert, weil der Auftrag diesen Wortlaut verlangt.

## Offen
- **Vor dem Hochladen:** Rezept `zeilenweise` Fassung 3 auf den Sammelzweig `claude/project-thread-hebc7k` bringen und veröffentlichen. `zeilenweise_uebersetzen` nicht veröffentlichen. Ob die KI die Ränder und Spalten zuverlässig liefert, ist nicht mit echten Seiten geprüft.
- **Q6 am Gerät prüfen:** iPhone quer in beide Richtungen, danach Hochformat. Der Kern-Commit wirkt auf alle Apps, die ihn übernehmen.
- **Knopf „Drehen“ vor dem Senden fehlt:** Zwischen Kamera und Senden hat der Kern keine Stelle, an der die App eingreifen kann. Das braucht eine weitere Kern-Änderung.
- Wird ein Personenname nur von Hand in der Zeile geändert (keine Lesart gewählt), bleibt er in „Namen und Daten“ als unsicher stehen.
- Start und Mappen-Vorschau zeigen keine Zeichen; sie waren nicht im Auftrag genannt.

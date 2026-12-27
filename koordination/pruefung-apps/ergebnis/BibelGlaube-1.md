# BibelGlaube (Lucevia) · Lauf 1 · Baubericht

- App-Zweig `claude/bibel-leitbild`, Code b2b30c86c (vorher c74104fb8). Prüfzweig `claude/pruef-bibel1`.
- Tests: Commit e754f7e25 (Prüfzweig, App-Code gleich b2b30c86c) lief laut Steuerung auf dem Mac des Inhabers mit 105 Tests und 0 Fehlern (vorher 92, 13 neu). Das Protokoll habe ich nicht selbst gesehen.
- GitHub: CI 52178479275 baute und testete am 27.12. um 22:45 UTC noch, Ergebnis offen.
- Fotos: voller Satz angefordert, Lauf 52183204055 (ein Mac), am 27.12. um 22:45 UTC gestartet, Ergebnis offen.
- Kern, Proxy und gemeinsame Skripte: unverändert.

## Mängel aus „27.12., Funktion nach Umbau“

| Nr. | Änderung | Test (scheitert ohne die Änderung) |
|---|---|---|
| M1 | `RefParser` löst Kurzformen zuerst nach der App-Sprache auf (`BookAbbreviations`, neue Datei, dazu die gedruckten Kürzel), dann Anfang des Namens dieser Sprache, dann Deutsch/Englisch, dann übrige Sprachen. Akzent zählt zuerst: portugiesisch „Jó“ = Hiob, „Jo“ = Johannes. Mehrdeutiges wird nicht geraten: Stellenwahl fragt „Welche Stelle meinst du?“ und zeigt alle, die Suche zeigt je eine Zeile. Stellen, die es nicht gibt, fallen heraus („Gn 40“ kann nur Genesis sein). | `testEveryPrintedShortNameFindsItsBook` (66 Bücher × 8 Sprachen, Kürzel und Namen), `testCommonAbbreviationsInEveryLanguage` (je Sprache zwei gängige Reihen, 1.056 Formen), `testSameShortFormMeansAnotherBook`, `testAmbiguousFormsOfferEveryBook` |
| M2 | C617.1 (Datei-Zeitstempel) in `PrivacyInfo.xcprivacy` | `testPrivacyManifestNamesBothReasons` |
| K1 | Hilfeseiten DE/EN nennen „Plan ab heute fortsetzen“ und „Alle Tage“ | `testHelpPagesNameRealButtons` |
| K2 | **offen**, wartet auf die Angaben des Inhabers | – |
| K3 | Kreuz fragt bei geändertem Text: Sichern, Änderungen verwerfen, Abbrechen. Zusätzlich: Beendet iOS die App im Hintergrund, steht der Entwurf beim nächsten Öffnen dieser Notiz wieder da (`NoteDraft`) | `testNoteIsNotLostSilently` (Erkennung und Entwurf; das Fenster selbst ist nicht automatisch getestet) |
| K4 | „Notiz“ nur bei genau einem Vers, sonst blass wie „Vergleichen“ | `testNoteNeedsOneVerse` |
| K5 | Haken zurück (`ReadingLog.untick`) löscht nur, was der Haken eingetragen hat; frei Gelesenes behält sein altes Datum. Auch geschützt: im anderen Plan abgehakt, in einem beendeten Plan gelesen | `testUntickKeepsWhatWasReadFreely`, `testUntickRespectsOtherPlansAndStoppedPlans` |
| K6 | Nochmals gelesen erneuert `readAt` | `testReadingAgainRenewsDate` |
| K7 | Gehört zählt nur, wenn alle Verse zu hören waren. Beim Vorlesen gilt auch die 15-Sekunden-Regel nicht mehr, weil der Text dort von selbst ans Ende rollt | `testOnlyWholeChapterCountsAsHeard` (die 15-Sekunden-Sperre nur am Quelltext) |
| K8 | „Alle Tage“ öffnet das erste offene Kapitel | `testDayOpensAtFirstOpenChapter` |

## Entscheidungen

- Italienisch „Gn“ bietet Jona (druckt die App so, CEI) und Genesis (ältere Gewohnheit) an.
- Weitere echte Mehrdeutigkeiten mit Auswahl: DE „Pr“, EN „Mc“ und „Ez“, FR „Es“ und „Je“, NL „1 Ko“, PL „Ro“.
- Ein einzelner Buchstabe findet nur ein Buch, wenn er üblich ist (polnisch „J“); sonst „nicht gefunden“ statt des ersten Buchs.
- Wer ein Kapitel im Plan wirklich bis zum Ende gelesen hat (Ende gesehen, 15 Sekunden) und dann den Haken zurücknimmt, behält es unter „Ich“ als gelesen; der Plan-Tag ist wieder offen.

## Ohne Mac geprüft

- Alle vier Tests zu M1 sowie die Tests zu K3 bis K8 unter Linux übersetzt und ausgeführt: 0 Fehler (K3 bis K8 mit nachgebautem Speicher, ohne Oberfläche und ohne echte Stimme).
- `scripts/check_strings.py`: Übersetzungen OK (drei neue Texte in 8 Sprachen).

## Offen

- K2 (Name, Anschrift, E-Mail auf Hilfe- und Datenschutzseite).
- Die Listen der Kurzformen beruhen auf Fachwissen; die Vergleichsseiten im Netz waren aus dieser Umgebung gesperrt. FR, ES, IT, PT, NL, PL hat kein Muttersprachler gegengelesen, ebenso die drei neuen Texte.
- Nur am iPhone prüfbar: Vorlesen mit echter Stimme, Mitteilungen, Kauf.
- CI 52178479275 und Fotolauf 52183204055 abwarten. Danach Fotos vom Prüfzweig auf den App-Zweig einsammeln und alle ansehen; beides ist noch nicht geschehen. Die Bilder, die heute auf dem App-Zweig liegen, sind vom alten Aufbau und nicht zu benoten.
- Ohne eigenes Foto: die Auswahl bei mehrdeutiger Stelle und die Rückfrage bei geänderter Notiz (kein Eintrag in `screenshots.txt`).

# Vorfahrt (Etavo), Bau 2: Design-Runde 1 (E1–E5) und M1–M5

**Stand:** App-Zweig `claude/fuehrerschein-leitbild`, Commit 48e40c25180eb802b6a1574ee1a2b1ab0b831d2d
**Prüfzweig:** `claude/pruef-vorfahrt2`, Commit 0ab797c9b5fcb74c577eb4968549d40464f561c7
**Läufe:** Bau und Tests 52260353472, voller Fotosatz 52260354189. Bei Übergabe beide noch ohne Ergebnis.
**Vorgeprüft unter Linux:** 66 Tests, 0 Fehler. `check_strings.py` OK, 364 Texte je Sprache. Die Seiten selbst sind nur auf Schreibfehler geprüft (`-parse`), nicht übersetzt; 37 Tests brauchen iOS. Neue Fotos hat noch niemand gesehen, alle Maße sind aus den alten Fotos gerechnet.

| Punkt | Änderung | Test |
|---|---|---|
| E1 | Unter dem Urteil nur Prozentzeile und Vorbehalt (13 pt grau). Gesehen/geübt/falsch und „Am unsichersten“ hinter „So rechnen wir“. Fahrspuren 232 auf 200 pt. Größte Schrift: beide Knöpfe vor dem Verlauf | testExamPageShowsTwoShortLines, testExamButtonsFitAboveTheBar |
| E2 | Alle fünf Tagesstraßen 374 pt hoch (bei 402 pt Breite), Fahrbahnbreite gleich. Der Sprachhinweis ersetzt das Schild, bis er geschlossen ist. Schildzeile 64 pt. Vorschauzeile wächst nicht über die Unterzeile | testDayRoadsLeaveRoomBelow, testContentHintReplacesTheSign |
| E3 | Übersehenes: Haken in Tinte, Rand 2 pt, „Fehlte.“. Frage bleibt 16 pt halbfett über dem Urteil (30 pt). Kreuzung und Schild vor und nach dem Prüfen gleich groß | testEveryRightAnswerHasACheck, testQuestionStaysAfterChecking |
| E4 | Zwei Fünfer: „Zwei 5-Punkte-Fragen falsch“ an der Linie, roter Haltebalken, auch in der Vorlesehilfe. Urteil 40 pt, einzeilig. Fehlerzeilen anfangs geschlossen mit „Thema, n Fehlerpunkte“; Pfeil unten = zu, oben = offen | testFivesCaptionNamesTheReason, testMistakeRowArrowAndDetail |
| E5 | „Heute“ unter der heutigen Spalte, Monat unter der ersten Woche, die in ihm beginnt. Darunter: gelb „11 Etappen geschafft“, Zielband „Prüfung“. „Ihre Prüfung“ entfällt, die Zeile darunter sagt „bis zur Prüfung“. Zeilen 50 pt | testTodayIsUnderItsWeek, testDayGridNamesEveryMonth |
| M1 | b02 und b08 mit genauer Fundstelle, DE und EN | testBreakdownSourcesAreExact |
| M2 | Hilfeseite nennt beide Bedingungen der Prüfungsreife | kein Test, nur Text |
| M3 | Speicher-Hinweis auch in Runde und Prüfung, einmal je Ausfall | testSaveWarningAppearsOncePerFailure (nur die Regel, nicht die Anzeige) |
| M4 | Satz zur Gratis-Prüfung nur bei heute begonnener Prüfung | testQuitTextNamesTheFreeExamOnlyToday |
| Gratis-Anzeige | bisher ohne Test | testFreeExamsLeftAreShown |
| Datenschutz-Datei | Foto und Geräte-Kennung gemeldet, wie Fundwert | testPrivacyManifestNamesWhatIsSent |

## Entscheidungen
- Der Vorbehalt „keine Garantie“ bleibt offen neben den Prozenten. Bericht A wollte ihn verstecken; das widerspräche N1.
- Fahrspuren 200 statt 170 pt (B): Bei 170 pt stimmten die Abstände der Autos nicht mehr mit den Fehlerpunkten überein (testExamLanesAreToScale schlug an).
- Die Zeile „Wiederholen: 8“ bleibt, klein: Sie war eine verlorene und zurückgeholte Anzeige.
- Eigene und richtige Antwort stehen im Ergebnis jetzt hinter einem Tipp (C); B hätte sie offen gelassen.

## Eine alte Testerwartung geändert
testDayGridNamesEveryMonth erwartete „Jan“ unter der Woche ab 28. Dezember, also genau den von E5 bemängelten Ort. Erwartet wird jetzt die Woche ab 4. Januar (Spalte 0, 2 statt 0, 1), dazu neu der Fall, dass das Bild vorher endet. Sonst wurde kein alter Test geändert.

## Offen
- M5: Die Fundstellen muss vor dem Einreichen jemand am amtlichen Text abgleichen; die Seite ist von hier gesperrt.
- M3 am Gerät mit vollem Speicher ansehen.
- Nur von einem Prüfer genannt, nicht beauftragt, nicht gebaut: Plan-Seite (A, D5), leere Prüfung (C, D5).

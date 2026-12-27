# Hausakte (Folenda) – Bau Runde 2, 27.12.
Zweig `claude/scanner-leitbild`. Vorher `2eff39bad`. N1–N4 und „Erledigt“: `8e3f61054` (gebaut und getestet). N5–N10: `3030cfbff` (**noch nicht auf dem Mac gebaut, Tests noch nie gelaufen**; der Lauf wartet auf das Zeichen). Kern unverändert. Pfade ab `Apps/Hausakte/Sources/`.

## Teil 1: N1–N4, „Erledigt“ (`8e3f61054`)
| Punkt | Änderung | Test |
|---|---|---|
| N1 Zugestellte Mitteilungen | `ReminderPlanner.run` entfernt zugestellte Mitteilungen, die nicht mehr stimmen (Papier weg, Frist erledigt, entfernt oder geändert, neuer Titel); „Alle Daten löschen“ räumt alles samt Merkzettel | `testDeletedPaperLeavesTheLockScreen`, `testDoneDeadlineLeavesTheLockScreen`, `testSeveralAtOnce`, `testChangedDeadlineLeavesTheLockScreen`, `testEraseClearsRemindersAndEveryKey`; Gegenprobe `testTrueReminderStays`, `testRebuildKeepsWhatIsStillTrue` |
| N2 Texterkennung nach „Erneut versuchen“ | `store.reload()` an allen drei Stellen | `testReloadResumesReading`, `testOpeningFromReminderResumesReading` |
| N3 Person bei früher Ablage | `OpenField.person` | `testLateTextFillsThePerson` |
| N4 Hilfeseite | Knopfnamen wie in der App | `testHelpPageNamesRealButtons` |
| „Erledigt“ | sichtbarer Knopf unter der nächsten Frist | `testDoneIsVisibleAtTheNextDeadline` (am gezeichneten Bild gelesen) |
| „Nur auf diesem iPhone“ | gestrichen, weil das iPhone-Backup mitsichert (8 Sprachen, Kamera-Hinweis) | `testNoTextClaimsOnlyThisPhone` |

## Teil 2: N5–N10 (`3030cfbff`)
| Punkt | Änderung | Test |
|---|---|---|
| N5 fehlende Seiten | Je Papier ein Ordner `<Kennung>.teil`, erst nach der letzten Seite wird er gültig. Jeder Dateiname nennt die Gesamtzahl. Fehlt eine Seite oder ist sie kaputt, sagt „Ablegen“ „7 von 20 Seiten gerettet“ und bietet „Neu scannen“; der Hinweis bleibt stehen. Alte Seiten gehen erst, wenn die neuen gesichert sind | `testStopAfterEveryPageIsReported`, `testStopBeforeTheLastStepIsComplete`, `testFullStorageKeepsTheOtherPages`, `testMissingOrBrokenPageIsReported`, `testOldPagesAreKept`, `testSeveralWaitingPapers`, `testFiledPaperIsNotOfferedAgain`, `testGapTextNamesBothNumbers` |
| N6 Doppeltipp | Ein zweites Abhaken innerhalb von 0,8 Sekunden zählt nicht; Block je Papier mit eigener Kennung | `testDoubleTapFinishesOnlyOne` |
| N7 Dateiname | Geteilt wird eine Kopie „Titel.pdf“, unzulässige Zeichen ersetzt, danach gelöscht | `testSharedFileIsNamedLikeThePaper` |
| N8 Fotoreihenfolge | iOS nummeriert die Auswahl; bei mehreren Fotos zeigt eine Seite sie nummeriert, umstellen am Griff | `testReorderedPagesStayComplete`, `testOrderPageShowsNumbers` |
| N9 Datumsformen | 1er, 1st, 1°, 1º, 1e; „MAR/MARS“. Verschiedene Monate oder unmögliche Tage ergeben kein Datum | `testDatesWithDayEndings`, `testDatesWithTwoMonthNames`, `testUnclearDatesAreNotGuessed` |
| N10 PDF ohne Eintrag | erscheint beim Start wieder zum Ablegen; gelöschte Papiere kommen nicht zurück; „Neu aufbauen“ nennt PDFs, die sich nicht öffnen lassen, und lässt sie liegen | `testOrphanIsOfferedAndFiled`, `testOrphanOfTheFirstPaper`, `testIndexComesBeforeTheFirstPDF`, `testDiscardedAndDeletedDoNotComeBack`, `testRebuildReportsUnreadablePDFs` |
| Seiten der PDF | keine Änderung nötig, nur der fehlende Test | `testPDFKeepsOrderAndOrientation` |

- **Zwei alte Tests angepasst, nicht gelockert:** `testEraseLeavesNoCopies` und der Test zum Einlesen einer PDF fragen die Zwischenablage jetzt über `ScanInbox.pending` ab, weil dort mehrere Papiere warten können.
- **Der Abbruch der App ist nachgebildet:** Das Schreiben hört nach jeder Seite auf. Ein echtes Beenden am Gerät ist nicht geprüft.
- Dass die Tests ohne die Änderung rot werden, ist aus dem Quelltext geschlossen, nicht vorgeführt (kein Swift in der Arbeitsumgebung).
- Vier neue Fotomotive (54–57: Reihenfolge, fehlende Seiten) stehen in `screenshots.txt`, noch nicht aufgenommen.

## „1 abgeschaltete Teile“
Fehlalarm. Das Suchmuster trifft nur `Views/RootView.swift`, `lockEnabled = false`: die Voreinstellung der Face-ID-Sperre, die der Nutzer unter „Ich“ einschaltet. Es ist nichts abgeschaltet.
C617.1 steht schon in der Datenschutz-Datei (dazu CA92.1).

## Läufe
- Bau und Tests zu Teil 1: Lauf 52141410784 (Zweig `claude/pruef-hausakte1`), grün, **130 Tests, 0 Fehler**.
- Fotos zu Teil 1: Lauf 52141418928, grün, 53 Bilder, alle angesehen (verkleinerte Übersichten). Im App-Zweig: `ae24db917`. Die Bilder zeigen den Stand `8e3f61054`, also **ohne** N5–N10.
- Teil 2: kein Lauf.

## Was die Fotos zeigen
- „Erledigt“ steht unter der nächsten Frist und passt: normal, größte Schrift, Polnisch, dunkel (05, 19, 26, 41, 48). Niederländisch ist nicht dabei.
- **Neun Bilder zeigen nicht ihr Motiv:** 03, 04, 09, 27, 28, 29, 42, 46 und 47 stehen alle noch auf „1 Seite wird gelesen“. Das Ergebnis der Ablegen-Seite, die Seite „Abgelegt“ und die Namensfrage sind deshalb **nirgends zu sehen** und nicht zu benoten. Vermutung: Die Texterkennung war auf dem Intel-Mac beim Auslösen noch nicht fertig; nicht nachgewiesen. Abhilfe im nächsten Lauf: Foto erst nach dem Lesen auslösen.
- 05 und 19: Das kleine Vorschaubild bei „Garantie Waschmaschine“ ist leer. In 41 und 48 ist es da, vermutlich auch hier zu früh ausgelöst.
- 38 (Französisch): Unter „Assurances“ steht nur „15 févr“ ohne „kündbar bis“, anders als bei den übrigen Mappen.
- Sonst nichts abgeschnitten oder überlagert gesehen. Behoben ist davon noch nichts.

## Offen
- N11–N17 aus der Nachprüfung: noch nicht gebaut.
- Name, Anschrift und E-Mail in Datenschutz- und Hilfeseite: braucht den Inhaber.
- **Kern:** `Reminders.cancel` entfernt nur geplante, keine zugestellten Mitteilungen; das kann andere Apps mit Erinnerungen betreffen. `core.positiveMoments` und `core.reviewAskedVersion` bleiben nach „Alle Daten löschen“ stehen (nichts Persönliches).
- Endet die App vor der ersten gesicherten Seite, erscheint beim nächsten Start nichts, auch kein Hinweis.
- **Am Gerät ungeprüft:** Kamera, echte Scans, Mitteilungen auf dem Sperrbildschirm, Teilen-Menü, Fotoauswahl, Umstellen der Seiten mit dem Finger.

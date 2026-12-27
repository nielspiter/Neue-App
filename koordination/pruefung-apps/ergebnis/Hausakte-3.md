# Hausakte (Folenda) – Bau Runde 3, 27.12.
Zweig `claude/scanner-leitbild`, Stand **`63448501a`** (davor `0f8dd6f44`; Ausgang `ae24db917`). N11–N17, zwei Fotofunde, Fotos erst nach dem Lesen. Kern unverändert. Pfade ab `Apps/Hausakte/Sources/`. **Dieser Bericht ist ohne Fotos geschrieben; der Fotosatz ist angefordert.**

## N11–N17
| Punkt | Änderung | Test |
|---|---|---|
| N11 keine Seite gesichert | Der Ordner trägt die Gesamtzahl schon im Namen (`<Kennung>.<Zahl>.teil`). Beim Start kommt „0 von 20 Seiten gerettet“ mit „Neu scannen“. Scheitert das Sichern, steht auf „Ablegen“ sofort „Noch nicht gesichert. Bitte jetzt ablegen.“ | `testNothingSavedIsReported`, `testOnlyPageBrokenIsReported`, `testFailedSavingIsKnownAtOnce` |
| N12 Hinweis nach „Mit diesen Seiten weiter“ | Vor dem Schreiben der PDF wird vermerkt, dass sie nur aus geretteten Seiten besteht (`ScanInbox.acceptRest`); der Hinweis bleibt nach einem Abbruch | `testPDFOfTheRestKeepsTheNotice` mit Gegenprobe (ganze PDF: kein Hinweis) |
| N13 doppelt oder zu spät | Das ersetzte Papier wird bis zum Ablegen gemerkt und dann geräumt. Nach Bezahlseite, Foto- und Dateiauswahl erscheinen wartende Papiere wieder | `testRescanWithFullStorageLeavesNothingBehind`, `testRescanKeepsTheOldUntilTheNewIsSafe`; das Schließen der drei Fenster hat **keinen** Test |
| N14 PDF nach Löschen und neuem Ablegen | Löschen räumt die Zwischenablage; wieder Abgelegtes gilt nicht mehr als gelöscht; der Start löscht nie die PDF eines vorhandenen Eintrags | `testFiledAgainAfterDeletingKeepsThePDF`, `testDeletingClearsWaitingPages` |
| N15 Reihenfolge ohne Ziehen | „Nach oben“ und „Nach unten“ für VoiceOver, vorgelesen wird die erste Zeile der Seite; Fotos werden schon vor dieser Seite gesichert | `testPagesMoveWithoutDragging`, `testReorderedPagesReplaceTheFirstOrder` |
| N16 alte Seiten | eigener Text ohne „verloren“; eine unterbrochene Übernahme geht im selben Ordner weiter; bei gesperrtem iPhone nicht lesbare Seiten gelten nicht als Lücke und kommen beim nächsten Mal | `testInterruptedAdoptionStaysOnePaper`, `testLockedPagesAreNotLost` |
| N17 Datumsformen | alle gemeldeten Formen. Zweistelliges Jahr nur bei gleichen Monatsnamen und höchstens 30 Jahre voraus; „3 mars, 2000 euros“ ist kein Datum | `testMoreWaysToWriteADate`, erweitert: `testUnclearDatesAreNotGuessed` |

## Funde aus den Fotos
- **Leeres Vorschaubild (05, 19):** Die Fundstellen werden nacheinander gesucht, die letzte Zeile blieb so lange weiß. Jetzt steht dort zuerst das Bild des Papiers, dann die Fundstelle; auch wenn der Ausschnitt nicht gelingt. `testDeadlinePreviewIsNeverEmpty`.
- **Französisch ohne „résiliable jusqu’au“ (38):** War die Zeile zu lang, fiel die Art der Frist weg. Jetzt rückt der Tag in eine zweite Zeile, in jeder Sprache. `testFolderNamesTheKindOfDeadline` (am gezeichneten Bild gelesen).
- **Fotos zu früh:** Die App legt ein Kennzeichen ab, sobald nichts mehr gelesen oder gezeichnet wird (`ShotSignal`, nur Test-Bauten), und `scripts/screenshots.sh` wartet darauf. Das gilt nur für Motive mit `-shotReady YES`, andere Apps bleiben unberührt. Kommt es in 2 Minuten nicht, wird der Lauf rot. Ob es wirkt, zeigt erst der Fotosatz.

## Läufe
- **Mac des Inhabers** (vom Auftraggeber gestartet und gemeldet, nicht von mir gesehen): Stand `0f8dd6f44` (als `fb919d42d`) 166 Tests, 2 Fehler. Stand `63448501a` **166 Tests, 0 Fehler**, Kauf-Test dort ausgelassen.
- Von den 2 Fehlern war einer echt und von mir: Meine erste Fassung von N12 schloss aus der Seitenzahl auf fehlende Seiten und meldete eine Lücke bei vollständiger PDF (`testOrphanIsOfferedAndFiled`, Test unverändert). Der andere kam vom fehlenden Ordner `docs`.
- **GitHub, Tests:** kein Lauf für diesen Stand. 52176609849 (alter Stand) und 52180959581 (`63448501a`) sind abgebrochen, der zweite auf Entscheidung des Auftraggebers; der volle Lauf kommt nach der Funktions-Prüfung. **Der Kauf-Test ist bis dahin für diesen Stand offen.** Ich hatte 52180959581 versehentlich neu gestartet, bevor die Nachricht ankam, und den Neustart gleich wieder abgebrochen.
- **GitHub, Fotos:** 52183203956 angefordert 22:45 UTC, 59 Motive, auf Wunsch des Auftraggebers ohne Warten auf die Tests.

## Geänderte Tests
- `testStopAfterEveryPageIsReported` hielt fest „ohne Seite kein Papier“. N11 verlangt das Gegenteil; der Fall 0 Seiten wird jetzt mitgeprüft (0 von 5).
- `testPDFOfTheRestKeepsTheNotice` (neu in dieser Runde) setzt seit `63448501a` zuerst den Vermerk, wie es die App tut.
- Kein Test entfernt oder abgeschaltet. Dass die neuen Tests ohne die Änderung rot werden, ist aus dem Quelltext geschlossen, nicht vorgeführt.

## Offen
- Fotosatz einsammeln und ansehen, besonders 03, 04, 09, 27, 28, 29, 42, 46, 47, 54–57, neu 58 („Noch nicht gesichert“) und 59 („0 von 20“), dazu 05, 19 und 38. Im App-Zweig liegen noch die alten Bilder (`ae24db917`).
- Die neuen Hinweise sind nur auf Deutsch als Foto bestellt. `check_strings.py` meldet für alle 8 Sprachen „Übersetzungen OK“.
- Ist das iPhone so voll, dass sich nicht einmal ein Ordner anlegen lässt, bleibt beim nächsten Start kein Hinweis; „Noch nicht gesichert“ steht dann nur auf „Ablegen“.
- Endet die App auf der Seite „Reihenfolge prüfen“, kommt das Papier in der Auswahl-Reihenfolge zurück, ohne erneut danach zu fragen.
- **Kern, für alle Apps mit Erinnerungen:** `Reminders.cancel` entfernt nur geplante, keine schon zugestellten Mitteilungen. Hausakte löst das selbst.
- Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite: braucht den Inhaber.
- **Am Gerät ungeprüft:** Kamera, „Neu scannen“ aus dem Hinweis, gesperrtes iPhone, Umstellen mit VoiceOver, Teilen, Mitteilungen.

# Monatsrest (Quedo) – Ergebnis Runde 1
- Zweig `claude/haushaltsbuch-leitbild`, Programmstand **629c364be** (Kern-Commits 4e7bac5b8 ohne testapps/ und e5e4f9f78 enthalten; Kern sonst nicht geändert).
- **Bau und Tests:** Lauf 51433818829 grün, 58 Tests, 0 Fehler. Prüfstand 727d8118c weicht nur in `scripts/aktive_apps.txt` und der Mac-Sorte (Intel) ab.
- **Fotos:** Lauf 51406593462 auf 5f0035ecb (Prüfstand cdc563a6f), 54 Bilder: großes iPhone, kleines iPhone, dunkel, größte Schrift, pl/fr/pt/nl. 40 davon plus 27 der Vorrunde selbst angesehen. Danach nur noch zwei Zeilen für die größte Schrift geändert (Titel „Kontoauszug prüfen“, Datum beim Tippen); davon gibt es kein neues Bild.

T = Test, F = Foto, Q = nur am Quelltext.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 App-Sperre | umgesetzt | eigenes Fenster über allen Blättern, deckt schon beim App-Wechsel ab; T `testLockCoversEverythingUntilUnlocked`, `testLockTurnsOnOnlyIfItCanBeOpened`; F 12 | App-Umschalter und Face ID am echten iPhone |
| P2 Kontoauszug | umgesetzt | CSV und CAMT.053/.052, nur auf dem Gerät, Vorschau, Kategorie-Vorschlag, Doppel- und Fixkosten-Erkennung; T `testSparkasse`, `testIng`, `testDkb`, `testN26`, `testCamt053`, `testReadingTwiceAddsNothing`, `testStatementMatchesWhatIsAlreadyThere`; F 9 | Testdateien nachgebaut, keine echte Bankdatei geprüft. Kein PDF |
| P3 Vertragsende | umgesetzt | „Läuft weiter, wenn ich nicht kündige“; T `testContractWithoutRenewalStopsAfterItsEnd` | – |
| P4 Kündigungsfrist | umgesetzt | 14 und 3 Tage vorher und am letzten Tag um 9 Uhr, Frage beim Sichern des Vertrags; T `testContractWithNoticePlansThreeReminders`, `testRemindersRespectSwitchPermissionAndLock` | Mitteilung am echten iPhone |
| P5 Bon aufteilen | teilweise | ist gratis und steht nicht mehr als Premium-Vorteil da; T `testSplitKeepsTheTotal` | Inhaber: gratis lassen? |
| P6 Sicherung | umgesetzt | eine Datei mit allem außer Bon-Fotos, Zurückspielen mit Rückfrage; CSV mit Komma; T `testBackupBringsEverythingBack`, `testTableUsesDecimalCommaAndLocalDay` | Bon-Fotos sind nicht in der Sicherung |
| P7 Monatsvergleich | umgesetzt | laufender Monat nur bis zum gleichen Tag, ohne Fixkosten; T `testComparisonStopsAtTheSameDay`; F 6b | – |
| P8 Bon-Lesequote | offen | – | Inhaber: Guthaben beim KI-Dienst |
| D1 Monatsrampe | umgesetzt | Linie bis heute, Finger zeigt jeden Tag; T `testRampEndsWithTheBigNumber`, `testFingerPicksTheDayBelowIt`; F 3, 3b, 3c | Ziehen selbst nicht gesehen |
| D2 ein Hauptknopf | umgesetzt | rundes Plus, vier Wege; F 3, 4 | – |
| D3 Töpfe | umgesetzt | Füllung = ausgegeben, Heute-Strich, rot nur wenn zu schnell; T `testPotWarnsOnlyWhenFasterThanTheMonth`; F 6 | – |
| D4 Fixkosten-Einrichtung | umgesetzt | Betragsfelder statt Regler; F 1c | – |
| D5 Bezahlseite | umgesetzt | Rampe statt Verlaufs-Symbol; F 10 | Preise im Bild sind Beispielpreise |
| Gratis-Test | umgesetzt | Erinnerung zwei Tage vorher, nennt den Weg zum Kündigen; T `testTrialReminderComesTwoDaysBeforeTheEnd` | echter Kauf nicht geprüft |
| Neuer Tag, Zeitzone | umgesetzt | T `testPagesRedrawOnANewDay`, `testDueDayIsTheSameInAnotherTimeZone` | – |
| Alte Daten | umgesetzt | T `testFileOfTheFirstVersionStaysReadable`, `testDamagedFileIsKeptAndReported` | – |

## Nicht geprüft
Echtes iPhone (Sperre, Mitteilungen, Kauf, VoiceOver beim Benutzen), echte Bank-Dateien, echte Bons. `STORE.md` ist nur auf Deutsch nachgezogen.

## Braucht den Inhaber
1. Gratis oder Premium: Kontoauszug, Vergleich, Sicherung und Bon-Aufteilen sind jetzt gratis.
2. Preise (29,99 € / 3,99 €) und die Grenze von 150 Bons im Monat sind Annahmen.
3. Guthaben für die Probe mit 20 echten Bons.
4. Name, Anschrift und E-Mail auf der Datenschutzseite.

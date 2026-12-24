# Notenpult (NotaVolta) – Ergebnis Runde 1
- Zweig `claude/instrument-leitbild`, Programmstand **1508376ce** (Kern-Commits 4e7bac5b8 ohne testapps/ und e5e4f9f78 enthalten; Kern sonst nicht geändert).
- **Bau und Tests:** Lauf 51469984540 grün, Prüfstand 5f951e830, 87 Tests, 0 Fehler. Prüfstand weicht nur in `scripts/aktive_apps.txt` und der Mac-Sorte (Intel) ab.
- **Fotos:** Lauf 51435841318 auf 27dab914e (Prüfstand 5007fdade), 53 Bilder: großes und kleines iPhone, dunkel, größte Schrift, pl/fr/pt/nl. 36 davon plus 27 der Vorrunde selbst angesehen. Danach noch drei Kleinigkeiten geändert: „Nochmal“/„Sauber“ und „Tippen“/„Start“ brachen bei größter Schrift im Wort, das blaue Schild auf dem Notenfoto war im Dunkeln zu blass. **Davon gibt es noch kein Bild**: Der kleine Foto-Lauf 51469982613 (30-gross-ueben, 30-gross-metronom, 40-dunkel-ergebnis) wartet auf einen Mac.

T = Test, F = Foto, Q = nur am Quelltext.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 Display, Metronom bei Sperre | umgesetzt | Bild bleibt beim Üben, bei Metronom, Aufnahme und Stimmgerät an; Ton darf im Hintergrund laufen; T `testStartPlaysOneBarAndKeepsTheScreenOn`, `testScreenStaysOnUntilTheLastReasonIsGone`, `testBackgroundSoundAndFontsAreRegistered` | 3 Minuten am echten iPhone. Apple fragt bei Ton im Hintergrund nach; Begründung steht in `APPREVIEW.md` |
| P2 laufende Aufnahme sichern | umgesetzt | T `testFinishWhileRecordingKeepsTheTake`, `testCallDuringRecordingKeepsTheTake`, `testOrphanFilesAreRemovedButKnownOnesStay` | echtes Mikrofon |
| P3 Stück ohne Foto, Abschnitte ändern | umgesetzt | anlegen, benennen, teilen, verbinden, Ende verschieben, alles ohne Netz; T `testManualPieceCanBePractisedAtOnce`, `testSplitCoversTheSameBars`, `testMergeTakesTheWeakerState`, `testMovingTheEndNeverLeavesAGap`; F 7d, 7e | – |
| P4 Probe mit 10 Notenblättern | offen | – | Inhaber: Guthaben |
| P5 Mithören | offen | – | Inhaber: Umfang |
| P6 „hört nicht mit“ | umgesetzt | auf der Übe-Seite, in den Store-Texten und der Datenschutzseite, 8 Sprachen (Datenschutz de/en); F 5 | – |
| P7 Anruf, abgelehnte Mitteilung | umgesetzt | T `testAfterACallTheButtonShowsTheTruth`, `testReminderIsOnlyOnWhenItCanCome` | echter Anruf |
| Aufnahmen vergleichen | umgesetzt | älteste und neueste direkt nacheinander, Verlauf als Striche; T `testPairComparesOldestWithNewest`, `testWaveComesFromTheRecording`; F 5b | – |
| Ganzes Notenblatt, Lage verschieben | umgesetzt | vergrößern, Seiten hinzufügen, Takte mit zwei Griffen einfassen; T `testAddedPagesStayWithThePiece`, `testMarkedAreaStaysOnTheSheet`; F 5c, 5d | Vergrößern mit den Fingern nicht gesehen |
| D1 Pult aufgeräumt | umgesetzt | Tempo einmal groß, Takte einmal; F 3 | – |
| D2 Tempo-Leiter | umgesetzt | Notenkopf auf der heutigen Stufe, hüpft im Takt; T `testLadderClimbsInsideItsFrame`; F 3, 5 | Hüpfen selbst nicht gesehen |
| D3 Üben | umgesetzt | eine Zahl, Plus/Minus daneben, „Tippen“ bei den Werkzeugen; F 5, 50 | – |
| D4 Ergebnis | umgesetzt | Blatt über die volle Breite mit Klammern, eine Zeile Angaben; F 4 | – |
| D5 Stücke | umgesetzt | Miniatur der ersten Noten, Knopf unten; F 7 | – |
| Gratis-Test | umgesetzt | T `testTrialReminderComesTwoDaysBeforeTheEnd`; F 10 | echter Kauf nicht geprüft |
| Neuer Tag, Zeitzone | umgesetzt | T `testMidnightRedrawsPagesThatShowToday`, `testPerformanceDayIsStoredAtNoon` | – |
| Alte Daten | umgesetzt | T `testFileFromTheFirstVersionStillOpens`, `testDamagedFileIsKeptBesideTheNewOne` | – |

## Nicht geprüft
Echtes iPhone (Ton, Mikrofon, Stimmgerät, Anruf, Sperre, Kauf, VoiceOver beim Benutzen) und echte Notenblätter.

## Braucht den Inhaber
1. Guthaben für die Probe mit 10 Notenblättern (P4).
2. Soll die App später einfach mithören (P5)?
3. Preise (29,99 € / 4,99 €) sind Annahmen.
4. Name, Anschrift und E-Mail auf der Datenschutzseite.

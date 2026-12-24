# Monatsrest (Quedo) – Ergebnis Runde 3
- Zweig `claude/haushaltsbuch-leitbild`, Programmstand **bce0d6a45e4b873d5a64199fb9050d56b9e55242** (Start 516c43d62). Kern nicht geändert.
- **Bau und Tests:** Lauf 51604640922, Prüfstand b432e6b094562bd62c2c18ec48a7758d1203ea03, 92 Tests, 0 Fehler (vorher 82, keiner gelöscht). Der Schritt „Kern-Tests“ ist nicht nachgesehen. 1 von 4 Mac-Läufen verbraucht.
- **Fotos:** Lauf 51604889132 auf demselben Prüfstand, 61 Bilder, alle angesehen. Abgelegt als Commit a159df8eca4154ae5cad205186dd562271b7a19d unter `docs/screenshots`; der alte Satz wurde ersetzt.
- Texte in 8 Sprachen: `scripts/check_strings.py` ohne Fehler.

T = Test, F = Foto, Q = nur am Quelltext.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| M1 Fixkosten an anderem Tag | umgesetzt | Anderer Tag im selben Abrechnungsmonat und passender Betrag oder Name: Frage, ohne Haken. „Ja, und künftig am 15.“ übernimmt den Tag, „Rückgängig“ stellt ihn zurück. T `testFixedCostOnAnotherDayAsksAndNeverCountsTwice` (Strom 64 am 1., Auszug am 15., offen und abgehakt, passender und fremder Name). Tag im Einstieg als Knopf mit Pfeil: F 1c | Die Auswahl „künftig am …“ ist auf keinem Foto zu sehen |
| M1 zweite gleiche Zahlung | umgesetzt | Jeder Termin fragt nur einmal, die andere Zeile bleibt neu mit Haken. T `testSecondEqualPaymentStaysVisible`, `testUnrelatedPaymentNextToATickedCostAsks` | – |
| K1 später getippt | umgesetzt | 1 bis 2 Tage davor: „vielleicht schon da“, ohne Haken. T `testTypedLaterThanBookedIsOnlySuggested` | – |
| K2 Preiserhöhung | umgesetzt | Gleicher Name fragt immer. T `testSameNameAlwaysAsks` | Steht der eingetragene Name nirgends in der Zeile und weicht der Betrag über 15 % ab, bleibt sie neu |
| K3 Apple-Angabe | umgesetzt | `PrivacyInfo.xcprivacy` mit C617.1 | Q; Apple prüft es erst beim Hochladen |
| K4 Alle Daten löschen | umgesetzt | Löscht alle Einstellungen und die Erinnerungen an Fristen. Es bleiben Kennung, Erinnerung an den Gratis-Test und Abo; der Text nennt alle drei. T `testDeletingEverythingLeavesNoKeyAndNoNotice` | – |
| K5 Kurve und „pro Tag“ | umgesetzt | Je Tag mit heute ein Schritt von genau „pro Tag“. **Keine sichtbare Zahl geändert, nur die Kurve:** Sie beginnt am Anfang des heutigen Tages, am letzten Tag bleibt ein Schritt. T `testRampLeadsToZeroAtTheEndOfTheMonth`; F 3, 3b | – |
| K6 „Umsatzart“ | umgesetzt | T `testKindColumnIsNotTheAmount` | keine echte Bankdatei |
| D1 Kurve antwortet | umgesetzt | Gleiche Rechnung wie „Monat“; der Ausschnitt vergrößert in beide Richtungen gleich und nennt seinen letzten Tag; auch „danach im Minus“. T `testTypedAmountMovesTheCurveLikeBookingIt`, `testCurveWindowOnlyMagnifies`; F 4b, 4c, 4d, 40, 50 | Alte Linie dunkler als vorgegeben (#B9ACE8, dunkel #6A59A6), sonst kaum sichtbar. Bei kleinen Beträgen liegen die Linien nah, aber getrennt. Bewegung nicht gesehen |
| D2 überzogener Topf | umgesetzt | Rot um den Überzug gefüllt, dazu das Wort „überzogen“, auch für VoiceOver. T `testOverspentPotSaysSoInWords`; F 6, 20-toepfe-fr, 40, 50 | – |
| D3 Bon-Fuß | umgesetzt | F 8, 40-dunkel-bon, 50-klein-bon (Kategorie samt „bitte prüfen“ vollständig) | – |
| D4 Kategorien lesbar | umgesetzt | F 4b, 40, 50, 30-gross-tippen | – |

## Selbst gefunden und behoben
- Doppelter Weg „Bearbeiten“ in der Bon-Prüfung entfernt.
- „€“ stand im Einstieg weit weg von der Zahl.
- Ziffern großer Beträge standen zu weit auseinander.
- Ausgeschaltete Schalter waren kaum zu sehen.
- Ungleicher Abstand bei den Töpfen.
- Bezahlseite auf dem kleinen iPhone: Die Skizze ließ zu wenig Platz für die Preise.

## Geänderte alte Tests
- `testPotWarnsOnlyWhenFasterThanTheMonth`: Überzogen erwartet jetzt 0,3 statt 0, weil D2 den Balken um den Überzug füllt. Zwei Zusicherungen neu, die Warnregel ist unverändert.
- `testRampLeadsToZeroAtTheEndOfTheMonth`, `testFingerPicksTheDayBelowIt`, `testAxisNamesSitUnderTheirPoints`: „Heute“ steht nach K5 am Anfang des Tages. Am letzten Tag wird ein Schritt statt keiner erwartet; neu geprüft wird die Höhe jedes Schritts.

## Nicht geprüft
Echtes iPhone (Sperre, Mitteilungen, Kauf, VoiceOver beim Benutzen, Bewegung der Kurve), echte Bankdateien und Bons, Übersetzungen durch Muttersprachler.

## Braucht den Inhaber
Guthaben für echte Bons, Preise (29,99 € und 3,99 € sind Annahmen), Name, Anschrift und E-Mail, je eine echte Kontoauszug-Datei.

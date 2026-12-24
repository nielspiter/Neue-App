# Monatsrest (Quedo) – Ergebnis Runde 2
- Zweig `claude/haushaltsbuch-leitbild`, Programmstand **40eab6b48083e1f4312bc1a2c793e78f2238955d** (Start 629c364be). Kern nicht geändert.
- **Bau und Tests:** Lauf 51515781059, Prüfstand e367e0030cbdbe14f182e565391eeac575630abb, 82 Tests, 0 Fehler. Der Prüfstand weicht nur in `scripts/aktive_apps.txt`, der Mac-Sorte (Intel) und den Zeitgrenzen der Fotos ab.
- **Fotos:** Lauf 51515973604 auf demselben Prüfstand, 58 Bilder: großes und kleines iPhone, dunkel, größte Schrift, fr/nl/pl/pt. Der erste Satz dieser Runde (Lauf 51495777347) ganz angesehen, vom letzten Satz alle 11 veränderten Bilder; die übrigen 47 sind laut Bildvergleich gleich. Abgelegt als Commit 516c43d627e2497b98fde2df49a572d8d1d047df unter `docs/screenshots`.
- Texte in 8 Sprachen: `scripts/check_strings.py` ohne Fehler.

T = Test, F = Foto, Q = nur am Quelltext.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| M1 Beträge | umgesetzt | eine Lesefunktion `Decimal.parse`, eine Vorfüllung `AmountInput` für alle Zahlenfelder (`Sources/Budget.swift`); T `testAmountsSurviveTheFieldInEveryLanguage` (780,50 · 1.234,50 · 12.846,90 in 8 Sprachen, de_CH, de_AT, fr_CH), `testUntouchedFieldKeepsTheExactAmount`, `testUnreadableTextIsNoAmount` | – |
| M2 Fixkosten doppelt | umgesetzt | von Hand Abgehaktes wird erkannt, im Zweifel ohne Haken mit Frage; T `testHandTickedFixedCostIsNotCountedAgain`, `testTwoFixedCostsWithTheSameAmount`, `testSlightlyDifferentFixedCostAsks` | – |
| M3 Gehalt doppelt | umgesetzt | T `testSalaryInTheMiddleOfTheMonthCountsOnce`, `testUnusualSalaryAsksInsteadOfCountingTwice`; F 9 „Ist das dein Gehalt?“ | – |
| M4 Bankformate | umgesetzt | je Land ein Test (NL, FR, IT, ES, PT, PL), JJJJMMTT, Af/Bij; T `testDutchBanks` … `testPolishBanks`, `testDayWithoutSeparators` | Spaltennamen stammen aus offenen Programmen, nicht von den Banken selbst; keine echte Bankdatei geprüft. Andere Banken: App empfiehlt CAMT.053 |
| M5 Datenschutz | umgesetzt | App, Bon-Prüfung, `STORE.md`, `docs/monatsrest/privacy.html`; F 8, 11 | Name, Anschrift, E-Mail: Inhaber |
| K1 CSV und CAMT | umgesetzt | gleiche Buchung aus anderer Datei nur als Vorschlag ohne Haken; T `testSamePeriodFromAnotherFileFormatIsOnlySuggested`, `testTwoRealEqualPaymentsStay` | – |
| K2 abgeschnittene CAMT | umgesetzt | T `testCutOffCamtFileIsRefused` | – |
| K3 Vertrag verlängert | umgesetzt | Zeile auf „Fix“, neues Ende eintragen; T `testRenewedContractAsksForItsNewEnd`; F 7d | – |
| K4 31. des Monats | umgesetzt | T `testDueDayThirtyOneSurvivesAShortMonth` | – |
| K5 Tippflächen | umgesetzt | 44 pt in Auszug, Einstieg, Umschalter; VoiceOver für fremde Währung | Q; VoiceOver nicht benutzt |
| K6 größte Schrift Tippen | umgesetzt | feste Kategorienreihe über den Ziffern, „Tippen zum Speichern“; F 30-gross-tippen | – |
| K7 Ladentext, Hilfe | umgesetzt | `STORE.md` in 8 Sprachen, `support.html`: Test nur im Jahresabo, Balken = Rest | Q |
| D1 Restlinie | umgesetzt | gestrichelt mit einem Punkt je Tag auf null, Name „Heute“ unter dem Punkt; T `testRampLeadsToZeroAtTheEndOfTheMonth`, `testAxisNamesSitUnderTheirPoints`; F 3, 3b, 3c, 40, 1, 10 | – |
| D2 Ausgabe tippen | umgesetzt | F 4b, 4c, 20-tippen-pl, 50-klein-tippen; „Rückgängig“ bleibt: F 3e | – |
| D3 Töpfe | umgesetzt | Balken = Rest, Strich = noch übriger Monat, überzogen leer mit „−29,00 €“; T `testPotBarMarkAndWarningAgree`; F 6, 20-toepfe-fr, 40, 50 | der alte Test `testPotWarnsOnlyWhenFasterThanTheMonth` prüft jetzt den Rest statt des Ausgegebenen; die Summe oben zieht Überzogenes ab |
| D4 größte Schrift | umgesetzt | Titel ohne Wortbruch, beide Preise sichtbar; T `testLongestWordOfATitleFitsOnOneLine`; F 30-gross-kontoauszug, 30-gross-bezahlseite | – |
| D5 Fixkosten | umgesetzt | Offenes zuerst, „Bezahlt“ darunter; F 7, 40, 20-fix-pt | – |
| Beim Ansehen gefunden | umgesetzt | ungleiche Zeilenabstände im Kontoauszug, Datum „2.02.2027“ → „02.02.2027“, Vertragsname doppelt als Überschrift, getrenntes „24. / Dezember“, Einstieg bei größter Schrift verdeckt | – |

## Quellen der Spaltennamen (M4)
Offene Programme, keine Bankunterlagen: bank2ynab, huismus, checkthepockets (NL), Carbure, kledg, bourso-api (FR), BananaAccounting/Italia (IT), spain2actual, openaccountants (ES), SolventAI, you-need-a-parser, ai-budget-assistant (PT, PL). Einzelzuordnung in `Apps/Monatsrest/APP.md`, Abschnitt „Kontoauszug: gelesene Formate“.

## Nicht geprüft
Echtes iPhone (Sperre, Mitteilungen, Kauf, VoiceOver beim Benutzen), echte Bankdateien, echte Bons, Übersetzungen durch Muttersprachler.

## Braucht den Inhaber
Guthaben für 20 echte Bons, Preise (29,99 € / 3,99 € sind Annahmen), Name, Anschrift und E-Mail auf den Webseiten, je eine echte Kontoauszug-Datei, falls möglich.

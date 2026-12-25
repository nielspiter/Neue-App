# Monatsrest (Quedo) – Ergebnis Runde 5
- Zweig `claude/haushaltsbuch-leitbild`, Programmstand **f1d4daca81590f595c90f714a3542016e428e52e** (Start f6399e239). Fotosatz darauf als eigener Commit 70e2a9050be7cc2f6dd025d61f6f8e5c4a2e0e01 (129 Bilder). Kern, `.github` und `scripts` nicht geändert.
- **Drei Läufe, alle grün, je ein Mac für Bau, Tests und Fotos:** 51788322988 (Prüfstand 44b0e4dd5, 129 Tests, voller Fotosatz), 51817211866 (0dfefcb79, 13 Bilder ausgewählt; Testzahl nicht abrufbar, Schritt grün), 51830270313 (55a1dc8a2 = Endstand, 129 Tests, 3 Bilder). Vorher 112 Tests.
- Lauf 2 behob zwei Funde aus den Fotos: überzogener Balken war dicker als die anderen; Tastatur fehlte auf Bild 02.

T = Test, F = Foto. Pfade ab `Apps/Monatsrest/Sources/`.

| Punkt | Stand | Beleg |
|---|---|---|
| M1 Linie immer da | umgesetzt | `drawn`/`onAppear` entfernt. T `testRampIsCompleteInTheFirstPicture` (Bild ohne Bildschirm, jede Spalte), F 06, probe-50, probe-73, probe-75 |
| M1 in der ganzen App | umgesetzt | Kein Einblenden mehr bei Rückgängig-Zeile, „So gerechnet“, Bon-Posten, Einstieg und Wechsel in die App; gespeicherte Werte der Einrichtung stehen ab dem ersten Bild. T `testSetupStartsWithWhatIsStored` |
| M2 Betrag der Bank | umgesetzt | Rest 1.936,00 → 1.927,90 → zurück; Topf und Vergleich geprüft. T `testYesTakesTheAmountOfTheBank`, `testYesWithANewDayTakesTheAmountToo`. Der Vergleich lässt Fixkosten weiter draußen; ist der Vertrag gelöscht, zählt der Bankbetrag |
| K1 „bis dahin nichts“ | umgesetzt | T `testComparisonNamesTheDifferenceInWords`, F 29 |
| K2 „vielleicht schon da“ zählt als offen | umgesetzt | T `testMaybeRowsAreNamedAsOpen`; Satz heißt jetzt „Ohne Antwort oder Haken …“ |
| K3 Name vor Monat | umgesetzt | T `testNameBeatsTheMonthAtItsEnd`; das Gehalt bleibt in seinem Monat |
| K4 „im Jahr“ ohne Beendete | umgesetzt | T `testEndedContractsCostNothingPerYear` |
| D1 letzter Tag | umgesetzt | Punkt am rechten Rand, Klammer, „bleibt übrig“; Minus wie 07. T `testLastDayLandsWithABracket`, F 06, 48 |
| D2 „schon abgezogen“ | umgesetzt | Nur mit Einnahmen; „Fixkosten, auch die offenen“ nur, wenn etwas offen ist. T `testComingCostsAreAlreadyDeducted`, F 04, 05, 07, 10, probe-14 |
| D3 Minus | umgesetzt | T `testMinusSaysWhatIsMissing`, F 07, 48, probe-15, probe-30, probe-77 |
| D4 Vergleich | umgesetzt | Abstand = Satz an 60 Tagen, 2 Monatsanfängen, kurzer Vormonat. T `testComparisonLinesMatchTheSentence`, `testComparisonLabelNeverTouchesALine`, `testComparisonDrawsBothMonthsAtOnce`; F 29, 30, 50, 51 |
| D5 überzogene Töpfe | umgesetzt | T `testOverspentBarShowsHowFarOver`, `testOverspentBarIsDrawn`; F 25, probe-44 |
| D6 Tippen | umgesetzt | T `testTypingIntoTheRedIsClearlyBelowZero`, `testChangePerDayFitsTheShownAmounts`; F 16, 18, probe-78 |
| D7 leere Töpfe | umgesetzt | F 27, probe-35, probe-74 |
| D8 Buchungen, ziehbarer Punkt | nicht gebaut | wie verlangt |

## Offen: Notiz beim Tippen (Bild 19)
In allen drei Läufen kam auf Bild 19 keine Buchstaben-Tastatur: zweimal stand die Notizzeile ohne Tastatur da, im letzten Lauf war noch oder wieder die Zifferntastatur zu sehen. Ob das nur am Foto-Weg liegt, ist nicht geklärt. Der Weg über Antippen von „Notiz“ ist seit Runde 4 unverändert. **Bitte am iPhone ansehen.** Im Fotosatz liegt für 19 deshalb das Bild aus Runde 4.

## Abweichungen
- 29: Monatsnamen als kleine Zeile über den Linien statt an den Linien (lange Zeiträume und große Schrift passen dort nicht). Keine offenen Ringe: Ohne Monatsgeld gäbe es kein Ziel, sie würden etwas versprechen. Oberkante beider Linien = nichts ausgegeben, keine Nulllinie.
- 18: Ein kleines Minus liegt mindestens 27 pt unter null, also tiefer als im wahren Maßstab (−25,68 € wären 4 pt). Über null bleibt der Maßstab gleich.
- 06: Punkt 14 statt 16 wie überall; bleibt fast nichts übrig, entfällt der Text, die Klammer bleibt. 07: Schuldnerberatung ist Text, kein Verweis. Kleines iPhone: vier statt fünf Vorschläge in 27.
- 10 neue Fotos (48 bis 51, probe-73 bis probe-78). Fotos liefen auf demselben Mac wie die Tests statt über den üblichen Foto-Ablauf, um Macs zu sparen; nur auf dem Prüfzweig.
- Geänderte alte Erwartungen, alle wegen D1, D4, D5 und K1: am letzten Tag kein Schritt mehr und Punkt bei 369, „1,00 € über dem Topf“ statt „überzogen“, Vergleich mit Angabe „laufender Monat“.

## Nicht geprüft
Echtes iPhone, VoiceOver beim Benutzen, Bewegung, Face ID, Kauf, echte Bankdateien, Übersetzungen durch Muttersprachler (Breiten bei 327 pt und größter Schrift in 8 Sprachen gerechnet, Fotos nur DE, FR, PL). Bild probe-26 war im ersten Versuch leer und kam erst nach Neustart der App, wie schon 01 in früheren Läufen. Alle Fotos angesehen; seit dem vollen Satz wurden nur betroffene neu gemacht.

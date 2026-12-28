# Briefklar, Bau-Lauf 2 (28.12.2026)

## Stand
- App-Zweig `claude/pruefung-briefklar`, Commit `6f76bd1950b9d80f8d0f9dd56804c97515c78ac3` (Ausgang `57d026f2faad40a5a2941ff5049112a2f1de899b`).
- Prüfzweig `claude/pruef-briefklar2`, Commit `8a4957329af0c3248a0bef1cefdbf6115d02dfc4` (nur Mac-Typ, Zeitgrenze, aktive App, Kern-Tests immer an).
- Prüflauf (Bau, Tests, Kern-Tests): **52217176618**. Voller Fotosatz (80 Fotos, 3 Teile): **52217175337**. Bei Übergabe war nur „Übersetzungen und Proxy“ fertig (grün).
- **Der Swift-Code der Oberfläche aus Lauf 1 und 2 ist noch nirgends übersetzt worden.** Bau, Fotos und alle Tests mit Oberfläche sind nicht belegt.
- Alte Läufe 52212930072 und 52212938770: App-Bau hatte nicht begonnen, abgebrochen (erster Abbruch blieb hängen, danach erzwungen).
- Hier geprüft (Linux): `check_strings.py` „Übersetzungen OK“; Proxy `typecheck` sauber, 169 von 169 Tests; 36 eigene Logik-Tests (Lauf 1 und 2) ohne Fehler;
  49 alte Tests ohne Oberfläche: 1 Fehler, nur durch den Linux-Ersatz für Sprachnamen. `MarkerTests` (geändert) lief hier nicht.
- Nicht geprüft: ob jeder neue Test am alten Stand einzeln scheitert. Die meisten benutzen neue Bausteine und lassen sich mit dem alten Stand nicht übersetzen.

## Fristrechnung, 20.000 Zufallsfälle
- Neue Regel: 0 Abweichungen. Ohne oder mit künftigem Briefdatum: in 0 Fällen ein Tag.
- Gegen die Erwartung vor Lauf 1: 1.324 Abweichungen, alle Österreich ohne Ankunftstag (3 Tage → 1 Tag; 397 „Zustellung“ aus Lauf 1, 927 „Bekanntgabe“ neu in Lauf 2). DE, CH und bekannter Ankunftstag unverändert.

## Punkte (Tests in `Nachpruefung2Tests.swift`)
| Punkt | Änderung | Test |
|---|---|---|
| N9 | Falsche IBAN ist nur ein Hinweis („Bitte die IBAN … mit dem Brief vergleichen, bevor du zahlst“), „Stimmt“ nimmt ihn weg. Verdacht erst ab zwei unabhängigen Zeichen; mehrere Sätze zum selben Thema zählen einmal. Frist, Countdown, Gericht, Kündigung, Schritte, „Wenn du nichts tust“ und Entwurf bleiben immer; Entwurf mit Warnung. Knopf „Stimmt, der Brief ist echt“. Mitteilung nennt immer die Frist, dazu „bitte zuerst prüfen“ | testDoubtNeverHides… (9 Brieftypen × 6 Verdachtsstufen = 54 Fälle), testMisreadIBAN…, testOnlyIndependentSigns…, testClearingTheSuspicion… |
| N10 | Frage „Lag der Brief zur Abholung bei der Post?“ vor dem Bestätigen. Bei Ja: Text je Land, kein Vorschlag. „Ich weiß den Tag nicht“: vorsichtig geschätzt, so benannt. AT schätzt bei jedem Fristsatz 1 Tag | testDepositQuestion…, testDepositedLetter… |
| Kündigung (L2, L3) | Arbeitgeber und Vermieter, auch ohne Fristsatz und ohne das Wort, acht Sprachen; dringend, eigener Text je Land, Hilfe „Anwalt“. Drohungen und Bestätigungen zählen beim Vermieter nicht | testTerminationIsSeen… (24 Sätze), testOrdinaryLetters… (10 Gegenbeispiele), testLandlordRule… |
| L1 | Es gilt das Rechtsmittel, das der Satz eröffnet; eröffnet er zwei, wählt die App keines | testTheOpenedRemedyWins |
| L4 | „Klageerhebung“, „gerichtliche Entscheidung“, Gericht ohne Amtswort: wie Klage | testCourtIsSeen… |
| L5 | Bei Klage „Unterlagen“ zuerst, Verlängerung nur, wenn eine andere Frist im Brief sie erlaubt | testAtCourtDocuments… |
| L6 | Schreibweisen ergänzt | testMoreNumbers… |
| L7 | „Datum stimmt“ bei weiterer Frist plant die Mitteilung neu | testConfirmedOtherDeadline… prüft nur den Auslöser; **der Aufruf in der Ansicht hat keinen Test** |
| L8 | „lag in der Zukunft oder war nicht lesbar“, acht Sprachen | testMissingDay… |
| K9 | Test nachgeholt | testMissingPage… (Text; der Platz auf der Seite nur im Foto) |
| Antwortsprache | `c9bbd5ca49a7079cba3223d93be3e58485fc5a8a` übernommen, nur dieser Commit (`c599acb18`) | proxy/test/antwortsprachen.test.ts |

## Geänderte alte Tests (bitte ansehen)
Sie verlangten das Verhalten, das N9, N10 und L3 abschaffen; entfernt wurde kein Test.
- `MarkerTests.testSuspiciousLetterNeverAsksToPay`: Verdacht jetzt aus zwei Zeichen statt aus einer falschen IBAN, Beispiel mit fester Zahlungsfrist.
- `NachpruefungTests.testSuspiciousLetterNeverRepeatsTheDemand`: Mitteilung nennt die Frist, Entwurf bleibt mit Warnung, „Wenn du nichts tust“ steht nach „Das behauptet der Brief“.
- `NachpruefungTests.testRegisteredLetterInAustria…`: „binnen vier Wochen“ in AT jetzt 1 statt 3 Tage.
- `NachpruefungTests.testDismissal…`: Der Vermieter hat jetzt eine eigene Kündigungsregel.
- `proxy/test/letter.test.ts`: Fassung 4; „bei Warnzeichen keine Antwort“ ersetzt.

## Quellen (alle „nur Suchauszug“, 28.12.2026; die Gesetzesseiten sind hier gesperrt)
| Regel | Quelle |
|---|---|
| AT, Hinterlegung: erster Tag der Abholfrist | § 17 Abs. 3 ZustG, ris.bka.gv.at/eli/bgbl/1982/200/P17/NOR40096031 |
| AT, 1 Tag geschätzt | keine Gesetzesregel, bewusst früh; § 26 ZustG nennt 3 Werktage |
| DE, Niederlegung: **dieselbe Falle**, Tag der Mitteilung zählt | § 181 ZPO, gesetze-im-internet.de/zpo/__181.html |
| CH, Einschreiben: **Falle nur bei Abholung nach dem siebten Tag** | Art. 138 Abs. 3 ZPO, law.ch und gerichte-zh.ch (RT190104) |
| CH, dasselbe bei Verwaltungsbehörden | Art. 20 Abs. 2bis VwVG, steht im Code-Kommentar, **in der Suche nicht belegt** |
| Vermieter DE | § 574b BGB, gesetze-im-internet.de/bgb/__574b.html |
| Vermieter AT | § 33 MRG, oesterreich.gv.at und wko.at |
| Vermieter CH | Art. 273 OR, gerichte-zh.ch |

## Entscheidungen
- Bei einer Zahlungsforderung genügt **ein** echtes Zeichen für „erst prüfen“ statt „zahlen“; das ist noch kein Verdacht, und die Frist bleibt.
- Ein Rechtsmittel wird nie durch „erst prüfen“ ersetzt.
- Meldet die KI etwas zum Konto und ist die IBAN falsch gelesen, zählt das nicht als Zeichen.
- DE fragt nach der Post nur bei förmlicher Zustellung, Gericht und Polizei; AT und CH bei allen Behörden.
- Beim Arbeitgeber zählt jede Erwähnung einer Kündigung (wie in Lauf 1), auch eine angedrohte: lieber einmal zu oft.

## Vor dem Hochladen
1. Rezept **`letter` Fassung 4** und `proxy/src/recipes/types.ts` (Niederländisch, Polnisch) veröffentlichen. `types.ts` gilt für alle Apps. An echten Briefen mit der KI nicht erprobt.
2. Rechtskundige Person lesen lassen: `deposit.DE/AT/CH`, `termination.home.DE/AT/CH`, dazu die Liste aus `Briefklar-1.md`.
3. Neue Texte in 7 Sprachen hat niemand mit Muttersprache gelesen.

## Offen
- K14 (Impressum, Support-Adresse) braucht den Inhaber.
- L6-Rest: Der Kern sucht Wortteile. „né le“ und „nato il“ sind nur mit Leerzeichen davor eingetragen (sonst träfe es „signé le“), am Zeilenanfang werden sie nicht überdeckt.
- Die Themen der Betrugszeichen erkennt die App an Stichwörtern; ungewohnte Formulierungen können doppelt oder gar nicht zusammenfallen.

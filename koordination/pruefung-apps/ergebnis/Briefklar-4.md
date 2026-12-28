# Briefklar, Lauf 4 (28.12.2026)

**Stand:** App-Zweig `claude/pruefung-briefklar`, Commit `36b4d42b9bfe1601633dfe18482e942db8cc4dc8`.
**Prüfzweig:** `claude/pruef-briefklar4`, Commit `2e6f2c37462b65de6a7398f6cfcab991916d0ade`. Prüflauf mit Kern-Tests **52269515446**, voller Fotosatz **52269514521** (beide gestartet, nicht abgewartet).
Alte Läufe 52221060438 und 52221059229: App-Bau hatte nicht begonnen, beide abgebrochen (Endstatus nachgesehen).

**Nicht auf dem Mac gebaut.** Unter Linux übersetzt und gerechnet: die Rechen-Dateien und 59 Nachprüf-Tests (0 Fehler), 49 ältere Tests (1 Fehler: `testChosenLanguageDrivesTextDateAndExplanation`, er liegt am Linux-Ersatz für Sprachnamen, nicht an der App). Die Ansichten sind nur auf Satzbau geprüft (`-parse`). Proxy: Typprüfung ohne Fehler, 173 von 173 Tests. `check_strings.py`: Übersetzungen OK.

## Je Punkt

| Punkt | Änderung | Test |
|---|---|---|
| N13 | Hauptdatum und Mitteilungen zählen immer ab dem Briefdatum. Text „Handle bis … Dann bist du rechtzeitig, egal wie der Brief kam.“, darunter das Briefdatum zum Vergleichen. Die Angabe zur Ankunft ist freiwillig, nichts ist vorausgewählt, sie ergibt nur „Nach deiner Angabe läuft die Frist bis …“. Sicherer Tag vorbei: nie „zu spät“, der Brief bleibt vorn, Hauptknopf führt zum Ankunftstag. | `testMainDateCountsFromTheLetterAndNeverMoves`, `testSafeDayOverIsNeverTooLate`, `testSafeRemindersAskToAct`; `testNoCertainDeadlineIsTooLate` neu ohne Rest, mit bloßem Bestätigen, Fundtag, „weiß nicht“: 1.500 Fälle, 0 zu spät, 0 Mitteilungen zu spät. Linux: 20.000 Fristen gegen eine getrennte Rechnung, 0 Abweichungen |
| N14 | Ohne erkannten Weg „Welcher Weg gilt?“ mit Behörde, Gericht, etwas anderes, weiß ich nicht. Bis dahin keine Vorlage, kein Entwurf. Belehrungen auf FR, IT, EN, ES, PT, NL, PL: Gericht oder Amt, nie die deutsche Vorlage. | `testForeignNoticesNeverGetTheGermanTemplate`, `testRouteQuestionOffersAWayOutAndTheAnswerCounts` |
| K19 | PIN, Passwort, TAN, Kartendaten, Rückruf, falsche Vorladung genügen allein (8 Sprachen), auch bei Terminen. | `testPinCallbackAndFakeSummonsAreEnough` |
| K20 | Amt oder Kasse mit bloßem Link zum Formular: nur ein ruhiger Hinweis, Seite selbst öffnen. Geht es um Geld, Konto oder ein zweites Zeichen, bleibt der Verdacht. | `testOfficialFormLinkIsACalmHint` |
| K21 bis K23 | Kündigung erkennen oder fragen, siehe unten. | `testRewordedTerminationsAreSeenOrAsked`, `testTerminationQuestionIsAnsweredOnce`, `testEveryJobOrHomeLetterHasAWayToSayTermination` |
| Fund 35 | Balken sind nie Warnzeichen und ändern keine Frist. Über Datum, Frist oder Betrag fragt die App nach; ein trotzdem gemeldetes Briefdatum zählt nicht. Hinweis am Foto nennt das Wegtippen. | `testBlackBarsAreNoSignAndNoReason`, `testCoveredDateDeadlineOrAmountIsAskedNotGuessed` |
| Kern-Commits | Fünf per cherry-pick in der verlangten Reihenfolge, nur Kern-Teile: 809928334, 41a24db16, 19bd7cf6a, 7d60ad67a, 656e0849c. | `testLetterheadBarsLeaveDeadlinesReadable`, vorhandene Kern-Tests im Prüflauf |

## Messung mit eigenen Sätzen

**Kündigung** (Kündigungen und auslaufende Verträge: erkannt / gefragt / übersehen; harmlose: falsch behauptet / unnötig gefragt / still):

| Liste | vor dem Umbau | nach dem Umbau |
|---|---|---|
| Prüfer-Sätze (9) | 0 / 0 / 4; 4 / 0 / 1 | 4 / 0 / 0; 0 / 0 / 5 |
| eigene Liste (52) | 0 / 0 / 30; 7 / 0 / 15 | 8 / 22 / 0; 0 / 0 / 22 |
| frische Sätze 1 (50), nach dem ersten Umbau geschrieben | 8 / 5 / 17; 1 / 3 / 16 | 8 / 22 / 0; 0 / 0 / 20 (danach nachgebessert, also kein unabhängiger Wert mehr) |
| **frische Sätze 2 (30), nie nachgebessert** | nicht gemessen | **1 / 1 / 18; 0 / 0 / 10** |

**Das Wichtigste daran:** Die Wortliste allein reicht nicht. Bei wirklich neuen Umschreibungen übersah sie 18 von 20. Deshalb gibt es zwei Wege, die nicht an Wörtern hängen:
1. Das Rezept meldet eigens, ob gekündigt wird (`termination`: nein, möglich, ja). Das führt immer zur Frage, nie zur Behauptung; ein „nein“ entwarnt nie. **Mit echter KI nicht gemessen.**
2. Bei jedem Brief von Arbeitgeber oder Vermieter steht sonst der Satz „Ist das eine Kündigung? Hier antippen“.
Die alten Listen (100 und 32) bleiben ohne Fehler.

**Rechtsweg:** erste Liste vorher 3 von 32 richtig, nachher 31 von 32 (Türkisch wird als fremdes Schreiben behandelt statt gefragt, ohne Vorlage). 18 frische Sätze: 17 richtig, „ricorso al TAR“ führt zur Frage statt zum Gericht. In keiner der Listen bekam ein fremdsprachiger Satz die deutsche Vorlage.

## Schwärzung und Briefköpfe
Mit gestellten Zeilen gerechnet, nicht mit echten Fotos:
- Datum und Aktenzeichen rechts in eigenen Zeilen: bleiben lesbar.
- **In derselben Zeile wie Versichertennummer oder Geburtsdatum links: Datum und Aktenzeichen rechts werden mit verdeckt.** Dann fragt die App nach dem Datum. Ein verdecktes Aktenzeichen fragt sie nicht nach; im Entwurf soll laut Rezept eine Lücke stehen.
- Name und Anschrift allein lösen keinen Balken aus. Fristsatz, Betrag und IBAN im Text bleiben frei.
- An den Kern gemeldet (aus dem Code gelesen, nicht nachgestellt): Direkt unter einem alleinstehenden leeren Feldwort kann eine kurze Zeile wie „Frist 14.12.2026“ verdeckt werden.

## Geänderte alte Tests
Diese erwarteten Fristen ab Ankunftstag oder „geschätzt“ und widersprachen der Entscheidung zu N13 und N14:
`testPlanUsesReceiptAndIsConfirmed` (jetzt `testPlanCountsFromTheLetterDate`), `testDeadlineStaysOpenUntilReceiptConfirmed` (jetzt `…UntilConfirmed`), `testEstimatedDeadlineStaysWhereItWasSaved` (jetzt `testDeadlineStaysWhereItWasSaved`), `testEditorInventsNothing`, `testTemplateNeverGuessesTheRemedy`, `testWithoutLetterDateNoDayIsNamed`, `testDepositedLetterCountsFromTheFirstCollectionDay`, `testLaterDayNeedsAnAnswer`, `testNoCertainDeadlineIsTooLate` (4.000 auf 1.500 Fälle, dafür je Fall über den ganzen Brief). Bitte beim Prüfen ansehen.

## Entscheidungen
- Ein ab dem Briefdatum gerechneter Tag heißt nicht mehr „geschätzt“. Er setzt voraus, dass das Briefdatum richtig gelesen ist; deshalb steht es darunter.
- Ohne lesbares Briefdatum trägt nur die Angabe des Nutzers das Datum. Es bleibt „geschätzt“, bis er es bestätigt. Das kann bei falscher Angabe weiter zu spät liegen.
- Nach dem sicheren Tag bleibt der Brief 21 Tage vorn, oder bis zum angegebenen Ende.
- „An die Behörde“ öffnet bei deutschen Bescheiden die Vorlage mit einer Lücke für das Rechtsmittel.
- K20 steht in Spannung zu Befund 23 (KI darf nie entwarnen): Der Absender „Amt“ stammt von der KI. Ein gefälschtes Amt mit bloßem Formular-Link bekommt nur den ruhigen Hinweis.

## Vor dem Hochladen
- Rezept `letter.ts` **Fassung 6** samt `types.ts` veröffentlichen (neue Felder `covered`, `termination`). Ohne das Rezept fehlen die Meldung der KI zu Kündigungen und die Nachfrage bei Balken über Datum, Frist oder Betrag. Es liegt nur auf App- und Prüfzweig.
- Rechtskundig lesen lassen: „Dann bist du rechtzeitig, egal wie der Brief kam“, alle Texte `safe.*`, die Kündigungshinweise und `termination.ask.*`, die Auswahl beim Rechtsweg. Rechtsquellen waren nur als Suchauszug erreichbar.
- Übersetzungen in sieben Sprachen sind von mir, nicht von Muttersprachlern gelesen.

## Offen
- Ergebnis der beiden Läufe; neue Bilder (`29-*`, `28-weg-franzoesisch*`, `22-pin`, `23-kuendigung-fragen*`, `24-verdeckt`) ansehen.
- K14: Impressum und Support-Adresse vom Inhaber.
- `SOLL.md` nennt noch „geschätzt“ und die 4 Tage; nicht geändert.

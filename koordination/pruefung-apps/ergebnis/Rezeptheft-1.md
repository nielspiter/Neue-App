# Rezeptheft (CookTab), Bau-Lauf 1 · 28.12.2026

**Stand:** Zweig `claude/rezepte-leitbild`, Commit `0453f18dccf11178ae266d867536229a1ab32645` (vorher `50f8c67e1`; Hauptarbeit in `1e0679604`). Kern, Proxy und gemeinsame Skripte unverändert.

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-rezeptheft1`, Commit `b389abf088b4ce89f996e55c5cb748535db825cf` (App-Stand wie oben, macos-26-intel, nur Rezeptheft).
  - **Bau und Tests: Lauf 52199355127**, wartet. Ergebnis steht aus.
  - **Voller Fotosatz: Lauf 52199400648**, wartet. Keine Fotos gesehen.
  - Abgebrochen, weil überholt: 52196022907 und 52196077698. Sie hatten noch keinen Mac bekommen; ich hatte danach einen Fehler im eigenen Testcode gefunden.
- **Die Oberfläche ist noch nie übersetzt worden.** Die Ansichten (SwiftUI) gehen nur auf dem Mac; hier wurde nur ihre Schreibweise geprüft (`swiftc -parse`). Übersetzungsfehler sind dort möglich.
- **Linux (reine Rechenlogik):** 100 Tests aus `RezeptheftTests` und 27 neue Tests, 0 rot. Dazu die 10 neuen Timer- und Speicher-Tests mit Platzhaltern statt SwiftData und Mitteilungen, 0 rot. Rund 40 alte Testfunktionen (Bilder, Speicher, Timer) liefen hier nicht.
- `scripts/check_strings.py`: Übersetzungen OK.
- **Gegenprobe, dieselben Zeilen im alten und neuen Stand:**

| Liste (8 Sprachen) | alt falsch | neu falsch |
|---|---|---|
| Zeilen, die gelesen werden müssen (Menge, Einheit, Name) | 130 von 265 | 0 |
| Zeilen, die nie still sicher sein dürfen | 166 von 204 (200 verschiedene) | 0 |
| Zeitangaben | 65 von 73 | 0 |
| Paare, die zusammengehören | 4 von 47 | 0 |
| Paare, die getrennt bleiben müssen | 43 von 52 | 0 |

**Grenze dieser Zahlen:** Die Zeilen habe ich selbst nach üblichen Schreibweisen geschrieben, nicht aus echten Rezeptseiten abgeschrieben, und die Regeln wurden mit ihnen verbessert. 0 falsch heißt also nicht, dass fremde Rezepte fehlerfrei gelesen werden. Bei vier Zeilen war meine Erwartung oder die Regel unklar: zwei Erwartungen geändert („a dozen eggs“ = 12, „de 2 a 3 tomates“ = 2–3), sonst die Regel. „Je Richtung“ habe ich als „muss gelesen werden“ und „darf nicht sicher sein“ verstanden; die Einkaufs-Paare liegen unter 200.

## Je Punkt
| Nr. | Änderung | Test |
|---|---|---|
| N1 | `Logic/Zahlen.swift` liest alle Zahlen, auch für Zeiten und Gesamtzeit. Der Startknopf nennt die gelesene Dauer, darunter den Wortlaut, wenn er abweicht. | `testEveryTimeIsReadRight`, `testTotalTimeUsesTheSameReader`, `testNoTimerWithoutADuration` |
| N2 | Zahl vorn, mitten, am Ende; „ca.“ bleibt stehen. Unklares behält den Wortlaut, rechnet nicht und zeigt „Bitte prüfen“ beim Prüfen und im Rezept. | `testEveryLineIsReadRight`, `testUnclearLinesAreNeverSure`, `testUnclearLinesKeepTheirWords`, `testDigitWithoutAmountIsNeverSure`, `testAboutStaysVisible` |
| N3 | Zusätze trennen die Ware; reine Zubereitung trennt nicht, steht aber unter der Zeile. Vorrat „Mehl“ blendet „Mehl, glutenfrei“ nicht mehr aus. | `testDifferentThingsStayApart`, `testSameThingIsAddedUp`, `testAdditionStaysVisible`, `testStapleHidesOnlyItself`, `testStapleDoesNotHideAnotherProduct` |
| N4 | Dose bleibt Dose, mit Größe, eigene Zeile, Gang Vorrat; die Rückfrage ergänzt nur die Größe. | `testCanStaysACanOnTheList`, `testEachIsReadInEveryLanguage` |
| N5 | Spannen in Rezept, Umrechnung, Einkauf, Teilen. | `testRangeStaysARange`, `testRangeAddsUpAsRange` |
| N6 | „1 Springform“ usw. ist unbekannt. Frage „Für wie viele Personen?“ mit Originalangabe; „Weiß ich nicht“ gilt: Mengen wie im Original, Plan rechnet nicht um. | `testOnlyRealServingsCount`, `testUnknownYieldIsKeptForTheQuestion`, `testUnknownServingsAreNotScaledInThePlan` |
| N7 | Timer je Schritt und Stelle; Schritt in Zeile, Leiste und Mitteilung. Alte Timer bleiben lesbar. | `testSameTimeInTwoStepsMakesTwoTimers`, `testSameTimeTwiceInOneStep`, `testNotificationNamesTheStep`, `testOldTimerStillReads` |
| N8 | C617.1 ergänzt. | `testPrivacyFileNamesBothReasons` |
| K1–K4 | Gemischte Obergrenze, „⁄“, zweite Menge (gleiche Art wird addiert, sonst „bitte prüfen“), mehr Einheiten. | in den Zeilenlisten |
| K5 | „1OO g“ wird markiert; Zeilen unter 0,5 Erkennungssicherheit werden nachgefragt; Mengenspalte wird bei gleicher Anzahl zusammengeführt. | `testUnclearPhotoLinesAreMarked`, `testColumnsComeTogether` |
| K6–K8 | Erste Zutat wird nicht Titel; „Für 12 Stück“ ist keine Zutat; Zwischenüberschriften und Abschnittsnamen bleiben. | `testFirstIngredientIsNotTheTitle`, `testYieldLineIsNoIngredient`, `testSubheadsStay`, `testSubheadsAreNeverBought` |
| K9 | „Tasse“ wird nicht umgerechnet, EL und TL werden addiert, US-Mengen auf Messbecher gerundet. | `testLocalCupIsNotConverted`, `testSpoonsStaySpoons`, `testUSAmountsFitAMeasuringCup` |
| K10, K11 | „Saft von 1 Zitrone“ zählt im Einkauf als Zitrone; Zeitformen, Timer bis 72 Std. | in den Listen |
| K12 | Kamerafehler und gesperrte Kamera werden gemeldet (Knopf zu den Einstellungen); „Alle Rezepte sichern“ als Textdatei; Speicherfehler bei Kochbüchern gemeldet; nicht vorhandene Teilen-Erweiterung aus APP.md gestrichen. | `testBackupKeepsEveryLine`; Kamera und Kochbuch **ohne Test** |

**Neue Foto-Motive:** 19 bis 30 (link, Text einfügen, Importfehler, Dose, Personen, abgelaufener Timer, zwei Timer, umgerechnet, plain, planSheet, emptyBook, meals) und zwei in größter Schrift.

## Geänderte Tests
Drei Tests schrieben das falsche Verhalten fest und sind richtiggestellt: `testCanAsksForSize`, `testTwoCansDoubleTheAmount` (heißt jetzt `testTwoCansStayTwoCans`), `testCountTimesSize`. Keiner entfernt.

## Entscheidungen
- Unbekannte Zusätze trennen: lieber zwei Zeilen als eine falsche. Bei Nüssen und Schokolade zählt auch „gehackt“ als andere Ware.
- „2 x 400 g Tomaten“ ohne Gebindewort bleibt 800 g. „cup“ wird umgerechnet, „Tasse/taza/szklanka“ nicht.
- Bei einer Zeitspanne läuft der Timer auf den unteren Wert; die Spanne steht darunter.
- Bei unbekannter Personenzahl fehlt die Mengenwahl; nachtragen geht über „Bearbeiten“.

## Offen
- Bau, Tests und Fotos auf dem Mac abwarten und ansehen.
- Die Sicherung ist nur zum Lesen und Aufheben: ohne Fotos, Plan und Kochbücher, kein Zurückspielen in einem Schritt.
- Früher gespeicherte Rezepte gelten als „Personenzahl bekannt“, auch wenn sie damals geraten war. Früher beantwortete Dosen („400 g Tomaten (Dose)“) bleiben, wie sie gespeichert sind.
- Abgehakte Zeilen mit Zusatz („Mehl, glutenfrei“) können nach dem Update einmal wieder offen erscheinen.
- Erinnerung vor Testende (Kern `e5e4f9f78`) ist nicht Teil dieses Laufs.

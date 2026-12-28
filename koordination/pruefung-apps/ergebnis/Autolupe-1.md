# Autolupe (Rondaro), Bau-Lauf 1 · 28.12.2026

**Stand:** Zweig `claude/fahrzeugcheck-leitbild`, Commit `46951090470181b5304c7a5cc5f8a5c4c58593d5` (vorher `02ac0cc43aa1185acf848bc95c4f87ac01b6b88f`).

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-autolupe1`, Commit `afe50f0ecbb22ee2b76f27db9b015be74e01ea18`, App-Stand wie oben, macos-26-intel, nur Autolupe.
  - **Bau und Tests: Lauf 52206329610**, angelaufen, Ergebnis offen.
  - **Voller Fotosatz: Lauf 52206346608**, angelaufen. Fotos noch nicht da und nicht angesehen.
- **Linux (nur Logik, Texte, Datenblatt):** 97 Tests, 0 Fehler (75 alte, 22 neue). **Die Oberfläche ist noch nirgends übersetzt**, nur auf Schreibfehler geprüft. Alte Tests mit Oberfläche oder Kern und zwei neue (R5, Schwärzen) liefen dort nicht.
- `check_strings.py`: Übersetzungen OK. `store/pruefen.py`: in Ordnung. Proxy-Tests zu autolupe: 15 von 15.
- **Gegenprobe:** R1, R2, R4, K1, K2, K3 einzeln zurückgebaut (Vergleich und Bremse extra, 8 Eingriffe): jedes Mal scheitert mindestens ein neuer Test. Mit den alten Texten und dem alten Datenblatt scheitern die Tests zu R3, R6 und R7. Für R5 und den Schwärzen-Schritt gibt es keine Gegenprobe.

## Je Punkt
| Nr. | Änderung | Test (`Tests/PruefungTests.swift`) |
|---|---|---|
| R1 | Neuer Zustand „nicht geprüft“. Er gilt, wenn Profil vorn oder hinten nicht zu sehen war, wenn im Innenraum weder Tacho noch Leuchte gelesen wurde oder ein Foto-Tipp offen ist, und an anderen Stationen bei Foto-Tipp ohne Fund. Steht an Station, Garage, Bericht, PDF und Vergleich. „Nichts aufgefallen“ braucht 9 beurteilte Stationen samt Motorraum, Innenraum, Reifen. Im Vergleich wird nur hervorgehoben, wer alles beurteilt hat, was beim anderen beurteilt ist. | `testUnseenTreadAndDisplayAreNotChecked`, `testTipWithoutFindingMeansNotChecked`, `testUncheckedIsNeverAnAdvantageInTheComparison` |
| R2 | Feste Liste in der App (`WarningLamp`, acht Sprachen): Öl, Bremse, Kühlmittel/Temperatur, Batterie/Ladung, „STOP“ und ausdrücklich Rotes heißen „Nicht weiterfahren“ mit anhalten, Motor aus, Werkstatt oder Pannendienst. Ernster Bremsmangel ebenso, auch bei unsicherer KI. Gefüllte Fläche mit Achteck und Überschrift; Gelb ist eine Zeile mit Dreieck. Neues Urteil „Nicht fahren, erst in die Werkstatt“, steht im PDF zuerst, auch über der Checkliste Probefahrt. Unbekannte Leuchte: beide Fälle erklärt. „Geht aus“ gilt jetzt je Leuchte. | `testRedLampsAreFixedInTheApp`, `testRedLampStopsEverywhereAndYellowDoesNot`, `testSeriousBrakeStopsEvenWhenUnsure`, `testEachLampGoesOutOnItsOwn`, `testLampNamedTwiceStandsOnce`, `testStopTextsSayWhatToDoInEveryLanguage` |
| R3 | „ausreichend“ ist weg. Alle drei Profil-Sätze sagen „nur geschätzt“ und „nachmessen“, auch im PDF; Station ohne Auffälligkeit: „Reifen: bitte nachmessen.“ Der Satz „Unter 1,6 mm ist verboten“ ist ersetzt durch „hängt von Land und Jahreszeit ab“. | `testTreadIsAlwaysAnEstimateToMeasure` |
| R4 | Gleiches Bauteil, gleiche Seite, gleiche Art von zwei Stationen: ein Schaden, höherer Betrag. Im Zweifel fragt die App „Derselbe Schaden?“ und zählt bis zur Antwort einmal. Jede Zusammenlegung lässt sich trennen. | `testRandomDamagesNeverCountTwice` (2.000 Zufallsfälle), `testSameDamageFromTwoStationsCountsOnce`, `testDoubtIsAskedAndTheAnswerDecides`, `testDifferentDamageStaysSeparate`, `testAnswerIsStored` |
| R5 | Ohne KI-Adresse kommt statt der Kamera „Auswertung gerade nicht möglich“, nichts wird verschickt oder gezählt. Beispiel nur mit `-shotScan` (Bildschirmfotos). | `testNoSampleWithoutServiceAddress` (Regel und Fehler; der Hinweis selbst ohne Test und Foto) |
| R6 | Automatisch erkennen lässt sich ein Kennzeichen ohne Kern-Änderung nicht sicher. Darum zeigt die App Außenstationen und Kofferraum vor dem Senden zum Schwärzen (abschaltbar im Profil), nicht beim FIN-Scan. App, Datenschutzseite (DE, EN) und Store-Texte sagen: Was nicht geschwärzt ist, wird übertragen. Datenblatt nennt jetzt auch die zufällige Geräte-ID. | `testRedactionIsOfferedWhereAPlateCanShow`, `testTextsAdmitThatPlatesAreSent`, `testPrivacyManifestNamesWhatTheAppUses` |
| R7 | C617.1 eingetragen. | `testPrivacyManifestNamesWhatTheAppUses` |
| R8 | Fassung 5 liegt im App-Zweig, unverändert. Nichts veröffentlicht. | vorhandene Proxy-Tests, kein neuer |
| K1 | Gedeckelter Betrag wird abgerundet (6.673 € → 2.300 €). | `testCapNeverExceedsItsShare` |
| K2 | „Stimmt nicht“ bleibt nach „Angabe ergänzen“; wird der Fund ernster, zählt er wieder. | `testDismissedStaysDismissedAfterCorrection` |
| K3 | Unter einem Jahr keine Aussage zu Kilometern. | `testNearlyNewCarGetsNoMileageStatement` |

## Geänderte alte Tests
- Der Muster-Rundgang (`complete`) und drei weitere Fälle enthalten jetzt gesehenes Profil und gelesenen Tacho, denn ohne sie gilt er zu Recht als nicht geprüft.
- `testInteriorPhotoWithEngineOffIsNotAllClear`, `testTipBesideAResultCountsOnlyInTheInterior`: erwarten „nicht geprüft“ statt „nachsehen“.
- `testTreadIsOnlyAnImpression` beginnt mit einem leeren Rundgang statt mit dem Muster-Rundgang.
- `testVerdictNeverSaysBuy` prüft auch das neue Urteil.

## Entscheidungen
- **Keine Gesetzeszahlen je Land:** gesetze-im-internet.de, ris.bka.gv.at und oesterreich.gv.at sind hier gesperrt. Suchergebnisse nennen 1,6 mm (DE, AT) und 4 mm für Winterreifen (AT), gelesen habe ich die Seiten nicht. 1,6 mm bleibt nur als innere Schwelle für „sieht sehr niedrig aus“.
- Batterie/Ladung und Kühlmittel zählen als rot, auch wenn die KI die Farbe nicht nennt. Belagverschleiß, ABS und Assistenten zählen als gelb.
- Ernster Reifenschaden: „Keine Probefahrt“, Urteil bleibt „Erst in die Werkstatt“.
- Zwei Funde derselben Station bleiben zwei Schäden. Verschiedene Bauteile werden nie zusammengelegt.
- K4: Beträge bleiben in Euro, das Feld sagt es. K5: Platzhalter füllt der Inhaber.
- Kern, Proxy und gemeinsame Skripte unverändert.

## Vor dem Hochladen
- **KI-Anweisung Fassung 5 (`proxy/src/recipes/autolupe.ts`) auf den Sammelzweig bringen, veröffentlichen und mit `ki-dienst-pruefen.yml` prüfen.** Der Sammelzweig `claude/project-thread-hebc7k` (`870de4ef4`) hat Fassung 1.
- KI-Adresse kontrollieren: Ohne sie wertet die App jetzt gar nichts aus.
- App-Datenschutz in App Store Connect: Fotos **und Geräte-ID** (`STORE.md`). Die geänderte Datenschutzseite muss online sein.
- Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite (Inhaber).

## Offen
- Ergebnis von Bau, Tests und Fotosatz. Neu im Fotosatz: Stopp-Hinweis in Garage, Bericht, Vergleich, Checkliste, auch dunkel, groß und polnisch. Nicht im Fotosatz: Schwärzen-Schritt, „Auswertung gerade nicht möglich“.
- Ob ein Motor lief, erkennt nur die KI: Liest sie den Tacho und gibt keinen Tipp, gilt der Innenraum als beurteilt.
- Die KI meldet den Namen der Leuchte, nicht die Farbe. Farbe im Rezept wäre besser, braucht aber eine neue Fassung.
- Neue Texte in acht Sprachen hat niemand gegengelesen; Sicherheitshinweise fachlich nicht geprüft.

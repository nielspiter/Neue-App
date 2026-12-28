# Formwerk, Runde 1 nach der Nachprüfung vom 28.12.2026

- App-Zweig `claude/pruefung-formwerk`, Ausgang `fb783bd700153d29669609e53922efa31ec271be`, neuer Stand `407fdd48a1d5aa16f1a56c6033c81ca282f7af66` (gepusht; **noch nicht für das iPhone übersetzt**).
- Prüfzweig `claude/pruef-formwerk1` (`59a67d0cf549936b00ae453f583c4c0914dd8d05`): Prüflauf **52217581926**, voller Fotosatz **52217581882** (3 Macs, Teil 3 auf dem iPhone SE).
- Bei der Übergabe warteten beide Läufe auf den Vorrang von GainPlate. Fertig war nur „Übersetzungen und Proxy“ (ohne Fehler). Bau, App-Tests und Fotos stehen aus.
- Kern und gemeinsame Skripte auf dem App-Zweig unverändert. Grundstil vom 26.12. unverändert.

## Vor dem Hochladen zu veröffentlichen
- **Rezept `physique`** (`proxy/src/recipes/physique.ts`): auf den Sammelzweig, dann den Vermittler neu veröffentlichen. Neu: keine Schätzung bei erkennbarer Schwangerschaft, der schwarz verdeckte Kopf ist kein Fehler, Alter nach dem Körperbau beurteilen, im Zweifel ablehnen. Ohne das kann die KI die Fotos wegen des verdeckten Kopfs ablehnen.
- `docs/formwerk/privacy.html` und `support.html` (geändert).

## Was geprüft ist und was nicht
- **Unter Linux ausgeführt:** Rechenteil der App mit `EvidenceTests`, `CareTests` und `OutlineTests` (ohne drei Tests, die Ansichten oder die Datenbank brauchen): 0 Fehler. Gegenprobe: Ohne Kleidungsprüfung, ohne Neigungsprüfung oder mit alter Schwelle ohne Bestätigung scheitern Tests.
- **Ausgeführt:** alle 168 Proxy-Tests und `check_strings.py`, ohne Fehler.
- **Nur gelesen und auf Schreibfehler geprüft:** alle Ansichten, Kamera, Lagesensor, Kopf verdecken, `PrivacyTests`, `FeatureTests`, `FormwerkTests`, `RevisionTests`. Ein Übersetzungsfehler ist dort möglich.

## Falsche Meldungen vorher und nachher
Dieselben Annahmen wie beim Prüfer (gezeichneter Körper, Drehung, Neigung, Abstand, Atmung, Maskenrand, Stoff). Nachher: je 400 Verläufe mit 7 Fotos in 12 Wochen, der Körper bleibt gleich. **Keine Messung an echten Menschen.**

| Reihe | vorher je Fotopaar | jetzt: letztes Foto meldet falsch | jetzt: irgendwann in 12 Wochen |
| --- | --- | --- | --- |
| sehr sorgfältig | 5 % | 0 % | 0 % |
| sorgfältig, gleiche enge Kleidung | 34 % | 0 bis 0,8 % | 0 bis 0,8 % |
| locker, gleiche enge Kleidung | 59 % | 2,8 bis 3,0 % | **6,8 bis 8,2 %** |
| sorgfältig, mal T-Shirt, mal eng | 67 % | 0 bis 0,2 % | 0 bis 0,5 % |

Die Spanne umfasst drei Fälle: Neigung gemessen, Neigung unbekannt, mit Führung in der Kamera. Vergleichbar bleiben 94 bis 100 % der sorgfältigen Fotos, 68 bis 88 % der lockeren und 75 bis 83 % bei wechselnder Kleidung. In der T-Shirt-Reihe ist angenommen, dass die Frage nach der Kleidung richtig beantwortet wird.

| Schwankung der KI, Körper gleich | vorher | jetzt |
| --- | --- | --- |
| Körperfett ±1 / ±1,5 / ±2 Punkte | 30 / 48 / 60 % | 0,2 / 3,5 / **11,3 %** |
| Muskeln, 10 / 20 % der Noten um eins daneben | 64 / 87 % | 0 / 0 % (ein Schritt zählt nie; Sprünge um 2 sind nicht gerechnet) |

**Körperfett bei ±2 liegt über dem Ziel von 10 %.** Wie stark die KI wirklich schwankt, ist nicht gemessen.

### Wird eine echte Veränderung erkannt?
Nach 12 Wochen, am letzten Foto (in Klammern: irgendwann im Verlauf):

| Echte Veränderung | sorgfältig | locker |
| --- | --- | --- |
| Taille 6 % | 43 % (48) | 32 % (43) |
| Taille 8 % | 80 % (86) | 56 % (67) |
| Taille 10 % | 94 % (97) | 71 % (82) |
| Taille 12 % | 98 % (99) | 83 % (93) |
| Schultern 5 % | 32 % (35) | 23 % (36) |
| Schultern 6 % | 58 % (64) | 31 % (46) |
| Schultern 8 % | 78 % (91) | 46 % (66) |

Körperfett bei ±1,5 Schwankung: 4 / 6 / 8 Punkte weniger werden zu 41 / 76 / 95 % genannt. **Preis der Vorsicht:** Kleine echte Veränderungen bleiben oft unerwähnt. Langsame fallen gegen das Startbild auf (Test: 1 % je Foto wird nach 8 Fotos als 8 % gemeldet).

## Mängel
| Nr. | Jetzt | Test |
| --- | --- | --- |
| F1 | Kurze Frage nach der Aufnahme („Ja, wie am …“ / „Nein, etwas anderes“), Antwort wird je Foto gemerkt. Andere oder unbekannte Kleidung: keine Zahl, sondern der Grund. | `testOnlySameClothesAreCompared`, `testClothesChoicesNameEachOutfitOnce` |
| F2 | Schultern ab 4 %, Taille ab 5 %; bei unbekannter Neigung 6 und 7 %. Neigung und Höhe werden gemessen, die Kamera führt zur Neigung des Startbilds, ab 4° Unterschied kein Vergleich. Ein zweites Foto (mindestens 3 Tage Abstand) muss die Veränderung zeigen, sonst „noch unsicher“. | `testDifferentCameraAngleIsNotCompared`, `testThresholds`, `testChangeNeedsASecondPhoto`, `testFewFalseAlarmsWithoutAnyChange`, `testRealChangeIsFound`, `testTiltGuide…`, `testCameraHeight…` |
| F3 | Körperfett: Solange sich die gezeigten Spannen überlappen oder berühren, „etwa gleich“. | `testSmallChangesCountAsSame` |
| F4 | Muskeln und Abzeichen erst ab 2 Stufen. | `testSmallChangesCountAsSame`; das Abzeichen nutzt dieselbe Regel, eigener Test fehlt |
| F5 | Startbild ist das älteste Foto, das taugt und zum neuen passt. Kamera, Start, Ergebnis und Verlauf nutzen dasselbe. Das erste Foto wird streng geprüft, alte bleiben im Verlauf. | `testBadStartPhoto…`, `testFirstPhotoIsCheckedStrictly`, `testCheckComparesWithTheSamePhoto…` |
| F6 | Frage nach Schwangerschaft oder Geburt (nicht bei „männlich“), im Profil änderbar, wird nie gesendet. Dann keine Auswertung, keine Zahlen, kein Vergleich. | `CareTests`, `testConsentNamesWhatIsSent`, Proxy-Test |
| F7 | Derselbe Hinweis bei niedrigem Gewicht auf Start, Plan, Kamera, Ergebnis, Vergleich, Verlauf und im Profil. Höchstens 4 Trainings, Fotos höchstens alle 2 Wochen geplant. | `CareTests`, `testHistoryWithCareComparesNothing`, `testPaywallShowsNoOwnChangeWithCare`; die übrigen Seiten nur als Foto (7a bis 7h) |
| F8 | **Der Kopf wird auf dem iPhone schwarz verdeckt, bevor etwas gesendet wird.** Findet die App keinen Kopf, sendet sie nichts. Zustimmung, Datenblatt und Datenschutzseite sagen das. | `testHeadIsCovered…`, `testFaceIsCovered…`, `testNothingIsSentWithoutAHead` |
| F9 | Geräte-Kennung in `PrivacyInfo.xcprivacy`. | `testPrivacyManifestNamesTheDeviceID` |
| F10 | Ordner der KI-Antworten von Anfang an außerhalb der Sicherung; zugestellte Mitteilungen werden mit gelöscht; Plan im geschützten Ordner. | `testAnswerCacheIsOutside…`, `testPlanLivesInTheProtectedFolder`; Mitteilungen ohne Test |
| F11 | Löschtext nennt Gratis-Zähler und Geräte-Kennung. | `testDeleteTextNamesWhatRemains` |
| F12 | Fotos, die vor dem 18. Geburtstag entstanden sein können, werden abgelehnt. Altersfrage selbst: siehe Kern. | `testPhotosFromBefore18AreRefused` |
| F13 | Aufnahmedatum wird übernommen; fehlt es, muss es genannt werden. | `testUnknownPhotoDateStaysUnknown` |
| F14 | Satz genauer: Nur die Folge der Antwort geht mit. | Text, kein eigener Test |
| F15 | Gewicht ab 30 kg. | `testQuestionnaireAsksWhatProtects` |
| F16 | Sperrbild nennt Grund und Ausweg. | `testLockExplainsAMissingPasscode` |
| F17 | Hilfeseite verlinkt das Verzeichnis je Land (findahelpline.com). | Internetseite, kein Test |
| F18 | „Nur eigene Fotos, auf denen du allein zu sehen bist“ beim Einlesen. | Text, kein eigener Test |
| F19 | „Stell dich gerade zur Kamera“ im Kamera-Hinweis. | Text, kein eigener Test |

## Geänderte vorhandene Tests
- **Verlangten das falsche Verhalten:** `testSmallChangesCountAsSame` (Muskeln 6 auf 7 und Körperfett mit Überlappung; F3 und F4 stehen im selben Test). Dazu setzten `testExampleNumbersStaySmall` (2 / −3 %) und `testExampleCheckInsMatchTheirPhotos` (−3 %) Zahlen unter der neuen Schwelle voraus; jetzt 4 / −5 % und „gleich“, der gemessene Unterschied von rund −3 % wird weiter geprüft.
- **Neue Angaben, gleiche Prüfung:** Hilfsfunktionen in `OutlineTests` und `RevisionTests` geben Neigung und Kleidung an. Größere Beispiel-Veränderung in `testKnownChangeIsMeasured`, `testMeasuredChangeIsBlueOnBothSides`, `testWiderAndNarrowerHaveTheirOwnSign`; zusätzliches Foto zur Bestätigung in `testEveryPhotoIsComparedWithTheFirst`; angepasst auch `testGapNeverCrossesTheArm`, `testShotCheck`, `testExamplePhotosCarryTheirOwnLine`. `testConsentNamesWhatIsSent` prüft mehr. Kein Test entfernt.

## Eigene Entscheidungen
- Bestätigung: Das zweite Foto muss 90 % der Schwelle zeigen. Bei 70 % meldete die lockere Reihe mit Führung in 14 % der Verläufe falsch; dafür wurden 8 % Taille öfter erkannt (89 statt 80 %).
- Alte Fotos ohne Angabe zur Kleidung werden erst verglichen, wenn jemand „Ja, wie am …“ antwortet. Bestehende Verläufe zeigen deshalb zunächst keine Veränderung.
- Bei auffällig wenig Körperfett oder einem Hinweis der KI bleiben Zahlen und Veränderungen überall weg.
- Die Beispielzahlen in den Bildern sind jetzt +4 % und −5 %, weil die App kleinere nicht mehr nennt.

## Rote Läufe vom 22.12.
- 51029168840 (App bauen) und 51193638232 (Fotos): GitHub hat keinen Mac zugeteilt („The job was not acquired by Runner of type hosted even after multiple attempts“), kein Fehler der App. Der Prüfzweig nutzt deshalb die Intel-Macs.
- In 51029168840 scheiterte auch „Übersetzungen prüfen“. Die genaue Meldung habe ich nicht gesehen; am Ausgangsstand und jetzt läuft die Prüfung ohne Fehler.

## Fotoliste
Neu: Schwangerschaftsfrage, Kleidungsfrage (offen und beantwortet), Schutzhinweise (7a bis 7h), Einstieg, Plan, Kamera, Foto-Prüfung und Zustimmung dunkel, weitere Seiten mit größter Schrift, 14 Bilder „klein-…“ (iPhone SE nur im Prüfzweig).

## Offen
- **Schwellen an echten Fotos messen** (Vorschlag des Prüfers: 5 Personen, je 10 Fotos an einem Tag). Ebenso die Schwankung der KI, jetzt auch mit verdecktem Kopf, und ob die Altersablehnung ohne Gesicht noch gut greift.
- Am iPhone ansehen: Lagesensor-Führung, Richtung der Neigung bei vorderer und hinterer Kamera, Kopf verdecken von der Seite und von hinten.
- **Kern (nicht geändert):** Nach „erst ab 18“ kann man zurück und ein anderes Jahr wählen. Die Antworten im Fragebogen, auch zu Schwangerschaft und Körperbild, liegen in den App-Einstellungen und damit in der iPhone-Sicherung; die Datenschutzseite sagt das. Der Kern schreibt KI-Antworten selbst ohne Kennzeichen, die App schützt nur den Ordner.
- Inhaber: Name, Anschrift und E-Mail auf den Internetseiten sind noch Platzhalter.

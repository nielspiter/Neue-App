# Autolupe (Rondaro), Bau-Lauf 2 · 28.12.2026

**Stand:** Zweig `claude/fahrzeugcheck-leitbild`, Commit `8d53eef0fd05c60bfce85d1510d5c74ca1ae9381` (vorher `46951090470181b5304c7a5cc5f8a5c4c58593d5`).

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-autolupe2`, Commit `a8b4a1539e62caa6a8dc307b1a623c0e4825fa98`, App-Stand wie oben, macos-26-intel, nur Autolupe.
  - **Bau und Tests: Lauf 52210724002**, angelaufen, Ergebnis offen.
  - **Voller Fotosatz: Lauf 52210722935**, angelaufen. Fotos noch nicht da und nicht angesehen.
- Alte Läufe 52206329610 und 52206346608 abgebrochen, der App-Bau hatte bei beiden noch nicht begonnen. **Damit ist die Oberfläche aus Lauf 1 und 2 noch nirgends übersetzt**, nur auf Schreibfehler geprüft.
- **Linux (nur Logik und Texte):** 108 Tests, 0 Fehler (75 alte, 33 aus den Prüfläufen, davon 11 neu). Alte Tests mit Oberfläche oder Kern und zwei aus Lauf 1 (R5, Schwärzen) liefen dort nicht.
- `check_strings.py`: Übersetzungen OK. `store/pruefen.py`: in Ordnung.
- **Gegenprobe:** 11 Änderungen einzeln zurückgebaut (L1 dreimal, L2 fünfmal, K1, K6, K9): jedes Mal scheitert mindestens ein neuer Test. Für K8 keine Gegenprobe.

## Je Punkt
| Nr. | Änderung | Test (`Tests/PruefungTests.swift`) |
|---|---|---|
| L1 | Handbremse, Feststellbremse, Parkbremse haben eine eigene Stufe: „Handbremse lösen. Geht die Leuchte nicht aus, nicht fahren.“, Urteil „Erst klären“. Über dem Ergebnis des Innenraums und über dem Urteil im Bericht steht die Frage „Leuchtet das auch während der Fahrt oder bei gelöster Handbremse?“ mit „Nein, geht beim Lösen aus“ und „Ja, leuchtet weiter“ (dann Stopp). Service, Ölwechsel und Ölstand sind gelb, mit eigenem Hinweis und Knopf „Ist geklärt“. Auch Außen- und Abgastemperatur, defekte Bremslicht-Birne, „Stop-start“ und „Kein roter Alarm“ sind kein Stopp mehr. | `testExaminersListOfLamps` (64 gefährliche: alle Stopp; 67 harmlose: keiner), `testHandbrakeIsAskedBeforeTheVerdict`, `testPlainBrakeLightStopsUntilAnswered`, `testServiceReminderIsNoStop` |
| L2 | Ein weiteres Foto löscht keine gesehene Gefahr: Werte, Funde und Fotos je Achse werden zusammengeführt, je Achse gilt der niedrigste Wert. Ernste Funde (alle Stationen) und rote Leuchten bleiben ebenso. Heraus geht es nur durch „Vorn/Hinten nachgemessen, Profil reicht“, „Stimmt nicht“ oder „Ging aus“. Zusatzfoto bei den Reifen heißt „Hinterreifen“. Ein klarer Fund ergibt „Erst nachfragen, dann verhandeln“ statt „Noch zu wenig gesehen“. | `testDangerOnOneAxleSurvivesThePhotoOfTheOther`, `testDangerousTyreFindingSurvivesAndCanBeDismissed`, `testRedLampSurvivesAnotherPhotoUntilCleared`, `testClearFindingGivesAVerdictDespiteGaps` |
| K1-Rest | Auch knapp unter dem Deckel wird nicht mehr darüber gerundet (6.848 €: 2.350 statt 2.400 €). | `testSumJustBelowTheCapIsNotRoundedAboveIt` |
| K6 | Deutlicher Bremsverschleiß: Urteil „Erst in die Werkstatt“, kein Stopp. | `testClearFindingGivesAVerdictDespiteGaps` |
| K7 | Kern, nicht geändert. Vorschlag: ohne vorgegebene Stichwörter gar nicht nach Text im Foto suchen. | keiner |
| K8 | Zustimmung und Store-Texte: Schwärzen nur außen und am Kofferraum (Zustimmung auch: solange im Profil an); ausdrücklich nicht bei Motorraum, Innenraum, Reifen. Datenschutzseite stimmte schon. | `testConsentPromisesBlackingOutOnlyWhereItExists` (Zustimmung, acht Sprachen) |
| K9 | Gleiche Art an zwei angrenzenden Bauteilen einer Ecke (Stoßfänger, Kotflügel, Leuchte) von Nachbarstationen: Die App fragt und zählt bis zur Antwort einmal. | `testOneCrackOnTwoPartsIsAsked` |

Nebenbei behoben: Zwei Aufnahmen in derselben Sekunde hätten denselben Dateinamen bekommen und sich überschrieben.

## Geänderte alte Tests (beide aus Lauf 1)
- `testRedLampsAreFixedInTheApp`: „Handbremse“ steht nicht mehr in der Stopp-Liste (Auftrag L1).
- `testRandomDamagesNeverCountTwice`: Zufallsfälle, nach denen die App jetzt fragt (K9), sind aus dem Vergleich „mit und ohne Zwilling“ herausgenommen, weil sich die vorläufige Summe dort ändern darf.

## Entscheidungen
- „Bremse“ oder „Bremssystem“ ohne Zusatz bleibt Stopp, bis die Frage beantwortet ist. Bremsflüssigkeit und Öldruck bleiben Stopp ohne diese Frage.
- Sieht die KI dieselbe Achse später besser, bleibt der schlechtere Wert, bis der Nutzer „nachgemessen“ antippt. Das kann unnötig warnen, übersieht aber nichts.
- Im Vergleich bringt ein Bericht mit Lücken weiter keinen Vorteil, auch wenn er jetzt ein Urteil hat.
- Tür und Kotflügel gelten weiter als zwei Schäden, ohne Nachfrage.

## Offen
- Ergebnis von Bau, Tests und Fotosatz. Neu im Fotosatz: Frage zur Handbremse im Bericht (Bilder mit `-shotDoubt`). Nicht im Fotosatz: „nachgemessen“ und die Frage direkt am Innenraum.
- KI-Anweisung (nicht geändert): Farbe der Leuchte mitliefern und eine angezogene Handbremse nicht als Störung melden.
- **Vor dem Hochladen weiter offen (R8):** Fassung 5 der KI-Anweisung auf den Sammelzweig bringen und veröffentlichen; dort liegt Fassung 1.
- Die neuen Texte in acht Sprachen hat niemand gegengelesen; Sicherheitshinweise fachlich nicht geprüft.

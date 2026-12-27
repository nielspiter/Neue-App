# Zutatenklar (Listinta), Bau-Lauf 1 · 27.12.2026

**Stand:** Zweig `claude/zutatenklar-leitbild`, Commit `048127f22de97a7ddce1ee5f8b7f4e649526122e` (vorher `8dd60fdf5`). Übergabe an den Hauptstrang für den Mac-Lauf.

## Prüflauf
- **Mac:** steht aus. Kein GitHub-Lauf gestartet, kein Prüfzweig angelegt.
- **Linux (Regeln, Tabelle, Texte, Modelle, reine Logik):** 212 Tests, 0 Fehler. 22 Testfunktionen und sechs Testdateien (DataSheet, NewSurface, ShellChoice, ZKStyle, Z2CoverageRecipe, LanguageChoice) brauchen SwiftUI oder SwiftData und liefen nicht.
- **Oberfläche nicht übersetzt:** Die geänderten SwiftUI-Dateien sind nur auf Schreibfehler der Sprache geprüft (`swiftc -parse`), nicht auf Typen. Ob die App baut, zeigt erst der Mac.
- **Proxy:** `tsc` sauber, Halal-Tests grün. In meiner Teilkopie 87 grün, 6 rot: alle sechs sind Wiederwert-Tests, die Dateien außerhalb des Proxy-Ordners brauchen, die in der Kopie fehlen.
- `scripts/check_strings.py`: Übersetzungen OK.
- **Gegenprobe:** `RealIngredientsTests` gegen den alten Stand laufen lassen: fast alle Tests dort scheitern, wie gewollt. `NachpruefungTests` nutzt neue Funktionen und lässt sich mit dem alten Stand nicht übersetzen; dort ist die Gegenprobe nicht gelaufen.

## Je Punkt
| Nr. | Änderung | Test |
|---|---|---|
| N1 | Angehängter Rest bleibt „unvollständig“, bis die Person bestätigt. Fotos aus der Kamera gelten nur als vollständig, wenn die Auswertung Anfang und Ende meldet, bei mehreren auch die Überlappung. Drei neue Felder im Halal-Rezept. | `testAppendedRestNeedsConfirmation`, `testCameraPhotosNeedProofOfStartEndAndOverlap`, Proxy-Test |
| N2 | Unbrauchbares Restfoto: Die angefangene Prüfung bleibt. | `testUnusableRestPhotoKeepsTheStartedCheck` |
| N3 | Volltext gegen Aufzählung. Was nur im Volltext steht (auch Unbekanntes), hält das Ergebnis offen; Knöpfe „In die Liste übernehmen“ und „Gehört nicht zu den Zutaten“. | `testIngredientOnlyInRawTextKeepsResultOpen`, `testUnknownWordOnlyInRawTextAlsoCounts`, `testRawTextThatMatchesRaisesNoGap`, `testDemoLabelsHaveNoGap` |
| N4, N5 | Suche nach ganzen Wörtern, Zusammensetzungen nur für Deutsch und Niederländisch. Pflanzliches (Sojasahne, vegane Butter), Geschmack (Käsearoma) und Schmalz-Arten werden unterschieden. Ein unbekannter Namensteil hält die Zutat offen. | `RealIngredientsTests`: 174 bis 312 Zutaten je Sprache in acht Sprachen (Deutsch 312, Englisch 220, sonst 174 bis 180), beide Richtungen |
| N6 | Restfotos zählen nicht und sind auch bei leerem Kontingent frei; das steht dabei. | `testRestPhotosAreFreeAndSaySo` (nur Mac) |
| N7 | Spuren-Zeile beim Urteil, auf Start, im Verlauf, in Einkaufsliste, geteiltem Text und Bildkarte. | `testTracesAndAllergyNoticeTravelWithTheVerdict` (Texte; Ansichten per Foto) |
| N8 | 219 statt 97 Einträge. Eindeutige Stoffe sind unbedenklich, herkunftsabhängige offen mit Grund. INS, SIN und „Farbstoff (120)“ werden erkannt. | `testFrequentAdditivesAreKnown`, `testAdditivesWithOpenOriginSayWhy`, `testNumbersInEverySpelling` |
| N9 | Beispiel wird nicht gespeichert und steht oben als Beispiel da. | kein eigener Test (Oberfläche) |
| N10 | „Nicht für Allergien: Lies dafür immer die Packung.“ auf Ergebnis, Bildkarte und in geteilten Texten; Store-Entwürfe in acht Sprachen ergänzt. | `testAllergyNoticeIsAClearDenial` |
| N11 | C617.1 ergänzt; Erinnerung bleibt, bis jede Frage beantwortet ist; eigene Angabe zieht bei Tippfehler-Korrektur mit, sonst Hinweis; Speicherfehler einer neuen Prüfung wird gemeldet. | `testPrivacyManifestNamesFileTimes` (nur Mac), `testReminderStaysUntilEveryQuestionIsAnswered`, `testOwnAnswerSurvivesATypoFixButNotAnotherIngredient`; Speicherfehler ohne Test |

## Geänderte Tests
- `testRestIsAppendedWithoutLosingAnything`, letzte Zeile: verlangte „vollständig“ nach dem zweiten Foto, also genau den Fehler N1. Jetzt „unvollständig“, erst nach Bestätigung vollständig.
- `testNoAllergyWordInAnyLanguage`: nimmt genau einen Text aus (`result.allergy`, der neue Hinweis). Alle anderen Texte bleiben verboten, der neue Text wird eigens geprüft.

## Entscheidungen
- Fehlen die neuen Angaben zu Anfang und Ende (alter Proxy), fragt die App nach, statt zu entwarnen. **Deshalb das Halal-Rezept vor oder mit der App veröffentlichen**, sonst muss jede Prüfung bestätigt werden.
- „Ja, alles da“ löst einen Widerspruch zum Volltext nicht auf; das geht nur über die beiden Knöpfe oder „Text berichtigen“.
- Die eigene Angabe zieht nur mit, wenn höchstens ein Viertel der Zeichen anders ist und die Tabelle dieselbe Zutat meint.
- „Butteraroma“ galt bisher als vegan passend, jetzt offen.
- Kern, gemeinsame Skripte und Aufbau der App unverändert.

## Offen
- Mac-Lauf, danach Prüfzweig und voller Fotosatz (Ergebnis hat neue Zeilen: Spuren, Allergie-Hinweis, Abgleich; große Schrift ansehen).
- **Quellen der Tabelle nicht live geprüft:** EUR-Lex war gesperrt. Nummern und Namen stützen sich auf die EU-Verordnungen 1333/2008 und 231/2012 nach vorhandener Liste und Fachwissen. Das fachkundige Gegenlesen (auch religiös) steht weiter aus; die neuen Übersetzungen hat niemand gegengelesen.
- N9, Teil „Hochladen ohne Proxy-Adresse abbrechen“: gehört in das gemeinsame `testflight.yml`, nicht geändert.
- Manches Alltägliche bleibt offen, je Sprache bis zu 12 % der pflanzlichen Testliste (z. B. „butter beans“). Vorsichtig, nicht falsch.
- Echte Lesung durch die KI, auch der neuen Felder, ist nicht geprüft.

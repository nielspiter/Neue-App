# Zutatenklar (Listinta), Bau-Lauf 1 · 27.12.2026

**Stand:** Zweig `claude/zutatenklar-leitbild`, Commit `a99991ae96d837de63e57997acb20d91990d7ec0` (vorher `8dd60fdf5`; Hauptarbeit in `048127f22`).

## Prüflauf
- **GitHub (Ausnahme auf Ansage des Hauptstrangs):** Prüfzweig `claude/pruef-zutatenklar1`, Commit `c583949a1b2f354b8d5e8c0679ddb4737a6610ff`, App-Stand wie oben, macos-26-intel, nur Zutatenklar.
  - **Bau und Tests: Lauf 52190026069.** „Übersetzungen und Proxy“ grün (alle Proxy-Tests im vollen Repo). „App bauen“ wartet auf einen Mac; Ergebnis steht aus.
  - **Voller Fotosatz: Lauf 52190354081**, angefordert, Planung läuft. Fotos noch nicht da und nicht angesehen.
  - Zeitgrenze 150 Minuten gilt für die Fotos; der Bau-Teil in `ci.yml` hatte keine eigene Grenze, dort war nichts zu ersetzen.
- **Linux (Regeln, Tabelle, Texte, Modelle, reine Logik):** 212 Tests, 0 Fehler. 22 Testfunktionen und sechs Testdateien (DataSheet, NewSurface, ShellChoice, ZKStyle, Z2CoverageRecipe, LanguageChoice) brauchen SwiftUI oder SwiftData und liefen nicht.
- **Oberfläche:** Der Diff ist noch einmal gezielt gelesen (Importe, MainActor, Typen in ViewBuilder), kein sicherer Fehler gefunden. Drei Ausdrücke, an denen der Übersetzer wegen Länge scheitern könnte (zwei Vorlese-Texte, ein Hinweisfenster), sind einfacher geschrieben, ohne sichtbare Änderung. Übersetzt ist sie erst mit dem Lauf oben.
- **Proxy:** im Lauf 52190026069 grün. Die sechs roten Wiederwert-Tests in meiner Teilkopie lagen nur an fehlenden Dateien.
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
| N11 | C617.1 ergänzt; Erinnerung bleibt, bis jede Frage beantwortet ist; eigene Angabe zieht bei Tippfehler-Korrektur mit, sonst Hinweis; Speicherfehler einer neuen Prüfung wird gemeldet. | `testPrivacyManifestNamesFileTimes` (nur auf dem Mac-Rechner), `testReminderStaysUntilEveryQuestionIsAnswered`, `testOwnAnswerSurvivesATypoFixButNotAnotherIngredient`; Speicherfehler ohne Test |

## Geänderte Tests
- `testRestIsAppendedWithoutLosingAnything`, letzte Zeile: verlangte „vollständig“ nach dem zweiten Foto, also genau den Fehler N1. Jetzt „unvollständig“, erst nach Bestätigung vollständig.
- `testNoAllergyWordInAnyLanguage`: nimmt genau einen Text aus (`result.allergy`, der neue Hinweis). Alle anderen Texte bleiben verboten, der neue Text wird eigens geprüft.

## Entscheidungen
- Fehlen die neuen Angaben zu Anfang und Ende (alter Proxy), fragt die App nach, statt zu entwarnen. **Deshalb das Halal-Rezept vor oder mit der App veröffentlichen**, sonst muss jede Prüfung bestätigt werden.
- „Ja, alles da“ löst einen Widerspruch zum Volltext nicht auf; das geht nur über die beiden Knöpfe oder „Text berichtigen“.
- Die eigene Angabe zieht nur mit, wenn höchstens ein Viertel der Zeichen anders ist und die Tabelle dieselbe Zutat meint.
- „Butteraroma“ galt bisher als vegan passend, jetzt offen.
- Kern, gemeinsame Skripte und Aufbau der App unverändert.

## Vor dem Hochladen
- **Das Halal-Rezept im Proxy (`proxy/src/recipes/halal.ts`) vor oder mit der App veröffentlichen.** Es liefert drei neue Felder (Anfang, Ende, Überlappung). Fehlen sie, fragt die App bei jeder Prüfung, ob die Liste vollständig ist, und entwarnt nie von selbst.
- `testflight.yml` bricht ohne Proxy-Adresse nicht ab (N9, gemeinsame Datei, nicht geändert): Adresse vorher prüfen.

## Offen
- Ergebnis von Bau, Tests und Fotosatz (Ergebnis hat neue Zeilen: Spuren, Allergie-Hinweis, Abgleich; große Schrift ansehen).
- **Quellen der Tabelle nicht live geprüft:** EUR-Lex war gesperrt. Nummern und Namen stützen sich auf die EU-Verordnungen 1333/2008 und 231/2012 nach vorhandener Liste und Fachwissen. Das fachkundige Gegenlesen (auch religiös) steht weiter aus; die neuen Übersetzungen hat niemand gegengelesen.
- N9, Teil „Hochladen ohne Proxy-Adresse abbrechen“: gehört in das gemeinsame `testflight.yml`, nicht geändert.
- Manches Alltägliche bleibt offen, je Sprache bis zu 12 % der pflanzlichen Testliste (z. B. „butter beans“). Vorsichtig, nicht falsch.
- Echte Lesung durch die KI, auch der neuen Felder, ist nicht geprüft.

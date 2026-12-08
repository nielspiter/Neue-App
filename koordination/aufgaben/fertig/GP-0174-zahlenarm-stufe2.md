# GP-0174 GainPlate: Zahlenarme Ansicht im Profil der Stufe 2 erreichbar

| Feld | Inhalt |
| --- | --- |
| Ziel | Der Schalter „Zahlenarme Ansicht“ (Funktion E-31, `FewNumbersView`, Schutz-Baustein) hatte in der neuen Oberfläche keinen Weg: weder Profil-Zeile noch in `NewProfileRows.hiddenOldPages` (nicht bewusst ausgeblendet). Stufe 2: eigene Zeile unter Profil › Einstellungen. |
| Abnahmekriterien | Nur Stufe 2 über `SurfaceStyle.isStage2`; Seite und Schutzverhalten unverändert (im Schutzfall fest an); keine neuen Texte; Test. |
| Eingaben | `Sources/Views/NewProfileView.swift` (`NewProfileSubpage`), `Sources/Views/ProtectionViews.swift` (`FewNumbersView`), rszyxa |
| Klasse und Modell | R |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 07.12.2026 23:35 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | zusammengeführt 07.12. 23:55 UTC; PR https://github.com/nielspiter/Neue-App/pull/313 (Zweig `claude/gp-0174-zahlenarm`), 3 Tests `Z2Gp0174FewNumbersLinkTests`; CI grün (PR-Lauf 2078 Tests, 0 Fehler). Konto 1 Dauerlauf, Opus |

Angelegt von Konto 1 Dauerlauf GainPlate am 07.12.2026 (Abgleich Einstellungsseiten alt/neu). Zweig `claude/gp-0174-zahlenarm`. Weitere Befunde: Seiten ohne Zeile und ohne Eintrag in `hiddenOldPages`: watch, siri, trackedMeasures, bodySettings, diaryDisplay, weighIn, planMeal, diaryState (GP-0172), diarySum, dataSheet, restore, logSettings, edHelp; nur über Verknüpfungen (`TabRouter.requestedSettings`) erreichbar. Entscheidung je Seite beim GainPlate-Strang.

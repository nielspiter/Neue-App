# GP-0028 GainPlate: Befund der X-Prüfung in PR 80 umsetzen (GP-0026)

| Feld | Inhalt |
| --- | --- |
| Ziel | Datenkarte: eigener Schlüssel gp26.dataCard.body mit allen Datenflüssen (Auswertung, gerundete Tageswerte, Open Food Facts); priv9.sentence unverändert; Test umstellen. |
| Abnahmekriterien | Genau die Änderungen und Ersatztexte (DE+EN) aus dem Ergebnis von `koordination/aufgaben/fertig/XP-0001-schlusspruefung-datenschutz.md` zu PR 80, wörtlich; Tests angepasst; `scripts/check_strings.py` grün; CI grün. Push auf denselben Zweig `claude/zugang2-gp-0026` (PR 80 bleibt), dann kurze Zeile im Ergebnis hier. |
| Eingaben | XP-0001 (Urteil Fable), PR https://github.com/nielspiter/Neue-App/pull/80. |
| Klasse und Modell | S (Sonnet); danach kurzer Abgleich mit dem X-Urteil durch Zugang 1 |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Abgleich mit dem X-Urteil und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 05:56 UTC |
| Ergebnis | Auf `claude/zugang2-gp-0026` gepusht, PR https://github.com/nielspiter/Neue-App/pull/80 bleibt offen; neuer Kopf 320d6641 (vorher 7bd124f4, Merge von rszyxa, nur Sprachdateien-Anhänge). CI grün: „Executed 1181 tests, with 1 test skipped and 0 failures“. `NewProfileView.swift:281` zeigt jetzt `T("gp26.dataCard.body")`, Kommentar Z. 275 angepasst; neuer Schlüssel DE+EN wörtlich wie im XP-0001-Urteil (von Zugang 2 gegengelesen); `priv9.sentence` unverändert. Test umbenannt in `testDataCardBodyNamesAllDataFlowsInBothLanguages` (prüft DE+EN auf „Open Food Facts“ und „Tageswerte“/„day values“, `priv9.sentence` bleibt gleich). 4 Dateien im PR. |

Angelegt von Zugang 1 am 6.12.2026 05:47 UTC. Vorrang: vor anderen GP-Paketen (Datenschutz). Zusammenführen von PR 80 macht Zugang 1 danach.

Zusammengeführt nach rszyxa (34560db4) durch den GainPlate-Strang, 6.12. 06:38 UTC.

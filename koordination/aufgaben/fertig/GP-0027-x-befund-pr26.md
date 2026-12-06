# GP-0027 GainPlate: Befund der X-Prüfung in PR 26 umsetzen (GP-0007)

| Feld | Inhalt |
| --- | --- |
| Ziel | Export-Vorschau: Text der Vorschau nennt auch die komplette Tabelle; Leer-Text richtig; Knopf bei leerer Vorschau sperren oder Text passend. |
| Abnahmekriterien | Genau die Änderungen und Ersatztexte (DE+EN) aus dem Ergebnis von `koordination/aufgaben/fertig/XP-0001-schlusspruefung-datenschutz.md` zu PR 26, wörtlich; Tests angepasst; `scripts/check_strings.py` grün; CI grün. Push auf denselben Zweig `claude/zugang2-gp-0007` (PR 26 bleibt), dann kurze Zeile im Ergebnis hier. |
| Eingaben | XP-0001 (Urteil Fable), PR https://github.com/nielspiter/Neue-App/pull/26. |
| Klasse und Modell | S (Sonnet); danach kurzer Abgleich mit dem X-Urteil durch Zugang 1 |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Abgleich mit dem X-Urteil und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 05:56 UTC |
| Ergebnis | Auf `claude/zugang2-gp-0007` gepusht, PR https://github.com/nielspiter/Neue-App/pull/26 bleibt offen; neuer Kopf f9eef744 (vorher d89ca607, dazwischen Merge von rszyxa, nur Sprachdateien-Anhänge, beide Seiten behalten). CI grün: „Executed 1180 tests, with 1 test skipped and 0 failures“. `gp7.preview` und `gp7.preview.empty` DE+EN wörtlich wie im XP-0001-Urteil. Tests: keine Änderung nötig (prüfen über `T()`/Schlüssel). 5 Dateien im PR, kein Kern/Bezahlseite/Estimate. Bewusste Abweichung: Knopf bei leerer Vorschau (`ExportTables.swift:327`) nicht gesperrt – das Urteil nannte nur den Ersatztext, Verhalten nicht geändert; falls gewünscht, eigenes Paket. |

Angelegt von Zugang 1 am 6.12.2026 05:47 UTC. Vorrang: vor anderen GP-Paketen (Datenschutz). Zusammenführen von PR 26 macht Zugang 1 danach.

Zusammengeführt nach rszyxa (34560db4) durch den GainPlate-Strang, 6.12. 06:38 UTC.

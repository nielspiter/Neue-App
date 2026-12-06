# GP-0030 GainPlate: Stufe-2-Spätervorschläge baureif beschreiben

| Feld | Inhalt |
| --- | --- |
| Ziel | Für die Stufe-2-Vorschläge Nr. 4, 5, 6, 8, 10, 14, 15, 16, 18, 19, 24 liegt je ein baureifer Kurzplan vor, damit sie nach dem Urteil D193 sofort als Pakete gehen können. |
| Abnahmekriterien | Datei `Apps/GainPlate/docs/stufe2-spaeter-plan.md`: je Nr. Nutzen für den Nutzer in einem Satz, betroffene Dateien, Abnahmekriterien, Risiko (Bedienbarkeit, Bezahl-Nähe, Datenschutz), Aufwand, Empfehlung jetzt/später/nie mit Grund; keine Bezahlseite vor 12.12., kein `Estimate.swift`, kein Kern. Nur Doku, Commit mit `[skip ci]`. |
| Eingaben | `Apps/GainPlate/docs/stufe2-vorschlaege.md`, `docs/D155-stufe2-liste.md`, `docs/stufe2-funktionsgleichstand.md` (rszyxa). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 07:35 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/101 (nur `Apps/GainPlate/docs/stufe2-spaeter-plan.md`, [skip ci]). Je Vorschlag Kurzplan mit Datei:Zeile (rszyxa 5dc55399), Schritten, Tests, Texten DE/EN, Abnahme, Risiko, Aufwand, Bezahl-Nähe, Empfehlung. Jetzt: Nr. 8, 14 (ohne neues Datenfeld), 15 (nur der Satz), 16, 19, 24. Später: Nr. 4, 5 (nur mit Niels' Ja), 6, 10 (nach GP-0031), 18 (ohne Vorhersage-Satz). Keins berührt Bezahlseite/Kern. Befund (siehe an-ersten-zugang.md): fünf Stufe-2-Funktionen lesen den Schalter ohne Ab-Werk-Wert. |

Angelegt von Zugang 1 am 6.12.2026 06:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-gp-0030`, PR nach `claude/project-thread-rszyxa` (nur neue Datei, darf trotz Halt offen bleiben). Zusammenführen macht Zugang 1.

Zusammengeführt nach rszyxa durch den GainPlate-Strang (geprüft 6.12. 08:15 UTC).

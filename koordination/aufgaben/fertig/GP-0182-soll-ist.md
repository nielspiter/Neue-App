# GP-0182 GainPlate: Soll und Ist auf Fortschritt (Masterplan Nr. 1, E14, erster Teil)

| Feld | Inhalt |
| --- | --- |
| Ziel | E14: Soll-Kurve und Ist-Kurve, Abstand schraffiert, Zukunft sichtbar. Karte „Soll und Ist“ in Stufe 2: Plan-Weg vom Start mit geplantem Tempo bis zum Zieltag (nach heute gestrichelt), geglätteter Ist-Trend, Schraffur als feine Striche zwischen beiden, Satz „Heute x kg über/unter dem Plan“ ohne Wertung. Phasen und Körperfett auf der Kurve: Folgepakete. |
| Abnahmekriterien | Nur Stufe 2; nur mit Gewichtszahlen und Prognose-Erlaubnis (`ProtectionGate` .forecast), nie im Schutzfall/zahlenarm; eine Wahrheit für den Trend (`WeightTrend.smooth`); Werte nur aus `SurfaceStyle`; DE+EN ohne Wertungswörter; Tests mit fester Zeit. |
| Eingaben | `Sources/Views/NewProgressView.swift`, `Sources/Plan.swift` (`goalDate`, `weeklyGainKg`), `Sources/WeeklyCheck.swift` (`WeightTrend`), rszyxa |
| Klasse und Modell | M |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 08.12.2026 00:35 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | zusammengeführt 08.12. UTC; PR https://github.com/nielspiter/Neue-App/pull/328 (Zweig `claude/gp-0182-soll-ist`); CI grün (2101 Tests, 0 Fehler). Konto 1 Dauerlauf, Opus |

Angelegt von Konto 1 Dauerlauf GainPlate am 08.12.2026 aus dem Masterplan Nr. 1 (Neubau E14). Folgepakete: Phasen (Plan mit mehreren Abschnitten), Körperfett auf der Kurve (nach F11).

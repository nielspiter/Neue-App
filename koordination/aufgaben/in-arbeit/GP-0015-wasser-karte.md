# GP-0015 GainPlate: Wasser-Karte nur mit Wasser-Schalter, Knöpfe in Glasgröße (D189)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Wasser-Karte auf Heute (neue Oberfläche) erscheint nur, wenn der Nutzer „Wasser erfassen“ eingeschaltet hat, und die Knöpfe buchen genau die Menge, die auf ihnen steht. |
| Abnahmekriterien | Karte zusätzlich an `EverydaySettings.waterOn` gebunden (heute nur `ProtectionGate.shows(.waterSteps, …)`, `Sources/Views/NewTodayView.swift:58`); Knöpfe „+250/+500/+750 ml“ buchen bei jeder Glasgröße die genannte Menge (heute ganze Gläser, `NewWaterAmounts.glasses`, `NewTodayPages.swift:128`); Tests für beide Fälle; nur hinter dem Schalter der neuen Oberfläche; PRUEFLISTE P3 einen Satz nachziehen; Kern nicht ändern; CI grün. |
| Eingaben | `Apps/GainPlate/Sources/Views/NewTodayView.swift`, `NewTodayPages.swift`, `Sources/Everyday.swift`; Aufgabe D189 in `Apps/GainPlate/AUFGABEN.md` (rszyxa 0499b496). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2, seit 6.12.2026 04:24 UTC |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 04:22 UTC auf Wunsch des GainPlate-Strangs. Eigener Zweig `claude/zugang2-gp-0015`, PR nach `claude/project-thread-rszyxa`; Zusammenführen macht Zugang 1.

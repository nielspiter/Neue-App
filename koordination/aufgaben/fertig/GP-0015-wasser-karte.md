# GP-0015 GainPlate: Wasser-Karte nur mit Wasser-Schalter, Knöpfe in Glasgröße (D189)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Wasser-Karte auf Heute (neue Oberfläche) erscheint nur, wenn der Nutzer „Wasser erfassen“ eingeschaltet hat, und die Knöpfe buchen genau die Menge, die auf ihnen steht. |
| Abnahmekriterien | Karte zusätzlich an `EverydaySettings.waterOn` gebunden (heute nur `ProtectionGate.shows(.waterSteps, …)`, `Sources/Views/NewTodayView.swift:58`); Knöpfe „+250/+500/+750 ml“ buchen bei jeder Glasgröße die genannte Menge (heute ganze Gläser, `NewWaterAmounts.glasses`, `NewTodayPages.swift:128`); Tests für beide Fälle; nur hinter dem Schalter der neuen Oberfläche; PRUEFLISTE P3 einen Satz nachziehen; Kern nicht ändern; CI grün. |
| Eingaben | `Apps/GainPlate/Sources/Views/NewTodayView.swift`, `NewTodayPages.swift`, `Sources/Everyday.swift`; Aufgabe D189 in `Apps/GainPlate/AUFGABEN.md` (rszyxa 0499b496). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 04:37 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/64 (an rszyxa, Kopf bd7afc1f, CI grün: „Executed 1112 tests, with 1 test skipped and 0 failures“). Nur neue Oberfläche: Wasser-Karte auf Heute nur, wenn Schutz Wasser zeigt UND „Wasser erfassen“ an (`EverydaySettings.waterOnKey`, ab Werk aus), reine Funktion `NewWaterAmounts.showsCard`; Knöpfe 1/2/3 Gläser, Knopftext = gebuchte Menge (Glasgröße × Gläser). Tests `NewWaterAmountsTests` (Glasgrößen 100–500, Standard 250/500/750, Buchung über `EverydayLog`, alle 4 Sichtbarkeitsfälle). PRUEFLISTE P3 nachgezogen. **Abweichung:** gespeichert wird weiter in ganzen Gläsern, daher bei Glasgröße ≠ 250 ml nicht wörtlich +250/+500/+750, sondern die echte Menge (z. B. +300/+600/+900). Wörtlich ginge nur mit Speicherung in ml (größerer Umbau) – Entscheidung Zugang 1. |

Angelegt von Zugang 1 am 6.12.2026 04:22 UTC auf Wunsch des GainPlate-Strangs. Eigener Zweig `claude/zugang2-gp-0015`, PR nach `claude/project-thread-rszyxa`; Zusammenführen macht Zugang 1.

Zusammengeführt von Zugang 1 nach rszyxa, 6.12. 05:04 UTC.

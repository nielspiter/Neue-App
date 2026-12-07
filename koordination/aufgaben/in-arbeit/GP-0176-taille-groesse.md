# GP-0176 GainPlate: Taille geteilt durch Größe in der Karte „Körper“

| Feld | Inhalt |
| --- | --- |
| Ziel | Empfehlung `docs/branche/zugang2/GainPlate-fortschritt-koerperfett.md` 5.2 „Mittel“ (Taille, Taille-zu-Größe als Nebenmaßstab jenseits der Waage). In der Karte „Körper“ (GP-0171) eine Zeile „Taille ÷ Größe“ mit neutraler Erklärung, ohne Grenzwerte, Wertung oder Diagnose. |
| Abnahmekriterien | Nur Stufe 2 (Karte hängt an `Z2BodyValues.isOn`); nur mit Taille und gültiger Größe (100–250 cm); nie im Schutzfall oder zahlenarm (Empfehlung 5.4); DE+EN; Tests. |
| Eingaben | `Sources/Z2BodyValues.swift`, `Sources/Views/Z2BodyValuesCard.swift`, `GainPlan.heightCm`, rszyxa |
| Klasse und Modell | R |
| Abhängigkeiten | GP-0171 (zusammengeführt) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 07.12.2026 23:35 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | |

Angelegt von Konto 1 Dauerlauf GainPlate am 07.12.2026 aus der Körperfett-Empfehlung (Abschnitt 5). Zweig `claude/gp-0176-taille-groesse`.

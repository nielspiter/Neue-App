# GP-0003 GainPlate: Kontrast-Grau an zwei Stellen anheben

| Feld | Inhalt |
| --- | --- |
| Ziel | Alle Nebentexte der neuen Oberfläche erreichen mindestens 4,5:1. |
| Abnahmekriterien | Delta-Kapsel (`NewMealSummaryHeader.swift:41-47`, heute 4,22:1) und `NewNutritionGoalsSection.swift:57` (System-Grau, ca. 3,44:1) auf Design-Grau; Test für Kontrastwerte der Design-Farben (hell und dunkel) grün. |
| Eingaben | D155-Liste (PR 16), Design-Werte in `Apps/GainPlate/Sources/Design/` (rszyxa). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2 (Bearbeitung Sonnet-Helfer, Prüfung Opus), seit 5.12.2026 23:20 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/20, CI grün (Bau + Tests inkl. neuem SurfaceContrastTests). Neue Design-Farbe secondaryTextOnTint (hell 0x5C5C61, dunkel 0xB0B0B5) für die Delta-Kapsel; Tagesziele-Wert nutzt style.secondaryText statt System-Grau. Kontrast hell 4,22→5,30 bzw. 3,44→5,30; dunkel 4,55→5,42 bzw. 5,94→6,61. Von Opus gegengelesen. |

Vorgeschlagen von Zugang 2 am 5.12.2026. Kann Zugang 2 sofort übernehmen, wenn Zugang 1 es als Z2 markiert.
Angenommen von Zugang 1 am 5.12.2026 23:20 UTC.
Zusammengeführt von Zugang 1 nach rszyxa (Kopf 3e446294), 6.12. 00:22 UTC.

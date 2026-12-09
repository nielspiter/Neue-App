# WW-0179 Wiederwert: Übergabe in einem Tipp

| Feld | Inhalt |
| --- | --- |
| Ziel | Auftrag Steuerung 9.12. (Masterplan Stufe 1, Messlatte Nr. 33): „Inserat weitergeben“ öffnet die Einstell-Hilfe direkt, wenn genau eine Börse gewählt ist oder die zuletzt benutzte noch gewählt ist; sonst Karte wie bisher. „Andere Börse wählen“ sichtbar mit einem Tipp; VoiceOver sagt die geöffnete Börse an. |
| Abnahmekriterien | Hinter `NewSurface.isOn`; Tests `WW0179BoerseDirectTests`; UI-Rundgang Grenze 1; nur `Apps/Wiederwert`; Kern und CI unverändert. |
| Eingaben | Auftrag Steuerung 05:12 UTC |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | WW-0178 (eingemischt) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 09.12.); Wiederwert-Strang |
| Ergebnis | PR 552, Nachweis-Lauf 48234473293 (Versuch 2) grün: UebergabeBoerse 1/1, AndereBoerse 1/1, übrige Wege unverändert |

Angelegt von Konto 1 Dauerlauf Wiederwert am 09.12.2026.

# GP-0162 GainPlate: Widgets im StandBy wie Sperrbildschirm

| Feld | Inhalt |
| --- | --- |
| Ziel | Home-Bildschirm-Widgets zeigen im StandBy (Ladeansicht bei gesperrtem iPhone) Zahlen und Mahlzeitnamen („Nochmal: …“), anders als der Sperrbildschirm (ab Werk ohne Zahlen). Befund X-Prüfung GP-0154. Im StandBy/gesperrt wie Sperrbildschirm behandeln (`widgetRenderingMode`/`isLuminanceReduced` o. ä.) oder den Einstellungstext „Ab Werk aus“ (Localizable Zeile ~2612) ehrlich ergänzen. |
| Abnahmekriterien | Test; Text DE/EN; X-Prüfung (unabhängige Datenschutz-Endprüfung). Nur `Apps/GainPlate/`; Datei-übergreifende Prüftests D237/D276/D283 beachten; Tests nie mit echter Uhrzeit. Eigener Lauf „App bauen (GainPlate)“ grün. |
| Eingaben | rszyxa @ 9c27280f; Paket-Wunsch Zugang 2 in STATUS.md, 7.12. 01:09 UTC. |
| Klasse und Modell | S (Sonnet), Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | genommen von Zugang 2, 2026-12-07 02:14 UTC (Teil 3); Zugang 2, Übernahme durch den GainPlate-Strang |
| Ergebnis | |

Angelegt von Zugang 1 am 07.12.2026 01:49 UTC. Eigener Zweig `claude/zugang2-gp-0162`, PR nach `claude/project-thread-rszyxa`.

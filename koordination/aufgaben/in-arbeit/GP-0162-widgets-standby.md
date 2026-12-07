# GP-0162 GainPlate: Widgets im StandBy wie Sperrbildschirm

| Feld | Inhalt |
| --- | --- |
| Ziel | Home-Bildschirm-Widgets zeigen im StandBy (Ladeansicht bei gesperrtem iPhone) Zahlen und Mahlzeitnamen („Nochmal: …“), anders als der Sperrbildschirm (ab Werk ohne Zahlen). Befund X-Prüfung GP-0154. Im StandBy/gesperrt wie Sperrbildschirm behandeln (`widgetRenderingMode`/`isLuminanceReduced` o. ä.) oder den Einstellungstext „Ab Werk aus“ (Localizable Zeile ~2612) ehrlich ergänzen. |
| Abnahmekriterien | Test; Text DE/EN; X-Prüfung (unabhängige Datenschutz-Endprüfung). Nur `Apps/GainPlate/`; Datei-übergreifende Prüftests D237/D276/D283 beachten; Tests nie mit echter Uhrzeit. Eigener Lauf „App bauen (GainPlate)“ grün. |
| Eingaben | rszyxa @ 9c27280f; Paket-Wunsch Zugang 2 in STATUS.md, 7.12. 01:09 UTC. |
| Klasse und Modell | S (Sonnet), Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 3, Sonnet-Helfer); X-Prüfung frischer Opus: Text korrigiert (4d3c5235, 19da4039), danach bestanden; Übernahme GainPlate-Strang |
| Ergebnis | Geliefert 2026-12-07 02:39 UTC: PR https://github.com/nielspiter/Neue-App/pull/291 (Kopf 19da4039, CI grün). StandBy-Erkennung (isLuminanceReduced / ohne Widget-Hintergrund): kcal/Eiweiß nur nach Wahl, „Nochmal“ ohne Namen. X korrigierte prot4.widget.lock.d: Knöpfe „Nochmal“/„+1 Glas“ ehrlich genannt, Gläserzahl bleibt sichtbar, Tageslicht-Lücke gilt auch für Namen, Live-Aktivität eigener Schalter. Codefehler gemeldet (Paket-Wunsch in STATUS.md). |

Angelegt von Zugang 1 am 07.12.2026 01:49 UTC. Eigener Zweig `claude/zugang2-gp-0162`, PR nach `claude/project-thread-rszyxa`.

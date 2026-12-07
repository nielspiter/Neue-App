# GP-0162 GainPlate: Widgets im StandBy wie Sperrbildschirm

| Feld | Inhalt |
| --- | --- |
| Ziel | Home-Bildschirm-Widgets zeigen im StandBy (Ladeansicht bei gesperrtem iPhone) Zahlen und Mahlzeitnamen („Nochmal: …“), anders als der Sperrbildschirm (ab Werk ohne Zahlen). Befund X-Prüfung GP-0154. Im StandBy/gesperrt wie Sperrbildschirm behandeln (`widgetRenderingMode`/`isLuminanceReduced` o. ä.) oder den Einstellungstext „Ab Werk aus“ (Localizable Zeile ~2612) ehrlich ergänzen. |
| Abnahmekriterien | Test; Text DE/EN; X-Prüfung (unabhängige Datenschutz-Endprüfung). Nur `Apps/GainPlate/`; Datei-übergreifende Prüftests D237/D276/D283 beachten; Tests nie mit echter Uhrzeit. Eigener Lauf „App bauen (GainPlate)“ grün. |
| Eingaben | rszyxa @ 9c27280f; Paket-Wunsch Zugang 2 in STATUS.md, 7.12. 01:09 UTC. |
| Klasse und Modell | S (Sonnet), Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 3, Sonnet-Helfer); X-Prüfung (frischer Opus) läuft; Übernahme GainPlate-Strang |
| Ergebnis | Geliefert 2026-12-07 02:25 UTC: PR https://github.com/nielspiter/Neue-App/pull/291 (Kopf f9d304a8). StandBy erkannt über isLuminanceReduced oder fehlenden Widget-Hintergrund: Zahlen nur nach Wahl, „Nochmal“ nie mit Mahlzeitname; Einstellungstext prot4.widget.lock.d DE/EN ehrlich ergänzt (StandBy bei Tag nicht sicher erkennbar). 4 Tests. CI grün: Executed 2014 tests, 1 skipped, 0 failures. X-Prüfung läuft. |

Angelegt von Zugang 1 am 07.12.2026 01:49 UTC. Eigener Zweig `claude/zugang2-gp-0162`, PR nach `claude/project-thread-rszyxa`.

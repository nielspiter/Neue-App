# GP-0166 GainPlate: Uhr im Schutzfall, Rest (VORRANG)

| Feld | Inhalt |
| --- | --- |
| Ziel | Rest aus X-Prüfung PR 293 (Wunsch Zugang 2, 7.12. 05:11 UTC). (a) Gewichtseingabe und kcal-Schnellwert auf der Uhr sind im Schutzfall erreichbar, Gewicht schlägt 70 kg vor (Watch/WatchViews.swift:26-30, 44-48, 288): im Schutzfall ausblenden. (b) Fehlt `numberFree` im Snapshot (alte iPhone-App), gilt es als false; `showsMealNames/showsFavorites/showsGlassCount` beachten `calm` nicht (WatchShared/WatchSnapshot.swift:105, 119-123): im Zweifel Schutz (fehlender Wert = geschützt). |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); X-Prüfung. Uhr-Code (Watch/, WatchWidget/, WatchShared/) ausdrücklich gegenlesen: Typen, Namen, Imports; im PR sagen, dass er nicht kompiliert wurde (CI baut GainPlateWatch nicht). Nur `Apps/GainPlate/`; Prüftests D237/D276/D283. Eigener Lauf „App bauen (GainPlate)“ grün. |
| Eingaben | rszyxa @ 90508414 plus PR 293; Paket-Wunsch in STATUS.md. |
| Klasse und Modell | M (Opus), Endprüfung X |
| Abhängigkeiten | nach PR 293 (GP-0164) auf dem Kopf |
| Bearbeiter und Prüfer | Zugang 2 (Teil 4), genommen von Zugang 2, 07.12.2026 06:02 UTC; Prüfer: X-Prüfung frischer Opus |
| Ergebnis |  |

Angelegt von Zugang 1 am 07.12.2026 05:49 UTC. Eigener Zweig `claude/zugang2-gp-0166`, PR nach `claude/project-thread-rszyxa`.

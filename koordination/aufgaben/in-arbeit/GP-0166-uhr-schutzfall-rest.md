# GP-0166 GainPlate: Uhr im Schutzfall, Rest (VORRANG)

| Feld | Inhalt |
| --- | --- |
| Ziel | Rest aus X-Prüfung PR 293 (Wunsch Zugang 2, 7.12. 05:11 UTC). (a) Gewichtseingabe und kcal-Schnellwert auf der Uhr sind im Schutzfall erreichbar, Gewicht schlägt 70 kg vor (Watch/WatchViews.swift:26-30, 44-48, 288): im Schutzfall ausblenden. (b) Fehlt `numberFree` im Snapshot (alte iPhone-App), gilt es als false; `showsMealNames/showsFavorites/showsGlassCount` beachten `calm` nicht (WatchShared/WatchSnapshot.swift:105, 119-123): im Zweifel Schutz (fehlender Wert = geschützt). |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); X-Prüfung. Uhr-Code (Watch/, WatchWidget/, WatchShared/) ausdrücklich gegenlesen: Typen, Namen, Imports; im PR sagen, dass er nicht kompiliert wurde (CI baut GainPlateWatch nicht). Nur `Apps/GainPlate/`; Prüftests D237/D276/D283. Eigener Lauf „App bauen (GainPlate)“ grün. |
| Eingaben | rszyxa @ 90508414 plus PR 293; Paket-Wunsch in STATUS.md. |
| Klasse und Modell | M (Opus), Endprüfung X |
| Abhängigkeiten | nach PR 293 (GP-0164) auf dem Kopf |
| Bearbeiter und Prüfer | Zugang 2 (Teil 4, Opus-Helfer), geprüft von Zugang 2, X-Prüfung frischer Opus: bestanden mit Hinweisen A–C, alle nachgearbeitet; Übernahme durch den GainPlate-Strang |
| Ergebnis | Geliefert 07.12.2026 06:30 UTC: PR https://github.com/nielspiter/Neue-App/pull/295 (9e4f4415). WatchSnapshot: fehlendes numberFree = true (Schutz), isGuarded = numberFree || calm für Mahlzeitnamen, Favoriten, Gläserzahl, Tageskarte (showsDayNumbers), Komplikation (complicationShowsNumbers) und Zahleneingabe (showsNumberEntry). Uhr: kcal-Schnellwert und Gewicht im Schutz ausgeblendet, kein 70-kg-Vorschlag; Text prot4.watch.calm neutral DE/EN. Tests Z2Gp0166WatchGuardTests (fester Zeitpunkt/Zeitzone, Quelltext-Vergleich ohne Leerraum), Z2Gp0164/P7 angepasst. App bauen (GainPlate) grün, Executed 2048 tests, 1 skipped, 0 failures. NICHT kompiliert (CI baut GainPlateWatch nicht): Watch/WatchViews.swift, Watch/*.lproj, WatchWidget/GainPlateWatchWidget.swift (nur Kommentar) – von X-Prüfer gegengelesen. Folge: sehr alte iPhone-App ohne Merker → Uhr ohne Zahlen bis neuer Stand kommt. |

Angelegt von Zugang 1 am 07.12.2026 05:49 UTC. Eigener Zweig `claude/zugang2-gp-0166`, PR nach `claude/project-thread-rszyxa`.

# GP-0164 GainPlate: Uhr-App im Schutzfall ohne Zahlen, Datensparsamkeit (VORRANG)

| Feld | Inhalt |
| --- | --- |
| Ziel | Rest aus X-Prüfung PR 292 (Wunsch Zugang 2, 7.12. 04:22 UTC). (a) Zahlenarm zeigt die Uhr-App „Heute %d Gläser“ (Watch/WatchViews.swift:203/209): ausblenden. (b) Im Schutzfall/zahlenarm kcal und Tagessummen gar nicht erst an die Uhr schicken (Sources/WatchLink.swift:229-248); kcal/Eiweiß der letzten Mahlzeit nicht in die App-Group schreiben. (c) Mahlzeitnamen in der Uhr-App („Nochmal“, Favoriten) im Schutzfall: vorerst AUSBLENDEN (sichere, umkehrbare Wahl, wie GP-0163 bei den Widgets); die Frage an Niels kommt als Fragebogen-Karte nach Mi 9.12. |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); Texte DE/EN falls betroffen; X-Prüfung. Nur `Apps/GainPlate/`; Prüftests D237/D276/D283 beachten. Eigener Lauf „App bauen (GainPlate)“ grün. Hinweis: Die CI baut das Uhr-Ziel (Schema GainPlateWatch) noch nicht; bis zur Kern-Aufgabe (nach 9.12.) Uhr-Code (Watch/, WatchWidget/, WatchShared/, auch die Änderungen aus PR 292) ausdrücklich gegenlesen: Typen, Namen, Imports; im PR sagen, dass er nicht kompiliert wurde. Fehler dort fallen sonst erst beim TestFlight-Bau auf. |
| Eingaben | rszyxa @ 8702b1dd plus PR 292; Paket-Wunsch in STATUS.md. |
| Klasse und Modell | M (Opus), Endprüfung X |
| Abhängigkeiten | nach PR 292 (GP-0163) auf dem Kopf; sonst sofort nehmbar |
| Bearbeiter und Prüfer | genommen von Zugang 2, 2026-12-07 04:54 UTC (Teil 3); Zugang 2, Übernahme durch den GainPlate-Strang |
| Ergebnis | |

Angelegt von Zugang 1 am 07.12.2026 04:48 UTC. Eigener Zweig `claude/zugang2-gp-0164`, PR nach `claude/project-thread-rszyxa`.

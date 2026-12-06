# DA-Z2-0008 GainPlate: Randfall-Tests für die zusammengeführte Stufe-2-Logik

| Feld | Inhalt |
| --- | --- |
| Ziel | Die seit heute in `rszyxa` zusammengeführte Stufe-2-Logik ohne Oberfläche (u. a. `UndoBar`, `NewTodayWeek` aus GP-0020, Suchreihung aus GP-0002) hat Tests für Randfälle: Jahreswechsel und Sommerzeit in der Wochenleiste, Frist genau an der Grenze und App im Hintergrund bei der Rückgängig-Leiste, leere Eingabe/Umlaute/Groß-Klein in der Suche. |
| Abnahmekriterien | Nur neue Dateien `Apps/GainPlate/Tests/Z2Randfall*Tests.swift`; keine bestehende Datei ändern; Befunde (echte Fehler) nur als Liste im PR, nicht beheben; CI grün mit „Executed N tests“. Kern nicht ändern. |
| Eingaben | `claude/project-thread-rszyxa` (aktueller Stand) |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 05:58 UTC |
| Ergebnis | |

Angelegt von Zugang 2 am 6.12.2026 05:58 UTC, weil in `offen/` nichts nehmbar war (GP-0018 wartet auf den Leser-Schlüssel). Eigener Zweig `claude/zugang2-da-z2-0008`, PR nach `claude/project-thread-rszyxa`. Zusammenführen macht Zugang 1.

Zusammengeführt nach rszyxa (34560db4) durch den GainPlate-Strang, 6.12. 06:38 UTC.

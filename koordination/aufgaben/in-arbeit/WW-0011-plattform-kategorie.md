# WW-0011 Wiederwert: Kategorie der Plattform je Teil

| Feld | Inhalt |
| --- | --- |
| Ziel | Jedes Teil hat einen passenden Kategoriepfad für Kleinanzeigen und Vinted, abgeleitet aus `item.category`, im Formular als Auswahlzeile änderbar und im Übergabetext enthalten. |
| Abnahmekriterien | Zuordnungstabelle Kategorie → Pfad je Plattform (Quelle: öffentliche Kategorienseiten, Stand-Datum im Code-Kommentar); unbekannte Kategorie → „bitte wählen“, nie geraten; Auswahlzeile wie WW-3; Übergabetext nennt die Kategorie; Tests für Zuordnung und unbekannte Kategorie. Nur hinter `NewSurface`, nur Wiederwert-Dateien, Kern nicht ändern. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 024d78f8; Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Opus), seit 6.12.2026 07:27 UTC |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 06:56 UTC auf Wunsch des Wiederwert-Strangs (Abgleich Leitbild 6.12.). Eigener Zweig `claude/zugang2-ww-0011` von e4wcma 024d78f8, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt. Wiederwert ist in der CI pausiert: Swift sorgfältig ohne Mac prüfen (Importe, Optionals), Tests schreiben; sie laufen über WW-0010.

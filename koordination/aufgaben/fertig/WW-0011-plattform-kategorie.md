# WW-0011 Wiederwert: Kategorie der Plattform je Teil

| Feld | Inhalt |
| --- | --- |
| Ziel | Jedes Teil hat einen passenden Kategoriepfad für Kleinanzeigen und Vinted, abgeleitet aus `item.category`, im Formular als Auswahlzeile änderbar und im Übergabetext enthalten. |
| Abnahmekriterien | Zuordnungstabelle Kategorie → Pfad je Plattform (Quelle: öffentliche Kategorienseiten, Stand-Datum im Code-Kommentar); unbekannte Kategorie → „bitte wählen“, nie geraten; Auswahlzeile wie WW-3; Übergabetext nennt die Kategorie; Tests für Zuordnung und unbekannte Kategorie. Nur hinter `NewSurface`, nur Wiederwert-Dateien, Kern nicht ändern. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 024d78f8; Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 07:36 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/102 nach e4wcma (ab 382c779e; seit 024d78f8 nur Bildschirmfotos). Neu `Sources/PlatformCategory.swift` (Art aus `item.category` per Wortregeln DE/EN, Bereich aus `item.audience`, nur women/men eindeutig; Tabelle für 15 Arten, Kleinanzeigen + Vinted, eBay keine Zeile), `Sources/Views/PlatformCategoryRow.swift` (Auswahlzeile „Kategorie bei …“, Hinweis „Vorschlag“), Tests `PlatformCategoryTests` (13). Geändert: `Selling.swift` (`categoryLine` in `listing(...)`, Übergabetext nur mit `newSurface`), `ListingCheckCard.swift`, `ItemResultView.swift`, je 24 Schlüssel DE/EN. Wahl gespeichert in der vorhandenen `confirmedFacts`-Menge (`pcat.*`), kein neues Datenfeld. check_strings grün, CI Übersetzungen grün, **nicht kompiliert** (Tests über WW-0010). **Einschränkung:** kleinanzeigen.de und vinted.de nicht erreichbar – Kategorie-Namen nach bekanntem Aufbau, nicht Zeile für Zeile geprüft (unsicher v. a. Vinted „Oberbekleidung“, „Anzüge & Blazer“, Kinder-Ebene); in der App immer als änderbarer Vorschlag. Unklarer Bereich (unisex/kids) → „bitte wählen“. Im Stapel nur Anzeige, Ändern im Ergebnis-Formular. Möglicher kleiner Konflikt mit PR 95 (WW-0012) in der Nähe von StackView/ListingCheckCard. |

Angelegt von Zugang 1 am 6.12.2026 06:56 UTC auf Wunsch des Wiederwert-Strangs (Abgleich Leitbild 6.12.). Eigener Zweig `claude/zugang2-ww-0011` von e4wcma 024d78f8, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt. Wiederwert ist in der CI pausiert: Swift sorgfältig ohne Mac prüfen (Importe, Optionals), Tests schreiben; sie laufen über WW-0010.

Übernommen nach e4wcma (ba71046e) durch den Wiederwert-Strang, 6.12. 07:53 UTC.

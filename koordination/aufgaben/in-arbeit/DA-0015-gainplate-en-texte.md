# DA-0015 GainPlate: englische Texte der neuen Oberfläche prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Alle EN-Texte, die die neue Oberfläche zeigt (Schlüssel ns.*, np45.*, help3.* usw.), sind natürliches, kurzes App-Englisch ohne deutsche Reste. |
| Abnahmekriterien | Prüfbericht `Apps/GainPlate/docs/en-pruefung-2026-12-06.md` (Schlüssel, alt, neu, Grund); eindeutige Fehler (deutsche Reste, falsche Bedeutung) direkt in `en.lproj` beheben, Stil-Vorschläge nur im Bericht; `scripts/check_strings.py` grün; nur EN-Texte. Kern nicht ändern. |
| Eingaben | `Apps/GainPlate/Resources/en.lproj/Localizable.strings`, Vorbild `Apps/Wiederwert/docs/en-pruefung-2026-12-05.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2, seit 6.12.2026 04:49 UTC |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 04:45 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0015`, PR nach `claude/project-thread-rszyxa`. Zusammenführen macht Zugang 1.

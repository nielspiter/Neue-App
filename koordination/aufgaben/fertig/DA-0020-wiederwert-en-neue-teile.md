# DA-0020 Wiederwert: englische Texte der neuen Teile prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Alle EN-Texte, die WW-1 bis WW-8 neu eingeführt haben (Formular, Auswahlzeilen, Preisart, Vorschau, Erfolgsmoment, Stapel-Zeilen), sind natürliches, kurzes App-Englisch; Begriffe der Plattformen (Vinted, eBay, Kleinanzeigen) richtig. |
| Abnahmekriterien | Prüfbericht `Apps/Wiederwert/docs/en-pruefung-2026-12-06.md`; eindeutige Fehler direkt in `en.lproj` beheben, Stil nur im Bericht; `scripts/check_strings.py` grün; nur EN-Texte. Kern nicht ändern. |
| Eingaben | Zweig `claude/project-thread-e4wcma` (dort ist die nahe Fassung seit db10a7d4). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 05:19 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/89 (an e4wcma; nur `en.lproj` (2 Zeilen) und `Apps/Wiederwert/docs/en-pruefung-2026-12-06.md`; Übersetzungen grün, check_strings Exit 0; Wiederwert **nicht kompiliert**). 38 Schlüssel aus WW-1 bis WW-9 geprüft (afterShare, form.photo, pick, price.kind, listing.f, preview, stack.row, scan.describe). Behoben: `pick.unconfirm` „Not confirmed yet“ → „Don’t confirm yet“ (Menüwahl), `stack.row.priceOpen` „Price open“ → „Price not set“ (sonst Verwechslung mit „Negotiable“). Stil-Vorschläge nur im Bericht (u. a. giveaway „Free to a good home“ → „Free to give away“, „Touch and hold“, „Handed over“ vs. „Shared“). Plattformbegriffe: in den neuen Texten nur Namen, „or best offer“ passt zu eBay. |

Angelegt von Zugang 1 am 6.12.2026 05:19 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0020`, PR nach `claude/project-thread-e4wcma`. Zusammenführen macht Zugang 1.

Zusammengeführt von Zugang 1, 6.12. 05:25 UTC.

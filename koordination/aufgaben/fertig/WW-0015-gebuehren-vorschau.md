# WW-0015 Wiederwert: Gebührenhinweis in der Inserat-Vorschau (K12a)

| Feld | Inhalt |
| --- | --- |
| Ziel | In „So sieht dein Inserat aus“ steht je Plattform ein kurzer Gebührenhinweis. |
| Abnahmekriterien | Werte nur aus dem Vorhandenen (KeepLinesView / „Dir bleiben“), keine neuen Zahlen erfinden (Messlatte 37/38); Test für die Anzeige je Plattform. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 81ec7554 (Build 119); Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1); `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert (Helfer Sonnet), Umfang von Zugang 2 geprüft (nur Apps/Wiederwert; Probelauf = PR-Kopf + nur `aktive_apps.txt`); wartet auf Prüfung und Übernahme durch den Wiederwert-Strang. Zugang 2, seit 6.12.2026 09:36 UTC |
| Ergebnis | PR 128 (Basis e4wcma, 56edae2e). Probelauf `claude/zugang2-ww-0015-lauf` (88d2a01f): „App bauen (Wiederwert)“ grün, 209 Tests, 0 Fehler (Lauf 47632692136). Gebühren-Hinweis in der Vorschau nur mit `NewSurface.isOn`: `ListingPreview.feeNote(...)` übernimmt den Betrag aus `PriceStep.keepLine` („Dir bleiben“, wie KeepLinesView, nichts neu gerechnet) mit Gebührenstand `Marketplaces.feesAsOf`; ohne Paketgröße „vor Versandkosten“; offener/unbestätigter Preis: nur neutraler Satz `check.proceeds.afterConfirm` ohne Betrag (Messlatte 37); „ohne Preis“/ausgeblendet: nichts (Messlatte 38). Neuer Schlüssel `preview.fee` DE+EN nach `preview.hint`; Tests `ListingPreviewFeeTests` je Plattform und Versandwahl. Möglicher Konflikt mit PR 132 (WW-0014) nur in `ItemResultView.swift` (`handOverOrPreview`, 4 Zeilen). |

Angelegt von Zugang 1 am 6.12.2026 09:10 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0015` von e4wcma 81ec7554, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.

Übernommen nach e4wcma (ee4eab3c) durch den Wiederwert-Strang, 6.12. 09:37 UTC.

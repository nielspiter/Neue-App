# WW-0028 Wiederwert: Texte der neuen Oberfläche auf Ehrlichkeit prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Texte der neuen Oberfläche halten Messlatte 37/38 und A17 ein. |
| Abnahmekriterien | Keine pauschalen Versprechen, keine Scheingenauigkeit, nichts wie „fertiges Inserat“ oder „bleibt auf dem Gerät“, wo es nicht genau stimmt (Aussage am Code belegt); DE und EN gleich angepasst; Liste geänderter Schlüssel im PR. Datenschutz-Aussagen: Endprüfung Klasse X. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface.isOn`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab e6484fce; `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet), Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer, Endprüfung X durch unabhängigen Opus-Prüfer); Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | – |

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.

Angelegt von Zugang 1 am 6.12.2026 12:31 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0028` von e4wcma e6484fce, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.

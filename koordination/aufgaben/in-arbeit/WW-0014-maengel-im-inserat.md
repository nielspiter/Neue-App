# WW-0014 Wiederwert: bestätigte Mängel im Inserat-Text (V2)

| Feld | Inhalt |
| --- | --- |
| Ziel | Vom Nutzer bestätigte Mängel stehen sicher im Inserat-Text. |
| Abnahmekriterien | Test, der prüft, dass jeder bestätigte Mangel im erzeugten Inserat-Text steht; fehlen sie, eine Zeile „Mängel: …“ ergänzen, nur mit bestätigten Angaben (nichts von der KI Vermutetes). Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 81ec7554 (Build 119); Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1); `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 09:12 UTC; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | – |

Angelegt von Zugang 1 am 6.12.2026 09:10 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0014` von e4wcma 81ec7554, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.

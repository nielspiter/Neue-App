# WW-0012 Wiederwert: Antwortvorschläge für Käufer-Nachrichten

| Feld | Inhalt |
| --- | --- |
| Ziel | Im Teil gibt es eine Karte „Antworten“ mit 3–4 festen Textbausteinen (Ist es noch da? / Letzter Preis / Versand / Abholung), mit dem gewählten Preis gefüllt, je Baustein ein Kopieren-Knopf, ohne KI. |
| Abnahmekriterien | Texte DE+EN, kurz und freundlich, ohne Versprechen, die das Teil nicht hergibt; Preis nur aus dem gewählten Preis (kein KI-Preis); bei Preisart „verschenken“ passender Text; Tests für Füllung und Preisarten; `scripts/check_strings.py` grün. Nur hinter `NewSurface`, nur Wiederwert-Dateien, Kern nicht ändern. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 024d78f8; Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 07:27 UTC |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 06:56 UTC auf Wunsch des Wiederwert-Strangs (Abgleich Leitbild 6.12.). Eigener Zweig `claude/zugang2-ww-0012` von e4wcma 024d78f8, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt. Wiederwert ist in der CI pausiert: Swift sorgfältig ohne Mac prüfen (Importe, Optionals), Tests schreiben; sie laufen über WW-0010.

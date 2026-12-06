# WW-0012 Wiederwert: Antwortvorschläge für Käufer-Nachrichten

| Feld | Inhalt |
| --- | --- |
| Ziel | Im Teil gibt es eine Karte „Antworten“ mit 3–4 festen Textbausteinen (Ist es noch da? / Letzter Preis / Versand / Abholung), mit dem gewählten Preis gefüllt, je Baustein ein Kopieren-Knopf, ohne KI. |
| Abnahmekriterien | Texte DE+EN, kurz und freundlich, ohne Versprechen, die das Teil nicht hergibt; Preis nur aus dem gewählten Preis (kein KI-Preis); bei Preisart „verschenken“ passender Text; Tests für Füllung und Preisarten; `scripts/check_strings.py` grün. Nur hinter `NewSurface`, nur Wiederwert-Dateien, Kern nicht ändern. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 024d78f8; Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 07:30 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/95 nach e4wcma (Zweig ab 024d78f8, Diff nur 6 Wiederwert-Dateien). Neu: `Sources/BuyerReplies.swift` (Logik), `Sources/Views/BuyerRepliesCard.swift` (Karte „Antworten“, Kopieren-Knopf je Baustein), `Tests/BuyerRepliesTests.swift` (11 Tests); `StackView.swift` +9 Zeilen nach `.id("listing")` im `newSurface`-Zweig; je 18 `reply.*`-Schlüssel DE+EN, check_strings grün. Bausteine: Noch da? / Letzter Preis (Festpreis, VB, ohne Preisart, ohne Preis, Verschenken ohne Betrag) / Versand (Porto dazu oder inklusive nur wo Plattform es erlaubt) / Abholung; Auswahl nach Versandwahl (3–4). Nur selbst gewählter Preis, keine KI. **Nicht kompiliert** (Wiederwert pausiert), Tests laufen über WW-0010. Offen für den Wiederwert-Strang: ob die Karte erst ab Stufe „online“ erscheinen soll; möglicher kleiner Konflikt mit WW-0011 in StackView.swift. |

Angelegt von Zugang 1 am 6.12.2026 06:56 UTC auf Wunsch des Wiederwert-Strangs (Abgleich Leitbild 6.12.). Eigener Zweig `claude/zugang2-ww-0012` von e4wcma 024d78f8, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt. Wiederwert ist in der CI pausiert: Swift sorgfältig ohne Mac prüfen (Importe, Optionals), Tests schreiben; sie laufen über WW-0010.

Übernommen nach e4wcma (ba71046e) durch den Wiederwert-Strang, 6.12. 07:53 UTC.

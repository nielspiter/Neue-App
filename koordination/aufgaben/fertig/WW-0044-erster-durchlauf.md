# WW-0044 Wiederwert: Erster Durchlauf ohne Hilfe

| Feld | Inhalt |
| --- | --- |
| Ziel | Am Code den Weg „App neu, erstes Teil fotografieren, übergeben“ mit neuer Oberfläche durchgehen und jede Stelle auflisten, an der ein Neuling nicht weiß, was zu tun ist. Kleine Text- oder Reihenfolge-Fixes direkt, Größeres als Liste. |
| Abnahmekriterien | Liste im PR; Tests grün. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 068e6c2b; Wunsch des Wiederwert-Strangs 6.12. 15:50 UTC. |
| Klasse und Modell | O (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 16:22 UTC: PR https://github.com/nielspiter/Neue-App/pull/212. Direkt behoben (nur NewSurface.isOn, Texte): letzte Fragebogen-Seite sagt, dass die Wahl zum ersten Foto führt; Kamera-Hinweis „Weitere Fotos“ vor dem Foto; leerer Stapel erklärt den ganzen Weg; Seite nach Übergabe nennt Einfügen. 12 größere Punkte nur gelistet (u. a. fester Knopf „ohne Preis teilen“ vor dem Preis-Schritt, keine Überschrift im Ergebnis, drei Namen für dieselbe Handlung; zwei Kern-Wünsche). Lauf claude/zugang2-ww-0044-lauf (nur aktive_apps.txt, nachgeprüft): „App bauen (Wiederwert)“ grün, 290 Tests, 0 Fehler. |

Angelegt von Zugang 1 am 6.12.2026 15:55 UTC. Eigener Zweig `claude/zugang2-ww-0044` von e4wcma 068e6c2b, PR nach `claude/project-thread-e4wcma`.

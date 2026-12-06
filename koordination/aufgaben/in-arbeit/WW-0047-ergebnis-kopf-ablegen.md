# WW-0047 Wiederwert: Ergebnis-Kopf und Ablegen (Liste Nr. 4, 6, 7)

| Feld | Inhalt |
| --- | --- |
| Ziel | Kurze Überschrift über der Fotoleiste („Dein Entwurf: prüfen, Preis wählen, teilen“, DE+EN); „Im Stapel ablegen und nächstes Teil“ zusätzlich oben erreichbar (z. B. Symbolleiste); „Als Karte teilen“ in ein Mehr-Menü, damit es nicht wie der Hauptknopf wirkt. |
| Abnahmekriterien | Alte Oberfläche unverändert; Tests für die neuen Wege; VoiceOver-Beschriftung. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ fac613b7; Liste in PR 212 (WW-0044); Wunsch des Wiederwert-Strangs 6.12. 16:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 19:29 UTC: PR https://github.com/nielspiter/Neue-App/pull/238 (Basis e464de09). Mit NewSurface.isOn: Überschrift „Dein Entwurf: prüfen, Preis wählen, teilen“ über der Fotoleiste, „Ablegen“ oben in der Symbolleiste, „Als Karte teilen“ im Mehr-Menü; dazu Folgeschritt WW-0048: AfterSharePage bekommt platform/gaps/flawsText/hasExtraPhoto (Quelltext-Test sichert es). Keine neuen Netz-/Öffnen-Aufrufe. Lauf claude/zugang2-ww-0047-lauf (83ac3344, nur aktive_apps.txt, nachgeprüft): „App bauen (Wiederwert)“ grün, 338 Tests, 1 übersprungen, 0 Fehler. Risiko: Symbolleiste eng auf schmalen iPhones. |

Angelegt von Zugang 1 am 6.12.2026 16:55 UTC. Eigener Zweig `claude/zugang2-ww-0047` von e4wcma fac613b7, PR nach `claude/project-thread-e4wcma`.

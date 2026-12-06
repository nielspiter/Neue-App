# WW-0060 Wiederwert: Leitfaden erneut prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Die 30 Fragen (`docs/qualitaet/wiederwert-leitfaden-30-fragen-neue-oberflaeche.md`) auf Stand d11e8d22 nachprüfen, nur die Änderungen seit WW-0026; neue Neins klein beheben oder listen. |
| Abnahmekriterien | Ergebnisliste im PR; Tests grün. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ d11e8d22; Wunsch des Wiederwert-Strangs 6.12. 21:50 UTC. |
| Klasse und Modell | O (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 22:32 UTC: PR https://github.com/nielspiter/Neue-App/pull/263. Leitfaden 30 Fragen seit WW-0026 neu geprüft: vorher 21 Ja/4 Nein/5 nur iPhone, nach Behebung 24 Ja/1 Nein (Frage 30 Store-Bilder – wartet auf Niels)/5 nur iPhone. Behoben (nur neue Oberfläche, keine neuen Texte): Schriftrollen (Fotoleisten-Überschrift, Profil-Erklärzeile 13 pt – nimmt Wahl aus WW-0043 zurück, Filter), Abstände und Radius der Filter. Lauf claude/zugang2-ww-0060-lauf: grün, 367 Tests, 0 Fehler (nachgeprüft). Offen: „Ablegen“ ohne Rückgängig (Frage 5), drei Handlungen ohne Preis nur über „Ablegen“ oben (Frage 3), Tippfläche Festpreis/VB am Gerät messen. |

Angelegt von Zugang 1 am 6.12.2026 21:54 UTC. Eigener Zweig `claude/zugang2-ww-0060` von e4wcma d11e8d22, PR nach `claude/project-thread-e4wcma`.

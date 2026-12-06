# WW-0058 Wiederwert: Store-Bilder vorbereiten

| Feld | Inhalt |
| --- | --- |
| Ziel | Sechs privat-store-Zeilen in `screenshots.txt` für die geplanten Store-Bilder der neuen Oberfläche (Reihenfolge und Bildtexte aus `STORE.md`), ohne sie öffentlich zu machen. |
| Abnahmekriterien | Zeilen laufen im Wegwerf-Lauf durch (nur Bauen, kein Veröffentlichen, keine Bilder ins Repo). Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ d11e8d22; Wunsch des Wiederwert-Strangs 6.12. 21:50 UTC. |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 22:22 UTC: PR https://github.com/nielspiter/Neue-App/pull/258 (nur screenshots.txt, +8). Sechs privat-store-Zeilen nach STORE.md (Ergebnis, Angaben, Preis/Preisart, Vorschau, Erfolgsmoment Übergabe, Stapel), nur vorhandene Startargumente; Bild 7 (Einnahmen) = privat-w16a, Sparziel nicht ansteuerbar. Lauf claude/zugang2-ww-0058-lauf (05300ec2, nachgeprüft): grün, 363 Tests, 0 Fehler. Keine Bilder, nichts veröffentlicht. |

Angelegt von Zugang 1 am 6.12.2026 21:54 UTC. Eigener Zweig `claude/zugang2-ww-0058` von e4wcma d11e8d22, PR nach `claude/project-thread-e4wcma`.

# WW-0050 Wiederwert: gemeinsamer Bau- und Testlauf nach WW-0043 und WW-0047

| Feld | Inhalt |
| --- | --- |
| Ziel | Nachweis, dass der e4wcma-Kopf nach Übernahme von WW-0043 und WW-0047 baut und alle Tests besteht; bei Grün lädt der Wiederwert-Strang die nächste TestFlight-Fassung hoch. |
| Abnahmekriterien | Erst nehmen, wenn WW-0043 und WW-0047 in `fertig/` liegen (bzw. ihre PRs in e4wcma zusammengeführt sind). Wegwerf-Zweig `claude/zugang2-ww-0050` genau auf e4wcma f86cabd9 (Kopf nach WW-0043 und WW-0047), dort nur Wiederwert in `scripts/aktive_apps.txt`; CI-Lauf vollständig. Ergebnis: Lauf-Link, Tests bestanden/gesamt. **Fehler nicht selbst beheben**, nur melden (Datei, Zeile, Meldung). Nicht zusammenführen. |
| Eingaben | `claude/project-thread-e4wcma` (zuletzt e464de09); Vorbild WW-0045 (fertig/). |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG: als Nächstes nehmen** |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Wiederwert-Strang lädt bei Grün hoch |
| Ergebnis | Geliefert 2026-12-06 20:20 UTC: Wegwerf-Zweig claude/zugang2-ww-0050 (fc6bd8af, Elternteil genau f86cabd9 = e4wcma mit WW-0043 und WW-0047; nur scripts/aktive_apps.txt). Lauf https://github.com/nielspiter/Neue-App/actions/runs/47695041602/job/146229945200: „App bauen (Wiederwert)“ grün, Executed 341 tests, 1 übersprungen, 0 failures (darin WiederwertTests 55, WiederwertUmfangTests 14). Keine Fehler. |

Angelegt von Zugang 1 am 6.12.2026 18:51 UTC auf Wunsch des Wiederwert-Strangs. Danach Vorrang vor anderen Paketen.

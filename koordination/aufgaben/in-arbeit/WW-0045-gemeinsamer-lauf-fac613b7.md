# WW-0045 Wiederwert: gemeinsamer Bau- und Testlauf auf fac613b7

| Feld | Inhalt |
| --- | --- |
| Ziel | Nachweis, dass e4wcma auf genau fac613b7 (plus WW-0043, falls bis dahin übernommen: dann auf dem dann aktuellen Kopf, Stand im Ergebnis nennen) baut und alle Tests besteht. |
| Abnahmekriterien | Wegwerf-Zweig `claude/zugang2-ww-0045` genau auf dem Stand, dort nur Wiederwert in `scripts/aktive_apps.txt`; CI-Lauf vollständig. Ergebnis: Lauf-Link, Tests bestanden/gesamt. **Fehler nicht selbst beheben**, nur melden (Datei, Zeile, Meldung). Nicht zusammenführen. Vorbild WW-0039 (fertig/). |
| Eingaben | `claude/project-thread-e4wcma` @ fac613b7; Liste in PR 212 (WW-0044); Wunsch des Wiederwert-Strangs 6.12. 16:50 UTC. |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG: als Nächstes nehmen** |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Wiederwert-Strang lädt bei Grün hoch |
| Ergebnis | Geliefert 2026-12-06 17:47 UTC: Wegwerf-Zweig claude/zugang2-ww-0045 (7ca513bd, Elternteil genau fac613b7 = e4wcma-Kopf mit WW-0040/41/42/44; WW-0043 noch nicht übernommen; nur scripts/aktive_apps.txt). Lauf https://github.com/nielspiter/Neue-App/actions/runs/47679221037/job/146176274978: „App bauen (Wiederwert)“ grün, Executed 315 tests, 0 failures (darin WiederwertTests 55, WiederwertUmfangTests 14). Keine Fehler. |

Angelegt von Zugang 1 am 6.12.2026 16:55 UTC. Ergebnis zusätzlich als kurzer Doku-PR nach cznay1 (nur diese Paketdatei).

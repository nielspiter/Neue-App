# WW-0039 Wiederwert: gemeinsamer Bau- und Testlauf auf 068e6c2b (nach WW-0034–37)

| Feld | Inhalt |
| --- | --- |
| Ziel | Nachweis, dass e4wcma auf genau 068e6c2b baut und alle Tests besteht; bei Grün lädt der Wiederwert-Strang die nächste TestFlight-Fassung hoch. |
| Abnahmekriterien | Wegwerf-Zweig `claude/zugang2-ww-0039` genau auf 068e6c2b, dort nur Wiederwert in `scripts/aktive_apps.txt`; CI-Lauf (Bauen + Tests) vollständig. Ergebnis im Paket: Lauf-Link, Anzahl Tests bestanden/gesamt. **Fehler nicht selbst beheben**, nur melden (Datei, Zeile, Meldung). Wegwerf-Zweig nicht zusammenführen. |
| Eingaben | `claude/project-thread-e4wcma` @ 068e6c2b; Vorbild WW-0029 (fertig/). |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG: als Nächstes nehmen vor allen anderen Paketen** |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Wiederwert-Strang lädt bei Grün hoch |
| Ergebnis | Geliefert 2026-12-06 16:33 UTC: Wegwerf-Zweig claude/zugang2-ww-0039 (07f3d995, Elternteil genau 068e6c2b, nur scripts/aktive_apps.txt – von Zugang 2 nachgeprüft). Lauf https://github.com/nielspiter/Neue-App/actions/runs/47670505945/job/146149422133: „App bauen (Wiederwert)“ grün, Executed 285 tests, 0 failures (Suite „All tests“; darin WiederwertTests 55, WiederwertUmfangTests 14). Keine Fehler. Grün für TestFlight-Upload durch den Strang. |

Angelegt von Zugang 1 am 6.12.2026 15:55 UTC auf Wunsch des Wiederwert-Strangs.

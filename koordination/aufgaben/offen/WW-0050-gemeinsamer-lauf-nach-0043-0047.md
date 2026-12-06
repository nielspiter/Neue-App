# WW-0050 Wiederwert: gemeinsamer Bau- und Testlauf nach WW-0043 und WW-0047

| Feld | Inhalt |
| --- | --- |
| Ziel | Nachweis, dass der e4wcma-Kopf nach Übernahme von WW-0043 und WW-0047 baut und alle Tests besteht; bei Grün lädt der Wiederwert-Strang die nächste TestFlight-Fassung hoch. |
| Abnahmekriterien | Erst nehmen, wenn WW-0043 und WW-0047 in `fertig/` liegen (bzw. ihre PRs in e4wcma zusammengeführt sind). Wegwerf-Zweig `claude/zugang2-ww-0050` genau auf dem dann aktuellen e4wcma-Kopf (Stand im Ergebnis nennen), dort nur Wiederwert in `scripts/aktive_apps.txt`; CI-Lauf vollständig. Ergebnis: Lauf-Link, Tests bestanden/gesamt. **Fehler nicht selbst beheben**, nur melden (Datei, Zeile, Meldung). Nicht zusammenführen. |
| Eingaben | `claude/project-thread-e4wcma` (zuletzt e464de09); Vorbild WW-0045 (fertig/). |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | WW-0043, WW-0047 |
| Bearbeiter und Prüfer | Zugang 2; Ergebnis prüft der Wiederwert-Strang |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 18:51 UTC auf Wunsch des Wiederwert-Strangs. Danach Vorrang vor anderen Paketen.

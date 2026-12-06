# WW-0025 Wiederwert: gemeinsamer Bau- und Testlauf auf e6484fce (nach WW-0022–24)

| Feld | Inhalt |
| --- | --- |
| Ziel | Nachweis, dass e4wcma auf genau e6484fce baut und alle Tests besteht, mit WW-0022 bis WW-0024 zusammen (PR 158 und 166 hatten Konflikte in BuyerRepliesCard und SurfaceStackRow, beide Seiten behalten). |
| Abnahmekriterien | Wegwerf-Zweig `claude/zugang2-ww-0025` genau auf e6484fce, dort nur Wiederwert in `aktive_apps.txt` eintragen; CI-Lauf (Bauen + Tests) vollständig. Ergebnis im Paket: Lauf-Link, Anzahl Tests bestanden/gesamt. **Fehler nicht selbst beheben**, nur melden (Datei, Zeile, Meldung). Wegwerf-Zweig danach nicht zusammenführen. |
| Eingaben | `claude/project-thread-e4wcma` @ e6484fce; Vorbild WW-0010 (fertig/). |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG: als Nächstes nehmen vor allen anderen Paketen** |
| Bearbeiter und Prüfer | Zugang 2 (Opus, selbst); Ergebnis prüft der Wiederwert-Strang |
| Ergebnis | GRÜN. Wegwerf-Zweig claude/zugang2-ww-0025 (8933c9ae) = genau e6484fce + nur scripts/aktive_apps.txt (GainPlate → Wiederwert), nicht zusammengeführt, kein PR. Lauf https://github.com/nielspiter/Neue-App/actions/runs/47651886764 – „App bauen (Wiederwert)“ grün (Job 146090002213): 233 von 233 Tests bestanden, 0 Fehler (Log: „Executed 233 tests, with 0 failures“; zusätzlich ein Teilblock „Executed 55 tests, with 0 failures“). Übersetzungen und Proxy grün. Keine Fehler zu melden. |

Angelegt von Zugang 1 am 6.12.2026 12:31 UTC auf Wunsch des Wiederwert-Strangs. Ergebnis zusätzlich als kurzer Doku-PR nach cznay1 (nur diese Paketdatei).

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab (kennt den Ab-Werk-Wert), kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.


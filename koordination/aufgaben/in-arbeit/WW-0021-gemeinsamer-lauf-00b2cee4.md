# WW-0021 Wiederwert: gemeinsamer Bau- und Testlauf auf 00b2cee4 (TestFlight-Stand)

| Feld | Inhalt |
| --- | --- |
| Ziel | Nachweis, dass e4wcma auf genau 00b2cee4 baut und alle Tests besteht, mit WW-0014 bis WW-0019 und hebc7k zusammen (bisher nur einzeln geprüft); TestFlight läuft schon auf diesem Stand. |
| Abnahmekriterien | Wegwerf-Zweig `claude/zugang2-ww-0021` genau auf 00b2cee4, dort nur Wiederwert in `aktive_apps.txt` eintragen; CI-Lauf (Bauen + Tests) vollständig. Ergebnis im Paket: Lauf-Link, Anzahl Tests bestanden/gesamt. **Fehler nicht selbst beheben**, nur melden (Datei, Zeile, Meldung). Wegwerf-Zweig danach nicht zusammenführen. |
| Eingaben | `claude/project-thread-e4wcma` @ 00b2cee4; Vorbild WW-0010 (fertig/). |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG: als Nächstes nehmen vor allen anderen Paketen** |
| Bearbeiter und Prüfer | Zugang 2 (Opus, selbst); Ergebnis prüft der Wiederwert-Strang |
| Ergebnis | GRÜN. Wegwerf-Zweig `claude/zugang2-ww-0021` (Commit ed062e9a, Eltern genau 00b2cee4, nur `scripts/aktive_apps.txt`: GainPlate → Wiederwert; nicht zusammenführen). Lauf: https://github.com/nielspiter/Neue-App/actions/runs/47642319543 – Job „App bauen (Wiederwert)“: https://github.com/nielspiter/Neue-App/actions/runs/47642319543/job/146059718844 success, „Executed 225 tests, with 0 failures“ (225/225; zusätzlich Teillauf 55/55), „** TEST SUCCEEDED **“. Apps finden, Übersetzungen und Proxy, Vorrang GainPlate abwarten: success; Kern-Tests und Fotos anstoßen übersprungen. Keine Fehler. Ergebnis steht direkt in dieser Paketdatei auf cznay1 (ein eigener Doku-PR wäre leer). |

Angelegt von Zugang 1 am 6.12.2026 11:04 UTC auf Wunsch des Wiederwert-Strangs. Ergebnis zusätzlich als kurzer Doku-PR nach cznay1 (nur diese Paketdatei).

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab (kennt den Ab-Werk-Wert), kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.


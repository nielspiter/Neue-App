# WW-0020 Wiederwert: gemeinsamer Bau- und Testlauf auf ee4eab3c (vor Build 120)

| Feld | Inhalt |
| --- | --- |
| Ziel | Nachweis, dass e4wcma auf genau ee4eab3c baut und alle Tests besteht, nachdem PR 128 und PR 132 beide `ItemResultView` geändert haben (bisher nur einzeln geprüft). |
| Abnahmekriterien | Wegwerf-Zweig `claude/zugang2-ww-0020` genau auf ee4eab3c, dort nur Wiederwert in `aktive_apps.txt` eintragen; CI-Lauf (Bauen + Tests) vollständig. Ergebnis im Paket: Lauf-Link, Anzahl Tests bestanden/gesamt. **Fehler nicht selbst beheben**, nur melden (Datei, Zeile, Meldung). Wegwerf-Zweig danach nicht zusammenführen. |
| Eingaben | `claude/project-thread-e4wcma` @ ee4eab3c; Vorbild WW-0010 (fertig/). |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG: als Nächstes nehmen, höchste Priorität vor allen anderen Paketen** |
| Bearbeiter und Prüfer | Zugang 2 (Opus, selbst); Ergebnis prüft der Wiederwert-Strang |
| Ergebnis | GRÜN. Wegwerf-Zweig `claude/zugang2-ww-0020` (Commit 6e267b84, Eltern genau ee4eab3c, nur `scripts/aktive_apps.txt`: GainPlate → Wiederwert; nicht zusammenführen). Lauf: https://github.com/nielspiter/Neue-App/actions/runs/47638129176 – Job „App bauen (Wiederwert)“: https://github.com/nielspiter/Neue-App/actions/runs/47638129176/job/146047921827 success, „Executed 214 tests, with 0 failures“ (214/214; zusätzlich ein Teillauf 55/55), „** TEST SUCCEEDED **“. Apps finden, Übersetzungen und Proxy, Vorrang GainPlate abwarten: success; Kern-Tests und Fotos anstoßen übersprungen. Keine Fehler. Ergebnis steht direkt in dieser Paketdatei auf cznay1 (ein eigener Doku-PR wäre leer). |

Angelegt von Zugang 1 am 6.12.2026 09:39 UTC auf Wunsch des Wiederwert-Strangs. Ergebnis zusätzlich als kurzer Doku-PR nach cznay1 (nur diese Paketdatei).

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab (kennt den Ab-Werk-Wert), kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.

Ergebnis (Zugang 1 nachgetragen 11:03 UTC): grün, 214 Tests, 0 Fehler, Lauf https://github.com/nielspiter/Neue-App/actions/runs/47638129176/job/146047921827

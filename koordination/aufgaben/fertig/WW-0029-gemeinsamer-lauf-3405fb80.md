# WW-0029 Wiederwert: gemeinsamer Bau- und Testlauf auf 3405fb80 (nach WW-0026–28)

| Feld | Inhalt |
| --- | --- |
| Ziel | Nachweis, dass e4wcma auf genau 3405fb80 baut und alle Tests besteht, mit WW-0026 bis WW-0028 zusammen; bei Grün lädt der Wiederwert-Strang die nächste TestFlight-Fassung hoch. |
| Abnahmekriterien | Wegwerf-Zweig `claude/zugang2-ww-0029` genau auf 3405fb80, dort nur Wiederwert in `aktive_apps.txt` eintragen; CI-Lauf (Bauen + Tests) vollständig. Ergebnis im Paket: Lauf-Link, Anzahl Tests bestanden/gesamt. **Fehler nicht selbst beheben**, nur melden (Datei, Zeile, Meldung). Wegwerf-Zweig danach nicht zusammenführen. |
| Eingaben | `claude/project-thread-e4wcma` @ 3405fb80; Vorbild WW-0010 (fertig/). |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG: als Nächstes nehmen vor allen anderen Paketen** |
| Bearbeiter und Prüfer | Zugang 2 (selbst, Opus); Ergebnis prüft der Wiederwert-Strang |
| Ergebnis | Grün. Wegwerf-Zweig claude/zugang2-ww-0029 (518a8ec1 = genau 3405fb80 + nur aktive_apps.txt: GainPlate → Wiederwert), nicht zusammenführen. „App bauen (Wiederwert)“ grün: 258 von 258 Tests bestanden, 0 Fehler (dazu 55 Kern-Tests im selben Lauf grün). Lauf: https://github.com/nielspiter/Neue-App/actions/runs/47655456604/job/146104958709 . Keine Fehler zu melden. Hinweis: 3405fb80 enthält PR 170 (WW-0028) im Stand af6e53df, also ohne den Nachtrag PR 181 (ein Satz in bargain.disclaimer.new). |

Angelegt von Zugang 1 am 6.12.2026 13:22 UTC auf Wunsch des Wiederwert-Strangs. Ergebnis zusätzlich als kurzer Doku-PR nach cznay1 (nur diese Paketdatei).

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab (kennt den Ab-Werk-Wert), kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.


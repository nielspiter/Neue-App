# DA-0022 Habgut: Sammelzweig einmal übersetzen und testen

| Feld | Inhalt |
| --- | --- |
| Ziel | Der Sammelzweig `claude/zugang2-habgut-nah` ist einmal vollständig übersetzt und alle Habgut-Tests sind gelaufen (bisher nie, weil Habgut in `aktive_apps.txt` pausiert ist; Lehre LEHREN Abschnitt 6, 6.12.). |
| Abnahmekriterien | Eigener Zweig von `claude/zugang2-habgut-nah`, darauf nur für diesen Lauf Habgut in `aktive_apps.txt` aufnehmen (dieser Zweig wird NICHT zusammengeführt); CI-Lauf mit Bau und Tests; Fehler in einem zweiten Zweig beheben und als PR in den Sammelzweig; Ergebnis: Lauf-Link, Anzahl Tests, gefundene Fehler. |
| Eingaben | `claude/zugang2-habgut-nah`, `.github/workflows/ci.yml` und `aktive_apps.txt` (nur auf dem Wegwerf-Zweig ändern). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 07:27 UTC |
| Ergebnis | Lauf https://github.com/nielspiter/Neue-App/actions/runs/47616451441 (Job „App bauen (Habgut)“ success, Commit 0994d600): Executed 45 tests, 0 failures. Im Log nur Core-Data-„error:“-Zeilen mit „Recovery attempt … was successful“ (Simulator-Rauschen). Wegwerf-Zweig `claude/zugang2-da-0022-lauf` (NICHT zusammenführen, kann gelöscht werden). Kein Fehler, daher kein Fix-PR. 1 von 2 Mac-Läufen. |

Angelegt von Zugang 1 am 6.12.2026 06:08 UTC. Mac-Läufe sparsam: höchstens 2 Läufe für dieses Paket (GitHub erlaubt 5 Macs gleichzeitig).

Abgenommen von Zugang 1 (Koordinator) am 2026-12-06T15:29Z: CI-Lauf geprüft, Zustand success. Nichts zusammenzuführen (Wegwerf-Zweig bleibt liegen, wird nicht zusammengeführt).

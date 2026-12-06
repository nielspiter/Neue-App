# DA-0021 Zutatenklar: Sammelzweig einmal übersetzen und testen

| Feld | Inhalt |
| --- | --- |
| Ziel | Der Sammelzweig `claude/zugang2-zutatenklar-nah` ist einmal vollständig übersetzt und alle Zutatenklar-Tests sind gelaufen (bisher nie, weil Zutatenklar in `aktive_apps.txt` pausiert ist; Lehre LEHREN Abschnitt 6, 6.12.). |
| Abnahmekriterien | Eigener Zweig von `claude/zugang2-zutatenklar-nah`, darauf nur für diesen Lauf Zutatenklar in `aktive_apps.txt` aufnehmen (dieser Zweig wird NICHT zusammengeführt); CI-Lauf mit Bau und Tests; Fehler in einem zweiten Zweig beheben und als PR in den Sammelzweig; Ergebnis: Lauf-Link, Anzahl Tests, gefundene Fehler. |
| Eingaben | `claude/zugang2-zutatenklar-nah`, `.github/workflows/ci.yml` und `aktive_apps.txt` (nur auf dem Wegwerf-Zweig ändern). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 06:08 UTC |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 06:08 UTC. Mac-Läufe sparsam: höchstens 2 Läufe für dieses Paket (GitHub erlaubt 5 Macs gleichzeitig).

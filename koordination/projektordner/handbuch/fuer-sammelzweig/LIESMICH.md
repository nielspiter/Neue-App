# Angeglichene Dateien für den Sammelzweig `claude/project-thread-hebc7k`

Stand 4.12.2026. Grundlage: Sammelzweig @ `ba12e584`. Anlass: Schlussprüfung durch Zugang 2
(`docs/abstimmung/pruefung-handbuch-2026-12-04.md` auf `cznay1`, Abschnitt 1 Nr. 1, 2, 5, 6; Vorschlag (a)).
Nicht selbst hochgeladen: Pushes auf den Sammelzweig lehnt die Sperre ab. Einmischen macht der Zusammenführer.

Ziel-Pfade: `CLAUDE.md` und `docs/NEUE_APP_HINZUFUEGEN.md` (je 1:1 ersetzen; nur Text, mit `[skip ci]` schicken).

## CLAUDE.md

- `t4magn` ersetzt durch den Sammelzweig `hebc7k` (Standard-Zweig seit 4.12.2026 17:57 UTC).
- Neuer Absatz: Regelwerke liegen auf `cznay1`, nur lesen mit `git show`, gleichnamige Dateien hier sind älter.
- Verweise auf `docs/ERSTER_TAG.md`, `docs/BAUHANDBUCH.md`, `docs/UEBERGABE.md`; Handbuch-Regel und Absatz „Zweiter Zugang“
  wie auf `cznay1`.

## docs/NEUE_APP_HINZUFUEGEN.md

- Kopf: zuerst `ERSTER_TAG.md` und Handbuch lesen (auf `cznay1`).
- Basis `hebc7k` statt `t4magn`, `fetch` und `merge --no-edit` statt `git pull --rebase`, Kern „ohne Ausnahme“ nicht
  ändern (wie auf `cznay1`).
- Checkliste 3: Hinweis, dass die Vorlage Restlos noch `theme.font` nutzt und nach dem Kopieren auf
  `theme.system = .premium` und `textRole` umzustellen ist; Abo-Kennungen nur Jahr und Monat.
- Checkliste 5: Fallen bei Mac-Läufen. Checkliste 6: zwei Abos statt drei. Checkliste 7: TestFlight von selbst,
  höchstens einmal am Tag je App, Einreichen nur mit Ja.
- „Regeln“: `textRole` statt `theme.font(...)`. Steckbrief: zwei statt drei Abo-Kennungen.
- Kern-Abschnitte (Bausteine, `freeScans`, Rettungsweg, Premium) unverändert in der neueren Fassung des Sammelzweigs.

## Noch offen auf dem Sammelzweig

- `docs/EINRICHTUNG.md` nennt dort noch drei Abos mit Wochenabo und 3 Tage Test; angeglichen nur auf `cznay1`.
- Vorlage `Apps/Restlos` selbst ist nicht umgestellt (Kern-nahe App-Arbeit, nicht Teil dieses Auftrags).

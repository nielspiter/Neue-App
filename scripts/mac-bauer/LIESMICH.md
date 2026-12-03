# Mac-Bauer

Baut und testet unsere Zweige auf Niels' MacBook, wenn es an ist, und setzt am Commit den Status `mac-bau`.
Kein GitHub-Runner, kein privates Repo nötig: Der Mac holt nur selbst ab (git fetch), und zwar nur
`nielspiter/Neue-App` und nur die Zweige aus `ZWEIGE` in `mac-bauer.sh`.

- Einrichten (auf dem Mac, kein sudo): `scripts/mac-bauer/einrichten.sh`. Der Schlüssel wird abgefragt und kommt in den Schlüsselbund
  (Dienst `neue-app-mac-bauer`). Schlüssel: fein eingeschränkt, nur Repo Neue-App, „Commit statuses: Read and write“, „Contents: Read“.
- Abbau mit einem Befehl: `scripts/mac-bauer/entfernen.sh`.
- Verlauf: `~/Claude/mac-bauer/verlauf.txt`, Protokolle `~/Claude/mac-bauer/logs/` (7 Tage).
- Schalter in der CI: Repo-Variable `MAC_BAUER=an` + „[mac]“ in der Commit-Nachricht überspringt die GitHub-Mac-Jobs.
  Ohne Status `mac-bau` binnen 10 Min: CI per „Run workflow“ starten.
- Pflicht bleibt: vor jedem TestFlight-Stand und vor dem Einreichen ein grüner GitHub-Lauf (Xcode 26). Der Mac hat Xcode 27.
- Voraussetzungen: Xcode mit iOS-Simulator, XcodeGen unter `~/Claude/bin/xcodegen`, Ruhezustand am Netzteil aus.

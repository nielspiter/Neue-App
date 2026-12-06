# GainPlate: UI-Rundgang vorbereiten (GP-0014)

Stand 6.12.2026, Zugang 2. Nur Doku: kein Lauf, keine Workflow-Datei im Repo geändert, kein Code geändert.
Ergänzt `D150-ui-rundgang.md` (dort steht, warum es ohne neue Workflow-Datei nicht geht).

## 1. Welche UI-Tests es gibt

Alles steht in einer Datei: `Apps/GainPlate/UITests/NewSurfaceTourUITests.swift`. Alle Tests starten die App mit
`-newSurface YES -seedDemo YES -shotStage 2` auf Deutsch (Zeilen 27–35).

Drei Tests prüfen wirklich etwas:

| Test | Stelle | Was er prüft |
| --- | --- | --- |
| `testReiterVorhanden` | `NewSurfaceTourUITests.swift:55` | Die Menüleiste hat die Reiter „Heute“, „Fortschritt“, „Profil“ und keinen Reiter „Tagebuch“. |
| `testEintragenBlattHatFuenfWege` | `NewSurfaceTourUITests.swift:64` | Der Mittelknopf („Essen fotografieren“ oder „Foto“) öffnet das Blatt „Eintragen“; darin gibt es alle sechs Wege: Foto, Strichcode, Suchen, Gespeichert, Training, Gewicht. (Der Name sagt „Fünf“, geprüft werden sechs; der Name bleibt absichtlich.) |
| `testProfilMeineAngaben` | `NewSurfaceTourUITests.swift:79` | Im Reiter „Profil“ gibt es die Zeile „Meine Angaben“, und ein Tipp darauf öffnet die Seite mit diesem Titel. |

Fünf Tests sind übersprungen (`XCTSkip`, sie zählen als „übersprungen“, nicht als Fehler):

| Test | Stelle | Wartet auf |
| --- | --- | --- |
| `testFotoKameraOeffnet` | `NewSurfaceTourUITests.swift:92` | Testweg für die Kamera im Simulator (`-qaPhoto`) |
| `testStrichcodeNummerEintragen` | `NewSurfaceTourUITests.swift:96` | Kennung am Feld „Strichcode-Nummer“ und Testweg ohne Netz |
| `testSuchenFindetDeutschenTreffer` | `NewSurfaceTourUITests.swift:100` | Pakete P9/P10 (deutsche Datenbank, neues Suchen-Blatt) |
| `testTestSchalterImProfil` | `NewSurfaceTourUITests.swift:104` | Kennung am Schalter „Neue Oberfläche (Test)“ |
| `testGewichtEintragenUndFortschritt` | `NewSurfaceTourUITests.swift:108` | Kennungen im Gewichts-Blatt und stabile Beispieldaten |

Erwartetes Ergebnis eines Laufs: 8 Tests, 3 bestanden, 5 übersprungen, 0 Fehler (Schätzung nach Dateistand).

## 2. Wie `project.yml` und das Schema den Rundgang einrichten

Aus `Apps/GainPlate/project.yml`:

- Ziel `GainPlateUITests` (Typ `bundle.ui-testing`, iOS, Quellen nur `UITests`), hängt vom Ziel `GainPlate` ab;
  `TEST_TARGET_NAME: GainPlate`, `GENERATE_INFOPLIST_FILE: YES`.
- Eigenes Schema `GainPlateUITests`: baut `GainPlate` und `GainPlateUITests`; Test-Teil nur `GainPlateUITests`.
- Das Schema `GainPlate` (das die normale CI testet) enthält das UI-Ziel bewusst nicht. Der Rundgang läuft also nie
  mit, und die Testdatei wird in der CI bisher nicht einmal übersetzt: der erste Lauf kann Übersetzungsfehler zeigen.
- Das Xcode-Projekt entsteht erst durch `xcodegen generate`.

Befehl (im Ordner `Apps/GainPlate`):

```
xcodegen generate
SIM=$(../../scripts/pick_simulator.sh)
xcodebuild test -project GainPlate.xcodeproj -scheme GainPlateUITests \
  -destination "id=$SIM" -derivedDataPath build/dd -resultBundlePath build/ui.xcresult \
  CODE_SIGNING_ALLOWED=NO
```

Auf Niels' Mac geht dasselbe: einmal `brew install xcodegen`, dann die Befehle oben, oder in Xcode das Schema
`GainPlateUITests` wählen und Cmd+U drücken.

## 3. Entwurf der Workflow-Datei (noch nicht im Repo)

Gedacht als `.github/workflows/ui-rundgang.yml`; Zugang 1 legt sie an, wenn er will (Zugang 2 darf `.github/` nicht ändern).
Nach dem Muster von `screenshots.yml`: Start nur von Hand, ein neuer Lauf auf demselben Zweig bricht den alten ab,
ein Mac-Job, das Ergebnis liegt als Download am Lauf. Nichts wird ins Repo geschrieben.

```yaml
# Entwurf (GP-0014): UI-Rundgang von GainPlate (Schema GainPlateUITests) in einem Lauf, ohne Mac im Haus.
# Start nur von Hand ("Run workflow") oder per API. Läuft nicht bei Push. Schreibt nichts ins Repo.
name: UI-Rundgang

on:
  workflow_dispatch:
    inputs:
      app:
        description: "Welche App (Ordner unter Apps/)"
        required: false
        default: "GainPlate"

concurrency:
  group: ui-rundgang-${{ github.ref }}
  cancel-in-progress: true

permissions:
  contents: read

jobs:
  rundgang:
    name: UI-Rundgang (${{ inputs.app }})
    runs-on: macos-26
    timeout-minutes: 60
    steps:
      - uses: actions/checkout@v4
      - run: brew install xcodegen
      - name: Projekt erzeugen
        working-directory: Apps/${{ inputs.app }}
        run: xcodegen generate
      - name: UI-Tests im Simulator
        working-directory: Apps/${{ inputs.app }}
        run: |
          SIM=$(../../scripts/pick_simulator.sh)
          xcrun simctl boot "$SIM" || true
          set -o pipefail
          xcodebuild test -project ${{ inputs.app }}.xcodeproj -scheme ${{ inputs.app }}UITests \
            -destination "id=$SIM" -derivedDataPath "$RUNNER_TEMP/dd" \
            -resultBundlePath "$RUNNER_TEMP/ui.xcresult" \
            CODE_SIGNING_ALLOWED=NO 2>&1 | tee "$RUNNER_TEMP/ui.log" | tail -n 120
      - name: Kurzfazit
        if: always()
        run: |
          grep -E "Executed [0-9]+ tests?" "$RUNNER_TEMP/ui.log" | tail -n 3 || true
          grep -E "error:|failed" "$RUNNER_TEMP/ui.log" | head -n 40 || true
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          if-no-files-found: ignore
          name: ui-rundgang-${{ inputs.app }}
          path: |
            ${{ runner.temp }}/ui.xcresult
            ${{ runner.temp }}/ui.log
          retention-days: 7
```

Hinweise zum Entwurf:
- Das Schema heißt `<App>UITests`; das gilt bisher nur für GainPlate, darum steht `app` auf GainPlate.
- Kein Warten auf „Vorrang“ (`warte_auf_vorrang.sh`) wie bei `screenshots.yml`: bei GainPlate nicht nötig. Läuft der Rundgang
  auf einem anderen Zweig als `claude/project-thread-rszyxa` neben anderen Mac-Läufen, kann es dort Schlangen geben.
- Weder KI-Schlüssel noch Geheimnisse nötig (der Rundgang spricht mit keinem Netz; die App startet mit Beispieldaten).

## 4. So löst Zugang 1 ihn aus, und was es kostet

Schritte:
1. Workflow-Datei aus Abschnitt 3 als `.github/workflows/ui-rundgang.yml` auf dem gewünschten Zweig anlegen und pushen
   (GitHub zeigt „Run workflow“ nur für Dateien, die auf dem Standardzweig liegen; auf anderen Zweigen geht der
   Start per API, siehe Schritt 2, sobald die Datei auf dem Zweig liegt: gegebenenfalls zuerst die Datei auf den
   Standardzweig bringen).
2. Starten, entweder:
   - GitHub, Reiter „Actions“, „UI-Rundgang“, „Run workflow“, Zweig wählen, grüner Knopf; oder
   - `gh workflow run ui-rundgang.yml --ref claude/project-thread-rszyxa -f app=GainPlate`
3. Lauf finden: `gh run list --workflow ui-rundgang.yml --limit 1`, dann `gh run watch <id>` oder
   `gh run view <id> --log` und nach `Executed` suchen.
4. Erwartet: „Executed 8 tests, with 5 tests skipped … 0 failures“ (Schätzung). Bei Fehlern: `ui.log` im Download
   `ui-rundgang-GainPlate` lesen; häufigster erster Fehler wäre ein Übersetzungsfehler in der bisher nie gebauten Testdatei.
5. Alternative einmal auf Niels' Mac: Abschnitt 2 (Xcode, Schema `GainPlateUITests`, Cmd+U).

Kosten in CI-Zeit (Schätzung, nicht gemessen; Grundlage: die Kommentare in `ci.yml`/`screenshots.yml` nennen „Bau 4–9 Min“):

| Teil | Dauer (Schätzung) |
| --- | --- |
| Warten auf einen Mac | 0–15 Min (nicht abgerechnet; nach 15 Min bricht GitHub ab, dann einfach neu starten) |
| `brew install xcodegen` und `xcodegen generate` | 1–2 Min |
| Bau von App und Test-Ziel | 4–9 Min |
| Simulator starten und 3 echte + 5 übersprungene Tests | 3–6 Min |
| Gesamt auf dem Mac | etwa 8–17 Min, gerechnet etwa 12 Min |

Hinweis: Mac-Minuten zählen bei GitHub je nach Tarif mehrfach (bei privaten Repos ein Vielfaches der Linux-Minuten;
genauer Faktor steht in den GitHub-Einstellungen unter „Billing“, hier nicht geprüft). Ein Lauf kostet damit ungefähr
so viel wie ein normaler GainPlate-Bau in der CI, also deutlich weniger als ein voller Fotolauf (30–45 Min).

## 5. Offene Punkte

- Die Testdatei ist in der CI noch nie übersetzt worden; der erste Lauf kann deshalb zuerst Code-Fehler zeigen.
- Die fünf übersprungenen Tests bringen keine Prüfung, bevor die Kennungen/Testwege aus der Tabelle da sind.
- Die Tests suchen deutsche Beschriftungen aus `Resources/de.lproj/Localizable.strings`: ändert sich ein Text, muss die Datei mit.

# D150: UI-Rundgang GainPlate (Schema `GainPlateUITests`) einmal laufen lassen

Stand 5.12.2026, Zugang 2 (Zweig `claude/zugang2-gainplate-D150`). Nur vorbereitet: kein Lauf, keine CI-Änderung.

## Was schon da ist

- Testdatei `Apps/GainPlate/UITests/NewSurfaceTourUITests.swift`: drei echte Prüfungen (Reiter Heute/Fortschritt/Profil,
  Blatt „Eintragen“ mit sechs Wegen, Profil → „Meine Angaben“), fünf Schritte als `XCTSkip` („wartet auf …“).
- `Apps/GainPlate/project.yml`: Ziel `GainPlateUITests` (`bundle.ui-testing`, Ordner `UITests`) und eigenes Schema
  `GainPlateUITests`. Das Schema `GainPlate` (CI-Prüfung) enthält es bewusst nicht.
- Bundle-Kennung: ohne eigene Angabe aus `bundleIdPrefix` → `com.nielspiter.GainPlateUITests` (reicht für den Simulator).

## Am Code geprüft (5.12.)

Alle Beschriftungen, die der Test sucht, stehen so in `Resources/de.lproj/Localizable.strings` und werden benutzt:
„Heute“ (`tab.today`), „Fortschritt“ (`tab.progress`), „Profil“ (`ns.tab.profile`), „Essen fotografieren“/„Foto“
(`scan.title`/`scan.short`), „Eintragen“ (`np45.sheet.title`), die sechs Wege `np45.choice.*`
(Foto, Strichcode, Suchen, Gespeichert, Training, Gewicht; `NewEntryChoice.titleKey`), „Meine Angaben“
(`np13.row.angaben`, auch Seitentitel in `NewPersonalDataView`). Start mit `-newSurface YES -seedDemo YES -shotStage 2`
wie die Fotoläufe n11–n31.

## Warum es ohne CI-Änderung nicht geht

- `ci.yml` testet nur das Schema `<App>` (also `GainPlate`), nicht `GainPlateUITests`. Die Testdatei wird darum in der
  CI bisher **nie übersetzt**; Fehler zeigen sich erst beim ersten Lauf.
- `screenshots.yml` baut nur die App (`xcodebuild build -scheme GainPlate`) und macht Fotos über `scripts/screenshots.sh`,
  keine Tests.
- `hauptablauf.yml` hängt `qa/UIAblauf` an, braucht den KI-Schlüssel, startet nur vom Test-Zweig `3eas0q` und nimmt die
  App aus dem Sammelzweig `hebc7k`, nicht aus `rszyxa`.

## Vorschlag an Zugang 1: neuer Ablauf `.github/workflows/ui-rundgang.yml` (nur von Hand)

Ändert keinen bestehenden Ablauf, kostet nur Mac-Minuten beim Start von Hand, kein KI-Schlüssel nötig.

```yaml
# UI-Rundgang einer App (eigenes Schema <App>UITests), nur von Hand. Ergebnis als Artefakt (xcresult + Protokoll).
name: UI-Rundgang

on:
  workflow_dispatch:
    inputs:
      app:
        description: "App-Ordner unter Apps/"
        default: GainPlate

concurrency:
  group: ui-rundgang-${{ github.ref }}
  cancel-in-progress: true

jobs:
  rundgang:
    runs-on: macos-26
    timeout-minutes: 45
    steps:
      - uses: actions/checkout@v4
      - run: brew install xcodegen
      - name: Projekt erzeugen
        working-directory: Apps/${{ inputs.app }}
        run: xcodegen generate
      - name: UI-Rundgang
        working-directory: Apps/${{ inputs.app }}
        run: |
          SIM=$(../../scripts/pick_simulator.sh)
          set -o pipefail
          xcodebuild test -project ${{ inputs.app }}.xcodeproj -scheme ${{ inputs.app }}UITests \
            -destination "id=$SIM" -derivedDataPath "$RUNNER_TEMP/dd" \
            -resultBundlePath "$RUNNER_TEMP/rundgang.xcresult" \
            CODE_SIGNING_ALLOWED=NO 2>&1 | tee "$RUNNER_TEMP/rundgang.log" | grep -E "Test Case|error:|\*\* TEST"
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: ui-rundgang-${{ inputs.app }}
          path: |
            ${{ runner.temp }}/rundgang.xcresult
            ${{ runner.temp }}/rundgang.log
          retention-days: 7
```

Start danach: `gh workflow run ui-rundgang.yml --ref claude/project-thread-rszyxa -f app=GainPlate`, Ergebnis mit
`gh run view <id> --log` (Zeilen „Test Case … passed/failed/skipped“). Erwartung: 3 bestanden, 5 übersprungen.

Hinweise:
- Ob `macos-26` mit dem Vorrang-Job (`warte_auf_vorrang.sh`) abgestimmt werden muss, entscheidet Zugang 1; für einen
  einmaligen Lauf von Hand ist es nicht nötig.
- Kleinere Alternative ohne neue Datei: in `ci.yml` nach „Bauen und testen“ ein Schritt nur für GainPlate mit
  `-scheme GainPlateUITests` und `continue-on-error: true`. Nicht empfohlen: verlängert jeden CI-Lauf um einige Minuten.
- Nach grünem Lauf: D150 abhaken, Abschnitt „UI-Rundgang: Ziel fehlt noch“ in `PRUEFLISTE.md` auf den Stand bringen
  (Ziel steht inzwischen in `project.yml`, ohne eigene `PRODUCT_BUNDLE_IDENTIFIER`).

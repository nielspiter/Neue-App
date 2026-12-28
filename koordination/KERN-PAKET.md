# Kern-Paket 1 in eine App übernehmen (28.12.2026)

> **Noch nicht übernehmen**, bis hier „freigegeben“ steht: Kern-Tests (Lauf 52277748630) und unabhängige Prüfung stehen aus (28.12., 11:00 UTC).

**Zweig** `claude/pruef-kern-paket1`, **Commit** `e192a9dbcde3c51c50b347997dbdcf55f5aea83c`
**Grundlage** `870de4ef400432dcd8a17221da86944d56ae6c23` (Sammelzweig)

**Erst übernehmen, wenn die Kern-Tests im Lauf 52277748630 grün sind und der Prüfer das Paket freigegeben hat.** Der Lauf steht auf d90a389136ed00ac85dbe236bc57976ccc75e125; der Ordner `Packages/PhotoCore` ist dort derselbe wie im Paket (Baum 22f39cb613c2c6eb5a2c1dd793a5ba1affd7f20f).

## Übernehmen

Im eigenen Arbeitsbaum der App, ohne offene Änderungen:

```
git fetch --no-tags origin claude/pruef-kern-paket1
git rev-parse 870de4ef400432dcd8a17221da86944d56ae6c23^{commit} e192a9dbcde3c51c50b347997dbdcf55f5aea83c^{commit}
git diff --binary 870de4ef400432dcd8a17221da86944d56ae6c23 e192a9dbcde3c51c50b347997dbdcf55f5aea83c -- Packages/PhotoCore | git apply --3way --index
git diff --name-only --diff-filter=U
```

Die zweite Zeile muss beide Kennungen ausgeben, sonst fehlen die Commits im Klon. Die letzte Zeile nennt offene Konflikte; ist sie leer, geht es direkt weiter:

```
grep -rnE '^(<<<<<<<|=======|>>>>>>>)' Packages/PhotoCore/Sources Packages/PhotoCore/Tests
python3 scripts/check_strings.py
git commit -m "Kern-Paket 1 übernommen (e192a9dbcde3c51c50b347997dbdcf55f5aea83c) [skip ci]"
```

- **Kein `git merge`:** Der gemeinsame Klon ist gekürzt, git findet keine gemeinsame Grundlage.
- **Kein `cherry-pick` der ganzen Reihe:** Sie enthält zwei fremde Commits samt Rücknahme (siehe unten), und Konflikte kämen mehrfach.
- **Nie die ganze Kern-Fassung kopieren:** Fast jede App hat eigene Kern-Änderungen, die dabei verloren gingen.

## Konflikte

Vorab für alle 54 App-Zweige durchgerechnet (Stand 28.12.): 45 ohne Konflikt, 9 mit.

| App | Datei | Lösung |
|---|---|---|
| Briefklar, MedizinWissen, Rotstift | `Redaction.swift`, `ResultCache.swift` | Paketfassung nehmen. Die App hat dort nur frühere Commits des Pakets. |
| Pendelplan | `ResultCache.swift` | Paketfassung nehmen, gleicher Grund |
| Menüwahl | `PendingScan.swift`, `ScanFlow.swift` | In `PendingScan.swift` Paketfassung. In `ScanFlow.swift` von Hand beide Felder behalten, `userDescription` vor `capturedAt`; die Datei hat eigene Änderungen. |
| GainPlate | `CaptureView.swift` | Von Hand, siehe Falle |
| Grünteller | `CaptureView.swift`, `ScanFlow.swift` | Von Hand: `focusSquare` der App und `capturedAt`, `userDescription` des Pakets behalten |
| Zeilenweise | `CaptureView.swift` | Von Hand: „Drehen“ der App und die Aufnahmezeit behalten |
| Formwerk | `Safety.swift`, `HelpResourcesTests.swift`, `Localizable.strings` in acht Sprachen | Formwerk hat eigene Hilfe-Nummern. Paketfassung nehmen (geprüfte Nummern), doppelte Schlüssel entfernen, dann Nutzung und Tests der App nachziehen. |

Paketfassung nehmen, nur für Dateien, bei denen es oben steht:

```
git checkout --theirs -- Packages/PhotoCore/Sources/PhotoCore/Capture/Redaction.swift Packages/PhotoCore/Sources/PhotoCore/AI/ResultCache.swift
git add Packages/PhotoCore
```

**Falle, die git nicht meldet (GainPlate, Grünteller, Zeilenweise):** Neben den Konflikten bleiben eigene Aufrufe ohne Aufnahmezeit stehen, das baut nicht. Suchen mit:

```
grep -nE '(^|[^.a-zA-Z])(finish|add)\(' Packages/PhotoCore/Sources/PhotoCore/Capture/CaptureView.swift | grep -v date
```

- Foto aus der Mediathek: `add(image, date: ImagePrep.captureDate(data: data))`
- Foto aus der Kamera: `add(image, depth: depth, date: date)`, mit `let date = CoreClock.now` beim Auslösen wie im Paket
- Abschluss: `finish(shots, depth: depths.first ?? nil, date: dates.first ?? nil)`
- Wird ein Foto entfernt, auch den Eintrag in `dates` entfernen.

## App-Tests anpassen

- **Rotstift**, `SchwaerzungTests.testKnownGapsBelowEmptyFields`: „Lindenweg 12“ unter „Anschrift“ wird jetzt schwarz. `XCTExpectFailure` um diese eine Zeile entfernen, die Prüfung bleibt.
- **Briefklar**, `NachpruefungKernTests.testLetterheadBarsLeaveDeadlinesReadable`: „Datum: 20.11.2026“ neben der Versichertennummer bleibt jetzt lesbar. In der zweiten Erwartung `"Datum: 20.11.2026"` streichen und `Redaction.rects(..., year: 2026)` angeben, sonst hängt der Test am Kalenderjahr. Kommentar darüber anpassen.
- MedizinWissen: Die zwei Wortlisten der Schwärzung gerechnet, keine Änderung nötig.

## Was jede App selbst ergänzt

1. **Datenschutzseite, acht Sprachen (jede App mit KI-Auswertung):** Antworten der KI liegen bis zu 14 Tage auf dem iPhone, nicht in der Geräte-Sicherung, und werden beim Zurücknehmen der Zustimmung gelöscht.
2. **Apps mit Schwärzung:**
   - „Anschrift“ und die Wörter der anderen Sprachen in die eigenen Feldwörter aufnehmen, wenn Adressen vorkommen. Die Vorgabe des Kerns enthält sie nicht. Briefklar hat sie bisher nicht.
   - Im KI-Rezept: Schwarze Balken sind gewollt; Verdecktes ist nie falsch, fehlend oder verdächtig.
   - Am Foto: Ein falsch liegender Balken lässt sich wegtippen. Die Rückfrage davor (`confirmRemoval`) ist ab Werk aus.
3. **Aufnahmezeit:** `result.capturedAt` nur als änderbaren Vorschlag zeigen. Ohne Zeitzone im Foto gilt die des iPhones, und Bildschirmfotos nennen ihre eigene Zeit. `nil` heißt: keine Angabe oder Zukunft. Wer Ergebnisse selbst sichert, gibt sie bei `PendingScan.restored(..., capturedAt:)` mit.
4. **Notiz:** Sicherheitsangaben in `result.userDescription` (Allergie, Schwangerschaft) prüft die App selbst.
5. **Preise:** Eigene Behelfe für Spannen durch `Money.range` ersetzen und in acht Sprachen ansehen.
6. **Hilfe-Nummern:** Vor der Einreichung an den Originalseiten nachsehen; belegt sind sie nur über Suchauszüge.

## Nicht im Paket, einzeln übernehmen

Beides sind keine Kern-Dateien. Für alle 54 Zweige gerechnet: kein Konflikt.

- `git cherry-pick 41a6a9c07784b4f87d5a54464196a9620f6bf9fe`: `scripts/check_strings.py` überspringt Ordner ohne App. 14 Zweige haben es schon.
- `git cherry-pick c9bbd5ca49a7079cba3223d93be3e58485fc5a8a`: Der Proxy antwortet auch auf Niederländisch und Polnisch. 12 Zweige haben es schon. Wirksam wird es erst, wenn der Proxy zentral veröffentlicht wird; eine App braucht den Commit dafür nicht.
- Die Querformat-Kamera (d2bebb49e, fd3e1f734) ist bewusst nicht dabei.

# Mac-Werkstatt für GainPlate (D313, Paket GP-0167)

Zweck: Ein GainPlate-Paket zuerst am Mac bauen und die betroffenen Bildschirme im Simulator ansehen, bevor die CI läuft.
Bei Wiederwert dauert das 33 s statt etwa 9 Minuten CI. Die CI bleibt die Pflichtprüfung vor dem Zusammenführen und ist
der Ausweg, wenn der Mac aus ist. Wer den Mac bedient: der Zugang mit Mac-Werkstatt (Remote Control), nicht der Inhaber.

Alle Befehle laufen in `Apps/GainPlate` auf dem Zweig des Pakets (Stand: aktueller Kopf von `claude/project-thread-rszyxa`
eingemischt).

## 1. Projekt erzeugen

```bash
brew install xcodegen            # nur beim ersten Mal
xcodegen generate                # erzeugt GainPlate.xcodeproj (nicht ins Repo)
SIM=$(../../scripts/pick_simulator.sh)   # Kennung eines iPhone-Simulators, wie in der CI
```

## 2. Bauen und alle Tests (wie der CI-Job „App bauen (GainPlate)“)

```bash
set -o pipefail
xcodebuild test -project GainPlate.xcodeproj -scheme GainPlate \
  -destination "id=$SIM" -derivedDataPath /tmp/dd-GainPlate \
  CODE_SIGNING_ALLOWED=NO | tail -n 120
```

Das Schema `GainPlate` baut App, Widget-Teil und `GainPlateTests`. Die Uhr (`GainPlateWatch`) und die
Oberflächentests (`GainPlateUITests`) sind eigene Schemas und nicht Teil dieses Laufs.

Schneller beim Nachbessern: nur die Tests des Pakets und die Prüftests über alle Dateien.

```bash
xcodebuild test -project GainPlate.xcodeproj -scheme GainPlate -destination "id=$SIM" \
  -derivedDataPath /tmp/dd-GainPlate CODE_SIGNING_ALLOWED=NO \
  -only-testing:GainPlateTests/Z2Gp0106UniformityTests \
  -only-testing:GainPlateTests/<Testklasse des Pakets>
```

Prüftests über alle Dateien, die vor jedem PR grün sein müssen:

| Regel | Was sie prüft |
| --- | --- |
| D237 (`Z2Gp0067RawKeyGuardTests`) | Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel `surfaceStage2` roh lesen |
| D283 (`Z2Gp0086MotionTests`) | Bewegungen nur über `Z2Motion` |
| D276 (`Z2Gp0106UniformityTests`) | Z2*/New*-Dateien nehmen Farben, Abstände, Radien und Schriftgrößen aus `SurfaceStyle` |
| GP-0169 (`Z2Gp0169LocalOnlyGuardTests`) | keine iCloud-Berechtigung, nichts verlässt das Gerät außer der Foto-Auswertung |

Der Volltest sagt am Ende die Zahl der Tests. Diese Zahl gehört in die Meldung an den GainPlate-Strang. In der CI ist
die Ausgabe auf 120 Zeilen gekürzt, am Mac ist der Name eines roten Tests vollständig zu sehen
(`grep -E "error:|failed"` auf die volle Ausgabe).

## 3. Bildschirme im Simulator ansehen

App einmal bauen und auf den Simulator legen (gleicher `derivedDataPath` wie oben):

```bash
xcrun simctl boot "$SIM" 2>/dev/null; open -a Simulator
APP=$(find /tmp/dd-GainPlate/Build/Products -name GainPlate.app -path '*iphonesimulator*' | head -1)
xcrun simctl install "$SIM" "$APP"
```

Starten mit Startargumenten (Bundle-Kennung `com.nielspiter.gainplate`):

```bash
# Stufe 2, neue Oberfläche, Beispieldaten, ohne Fragebogen
xcrun simctl launch --terminate-running-process "$SIM" com.nielspiter.gainplate \
  -shotStage 2 -seedDemo YES -newSurface YES -surfaceStage2 YES
# Vergleich Stufe 1: gleiche Zeile ohne -surfaceStage2 YES
# Schutzfall (keine Restzahlen, keine Serie): zusätzlich -seedED YES
# Dunkel: xcrun simctl ui "$SIM" appearance dark   (zurück: light)
```

Häufige Startargumente (wirken nur zusammen mit `-shotStage`, ab Werk ohne Wirkung):

| Argument | Zeigt |
| --- | --- |
| `-startTab progress` / `-startTab profile` | Fortschritt / Profil statt Heute |
| `-shotEntryChoice YES` | Plus-Blatt (Foto, Strichcode, Suche, Gespeichert) |
| `-shotScan YES` | Foto-Ablauf direkt geöffnet (ohne Bezahl- und Tagesgrenzen-Abfrage) |
| `-shotPending YES` | fertige Beispiel-Auswertung (`DemoMeal.json` mit `demo-scan.jpg`) als Karte auf Heute, ohne Netz |
| `-shotSearch YES`, `-shotBarcode YES` | Suche, Strichcode (mit `-shotEntryChoice YES`) |
| `-shotEmpty YES` | leere Zustände (erster Start ohne Einträge) |
| `-shotErrorState offline\|photo\|barcode` | Fehlerkarten |
| `-shotPhotoPrivacy YES` | Seite vor dem ersten Fortschrittsfoto |
| `-shotWeekReview YES` | Wochenrückblick an jedem Tag |
| `-UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityXXXL` | größte Schrift |

Die vollständige Liste mit fertigen Zeilen je Bildschirm steht in `screenshots.txt`: Name und Startargumente je Zeile,
die Zeilen lassen sich wörtlich hinter `xcrun simctl launch … com.nielspiter.gainplate` setzen.

Testfotos für die Foto-Auswertung liegen in `Resources/DemoPhotos` (`demo-scan.jpg`, `demo-oats.jpg`,
`demo-chicken.jpg`, Lizenzen in `LIZENZEN.md`). Ohne Netz und ohne KI-Aufruf geht nur die Beispiel-Auswertung über
`-shotPending YES`; eine echte Auswertung braucht den Proxy. Andere Fotos
nie ins Repo legen; Bildpaare bleiben privat (`qa/privat/GainPlate-<n>.enc`, je Teil höchstens ~75 MB Fotos).

## 4. Fotos wie die CI, nur lokal

```bash
SHOT_FILTER="privat-s2-heute-" ../../scripts/screenshots.sh GainPlate /tmp/fotos-GainPlate
```

`SHOT_FILTER` nimmt Namensanfänge aus `screenshots.txt` (durch Komma getrennt). Ergebnisse nicht einchecken.

## 5. Ablauf je Paket

1. Zweig auf aktuellen `rszyxa`-Kopf bringen, Schritt 1 und 2 laufen lassen.
2. Betroffene Bildschirme nach Schritt 3 hell und dunkel, Stufe 1 und Stufe 2, bei Zahlen auch im Schutzfall ansehen.
3. Erst wenn alles grün ist: pushen und PR öffnen. Höchstens ein GainPlate-PR gleichzeitig in der CI (Wiederwert hat
   Vorrang), den doppelten Push-Lauf abbrechen.
4. Melden erst, wenn der CI-Job „App bauen (GainPlate)“ grün ist. Ein grüner Mac-Lauf ersetzt die CI nicht.

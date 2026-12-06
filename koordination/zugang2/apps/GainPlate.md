# GainPlate (Essen und Kalorien)

Sammelzweig: `claude/project-thread-rszyxa` (GainPlate-Strang führt zusammen). Aufträge: Kürzel GP. Aufgabenliste der App: `Apps/GainPlate/AUFGABEN.md` (nur der Strang ändert sie).

## Eigene Regeln
- Neue Oberfläche „Stufe 2“ nur über `SurfaceStyle.isStage2(defaults:)` prüfen (mit `NewSurface.isOn`), nie den Schlüssel roh lesen (Test D237).
- Schutzfall (Essstörungs-Schutz): keine Zielwerte, wo die App sie ausblendet (`ProtectionGate`). Abnehmen/Definieren bleiben aus.
- „ca.“ höchstens einmal je Bildschirm. Kern, Bezahlseite, `Estimate.swift` nicht ändern.
- Leistungstest der Heute-Seite: Grenze 100 ms (seit 6.12.); bei einmaligem Ausreißer nur den Lauf neu starten.

## Stand (6.12.2026, 14:05 UTC)
- Zuletzt fertig (alle CI grün, beim Strang zur Übernahme): Haptik (PR 172), Gewichtsfeld (171), Wochenstreifen (175), Such-Chips (176), Strichcode-Karte (177), weiche Bewegung (178), Gleichstand-Test (179), Ziele als Karten (180).
- Offen bei Zugang 1: Frage, ob Tagesziele im Schutzfall Zahlen zeigen sollen.
- Nicht nehmbar (warten auf andere): GP-0043, -0068, -0072, -0073.

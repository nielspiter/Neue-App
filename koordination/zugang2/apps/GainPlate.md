# GainPlate (Essen und Kalorien)

Sammelzweig: `claude/project-thread-rszyxa` (GainPlate-Strang führt zusammen). Aufträge: Kürzel GP. Aufgabenliste der App: `Apps/GainPlate/AUFGABEN.md` (nur der Strang ändert sie).

## Zwischenziel „Cal AI zu 100 %“ (Entscheidung Niels 6.12.2026, bestätigt 2026-12-06 16:45 UTC, gilt vor älteren Stufe-2-Regeln)
1. **Funktionen:** GainPlate bekommt alle Funktionen von Cal AI. Ausgenommen ist nur, was eine zentrale Speicherung braucht
   (Konto/Anmelden, Empfehlungscode, Freunde einladen). Grundlage: `Apps/GainPlate/docs/calai-test-2026-12-06.md` (78 % am 6.12.),
   Pakete GP-0114 bis GP-0121.
2. **Aussehen:** Der Stil bleibt wie bei Cal AI (Stufe 1, nahe Fassung). Erlaubt sind nur leichte Änderungen: Anordnung der
   Knöpfe, Form von Knöpfen und Diagrammen, Abläufe leicht verbessert, insgesamt höchstens ein bisschen besser, nie anders.
   Eigene Farbwelt (Papier, Tiefgrün, Petrol/Ocker/Oliv), eckige Formen statt Kapseln und „Teller“ statt Ring entfallen.
   Aus Stufe 2 bleiben nur kleine Verbesserungen: Lesbarkeit und Kontrast, gerundete Zahlen, Haptik, ruhige Bewegung, Anordnung.
   Alle Funktionen, die hinter Stufe 2 gebaut sind, bleiben.
3. **Grenzen bleiben:** keine Bilder, Logos, Symbole oder Texte von Cal AI; eigener Name, eigenes App-Symbol, eigene Texte.
4. **Danach:** Ist 1 und 2 erreicht, ist das Zwischenziel geschafft. Erst dann wird über Zusatzfunktionen (2–3 dazu, ggf. etwas
   weg) entschieden. Neue Pakete, die das Aussehen weiter von Cal AI entfernen, gibt es bis dahin nicht.
5. **Wer baut:** bis Mi 9.12. 11:00 Wien Zugang 2 (Konto 1 im Sparmodus), danach überwiegend Zugang 1.

## Eigene Regeln
- Neue Oberfläche „Stufe 2“ nur über `SurfaceStyle.isStage2(defaults:)` prüfen (mit `NewSurface.isOn`), nie den Schlüssel roh lesen (Test D237).
- Schutzfall (Essstörungs-Schutz): keine Zielwerte, wo die App sie ausblendet (`ProtectionGate`). Definieren bleibt aus. Abnehmen wird eingeschaltet (Regel Niels 6.12., Paket GP-0115).
- „ca.“ höchstens einmal je Bildschirm. Kern, Bezahlseite, `Estimate.swift` nicht ändern.
- Leistungstest der Heute-Seite: Grenze 100 ms (seit 6.12.); bei einmaligem Ausreißer nur den Lauf neu starten.

## Stand (6.12.2026, 14:05 UTC)
- Zuletzt fertig (alle CI grün, beim Strang zur Übernahme): Haptik (PR 172), Gewichtsfeld (171), Wochenstreifen (175), Such-Chips (176), Strichcode-Karte (177), weiche Bewegung (178), Gleichstand-Test (179), Ziele als Karten (180).
- Offen bei Zugang 1: Frage, ob Tagesziele im Schutzfall Zahlen zeigen sollen.
- Nicht nehmbar (warten auf andere): GP-0043, -0068, -0072, -0073.

- Erkenntnis 2026-12-07 00:30 UTC: Z2Gp0132ProfileTests (PDF-Bericht) war vor 12 Uhr UTC rot, weil Mahlzeiten auf „heute 12 Uhr“ mit `now = Date()` gerechnet wurden. Reparatur PR 281 (fester Zeitpunkt 20 Uhr). Tests nie mit „heute + feste Uhrzeit“ gegen die echte Uhrzeit rechnen.
- 2026-12-07 00:17 UTC: PR 281 (Bericht-Test uhrzeitfest) beide Läufe grün, Executed 1991 tests, 1 skipped, 0 failures. Bitte vor PR 277/279 zusammenführen; danach 277 neu laufen lassen.

- 7.12.2026 ca. 02:00 UTC: Konkurrenz-Vergleich geliefert, PR 288 (Apps/GainPlate/docs/konkurrenz-vergleich.md; SOLL.md unverändert). Cal AI (Marktführer), MacroFactor, Yazio, MyFitnessPal; 47 Videos (1,89 Mio. Tokens), 3 266 Bewertungen. GainPlate 96 % von 24 Merkmalen (nur Code), Cal AI 50 %. Schwächen Cal AI: ungenau (10/14 Videos, NIH −345 kcal), Abo-Ärger (71), Fragebogen dann Abo-Pflicht (54). 8 Vorschläge; Entscheidungen Niels: Probe-Foto vor dem Test, Tageswertung/Gesundheitswert weglassen? (SOLL.md „kein Tagesscore“), D20 deutsche Grundwerte. Grafik-Seite als Artifact (Datenschutz-Sätze vor Veröffentlichung korrigiert: kein „nur auf dem iPhone“).

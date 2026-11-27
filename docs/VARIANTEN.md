# Varianten: Jede App ist ein eigenes Produkt

Der Kern liefert für jeden großen Baustein mehrere gleichwertige Ausführungen. Jede App wählt eine
eigene Kombination, passend zu ihrem Thema. Alle Ausführungen sind gleich gut bedienbar; es gibt keine
"schlechtere" Variante. Eingestellt wird alles in `Sources/Recipe.swift` der App über `Theme` und
`LayoutVariants`.

Wichtig: Varianten allein reichen nicht. Jede App braucht zusätzlich **eigene Ansichten** für Ergebnis,
Start und Fortschritt und einen **eigenen echten Nutzen** (Apple-Regel 4.3). Die Varianten sorgen dafür,
dass auch die gemeinsamen Teile (Fragebogen, Kamera, Bezahlseite, Menü) zum Thema der App passen.

## Was man einstellen kann

| Baustein | Einstellung | Möglichkeiten |
|---|---|---|
| Menüleiste | `layout.shell` | `.dock` Leiste mit großem Mittelknopf · `.floating` schwebende Pille, Kamera rechts · `.classic` klassische Leiste, beschrifteter Kamera-Knopf darüber |
| Fragebogen: Fortschritt | `layout.onboardingProgress` | `.bar` Balken · `.segments` Abschnitte · `.counter` "2 von 7" |
| Fragebogen: Antworten | `layout.onboardingOptions` | `.rows` Zeilen · `.tiles` Kacheln in zwei Spalten |
| Fragebogen: Ausrichtung | `layout.onboardingCentered` | linksbündig · mittig |
| Einstieg | `layout.entry` | `.planThenPaywall` Fragen → Plan → Bezahlseite · `.planThenMain` Fragen → Plan → App (Bezahlseite erst nach den Gratis-Analysen) · `.straightToScan` kurze Begrüßung → sofort erstes Foto |
| Bezahlseite | `layout.paywall` | `.timeline` Liste + Test-Zeitleiste · `.comparison` Tabelle Gratis/Premium · `.spotlight` farbiger Kopf, Kacheln, Abos nebeneinander |
| Analyse-Moment | `layout.discovery` | `.beam` Scan-Strahl · `.rings` kreisender Ring · `.checklist` Liste zum Abhaken |
| Kamerarahmen | `layout.captureFrame` | `.corners` · `.rounded` · `.portrait` (hochkant) · `.none` |
| Fahrplan | `layout.roadmap` | `.timeline` Paketverfolgung · `.cards` nummerierte Karten · `.stepper` Punkte-Leiste mit großem aktuellen Schritt |
| Karten | `surface` | `.filled` · `.outlined` · `.elevated` |
| Knöpfe | `buttonShape`, `buttonFill` | `.capsule` / `.rounded` / `.block` · `.gradient` / `.solid` |
| Hintergrund | `backdrop` | `.grouped` · `.tinted` · `.plain` |
| Schrift | `fontDesign`, `headingWeight` | `.rounded` / `.serif` / `.default` · `.semibold` / `.bold` / `.heavy` |
| Formen | `cornerRadius`, `scanSymbol` | frei wählbar |

Dazu kommen pro App: Farben, App-Symbol, Texte, Reihenfolge und Art der Fragen, Zusatzfotos
(`ScanFlowConfig.extraShots`), Abzeichen, Erinnerungen.

## Feste Zuteilung (damit keine zwei Apps gleich aussehen)

Jede App nimmt genau ihre Zeile. Wer abweichen will, tauscht nur gegen eine Kombination, die noch keine
andere App hat, und trägt die Änderung hier ein.

| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| GainPlate (Zunehmen) | dock | bar | rows | links | planThenPaywall | timeline | beam | corners | timeline | filled | capsule, gradient | grouped | rounded, bold |
| Restlos (Reste-Rezepte) | floating | segments | tiles | links | planThenMain | comparison | checklist | rounded | cards | outlined | rounded, solid | tinted | serif, bold |
| Wiederwert (Kleidung verkaufen) | classic | counter | rows | mittig | straightToScan | spotlight | rings | portrait | stepper | elevated | block, solid | plain | default, heavy |
| Physique (Körper-Analyse) | floating | bar | tiles | mittig | planThenPaywall | spotlight | rings | portrait | timeline | filled | rounded, gradient | plain | default, heavy |
| Korrektur-Helfer | classic | segments | rows | links | straightToScan | comparison | checklist | portrait | cards | outlined | rounded, solid | grouped | serif, semibold |
| Behördenbrief-Erklärer | dock | counter | rows | links | straightToScan | timeline | checklist | portrait | stepper | outlined | block, solid | plain | default, semibold |
| Sammelkarten-Wert | floating | counter | tiles | mittig | straightToScan | spotlight | beam | portrait | cards | elevated | capsule, gradient | tinted | rounded, heavy |
| Haustier-Gesundheit | dock | segments | tiles | mittig | planThenMain | comparison | rings | rounded | timeline | filled | capsule, solid | tinted | rounded, bold |
| Handwerker-Kosten | classic | bar | rows | links | planThenMain | timeline | beam | corners | stepper | elevated | block, gradient | grouped | default, bold |
| Inserat-Generator | floating | segments | rows | mittig | straightToScan | comparison | beam | rounded | stepper | outlined | capsule, gradient | plain | serif, bold |

## Was jede App selbst gestalten muss

- **Ergebnis-Ansicht:** der Kern der App. Nicht die einer anderen App kopieren. Erst die wichtigste Zahl
  oder Aussage groß, dann Details, dann genau ein klarer nächster Schritt.
- **Start-Ansicht:** was heute bzw. als Nächstes zu tun ist. Aufbau passend zum Thema (Tagesziel,
  offene Verkäufe, offene Briefe, Sammlung ...).
- **Fortschritt/Verlauf:** eigene Kennzahlen und eigener Fahrplan-Inhalt.
- **Fragebogen-Inhalt:** nur Fragen, die das Ergebnis wirklich verbessern. Bei `.straightToScan`
  höchstens drei Seiten vor dem ersten Foto.
- **Bezahlseite:** Vorteile ehrlich. In der Vergleichs-Tabelle bekommt alles, was auch ohne Abo geht,
  `freeValue: "✓"` oder die Anzahl.

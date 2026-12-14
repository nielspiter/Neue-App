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
| Zustimmung vor dem ersten Foto | `layout.consent` | `.rows` Liste · `.cards` einzelne Karten · `.panel` eine Karte mit Trennlinien (ohne Angabe passend zur Bezahlseite) |
| Datenschutz-Satz an der Kamera | `layout.privacyLine` | `.belowShutter` unter dem Auslöser · `.belowTitle` oben unter dem Titel |
| Einstieg | `layout.entry` | `.planThenPaywall` Fragen → Plan → erstes Foto → Ergebnis, danach einmal die Bezahlseite (nie vor dem ersten Ergebnis) · `.planThenMain` Fragen → Plan → App (Bezahlseite erst nach den Gratis-Analysen) · `.straightToScan` kurze Begrüßung → sofort erstes Foto |
| Bezahlseite | `layout.paywall` | `.timeline` Liste + Test-Zeitleiste · `.comparison` Tabelle Gratis/Premium · `.spotlight` farbiger Kopf, Kacheln, Abos nebeneinander · `.calm` ruhig, ohne Farbverlauf, mit Abbuchungstag und „was gratis bleibt“ |
| Analyse-Moment | `layout.discovery` | `.beam` Scan-Strahl · `.rings` kreisender Ring · `.checklist` Liste zum Abhaken · `.calm` Foto, ein Satz, schmaler Balken |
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

**Neue App bekommt ihre Zeile (Regel ab 4.12.2026):** vor Schritt 5 (Bauen) des Handbuchs. Der App-Strang schlägt eine
Kombination vor, die sich von jeder vergebenen Zeile beider Tabellen (durchgestrichene ausgenommen) in mindestens 7 der
15 Einstellungen unterscheidet (Maßstab Welle 2; Knöpfe und Schrift zählen je zwei Einstellungen). Einstieg nie
`planThenPaywall` (Messlatte A1: erst ein echtes Gratis-Ergebnis). Eingetragen wird sie vom führenden Strang (ein
Schreiber, Handbuch A1); der zweite Zugang meldet seinen Vorschlag in `docs/abstimmung/an-ersten-zugang.md`. Noch ohne
Zeile: Fahrtenbuch (vorbereitet, Art N).

**Nachgeführt 8.12.2026 (Zugang 1):** Zeile GainPlate an `Theme.premium` + `Recipe.swift` (rszyxa) angeglichen; Abstand zu jeder vergebenen Zeile mindestens 7 von 15 (knappste: Haltungscheck, Handwerker-Kosten je 7).

**Alte Namen in der ersten Tabelle** (zugeordnet nach `Apps/<Name>/Sources/Recipe.swift`, deren Einstellungen der
Zeile entsprechen): Physique = Formwerk, Sammelkarten-Wert = Kartenwert, Haustier-Gesundheit = Pfotencheck,
Handwerker-Kosten = Handfest, Inserat-Generator = Verkaufsklar (seit 28.11. in Wiederwert aufgegangen, Zeile nicht
mehr vergeben).

| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| GainPlate (Zunehmen) | quiet | bar | rows | links | planThenMain (Plan, dann sofort erstes Foto) | calm | calm | corners | timeline | filled | rounded, solid | grouped | default, bold |
| Restlos (Reste-Rezepte) | floating | segments | tiles | links | planThenMain | comparison | checklist | rounded | cards | outlined | rounded, solid | tinted | serif, bold |
| Wiederwert (Verkaufen: Wert, Inserat, Angebot prüfen; Träger seit 28.11.) | dock | counter | rows | mittig | straightToScan | calm | calm | portrait | stepper | elevated | block, solid | plain | default, heavy |
| Physique (Körper-Analyse) | floating | bar | tiles | mittig | planThenMain (Plan, dann Fahrplan-Start) | spotlight | rings | portrait | timeline | filled | rounded, gradient | plain | default, heavy |
| Rotstift (Korrektur-Helfer) | classic | segments | rows | links | straightToScan | comparison | checklist | portrait | cards | outlined | rounded, solid | grouped | serif, semibold |
| Briefklar (Behördenbrief) | dock | counter | rows | links | straightToScan | timeline | checklist | portrait | stepper | outlined | block, solid | plain | default, semibold |
| Sammelkarten-Wert | floating | counter | tiles | mittig | straightToScan | spotlight | beam | portrait | cards | elevated | capsule, gradient | tinted | rounded, heavy |
| Haustier-Gesundheit | dock | segments | tiles | mittig | planThenMain | comparison | rings | rounded | timeline | filled | capsule, solid | tinted | rounded, bold |
| Handwerker-Kosten | classic | bar | rows | links | planThenMain | timeline | beam | corners | stepper | elevated | block, gradient | grouped | default, bold |
| Inserat-Generator | floating | segments | rows | mittig | straightToScan | comparison | beam | rounded | stepper | outlined | capsule, gradient | plain | serif, bold |

**Welle 2** (zugeteilt am 28.11.2026, jede Zeile unterscheidet sich von jeder anderen in mindestens 7 von 15 Einstellungen; Einstieg `planThenPaywall` ist für Welle 2 durch `planThenMain` ersetzt, weil die Messlatte (A1) ein echtes Gratis-Ergebnis vor der Bezahlseite verlangt):

| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Grünteller (Vegan-Coach) | dock | segments | rows | mittig | planThenMain | comparison | checklist | corners | cards | elevated | rounded, gradient | plain | rounded, bold |
| Menüwahl (Speisekarten-Coach) | classic | counter | tiles | links | straightToScan | timeline | beam | rounded | cards | filled | capsule, solid | plain | rounded, semibold |
| Wandklar (Schimmel & Bauschaden) | dock | bar | rows | links | straightToScan | comparison | beam | none | timeline | elevated | block, solid | plain | serif, heavy |
| Stilfaden (Outfit & Kleiderschrank) | dock | segments | rows | mittig | planThenMain | spotlight | rings | none | cards | elevated | capsule, solid | tinted | serif, semibold |
| Fundwert (Antiquitäten & Kunst) | classic | bar | tiles | links | straightToScan | spotlight | beam | corners | stepper | filled | rounded, solid | tinted | serif, heavy |
| Haarbild (Haaranalyse) | floating | bar | rows | mittig | planThenMain | timeline | rings | portrait | cards | elevated | rounded, gradient | grouped | serif, semibold |
| Bauchgefühl (Schwangerschaft & Essen) | dock | bar | tiles | mittig | straightToScan | timeline | checklist | rounded | timeline | outlined | rounded, gradient | tinted | rounded, semibold |
| Leichtraum (Ausmisten-Coach) | floating | segments | rows | mittig | planThenMain | spotlight | checklist | none | stepper | filled | block, solid | plain | rounded, bold |
| Haltungscheck (Übungs-Technik) | classic (seit 29.11., Urteil Runde 1: Leiste mit Wörtern, kein schwebender Knopf) | segments | tiles | links | planThenMain | spotlight | rings | corners | timeline | elevated | capsule, solid | grouped | default, bold |
| Ketoblick (Keto & Low-Carb) | dock | segments | rows | mittig | planThenMain | timeline | checklist | corners | stepper | filled | capsule, gradient | tinted | default, heavy |
| Spurenfrei (Allergie-Check) | floating | counter | rows | links | planThenMain (Code hat noch `planThenPaywall`; umstellen, sobald Spurenfrei wieder aufgenommen wird) | spotlight | checklist | none | timeline | filled | capsule, gradient | grouped | default, semibold |
| ~~Kaufradar (Schnäppchen-Käufer)~~ (seit 28.11. Bereich in Wiederwert, Zeile nicht mehr vergeben) | floating | bar | rows | mittig | straightToScan | spotlight | rings | corners | cards | outlined | rounded, solid | tinted | rounded, bold |
| Farbsaison (Farbtyp) | dock | bar | tiles | links | planThenMain | spotlight | checklist | rounded | stepper | outlined | capsule, gradient | plain | default, bold |
| Fangbuch (Angeln) | classic | counter | rows | mittig | planThenMain | comparison | rings | corners | timeline | outlined | block, gradient | grouped | default, semibold |
| Rasenrat (Rasen & Unkraut) | dock | counter | tiles | mittig | planThenMain | comparison | beam | portrait | cards | filled | block, solid | grouped | serif, heavy |
| Entdeckerfuchs (Kinder-Entdecker) | dock | bar | tiles | links | planThenMain | comparison | rings | rounded | cards | elevated | block, gradient | plain | rounded, heavy |
| Zutatenklar (Halal & Koscher) | classic | segments | tiles | links | planThenMain | timeline | checklist | none | stepper | elevated | rounded, gradient | plain | serif, semibold |
| Habgut (Hausrat-Inventar) | classic | bar | rows | mittig | planThenMain | timeline | checklist | portrait | cards | outlined | capsule, solid | plain | rounded, heavy |
| ~~Möbelwert (Vintage-Möbel)~~ (seit 28.11. Bereich in Fundwert, Zeile nicht mehr vergeben) | dock | counter | rows | links | planThenMain | timeline | beam | rounded | cards | outlined | rounded, gradient | tinted | serif, heavy |
| Lächelcheck (Zähne & Lächeln) | classic | segments | tiles | mittig | planThenMain | timeline | beam | corners | timeline | elevated | block, solid | tinted | rounded, heavy |
| Bibel & Glaube (Bibel, Lesepläne; keine Kamera, eigene 5er-Leiste) | classic | segments | rows | links | planThenMain | calm | calm | none | timeline | outlined | rounded, solid | plain | serif, semibold |
| Hausakte (Scanner & PDF, Ablage + Fristen; Schwester von Briefklar/Habgut, je ≥ 6 Punkte anders) | classic | counter | rows | links | straightToScan | calm | calm | portrait | stepper | filled | block, solid | grouped | serif, semibold |
| Mitklage (Sammelklagen & Fahrgastrechte; Fristen-Wache, Abstand zu Hausakte/Briefklar ≥ 8 Punkte) | quiet | segments | rows | mittig | straightToScan | timeline | calm | rounded | timeline | elevated | capsule, solid | grouped | default, semibold |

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

## Ergänzung Kern-Runde 2: Profil und Bezahlseite „Bühne“

- **Profil (Abo-Block)**: `LayoutVariants(profile: .list | .card | .banner)`. Ohne Angabe richtet es sich nach dem Hintergrund der App
  (`grouped` → Zeilen, `tinted` → Karte mit großer Zahl und Balken, `plain` → farbiges Band unter den App-Einstellungen).
  Eigene Wortlaute über `AppConfig(texts:)`: `settings.freeLeft`, `settings.getPremium`, `settings.freeLeft.card`,
  `settings.getPremium.card`, `settings.getPremium.banner`, `settings.freeLeft.banner`, `settings.privacy.title`, `settings.privacy.body`.
- **Bezahlseite `.spotlight`** sieht je App anders aus: Der Kopf folgt der Knopfform (`capsule` → farbige Fläche, `rounded` → rundes
  Zeichen mit Ringen, `block` → sachlicher Kopf linksbündig), Vorteile und Abos folgen der Menüleiste (`dock` → Kacheln und Abos
  nebeneinander, `floating` → Vorteile als Liste in einer Karte, `classic` → Abos untereinander).

**Zusammenlegung (Entscheidung des Inhabers, 28.11.2026, siehe `docs/EINREICHEN.md`):** Aus 30 werden 27 Apps.
Wiederwert nimmt das Inserat (aus Verkaufsklar) und die Angebots-Prüfung (aus Kaufradar) als Bereiche auf (Träger laut `docs/ZAHLUNGSBEREITSCHAFT.md`), Fundwert
nimmt Möbel (aus Möbelwert) als Bereich auf. Die Träger-Apps behalten ihre eigene Zeile; die Zeilen der
aufgegangenen Apps werden nicht neu vergeben.

Neu seit 28.11. abends: Analyse-Moment `.calm` (Foto, Satz, Balken) und Bezahlseite `.calm` (ohne Farbverlauf, mit Abbuchungstag und „was gratis bleibt“). Beide sind die ruhige Apple-Richtung; zuerst für Wiederwert gedacht, weitere Apps nur mit eigener Farbe, eigener Menüleiste und eigenem Einstieg kombinieren.

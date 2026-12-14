# Kartenwert – Umsetzung Grundstil „Grading-Etikett“ in SwiftUI

Stand 14.12.2026. Quelle: `kartenwert-entwuerfe.json` (Stil 1, Varianten mit `marke: "empfehlung"`), Bilder `bilder/<nr>-empfehlung.jpg`.
Ablauf und Funktionen bleiben wie gebaut (UEBERGABE „Gebaut“); es ändert sich nur Aussehen und Anordnung. Alle Werte zentral (Regel 17:00),
damit ein anderer Grundstil später nur diese Werte tauscht.

## Farben (hell / dunkel)

| Rolle | Hell | Dunkel | Verwendung |
|---|---|---|---|
| Hintergrund `bg` | #E6E9ED | #121418 | Bildschirmgrund (acrylgrau) |
| Etikett `card` | #FFFFFF | #1B1E24 | Etiketten, Listen, Beleg |
| Schrift `fg` | #111317 | #F2F3F5 | Text, Linien, Sucher-Feld-Fläche (hell: dunkles Feld, dunkel: helles Feld) |
| Nebentext `mute` | #50565F | #A3A9B3 | Quelle, Abrufzeit, Kleinschrift |
| Linie `line` | #111317 | #D9DCE1 | Rahmen 1,5 pt, Trennlinien 1 pt |
| Handlung `ac` | #C8102E | #FF4D5E | Sucher-Knopf, Hauptknopf, aktiver Reiter, Wertband-Füllung |
| Zweitfarbe `ac2` | #1E3A8A | #8FA8FF | Urteil „Ein paar Euro“, Links |
| Wertvoll `v1` | #E3A600 (Schrift darauf #111317) | #F0B400 (Schrift #111317) | nur Urteil-Stempel „Wertvoll“ und Karten-Platzhalter |
| Kleinkram `v3` | #7D848E (Schrift weiß) | #8C939D (Schrift #121418) | Urteil „Kleinkram“ |
| Hinweis `warn` | #8A5A00 | #F2C14E | „Preis gilt für die englische Fassung“ |

Kontrast: Schwarz auf Weiß 18:1, Weiß auf #C8102E 5,9:1, #111317 auf #E3A600 9,6:1. Kein Verlauf, kein weicher Schatten (`theme.buttonFill = .solid`).

## Schrift (Google Fonts, Lizenz SIL Open Font License 1.1)

- Titel und Zahlen: **Sofia Sans Extra Condensed** 800 (ExtraBold), Großbuchstaben, Sperrung +3 %.
- Text: **Sofia Sans** 400 / 500 / 700.
- Stufen: Zahl 36–42 pt · Titel 30 pt · Text 15–16 pt · Etikett-Kleinschrift 11–12 pt, 700, Großbuchstaben, Sperrung +8 %.
- Einbau: TTF-Dateien nach `Apps/Kartenwert/Resources/Fonts/` (mit `OFL.txt`), `project.yml` → `UIAppFonts`. Im Code `Font.custom("SofiaSansExtraCondensed-ExtraBold", size:, relativeTo: .largeTitle)`
  (dynamische Schriftgröße bleibt). Der Kern-`Theme` kennt nur `fontDesign`; deshalb ein app-eigenes `AppRecipe.style` (z. B. `struct KWStyle` mit `head(_:)`, `text(_:)`,
  Farben, `radius`, `line`) in `Recipe.swift` – Kern bleibt unverändert. Kern-Bildschirme (Bezahlseite, Fragebogen, Profil-Liste) laufen über `theme` mit `fontDesign: .default`.
- Lange Wörter (FR/DE/PL): Titel mit `minimumScaleFactor(0.8)` und zweizeilig erlaubt.

## Formen

- Eckenradius 3 pt überall (`theme.cornerRadius = 3`), Knöpfe ebenfalls 3 pt (`buttonShape: .block`), keine Kapseln.
- Linien: Rahmen 1,5 pt `line`, Trennlinien 1 pt, gestrichelt 1 pt für „Erkennst du an“ und Beleg. Aktiver Reiter: 3 pt Strich oben.
- Strichcode-Kante: 10 pt hohes Streifenmuster (2/1/3 pt Striche) unter dem Wert-Etikett, als `Canvas` gezeichnet.
- `surface: .outlined`, `backdrop: .plain` (eigener Grund `bg`), kein Schatten. `scanSymbol: "viewfinder"`.
- Eigene Symbole: Etikett, Ordner-Stapel, Sucher, Wertsäulen, Ecken prüfen (Pfade in `gen_stile.py` `IC`); bis dahin SF Symbols in `.light`/Strichstärke, nie in farbigen Kreisen.

## Welche Views wie umgestalten

| Datei | Heute | Neu |
|---|---|---|
| `Sources/Recipe.swift` | Petrol/Blau, `.rounded`, Radius 20, `.elevated`, `.capsule`, `.gradient`, `.tinted` | Farben oben, `fontDesign: .default`, `cornerRadius: 3`, `surface: .outlined`, `buttonShape: .block`, `buttonFill: .solid`, `backdrop: .plain`, `gold` = #E3A600; neu `AppRecipe.style` (Schriften, Linien, Strichcode) |
| `Views/StartView.swift` | Petrol-Kopf mit Verlauf, überlappende weiße Karte, Kamera-Kreis 112 pt, zwei Kapsel-Knöpfe, Kurzblick in drei Zellen | Kopf: Titel „KARTENWERT“ links, `KindToggle` rechts (eckig). Darunter **Wert-Etikett** (Kleinschrift „Sammlung · N Stück · N Ordner“, Spanne 40 pt, `ValueBand`, Strichcode-Kante) – ersetzt Kopf **und** Kurzblick. Dann **Sucher-Feld** (volle Breite, 186 pt, Fläche `fg`, vier Sucher-Ecken in `ac`, Kartenumriss gestrichelt, Titel „BESTIMMEN“) = Knopf `onScan(kind,false)`. Darunter Zeile: Umrandeter Knopf „Zustand schätzen“ + Gratis-Zähler als 5 Kästchen „Noch N von 5“. Dann „Zuletzt bestimmt“: 2 Zeilen mit Spanne und Urteil-Stempel (neu, aus `@Query` nach Datum) |
| `Views/RootView.swift` (Menüleiste) | `.dock` mit runder Kamera | bleibt `.dock`; falls `TabShell` es zulässt: Mittelknopf eckig (Radius 3), Wort „Bestimmen“, aktiver Reiter Strich oben. Sonst nur Farben/Schrift über `theme` (Kern nicht ändern) |
| `Views/PriceParts.swift` | `IdentityConfirmCard` mit `EditionRow`, `PriceBlock` mit großer Zahl | `IdentityConfirmCard`: Schrittleiste „1 Foto · 2 Ausgabe · 3 Wert“, jede Ausgabe als Etikett (Sprach-Kürzel im Kasten, Titel, Set/Nummer/Jahr, gestrichelt „Erkennst du an: …“ aus vorhandenen Varianten-Texten), Auswahl als Rahmen 3 pt `ac`, breiter Knopf „Diese Ausgabe nehmen“; weiter **kein Preis je Zeile**. `PriceBlock`: Spanne 42 pt + neues `ValueBand` (Spanne auf Skala 0 … nächste runde Obergrenze) + Quelle/Abrufzeit darunter; `BasisLabel` als Etikett-Kleinschrift |
| `Views/LeitbildParts.swift` | `VerdictBand` (Symbol im Kreis, getönte Fläche), `RarityMeter` (Verlauf + Kreis) | `VerdictBand` → **Urteil-Stempel**: Fläche in Urteilsfarbe, Wort in Titelschrift mit Doppelrahmen, −4° gedreht, Satz daneben, kein Symbol im Kreis. `RarityMeter` → 5 Felder (gefüllt `fg`), „häufig … sehr selten“ |
| `Views/CardResultView.swift` | Bild groß oben, Urteil-Band, Zeilen | Reihenfolge: Stempel → Bild klein (74×102) links neben Etikett (Name 30 pt, Set · Nummer · Jahr, Auflage/Variante, Zeile „Deutsch · ändern“, Seltenheit) → Wert-Etikett (`PriceBlock`) mit Zustand in drei Zellen (Ecken, Kanten, Fläche) → zwei Knöpfe nebeneinander „In die Sammlung“ (gefüllt) + „Echte Verkäufe“ (umrandet, `SoldItemsButton`). Gleich für `CoinResultView` (Land/Jahr/Zeichen statt Set) |
| `Views/BinderView.swift` | `valueHero`, `FolderGrid` mit `FolderTile` (Kacheln), Umschalter Liste/Raster | Kopf „SAMMLUNG“ + Umschalter „Liste · Seiten“. `valueHero` → Wert-Etikett wie Start (Spanne + `ValueBand` + „Schätzung ohne Gewähr“). `FolderGrid` → Zeilen statt Kacheln: Symbol, Name, „N Karten · Top: <wertvollstes Stück>“, rechts Spanne und **Fächer-Streifen** (9 Kästchen = Füllstand letzte Seite aus `FolderGrid.fill`). Raster (`BinderPage`) bleibt, Fächer eckig 3 pt |
| `Views/ValueView.swift` (`ProfileScreen`, Wert-Reiter) | `CoreSettingsLayout` mit Abo oben | Abo als **Beleg**: Kleinschrift „Dein Abo · kein Wochenabo“, Plan + Preis groß, gestrichelte Linie, „Nächste Abbuchung <Datum>“, „Gratis-Woche endet <Datum>“, Knöpfe „Kündigen“ und „Auf Monat wechseln“ (umrandet), Abreißkante unten. Nur möglich, soweit `CoreSettingsLayout` eigene Kopf-Ansicht erlaubt; sonst Farben/Formen über `theme`. Wert-Reiter: Verlauf als Wertband je Monat statt Linie |

Reihenfolge: (1) `Recipe.swift` Werte + Schriften einbinden, (2) `ValueBand`, Stempel, Fächer-Streifen als Bausteine in `LeitbildParts.swift`,
(3) Start, (4) Ergebnis + `PriceParts`, (5) Sammlung, (6) Profil. Danach Bildschirmfotos (`-startTab`) gegen `bilder/*-empfehlung.jpg` prüfen.

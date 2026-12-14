# Monatsrest – Bauvorlage Runde 2 „leicht und modern“ (SwiftUI)

Stand 14.12.2026 · Grundstil **Frühlicht** (Empfehlung, `bewertung.md`) · Quelle der Werte: `entwuerfe.json → stile[0].vars / .dark`.
Ersetzt `alt/theme-platz1.md` (Überweisungsträger). Alles bleibt zentral in `MRStyle` (`Sources/Views/MRStyle.swift`); die Ansichten
nehmen Werte nur von dort. Die drei anderen neuen Stile (Glashaus, Himbeerluft, Kobaltluft) ersetzen die fünf alten Fälle von `MRStil`.

## 1. Farben (Hex, hell / dunkel)

| Token (neu) | bisher | Hell | Dunkel | Einsatz |
|---|---|---|---|---|
| bg | bg | `#FFFFFF` | `#0E0F12` | Bildschirmgrund, Menüleiste |
| surf | card/tint | `#F4F5F7` | `#1A1C21` | wenige Flächen: Pille „pro Tag noch“, Suchfeld, Tasten, Umschalter, Bon-Hintergrund |
| ink | ink | `#15171C` | `#F2F3F5` | Text, große Zahlen, heutige Säule, Glas-Füllstrich |
| sub | sub | `#5F6470` | `#A3A8B2` | Nebentext, Abschnittsnamen |
| mute | – (neu) | `#9A9FA9` | `#6C717B` | dritte Textstufe (Topf hinter dem Namen, Achse, Hinweise) |
| hair | hair | `#E8EAEE` | `#26292F` | Trennlinien 1 pt |
| line | line | `#D5D8DE` | `#343841` | Umrisse 1–1,25 pt (Rahmen-Knopf, Glas, Zukunfts-Säule) |
| ac | ac | `#FF5A3C` | `#FF6E52` | Heute-Punkt, Cursor, „pro Tag noch“-Punkt (Mohn-Koralle) |
| over | warn | `#FF5A3C` | `#FF6E52` | „über Plan“ (Säulen, Tagessumme), knapper Topf, „bitte prüfen“, Kündigungsfrist |
| acsoft | tint | `#FFE7E1` | `#3A1E18` | nur Markierung auf dem Bon-Abbild (16 % ac) |
| btn / onbtn | ac / onac | `#15171C` / `#FFFFFF` | `#F2F3F5` / `#0E0F12` | Hauptknopf, ＋ in der Menüleiste |
| bar | – (neu) | `#CDD1D8` | `#3A3E47` | Säulen im Plan, Tagesbalken im Plan, Bon-Streifen Haushalt-Gegenstück |
| ok | ok | `#1F8A5B` | `#4CC08A` | nur Erfolgsmeldung nach Speichern (kein „sicher“ bei KI) |

Kontrast: ink auf bg 17,9:1; sub auf bg 5,9:1; mute auf bg 2,6:1 (nur Zusatztext ≥ 12,5 pt neben lesbarem Haupttext); Weiß auf btn 17,9:1;
Koralle nie als Fließtext unter 13 pt, nie als Knopf-Fläche. Hintergrund geprüft: `hintergrund-pruefung.md` (kein Beige).

## 2. Schriften (Google Fonts, als Datei einbetten; `project.yml → UIAppFonts` anpassen)

| Stufe | Familie | Schnitt | Größe (pt) | Einsatz |
|---|---|---|---|---|
| big | **Onest** | Light 300, Laufweite −4,5 % | 68 (Monat), 84 (Tippen), 44–52 (Fix, Bon, Töpfe) | Monatsrest, Betrag, Summen |
| title | Onest | Medium 500, −2 % | 28 (Seitentitel), 17 (Kopf in Vollbild) | „Buchungen“, „Töpfe“, „Fix“, „Dezember“ |
| section | Figtree | Medium 500 | 13 | „Monatsrest“, „Tag für Tag“, „Fix kommt noch“ – **keine Großbuchstaben mehr** |
| body | Figtree | Regular 400 / Medium 500 | 15 | Grundtext, Zeilen |
| note | Figtree | Regular 400 | 12,5–13 | Nebentext (`sub`/`mute`) |
| money | Onest | Regular 400, gleich breite Ziffern | 15 / 13 / 17–22 | alle Beträge in Zeilen |
| tab | Figtree | Medium 500 | 10,5 | Menüleiste |
| button | Figtree | Medium 500 | 16 | Knöpfe |

Dateien: `Onest-Light/Regular/Medium/SemiBold.ttf`, `Figtree-Regular/Medium/SemiBold.ttf`; Geologica, Reddit Sans, Reddit Mono entfernen.
`MRType`: `.field` und `.stamp` verlieren `isCapsField` (keine Großbuchstaben, keine Laufweite +10 %); `.big/.figure/.dayFigure` → Onest Light,
`.title/.section` → Medium statt ExtraBold; neue Stufe `.bigLight` nicht nötig. Dynamic Type wie bisher über `relativeTo`; große Zahl
`minimumScaleFactor(0.6)`, bei XXL `lineLimit(1)`.

## 3. Formen, Linien, Abstände, Schatten

- Radien: Flächen 20 pt (`r`), kleine Flächen/Tasten 12–14 pt (`rs`), Knöpfe und Pillen ganz rund (Kapsel), ＋ in der Leiste 14 pt.
  `RoundedRectangle(cornerRadius:style:.continuous)` überall; **0-pt-Ecken entfallen**.
- Linien: Trennlinie 1 pt `hair`; Umriss 1 pt `line` (Rahmen-Knopf, Profil-Rund-Knopf 38 pt), Glas 1,25 pt `line`; Plan-Linie 1 pt `sub` gestrichelt [2, 3];
  Heute-Strich in Gläsern 1 pt `ink` gestrichelt [2, 2,5]. **Keine 1,5-pt-Formularlinien, keine orangen Linien mehr.**
- Schatten: nur Hauptknopf über Inhalt und aktiver Teil des Umschalters: `0 1 2 rgba(17,20,28,.04)` + `0 6 20 rgba(17,20,28,.06)`
  (SwiftUI: zwei `.shadow`). Keine Karten mit Schatten. Dunkelmodus ohne Schatten.
- Abstände: Seitenrand 20 pt; Abschnittsabstand 16–26 pt; Zeilenhöhe 44–48 pt (Padding 11–13 pt); Kopf: Statusleiste + 8 pt.
- Symbole: Linien 1,5 pt, runde Enden (`lineCap .round`), 20–24 pt; neue Formen für Glas/Monat/Fix (siehe `gen.py → P`). `MRGlyphs` Strichstärke 1,8 → 1,5, eckig → rund.
- Entfällt: `DigitBoxes`, `MRStamp`, `MRTag` mit Rahmen, `MRHatch` (Schraffur), `ZigzagBottom`, eckiger `MRToggleStyle`, `MRFrame` als Grundmotiv.

## 4. Neue / geänderte Bausteine in `MRStyle.swift`

| Baustein | Bauwert |
|---|---|
| `MRButtonStyle(.primary)` | Kapsel, Höhe 52, `btn`/`onbtn`, Figtree Medium 16, Schatten wie oben |
| `MRButtonStyle(.frame)` | Kapsel, Höhe 52, 1 pt `line`, Text `ink`; quadratisch 52×52 für Symbol-Knopf (Stift) |
| `MRPill` (statt `MRChip`) | Kapsel, Padding 6×12, 1 pt `line`; gewählt: Fläche `ink`, Text `bg` |
| `MRPerDayPill` (neu) | Kapsel `surf`, Punkt 6 pt `ac`, Betrag Onest 17 Regular, Text „pro Tag noch“ |
| `MRCheckNote` (statt `MRStamp`) | Punkt 6 pt (`bar` = gut lesbar, `over` = bitte prüfen) + Text 12,5 pt `sub` |
| `MRSegment` (neu) | Kapsel `surf`, Innenabstand 3, aktiver Teil `bg` + Schatten, 14 pt |
| `MRToggleStyle` | Standard-iOS-Form 44×26, an = `ink` (Koralle bleibt Signal), aus = `hair`, Knopf weiß |
| `MRRoundIcon` (neu) | Kreis 36–38 pt, 1 pt `line`, Symbol 20 pt (Profil, Schließen, Zurück, ＋) |
| `MRRule` | nur noch 1 pt `hair`; `strong` entfällt |

## 5. Bauanleitung je Bildschirm (Änderung gegenüber dem gebauten Stand)

**Monat (`MonthView.swift`, Platz 1 = V2 „Leichte Zahl + Tagesstreifen“)**
- Kopf: „Dezember“ Onest Medium 17 + „Tag 14 von 31“ 13 `mute`; rechts `MRRoundIcon(person)` statt gerahmtem Quadrat.
- `MRField("MONATSREST")` → Abschnittsname „Monatsrest“ (13, `sub`, normal geschrieben). Zahl Onest **Light 68**, „€“ 30 `sub`.
- `DigitBoxes(perDay)` → `MRPerDayPill` + „für 18 Tage“ 13 `mute`. Rechenzeile bleibt (12,5 `mute`).
- `DayStrip` neu zeichnen: Säule 7 pt breit, Abstand ≈ 4 pt (Breite/31), Ecken = halbe Breite; vergangen im Plan `bar`, über Plan `over`,
  heute `ink`; Zukunft = Umriss 1 pt `line` in Höhe „pro Tag noch“ (statt Schraffur + Strich); Plan-Linie `sub` gestrichelt [2,3];
  Heute-Punkt 5 pt `ac` 8 pt unter der Säule; Achse „1. 7. 14. …“ 11 pt `mute`, heute `ink` SemiBold. Höhe 64 (relativ).
- „Fix kommt noch“: drei Spalten ohne linke Formularlinie, getrennt durch 1-pt-`hair`-Senkrechte; Datum 13 `sub`, Name 14 Medium, Betrag 13 `sub`.
- „Heute“: Zeilen ohne `MRStamp(„KNAPP“)`; Topf und „Bon“ als `mute`-Zusatz hinter dem Namen. Hinweis „knapp“ wandert auf Töpfe.
- Unten: `MRButtonStyle(.primary)` „Bon fotografieren“ (Kapsel, schwarz) + 52-pt-Rund-Knopf Stift (`.frame`), 14 pt über der Menüleiste.

**Menüleiste (`RootView.swift → MRDock`, `PlusMenu`)**
- `MRRule(strong:)` oben → 1 pt `hair`; aktiver Platz: kein 3-pt-Strich mehr, nur `ink` statt `mute` (Symbol + Text Medium).
- ＋: 52×40, Radius 14, Fläche `btn`, Symbol 22/1,8 pt. `PlusMenu` als Blatt mit Radius 20 oben, Zeilen mit 1-pt-Trennlinien, kein Rahmen.

**Ausgabe tippen (`EntryPadView.swift`, V2 „Große Zahl, Topf-Tipp speichert“)**
- Kopf: `MRRoundIcon(x)` · `MRSegment(Ausgabe|Einnahme)` · „heute ⌄“ 14 `sub`.
- `DigitBoxes(large)` → Betrag als Text Onest **Light 84**, Cursor 2×64 pt `ac`, „€“ 36 `sub`.
- Zeile „Wofür? …“ (14, `mute`/`ink`) links, „danach pro Tag 46,14 €“ rechts.
- Topf-Liste im Rahmen → Topf-Kacheln als umbrechendes Raster (`LazyVGrid(.adaptive(minimum: 104))` oder Flow): Radius 16, 1 pt `line`,
  Name 15 Medium + „noch 23,50 €“ 12,5; Tipp speichert sofort (Rückgängig-Leiste bleibt). Passender Topf zuerst.
- Tastatur: 3×4 Tasten, Höhe 54, Abstand 6, Radius 14, Fläche `surf`, Ziffern Onest Regular 26; Komma und Löschen ohne Fläche. Keine Haarlinien-Gitter.

**Bon gelesen (`ReceiptResultView.swift`, V2 „Bon neben Ergebnis + Posten-Streifen“)**
- `ReceiptPaper`: weißes Papier, Radius 4, Schatten wie Knopf, um −1,2° gedreht, ohne `ZigzagBottom`; Geschäft und Summe mit 16-%-`ac`-Fläche markiert.
- Felder rechts als offene Zeilen (1 pt `hair`): Name 13 `sub` + `MRCheckNote`; Summe Onest Light 44, sonst 17 Regular. Kein `MRStamp`.
- „6 Posten, zwei Töpfe“: Streifen 8 pt hoch, zwei Kapsel-Teile (`ink` = erster Topf, `over`/`ac` = zweiter), Legende mit Punkt.
- Hinweis „Spülmittel passt eher zu Haushalt. Aufteilen“ mit 3-pt-Kapsel-Strich links (`ac`) statt Kasten.
- „Danach pro Tag noch 45,73 €“ als Zeile mit `hair` oben. Unten Hinweis 12,5 `mute`, Knöpfe „Ändern“ (`.frame`, 120) + „✓ Stimmt“ (`.primary`).

**Buchungen (`BookingsView.swift`, V2 „Tage mit Tagesbalken“)**
- Titel Onest Medium 28 + rechts Monatssumme 14 `sub`. Suchfeld: Fläche `surf`, Radius 12, Höhe 42, Lupe 18.
- Filter als `MRPill` (Alle gewählt schwarz).
- Tagesblock ohne große Tageszahl links: Kopf „Heute“ / „So., 13. Dez.“ (Onest Medium 15) + Tagessumme rechts (`over`, wenn über Plan).
- Einträge: Name 15 + „· Topf“ 13 `mute`, „Bon“ 12 `mute` statt gerahmter `MRTag`, Betrag rechts 72 pt breit.
- `DayBar`: Spur 4 pt `surf`, Füllung `bar`/`over`, Plan-Strich 1 pt `ink` in der Mitte (Skala = 2× Tagesplan); Trennung der Tage 1 pt `hair`.

**Töpfe (`PotsView.swift → PotJar`, V2 „Gläser mit Heute-Strich“)**
- Kopf: Titel + Unterzeile „820,00 € verteilt · 311,15 € noch drin“; ＋ als `MRRoundIcon` statt Rahmen-Knopf unten.
- `PotJar`: Glas-Umriss 1,25 pt `line` (Hals + runde Schultern, Boden Radius 10), 56×128; Füllung von unten = Rest, Fläche 7 % `ink`,
  Füllstrich 1,5 pt `ink`; knapp (< 25 %) Fläche 14 % `over` + Strich `over`; Heute-Strich 1 pt `ink` gestrichelt bei (1 − Tag/Monatstage).
  Kein Deckel-Balken, kein Etikett. Darunter Rest Onest 15 (knapp in `over`), Name 12,5, „von 420“ 11,5 `mute`.
- Legende 12 `mute`: „Füllung = was noch drin ist · ┄ so viel sollte heute noch drin sein“.
- Tabelle: Kopf 13 `sub`, Zeilen 1 pt `hair`, Spalten „je Tag noch“ / „November“ (November über Topf → `over`, sonst `mute`).

**Fix (`FixedView.swift`, V2 „Monats-Linie + kommt noch/bezahlt“)**
- `FixedCalendar` (Raster) → `FixedLine`: waagrechte 1-pt-Linie `line`, bis heute 1,5 pt `ink`; Abbuchungstage als Kreis (r 4, ≥ 100 € r 6):
  bezahlt gefüllt `ink`, kommend Umriss `over`; Heute-Strich 1,5 pt `ac` mit „heute“ 11 SemiBold; Tageszahlen 11 `sub` darüber (Überlappung auslassen).
- Summe Onest Light 44 „971,18 €“ + „im Monat“ 16 `sub`; Unterzeile „schon vom Monatsrest abgezogen“.
- „Kommt noch“ / „Bezahlt“ als Abschnittsnamen mit Summe rechts; Zeile: Tag 13 `mute` · Name 15 + Hinweis 13 (`over` bei Kündigungsfrist) · Betrag
  (bezahlt in `mute`, nicht durchgestrichen). Vorschläge als `MRPill` unter der Liste.

**Profil (`ProfileView.swift`, V2 „Dein Monat als Satz“)**
- Kopf: `MRRoundIcon(left)` · „Profil“ 17 Medium.
- Oben der Satz (Onest Light 27, Zeilenhöhe 1,35): „Er beginnt am **1.**, bringt **2.340,00 €**, und nach den Fixkosten bleiben **1.368,82 €** für den Alltag.“
  Unterstrichene Werte (1 pt, Abstand 5) sind Knöpfe zum Ändern; `DigitBoxes` für den Monatsbeginn entfällt.
- „Daten“: Schloss 18 + Satz `sub`; Zeilen Export CSV, Sicherung, Face ID (iOS-Schalter, an = `ink`), Sprache · Währung.
- „Abo“: Gratis-Umfang und Preise ausgeschrieben (Beträge Onest Medium). Fuß: „Hilfe · Datenschutz · keine Finanzberatung“ 13 `mute`.
- `FirstSetupView`: gleiche Sprache (große leichte Zahl, Kapsel-Knopf, keine Kästchen).

## 6. Die anderen Grundstile (für `MRStil`)

| Fall | bg / surf | ink | ac | over | btn | Schriften (Zahl/Titel + Text) | r |
|---|---|---|---|---|---|---|---|
| `.fruehlicht` (Standard) | `#FFFFFF` / `#F4F5F7` | `#15171C` | `#FF5A3C` | `#FF5A3C` | `#15171C` | Onest 300/500 + Figtree | 20 |
| `.glashaus` | `#F2F4F6` / `#FFFFFF` | `#121815` | `#1E9E52` | `#D9472B` | `#1E9E52` | Red Hat Display 300/500 + Red Hat Text | 18 |
| `.himbeere` | `#FFFFFF` / `#F5F5F8` | `#17151C` | `#E2336B` | `#E2336B` | `#E2336B` | Bricolage Grotesque 300/500 + Albert Sans | 22 |
| `.kobaltluft` | `#F7F8FA` / `#FFFFFF` | `#0E1422` | `#2F5BEA` | `#D9472B` | `#2F5BEA` | Geist 200/500 + Instrument Sans | 16 |

Dunkelwerte je Stil: `entwuerfe.json → stile[i].dark`. Schriftdateien nur für den gewählten Standard einbetten; die anderen Stile dürfen bis zur
Entscheidung auf Systemschrift ausweichen (`MRFontSource.system(.default, nil)`), damit die App nicht vier Schriftfamilien mitliefert.

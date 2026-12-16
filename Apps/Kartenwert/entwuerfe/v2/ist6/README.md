# Ist-Stand Valtago, Fassung 6 (Nachbau, 16.12.2026)

HTML-Nachbauten der App **wie sie heute im Code steht** (hell, Deutsch), für einen Blindvergleich. Nichts verbessert.
Stand: HEAD mit Commit `7c63ac03` (Blindtest-5-Verbesserungen: Foto als Held, feste Akzent-Aufgaben, Ausgabe-Frage mit
Fortschritt, Wert-Seite ehrlich, „ca.“-Preise, Kopfbereiche). Die Fassungen davor liegen in `../ist5/` bis `../ist/`.
Je Bildschirm: `N-name.html` (390×844, Statusleiste, kein Gerät drumherum) und `N-name.jpg` (Faktor 1, Qualität 85).
`uebersicht.jpg` zeigt alle acht klein nebeneinander. Erzeugt mit Node + Playwright; die Skripte liegen nicht im Repo.
Beispieldaten und gezeichnete Beispielfotos wie in `../ist5/`.

Gemeinsam: Farben und Bausteine aus `Sources/Style.swift`. **Systemfarbe jetzt fast schwarz** `#111317` (`RootView().tint(KWStyle.fg)`,
in den Ergebnis-Ansichten `.tint(KWStyle.fg)`): „Schließen“, Lupe und Teilen in der Leiste sind nicht mehr blau.
Der Akzent `#3B4CF5` steht nur noch an festen Stellen: gewählter Filter-Chip (helle Akzent-Fläche `#EEF0FE`, Akzent-Schrift),
Fortschritt (Ausgabe-Frage, Gratis-Zähler im Profil), Gratis-Pille auf Start, „deine“-Zeile bei der Münze, „Diese Ausgabe nehmen“,
dazu wie bisher Seltenheit, aktuelle Säule und Wert nach Art. **Preise in Listen alle fast schwarz**, Schätzungen mit „ca.“ davor
(`listPriceText`, `listSumText`); grau bleiben nur „noch ohne Preis“ und „offen“. Große Zahlen oben (Start, Wert, Ergebnis) ohne „ca.“.
Schrift: SF-Stapel, auf Linux greift Inter (auch für „SF Pro Rounded“); Inter läuft etwas breiter als SF.
Texte aus `Resources/de.lproj/Localizable.strings` und dem Kern (`Packages/PhotoCore/.../de.lproj`).

| Datei | Folgt | Zustand |
|---|---|---|
| 1-start | `Views/StartView.swift`: **großer Systemtitel** „Valtago“; Wert-Etikett „Karten und Münzen · 214 Stück · 4 Ordner“ + Spanne 44 pt; Aktionskarte mit **Umschalter Karte · Münze oben in der Karte** (Rand 12), darunter Kamerakreis, „Karte fotografieren“, Hinweis, Gratis-Pille **im Akzent auf `#EEF0FE`**, „Zustand schätzen ›“; „Zuletzt bestimmt“ mit Preisen fast schwarz („ca. 3–5 €“, „ca. 10–16 €“, „48 €“ …) | Karte gewählt, 3 von 5 gratis, oben |
| 2-ausgabe | `IdentityConfirmCard` + `EditionPicker` (`LeitbildParts.swift`): Leiste „Schließen“ (fast schwarz) · „Ausgabe prüfen“; **keine eigene Überschrift mehr**; Foto 150×210 mit grauer Zeile; **Fortschritt als drei 4-pt-Abschnitte** (erster im Akzent) statt „Frage 1 von 3“; Frage 22 pt halbfett als Überschrift; **Antworten unten** (Inhalt füllt die Höhe, Spacer davor): Ja · Nein, „Weiß nicht“, darunter „Keine passt? Selbst eintragen“ | Frage 1 von 3, oben |
| 3-menue | `BinderView.swift` Ansicht „Seiten“: beim Scrollen kleiner Titel „Sammlung“ mittig in der Leiste, rechts **Lupe** und Teilen; gewählter Chip „Alle“ hell-blau mit blauer Schrift; Seitensumme „ca. 214–226 € (+1 ohne Preis)“ 13 pt fast schwarz; Fächer-Preise alle dunkel, Schätzungen mit „ca.“, „noch ohne Preis“ grau | um 324 pt gescrollt (Filter-Reihe an derselben Stelle wie in ist5) |
| 4-sammlung | `BinderView.swift` Ansicht „Liste“: **großer Systemtitel „Sammlung“**, Lupe und Teilen oben rechts, **Suchfeld weg** (erst nach Tipp auf die Lupe); Umschalter Liste · Seiten höchstens 240 breit; **schlanke Summenzeile** „Ohne Münzen · 205 Karten … ca. 1.680–1.800 €“ (19 pt) mit „Wie gerechnet?“; „Als Nächstes · Noch zu bestätigen: 1“; Ordnerzeilen mit „ca.“-Summen | oben |
| 5-ergebnis | `CardResultView.swift` (bestätigt): **großes Foto oben** (`ResultHeroPhoto`: eingepasst, 260 pt hoch → Karte 186×260, Ecken 20, Linie, weicher Schatten), darunter **ohne Kopfkarte** „Karte · Sammelkarte“, Name **28 pt**, „Glutflammen · 125/197 · 2023“ 15 pt, „Holo · Rare“ grau, Punkte, „Deutsch … ändern“; dann `PriceBlock` „Geschätzt · 10–16 €“ mit Urteil-Satz | oben; ab dem Hinweis unter der Knopfleiste (die neuen Zustands-Kacheln sind eingezeichnet, aber verdeckt) |
| 6-profil | `ProfileScreen` + `SubscriptionReceipt`: unter „noch 3 von 5“ eine **4-pt-Leiste im Akzent** (60 %); Zeile heißt jetzt **„Was dich Grading kostet“** (bricht auf zwei Zeilen) | ohne Abo |
| 7-wert | `ValueView.swift`: Kopf ohne eigene Zeile „205 Karten“, stattdessen **eine Zeile „205 Karten · Seit Kauf … +45 € bis +80 €“**; `ValueHistoryCard` **ohne „+38 €“** (weil oben schon „Seit Kauf“ steht, `showsChange: false`), dafür **„150 Karten mit Marktpreis · heute 1.120 €“** 15 pt halbfett; **Säulen ab 0** (Achse 0–1.232 €); Wert nach Art mit „ca.“ | mit Kaufpreisen und 5 Monaten Marktpreis |
| 8-muenze | `CoinResultView.swift` (bestätigt): großes Münzfoto oben (260×260, Ecken 20), Name 28 pt, Angaben 15 pt (zweite Zeile grau); Wert-Karte „3–5 €“; Zeile „Sehr schön“ **auf heller Akzent-Fläche** mit Pille „deine“ **im Akzent, weiße Schrift** | bestätigt, oben |

## Was sich gegenüber `../ist5/` geändert hat

- **Überall:** Leisten-Knöpfe fast schwarz statt blau; Akzent nur an festen Stellen (siehe oben); Listenpreise dunkel mit „ca.“.
- **1-start:** großer Systemtitel statt eigenem Titel; Umschalter Karte · Münze aus dem Kopf in die Kamera-Karte; Gratis-Pille blau.
- **2-ausgabe:** Überschrift „Welche Ausgabe liegt vor dir?“ weg; „Frage 1 von 3“ als Abschnittsleiste; Antworten unten in der Daumenzone.
- **3-menue / 4-sammlung:** Titel „Sammlung“ statt „Mein Ordner“ (groß bzw. klein in der Leiste); Suchfeld nur noch als Lupe; große
  Wertkarte (44 pt) durch schlanke Zeile ersetzt; gewählter Chip hell-blau statt schwarz; „Offene Karten: 1“ → „Noch zu bestätigen: 1“.
- **5-ergebnis / 8-muenze:** kleine Kopfkarte (Bild 74 pt links) ersetzt durch großes Foto über die volle Breite und Name 28 pt ohne
  Karte; Zustand als drei luftige Kacheln statt Haarlinien-Raster (in 5 unter der Knopfleiste); Münze: „deine“-Zeile im Akzent.
- **6-profil:** Gratis-Leiste; neuer Zeilentext.
- **7-wert:** eine Veränderungszahl statt zwei; Diagramm sagt, welche Karten es zeigt; Säulen ab 0 statt ab 924 €.

## Wo geraten wurde

- **Beispielfotos erfunden** wie in ist5 (Fantasie-Karten, 2-Euro-Münze Holstentor 2006, 5 Mark). Neu: Im großen Münzbild liegt die
  Münze auf einem **dunklen, ruhigen Untergrund** (wie der Aufnahme-Tipp „Münze auf einen ruhigen, dunklen Untergrund legen“), etwa 84 %
  der Bildbreite; ein echtes Foto hätte anderen Rand, Licht und Ausschnitt. Das Kartenfoto füllt sein Seitenverhältnis 63:88 ganz.
- **Großer Systemtitel:** Lage wie in ist5 bei Wert und Profil (Titel bei y 93, Inhalt ab y 157 mit 8 pt Innenabstand). Ob iOS den
  Inhalt einige Punkte höher setzt, ist nicht geprüft.
- **Reihenfolge der Leisten-Knöpfe** in der Sammlung: Lupe links, Teilen rechts (Reihenfolge der Deklaration angenommen).
- **Scrollstand 3-menue:** 324 pt, gewählt, damit Filter und Seite 1 wie in ist5 im Bild stehen; dabei steht der kleine Titel
  „Sammlung“ in der Leiste (Annahme: der große Titel ist dann ganz eingeklappt).
- **Höhe der Ausgabe-Frage:** Inhalt angenommen 687 pt hoch (sichtbare Höhe 719 − 32), von y 99 bis 786; die Antworten landen dadurch
  unten. Frage bricht mit Inter nach „„1.“ um, mit SF evtl. anders.
- **Diagramm-Hilfslinien:** Achse 0–1.232 €; bei `desiredCount: 3` angenommen 0 / 500 / 1.000 €. Swift Charts könnte andere Stufen wählen.
- **„150 Karten mit Marktpreis“:** Zahl aus der Vorgabe (Beispieldaten), nicht aus den Fächern nachgezählt.
- **Ordnerzeilen in 4:** Die längeren „ca.“-Summen bleiben ganz, die grauen Unterzeilen werden gekürzt („Top: F…“). SwiftUI könnte
  stattdessen die Summe bis auf 70 % verkleinern.
- **Profil:** „Was dich Grading kostet“ bricht mit Inter auf zwei Zeilen, „35 €“ bleibt einzeilig.
- **Systemteile nachgezeichnet** wie in ist5 (Stepper, `DisclosureGroup` „Wie gerechnet?“, Listen des Profils, Lupe als eigenes SVG).
- **Unter der Leiste verdeckt:** In 1, 3, 4, 6, 7 geht der Inhalt unter der Menüleiste weiter, in 5 und 8 unter der Knopfleiste.

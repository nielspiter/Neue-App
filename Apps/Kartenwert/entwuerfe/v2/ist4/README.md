# Ist-Stand Valtago, Fassung 4 (Nachbau, 16.12.2026)

HTML-Nachbauten der App **wie sie heute im Code steht** (hell, Deutsch), für einen Blindvergleich. Nichts verbessert.
Stand: nach Commit `914451be` (Verbesserungen aus Claude-Blindtest Runde 3: ein Hinweis je Bildschirm, Preis oben, runder
Kamera-Knopf, fast schwarze Hauptknöpfe, Akzent Ultramarin `#3B4CF5`). Die Fassungen davor liegen in `../ist3/`, `../ist2/` und `../ist/`.
Je Bildschirm: `N-name.html` (390×844, Statusleiste, kein Gerät drumherum) und `N-name.jpg` (Faktor 1, Qualität 85).
`uebersicht.jpg` zeigt alle acht klein nebeneinander. Erzeugt mit Node + Playwright; die Skripte liegen nicht im Repo.
Beispieldaten wie in `../ist3/`.

Gemeinsam: Farben und Bausteine aus `Sources/Style.swift`: Akzent `ac` `#3B4CF5` (Tönung `#EEF0FE`) nur für Auswahl, Fortschritt
und Links; Zuwachs `gain` `#12A150`; Hauptknopf `KWFilledButtonStyle` jetzt Pille in `#111317` mit weißer Schrift; Karten ohne Linie,
Radius 20, Schatten 0/1/3 mit 4 %; große Zahlen 44 pt leicht; **`KWCaveat`** (Abschnitt „Hinweis“): eine graue 13-pt-Zeile mit (i),
mindestens 32 pt hoch, zugeklappt gezeichnet; `KWConfidenceDots` ohne zweite Zeile („Erkennung der Karte/Münze“ entfällt);
`ValueBand`, `VerdictChip`, `AINote` und `ViewfinderField` gibt es nicht mehr. `SoldItemsButton` (`Views/LeitbildParts.swift`) ist ein
blauer Textlink „Echte Verkäufe ansehen ↗“ 15 pt halbfett, 44 pt hoch; `VerdictLine` ein Satz 15 pt schwarz.
Menüleiste: `KWShell` in `Views/RootView.swift`: Start · Sammlung · **runder Kamera-Knopf** (Kreis 56 pt `#111317`, weißes
`camera.fill` 22 pt, Schatten 12 %, Platz 72 pt) · Wert · Profil; oben 6 pt, seitlich 8 pt, Grund `#F6F7F9` mit 24 pt Verlauf nach oben;
im Profil bleibt an der Stelle ein leerer 72-pt-Platz. Schrift: SF-Stapel, auf Linux greift Inter (auch für „SF Pro Rounded“);
Inter läuft etwas breiter als SF. Texte aus `Resources/de.lproj/Localizable.strings` und dem Kern (`Packages/PhotoCore/.../de.lproj`).

| Datei | Folgt | Zustand |
|---|---|---|
| 1-start | `Views/StartView.swift`: Titel + Umschalter, Wert-Etikett 44 pt **ohne Band**, `quietScanHint` (grauer Satz 15 pt, „Zustand schätzen ›“ blau 15 pt halbfett 44 pt hoch, Gratis-Zähler 13 pt ohne Striche, seitlich 4 pt), `recent` mit Preis **ohne Urteil-Kapsel** | Karte gewählt, 3 von 5 gratis, oben gescrollt |
| 2-ausgabe | `CardResultView.swift` `content` (nicht bestätigt): `header` ohne Seltenheit, `IdentityConfirmCard` mit `EditionPicker` (Frage 1 von 3), **keine Preiskarte „Noch offen“ mehr**, dann Seltenheit als eigene Karte (`KWLabel` + `RarityMeter`), `ConditionCard` des Kerns, unten `KWCaveat` „Alle Angaben ohne Gewähr (i)“ | unsicher erkannt; **um 230 pt gescrollt** |
| 3-menue | `BinderView.swift` Ansicht „Seiten“: `valueHero` (Kopf „Gesamt · 205 Karten“, Summe, nur „Wie gerechnet?“ zugeklappt), `filters` (Chips 32 pt einzeilig), `BinderPage` (Seitensumme einzeilig, schrumpft bis 80 %), `BinderSlot` (Zustandsmarke **unten links auf dem Bild**, Name einzeilig gekürzt, Preis einzeilig) | **um 420 pt gescrollt** (wie ist2/ist3 in Punkten) |
| 4-sammlung | `BinderView.swift` `header`, Suchfeld, `valueHero`, `nextStep`, `FolderGrid`, `FolderRow` (Titel und Untertitel je einzeilig) | Ansicht „Liste“, oben |
| 5-ergebnis | `CardResultView.swift` (bestätigt): `header` → `PriceBlock` Fall `.estimate` direkt darunter (Kopf nur „Geschätzt“, 44 pt, `VerdictLine`, `KWCaveat` „KI-Schätzung aus dem Foto (i)“, Textlink, `ConditionCells`) → Seltenheit als eigene Karte → „Korrigieren“ → `ConditionCard`; unten nur Anzahl + „In die Sammlung“ | oben gescrollt |
| 6-profil | `ProfileScreen` + `SubscriptionReceipt` (`ValueView.swift`) in `CoreSettingsView`; unverändert bis auf den neuen Akzent und die Menüleiste mit leerem Mittelplatz | ohne Abo |
| 7-wert | `ValueView.swift` `totals` (Seit Kauf „etwa +45 € bis +80 €“ grün), `ValueHistoryCard` (`PriceParts.swift`: Zeile „Karten mit Marktpreis: 1.120 €“ 15 pt halbfett, Achse **0 bis 110 % des Höchstwerts**, „+38 €“ grün + „seit August 2026, gleiche Karten“ grau, `KWCaveat` „Wie gerechnet? (i)“), `byGame` | mit Kaufpreisen und 5 Monaten Marktpreis |
| 8-muenze | `CoinResultView.swift` (bestätigt): `header` ohne Linie und Seltenheit → `valueCard` (Kopf „Wert“, 44 pt, `VerdictLine`, Wert je Erhaltungsgrad, `KWCaveat`, Textlink) → Seltenheit als eigene Karte ohne Skala → `conditionCard`; unten nur „In die Sammlung“ | bestätigt, oben gescrollt |

## Was sich gegenüber `../ist3/` geändert hat

- **Überall:** Akzent Ultramarin `#3B4CF5` statt Kobaltblau; Hauptknopf fast schwarz statt blau; breiter blauer Knopf „Karte oder
  Münze bestimmen“ über den Reitern ersetzt durch runden schwarzen Kamera-Knopf mitten in der Leiste; Wertbänder weg; je Bildschirm
  höchstens eine graue Hinweis-Zeile mit (i) statt mehrerer Kleintexte.
- **1-start:** Karte „Bestimmen“ mit Kamerakreis entfällt; statt dessen leise Zeile mit Foto-Hinweis, blauem „Zustand schätzen ›“
  und Gratis-Zähler (ohne Striche, 13 pt normal); „Zuletzt bestimmt“ ohne graue Urteil-Kapseln.
- **2-ausgabe:** Kopf ohne Seltenheit und ohne „Erkennung der Karte“; Preiskarte „Noch offen“ entfällt; Seltenheit eigene Karte;
  Hinweis „Alle Angaben ohne Gewähr (i)“ unten (unter der Knopfleiste).
- **3-menue:** Kopf ohne „· Schätzung ohne Gewähr“; Summe jetzt mit „etwa“; Zähl- und „ohne Preis“-Zeilen nur noch aufgeklappt;
  Filter 32 statt 36 pt; Zustandsmarken auf dem Bild; Namen und Preise je einzeilig („Torjäger 1996, R…“, „Weißer Himmels…“).
- **4-sammlung:** wie 3 oben; Ordner-Untertitel einzeilig gekürzt.
- **5-ergebnis:** graue Kapsel „Ein paar Euro“ und „Vermutlich …“ entfallen, der Rat steht als ein Satz unter dem Preis; Preis
  rückt direkt unter den Kopf; Kopfzeile nur „Geschätzt“; „KI-Schätzung, kein Händlerpreis“, Erklärsatz und Quelle zusammengefasst
  zu einem Hinweis mit (i); „Echte Verkäufe“ als Textlink statt zweitem Knopf.
- **6-profil:** nur Akzentfarbe und Menüleiste.
- **7-wert:** Zuwachs grün und „bis“ statt „…“; Diagramm ab 0 € (Säulen fast gleich hoch), Zeile „Karten mit Marktpreis“ darüber,
  Pfeil-Zeile ersetzt, Fußnote hinter „Wie gerechnet? (i)“.
- **8-muenze:** Kapsel und „Vermutlich …“ weg, Rat-Satz ohne „Ein paar Euro.“; Kopf „Wert“ statt „Wert · nach Foto · Schätzung ohne
  Gewähr“; drei Kleintexte zu einem Hinweis; Textlink statt zweitem Knopf; Seltenheit eigene Karte unter dem Wert.

## Wo geraten wurde

- **Beispieldaten erfunden** (keine echten Namen/Logos), Fotos als graue Flächen; Werte wie in ist3.
- **Diagramm-Hilfslinien:** Achse 0–1.232 € (110 % von 1.120); bei `desiredCount: 3` angenommen 0 / 500 / 1.000 €. Swift Charts
  könnte auch 0 / 400 / 800 / 1.200 € wählen. Werte rechts, Monate linksbündig, Säulen mittig im Monat (wie ist3).
- **Schrumpfen nach `minimumScaleFactor`:** „etwa 1.680–1.800 €“ passt mit 44 pt nicht (Ordner und Wert) und ist auf 33,5 pt
  verkleinert; mit SF Pro Rounded leicht bliebe es etwas größer.
- **Zeilenbreiten mit Inter:** „Deutschland · 2006 · / Prägezeichen A“ (Münze) bricht um; in den Ordner-Zeilen ist der Untertitel
  gekürzt und der Preis in voller Größe gezeichnet. Wie SwiftUI den Platz zwischen gekürztem Untertitel und schrumpfbarem Preis
  (bis 70 %) genau aufteilt, ist nicht sicher; mit SF fallen Kürzungen anders.
- **Kamera-Knopf:** `camera.fill` als eigenes SVG; Schatten (Radius 8, y 3, 12 %) als CSS-Schatten 16 px Unschärfe angenähert.
- **Hinweis-Zeile** (`KWCaveat`) immer zugeklappt; (i) als SVG 13 px. Abstand Hinweis → Textlink folgt den Mindesthöhen (32 bzw.
  44 pt) und wirkt dadurch luftig.
- **Scroll-Stellungen** von 2 und 3 in Punkten wie bisher (230 bzw. 420 pt); weil die Köpfe kürzer geworden sind, steht weiter
  unten liegender Inhalt oben im Bild (in 2 ist der Kopf ganz weggescrollt).
- **Systemteile nachgezeichnet:** SF Symbols als einfache SVGs, iOS-Stepper, Suchfeld-Platzhalter, `DisclosureGroup` „Wie gerechnet?“
  zugeklappt, Kern-`ConditionCard` (Verlauf der Zustandsskala Akzent → `#111317` angenommen), Listen des Profils.
- **Unter der Knopfleiste verdeckt:** In 2, 5 und 8 liegt der Rest des Inhalts unter der Leiste; eingezeichnet ist er nur so weit,
  wie er oben sichtbar wird.

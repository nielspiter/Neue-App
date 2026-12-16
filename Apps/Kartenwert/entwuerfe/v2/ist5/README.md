# Ist-Stand Valtago, Fassung 5 (Nachbau, 16.12.2026)

HTML-Nachbauten der App **wie sie heute im Code steht** (hell, Deutsch), für einen Blindvergleich. Nichts verbessert.
Stand: HEAD mit den Commits `d884da70` (Blindtest-4-Verbesserungen: Links schwarz, Vorschaubilder, Zahlen ohne „etwa“, Kamera
auf jedem Reiter, Diagramm, Start-Aktionskarte) und `e9e019bb` (Ausgabe-Frage neu). Die Fassungen davor liegen in `../ist4/`,
`../ist3/`, `../ist2/` und `../ist/`.
Je Bildschirm: `N-name.html` (390×844, Statusleiste, kein Gerät drumherum) und `N-name.jpg` (Faktor 1, Qualität 85).
`uebersicht.jpg` zeigt alle acht klein nebeneinander. Erzeugt mit Node + Playwright; die Skripte liegen nicht im Repo.
Beispieldaten wie in `../ist4/`, ergänzt um zwei Einträge in „Zuletzt bestimmt“ (jetzt bis zu fünf).

Gemeinsam: Farben und Bausteine aus `Sources/Style.swift`. Akzent `ac` `#3B4CF5` nur noch für Daten, Auswahl und Fortschritt
(Seltenheit, aktuelle Säule, Wert nach Art); **Links fast schwarz** `#111317`, als Zeile mit grauem Pfeil › bzw. ↗
(„Echte Verkäufe ansehen ↗“, „ändern“, „Premium ansehen ›“, „Fragen neu beantworten ›“, „Zustand schätzen ›“).
Zahlen in Listen, Fächern und Summen **ohne „etwa“** (`listPriceText`, `sumRangeText`); geschätzte Preise in Listen grau,
belegte fast schwarz. Menüleiste `KWShell`: runder Kamera-Knopf **auf jedem Reiter, auch im Profil**; aktiver Reiter mit
**gefülltem Symbol** und fast schwarzer Schrift, **kein Akzent-Strich** mehr. Wo die App das Foto des Nutzers zeigt
(Kopf, Vorschaubilder, Fächer, Ausgabe-Foto), steht ein **gezeichnetes Beispielfoto** (erfundene Karte bzw. 2-Euro-Münze)
statt einer grauen Fläche. Schrift: SF-Stapel, auf Linux greift Inter (auch für „SF Pro Rounded“); Inter läuft etwas breiter als SF.
Texte aus `Resources/de.lproj/Localizable.strings` und dem Kern (`Packages/PhotoCore/.../de.lproj`).

| Datei | Folgt | Zustand |
|---|---|---|
| 1-start | `Views/StartView.swift`: Titel, **darunter** `KWSegmented` Karte · Münze über die volle Breite; Etikett „Karten und Münzen · 214 Stück · 4 Ordner“ + Spanne 44 pt; **Aktionskarte** (Kamerakreis 44 pt, „Karte fotografieren“ 17 pt, „Karte flach hinlegen, ohne Hülle“ 14 pt grau, Gratis-Pille 12 pt auf `#F1F2F4`, Pfeil; Linie ab 74 pt; Zeile „Zustand schätzen ›“ 48 pt); „Zuletzt bestimmt“ mit Vorschaubild (Karte 40×56, Münze Kreis 44), Preis 17 pt halbfett, bis zu 5 Einträge | Karte gewählt, 3 von 5 gratis, oben; ab Eintrag 4 unter der Leiste |
| 2-ausgabe | `CardResultView.swift` (nicht bestätigt) → `IdentityConfirmCard` + `EditionPhoto` + `EditionPicker` (`LeitbildParts.swift`): Titel „Ausgabe prüfen“ in der Leiste, Überschrift 26 pt fett, Foto 150×210 (Ecken 12, Linie), darunter grau „Glutdrache ex · Glutflammen 125/197“, „Frage 1 von 3“ grau 13 pt (Zeile 44 pt), Frage 22 pt halbfett, **Ja · Nein nebeneinander, „Weiß nicht“ volle Breite** (graue 52-pt-Pillen), nur Textknopf „Keine passt? Selbst eintragen“ (fast schwarz). Kein Kopf-Etikett, keine Seltenheit, kein Zustand, keine Knopfleiste | Frage-Zustand, oben (nicht gescrollt) |
| 3-menue | `BinderView.swift` Ansicht „Seiten“: Etikett „Ohne Münzen · 205 Karten“, Summe ohne „etwa“; Filter-Chips 34 pt, **gewählter Chip fast schwarz mit weißer Schrift**; `BinderPage` **ohne umgebende Karte** (Raster direkt auf dem Grund, Fächer mit feinem Schatten), Seitensumme ohne „etwa“ | um 420 pt gescrollt (wie ist2–ist4) |
| 4-sammlung | `BinderView.swift` Ansicht „Liste“: wie 3 oben; `FolderGrid` ohne Legende „Füllstand letzte Seite“, `FolderRow` mit **Vorschaubild** (Karte 32×44 Ecken 6, Münze Kreis 40) statt Buch-Symbol, **ohne Füllstand-Streifen** | oben |
| 5-ergebnis | `CardResultView.swift` (bestätigt): wie ist4, aber Preis „10–16 €“ ohne „etwa“, „ändern“ und „Echte Verkäufe ansehen ↗“ fast schwarz | oben |
| 6-profil | `ProfileScreen` + `SubscriptionReceipt` (`ValueView.swift`): Beleg ohne „kein Wochenabo“, „Premium ansehen ›“ fast schwarz; „Fragen neu beantworten ›“ als **eigene Gruppe**; Sprache **ohne Fußnote**; Kamera-Knopf jetzt auch hier | ohne Abo |
| 7-wert | `ValueView.swift` `totals` (Kopf „Wert der Karten, ohne Münzen“, Spanne ohne „etwa“, Seit Kauf „+45 € bis +80 €“ grün); `ValueHistoryCard` (`PriceParts.swift`): **Kernzahl „+38 €“ 22 pt grün** mit „seit August 2026, gleiche Karten“ 13 pt grau **über** dem Diagramm, vergangene Säulen grau `#E6E8EE`, aktuelle Akzent, **Achse 924–1.232 €** (nicht ab 0), Hinweis „Wie gerechnet? (i)“; `byGame` ohne „etwa“ | mit Kaufpreisen und 5 Monaten Marktpreis |
| 8-muenze | `CoinResultView.swift` (bestätigt): wie ist4, „Echte Verkäufe ansehen ↗“ fast schwarz; Kopfbild als Münzfoto | bestätigt, oben |

## Was sich gegenüber `../ist4/` geändert hat

- **Überall:** Links fast schwarz mit Pfeil statt Ultramarin; Kamera-Knopf auf jedem Reiter; aktiver Reiter gefüllt ohne
  Akzent-Strich; „etwa“ vor Spannen entfällt; Fotos als gezeichnete Beispielkarten statt grauer Flächen.
- **1-start:** Umschalter unter den Titel, über die volle Breite; leise Zeile durch eine Aktionskarte ersetzt; Etikett-Kopf
  „Karten und Münzen …“; „Zuletzt bestimmt“ mit Bildern, Preis kleiner (17 statt 19 pt), Schätzungen grau, bis 5 Einträge.
- **2-ausgabe:** ganz neu: Foto zuerst, eine Frage, drei große graue Antworten, Rest erst nach Bestätigung. Weg sind Kopf-Etikett,
  Schrittleiste, „Erkannt“ mit Warnsatz, Frage-Karte „Siehst du das: …?“, „Ich weiß nicht – alle Ausgaben zeigen“,
  „Preis kommt danach“, Seltenheit, Zustandskarte, Hinweis und Knopfleiste.
- **3-menue / 4-sammlung:** Kopf „Ohne Münzen · 205 Karten“; gewählter Filter schwarz; Raster ohne Karte; Ordnerzeilen mit Bild,
  ohne Füllstand.
- **5-ergebnis / 8-muenze:** nur Linkfarbe und „etwa“.
- **6-profil:** siehe Tabelle.
- **7-wert:** eine große Kernzahl über dem Diagramm statt „Karten mit Marktpreis: 1.120 €“ darüber und „+38 €“ darunter;
  Säulen grau statt blassblau; Achse nicht mehr ab 0, die Säulen unterscheiden sich deutlich.

## Wo geraten wurde

- **Beispielfotos erfunden:** gezeichnete Fantasie-Karten (Drache, Vogel, Sterne, Fußballer …) und eine 2-Euro-Münze
  (Holstentor 2006, passend zu „Deutschland · 2006 · Prägezeichen A“) bzw. eine 5-Mark-Münze im Münzen-Ordner. Echte Fotos
  hätten Licht, Hintergrund und Schärfe eines Handyfotos; hier füllt die Karte den Rahmen ganz (wie ein zugeschnittenes Foto).
  Das Vorschaubild bei „Als Nächstes · Offene Karten: 1“ ist eine weitere erfundene Karte („Nebelkatze“).
- **Neue Einträge in „Zuletzt bestimmt“:** „Sternenhüterin“ (35 €) und „Torjäger 1996, Rookie“ (43 €, Angaben „Bundesliga 96/97 · 112“)
  aus den Fächern von 3 übernommen; Reihenfolge erfunden.
- **Diagramm-Hilfslinien:** Achse 924–1.232 € (nach `yDomain`); bei `desiredCount: 3` angenommen 1.000 / 1.100 / 1.200 €.
  Swift Charts könnte andere Stufen wählen. Monate linksbündig, Säulen mittig im Monat (wie ist4).
- **Frage-Text:** die erste erfragbare Ausgabe hat wie in ist4 das Merkmal „1. Auflage · Rare Holo“; nach `EditionQuestion.of`
  wird daraus „Ist auf der Karte das Zeichen „1. Auflage“ (1st Edition) zu sehen?“. Mit Inter bricht die Frage nach „„1.“ um,
  mit SF evtl. anders; die Überschrift bricht mit Inter auf zwei Zeilen.
- **Leiste in 2-ausgabe:** „Schließen“ in der Systemfarbe (Akzent) und Titel „Ausgabe prüfen“ mittig, Leiste ohne Grund (oben
  nicht gescrollt). Ob der Rest des Bildschirms beim echten Gerät ganz ohne Scrollen hineinpasst, hängt von der Schrift ab.
- **Gefüllte Reiter-Symbole** (`list.bullet.rectangle.fill`, `book.closed.fill`, `chart.bar.fill`, `person.fill`) und
  `camera.fill` als eigene SVGs nachgezeichnet.
- **Systemteile nachgezeichnet** wie in ist4: iOS-Stepper, Suchfeld, `DisclosureGroup` „Wie gerechnet?“ zugeklappt,
  Kern-`ConditionCard`, Listen des Profils, Beleg-Form des Abos als einfache abgerundete Karte.
- **Unter der Leiste verdeckt:** In 1, 3, 4, 6, 7 geht der Inhalt unter der Menüleiste weiter, in 5 und 8 unter der Knopfleiste;
  eingezeichnet nur so weit, wie er sichtbar wird.

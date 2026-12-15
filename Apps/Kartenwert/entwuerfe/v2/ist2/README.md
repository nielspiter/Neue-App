# Ist-Stand Valtago, Fassung 2 (Nachbau, 15.12.2026)

HTML-Nachbauten der App **wie sie heute im Code steht** (hell, Deutsch), für einen Blindvergleich. Nichts verbessert.
Stand: nach Commit `28d4dbeb` („leichtes Design“) und `8f0ad3b6` (Schrittleiste nur noch eine Linie). Die Fassung davor liegt in `../ist/`.
Je Bildschirm: `N-name.html` (390×844, Statusleiste, kein Gerät drumherum) und `N-name.jpg` (Faktor 1, Qualität 85).
`uebersicht.jpg` zeigt alle acht klein nebeneinander. Erzeugt mit Node + Playwright; die Skripte liegen nicht im Repo.
Beispieldaten wie in `../ist/`.

Gemeinsam: Farben, Radius 20, Linien 1 pt `#ECEDF0` und Schatten 5 % aus `Sources/Style.swift` (`KWStyle`, `kwCard` Z. 149,
`KWLabel` Z. 160 mit Innenabstand 20, `KWPageTitle` Z. 233: 28 pt halbfett, `KWFilledButtonStyle` Z. 286,
`KWOutlineButtonStyle` Z. 303: weiße Pille mit feiner Linie, `KWSegmented` Z. 349, `ValueBand` Z. 387, `VerdictChip` Z. 461:
graue Kapsel 13 pt). Große Zahlen ab 36 pt in leichter Schrift (`KWStyle.head` Z. 64). Schrift: SF-Stapel, auf Linux greift
Inter (auch für „SF Pro Rounded“). Inter läuft etwas breiter als SF, deshalb ist der Zeichenabstand leicht verringert.
Menüleiste: `KWShell` in `Views/RootView.swift` Z. 120–210 (roter Knopf über vier Reitern, roter runder Strich unter dem
aktiven; im Profil ohne roten Knopf, `hidesScanOn` Z. 41/155). Texte aus `Resources/de.lproj/Localizable.strings` und dem
Kern (`Packages/PhotoCore/.../de.lproj`).

| Datei | Folgt | Zustand |
|---|---|---|
| 1-start | `Views/StartView.swift` (ganz: `topBar` Z. 61, `valueLabel` Z. 76 ohne „NR“, `freeCounter` Z. 107, `recent` Z. 174), `ViewfinderField` (`Style.swift` Z. 481: weiße Karte, Kamera-Kreis, Zeile „Zustand schätzen“) | Karte gewählt, 3 von 5 gratis, oben gescrollt |
| 2-ausgabe | `CardResultView.swift` `content` Z. 87 + `header` Z. 154, `IdentityConfirmCard` (`PriceParts.swift` Z. 261), `StepBar` (`LeitbildParts.swift` Z. 123, nur Linie), `EditionPicker`/`question`/`quietLinks` (`LeitbildParts.swift` Z. 160–289), `PriceBlock` Fall `.open` mit `ConditionCells` | unsicher erkannt, Frage 1 von 3; **um 230 pt gescrollt**, damit Frage und Ja/Nein zu sehen sind |
| 3-menue | `BinderView.swift` mit Ansicht „Seiten“: `header` Z. 126, `valueHero` Z. 142, Filter, `BinderPage` Z. 373, `BinderSlot` Z. 400, `GradeBadge` (`CardParts.swift` Z. 101, grau); Leiste `KWShell` | **um 420 pt gescrollt** (Suchfeld eingeklappt, Leiste mit Hintergrund) |
| 4-sammlung | `BinderView.swift` `header` Z. 126, `valueHero` Z. 142 (zwei graue Zeilen + „Wie gerechnet?“ zu), `nextStep` Z. 197, `FolderGrid` Z. 447, `FolderRow` Z. 524, `FillStrip` (`Style.swift` Z. 557, Linie 4 pt) | Ansicht „Liste“, oben, Suchfeld sichtbar |
| 5-ergebnis | `CardResultView.swift` (`content` Z. 87: Etikett → Urteil → Preis, `header` Z. 154, `VerdictBand` `LeitbildParts.swift` Z. 8, `PriceBlock` Fall `.estimate` 46 pt, `ConditionCells`, `ConditionCard` mit grauem `GradeBadge`, `actionBar` Z. 285) | oben gescrollt |
| 6-profil | `ProfileScreen` + `SubscriptionReceipt` (`ValueView.swift` Z. 189/265, `sectionHeader` Z. 246) in `CoreSettingsView` (Kern, Liste „insetGrouped“); Leiste ohne roten Knopf | ohne Abo |
| 7-wert | `ValueView.swift` Z. 8 ff. (`totals` Z. 46: eine Wert-Karte statt drei Kacheln, `byGame` Z. 94 in Graustufen), `ValueHistoryCard` (`PriceParts.swift` Z. 334, Säulen grau, letzte dunkel) | mit Kaufpreisen und 5 Monaten Marktpreis |
| 8-muenze | `CoinResultView.swift` (`content` Z. 64: Etikett → Urteil → Wert, `header` Z. 100, `valueCard` Z. 183, `conditionCard` Z. 222, `actionBar` Z. 262) | bestätigt, oben gescrollt |

## Was sich gegenüber `../ist/` geändert hat

- **1-start:** Titel 28 pt halbfett; Wert-Karte ohne „NR 0214“, Innenabstand 20, Zahl leicht; rosa Sucher-Fläche mit roten
  Ecken ersetzt durch weiße Karte „Bestimmen“ (28 pt, Untertext grau, Kamera im hellroten Kreis) mit Zeile „Zustand schätzen ›“;
  der graue Knopf „Zustand schätzen“ ist weg; Gratis-Zähler als fünf Striche 14×4 (dunkel/hell) statt roter Kästchen;
  Urteile in „Zuletzt bestimmt“ als graue Kapseln.
- **2-ausgabe:** Schrittleiste nur noch eine 2-pt-Linie (2/3 rot); Etikett Innenabstand 20, Name 28 pt; Seltenheit als
  feine 4-pt-Striche; Frage 24 pt, Fragekarte Innenabstand 20, „Frage 1 von 3“ 13 pt normal, „DE“ grau ohne Rahmen;
  Ja/Nein als weiße Pillen mit Linie; die zwei Text-Knöpfe ohne Unterstreichung untereinander, „Preis kommt danach“ darunter;
  Symbol bei „Offen“ grau statt oliv.
- **3-menue:** Titel 28 pt; Wert-Karte mit zwei grauen Zeilen und „Wie gerechnet? ›“; Zustands-Abzeichen grau statt farbig;
  „kein Beleg“ grau statt oliv.
- **4-sammlung:** wie 3 oben; Füllstand der letzten Seite als 4-pt-Linie (54 pt breit) statt neun schwarzer Balken.
- **5-ergebnis:** Stempel oben weg; Reihenfolge Etikett → Urteil (graue Kapsel „Ein paar Euro“ + „Vermutlich …“ grau,
  Rat darunter in voller Breite, ohne Rahmen) → Preis-Karte (Innenabstand 20, Zahl 46 pt leicht, Info-Symbol grau);
  „Korrigieren“ schwarz statt blau; „NM“ im Zustand grau; „Echte Verkäufe“ weiß mit Linie.
- **6-profil:** kein roter Knopf in der Leiste (Reiter rücken nach unten); Abschnittstitel normal geschrieben, 13 pt halbfett;
  „kein Wochenabo“ grau 13 pt; durchgezogene statt gestrichelte Linie im Abo-Beleg; „Premium ansehen“ weiß mit Linie.
- **7-wert:** drei Kacheln ersetzt durch eine Wert-Karte (Spanne groß, „205 Karten“, Zeile „Seit Kauf … etwa +45 € … +80 €“);
  Säulen grau, letzte dunkel, runde Ecken; „Wert nach Art“ als 8-pt-Balken in Grautönen mit runden Punkten.
- **8-muenze:** Stempel weg, Urteil als Zeile unter dem Etikett; Name 28 pt; „Erkennung der Münze“; Seltenheit als Striche
  ohne zweite Skala; Wert 44 pt leicht; „deine“ als graue Kapsel.

## Wo geraten wurde

- **Beispieldaten erfunden** (keine echten Namen/Logos), Fotos als graue Flächen. Summen sind stimmig gerechnet, aber frei gewählt.
- **Ergebnis-Wert 10–16 € statt 38–52 €:** Nach `Valuation.basis` zeigt eine geschätzte Karte ab 20 € **keine Zahl und kein Wertband**
  („Kein belegter Preis“, Link zu verkauften Artikeln). Damit Spanne, Wertband und „KI-Schätzung, kein Händlerpreis“ überhaupt
  erscheinen, ist die Karte unter 20 € und als „Sammelkarte“ (ohne Preis-Datenbank) angenommen.
- **Scroll-Stellungen** von 2 und 3 sind wie in `../ist/` in Punkten gleich gelassen (230 bzw. 420 pt); weil die Karten jetzt
  mehr Innenabstand haben, steht dadurch etwas anderer Inhalt oben im Bild. Die App öffnet oben.
- **Schrumpfen nach `minimumScaleFactor`:** „etwa 1.680–1.800 €“ auf dem Wert-Bildschirm passt mit 40 pt nicht in die Karte
  (Inter rechnerisch 381 statt 308 pt) und ist auf 32 pt verkleinert; mit SF Pro Rounded leicht kann es etwas größer bleiben.
- **ViewThatFits-Grenzfälle** (hängen an echten SF-Breiten): „Ich weiß nicht – alle Ausgaben zeigen“ und „Keine passt? Selbst
  eintragen“ passen rechnerisch nicht in eine Zeile und stehen untereinander; „Mein Ordner“ und der Umschalter Liste/Seiten
  passen knapp in eine Zeile; „In die Sammlung“ und „Echte Verkäufe“ nebeneinander.
- **Zeilenumbrüche mit Inter:** „Deutschland · 2006 · Prägezeichen A“ (Münze) und der Untertext „Name, Ausgabe und Wert in
  Sekunden.“ (Start) brechen um; mit SF könnten sie in eine Zeile passen.
- **Systemteile nachgezeichnet:** SF Symbols als einfache SVGs (Kamera, Pfeil ›), iOS-Stepper, Suchfeld, Listen-Abstände
  (Rand 16, Zeile 44), `DisclosureGroup` „Wie gerechnet?“ zugeklappt mit grauem Pfeil rechts, Auswahlwert „Wie das iPhone“
  grau mit Pfeilen, Diagramm-Achsen von Swift Charts (Werte rechts, Monate „Aug.“ …).
- **Preis-Karte im Ausgabe-Schritt:** die drei Zustands-Zellen (`showsConditionCells: true`) sind auch im Fall „Offen“ eingezeichnet;
  sie liegen bei dieser Scroll-Stellung unter der Knopfleiste.

# Ist-Stand Valtago (Nachbau, 15.12.2026)

HTML-Nachbauten der App **wie sie heute im Code steht** (hell, Deutsch), für einen Blindvergleich. Nichts verbessert.
Je Bildschirm: `N-name.html` (390×844, Statusleiste, kein Gerät drumherum) und `N-name.jpg` (Faktor 1, Qualität 85).
`uebersicht.jpg` zeigt alle acht klein nebeneinander. Erzeugt mit Node + Playwright; die Skripte liegen nicht im Repo.

Gemeinsam: Farben, Radius 20, Linien 1 pt `#ECEDF0` und Schatten 5 % aus `Sources/Style.swift` (`KWStyle`, `kwCard`,
`KWFilledButtonStyle`, `KWOutlineButtonStyle`, `KWSegmented`, `ValueBand` Z. 393). Schrift: SF-Stapel, auf Linux greift
Inter (auch für „SF Pro Rounded“). Inter läuft etwas breiter als SF, deshalb ist der Zeichenabstand leicht verringert.
Menüleiste: `KWShell` in `Views/RootView.swift` Z. 118–222 (roter Knopf über vier Reitern, roter Strich unter dem aktiven).
Texte aus `Resources/de.lproj/Localizable.strings` und dem Kern (`Packages/PhotoCore/.../de.lproj`).

| Datei | Folgt | Zustand |
|---|---|---|
| 1-start | `Views/StartView.swift` (ganz), `ViewfinderField` (`Style.swift` Z. 527) | Karte gewählt, 3 von 5 gratis, oben gescrollt |
| 2-ausgabe | `CardResultView.swift` Z. 89–107 + `header` Z. 154, `IdentityConfirmCard` (`PriceParts.swift` Z. 262), `EditionPicker`/`question` (`LeitbildParts.swift` Z. 195–299), `PriceBlock` Fall `.open` | unsicher erkannt, Frage 1 von 3; **um 230 pt gescrollt**, damit Frage und Ja/Nein zu sehen sind |
| 3-menue | `BinderView.swift` mit Ansicht „Seiten“: Filter, `BinderPage` Z. 355, `BinderSlot` Z. 382; Leiste `KWShell` | **um 420 pt gescrollt** (Suchfeld eingeklappt, Leiste mit Hintergrund) |
| 4-sammlung | `BinderView.swift` Kopf Z. 126, `valueHero` Z. 142, nächster Schritt, `FolderGrid` Z. 429 | Ansicht „Liste“, oben, Suchfeld sichtbar |
| 5-ergebnis | `CardResultView.swift` (`VerdictBand` `LeitbildParts.swift` Z. 8, `header` Z. 154, `PriceBlock` Fall `.estimate`, `ConditionCells`, `actionBar` Z. 285) | oben gescrollt |
| 6-profil | `ProfileScreen` + `SubscriptionReceipt` (`ValueView.swift` Z. 161/229) in `CoreSettingsView` (Kern, Liste „insetGrouped“) | ohne Abo |
| 7-wert | `ValueView.swift` Z. 8 ff., `StatTile` (Kern), `ValueHistoryCard` (`PriceParts.swift` Z. 335) | mit Kaufpreisen und 5 Monaten Marktpreis |
| 8-muenze | `CoinResultView.swift` (`header` Z. 100, `valueCard` Z. 182, `actionBar` Z. 261) | bestätigt, oben gescrollt |

## Wo geraten wurde

- **Beispieldaten erfunden** (keine echten Namen/Logos), Fotos als graue Flächen. Summen sind stimmig gerechnet, aber frei gewählt.
- **Ergebnis-Wert 10–16 € statt 38–52 €:** Nach `Valuation.basis` zeigt eine geschätzte Karte ab 20 € **keine Zahl und kein Wertband**
  („Kein belegter Preis“, Link zu verkauften Artikeln). Damit Spanne, Wertband und „KI-Schätzung, kein Händlerpreis“ überhaupt
  erscheinen, ist die Karte unter 20 € und als „Sammelkarte“ (ohne Preis-Datenbank) angenommen. Bei Scroll-Stellung oben liegen
  „KI-Schätzung …“, Erklärsatz und Quelle unter der Knopfleiste.
- **Scroll-Stellungen** von 2 und 3 sind gewählt (siehe Tabelle); die App öffnet oben.
- **ViewThatFits-Grenzfälle** (hängen an echten SF-Breiten): „Zustand schätzen“ steht über dem Gratis-Zähler statt daneben
  (rechnerisch passt die Zeile nicht); „Mein Ordner“ und der Umschalter Liste/Seiten passen nach Rechnung knapp in eine Zeile;
  „In die Sammlung“ und „Echte Verkäufe“ nebeneinander.
- **Systemteile nachgezeichnet:** SF Symbols als einfache SVGs, iOS-Stepper, Suchfeld, Listen-Abstände (Rand 16, Zeile 44),
  Kopfzeilen der Liste in Großbuchstaben, Auswahlwert „Wie das iPhone“ grau mit Pfeilen, Diagramm-Achsen von Swift Charts
  (Werte rechts, Monate „Aug.“ …) und Kürzung der Kachel-Zahlen („etwa 1.68…“, `minimumScaleFactor` 0,6).
- Urteils-Stempel: Rahmen und Drehung wie im Code; der Satz daneben bricht wegen des breiten Stempels in viele Zeilen (so im Code angelegt).
- Erkennungs-Sicherheit bei der Münze trägt den Text „Erkennung der Karte“ – so steht es im Code (`T("result.idConfidence")`).

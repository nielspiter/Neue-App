# Habgut: Bauplan jetzt / später / nie (Paket HG-0002)

- Datum: 6.12.2026
- Erstellt von: Zugang 2, Modell Opus 5.5
- Quellen-Stände: Leitbild und Inventar `docs/branche/zugang2/Habgut-leitbild-inventar.md` (Zweig
  `claude/zugang2-habgut-leitbild` @ `e2dafb8b`, PR 8; Leitbild **Home Contents**); Habgut heute `Apps/Habgut/APP.md`,
  `SOLL.md` (ganz gelesen) und alle Dateien in `Apps/Habgut/Sources` (`claude/project-thread-hebc7k` @ `6847b757`);
  EN-Prüfung `Apps/Habgut/docs/en-pruefung-2026-12-05.md` (`claude/zugang2-hg-0001` @ `e69c2466`, PR 22); Format
  `docs/branche/zugang2/Wiederwert-bauplan.md` (`claude/zugang2-wiederwert-a5` @ `3c1afc30`); Schalter-Vorbild
  `Apps/GainPlate/Sources/NewSurface.swift` (`hebc7k`).
- **Kein Bau vor dem 24.12.:** Dieser Plan ist nur die Vorlage. Habgut-Bau startet etwa am 24.12.2026.
- **Berichtigung zum Inventar:** Das Inventar (PR 8) hat die Habgut-Quelltexte nur dem Namen nach gesehen (dort
  Abschnitt 2 und Offene Punkte Nr. 5). Hier wurden sie gelesen. Mehreres, was dort „später“ oder „prüfen“ heißt, ist
  schon gebaut: Bericht nach Raum, Warengruppe oder Wert (`Export.swift`, `Export.Options.Grouping`, Test
  `testReportGrouping`), Einzel-PDF je Gegenstand (`ItemEditView.swift`, Text `edit.pdf`), Blättern per Pfeil
  (`ItemPager` in `ItemEditView.swift`), Duplizieren (`edit.duplicate`), mehrere Fotos je Gegenstand (`ItemPhoto` in
  `Models.swift`). Diese Zeilen stehen unten als „halten“.
- **Grenze:** Wie Home Contents einen Bildschirm genau anordnet, ist nur aus Store-Fotos vom 28.11. und Store-Text
  belegt (Inventar, Abschnitt 4 Nr. 2). Keine gemessenen Abstände oder Farben. Keine fremden Bilder ins Repo.

## 1 Kurzfassung

Methode wie GainPlate und Wiederwert: **Stufe 1 „nahe Fassung“** übernimmt die Aufgaben und die Reihenfolge des
Leitbilds, nie Aussehen, Wörter oder Namen (Nie-Liste im Inventar, Abschnitt 3). Neue Oberfläche nur hinter dem
Schalter `-newSurface`, ab Werk aus; keine Bilder davon in `screenshots.txt` (öffentliches Repo). Kern
(`Packages/PhotoCore`) bleibt unverändert; Wünsche an den Kern stehen nur als „später / Kern-Wunsch“.

Der Abstand zum Leitbild ist bei Habgut **klein**: Die meisten Bildschirme von Home Contents hat Habgut schon, oft mit
mehr Ehrlichkeit (Spanne, Herkunft je Wert, neutrale Versicherungs-Zeile). Echte Lücken sind nur: Schnell-Aufnahme
liegt versteckt, im Raum fehlt Suche und Datum, eine „kluge Liste“ für unsicher geschätzte Stücke fehlt, im Profil ist
der Abo-Abschnitt laut Prüfung verdeckt, ein falscher Satz im Sperr-Hinweis und 36 weitere englische Texte.

Reihenfolge „jetzt“ (Arbeitspakete, je 30–120 Min, jedes einzeln prüfbar; „HG-N“ = Paket N):

1. **HG-1 Schalter und Gestaltungswerte (60–90 Min).** `Apps/Habgut/Sources/NewSurface.swift` (Startargument
   `-newSurface YES`, ab Werk aus) und `Sources/Design/SurfaceStyle.swift` (Farben, Eckenradius, Abstände an einer
   Stelle). Vorbild GainPlate `NewSurface.swift` und `Design/SurfaceStyle.swift`. Nie-Liste eingebaut: Warnung
   „Garantie abgelaufen“ nicht als rotes Schild (heute `.foregroundStyle(.red)` in `ItemEditView.swift`, Z. 128–129),
   kein blaues Plus als einzige Handlungsfarbe. Test `NewSurfaceTests`.
2. **HG-2 Raum-Seite: Schnell-Aufnahme sichtbar, Suche und Datum im Raum (90–120 Min).** In `RoomDetailView`
   (`RoomsView.swift`) hinter dem Schalter: „Serienaufnahme“ als zweiter sichtbarer Knopf neben dem Raumfoto statt im
   eingeklappten Bereich `roomdetail.other` (`DisclosureGroup`); Suchfeld nur über die Einträge dieses Raums (nutzt
   `ItemSearch.results`); in `ItemRow` das Erfassungsdatum aus `Item.createdAt` mit eigenem Wort („erfasst am“, nie
   „added“). Test: Suche im Raum findet nur Einträge dieses Raums.
3. **HG-3 Kluge Liste „unsicher geschätzt“ (45–60 Min).** Neuer Fall in `ItemFilter` (`Search.swift`), passend zu
   `Item.isUnsureEstimate` (`Valuation.swift`, Z. 147). Heute gibt es diese Stücke nur als Zählung „Noch offen: …
   unsicher geschätzt“ (`open.unsure`). Menüeintrag nur mit Schalter. Test in `testSearchAndFilters` ergänzen.
4. **HG-4 Profil: Abo-Abschnitt nicht verdeckt (30–45 Min).** Mangel 2 der zweiten Prüfung in `SOLL.md` („Abo
   verwalten oder kündigen“ unter dem schwebenden Knopf). `ProfileScreen.swift` hat weder `.hidesShellScanButton()`
   noch einen unteren Rand (anders als `RoomDetailView` und `CheckView`). Nur App-Datei, kein Schalter nötig
   (Fehlerbehebung).
5. **HG-5 Sperr-Hinweis ohne fremden Satz (30 Min).** Fund aus PR 22: `profile.lock.unavailable` (DE und EN, Z. 253)
   endet mit dem Satz zur jährlichen Erinnerung. Hinweis: Dieselbe Fußzeile steht unter beiden Schaltern (Sperre und
   jährliche Erinnerung, `ProfileScreen.swift`), und auch `profile.safety.footer` enthält den Satz. Lösung so wählen,
   dass der Satz zur Erinnerung in beiden Fällen genau einmal erscheint und der Sperr-Hinweis nur von der Sperre spricht.
6. **HG-6 Englische Texte aus der Prüfung übernehmen (60 Min).** Die übrigen 36 Vorschläge aus PR 22 in
   `en.lproj/Localizable.strings`; bei `series.nocamera` laut Prüfung auch DE prüfen. Nach HG-5 (gleiche
   Datei).
7. **HG-7 Prüfen und vorzeigen (60–90 Min).** Selbstprüfung ohne Mac, CI grün, privater Bildlauf der nahen Fassung
   (nicht in `screenshots.txt`), Liste „Das bitte ansehen“ für Niels.

Summe etwa 6–8 Stunden. HG-1 vor HG-2 und HG-3; HG-5 vor HG-6 (gleiche Sprachdatei); HG-4 und HG-5 sind unabhängig
und auch ohne Schalter sinnvoll. HG-7 zuletzt.

## 2 Tabelle je Bildschirm

Nummern wie im Inventar (Abschnitt 2). Aufwand: S bis 45 Min, M bis 2 Std, L mehr als ein Paket. Ansicht = Datei in
`Apps/Habgut/Sources` auf `hebc7k`.

| Nr. | Leitbild zeigt (Belegstufe aus Inventar) | Habgut heute (Beleg) | Lücke | Aufw. | Vorschlag, Grund |
|---|---|---|---|---|---|
| H1 | Erster Start [nicht belegt] | Fragebogen, Plan, danach sofort Kamera (`HabgutApp.swift`, `core.wantsImmediateScan`; `PlanView.swift`) | keine; Preis fehlt in der Begrüßung (SOLL A2) | – | **jetzt** halten; Preis in der Begrüßung ist **Frage an den Inhaber** (Abschnitt 4) |
| H2 | Untere Leiste mit fünf Punkten [belegt] | vier Reiter und beschrifteter Kamera-Knopf (`RootView.swift`, `TabShell`) | gewollt | – | **nie** nachbauen; eigene Aufteilung mit Reiter Versicherung |
| H3 | Mehrere Wohnsitze [Menüname] | ein Haushalt (`SOLL.md` Vorlagen-Blatt: „bewusst weggelassen“) | fehlt | L | **später**, nur bei Bedarfsbeleg (Datenmodell `Room` bekäme eine Ebene darüber) |
| H4 | Liste der Räume [belegt] | Reiter Räume (`RoomsView`, `RoomRow` in `HomeView.swift` mit Anzahl, Belegen, „geprüft am“) | keine | – | **jetzt** halten |
| H5 | Raum: kleines Foto, Name, Wert, Hinzufügedatum, Suchfeld [belegt] | `RoomDetailView`: Summe, `ItemRow` mit Foto, Name, Herkunft, „fehlt noch“, Wert; Suche nur über alle Räume (`.searchable` in `RoomsView`); `Item.createdAt` vorhanden, nicht gezeigt | Suche im Raum, Datum | M | **jetzt** (HG-2), eigenes Wort statt „added“ |
| H6 | Neuen Ort anlegen [Menüname] | „Raum hinzufügen“ mit Raumart (`RoomsView`, `rooms.add`) | keine | – | **jetzt** halten |
| H7 | Schnell-Aufnahme, Kamera bleibt offen [belegt] | `SeriesCaptureView` gebaut, aber im eingeklappten Bereich „Andere Wege“ (`RoomsView.swift`, `DisclosureGroup`) | nur Sichtbarkeit | S | **jetzt** (HG-2); Raumfoto mit mehreren Vorschlägen bleibt Hauptweg |
| H8 | Gegenstand-Seite mit Pfeilen, Duplizieren, Bericht [belegt] | `ItemEditView`: Fotos oben, Name, Marke, Seriennr., Warengruppe, Anzahl, Zustand, Raum; Kaufdatum, Kaufpreis, Beleg, Garantie; Wert mit Herkunft; Einzel-PDF, Duplizieren; Blättern in `ItemPager` | keine (Inventar: „Pfeile prüfen“, sind gebaut) | – | **jetzt** halten; rote Ablauf-Warnung (Z. 128–129) in HG-1 auf eigene Warnfarbe |
| H9 | Gegenstand ändern [Menüname] | alles änderbar (`ItemEditView`) | keine | – | **jetzt** halten |
| H10 | Foto Vollbild, weitere Fotos [belegt] | weitere Fotos gebaut (`ItemPhoto`, `edit.photos.more`); jeder Eintrag aus dem Raumfoto bekommt das ganze Raumfoto | Ausschnitt je Gegenstand | L | **später / Kern-Wunsch** (steht in `APP.md`, „Wünsche an den Kern“) |
| H11 | Mehrere Kategorien, eigene anlegbar [belegt] | eine Warengruppe je Eintrag (`edit.category`, `ItemCategory`), Übersicht „Wo der Wert steckt“ (`CategoryBreakdown`) | mehrere, eigene | M | **später**: Raum und Warengruppe reichen für den Versicherer |
| H12 | Kluge Listen: Garantien, ohne Wert, ohne Ort [belegt] | Filter ohne Beleg, Wertsachen, ohne Wert, Garantie (`ItemFilter` in `Search.swift`); „unsicher geschätzt“ nur gezählt (`open.unsure`) | Filter „unsicher geschätzt“ | S | **jetzt** (HG-3) |
| H13 | Suche über alle Felder [belegt] | `ItemSearch`: Name, Marke, Seriennr., Notiz, Warengruppe, Raum | keine | – | **jetzt** halten |
| H14 | Berichte nach Ort, Kategorie, Wert, Garantie [belegt] | gebaut: `Export.Options.Grouping` (Raum, Warengruppe, Wert), Auswahl in `CheckView.swift`; Garantie als Filter | keine (Inventar: „später“, ist gebaut) | – | **jetzt** halten |
| H15 | Bericht mit Foto, Wert, farbiger Zwischensumme je Raum [belegt] | PDF nach Räumen mit Summen und Herkunft je Zeile (`Export.swift`) | Farbzeile gewollt nicht | – | **jetzt** halten; farbige Zwischensummen-Zeilen **nie** (Nie-Liste) |
| H16 | Einzelbericht mit großen Fotos [belegt] | Einzel-PDF je Gegenstand (`edit.pdf`), Bericht mit großen Fotos (`report.large`) | keine (Inventar: „später“, ist gebaut) | – | **jetzt** halten |
| H17 | Teilen / Export [Menüname] | PDF, Tabelle, Sicherung, Fotos als ZIP (`ShareBar` in `Pieces.swift`, `Export.swift`) | keine | – | **jetzt** halten |
| H18 | Einstellungen [Menüname] | `ProfileScreen` mit Kern `CoreSettingsView`; Abo-Abschnitt laut `SOLL.md` (zweite Prüfung, Mangel 2) vom Knopf verdeckt | Abschnitt verdeckt | S | **jetzt** (HG-4) |
| H19 | Sichern, Wiederherstellen [belegt] | Sicherungsdatei (`Backup.swift`, Test `testCorrectedListOpensCompletelyOnSecondDevice`), stille Sicherung beim Verlassen (`LockedRoot` in `HabgutApp.swift`) | keine | – | **jetzt** halten; Test auf zwei echten iPhones bleibt offen (`SOLL.md` Abschnitt 0) |
| H20 | Code-Sperre [belegt] | `Lock.swift`, Ebene über `CoreRoot` (`HabgutApp.swift`); deckt laut `APP.md` und SOLL P5 Kamera und Bezahlseite nicht ab; Sperr-Hinweis mit fremdem Satz (PR 22) | Text; Sperre über alles | S / L | **jetzt** Text (HG-5); **später / Kern-Wunsch** Sperre im Kern |
| H21 | Abgleich iPhone und iPad über iCloud oder WLAN [belegt] | nein, Sicherungsdatei weitergeben (`SOLL.md`: „bewusst später“) | fehlt | L | **später**; erst Datei-Weg bewähren |
| H22 | Freischalten-Seite, Einmalkauf, 25 Gegenstände gratis [nicht belegt als Bildschirm] | Bezahlseite des Kerns; laut `APP.md` Abo Jahr 35,99 €, Monat 4,99 €, 7 Tage gratis, 5 Raumfotos gratis | anderes Modell | – | **Frage an den Inhaber**, hier nicht entschieden (Abschnitt 4) |
| H23 | Abgleich mit Versicherungssumme [bei Leitbild nicht belegt] | Reiter Versicherung, neutral (`CheckView`) | – | – | **jetzt** halten (eigener Vorsprung) |
| H24 | Schadensfall [bei Leitbild nicht belegt] | `ClaimView`: Datum, Stücke antippen, PDF mit Polizei-Liste | – | – | **jetzt** halten (eigener Vorsprung) |
| H25 | Beleg auslesen [bei Leitbild nicht belegt] | `ReceiptReader`, nur auf dem iPhone | – | – | **jetzt** halten |
| H26 | (kein Leitbild-Bildschirm) Englische Texte | 372 EN-Texte geprüft, 37 Vorschläge (PR 22) | 37 Zeilen | S | **jetzt** (HG-5, HG-6) |

## 3 Behalten: Abläufe, die Habgut hat und das Leitbild nicht

In der nahen Fassung unverändert; höchstens die Gestaltungswerte aus HG-1 wirken mit.

| Ablauf | Ansicht heute | Vorschlag | Grund |
|---|---|---|---|
| Raumfoto → Abhak-Liste mit bis zu 25 Vorschlägen, nur sicher Erkanntes vorab angehakt | `RoomResultView`, Test `testBulkConfirmNeverTakesUnsureItemsIntoList` | **behalten** | Hauptunterschied zum Leitbild (dort alles von Hand) |
| Wert als Spanne mit Herkunft (eigene Angabe, KI-Schätzung, laut Beleg), Summen mit „etwa“ | `Valuation.swift`, `SourceTag`/`TotalsBlock` in `Pieces.swift`, Test `testNoFalsePrecision` | **behalten** | Ehrlichkeit; Leitbild zeigt Einzelwert |
| Liste neutral neben der Versicherungssumme, kein Urteil | `CheckView` | **behalten** | Sperrfehler-Schutz laut `SOLL.md` |
| Schadensfall-Modus mit Polizei-Liste | `ClaimView` | **behalten** | eigener Vorsprung |
| Export und Sicherung immer frei | `Export.swift`, `Backup.swift` (keine Abo-Prüfung, SOLL F1) | **behalten** | ehrliche Bezahlseite, größter Ärger bei Sortly |
| Ein nächster Schritt auf der Übersicht | `NextStep.swift`, Test `testNextStepOrder` | **behalten** | Messlatte A14 |
| Garantie-Erinnerung, jährliche Erinnerung | `WarrantyReminder` in `Search.swift`, `Yearly` in `ProfileScreen.swift` | **behalten** | Leitbild zeigt nur „abgelaufen“ |
| Fragebogen und Zustimmung vor dem ersten Foto, kein Konto | Kern, Texte im Rezept (`Recipe.swift`) | **behalten** | Datenregel: Nutzerdaten nur auf dem iPhone |

## 4 Offene Punkte

1. **Fragen an den Inhaber (Bezahlseite und Preise, hier nicht entschieden):**
   - Das Leitbild verkauft einmalig (6,99 €, gratis bis 25 Gegenstände, Inventar Nr. 22); Habgut hat laut `APP.md` ein
     Abo (35,99 € Jahr, 4,99 € Monat, Entscheidung 28.11.). Das Inventar (Abschnitt 4 Nr. 3) vermerkt eine Gegenstimme.
     Frage: Bleibt es beim Abo, oder soll das vor dem Bau noch einmal angesehen werden?
   - Der Preis steht erst auf der Bezahlseite, nicht in der Begrüßung (`SOLL.md`, A2 offen). Frage: Soll der Preis
     schon vorher genannt werden?
   - Soll die nahe Fassung in TestFlight ab Werk eingeschaltet sein (wie bei GainPlate, `NewSurface.testDefault`) oder
     nur über das Startargument?
2. **Baubeginn etwa 24.12.:** Bis dahin nichts bauen. HG-4 und HG-5 sind Fehlerbehebungen ohne Schalter und könnten
   auf Wunsch früher kommen.
3. **Leitbild-Belege dünn:** Store-Seiten von Home Contents waren nicht abrufbar (Inventar, Abschnitt 4 Nr. 1, 2, 6).
   Vor HG-2 nicht nötig, da nur Aufgaben übernommen werden; keine fremden Bilder ins Repo.
4. **Nicht in diesem Plan, schon anderswo offen:** Freigabe-Lauf mit verdeckten Raumfotos (`SOLL.md`, Mangel 1),
   Datenblatt-Test `Tests/DataSheetTests.swift` (Mangel 3), echte Beispielfotos statt gezeichneter Symbole (Mangel 4),
   Name und Anschrift in `docs/habgut/privacy.html` (`APP.md`, „Offen für Niels“).
5. **Kern-Wünsche an Zugang 1** (keiner blockiert HG-1 bis HG-7; alle stehen schon in `APP.md`):
   - Sperre per Face ID im Kern, damit sie auch über Kamera und Bezahlseite liegt (H20).
   - Ein Foto je erkanntem Gegenstand als Ausschnitt aus dem Raumfoto (H10).
   - „Neu schätzen“ für einen Eintrag mit geänderter Marke (Text-Modus ohne Foto).
   - A21 Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (Stand laut `APP.md`; vor dem Bau prüfen, ob schon
     im Kern).

---

Zusammenfassung:
Habgut liegt schon nah am Leitbild Home Contents; viele Punkte, die das Inventar „später“ nannte, sind gebaut.
Sieben Pakete (HG-1 bis HG-7, je 30–120 Min, zusammen etwa 6–8 Stunden), neue Oberfläche hinter `-newSurface`, ab Werk aus, Kern unverändert.
Später: Wohnsitze, iCloud-Abgleich, mehrere Kategorien, Ausschnitt je Gegenstand und Sperre über alles (Kern); nie: Leiste und Wörter des Leitbilds, farbige Zwischensummen.
Bezahlmodell und Preis in der Begrüßung bleiben Fragen an Niels; Baubeginn etwa 24.12.

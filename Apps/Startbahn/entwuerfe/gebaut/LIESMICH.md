# Nachbildung der eingebauten Bildschirme (ohne Mac)

HTML-Nachbildungen der sechs Bildschirme von Avinota, so wie der Swift-Code sie zeichnet (Stand: Swift-Quellen in
`Apps/Startbahn/Sources`, angepasst an Commit c3b9fdb9: ein Akzent Grün #2F7A14, Verspätung und Geld neutral in Tinte, Knöpfe als Kapsel bzw. Textverweis, Treffer als Zeile, Ziffern ohne Striche, Stand als Punkt + Wort, „Jetzt fordern“, Eingabe mit feiner Linie, Erdlinie 3 pt, Jahr-Umschalter, „Überblick“ im Ich-Reiter). Größe 390 × 844 pt (iPhone 14/15), helle Ansicht, Deutsch, Beispielflüge aus `DemoData`
mit „heute“ = Di., 15.12.2026.

| Datei | Bildschirm | Zustand |
|---|---|---|
| `start.html/.png` | `FlightsView` | oben gerollt; Abflugtafel und „Zuletzt geflogen“ laufen unten aus dem Bild |
| `add.html/.png` | `AddFlightView` (mit Knopf „Bordkarte scannen“) | „LH400“ eingegeben, Tageskarte „Morgen“ gewählt, Treffer gezeigt (Grundzustand wäre leer, ohne Treffer) |
| `detail.html/.png` | `FlightDetailView` | LH 400 (Ankunft +15 min, Zubringer, Kennzeichen); vom Start aus geöffnet |
| `rechte.html/.png` | `RightsView` | Liste der prüfbaren Flüge, 500 € offen |
| `logbuch.html/.png` | `LogbookView` | Jahr 2026, ohne Plus |
| `ich.html/.png` | `ProfileView` + `CoreSettingsView` (Kern) | oben gerollt, ohne Plus |

Gemeinsam: `taktlinie.css` (Palette, Typo, FieldLabel, SectionRow, PageTitle, SampleTag, Stamp, OutlineTag, TableRow,
BlockButtonStyle, FlapText mit Zweistrich-Doppelpunkt, BoardingPass/FlightPass mit Perforation und Kerben),
`common.js` (Statusleiste, Menüleiste aus `RootView.bar`, FlapText-Ziffern). Bilder neu erzeugen:
`node Apps/Startbahn/entwuerfe/gebaut/render.js` (optional Namen, z. B. `… render.js start ich`).

Schriften: Onest (Regular, SemiBold) und Outfit (Light, Medium) direkt aus `Resources/Fonts`, keine Netzverbindung nötig.
Nur die Systemschrift SF Pro (Statusleiste, „Zurück“, im Profil Fußzeilen, Abo-Überschrift und Abo-Band) ist durch Inter von Google Fonts ersetzt.

## Berechnet wie im Code
Zeiten in Ortszeit des Flughafens (LH 400 an 12:55 New York, erwartet 13:10), Umstieg Frankfurt 110 min → 45 min Weg,
Gateschluss 20 min, Puffer 45 min = „gut“, Achse maßstäblich (Punkte bei 0 / 40,9 % / 81,8 %); Rechte nach `Eu261.evaluate`
(EW 9581: 1.458 km, +3 h 41 min, Grund offen → 250 €; LX 1571 annulliert, 2 Tage vorher → 250 €; LH 400 erscheint in
„Rechte“, weil die Ankunft genau 15 min später ist); Logbuch nur geflogene Flüge 2026 (3.763 km, „2 Flüge · 6 h in der Luft“, Erdlinie 9,39 %, Striche bei 5,75 % und 9,39 %).

## Wo geraten werden musste
- **SwiftUI-Standardwerte:** Zeilenhöhe der Schriften (CSS `line-height: normal`), Standardabstand 8 pt in `HStack`
  (PageTitle + „Beispiel“), Schattenweichheit (`radius 10` als CSS-Unschärfe 20 px), „continuous“-Ecken als normale Rundung.
- **Systemteile:** Statusleiste (47 pt), Navigationsleiste im Detail (44 pt, „‹ Zurück“, weil der Startbildschirm keinen
  Titel hat), Home-Balken 34 pt, Menüleiste 6 + 50 + 34 pt.
- **SF-Symbole** (airplane, magnifyingglass, scalemass, book.closed, person, calendar, barcode.viewfinder, Profil-Symbole) sind von Hand
  nachgezeichnet, nur ähnlich.
- **Profil („Ich“):** iOS-Liste „insetGrouped“ auf `Palette.paper`, Zeilen weiß. Ränder (20 pt außen, 16 pt innen) und
  Abschnittsabstände (35 pt) sind übliche iOS-17-Werte, nicht gemessen. Angenommen: `.font(Onest 16)` wirkt auf Zeilen und
  Knöpfe, aber nicht auf Fußzeilen und die Kern-Überschrift „ABO“ (bleiben Systemschrift 13, Großbuchstaben); das Abo-Band
  setzt seine Schrift selbst (System). Symbole, Schalter und Knöpfe in Akzentfarbe (wegen `.tint`), Auswahlwerte grau.
- **Datumsformate** wie Apple sie für Deutsch liefert („Mi., 16. Dez.“, „Mittwoch, 16.12.“, „Sa., 13. Juni“) angenommen.
- **Tageskarten:** „Heute“ an den linken Rand gerollt (`scrollTo(.leading)`), „Gestern“ dadurch verdeckt.

## Auffällig beim Nachbauen (für den Code, nicht geändert)
- Im Profil zeigt der Abo-Block des Kerns „Auswertungen gehören zu Premium“ (Text für Foto-Apps) – passt nicht zu Avinota.

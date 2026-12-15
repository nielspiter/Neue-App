# Lücken laut Video-Recherche: Lowtag (Preiswacht)

Stand **14.12.2026** · ausgewertet: **45 Videos** (idealo = Marktführer, dazu Keepa und Geizhals) · Quellen: `docs/leitbild/videos/Preiswacht/`
(ZUSAMMENFASSUNG.md, BILDSCHIRME.md, Zweig `claude/project-thread-cznay1`) · Abgleich mit SOLL.md, LEITBILD.md, `Sources/**`, `de.lproj`.
Hinweis: Die Video-Auswertung ist maschinell erstellt. Angaben zu Keepa/Geizhals stammen fast nur aus Web/Browser, nicht aus deren Apps.
Grenze für uns: kein eigener Server; Preise holt das iPhone selbst von der gespeicherten Shop-Seite.

## 1. Funktionen und Bedienwege des Marktführers

| Funktion / Bedienweg (Video) | Bei uns? (Datei) | Wichtigkeit | Empfehlung |
|---|---|---|---|
| Menüleiste unten, 5 Reiter (idealo V1/V20) | teilweise: 3 Reiter + Plus in der Mitte (`Views/RootView.swift`) | mittel | eigene bessere Lösung: weniger Reiter genügen, weil es keinen Katalog und keine Deals gibt. |
| Suchfeld mit Produktkatalog (B1) | nein | hoch (bei idealo) | bewusst weglassen: Katalog braucht Server; unser Weg ist Foto, Link oder Hand-Eingabe. |
| Barcode-Scanner im Laden (B1, Weg 1) | nein; dafür Foto vom Preisschild (`Views/AddWatchView.swift`) | mittel | eigene bessere Lösung: Barcode nützt ohne Katalog nichts, das Foto liest Name, Preis und Laden. |
| Startseite mit Deals, Storys, Vorschlägen (B1) | nein | niedrig | bewusst weglassen: Nutzer klagen über Werbe- und Deals-Flut (LEITBILD 4). |
| Angebotsliste mehrerer Shops, günstigster oben (B5) | nein: eine Wache hat nur einen Shop-Link (`Models.swift`, `Watch.urlString`) | hoch | übernehmen: mehrere Links je Produkt, günstigster oben (steht schon als P2 im SOLL). |
| Preisverlauf als Diagramm (B6) | ja: „Preistreppe“ (`Views/WatchDetailView.swift`, `PriceStairs`) | hoch | eigene bessere Lösung behalten (Stufen + gelbes Zielband). |
| Zeitraum-Knöpfe 1M/3M/1J/Max (B6, Geizhals B18) | nein | mittel | übernehmen: drei Knöpfe (1 Monat, 3 Monate, Alles) über der Treppe. |
| Finger über Kurve: Datum + Preis (B6) | nein | mittel | übernehmen: mit `chartXSelection` (iOS 17) ohne Zusatz-Bibliothek. |
| Kennzahlen Durchschnitt / Tiefster / Höchster „vor X Tagen“ (B6) | teilweise: nur „Tiefster“ (`WatchDetailView.swift`, `priceBlock`) | hoch | übernehmen: drei Zahlen aus unseren eigenen Messpunkten. |
| Trend „fallend“ mit Pfeil (B6) | ja (`Views/Brand.swift`, `TrendMark`) | mittel | behalten. |
| Schutz vor Schein-Rabatten durch Verlauf (Empf. 5) | nein | hoch | eigene bessere Lösung: Satz „Heute 12 % über Ihrem Durchschnitt“ statt nur Diagramm. |
| Wunschpreis mit Knöpfen −5/−10/−15 % (B7) | teilweise: −10 % wird automatisch vorgeschlagen (`Models.swift`, `suggestedTarget`) | hoch | übernehmen: drei Prozent-Knöpfe, spart Tippen auf der Zifferntastatur. |
| Ersparnis live beim Eintippen (B7) | teilweise: „Noch X € bis zu Ihrem Preis“ erst danach (`WatchDetailView.swift`) | mittel | übernehmen: unter dem Feld sofort „= 45 € günstiger als heute“. |
| Schalter „inkl. Versand“ (B7, B19; größte Beschwerde) | nein: Hinweis „Versand nicht eingerechnet“ (`de.lproj`, `detail.disclaimer`) | hoch | übernehmen: Feld „Versand“ je Wache, Alarm prüft Preis + Versand. |
| Laufzeit des Alarms (Geizhals, Keepa) | nein | niedrig | bewusst weglassen: Wache läuft bis zum Löschen; Frist gibt es bei „Gekauft“. |
| Verfügbarkeit / „lieferbar“ (B19) | nein | mittel | übernehmen (später): `availability` aus den Shop-Daten lesen, Alarm nur bei lieferbar. |
| Alarm per E-Mail, Telegram, RSS (B11, B19) | nein: nur Mitteilung am iPhone (`WatchService.swift`) | niedrig | bewusst weglassen: bräuchte Server; Keepa-Web-Push gilt als unzuverlässig (V27). |
| Mitteilungs-Nutzen erklären + Warnbox, wenn Mitteilungen aus (B2, V20) | teilweise: Abfrage nach dem ersten Sichern, Schalter im Profil (`AddWatchView.swift`, `ProfileView.swift`) | hoch | übernehmen: gelbe Warnzeile in der Wache-Liste mit Knopf zu den iPhone-Einstellungen. |
| Mitteilungsarten einzeln schalten (B4) | teilweise: ein Schalter (`ProfileView.swift`) | niedrig | bewusst einfach lassen: wir haben nur zwei Arten (Wunschpreis, Frist). |
| „Zuletzt geprüft vor 52 Min.“ (Keepa B10) | teilweise: wird gespeichert, aber nicht gezeigt (`Models.swift`, `lastCheck`) | mittel | übernehmen: schafft Vertrauen, kostet eine Zeile. |
| Merkzettel-Liste mit Preis (B8) | ja: Wache-Liste (`Views/WatchListView.swift`) | hoch | eigene bessere Lösung behalten (sortiert nach Nähe zum Wunschpreis). |
| Eigene Unterlisten „+ Neue Liste“ (B8) | nein | niedrig | bewusst weglassen bis mehr als ca. 15 Wachen üblich sind. |
| Produktvergleich bis 3 Geräte (B8) | nein | niedrig | bewusst weglassen: ohne Katalog keine technischen Daten. |
| Wunschliste: Gesamtpreis + günstigste Shop-Aufteilung (B20) | nein | niedrig | bewusst weglassen: Zielgruppe plant Einzelkäufe; höchstens später eine Summe. |
| Liste teilen / exportieren (B20) | teilweise: nur Erstattungs-Text teilen (`BoughtView.swift`, `ClaimButton`) | niedrig | später: Liste als Text teilen. |
| Notiz je Alarm („Memo“, B11) | nein | niedrig | übernehmen, wenn Platz: ein freies Textfeld genügt. |
| Wieder melden bei neuem Tiefstand (Keepa „rearm“) | ja: meldet erneut nur bei noch tieferem Preis (`Models.swift`, `PriceRules.alert`) | mittel | behalten. |
| Ohne Konto nutzbar (Keepa Gast, Geizhals lokal) | ja, sogar ganz ohne Konto (`DataSheetView` in `ProfileView.swift`) | hoch | behalten, im Store als Vorteil nennen. |
| Konto + Abgleich zwischen Geräten (B3, B4) | nein | mittel | später über die iCloud des Nutzers (SOLL 9), kein eigenes Konto. |
| Hinweis beim Wechsel zum Shop (Empf. 8) | teilweise: Knopf „Im Shop öffnen“ (`WatchDetailView.swift`) | niedrig | übernehmen: kleiner Satz „Kauf und Lieferung laufen über den Shop“. |
| Bezahlseite | eigen: Abo 1,99 €/Monat, 3 Wachen gratis (SOLL 8); idealo/Geizhals kostenlos, Keepa 29 €/Monat | hoch | ehrlich bleiben: Gratis-Teil muss allein schon nützlich sein. |

## 2. Top 5 Verbesserungen (SwiftUI, ohne Server)

1. **Versandkosten einrechnen.** Neues Feld `shipping: Double?` in `Watch` (`Sources/Models.swift`, leichte Speicher-Erweiterung, da optional).
   Feld „Versand“ in `Sources/Views/AddWatchView.swift` (Formular) und `Sources/Views/WatchDetailView.swift` (unter dem Wunschpreis); `PriceRules.alert`
   und `gap` vergleichen Preis + Versand. Wenn die Shop-Seite es mitliefert, Versand aus `shippingDetails.shippingRate` lesen (`Sources/PriceFetcher.swift`).
   Text `detail.disclaimer` anpassen. Grund: häufigste Beschwerde gegen idealo (V23), Geizhals hat es als Standard (V40, V48).
2. **Wunschpreis mit einem Tipp.** Drei Knöpfe „−5 %“, „−10 %“, „−15 %“ unter dem Feld Wunschpreis in `AddWatchView.swift` (`form`) und
   `WatchDetailView.swift` (`targetBlock`), dazu live „= X € unter heute“. Grund: idealo-Kernweg (B7, V20).
3. **Zahlen gegen Schein-Rabatte.** In `Models.swift` neue Regeln `average`, `highest`, `daysSince(lowest)`; in `WatchDetailView.swift` eine
   Zeile „Ø · Tiefster vor X Tagen · Höchster“ und den Satz „Heute X % unter/über Ihrem Durchschnitt“ (ab 3 Messpunkten, Text „seit Sie wachen“).
   Grund: idealo B6 zeigt genau das; Bewertungen loben den Verlauf gegen Lockangebote. Neue Texte DE + EN (`scripts/check_strings.py`).
4. **Preistreppe zum Anfassen.** In `PriceStairs` (`WatchDetailView.swift`): `chartXSelection` zeigt beim Wischen Datum + Preis an der Stufe;
   drei Zeitraum-Knöpfe (1 M, 3 M, Alles) filtern `sortedMarks`. Treppe und Zielband bleiben (eigene Diagrammart).
5. **Mitteilungen sichtbar machen.** In `Sources/Views/WatchListView.swift` (`header`) eine gelbe Warnzeile, wenn Mitteilungen aus sind
   (`UNUserNotificationCenter`-Einstellungen), mit Knopf zu `UIApplication.openNotificationSettingsURLString`; in `WatchRow` und
   `WatchDetailView` „Zuletzt geprüft vor X Min.“ aus `lastCheck`. Grund: idealo V20 (Warnbox), Keepa B10 (Aktualität); ohne Mitteilung kein Nutzen.

Danach: mehrere Shop-Links je Wache (SOLL P2) und „lieferbar“ aus den Shop-Daten.

## 3. Bildschirme

**Fehlen bei uns (bewusst):** Suche + Trefferliste und Barcode (B1), Deals-Startseite und Deals-Raster (B1, B14), Login (B3),
Profi-Finder und Datentabellen (B12, B13), Wunschlisten-Optimierer (B20), Produktvergleich (in B8), Tracking-Tabelle im Web (B15).
Grund: alle setzen einen Katalog, einen Server oder ein Konto voraus.
**Fehlen bei uns (sollten kommen):** Angebotsliste mehrerer Shops je Produkt (B5, Teil „Angebote“), Mitteilungs-Hinweis (aus B2/B4).
**Nur bei uns:** „Hinzufügen“ mit Foto / Link / Hand (`AddWatchView.swift`), „Gekauft“ mit Nachkauf-Wache und Erstattungs-Text
(`BoughtView.swift`), Datenblatt (`ProfileView.swift`).

Prüfung „mindestens 3 von 6 Aufbau-Punkten anders“ (H = Hauptelement, A = Anordnung, D = Diagrammart, K = Knöpfe, G = Gruppierung, B = Bildschirm-Aufteilung):

| Unser Bildschirm ↔ Marktführer | H | A | D | K | G | B | anders |
|---|---|---|---|---|---|---|---|
| Wache-Liste ↔ Startseite/Merkzettel (B1, B8): riesiger „Nächster Treffer“ statt Suchfeld/Karten; Hero + schmale Zeilen; Treppe + Pegelbalken statt kein Diagramm; keine Knöpfe je Zeile statt 4; Gruppe „am nächsten dran“ statt Unterlisten; Vollbild-Liste wie idealo | x | x | x | x | x | – | **5/6** |
| Wache-Detail ↔ Produktseite + Preisverlauf (B5, B6): Preis groß statt Bild + Shopliste; eine Seite statt Reiter; Stufen + Zielband statt Linie; „Jetzt prüfen / Preis eintragen / Gekauft“ statt „Zum Shop“ je Händler; Messpunkte nach Zeit statt Händler | x | x | x | x | x | x | **6/6** |
| Wunschpreis im Detail ↔ Preiswecker-Fenster (B7): beides Eingabefeld; eingebettet mit Pegelbalken statt Pop-up; speichert ohne Knopf | – | x | x | x | – | x | **4/6** |
| Hinzufügen ↔ Suche/Barcode (B1, B5): drei Wege statt Suchfeld; Formular statt Trefferliste; eigene Schalter | x | x | – | x | x | – | **4/6** |
| Gekauft ↔ (kein Gegenstück) | – | – | – | – | – | – | eigen |
| Einstieg ↔ Abfragen + Login (B2, B3): Nutzen + Fokus-Frage statt Cookies/Tracking/Konto; kein Login | x | – | – | x | x | – | **3/6** |
| Ich/Profil ↔ Mein idealo (B4): Datenblatt oben statt Konto-Mail; sonst gleiche Liste mit Pfeilen und Schaltern (Kern `CoreSettingsView`) | x | – | – | – | x | – | **2/6** |

**Ergebnis:** 5 von 6 Bildschirmen erfüllen die Regel. **Profil liegt mit 2/6 darunter.** Vorschlag ohne Kern-Änderung: in `ProfileView.swift`
die Zahl „Gespart“ groß als Kopf (statt in der Fußzeile) und darunter die Zahlen „Auf Wache / Gekauft“ als kleine Pegelbalken
→ Anordnung und Diagrammart anders = 4/6. Einstieg liegt knapp auf 3/6 (Fragebogen kommt aus dem Kern), dort nichts verschlechtern.

**Lücken gesamt:** 25 Zeilen „nein“ oder „teilweise“ in Tabelle 1: 9 jetzt übernehmen (Top 5), 4 später übernehmen, 12 bewusst weglassen
oder eigene Lösung;
dazu 1 Bildschirm unter der 3-von-6-Grenze (Profil).

# Bildschirm-Katalog aus Videos: Paketlotse

Grundlage: 23 Video-Auswertungen (video-NN-*.md). Geschrieben von Claude aus den vorhandenen Auswertungen, 15.12.2026 (ohne neue Gemini-Aufrufe). Vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

**Zuordnung der Videos:**
- **Nr. 1 pkge (Leitbild):** Video 2, 3, 4. Video 2 und 3 sind KI-erzeugte Besprechungen aus Archivbildern ohne ein einziges App-Bild (nur Ton). Video 4 zeigt ausschließlich die Webseite `pkge.net` (Werbefilm, ohne Datum). **Die pkge-App selbst ist in keinem Video zu sehen.**
- **Nr. 2 Parcel (Ivan Pavlov):** Video 5, 6, 7 (nur der Parcel-Teil), 10, 19. Fassungen: Video 10 (Version 7.15.6, Bilder mit Daten Januar 2022), Video 7 (2022), Video 5 (ohne Fassung, Oktober-Daten), Video 6 (November 2023, deutsch), Video 19 (Januar 2025, französisch, neueste Fassung).
- **Nr. 3 17TRACK:** App: Video 27 (Android, Stand Juli 2019), Video 22 (iOS, Version 3.1.6891, nur App-Store-Bilder), Video 28 (Android, Mai 2025, neueste Fassung). Webseite: Video 14 (Januar 2021, Konto), Video 20 (2022, Dienst-Unterseite UPS), Video 13 (ohne Datum), Video 25 (August 2024).
- **Aussortiert (falsches Produkt):** Video 7 Teil *Deliveries* (Junecloud), Video 11, 12, 15 (*Deliveries* von Junecloud), Video 8 (*Deliveries Package Tracker* von Oliver Reiss, Android), Video 16 (Post App der Österreichischen Post), Video 17 (myDPD), Video 18 (AfterShip), Video 21 (17TRACK-Händler-App für Shopify: gleicher Anbieter, aber ein Werkzeug für Shop-Betreiber, nicht die Verbraucher-App). Diese Videos fließen nicht in den Katalog ein.
- **Hinweis zur Nr. 3:** Die Video-Köpfe 20–28 nennen 17TRACK als Nr. 3. `koordination/entscheidungen/paket.md` (14.12.2026) nennt als zweiten Abgleich „Paket - Paketverfolgung App“. Zu dieser App gibt es keine Auswertung. Hier gilt die Zuordnung der Video-Köpfe.

Schreibweise der Belege: „V5 (10:04)“ = Video 5, Zeitmarke 10:04. „Tipps ab Start“ zählt ab geöffneter Sendungsliste der App.

---

## Übersicht

| Nr. | App | Name | Zweck in 1 Satz | Erreichbar über | Belege Video-Nr. |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **B1** | Nr. 1 pkge (Web) | Startseite `pkge.net` | Suchfeld für eine Sendungsnummer mit Liste der unterstützten Dienste. | Browser | V4 |
| **B2** | Nr. 1 pkge (Web) | Ergebnis- und Detailseite | Hauptstatus, Eckdaten, E-Mail-Benachrichtigung und Verlauf einer Sendung. | B1 → Suche | V4 |
| **B3** | Nr. 1 pkge (Web) | Paketdienst-Auswahl „DELIVERY SERVICES“ | Erkannten Dienst von Hand korrigieren, nach Erdteil gefiltert. | B2 → „Edit“ | V4 |
| **B4** | Nr. 2 Parcel | Willkommen „Welcome to Parcel“ | Einmalige Startseite mit drei Vorteilen und Startknopf. | Erster App-Start | V10 |
| **B5** | Nr. 2 Parcel | Sendungsliste „Deliveries“ / „SENDUNGEN“ | Einzige Hauptseite: alle Sendungen mit Name, Status, Liefertag, Tageszähler. | App-Start | V5, V6, V7, V10, V19 |
| **B6** | Nr. 2 Parcel | Filter „Deliveries filter“ | Liste auf alle, aktive, kürzliche oder abgeschlossene Sendungen einschränken. | B5 → Titel-Mitte | V5 |
| **B7** | Nr. 2 Parcel | Sendung hinzufügen | Nummer eingeben, einfügen oder scannen; Dienst wird erkannt; Name; „Done“. | B5 → „+“ | V5, V6, V7, V10 |
| **B8** | Nr. 2 Parcel | Paketdienst-Liste („Carrier“) | Dienst von Hand wählen, wenn die Erkennung nicht passt. | B7 → „Carrier“ | V5, V10 |
| **B9** | Nr. 2 Parcel | Sendungs-Detail | Kopf mit Name, Nummer, Dienst; Zeitleiste; Kartenvorschau. | B5 → Zeile | V5, V6, V10, V19 |
| **B10** | Nr. 2 Parcel | Optionen-Menü „…“ | Bearbeiten, Webseite, Karte, als geliefert markieren, Kundendienst, Teilen, Löschen. | B9 → „…“ | V19, V5 |
| **B11** | Nr. 2 Parcel | Karte | Wegpunkte und Route der Sendung auf einer Karte. | B9 → Kartenvorschau bzw. B10 → „Find on Map“ | V10, V5 |
| **B12** | Nr. 2 Parcel | Einstellungen | Konto, Premium-Optionen, Zusatz-Optionen, Hilfe. | B5 → Zahnrad oben links | V5, V6, V7 |
| **B13** | Nr. 2 Parcel | Tageszähler und Sortierung | Was die Zahl in der Zeile zählt und wie die Liste sortiert ist. | B12 → „Day counter“ / „Sort by“ | V5, V7 |
| **B14** | Nr. 2 Parcel | Kalender-Anbindung | Liefertage in einen Kalender übernehmen. | B12 → „Calendar integration“ | V5, V6, V19 |
| **B15** | Nr. 2 Parcel | Amazon-Anbindung | Amazon-Bestellungen automatisch übernehmen. | B12 → „Amazon Integration“ | V5, V6, V7, V19 |
| **B16** | Nr. 2 Parcel | App-Symbol | Eines von 10 App-Symbolen wählen. | B12 → „App Icon“ | V5, V7 |
| **B17** | Nr. 2 Parcel | Web-Zugang | Sendungen im Browser am Rechner ansehen (Premium). | Browser | V7, V19 |
| **B18** | Nr. 2 Parcel | Mitteilung, Live-Aktivität, Widget | Status außerhalb der App auf Sperr- und Home-Bildschirm. | System | V10 |
| **B19** | Nr. 3 17TRACK | Zustimmung beim ersten Start | Nutzungsbedingungen und Datenschutz annehmen. | Erster App-Start | V28 |
| **B20** | Nr. 3 17TRACK | Anmeldung / Registrierung | Google, E-Mail, weitere Konten oder „Skip“. | B19 → „I agree“ | V28 |
| **B21** | Nr. 3 17TRACK | Willkommen „Welcome“ (iOS) | Leere Startseite mit Knopf „Add number“. | Erster Start ohne Sendungen | V22 |
| **B22** | Nr. 3 17TRACK | Sendungsliste „Track“ | Liste mit Status-Filtern und rundem „+“-Knopf. | Reiter „Track“ | V27, V28, V22 |
| **B23** | Nr. 3 17TRACK | Zwischenablage-Hinweis „Add shipment“ | Kopierte Nummer mit einem Tipp verfolgen. | Automatisch beim Öffnen von B22 | V28, V22 |
| **B24** | Nr. 3 17TRACK | Nummer hinzufügen „Add number(s)“ | Nummer, Dienst, Notiz, Kategorie, „TRACK“. | B22 → „+“ | V27, V28 |
| **B25** | Nr. 3 17TRACK | Paketdienst-Liste „Carrier list“ | Dienst von Hand aus langer Liste wählen. | B24 → „Auto-detect carrier(Optional)“ bzw. B28 | V28, V22 |
| **B26** | Nr. 3 17TRACK | Mehrfach-Eingabe „Bulk“ | Bis zu 10 Nummern auf einmal, eine pro Zeile. | B24 → „Bulk“ | V28 |
| **B27** | Nr. 3 17TRACK | Sendungs-Detail | Status, Weg-Grafik, Zeitleiste, Übersetzen, Teilen. | B22 → Zeile bzw. nach B24 | V27, V28, V22 |
| **B28** | Nr. 3 17TRACK | Mein Konto „My account“ | Konto, Rabatt-Banner, Kontingent, Funktionen, Hilfe. | Reiter „My account“ | V28, V22 |
| **B29** | Nr. 3 17TRACK (Web) | Startseite `17track.net` | Großes Feld für bis zu 40 Nummern mit „TRACK“. | Browser | V13, V25, V20 |
| **B30** | Nr. 3 17TRACK (Web) | Ergebnisseite | Status, Lieferspanne, Dienstwechsel, Verlauf. | B29 → „TRACK“ | V13, V20 |
| **B31** | Nr. 3 17TRACK (Web) | Konto-Übersicht „Overview“ | Kontingent, Statuszähler, Eingabefeld „ADD“. | Anmeldung im Browser | V14 |
| **B32** | Nr. 3 17TRACK (Web) | Konto-Sendungsliste „Parcel Tracking“ | Tabelle mit Status-Reitern, Notiz direkt in der Zeile. | B31 → „Parcel Tracking“ | V14 |

---

## Bildschirme

### B1: Nr. 1 pkge – Startseite `pkge.net` (Web)
- **Zweck:** Sendungsnummer ohne Anmeldung abfragen.
- **Inhalt von oben nach unten:**
  1. Oben rechts `"REGISTER"` (Registrieren) und `"LOG IN"` (Anmelden) (V4 00:21).
  2. Mittig großes Suchfeld für die Sendungsnummer mit blauem Standort-/Lupen-Knopf rechts im Feld (V4 00:21).
  3. Darunter `"TRACKED DELIVERY SERVICES LIST"` (Liste der verfolgten Lieferdienste) mit Logos (USPS, Amazon, FedEx, i-parcel, UPS) (V4 00:21).
- **Knöpfe und Gesten:** Knopf im Suchfeld startet die Abfrage → B2 (V4 00:26).
- **Weg dorthin:** Browser, 0 Tipps.
- **Unterschiede:** Nr. 3 hat dieselbe Grundform (B29), dort aber bis zu 40 Nummern auf einmal.
- **Belege:** V4 (00:21–00:26). Werbebilder davor (`"YOU CAN TRACK THE PARCEL ANYWHERE IN THE WORLD WITH US"`, Sie können das Paket mit uns überall auf der Welt verfolgen, V4 00:04; `"CLEAR AND INFORMATIVE STATUSES"`, Klare und informative Statusmeldungen, V4 00:12) sind Trickfilm, kein Bildschirm.

### B2: Nr. 1 pkge – Ergebnis- und Detailseite (Web)
- **Zweck:** Alles zu einer Sendung auf einer Seite.
- **Inhalt von oben nach unten:**
  1. Hauptstatus groß: `"Parcel is being delivered"` (Paket wird zugestellt) mit fetter Sendungsnummer; Knopf `"UPDATE STATUS"` (Status aktualisieren) (V4 00:27–00:29).
  2. Eckdaten-Block: `"Shipper Address"` (Absenderadresse) Beijing, `"Delivery Service"` (Zustelldienst) China Post mit Knopf `"Edit"` (Bearbeiten), `"Receiver Address"` (Empfängeradresse), `"Weight"` (Gewicht) 9.2 LBS, `"Days en route"` (Tage unterwegs) 4 (V4 00:32).
  3. E-Mail-Feld: `"Enter your e-mail and we will send you a message as soon as we receive new information about the parcel!"` (Geben Sie Ihre E-Mail ein, wir melden uns bei neuen Informationen) mit Knopf `"RECEIVE UPDATES"` (Updates erhalten) (V4 00:27).
  4. Verlauf als senkrechte Liste: Datum und Uhrzeit (`"7 June 08:24 am"`), Status (`"Parcel is prepared to be delivered"`), Ort (`"Bowling Green, KY, United States"`), Dienst-Kürzel (V4 00:27, 00:38).
- **Knöpfe und Gesten:** `"Edit"` → B3; nach Dienstwechsel ändern sich Gewicht (4.7 LBS) und Tage unterwegs (1) (V4 00:33–00:38).
- **Weg dorthin:** 2 Tipps ab B1 (ins Feld, Suchknopf) plus Eingabe.
- **Unterschiede:** Karte, Teilen, Löschen, Archivieren nicht im Video. Nr. 2 zeigt Eckdaten knapper (B9), Nr. 3 zeigt Dienstwechsel ausdrücklich (B30).
- **Belege:** V4 (00:27–00:38).

### B3: Nr. 1 pkge – Paketdienst-Auswahl „DELIVERY SERVICES“ (Web)
- **Zweck:** Falsch erkannten Dienst korrigieren.
- **Inhalt:** Überlagerndes Fenster `"DELIVERY SERVICES"` (Lieferdienste) mit Raster aus Dienst-Logos, Filter nach `"All Services"`, `"America"`, `"Europe"`, `"Asia"`, `"Africa"` und Suchfeld (V4 00:35–00:37).
- **Knöpfe und Gesten:** Dienst antippen (im Video „UPS“) schließt das Fenster und lädt B2 neu.
- **Weg dorthin:** 1 Tipp ab B2 (`"Edit"`).
- **Belege:** V4 (00:33–00:37).

### B4: Nr. 2 Parcel – Willkommen „Welcome to Parcel“
- **Zweck:** Einmalige Begrüßung vor der ersten Nutzung.
- **Inhalt von oben nach unten:**
  1. Überschrift `"Welcome to Parcel"` (Willkommen bei Parcel).
  2. Globus: `"Worldwide Support"` (Weltweite Unterstützung) – `"With more than 320 carriers supported..."` (Mit mehr als 320 unterstützten Diensten).
  3. Paket: `"Powerful Features"` (Starke Funktionen) – `"Day counter, barcode scanner, maps support..."` (Tageszähler, Barcode-Scanner, Karten).
  4. Glocke: `"Push Notifications"` – `"Enjoy push notifications on delivery updates with premium subscription."` (Mitteilungen bei Lieferänderungen mit Premium-Abo).
  5. Knopf unten `"Start Using Parcel"` (Parcel jetzt nutzen).
- **Knöpfe und Gesten:** Startknopf → B5.
- **Weg dorthin:** 0 Tipps (erster Start).
- **Unterschiede:** Fragebogen bei keiner App belegt. Nr. 3 zeigt stattdessen Zustimmung und Anmeldung (B19, B20).
- **Belege:** V10 (00:16, 02:04). V5 und V6 zeigen die App bereits eingerichtet.

### B5: Nr. 2 Parcel – Sendungsliste „Deliveries“ / „SENDUNGEN“
- **Zweck:** Die einzige Hauptseite der App; es gibt keine untere Menüleiste.
- **Inhalt von oben nach unten:**
  1. Kopfzeile: links Zahnrad (Einstellungen), Mitte Titel `"Deliveries"` (Lieferungen), rechts `"+"` (V7 03:38, V10 00:21). V5: Mitte `"Deliveries filter"` / `"Current mode: All deliveries"` (Aktueller Modus: Alle Sendungen) (V5 02:30–02:54). V6 (deutsch, 2023): `"SENDUNGEN"`, rechts `"+"` und `"..."` (V6 00:54). V19 (2025): links orangefarbener Kreis mit Reglern, rechts orangefarbenes `"+"` (V19 00:48).
  2. Je Zeile: links Zahl der Tage bis zur Lieferung im farbigen Kreis (blau oder orange, z. B. „2“) bzw. Kreis mit Haken bei zugestellt; fett der eigene Name (`"Jacket"`, `"Epson Tinte"`, `"Multiprise secteur"`); darunter Status (`"Out for delivery"`, `"In Zustellung"`, `"Your parcel has been delivered."`); darunter Liefertag in orange (`"Delivery by: Tomorrow 1:00 PM"`, `"Geliefert bis: Heute"`, `"Delivery by: Tuesday 08:30 - 11:15"`) (V10 00:21, V6 00:54, V19 00:48–00:51). V6 zeigt links das Dienst-Logo (DHL, UPS, Deutsche Post). Zugestellt: orangefarbener Haken und `"DELIVERED (Front Door)"` (V7 03:46).
  3. Werbung: in keinem Bild sichtbar; laut V6 (02:40) enthält die Gratis-Fassung Werbung.
- **Knöpfe und Gesten:** Zeile → B9; Wischen nach links → roter Knopf `"Delete"` (Löschen) (V7 04:17, V5 06:23); Titel-Mitte → B6 (V5); Zahnrad → B12; `"+"` → B7.
- **Weg dorthin:** 0 Tipps.
- **Unterschiede:** Nr. 3 hat eine untere Menüleiste und Status-Reiter über der Liste (B22); Nr. 2 hat beides nicht.
- **Belege:** V5 (02:30–03:20, 08:07), V6 (00:54), V7 (03:38–03:46, 04:17), V10 (00:21), V19 (00:48–00:51).

### B6: Nr. 2 Parcel – Filter „Deliveries filter“
- **Zweck:** Liste einschränken; ersetzt ein eigenes Archiv.
- **Inhalt:** `"All deliveries"` (Alle), `"Active deliveries"` (Aktive), `"Recent deliveries"` (Kürzliche), `"Completed deliveries"` (Abgeschlossene) (V5 10:15–10:26).
- **Knöpfe und Gesten:** Eintrag wählen schließt den Filter.
- **Weg dorthin:** 1 Tipp ab B5.
- **Unterschiede:** Widerspruch beim Archiv: V7 (2022, 04:16) sagt, Parcel habe kein Archiv, nur Löschen; V6 (November 2023, 01:37) zeigt in den Einstellungen den Schalter `"Automatisch archivieren"`. Neuere Fassung gilt: Parcel archiviert automatisch, ein eigener Archiv-Bildschirm ist aber in keinem Video zu sehen.
- **Belege:** V5 (10:07–10:30).

### B7: Nr. 2 Parcel – Sendung hinzufügen
- **Zweck:** Neue Sendung anlegen.
- **Inhalt von oben nach unten:**
  1. Kopf mit `"Done"` / `"Fertig"` oben rechts (V5 11:01, V6 01:04).
  2. Feld `"Number"` / `"Nummer"` (Sendungsnummer) (V5 11:08, V6 00:56, V10 00:24).
  3. Feld `"Carrier"` / `"Paketdienst"`, automatisch gefüllt (`"FedEx"`, `"Deutsche Post"`) (V5 11:24, V6 00:57, V10 00:24).
  4. Feld `"Description"` / `"Beschreibung"` (eigener Name, wahlweise) (V5 11:43, V6 01:00, V10 00:24).
  5. Knöpfe `"Paste from clipboard"` (Aus Zwischenablage einfügen) und `"Open barcode scanner"` (Barcode-Scanner öffnen) (V5 12:05–12:09). V6: Leiste über der Tastatur mit `"Barcode-Scanner"` und `"Text scannen"` (V6 02:29).
- **Knöpfe und Gesten:** Beim Öffnen fragt iOS `"„Parcel“ möchte von „Mail“ einsetzen"` → `"Einsetzen erlauben"`; die Nummer steht dann schon im Feld (V6 00:56). In V7 (03:54) wird die Nummer ohne sichtbare Abfrage eingesetzt. `"Carrier"` → B8.
- **Weg dorthin:** 1 Tipp ab B5 (`"+"`).
- **Unterschiede:** Nr. 3 hat zusätzlich Kategorie und Mehrfach-Eingabe (B24, B26); Nr. 1 kennt in der Webseite keinen eigenen Namen (V4).
- **Belege:** V5 (10:36–12:51), V6 (00:51–01:04, 02:29), V7 (03:52–04:00), V10 (00:21–00:24).

### B8: Nr. 2 Parcel – Paketdienst-Liste („Carrier“)
- **Zweck:** Dienst von Hand wählen.
- **Inhalt:** Liste von über 100 Diensten (V5 06:52, 11:39); Willkommensseite nennt über 320 (V10 00:16). Aufbau der Liste nicht im Bild beschrieben.
- **Weg dorthin:** 2 Tipps ab B5.
- **Belege:** V5 (06:52, 11:39). Nur mündlich bzw. Werbetext: V10 (00:16, 00:22).

### B9: Nr. 2 Parcel – Sendungs-Detail
- **Zweck:** Verlauf einer Sendung.
- **Inhalt von oben nach unten:**
  1. Kopfzeile: `"< Deliveries"` (zurück), Titel der Sendung, rechts Dienstname (`"La Poste"`) und `"..."` (V19 00:55). V10 (2022): rechts Teilen-Symbol (V10 00:22).
  2. Kopfbereich: Name (`"Jacket"`, `"Epson Tinte"`), Sendungsnummer, Dienst-Logo und -Name (V10 00:22, V6 01:07), Status (`"In Zustellung"`) (V6 01:07).
  3. Zeitleiste, neu oben: Tag und Uhrzeit (`"Yesterday, 14:41"`), Ort in Großbuchstaben (`"CADAUIAC PLATEFORME COLIS"`), Text (`"Votre colis est en transit sur nos plateformes logistiques."`, Ihr Paket ist im Transit auf unseren Plattformen) (V19 00:55). V10: Datumsblöcke `"January 5, 2022"` mit Einträgen wie `"Depart USPS Sort Facility"`.
  4. Knopf `"View full history"` (Vollständigen Verlauf anzeigen) (V5 09:29, V10 00:22).
  5. Kartenvorschau unter der Zeitleiste (V10 00:22); in V5 als Knopf `"Find on map"` (V5 05:03).
- **Knöpfe und Gesten:** `"..."` → B10; Karte → B11.
- **Weg dorthin:** 1 Tipp ab B5.
- **Unterschiede:** Nr. 3 zeigt oben eine Weg-Grafik „Herkunft → Ziel“ und einen Übersetzen-Knopf (B27); Nr. 1 zeigt Gewicht und Tage unterwegs (B2).
- **Belege:** V5 (04:18–05:53, 08:56–09:29), V6 (01:06–01:07), V10 (00:22), V19 (00:54–00:55).

### B10: Nr. 2 Parcel – Optionen-Menü „…“
- **Zweck:** Alle Aktionen zu einer Sendung an einer Stelle.
- **Inhalt (Fassung 2025):** `"Edit Delivery"` (Lieferung bearbeiten), `"Track on Website"` (Auf Webseite verfolgen), `"Find on Map"` (Auf Karte finden), `"Mark as Delivered"` (Als geliefert markieren), `"Contact Customer Service"` (Kundendienst kontaktieren), `"Share"` (Teilen), `"Delete Delivery"` (Lieferung löschen, rot) (V19 00:58).
- **Weg dorthin:** 2 Tipps ab B5.
- **Unterschiede:** V5 nennt `"Share"` und `"Delete delivery"` im Optionen-Menü (05:50–05:53). Archivieren steht in keiner Fassung im Menü.
- **Belege:** V19 (00:57–00:58), V5 (05:50–05:53, 13:17).

### B11: Nr. 2 Parcel – Karte
- **Zweck:** Weg der Sendung zeigen.
- **Inhalt:** Vollbild-Karte (`"NORTH AMERICA"`) mit Wegpunkten und gestrichelter Route (V10 00:25).
- **Weg dorthin:** 2 Tipps (Zeile, Kartenvorschau) bzw. 3 Tipps über B10.
- **Unterschiede:** Nr. 3 schreibt, wenn der Dienst keine Karte liefert: `"The carrier does not provide map to display."` (B27).
- **Belege:** V10 (00:25), V5 (05:03, 05:43, nur Knopf).

### B12: Nr. 2 Parcel – Einstellungen
- **Zweck:** Konto, Premium und Zusatzfunktionen.
- **Inhalt von oben nach unten (englisch, V5/V7):**
  1. Konto: `"Signed in with Apple"` (Mit Apple angemeldet), `"Update account details"` (Kontodaten ändern), `"Sign out"` (Abmelden) (V5 13:40–14:04, V7 04:33).
  2. `"PREMIUM OPTIONS"`: `"Push notifications"`, `"Notification Settings"`, `"Premium subscription"` (Premium-Abo), `"Web Access"` (Web-Zugang) (V5 14:14, 15:18; V7 04:33).
  3. `"Extra Options"`: `"App Icon"`, `"Amazon Integration"`, `"Day counter"` bzw. `"Day Counter & Sorting"`, `"Calendar integration"`, `"Siri Shortcuts"` (V5 15:31–18:56, V7 05:25).
  4. Hilfe: `"Frequently Asked Questions"`, `"Twitter"`, `"Privacy Policy"` (Datenschutz), `"Contact Support"` (V5 19:01–19:25).
- **Deutsche Fassung (V6, 2023):** Überschrift `"EINSTELLUNGEN"`, sichtbar `"Automatisch archivieren"` (Schalter), `"Kalender-Link abonnieren"`, `"Kalender-Link öffnen"`, `"Tipp 10 Cent Unterstützung"`, `"Tipp 50 Cent Unterstützung"` (V6 01:37–01:41).
- **Knöpfe und Gesten:** `"Push notifications"` und `"Premium subscription"` führen zum Kauf; der Kaufbildschirm wird nie gezeigt (V5 14:55, 15:18; V5 01:00: „I have not purchased that myself“).
- **Weg dorthin:** 1 Tipp ab B5.
- **Belege:** V5 (13:31–19:25), V6 (01:37–01:41), V7 (04:33, 05:25).

### B13: Nr. 2 Parcel – Tageszähler und Sortierung
- **Zweck:** Bedeutung der Zahl in der Zeile und Reihenfolge der Liste festlegen.
- **Inhalt:** Tageszähler: `"None"` (Keiner), `"Days till delivery"` (Tage bis Lieferung), `"Days after postage"` (Tage seit Versand) (V5 15:59–17:50). `"Sort by"`: `"Last updated"` (Zuletzt aktualisiert, Vorgabe), `"Date added"` (Hinzugefügt), `"Estimated delivery date"` (Voraussichtliche Lieferung), `"Name"` (V5 16:05–16:42).
- **Weg dorthin:** 2 Tipps ab B5.
- **Unterschiede:** V7 (2022) fasst beides als `"Day Counter & Sorting"` zusammen.
- **Belege:** V5 (15:59–17:50), V7 (04:33).

### B14: Nr. 2 Parcel – Kalender-Anbindung
- **Zweck:** Liefertage im Kalender sehen.
- **Inhalt:** `"Add to calendar"`; Parcel legt einen eigenen Kalender an (V5 17:51–18:48). Deutsche Fassung: `"Kalender-Link abonnieren"`, `"Kalender-Link öffnen"` (V6 01:37). Ergebnis in der Apple-Kalender-App (V6 01:49, V19 00:22).
- **Weg dorthin:** 2 Tipps ab B5.
- **Unterschiede:** V5 (18:21–18:45) bemängelt, dass nicht in einen vorhandenen geteilten Kalender eingetragen wird.
- **Belege:** V5 (17:51–18:48), V6 (01:37–01:49), V19 (00:21–00:22).

### B15: Nr. 2 Parcel – Amazon-Anbindung
- **Zweck:** Amazon-Bestellungen ohne Abtippen übernehmen.
- **Inhalt:** Eintrag `"Amazon Integration"` in B12 (V5 15:39–15:58); Anmeldung bei Amazon (V7, mündlich „OAuth-Login“); laut V7 wechselt Parcel mit `"Switch to Next Carrier"` (Zum nächsten Dienst wechseln) zum Folge-Dienst, wenn Amazon übergibt. Der Bildschirm selbst ist nicht beschrieben.
- **Weg dorthin:** 2 Tipps ab B5.
- **Belege:** V5 (12:56–13:14, 15:39–15:58). Nur mündlich: V6 (02:02), V19 (00:13).

### B16: Nr. 2 Parcel – App-Symbol
- **Zweck:** Aussehen des App-Symbols wählen.
- **Inhalt:** 10 App-Symbole zur Auswahl (V7 05:25).
- **Weg dorthin:** 2 Tipps ab B5.
- **Belege:** V7 (05:25), V5 (15:31).

### B17: Nr. 2 Parcel – Web-Zugang
- **Zweck:** Sendungen am Rechner ansehen.
- **Inhalt:** Liste im Browser; Klick öffnet Detailfenster mit Spalten `"Event"` (Ereignis), `"Date"` (Datum), `"Address"` (Ort) und Link `"Track on carrier's website"` (Auf der Seite des Dienstes verfolgen) (V7 05:18).
- **Weg dorthin:** Browser; Freischaltung über `"Web Access"` in B12 (Premium-Optionen).
- **Belege:** V7 (05:15–05:25), V19 (01:04, mündlich).

### B18: Nr. 2 Parcel – Mitteilung, Live-Aktivität, Widget
- **Zweck:** Status ohne App-Öffnen.
- **Inhalt:** Mitteilungen auf dem Sperrbildschirm, Live-Aktivität und Widgets für Sperr- und Home-Bildschirm (V10 00:23, 00:59, 01:22). Auslöser: Statuswechsel, zugestellt, Verspätung (V5 14:14–14:47, V19 00:43).
- **Unterschiede:** Bei Nr. 2 nur mit Premium (V5 14:55, V6 01:13, V10 00:16, V19 00:38). Bei Nr. 3 ist der Schalter `"Notifications"` sichtbar eingeschaltet (B28), ob gratis, ist offen. Bei Nr. 1 nur E-Mail-Feld auf der Webseite (B2).
- **Belege:** V10 (00:23, 00:59, 01:22).

### B19: Nr. 3 17TRACK – Zustimmung beim ersten Start
- **Zweck:** Rechtliche Zustimmung vor der Nutzung.
- **Inhalt:** Fenster `"Thank you for using 17TRACK APP"` (Danke, dass Sie die 17TRACK-App nutzen) mit Hinweis auf `"Terms"` (Nutzungsbedingungen) und `"Privacy"` (Datenschutz); Knöpfe `"Cancel"` (Abbrechen) und `"I agree"` (Ich stimme zu) (V28 02:31).
- **Weg dorthin:** 0 Tipps (erster Start).
- **Belege:** V28 (02:31).

### B20: Nr. 3 17TRACK – Anmeldung / Registrierung
- **Zweck:** Konto anlegen oder überspringen.
- **Inhalt von oben nach unten:** oben rechts `"Skip"` (Überspringen); `"Continue with Google"` (weiß); `"Continue with Email"` (schwarz); `"Log in with:"` mit Facebook, VK, Vogel-Symbol (unsicher), Alipay, WeChat; Haken (vorbelegt) `"I have agreed to the 'License Agreement' and 'Privacy Policy'"` (V28 02:47).
- **Weg dorthin:** 1 Tipp (`"I agree"` in B19).
- **Unterschiede:** Laut B28 (V22) dient das Konto zum Sichern und Abgleichen der Nummern und für Mitteilungen; das Kontingent von 40 gilt je Konto (V28 03:56).
- **Belege:** V28 (02:47).

### B21: Nr. 3 17TRACK – Willkommen „Welcome“ (iOS)
- **Zweck:** Leere Startseite vor der ersten Sendung.
- **Inhalt:** `"Welcome – Let's enjoy your package shipment tracking journey."` (Willkommen – genieße deine Paketverfolgung) mit Grafik und Knopf `"Add number"` (Nummer hinzufügen) (V22 00:14). Davor iOS-Abfrage `"“17TRACK” would like to paste from “WhatsApp”"` (17TRACK möchte aus WhatsApp einsetzen) mit `"Allow Paste"` (V22 00:13).
- **Weg dorthin:** 0 Tipps.
- **Belege:** V22 (00:13–00:14), nur App-Store-Bilder.

### B22: Nr. 3 17TRACK – Sendungsliste „Track“
- **Zweck:** Hauptseite mit allen Sendungen.
- **Inhalt von oben nach unten (Fassung 2025, V28):**
  1. Kopfzeile `"17TRACK"`; oben rechts Knopf `"Bulk"` (→ B26) (V28 05:25, 10:41).
  2. Status-Filter: `"All(17)"` (Alle), `"Shipping(0)"` (Unterwegs), `"Delivered(5)"` (Zugestellt) (V28 05:25).
  3. Je Zeile: links Dienst-Logo (graues Paket bei unbekannt), Sendungsnummer (`"KK000017335616"`), Dienstname (`"Unknown"`, `"STO Express"`), eine Zeile Status (`"Info unavailable, we can't identify your number yet."`, Info nicht verfügbar, Nummer noch nicht erkannt), rechts graue oder grüne Plakette (`"Not found"`, `"Delivered"`) (V28 05:25).
  4. Runder blauer `"+"`-Knopf unten rechts (V28 05:45).
  5. Untere Menüleiste: `"Track"` (Verfolgen), `"My account"` (Mein Konto) (V28 03:31).
- **Ältere Fassung (2019, V27):** blaue Kopfzeile mit `"17TRACK"` und `"..."`; Reiter `"ACTIVE"` (Aktiv) und `"ARCHIVED"` (Archiviert); Zeile mit Symbol (Flugzeug), fettem eigenem Namen (`"Tripod"`), Dienst und Nummer (`"YANWEN 500000023535946"`), Status mit Datum (`"In Transit, Arrived at INDIA"`), `"..."` je Zeile; Fehlerzeile mit grauer „8“ und `"This number can't be found at this moment..."`; orangefarbener `"+"`; Menüleiste `"Track"`, `"Deals"` (Angebote), `"My account"` (V27 00:28).
- **Knöpfe und Gesten:** Zeile → B27; `"+"` → B24.
- **Weg dorthin:** 0 Tipps.
- **Unterschiede:** Neuere Fassung gilt: 2 Reiter unten, Archiv nur noch über B28 statt als Reiter über der Liste. Nr. 2 zeigt den eigenen Namen als Hauptzeile, die Fassung 2025 von Nr. 3 die Nummer.
- **Belege:** V28 (03:31, 05:25–05:45), V27 (00:28), V22 (00:15, 00:19, unvollständig).

### B23: Nr. 3 17TRACK – Zwischenablage-Hinweis „Add shipment“
- **Zweck:** Kopierte Nummer ohne Formular verfolgen.
- **Inhalt:** Fenster `"Add shipment"` (Sendung hinzufügen) mit `"We detect a tracking number on your clipboard, track it now?"` (Wir haben eine Sendungsnummer in der Zwischenablage erkannt. Jetzt verfolgen?) und Knopf `"TRACK"` (V28 05:22).
- **Weg dorthin:** 0 Tipps (erscheint beim Öffnen von B22).
- **Unterschiede:** Nr. 2 füllt die Nummer erst nach Tipp auf `"+"` ein (B7).
- **Belege:** V28 (05:22); iOS-Abfrage V22 (00:13).

### B24: Nr. 3 17TRACK – Nummer hinzufügen „Add number(s)“
- **Zweck:** Sendung anlegen.
- **Inhalt von oben nach unten (Fassung 2025):** Feld `"Enter your tracking number"` (Sendungsnummer eingeben) mit Barcode-Symbol rechts; `"Auto-detect carrier(Optional)"` (Dienst automatisch erkennen, wahlweise); `"Add memo(Optional)"` (Notiz, wahlweise); `"Select category(Optional)"` (Kategorie, wahlweise); blauer Knopf `"Track"` unten (V28 05:52–07:53). Oben rechts `"Bulk"` (V28 10:41).
- **Fassung 2019 (V27):** Titel `"Add numbers"`; Feld `"Enter your tracking number"` mit Barcode- und Weltkugel-Symbol (Dienstwahl); `"Edit memo"`; Liste `"Category"` (z. B. `"Apparel, Shoes and Bags..."`, `"Phones, Electronics..."`) mit `"CANCEL"`; orangefarbener `"TRACK"`. Danach Ladebild mit Heißluftballon `"Tracking, please wait a moment..."` (Verfolgung läuft, bitte warten) (V27 01:00–01:28).
- **Knöpfe und Gesten:** Einfügen über Tastaturleiste `"Paste"` (V27 01:02) bzw. langes Drücken (V28 09:08); Barcode-Symbol öffnet die Kamera (V28 06:21); `"Auto-detect carrier"` → B25.
- **Weg dorthin:** 1 Tipp ab B22.
- **Belege:** V27 (00:59–01:28), V28 (05:45–07:53, 09:08).

### B25: Nr. 3 17TRACK – Paketdienst-Liste „Carrier list“
- **Zweck:** Dienst von Hand wählen; ohne Wahl erkennt die App selbst.
- **Inhalt:** Lange Liste (`"Global-FLS"`, `"1688"`, `"17EXP"`) (V28 07:18). Auch als `"Carrier list"` unter `"Features"` in B28 (V22 00:15, V28 03:31).
- **Weg dorthin:** 2 Tipps ab B22.
- **Belege:** V28 (07:18), V22 (00:15).

### B26: Nr. 3 17TRACK – Mehrfach-Eingabe „Bulk“
- **Zweck:** Viele Nummern auf einmal.
- **Inhalt:** Großes Textfeld `"1. Enter up to 10 numbers, one per line."` (Bis zu 10 Nummern, eine pro Zeile), Knopf `"Track"` unten (V28 10:55–11:10).
- **Weg dorthin:** 2 Tipps ab B22 (`"+"`, `"Bulk"`).
- **Unterschiede:** Webseite erlaubt 40 Nummern (B29). Nr. 2 hat keine Mehrfach-Eingabe.
- **Belege:** V28 (10:41–11:10); Werbetext `"Batch-add"` V22 (00:19).

### B27: Nr. 3 17TRACK – Sendungs-Detail
- **Zweck:** Verlauf einer Sendung.
- **Inhalt von oben nach unten (Fassung 2025, V28):** Sendungsnummer; Status `"Delivered"` auf grünem Grund mit `"Time of delivery: May 12, 2025"`; Bereich `"Tracking Info"` mit Knopf `"Translate"` (Übersetzen); Hinweis `"The carrier does not provide map to display."` (Der Dienst liefert keine Karte); senkrechte Zeitleiste mit Datum und Uhrzeit (`"May 12, 2025 14:18"`, Texte im Video auf Chinesisch); oben rechts Teilen-Symbol (V28 09:12–09:44).
- **Fassung 2019 (V27):** Kopf mit Status `"In transit"`, Zurück, Stift (Bearbeiten), Teilen, `"..."`; Name `"Tripod"` und Nummer; Weg-Grafik `"China YANWEN"` → gepunktete Linie → `"India"`; unter `"Origin"` (Herkunft) Zeitleiste mit Kreisen, neu oben (`"In Transit, Arrived at INDIA, 2019-07-25 12:48"`) (V27 01:32).
- **iOS-Vorschau (V22):** Status `"In Transit"` mit Fortschrittsbalken, Stationen wie `"Arrived at port"` (Am Hafen angekommen) (V22 00:20).
- **Weg dorthin:** 1 Tipp ab B22; öffnet sich nach B24 von selbst.
- **Unterschiede:** Löschen und Archivieren in keiner Fassung im Detail gezeigt. Nr. 2 hat Karte statt Weg-Grafik (B9, B11).
- **Belege:** V27 (01:32), V28 (09:12–09:44), V22 (00:20).

### B28: Nr. 3 17TRACK – Mein Konto „My account“
- **Zweck:** Konto, Kauf, Funktionen und Hilfe.
- **Inhalt von oben nach unten (V28, 2025):**
  1. E-Mail des Kontos mit `"My account >"` (V28 03:31). Ohne Konto (V22): `"Login / Register"` mit `"Register to save and sync numbers, receive notifications, and experience more features."` (Registrieren, um Nummern zu sichern und abzugleichen, Mitteilungen zu erhalten); Zahnrad oben rechts (V22 00:15).
  2. Blauer Banner `"50% off"` / `"Get rid of ads, get more quotas."` (Werbung loswerden, mehr Kontingent) mit `"Purchase now"` (Jetzt kaufen) (V28 03:31, V22 00:15).
  3. Balken `"Tracking number"` mit Verbrauch `"17/40"` (V28) bzw. Feld mit `"0/40"` (V22).
  4. `"Features"`: `"Notifications"` (Schalter, eingeschaltet), `"Carrier list"`, `"Archive"` (Archiv) (V28 03:31).
  5. `"Support"`: `"Help center"`, `"Feedback"`, `"Donate"` (Spenden), `"About us"`, `"Privacy"` (V28 03:31, V22 00:15).
- **Knöpfe und Gesten:** `"Purchase now"` führt zum Kauf; die Bezahlseite wird nie geöffnet (V28 04:17). `"Archive"` wird nie geöffnet.
- **Weg dorthin:** 1 Tipp ab B22.
- **Belege:** V28 (03:31–04:17), V22 (00:15).

### B29: Nr. 3 17TRACK – Startseite `17track.net` (Web)
- **Zweck:** Nummern ohne Konto abfragen.
- **Inhalt von oben nach unten (Fassung 2024, V25):**
  1. Menü: Logo, `"Shopify App"`, `"Products"`, `"Developers"`, `"Carriers Integration"`, `"Tools"`, `"Help"`, `"English"`, `"Login"`, `"Register For Free"` (V25 00:21). V13: `"Products"`, `"Resources"`, `"Carriers"`, `"Developers"`, rechts `"English"`, `"Sign in"`, `"Sign up For Free"`, `"Shopify App"`; darüber Banner `"USPS tracking requests are limited due to policy changes..."` (USPS-Abfragen sind wegen Richtlinienänderungen begrenzt) (V13 00:00).
  2. Überschrift `"ALL-IN-ONE PACKAGE TRACKING"` mit `"Support 2300+ carriers and 190+ airlines worldwide"` (V25 00:21). V13: `"ALL IN ONE GLOBAL PACKAGE TRACKING"` mit `"...from 3200+ carriers and 190+ airlines..."`.
  3. Großes Feld `"Enter up to 40 numbers, one per line..."` (Bis zu 40 Nummern, eine pro Zeile) mit `"Support airline cargo tracking. Format: 123-12345678"` (Luftfracht); beim Tippen `"Filter number(s)"` und `"Remove all"` (Alle entfernen); rechts `"Carrier (Auto-detect)"`; orangefarbener Knopf `"TRACK"` (V25 00:21, V13 00:00, 00:54).
  4. `"TOP E-COMMERCE CARRIERS"` mit Logos, `"view all supported carriers >>"` (V25 00:27–00:28).
- **Dienst-Unterseite (V20, 2022):** Pfad `"Home / Carriers / UPS"`, Überschrift `"UPS Tracking"`, `"Please enter the UPS tracking number to check the latest shipping status."`, Feld, `"Filter carrier(s)"`, `"Remove all"`, blauer `"TRACK"` (V20 00:07).
- **Weg dorthin:** Browser, 0 Tipps.
- **Unterschiede:** Zahl der Dienste widersprüchlich: 3200+ (V13, ohne Datum) gegen 2300+ (V25, August 2024). Nicht entscheidbar, welche neuer ist.
- **Belege:** V13 (00:00–01:13), V20 (00:03–00:29), V25 (00:21–00:30).

### B30: Nr. 3 17TRACK – Ergebnisseite (Web)
- **Zweck:** Ergebnis der Abfrage.
- **Inhalt:** Status `"In transit"` mit Spanne `"Estimated delivery time: 2022-04-05 ~ 2022-04-06"`; Übergabe `"UPS(International Parcels)"` → `"China Post"`; `"Tracking information"` mit Einträgen wie `"2022-03-25 09:07 | CHINA, MUYANG, Processed Through Facility..."` (V20 00:34). Kurz danach Überlagerung `"Welcome!"` mit dreischrittiger Anleitung (V20 00:35). Ohne Treffer: `"Not Found"` und `"The AWB number you submitted could not find the tracking information. Contact us for feedback"`; Hinweis `"For batch tracking, we got Tracking Solutions..."`; rechts Fremdwerbung (`"Chat with an expert Online Now"`) (V13 01:24–01:25).
- **Weg dorthin:** 2 Klicks ab B29 plus Eingabe.
- **Belege:** V13 (01:17–01:25), V20 (00:34–00:35).

### B31: Nr. 3 17TRACK – Konto-Übersicht „Overview“ (Web)
- **Zweck:** Startseite im angemeldeten Konto.
- **Inhalt:** Menü `"Overview"`, `"Parcel Tracking"`, `"Archived"`, `"Upgrade account"`, `"Deals"`, `"Settings"`, `"English"`; links `"Free member"` (Gratis-Mitglied), `"TRACKING NUMBER 0 / 40"`, Zähler `"Undelivered 0"`, `"In transit 0"`, Menü `"Package status"`; rechts `"FAQ"`; oben rechts Feld `"TRACKING NUMBER"` mit orangefarbenem `"ADD"` (V14 00:07).
- **Weg dorthin:** Anmeldung im Browser.
- **Belege:** V14 (00:07–00:20). Stand Januar 2021.

### B32: Nr. 3 17TRACK – Konto-Sendungsliste „Parcel Tracking“ (Web)
- **Zweck:** Eigene Sendungen als Tabelle verwalten.
- **Inhalt von oben nach unten:** Reiter `"+ Track"`, `"All status (1)"`, `"In transit (1)"`, `"Pick up (0)"` (Abholbereit), `"Undelivered (0)"`, `"Delivered (0)"`, `"Alert (0)"` (Warnung), `"Expired (0)"` (Abgelaufen); Aktionsleiste mit `"+ Add"`, `"Delete"`, `"Archive"`, Aktualisieren, `"Export"`, Zeitzone `"GMT+08:00"`, Sortierung `"Update time"`; Spalten `"Number"`, `"Parcel description"` (mit `"+ Add memo"` bzw. `"+ Edit memo"`), `"Carrier"` (`"Origin: Israel Post"`, `"Destination: Israel Post"`), `"Event"` (V14 00:23–00:40).
- **Knöpfe und Gesten:** `"+ Add memo"` öffnet ein Feld in der Zeile mit `"Save"` (V14 00:46–00:55).
- **Weg dorthin:** 1 Klick ab B31.
- **Belege:** V14 (00:23–00:55).

---

## Menüleisten im Vergleich

| App | Fassung | Aufbau | Beleg |
| :--- | :--- | :--- | :--- |
| Nr. 1 pkge | Web | Nur `"REGISTER"` und `"LOG IN"` oben rechts; App nicht belegt | V4 (00:21) |
| Nr. 2 Parcel | 2022–2025 | Keine Menüleiste; Kopfzeile Einstellungen links, `"+"` rechts | V7 (03:38), V10 (00:21), V19 (00:48) |
| Nr. 3 17TRACK | 2019 Android | Unten 3 Reiter `"Track"`, `"Deals"`, `"My account"`; oben `"ACTIVE"`/`"ARCHIVED"` | V27 (00:28) |
| Nr. 3 17TRACK | 2025 Android (gilt) | Unten 2 Reiter `"Track"`, `"My account"`; oben `"All"`, `"Shipping"`, `"Delivered"` | V28 (03:31, 05:25) |

---

## Wege

### Weg 1: Kopierte Nummer anlegen (Nr. 2 Parcel)
1. B5 → `"+"` (1 Tipp) → B7, Nummer und Dienst stehen schon drin.
2. `"Description"` antippen, Namen tippen (1 Tipp plus Tastatur).
3. `"Done"` (1 Tipp) → B5.
- **Gesamt:** 3 Tipps (V7 03:52–04:00). Mit iOS-Abfrage `"Einsetzen erlauben"` 4 Tipps ab Start (V6 00:55–01:04; V6 zählt mit Kopieren in Mail und App-Öffnen 5–6).

### Weg 2: Nummer von Hand oder per Scanner anlegen (Nr. 2 Parcel)
1. B5 → `"+"` (1 Tipp) → B7.
2. `"Open barcode scanner"` (1 Tipp) oder Nummer tippen.
3. Wenn nötig `"Carrier"` → B8 (0–1 Tipp).
4. `"Description"` (1 Tipp) → `"Done"` (1 Tipp).
- **Gesamt:** 4–5 Tipps (V5 10:36–12:09).

### Weg 3: Kopierte Nummer verfolgen (Nr. 3 17TRACK)
1. App öffnen → B23 erscheint von selbst → `"TRACK"` (1 Tipp) → B27.
- **Gesamt:** 1 Tipp (V28 05:22).

### Weg 4: Nummer anlegen über das Formular (Nr. 3 17TRACK)
1. B22 → `"+"` (1 Tipp) → B24.
2. Feld antippen, einfügen (1–2 Tipps); wahlweise Dienst über B25 (1 Tipp), Notiz.
3. `"Track"` (1 Tipp) → Ladebild → B27.
- **Gesamt:** 3–5 Tipps ohne Tastatur (V28 05:45–07:53). Fassung 2019 mit Notiz „tripod“ und geöffneter Kategorie-Liste: ca. 13 Tipps (V27 00:59–01:28).

### Weg 5: Mehrere Nummern auf einmal (Nr. 3 17TRACK)
1. B22 → `"+"` (1 Tipp) → B24 → `"Bulk"` (1 Tipp) → B26.
2. Feld antippen (1 Tipp), Nummern zeilenweise einfügen → `"Track"` (1 Tipp).
- **Gesamt:** 4 Tipps ab Start plus Eingabe (V28 10:41–11:10; Video zählt ab `"Bulk"` 3 Tipps).

### Weg 6: Erster Start bis zur Liste (Nr. 3 17TRACK)
1. B19 → `"I agree"` (1 Tipp) → B20 → `"Skip"` (1 Tipp) → B22.
- **Gesamt:** 2 Tipps (V28 02:31–02:47). Nr. 2: 1 Tipp (`"Start Using Parcel"`, V10 00:16).

### Weg 7: Sendung ansehen und löschen (Nr. 2 Parcel)
1. B5 → Zeile (1 Tipp) → B9 → `"..."` (1 Tipp) → B10 → `"Delete Delivery"` (1 Tipp).
- **Gesamt:** 3 Tipps (V19 00:54–00:58). Kürzer: in B5 nach links wischen → `"Delete"` (1 Geste, 1 Tipp; V7 04:17).

### Weg 8: Abgeschlossene Sendungen anzeigen (Nr. 2 Parcel)
1. B5 → Filter in der Titelmitte (1 Tipp) → B6 → `"Completed deliveries"` (1 Tipp).
- **Gesamt:** 2 Tipps (V5 10:07–10:26). Nr. 3: Archiv über B22 → `"My account"` → `"Archive"` (2 Tipps, Inhalt nie gezeigt; V28 03:31).

### Weg 9: Abfrage und Dienst korrigieren (Nr. 1 pkge, Web)
1. B1 → Feld (1 Klick), Nummer einfügen → Suchknopf (1 Klick) → B2.
2. `"Edit"` (1 Klick) → B3 → Dienst wählen (1 Klick) → B2.
- **Gesamt:** ca. 4 Klicks (V4 00:21–00:37). 17TRACK-Webseite ohne Korrektur: 4 Schritte inklusive Seitenaufruf (V13 00:32–01:13, V20 00:03–00:29).

---

## Lücken

- **Nr. 1 pkge ist als App gar nicht belegt.** Es gibt nur die Webseite (V4) und zwei KI-Tonspuren ohne Bild (V2, V3). Aus dem Ton: Echtzeit-Updates (V2 00:36), In-App-Käufe für Werbefreiheit und Grundfunktionen (V2 00:57), Wertung 7/10 (V2 01:29); V3 (01:21) behauptet eine fehlende Android-Fassung, nicht bestätigt. Menüleiste, Liste, Hinzufügen, Detail, Einstellungen und Bezahlseite der pkge-App fehlen vollständig.
- **Keine Bezahlseite bei irgendeiner App im Bild.** Parcel: nur mündliche Preise, widersprüchlich: 4,99 $/Jahr (V5 15:07), 4,99 €/Jahr (V6 02:53, 2023), 4,49 €/Jahr (V19 00:26–00:36, 2025, neueste Fassung, gilt); gratis 3 Sendungen gleichzeitig (V6 02:35, V19 00:27); Testzeit nirgends genannt. 17TRACK: nur Banner `"50% off"` / `"Purchase now"` und Kontingent 40 je Konto (V28 03:56, V14 00:07); Preise nicht belegt.
- **Archiv-Bildschirm fehlt überall.** Parcel: Widerspruch V7 (kein Archiv, 2022) gegen V6 (`"Automatisch archivieren"`, 2023). 17TRACK: Reiter `"ARCHIVED"` (V27) und Eintrag `"Archive"` (V28) nie geöffnet.
- **Mitteilungs-Einstellungen** (`"Notification Settings"` bei Parcel, `"Notifications"` bei 17TRACK) nie geöffnet; ob Mitteilungen bei 17TRACK gratis sind, offen (V22 01:12, V28).
- **17TRACK „Deals“, „My account >“, Einstellungen (Zahnrad), Löschen und Archivieren in der App** nicht gezeigt. 17TRACK iOS nur aus App-Store-Bildern (V22).
- **Parcel-Bildschirme nur benannt, nicht beschrieben:** Paketdienst-Liste (B8), Amazon-Anbindung (B15), Bearbeiten (`"Edit Delivery"`), Kundendienst (`"Contact Customer Service"`).
- **Fehlende Videonummern:** Zu Video 1, 9, 23, 24, 26 gibt es keine Auswertung im Ordner (Video 1 laut V7-Kopf gesperrt).
- **Nr. 3 unklar:** Video-Köpfe nennen 17TRACK, `koordination/entscheidungen/paket.md` nennt „Paket - Paketverfolgung App“; zu dieser gibt es kein Video.
- **Die Zusammenfassung `ZUSAMMENFASSUNG.md`** (14.12.2026) wertet auch die hier aussortierten Fremd-Apps (Deliveries, AfterShip, Post, DPD) als Vorbild aus; für den Katalog wurden sie bewusst weggelassen.

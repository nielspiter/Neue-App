# Leitbild aus Videos: Paketlotse

Grundlage: 7 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 13:20 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die zusammengefasste Leitbild-Beschreibung auf Basis der vorliegenden maschinellen Video-Auswertungen.

---

## Kurzurteil

Die ausgewerteten Videos zeigen zwei vorherrschende UI-Konzepte für Paket-Verfolgungs-Apps: minimalistische iOS-Designs ohne untere Menüleiste (wie *Parcel* und *Deliveries by Junecloud*) sowie funktionszentrierte Ansichten mit seitlichem Hamburger-Menü (*Deliveries by Oliver Reiss*) oder Desktop-Web-Dashboards (*pkge.net*). Marktstandard für eine hohe Bediengeschwindigkeit sind die automatische Zwischenablage-Erkennung von Sendungsnummern samt automatischer Zusteller-Zuordnung sowie System-Integrationen (Kalender, Widgets, System-Teilen-Dialog). Während die manuelle Statusabfrage meist kostenlos ist, nutzen etablierte Apps Werbefreiheit, unbegrenzte Sendungsanzahlen und Push-Mitteilungen als primäre Kaufargumente für ein preiswertes Jahres-Abonnement (z. B. 4,99 €/Jahr).

---

## Menüleiste

Keine der in den Videos gezeigten mobilen Paket-Apps nutzt eine untere Reiter-Leiste (Bottom Navigation Bar); die Navigation ist durchgehend im oberen Bildschirmbereich oder in einem Ausklappmenü untergebracht.

| Position | Name original | Name deutsch | Inhalt | Quelle |
| :--- | :--- | :--- | :--- | :--- |
| **Oben links / Mitte / rechts** (iOS: *Parcel*, Fassung 1) | Settings / Deliveries filter / Add new delivery | Einstellungen / Sendungsfilter / Neue Sendung hinzufügen | Links: Zahnrad (Einstellungen); Mitte: Filter-Drop-down; Rechts: Plus-Knopf für neue Sendung. | Video 5 (02:30–02:51), Video 7 (03:38) |
| **Oben links / rechts** (iOS: *Parcel*, Fassung 2) | EINSTELLUNGEN / SENDUNGEN / `+` / `...` | Einstellungen / Sendungen / Plus / Mehr | Oben Titel „SENDUNGEN“; rechts Plus-Symbol und Drei-Punkte-Menü. | Video 6 (00:54) |
| **Oben links / rechts** (iOS: *Deliveries - Junecloud*) | Search / Settings / Add | Suche / Einstellungen / Hinzufügen | Lupe (Volltextsuche), Zahnrad (Optionen), Plus-Symbol (Hinzufügen). | Video 7 (01:39) |
| **Seitliches Ausklappmenü** (Android: *Deliveries - orrs*) | By status / By provider / Sync website / Settings / About | Nach Status / Nach Anbieter / Website synchronisieren / Einstellungen / Über | Navigation über Hamburger-Menü oben links. Filtert nach Status (Aktiv/Abgeschlossen) und Zustellern. | Video 8 (01:21, 02:06) |
| **Oben rechts** (Web: *pkge.net*) | REGISTER / LOG IN | Registrieren / Anmelden | Text-Links für Kontenverwaltung oben rechts auf der Webseite. | Video 4 (00:21) |

*Widerspruch bezüglich Reiter-Leiste:* In Video 6 (01:49) wird eine untere Menüleiste mit den Reitern „Heute“, „Kalender“, „Eingang“ gezeigt; hierbei handelt es sich jedoch um die externe iOS-Kalender-App und nicht um eine Paket-App.

---

## Startseite

Die Startseite gliedert sich von oben nach unten wie folgt:

1. **Kopfbereich:** 
   - App-Titel („SENDUNGEN“ / „Deliveries“).
   - Funktions-Icons: Suche (Lupe), Schnellfilter-Drop-down und Hinzufügen-Schaltfläche (`+`).
   - *Web-Sonderform (pkge.net, Video 4, 00:21):* Zentrales, großes Eingabefeld für die Sendungsnummer mit Standort/Suchen-Symbol sowie darunter angeordneten Zusteller-Logos.
2. **Sendungsliste (Zeilenaufbau):**
   - **Links / Hintergrund:** Zusteller-Logo oder farblicher Marken-Akzent (z. B. UPS-Braun in Video 7, 01:39; farbiges Schutzschild-Icon in Video 8, 00:40) sowie Status-Icon (LKW, Häkchen, Paket-Kreis).
   - **Hauptzeile:** Vom Nutzer vergebener Sendungsname (z. B. „Epson Tinte“, „Office Mouse Pad“) fett dargestellt.
   - **Zusatzzeile:** Aktueller Status und Ort (z. B. „In Zustellung“, „Departed FedEx location“, „Left with individual“).
   - **Rechts / Lieferzeit:** Geschätztes Lieferdatum („Delivered Today“) oder eine große Resttage-Zahl (z. B. „1“ in Video 7, 03:38). Erledigte Sendungen tragen ein Häkchen und den Text „DELIVERED“ (Video 7, 03:46).
3. **Sortierung:** Standardmäßig nach dem voraussichtlichen Lieferdatum oder dem Aktualisierungsdatum. In den Einstellungen anpassbar nach Hinzufügedatum, Name oder verbleibenden Tagen (Video 5, 16:05; Video 8, 02:36).
4. **Filter:** Filterung der Liste nach Status („Alle“, „Aktive“, „Kürzliche“, „Abgeschlossene“) direkt am Kopf der Liste (Video 5, 10:07) oder über ein Ausklappmenü (Video 8, 02:06).
5. **Werbung:** In Gratis-Fassungen werden teils Banner eingeblendet (Video 6, 02:40) oder gelegentliche Pop-ups aufgerufen (Video 8, 04:09).

---

## Kernabläufe

### Ablauf 1: Manuelles Hinzufügen einer Sendung (iOS: Parcel)
1. Auf das Plus-Symbol (`+`) oben rechts tippen (*1 Tipp*) [Video 5, 10:36; Video 6, 00:55; Video 7, 03:52].
2. Die System-Meldung zum Einsetzen aus der Zwischenablage bestätigen („Einsetzen erlauben“) oder die Nummer manuell eintragen (*1 Tipp*). Nummer und Paketdienst werden automatisch erkannt [Video 5, 12:39; Video 6, 00:56; Video 7, 03:54]. Alternativ Barcode-/Text-Scanner über der Tastatur öffnen (*1 Tipp*) [Video 5, 12:09; Video 6, 02:29].
3. (Optional) Bei fehlerhafter Automatik den Paketdienst manuell aus der Liste wählen (*0–1 Tipp*) [Video 5, 11:39].
4. In das Feld „Beschreibung“/„Description“ tippen und einen Namen eingeben (*1 Tipp + Tastatur*) [Video 5, 11:43; Video 6, 01:00].
5. Oben rechts auf „Fertig“/„Done“ tippen (*1 Tipp*) [Video 5, 11:01; Video 6, 01:04; Video 7, 04:00].
- **Gesamtzahl der Tipps:** 3 bis 5 Tipps.

### Ablauf 2: Hinzufügen über die System-Teilen-Funktion (Android: Deliveries)
1. Sendungsnummer in einer externen App (z. B. E-Mail/Browser) markieren (*1 Tipp*) [Video 8, 04:46].
2. Auf „Teilen“ („Share“) tippen (*1 Tipp*) [Video 8, 04:48].
3. Die App „Deliveries“ aus dem System-Menü auswählen (*1 Tipp*) [Video 8, 04:49].
4. Das Feld für den Paketdienst antippen (*1 Tipp*) [Video 8, 04:51].
5. Den gewünschten Paketdienst aus der Liste wählen (*1 Tipp*) [Video 8, 04:55].
6. In das Feld „Delivery name“ tippen und Bezeichnung eingeben (*1 Tipp + Tastatur*) [Video 8, 04:58].
7. Oben rechts auf „SAVE“ tippen (*1 Tipp*) [Video 8, 05:00].
- **Gesamtzahl der Tipps:** ca. 7 Tipps.

### Ablauf 3: Web-Abfrage und Dienst-Korrektur (Web: pkge.net)
1. Tracking-Nummer in das zentrale Eingabefeld einfügen/tippen (*1 Klick*) [Video 4, 00:21].
2. Auf den Suchen-Button (Standort-Icon) klicken (*1 Klick*) [Video 4, 00:26].
3. Auf der Detailseite im Metadaten-Block neben dem erkannten Dienst auf „Edit“ klicken (*1 Klick*) [Video 4, 00:34].
4. Den korrekten Dienst aus dem nach Regionen/Kontinenten gefilterten Raster wählen (*1 Klick*) [Video 4, 00:35].
- **Gesamtzahl der Klicks:** 4 Klicks.

---

## Weitere Bildschirme

### Sendungs-Detail
- **Kopfbereich:** Zeigt den eingegebenen Namen, die Tracking-Nummer und das Marken-Logo des Dienstleisters sowie Buttons zur manuelle Status-Aktualisierung („UPDATE STATUS“, Video 4, 00:29).
- **Metadaten (Web):** Absenderort, Empfängerort, Paketgewicht und bisherige Laufzeit in Tagen („Days en route“) (Video 4, 00:32).
- **Zeitleiste (Timeline):** Chronologische vertikale Auflistung der Zwischenstationen mit Datum, Uhrzeit, Ort und Statusbeschreibung (Video 4, 00:27; Video 5, 04:18; Video 6, 01:07; Video 8, 02:20). Mit Option „Vollständigen Verlauf anzeigen“ (Video 5, 09:29).
- **Karte:** Aufrufbar über die Schaltfläche „Auf Karte finden“ / „Show on map“ (Video 5, 05:03; Video 8, 02:21) oder als eingebetteter Kartenausschnitt (Video 7, 03:28).
- **Aktionen:** 
  - Teilen („Share“) über das Menü (Video 5, 05:50; Video 8, 02:21).
  - Löschen per Menü oder Wischgeste nach links auf der Liste (Video 5, 05:53; Video 7, 04:17).
  - Kalendereintrag erstellen („Add to calendar“) (Video 5, 17:51; Video 8, 02:21).
  - Original-Webseite des Paketdienstes im Browser öffnen („Show in browser“) (Video 7, 05:18; Video 8, 02:21).

### Mitteilungen
Push-Benachrichtigungen informieren automatisch bei Statusänderungen (z. B. Paket in Zustellung, zugestellt) (Video 5, 14:14; Video 6, 01:13; Video 8, 00:22). Bei *pkge.net* (Web) existiert ein E-Mail-Eingabefeld für Benachrichtigungen (Video 4, 00:27).

### Archiv
- *Deliveries (Junecloud):* Verfügt über ein echtes Archiv, das über den Filter-Reiter „Archived“ durchsucht werden kann (Video 7, 02:56).
- *Deliveries (orrs):* Führt ein Archiv im Ausklappmenü unter dem Punkt „Completed“ (Video 8, 02:07).
- *Parcel:* Besitzt **kein eigenständiges Archiv-Fenster**. Erledigte Lieferungen verbleiben in der Hauptliste und können dort über den Filter „Completed deliveries“ eingesehen (Video 5, 10:26) oder nur unwiderruflich gelöscht werden (Video 7, 04:16). In den Einstellungen gibt es lediglich den Schalter „Automatisch archivieren“ (Video 6, 01:37).

### Einstellungen / Profil / Konto
- **Konto:** Anmeldung via Apple („Signed in with Apple“, Video 5, 13:40; Video 7, 04:33) oder Google-Konto (Video 8, 03:05).
- **Händler-Integration:** Verknüpfung von Amazon- oder eBay-Konten zum automatischen Import von Bestellungen ohne manuelle Nummerneingabe (Video 5, 15:39; Video 6, 02:02; Video 7, 04:33; Video 8, 03:13).
- **System-Verknüpfungen:** Eintragen von Terminen in den Kalender (Video 5, 17:51; Video 6, 01:49), Siri-Kurzbefehle (Video 5, 18:56; Video 7, 02:28), Auswahl alternativer App-Icons (Video 5, 15:31; Video 7, 05:25) und Auswahl von Themes inkl. OLED-Schwarz (Video 8, 03:20).

---

## Einstieg und Bezahlseite

- **Einstieg / Onboarding:** Kein Video zeigt einen Onboarding-Fragebogen oder Ersteinrichtungs-Assistenten. Die Apps starten nach dem Aufruf direkt in die Hauptliste.
- **Bezahlseite & Preismodelle:**
  - *Parcel (Freemium-Modell):* Die Gratis-Version ist auf maximal 3 aktive Sendungen gleichzeitig beschränkt und schaltet Werbung (Video 6, 02:35, 02:40). Das Premium-Abonnement hebt die Obergrenze auf, entfernt Werbung und schaltet Push-Mitteilungen sowie den Web-Zugriff frei (Video 5, 14:55; Video 6, 02:43). 
    - *Preis (neuere DE-Fassung gilt):* **4,99 € pro Jahr** (Video 6, 02:53; ältere US-Nennung in Video 5, 15:07: $4.99/Jahr).
  - *Deliveries (orrs):* Basisversion kostenlos mit Werbung; Erweiterung auf werbefreie Pro-Version per In-App-Kauf (Video 8, 00:50, 03:57). Konkrete Preise oder Testzeiten werden nicht gezeigt.
  - *pkge (Audio-Befund):* In-App-Käufe zur Entfernung von Werbung und Freischaltung von Basisfunktionen (Video 2, 00:57).

---

## Stärken und Beschwerden laut Videos

### Stärken
- **Extrem schnelle Eingabe:** Automatisches Auslesen der Zwischenablage beim App-Start inklusive Auto-Erkennung des Dienstleisters reduziert die Schritte auf ein Minimum (Video 5, 12:39; Video 6, 00:56; Video 7, 03:54).
- **Auf einen Blick unterscheidbar:** Visuelle Hervorhebung der Paketdienste durch spezifische Markenfarben und Logos in der Liste (Video 7, 01:39; Video 8, 00:40).
- **Nahtlose Händler-Integration:** Automatischer Import von Einkäufen durch Amazon-Kontoverknüpfung (Video 5, 15:39; Video 6, 02:02).
- **Scanner-Optionen:** Barcode- und OCR-Text-Scanner direkt im Tastatur-Menü (Video 6, 02:29).
- **Erreichbarkeit:** Plattformübergreifende Nutzung via Web-Access (Video 7, 05:18).

### Beschwerden / Schwächen
- **Datenverlust durch fehlendes Archiv:** In *Parcel* können zugestellte Sendungen nicht archiviert, sondern nur dauerhaft gelöscht werden (Video 7, 04:16).
- **Kostenpflichtige Benachrichtigungen:** Push-Mitteilungen sind bei mehreren Anbietern hinter einer Bezahlschranke verborgen (Video 5, 14:55; Video 6, 02:48).
- **Ungenauigkeiten:** Nutzer berichten von ungenauen Verfolgungsdaten bei einzelnen Zustellern (Video 2, 00:53; Video 3, 01:15).
- **Mangelhafte Kalender-Umsetzung:** *Parcel* erstellt bei der Kalender-Integration einen eigenen, isolierten Unterkalender, anstatt Termine in den Hauptkalender des Nutzers einzutragen (Video 5, 18:21–18:45).
- **Fehlende Zusatzfunktionen:** Mangelnde Funktionen für Paketrückgaben („package return“) oder die Auswahl von Abholstationen („pickup options“) (Video 2, 01:04).

---

## Empfehlungen für unsere App

1. **Zero-Click Clipboard-Erkennung:** Beim Öffnen des Hinzufügen-Dialogs sollte die Zwischenablage automatisch geprüft und die Tracking-Nummer samt erkanntem Paketdienst ohne manuelles Einfügen vorgeschlagen werden.
2. **Klares 3-Stufen-Archiv statt Löschzwang:** Strikte Trennung der Ansichten in „Aktive Sendungen“, ein durchsuchbares „Archiv“ für zugestellte Pakete und einen „Papierkorb“, um versehentlichen Datenverlust zu verhindern.
3. **Farbcodierte Marken-Indikatoren:** Jede Listenzeile sollte mit der prägnanten Markenfarbe des jeweiligen Zustellers akzentuiert werden, um die visuelle Erfassbarkeit der Liste zu erhöhen.
4. **Scanner-Funktionalität direkt an der Eingabe:** Einbau von Barcode- und OCR-Textscanner direkt als Symbol im Eingabefeld bzw. über der Tastatur.
5. **Flexible Kalender-Synchronisation:** Bei Aktivierung der Kalender-Integration sollte der Nutzer wählen können, in welchen bestehenden System-Kalender die Liefertermine eingetragen werden.
6. **Systemweites Teilen-Overlay:** Bereitstellung einer Teilen-Erweiterung (OS-Share-Sheet), damit Trackingnummern direkt aus E-Mail-Apps oder Webbrowsern an unsere App übergeben werden können.
7. **Faires Freemium-Modell:** Grundlegendes Tracking und eine begrenzte Anzahl täglicher Push-Mitteilungen kostenlos anbieten; erweiterte Funktionen (z. B. unbegrenzte Sendungen, Händler-Auto-Sync) in ein günstiges Jahres-Abo packen.
8. **Multi-Source Auto-Import:** Schnittstellen zu großen Online-Händlern (wie Amazon) anbieten, um Bestellungen ohne Kopieren von Sendungsnummern automatisch zu erfassen.

---

## Lücken (was kein Video zeigt)

- Kein Video zeigt einen visuellen **Onboarding-Fragebogen** oder Assistenten zur Ersteinrichtung.
- Kein Video zeigt den **visuellen Ablauf einer Bezahlseite (Paywall)** mit den konkreten Interaktionselementen (Preise werden nur in Menüs oder mündlich genannt).
- Kein Video zeigt Prozesse zur Erstellung von **Paketrücksendungen** (Retouren-Labels) oder die Interaktion mit **Abholstationen/Paketshops**.
- Kein Video zeigt eine **dynamische Live-Karte** mit der Echtzeit-Position des Zustellfahrzeugs auf der letzten Meile (es werden nur statische Kartenausschnitte oder Ortspunkte gezeigt).
- Kein Video zeigt detaillierte Einstellungen zur Auswahl spezifischer **Push-Benachrichtigungstypen** (z. B. Filterung nach nur bestimmten Statusveränderungen).
- Kein Video zeigt **Offline-Funktionalitäten** der Apps oder Verfahren zum manuellen Daten-Export/Backup.

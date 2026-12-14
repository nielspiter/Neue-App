# Leitbild aus Videos: Wegbuch

Grundlage: 9 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 13:15 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

## Kurzurteil (3 Sätze)
Die ausgewerteten Fahrtenbuch-Apps (Driversnote, MileIQ, Vimcar, Lexware und kfz-fahrtenbuch) kombinieren die automatische Fahrterfassung per Smartphone-Sensorik oder OBD-Stecker mit einer nachträglichen Zuordnung in strukturierten Posteingängen. Während US-amerikanische Lösungen wie MileIQ und Driversnote auf schnelle Wischgesten oder direkte Kategorie-Buttons zur Trennung von Dienst- und Privatfahrten setzen, fokussieren sich deutsche Systeme wie Vimcar streng auf die GoBD-Konformität inklusive unveränderbarer 7-Tage-Fristen und detaillierter Pflichtangaben. Der finale Output erfolgt über steuerkonforme PDF- und Excel-Berichte, während die Preismodelle von kostenlosen Basistarifen mit Monatslimits bis hin zu kostenpflichtigen Abonnements mit Hardware-Kopplung reichen.

---

## Menüleiste

Die Navigationskonzepte unterscheiden sich je nach App und App-Fassung. In älteren Videos von Driversnote (V1–V4, 2021/2022) bestand die untere Menüleiste aus 5 Elementen mit wechselnden Begriffen („Trips“, „Reports“, „Places“/„Vehicles“). In der neueren Fassung (V5, März 2025, 00:33) wurde die Menüleiste auf eine Inbox-Struktur umgestellt. Bei MileIQ wandelte sich die Benutzeroberfläche von einer reinen Kopfleiste (V7, 2017, 01:12) zu einer unteren 4-Icon-Symbolleiste (V6, 00:10). 

*Abwägung neuer gegen ältere Fassungen:* Es gilt jeweils die neuere Fassung (Driversnote V5 vor V1–V4; MileIQ V6 vor V7).

| Position | Name original | Deutsch | Inhalt | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- |
| **Driversnote (neuere Fassung 2025)** | | | | **Video 5 (00:33, 00:37, 00:47)** |
| 1 | `Inbox` | Posteingang | Liste ungeprüfter Fahrten mit Benachrichtigungs-Badge | Video 5 (00:33) |
| 2 | `All trips` | Alle Fahrten | Gesamthistorie aller erfassten Fahrten | Video 5 (00:33) |
| 3 | `+` | Hinzufügen | Central Action Button (Aufzeichnung starten, manuell eintragen, Kilometerstand) | Video 5 (00:33), Video 1 (00:41) |
| 4 | `Report` | Bericht | Berichtsgenerierung, Export-Auswahl, Zusammenfassungen | Video 5 (00:47) |
| 5 | `Settings` | Einstellungen | Fahrzeug-, Orts- und Arbeitszeiten-Verwaltung, Auto-Tracking-Regeln | Video 5 (00:37) |
| *(Ältere Driversnote-Fassung 2021/2022)* | `Trips` / `Reports` / `+` / `Places` (oder `Vehicles`) / `Settings` | Fahrten / Berichte / + / Orte (oder Fahrzeuge) / Einstellungen | Hauptnavigation (Widerspruch zu V5: In V1–V4 bildeten Berichte/Orte eigene Reiter statt Inbox/All trips) | Video 1 (00:27), Video 2 (00:06), Video 3 (00:27), Video 4 (00:11) |
| **MileIQ (neuere Fassung)** | | | | **Video 6 (00:10)** |
| 1 | Hamburger-Icon | Menü | Hauptmenü-Aufruf | Video 6 (00:10) |
| 2 | Stapel-Icon | Übersicht/Karten | Fahrten-Stapel / Kartenansicht | Video 6 (00:10) |
| 3 | Umschlag-Icon | Bericht senden | Direktaufruf zum Versenden von Berichten (`Send Report`) | Video 6 (00:10), Video 7 (01:36) |
| 4 | Zahnrad-Icon | Einstellungen | App-Konfiguration | Video 6 (00:10) |
| *(Ältere MileIQ-Fassung 2017)* | Keine Fußleiste; Kopfbereich mit Monatsauswahl, Stat-Kennzahlen, Hamburger (links), Bericht-Icon (rechts) | — | Kopfleisten-Navigation (Widerspruch zu V6: V7 besaß keine untere Fußleiste) | Video 7 (01:12) |
| **Vimcar (2025)** | | | | **Video 8 (05:54)** |
| 1 | `Fahrtenbuch` | Fahrtenbuch | Fahrtenliste, Filter, Export-Icon, Fahrzeugauswahl | Video 8 (05:54) |
| 2 | `Garage` | Garage | Fahrzeugverwaltung, Status, Kompatibilität | Video 8 (05:54, 06:18) |
| 3 | `Profil` | Profil | Nutzerkonto, persönliche Einstellungen | Video 8 (05:54) |

---

## Startseite (von oben nach unten)

### Driversnote (neuere Fassung V5, 00:33–00:40)
1. **Kopfbereich:** Grüner Kippschalter `Auto-track` (Auto-Erfassung Ein/Aus) mit Link `Configure` (Konfigurieren).
2. **Posteingangs-Titel:** Überschrift `Inbox` mit Zähler-Badge (z. B. `3`) und Funktionsschaltfläche `Review all` (oder `Approve all` in V2/V3).
3. **Fahrten-Karten im Posteingang:**
   - **Karten-Vorschau:** Interaktives Miniatur-Kartenfenster der gefahrenen Route (oben links).
   - **Kennzahlen:** Distanz (z. B. `3.29 mi` / `2 km`) und monetärer Erstattungswert (oben rechts).
   - **Zeit- & Ortsangaben:** Datumszeile, Startadresse mit Uhrzeit (z. B. `Home`, `9:30 AM`), Zieladresse mit Uhrzeit (z. B. `Office`, `10:13 AM`).
   - **Kategorie-Schnellauswahl:** Direkt auf der Karte liegende Buttons (`Personal`, `Business`, `Medical`, `Charity`).
   - **Notizfeld:** Schaltfläche/Textfeld `+ Write a note`.
   - **Aktions-Button:** Breiter grüner Knopf `Mark as reviewed` (oder `Approve`).

*(Widerspruch/Evolution zu V1/V2, 00:51): In V1/V2 befanden sich oben zwei Reiter „To review“ und „All“ sowie ein Auswertungsblock „THIS MONTH $9.85“ mit Balkendiagramm. In V5 ist die Hauptseite primär die direkte „Inbox“.*

### MileIQ (V6, 00:10–00:27; V7, 01:12–01:13)
1. **Kopfbereich:** Monatsauswahl (z. B. `December`) sowie Auswertungskennzahlen (`DRIVES`, `MILES DRIVEN`, `LOGGED`).
2. **Fahrt-Karte („Drive Card“):**
   - **Kopfzeile:** Distanz in Meilen (oben links), geschätzter Steuer-/Erstattungswert in US-Dollar (z. B. `$11.77 POTENTIAL`, oben rechts), Datum/Wochentag (Mitte).
   - **Kartenfenster:** Kartenansicht mit eingezeichneter Route, grünem Start-Stecknadel-Symbol und rotem Ziel-Stecknadel-Symbol.
   - **Adresszeile:** Startort mit Uhrzeit und Zielort mit Uhrzeit.
   - **Karten-Aktionsleiste:** Symbole für Stecknadel (Ort bearbeiten), Notizblatt (Notiz), Auto (Fahrzeug) und Mülleimer (Löschen).
3. **Fuß-Statuszeile:** Hinweistext zu unvollständigen Fahrten (z. B. `8 drives need to be classified`).

### Vimcar (V8, 05:54)
1. **Kopfbereich:** Dropdown-Fahrzeugauswahl (z. B. `Audi A3`) sowie Funktions-Icons für Export (Dokument), Statistiken (Diagramm) und Filter (Lupe).
2. **Fahrtenliste:** Nach Datum gruppiert (z. B. `Sonntag, 3. August 2025`).
3. **Fahrt-Karte:** Abfahrts-/Ankunftszeit, vollständige Start- und Zieladresse, gefahrene Kilometer, Status-Icon (z. B. rotes Schloss für unkategorisiert/privat).

---

## Kernabläufe

### Ablauf 1: Fahrt erkannt → Mitteilung → Posteingang → Zweck wählen → Bestätigen

#### Driversnote (Einzelbestätigung, V1/V3/V5)
1. **Erfassung & Mitteilung:** Bei Bewegungsbeginn erscheint eine Push-Mitteilung auf dem Sperrbildschirm: *„Auto-tracking trip – You have been moving and tracking has begun.“* (V1 00:37, V3 00:37). *(1 Tipp auf Mitteilung/App)*
2. **Posteingang öffnen:** App öffnen und Reiter `Inbox` bzw. `To review` antippen (V1 00:56, V5 00:33). *(1 Tipp)*
3. **Zweck wählen:** Auf der Fahrtkarte die Kategorie-Taste (z. B. `Business`, `Personal`, `Medical`) antippen (V2 00:22, V5 00:43). *(1 Tipp)*
4. **Bestätigen:** Auf den grünen Knopf `Mark as reviewed` bzw. `Approve` tippen (V1 01:10, V2 00:33, V5 00:43). Es erscheint kurz die Bestätigung *„1 trip was approved“* inklusive `Undo`-Option. *(1 Tipp)*
- **Gesamtzahl der Tipps:** 4 Tipps.

#### Driversnote (Massenbestätigung „Approve all“, V2 00:34–00:36)
1. Im Posteingang nach unten scrollen. *(1 Wischgeste)*
2. Auf die Schaltfläche `Approve all` / `Review all` tippen. *(1 Tipp)*
- **Gesamtzahl der Aktionen:** 2 Aktionen (1 Wischen, 1 Tipp).

#### MileIQ (Gestensteuerung, V6 00:20–00:36, V7 01:23–01:33)
1. App öffnen, unkategorisierte Fahrtkarte wird angezeigt. *(1 Tipp)*
2. Für Hauptkategorie nach rechts wischen (`Business`) oder nach links wischen (`Personal`). *(1 Wischgeste)*
3. Für spezifischen Zweck: Nach links/rechts wischen und halten (`Swipe and hold`). *(1 Wisch-und-Halte-Geste)*
4. Im geöffneten Pop-up-Raster `Add a Purpose` den gewünschten Zweck (z. B. `Customer Visit`, `Charity`) antippen (V6 00:30, V7 01:29). *(1 Tipp)*
- **Gesamtzahl der Tipps/Gesten:** 1 bis 2 Aktionen.

#### Vimcar (GoBD-Prozess, V8 06:48–10:13)
1. Fahrt wird über den OBD-Stecker aufgezeichnet und erscheint im `Fahrtenbuch`. *(0 Tipps)*
2. Fahrtkarte antippen. *(1 Tipp)*
3. Zweck auswählen (`Geschäftlich`, `Arbeitsweg`, `Privat`, `Mischfahrt`):
   - *Variante Privat:* Tipp auf `Privat` schließt den Vorgang sofort ab. *(Gesamt: 2 Tipps)*
   - *Variante Geschäftlich:* Formular `Details zur Betriebsfahrt` öffnet sich. Pflichtfelder ausfüllen (`Firma`, `Partner`, `Anlass`, `Fahrer`), Anlass aus Vorlagen wählen (z. B. `Kundengespräch`), blauen Button `Kategorisieren` tippen und Speicherdialog bestätigen. *(Gesamt: 5–7 Tipps)*

### Ablauf 2: Wisch-Einordnung (MileIQ vs. Andere)
- **MileIQ (V6 00:20–00:36, V7 01:24–01:30):** Nutzen des 2-Wege-Wischsystems.
  - *Einfaches Wischen nach rechts:* Einordnung als `Business` (blaues Karten-Overlay).
  - *Einfaches Wischen nach links:* Einordnung als `Personal` (grau-blaues Overlay).
  - *Wischen und Halten nach rechts:* Öffnet Menü für geschäftliche Unterkategorien (`Meeting`, `Customer Visit`, `Between Offices`, `Errand/Supplies`, `Meal/Entertainment`, `Temporary Site`, `Airport/Travel`).
  - *Wischen und Halten nach links:* Öffnet Menü für private Unterkategorien (`Commute`, `Medical/Dr`, `Charity`, `Moving/Job`).
- **Driversnote, Vimcar, Lexware:** Bieten **keine** Wisch-Einordnung im Video. Die Kategorisierung erfolgt ausschließlich über feststehende Buttons oder Formularfelder (V2 00:22, V5 00:43, V8 07:58).

### Ablauf 3: Fahrt von Hand
- **Driversnote (V1 00:40–00:43, V3 00:41–00:42):**
  1. Tippen auf den zentralen grünen Plus-Button `+` in der Fußleiste. *(1 Tipp)*
  2. Im geöffneten Menü die Option `Start tracking a trip` oder `Create a manual trip` wählen. *(1 Tipp)*
  3. Bei `Start tracking a trip` wechselt die App in den Live-Aufnahmebildschirm (`Recording trip...`) mit GPS-Status, Live-Tacho, Routenkarte, Zweck-Umschalter und Button `Stop & save`. *(1 Tipp)*
- **MileIQ, Vimcar, Lexware:** Die manuelle Fahrterstellung wird in den Videos nicht gezeigt (Erfassung erfolgt automatisch über Sensoren/OBD).

### Ablauf 4: Kilometerstand eintragen
- In **Driversnote** ist die Schaltfläche `Add odometer reading` im Plus-Menü (V1 00:41, V3 00:41) sowie der Menüpunkt `Odometer readings` in den Einstellungen (V5 00:37) sichtbar. Das Eingabeformular selbst wird **in keinem Video** gezeigt.
- Bei **Vimcar** (V8 04:30) und **Lexware** (V9 05:43) entfällt die manuelle Eingabe, da die Tacho-Kilometerstände automatisch aus der Diagnoseschnittstelle (OBD) ausgelesen werden.

### Ablauf 5: Bericht erstellen
- **Driversnote (V4 00:11–00:46):**
  1. Reiter `Reports` antippen. *(1 Tipp)*
  2. Filter konfigurieren: Berichtszeitraum (`Your reporting period`: Monat, Kalender, `This year`), Fahrtart (`All trip types`, `Business`, `Personal`), Fahrzeug und Option `Hide odometer` (Kilometerstand ausblenden). *(ca. 2 Tipps)*
  3. Auf `Preview PDF` oder `Show report details` tippen. Vorschau zeigt Zusammenfassung (`Summary`) mit Kilometern, Sätzen und Beträgen sowie Einzelfahrten. *(1 Tipp)*
  4. Export-Symbol antippen und `Download as PDF` oder `Download as Excel` wählen. Alternativ Maske `Send` öffnen (Name, E-Mail, Notiz) und auf `Send` tippen. *(ca. 3 Tipps)*
  - **Gesamtzahl der Tipps:** ca. 7 Tipps. E-Mail-Erinnerungen lassen sich in den Einstellungen automatisieren (V4 00:48).
- **MileIQ (V6 00:38–00:43, V7 01:36–01:38):**
  1. Umschlag-Icon (`Send Report`) in der Navigationsleiste antippen. *(1 Tipp)*
  2. Im Bestätigungs-Popup (`Send December report to: [E-Mail]`) auf `Send` tippen. *(1 Tipp)*
  - **Gesamtzahl der Tipps:** 2 Tipps.
- **Vimcar (V8 11:14–11:18):**
  1. Dokumenten-Icon im Fahrtenbuch-Reiter antippen. *(1 Tipp)*
  2. Im Screen `Fahrtenbuch Export` den Button `Beispiel-Export anzeigen` / `Exportieren` tippen. *(1 Tipp)*
  - **Aussehen des PDF:** Mehrseitiges PDF-Dokument mit Kopfdaten (Fahrer, Fahrzeug, Zeitraum), Zusammenfassung und lückenloser Fahrtenliste. KPMG-zertifiziert und GoBD-konform.

---

## Weitere Bildschirme

### Fahrzeuge, Orte, Arbeitszeiten

#### Fahrzeuge
- **Driversnote:** Bietet die Kopplung eines physischen Bluetooth-Senders (`iBeacon`) zur fahrzeugspezifischen Erkennung (V1 00:45: *„Searching for new iBeacons“* → *„iBeacon connected“*). Fahrzeugauswahl erfolgt über Dropdown (V2 00:56: `Ford`, `Jeep`, `Ford Focus`).
- **Vimcar:** Verwaltung über den Reiter `Garage` (V8 06:18) mit Statusanzeige (`Eingerichtet`) und Kompatibilitätsprüfung. Fahrzeugwechsel über Dropdown auf der Startseite (V8 06:09).
- **kfz-fahrtenbuch / Lexware:** Bieten Mehrafahrzeugverwaltung für Fuhrparks in den Pro-Tarifen (V9 07:38, 08:16).

#### Orte
- **Driversnote:** Verwendet vordefinierte und gespeicherte Orte (`Home`, `Office`, `Kensington Market`, `Company 1`), die in Fahrtkarten automatisch zugewiesen werden (V1 00:56, V2 00:20). Im Menü als eigener Reiter `Places` (V2 00:06, V3 00:27) oder Unterpunkt in den Einstellungen (V4 00:48).
- **MileIQ:** Orte können über ein Stecknadel-Icon direkt auf der Fahrtkarte angepasst und benannt werden (V7 01:13: z. B. `Microsoft Campus`, `SeaTac`).
- **Vimcar / kfz-fahrtenbuch:** Manuelle Adressanpassung über Stift-Symbol (V8 07:18). Integrierte Kontakt- und Adressverwaltung zur Verknüpfung von Standorten mit Kunden (V8 08:55, V9 08:16).

#### Arbeitszeiten & Automatisierungsregeln
- **Driversnote:** Verfügt in den Einstellungen über das Menü `Your work hours` (V2 01:05–01:24) bzw. `Tracking timer` (V5 00:50). 
  - **Regeln:** Fahrten innerhalb der Arbeitszeiten werden automatisch z. B. als `BUSINESS` vor-kategorisiert, Fahrten außerhalb als `PERSONAL`.
  - **Schalter:** `Auto-tracking outside work hours` (Ein/Aus) sowie `Only track within schedule`.
  - **Wochenraster:** Tagesgenaue Aktivierung (Mon–Sun) mit Schiebereglern für Start- und Endzeit (z. B. `8:00 AM` bis `4:00 PM`).
  - Weitere Automationsmodi: `Based on previous trip`, `Always as business`, `Always as personal` (V3 00:31).

---

## Einstieg und Bezahlseite

### Einstieg (Registrierung & Berechtigungen)
- **Driversnote:**
  - *Konto:* Registrierungsformular `Your details` mit Name, E-Mail, Passwort und Terms-Checkbox (V1 00:14, V3 00:14) oder Social-Login `Sign up with Google` (V5 00:26).
  - *Berechtigungen:* Standortabfrage `Location access` fordert explizit die Berechtigung *„All the time“* (*„Immer erlauben“*) für die Hintergrund-Aufzeichnung (V5 00:30–00:31).
- **MileIQ:**
  - *Konto:* E-Mail-Eingabe, Passwortfestlegung, E-Mail-Bestätigungslink und Weiterleitung über `dashboard.mileiq.com` zurück in die App (V7 00:17–00:41).
  - *Berechtigungen:* Erklärungsbildschirme für Standortberechtigung (System-Dialog *„Always Allow“*) und Benachrichtigungen (*„Allow“*) (V7 00:44–01:02).
- **Vimcar / Lexware:**
  - Der digitale Einstieg wird im Video übersprungen. Gezeigt wird die physische Ersteinrichtung durch Einstecken des OBD-Hardware-Steckers in die Diagnoseschnittstelle des KFZ (V8 02:12–02:39, V9 05:43).

### Bezahlseite, Stufen, Preise, Testzeit, Gratisgrenze

*Abwägung der Preisangaben bei Vimcar:* In Video 9 (frühere Übersicht) wird ein Pauschalpreis von 19,90 € mtl. genannt. In Video 8 (spezifischer Testbericht 2025, 15:20) werden die exakten Vertragslaufzeiten aufgeschlüsselt. Das neuere Video 8 gilt.

| App / Anbieter | Zeitpunkt der Anzeige | Preisstufen & Laufzeiten | Preise (Netto / Brutto) | Testzeit / Geld-zurück | Gratis-Grenze | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Driversnote** | Warnbanner in Einstellungen | Keine Preistabelle im Video gezeigt | Nicht im Video | Nicht im Video | **15 Berichts-Fahrten pro Monat** | Video 5 (00:37) |
| **Vimcar** | Bestellseite / Web-Overlay | 12 Monate Vertragslaufzeit<br>24 Monate Vertragslaufzeit | 24,90 € / Monat zzgl. MwSt.<br>21,90 € / Monat zzgl. MwSt. | 100 Tage Geld-zurück-Garantie (V9 07:27) | Keine Gratisversion | Video 8 (15:20), Video 9 (07:21) |
| **Lexware Fahrtenbuch** | Produktübersicht | Monatsabo<br>Jahresabo | 19,90 € / Mon. (23,68 € inkl. MwSt.)<br>238,79 € / Jahr (284,16 € inkl. MwSt.) | 100 Tage Geld-zurück-Garantie | Keine Gratisversion | Video 9 (06:47) |
| **kfz-fahrtenbuch** | Preistabelle | **Stufe 1 „APP“**<br>**Stufe 2 „PRO“**<br>**Stufe 3 „PRO PLUS“** | **Kostenlos** (0,00 €)<br>4,19 € / Mon. (jährl. Abrechnung)<br>15,99 € / Mon. (inkl. GPS-Stecker) | 100 Tage Geld-zurück-Garantie (V9 08:07) | Basis-App kostenlos (ohne Stecker/Web) | Video 9 (08:16) |

---

## Stärken und Beschwerden laut Videos

### Stärken
- **Driversnote:** Strikte Entkopplung von ungeprüften Fahrten (`Inbox` / `To review`) und fertigem Fahrtenbuch (`All trips`) (V2 00:06, V5 00:33); zeitsparende Massenbestätigung (`Approve all` / Web-Bulk-Editing) (V2 00:35, 00:54); zeitgesteuerte Automatisierung über Wochenarbeitszeiten (V2 01:05); Hardware-Zuordnung per iBeacon (V1 00:45); dezent sichtbare `Undo`-Schaltfläche nach Bestätigung (V2 00:33).
- **MileIQ:** Hocheffiziente 2-Wege-Wischgesten (Rechts = Geschäftlich, Links = Privat) (V6 00:21); erweiterte Unterkategorie-Auswahl per Wisch-und-Halte-Geste (V6 00:26); Berichtsversand mit einem Klick über permanentes Umschlag-Icon (V6 00:38).
- **Vimcar / Lexware (Deutsche Rechtskonformität):** Vollständige GoBD-Konformität und KPMG-Zertifizierung (V8 14:40, V9 01:51); automatische **7-Tage-Zwangs-Privatbuchung** für unbearbeitete Fahrten zum Schutz vor Steuernachzahlungen (V8 13:58); anschauliche Mischfahrt-Aufteilung per Schieberegler (V8 08:13); 1-Tipp-Privatfahrt-Kategorisierung ohne Ausfüllpflichten (V8 10:13); lückenlose Hardware-Aufzeichnung per OBD-Stecker (V9 05:43).

### Beschwerden & Hürden laut Videos
- **MileIQ:** Die Steuerungsgeste „Wischen und Halten“ zur Öffnung von Unterkategorien ist optisch nicht selbsterklärend und zwingend erklärungsbedürftig (V6 00:48).
- **Reine Software-Apps:** Abhängigkeit von permanent aktiven Hintergrund-Standortrechten (*„Immer erlauben“*) auf dem Smartphone (V5 00:31, V7 00:48).
- **Driversnote Free:** Harte Limitierung auf 15 gefahrte Berichts-Einträge pro Monat im Gratis-Modell (V5 00:37).

---

## Empfehlungen für unsere App

1. **Zweistufiges Posteingangs-Prinzip:** Aufbau einer ungeprüften `Inbox` für neu erkannte Fahrten mit Badge-Zähler, um unbestätigte Fahrten von der GoBD-konformen Gesamthistorie (`Fahrtenbuch`) zu trennen.
2. **Kombinierte Schnell-Kategorisierung:** Integration von schnellen Wischgesten für Hauptkategorien (nach MileIQ-Muster: Rechts = Geschäftlich, Links = Privat) zusammen mit direkt auf der Fahrtkarte platzierte Kategorie-Buttons (nach Driversnote-Muster).
3. **Rechtskonforme 7-Tage-Privat-Automatik:** Implementierung einer automatischen, unumkehrbaren Umwandlung von ungeprüften Fahrten in Privatfahrten nach Ablauf von 7 Tagen (nach Vimcar-Muster), um dem Nutzer GoBD-Sicherheit gegenüber dem Finanzamt zu garantieren.
4. **Erweiterte Arbeitszeit-Regelmaschine:** Möglichkeit zur Definition von Wochen-Arbeitszeiten mit Zeit-Schiebereglern, damit Fahrten innerhalb der Dienstzeit automatisch als „Geschäftlich“ und außerhalb als „Privat“ vorgeschlagen werden.
5. **Mischfahrt-Schieberegler:** Einbau eines visuellen Prozent-/Kilometer-Schiebereglers zur problemlosen Aufteilung von Teilstrecken (z. B. Kita-Stopp auf dem Weg zur Arbeitsstätte).
6. **Favoriten- und Anlass-Vorlagen:** Bereitstellung von vordefinierten Schnell-Auswahl-Buttons für wiederkehrende Fahrtanlässe (z. B. *Kundengespräch*, *Tanken*, *Werkstatt*) zur Reduktion von Tipparbeit bei Betriebsfahrten.
7. **Hybrid-Erfassung (Sensoren, Beacon, OBD):** Unterstützung der Aufzeichnung via Smartphone-GPS, iBeacon-Bluetooth-Kopplung sowie optionaler OBD-Stecker-Anbindung für maximale Flexibilität.
8. **1-Klick-Export mit Live-Vorschau:** Berichtsgenerierung im PDF- und Excel-Format inklusive einer Live-Summenberechnung (Kilometer, Beträge) direkt in der Vorschau und E-Mail-Versandfunktion aus der App heraus.

---

## Lücken (was kein Video zeigt)

- **Manuelle Kilometerstand-Eingabemaske:** Keines der Videos zeigt die konkrete Formularmaske zur manuellen Eingabe des Tacho-Standes (es sind nur Menüpunkte wie `Add odometer reading` oder `Odometer readings` zu sehen).
- **Detailliertes Formular für manuelle Fahrten:** Die Eingabemasken zur vollständigen manuellen Erfassung einer Fahrt von Hand fehlen in den Videos (nur Startansichten des Live-Trackings oder OBD-Erfassungen werden gezeigt).
- **Detail-Verwaltungsmasken für Orte und Fahrzeuge:** Ansichten zum Anlegen, Bearbeiten oder Löschen von Orten oder Fahrzeug-Stammdaten werden nicht im Detail vorgeführt (nur Dropdown-Filter und Karten-Karten sind sichtbar).
- **Änderungsprotokoll-Visualisierung (Audit Log):** Eine konkrete Darstellung des Änderungsprotokolls (Revisionshistorie) im PDF-Export oder in der App-Oberfläche wird nicht im Bild gezeigt (nur mündliche Erwähnung der GoBD-/KPMG-Konformität).
- **In-App-Bezahlflow:** Konkrete Bezahlbildschirme mit In-App-Kauf-Abwicklungen (Apple App Store / Google Play Billing) fehlen in allen Auswertungen.

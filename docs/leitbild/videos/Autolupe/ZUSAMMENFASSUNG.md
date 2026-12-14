# Leitbild aus Videos: Autolupe

Grundlage: 31 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:13 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: Fahrzeug-Check / Autolupe
**Ablagepfad:** `docs/leitbild/videos/Autolupe/`  
**Projekt-Chat-Bezug:** Chat „1 App-Programmierung › Fahrzeug-Check“ (Konto 2, Zweig `claude/fahrzeugcheck-leitbild`)  
**Datenstand:** 14.12.2026  

---

## Kurzurteil
Die detaillierten Fahrzeughistorien-Berichte von carVertical, autoDNA und CARFAX fokussieren sich auf grafische Kilometerverläufe, visuelle Schadensmarkierungen und chronologische Zeitleisten zur Betrugsprävention. Trotz ihrer hohen Relevanz beim Gebrauchtkauf zeigen die Berichte im Praxiseinsatz Schwächen bei der Datenvollständigkeit privat regulierter Schäden sowie ungenaue statistische Marktwertschätzungen. Für die App „Autolupe“ ergeben sich daraus Best-Practice-Muster wie die risikofreie Guthaben-Rückerstattung bei Datenmangel, übersichtliche Ampel-Statuskarten und mobile Barcode-Scanner für die Fahrgestellnummer.

---

## Menüleiste

| Position | Name original | Name deutsch | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **Kopfzeile (Desktop Web, carVertical)** | SAMPLE REPORT / PRICING / FOR BUSINESS / HELP | Musterbericht / Preise / Für Unternehmen / Hilfe | Navigation zu den statischen Infoseiten und der Preisübersicht. Rechtsbündig: Such-Icon, Sprachauswahl, Login, Registrieren, Kontakt. | Video 2 (00:08), 3 (00:00), 6 (00:18), 7 (00:16), 18 (00:00), 19 (00:00), 20 (00:00) |
| **Hamburger-Menü (Mobile Web, carVertical)** | Home / Sample Report / Pricing / For Business / Help / Log in / EN-EU / Contact us | Startseite / Musterbericht / Preise / Für Unternehmen / Hilfe / Anmelden / Sprache-Region / Kontakt | Vertikale Navigationsliste im mobilen Web-Layout. | Video 2 (01:30), 29 (00:15) |
| **Untere Menüleiste (Mobile App, carVertical)** | Početna / Uzorak izveštaja / Profil / Moji izveštaji | Startseite / Musterbericht / Profil / Meine Berichte | System-Navigationsleiste am unteren Bildschirmrand der nativen App. | Video 23 (01:17) |
| **Kopfzeile (Bericht intern, carVertical)** | Overview / Photos / Mileage / Title check / Damage / Natural disaster exposure / Market value / Specs / Safety / Timeline / Helpful tips | Übersicht / Fotos / Kilometerstand / Zulassungsprüfung / Schäden / Naturkatastrophen / Marktwert / Technische Daten / Sicherheit / Zeitleiste / Hilfreiche Tipps | Horizontale, teils scrollbare Reiterleiste im geöffneten Bericht zur Direktansteuerung der Abschnitte. | Video 3 (01:25), 4 (02:48), 5 (06:29), 9 (01:17), 11 (00:53), 18 (00:41), 19 (01:05), 29 (00:15), 30 (00:56) |
| **Kopfzeile (Konto-Dashboard, carVertical)** | Purchase reports / My reports / Transactions / Settings | Berichte kaufen / Meine Berichte / Transaktionen / Einstellungen | Linke Seitenleiste in der B2B-/Nutzer-Dashboard-Ansicht. | Video 4 (01:14) |
| **Seitenmenü (myCARFAX App)** | Garage / About / Settings / Help / Feedback | Garage / Über uns / Einstellungen / Hilfe / Feedback | Türkisfarbenes Ausklappmenü (Hamburger-Symbol oben links) für die App-Verwaltung. | Video 31 (00:21) |
| **Untere Menüleiste (myCARFAX App)** | Dashboard / History / Schedule / Costs / Shops | Übersicht / Historie / Wartungsplan / Kosten / Werkstätten | Hauptnavigation innerhalb der Fahrzeug-Detailansicht der Wartungs-App. | Video 32 (00:08), 33 (00:48) |
| **Kopfzeile (Desktop Web, autoDNA)** | Sample reports / How to buy? / Vehicle history / Reviews of Reports / Help centre | Musterberichte / Wie kaufen? / Fahrzeughistorie / Berichts-Bewertungen / Hilfezentrum | Navigationsreiter auf der autoDNA-Plattform. | Video 3 (03:24), 13 (00:00), 17 (00:00) |
| **Kopfzeile (Desktop Web, CARFAX)** | VOERTUIGHISTORIE / PRIJZEN / BUSINESS / WETEN | Fahrzeughistorie / Preise / Geschäftskunden / Wissen | Hauptnavigation der europäischen CARFAX-Webseite. | Video 14 (00:00) |

---

## Startseite (von oben nach unten)

### 1. carVertical (Web & Mobile Web)
*   **Rabattbanner (optional, ganz oben):** Gelbe Informationsleiste mit Rabatthinweis (z. B. „You've received an additional 20% discount“ oder „Otrzymałeś dodatkowe 30% rabatu“) und Schließen-Kreuz (Video 9 [00:00], Video 29 [00:41]).
*   **Header:** Firmenlogo links, Haupt-Navigationsreiter mittig, Sprach-/Regionen-Auswahl sowie Login- und Registrierungs-Buttons rechtsbündig (Video 3 [00:00], Video 19 [00:00]).
*   **Hero-Bereich:**
    *   Große Überschrift zur Vertrauensbildung (z. B. „Trust data, not words. Check any car's history in seconds“) (Video 3 [00:00]).
    *   Erklärender Untertitel über die Anzahl gescannter globaler Datenbanken (>900 Datenbanken in >40 Ländern) (Video 16 [00:09]).
*   **Eingabebereich:**
    *   **Pillen-Umschalter (nur in der mobilen Version von Video 29 [00:41]):** Tabs zur Auswahl zwischen „TABLICA REJESTRACYJNA“ (Kennzeichen) und „VIN“ (Fahrgestellnummer).
    *   **Eingabefeld:** Zentrales, weißes Textfeld mit dem Platzhaltertext „Enter VIN“ oder „FIN/Fahrgestellnummer eingeben“ (Video 2 [00:08], Video 5 [06:09]).
    *   **Aktionsknopf:** Gelber Button direkt neben oder im Feld mit der Aufschrift „Get report“, „CHECK CAR NOW“ oder „Auto überprüfen“ (Video 5 [06:09], Video 7 [00:16]).
    *   **Hilfe-Link:** Direkt unter dem Eingabefeld platziertes „I don't have a VIN“ oder „Ich habe keine FIN +“ (Video 3 [00:15], Video 16 [00:09]).
    *   **Kamera-Scan:** **Nicht vorhanden.** In keinem Video der Web-Oberflächen wird eine Kamera-Scan-Option für die FIN auf der Startseite gezeigt (Ausschreibung per Tastatur oder Kopieren/Einfügen).
*   **Social Proof & Partner:** Auflistung von Trustpilot-Bewertungen („4.5 / 5“) und Medienlogos (TopGear, Forbes, Reuters, IBM, EU-Förderungssiegel) (Video 7 [00:16], Video 8 [00:37], Video 18 [00:06]).
*   **Vorteils-Sektionen (beim Herunterscrollen):** 
    *   „Why smart car buyers start with carVertical“ (Kosteneinsparung, Schnelligkeit) (Video 18 [00:07]).
    *   Interaktive Grafik mit einem weißen Fahrzeugmodell und einem Schieberegler („Tatsächliche Historie“ deckt versteckten Frontschaden auf) (Video 10 [03:25]).
    *   „How it works“ mit einer 4-Schritt-Anleitung (VIN eingeben, Datensuche, Bezahlen, Bericht erhalten) (Video 10 [03:29], Video 18 [00:26]).

### 2. myCARFAX App (Startseite / Garage)
*   **Kopfzeile:** Blau/türkisfarbener Balken mit Hamburger-Menü-Icon links, Logo „myCARFAX“ mittig und der Option „Edit“ (Bearbeiten) rechts (Video 15 [00:03], Video 31 [00:24]).
*   **Bereich „Garage“:**
    *   Zentraler blauer Plus-Button „+ Add a Car“ (Auto hinzufügen) (Video 15 [00:03], Video 31 [00:24]).
    *   **Fahrzeugliste:** Zeigt alle hinterlegten Autos („Ryan's Sonata“, „Dad's Escape“ etc.) als Kacheln mit Foto, Modellbezeichnung und einem roten Benachrichtigungs-Badge („1“), der anstehende Wartungen oder offene Rückrufe signalisiert (Video 15 [00:03]).

---

## Kernabläufe

### Ablauf 1: „Bericht holen“ (carVertical Online-Plattform)
1.  **FIN eingeben:** Der Nutzer gibt die 17-stellige Fahrgestellnummer manuell ein oder fügt sie per Kopieren/Einfügen ein (1 Tipp) (Video 2 [00:15], Video 10 [06:23]).
    *   *Hinweis zur Fehlervermeidung:* Beim Tippen prüft das System die Länge in Echtzeit und blendet bei weniger als 17 Zeichen die Warnung „The VIN is too short. It should consist of 17 characters“ ein (Video 16 [00:09]).
2.  **Prüfung starten:** Klick auf den gelben Aktionsknopf („Get report“ / „Auto überprüfen“) (1 Tipp) (Video 2 [00:32], Video 5 [06:13]).
3.  **Ladevorgang abwarten:** Ein automatischer Zwischenbildschirm mit Ladekreis/Prozentanzeige zeigt an, welche Quellen (Polizei, Werkstätten, nationale Register) gerade durchsucht werden (0 Tipps) (Video 4 [01:47], Video 10 [06:23]).
4.  **Vorprüfung (Precheck):** Das System meldet den Erfolg der Erkennung („Success! We've detected this vehicle...“) und zeigt Marke, Modell (z. B. „Audi A4“ oder „Ford Focus“) sowie eine Vorschau der verfügbaren Datenkategorien an (0 Tipps) (Video 2 [00:35], Video 20 [01:21]).
5.  **Paketwahl:** Der Nutzer wählt auf der Precheck-Seite eines der drei angebotenen Guthaben-Pakete (1, 2 oder 3 Berichte) durch Anklicken der Optionskarte aus (1 Tipp) (Video 2 [00:35], Video 20 [01:22]).
6.  **Sonderrabatt prüfen (optional):** Es erscheint ein Pop-up mit der Abfrage nach Zusatzrabatten („Interested in a 15% discount?“). Nach Bestätigung wird eine E-Mail-Eingabe verlangt (ca. 2 Tipps) (Video 3 [00:38], Video 19 [00:02]).
7.  **E-Mail-Verbindung:** Eingabe der E-Mail-Adresse für das Kundenkonto und Bestätigung der AGB-Checkbox im Schritt „Your email“ (3 Tipps) (Video 9 [00:48]).
8.  **Zahlung ausführen:** Weiterleitung zur Bezahlseite („Payment“). Auswahl von PayPal, Kreditkarte oder Krypto und Abschluss des Bezahlvorgangs (ca. 2 Tipps) (Video 9 [00:57]).
9.  **Konto-Erstellung:** Das System meldet den erfolgreichen Kauf und legt im Hintergrund automatisch ein Nutzerkonto für die E-Mail-Adresse an (1 Tipp auf „View report“) (Video 9 [01:01]).
10. **Guthaben einlösen:** Sicherheitsabfrage „Confirm full report“ („Sind Sie sicher, dass Sie 1 Bericht für die FIN ... einlösen möchten?“) bestätigen (1 Tipp) (Video 9 [01:05]).
11. **Bericht generieren:** Ladebildschirm „Preparing your report...“ abwarten und Klick auf „View your report“ zum Öffnen (1 Tipp) (Video 9 [01:10]).
*   **Gesamtzahl der Tipps/Klicks (Erstkauf bis Bericht):** Ca. 11 Klicks (Video 9). Bei bereits vorhandenem Guthaben im angemeldeten Zustand verkürzt sich der Prozess auf ca. 3–4 Klicks (Video 4, 10, 23).

### Ablauf 2: „Fahrzeug hinzufügen & Barcode-Scan“ (myCARFAX App)
1.  **Fahrzeug-Erfassung starten:** In der „Garage“ auf das runde Plus-Symbol „+ Add a Car“ tippen (1 Tipp) (Video 31 [00:28]).
2.  **Scan-Modus aktivieren:** In der Maske „Add a Car“ direkt neben dem manuellen Textfeld auf das Barcode-Symbol „Scan“ tippen (1 Tipp) (Video 31 [00:37]).
3.  **Barcode einlesen:** Die Smartphone-Kamera öffnet sich automatisch. Der Nutzer richtet die Kamera auf den Barcode-Aufkleber am Türholm des Fahrzeugs und zentriert diesen im Rahmen (0 Tipps) (Video 31 [00:39]).
    *   *Hilfsmittel:* Bei Dunkelheit kann über den Button „Light“ direkt im Kamerasuchfeld die LED-Taschenlampe des Handys eingeschaltet werden (Video 31 [00:41]).
4.  **Identität bestätigen:** Die App liest die FIN aus und öffnet die Sicherheitsabfrage „Is this your VIN?“ mit der erkannten Nummer. Bestätigung mit „Yes“ (1 Tipp) (Video 31 [00:56]).
5.  **Daten laden:** Das Fahrzeug wird in die Garage geladen und zeigt sofort offene Sicherheitsrückrufe und Fahrzeugdaten an (0 Tipps) (Video 31 [01:02]).
*   **Gesamtzahl der Tipps/Klicks:** 3 Klicks (bzw. 4 Klicks inklusive manuellem Aufrufen der Garage).

### Ablauf 3: „Service manuell eintragen“ (myCARFAX App)
1.  **Kategorie wählen:** Auf dem Dashboard des Autos die fällige, rot markierte Wartungszeile (z. B. „Oil Change“) anwählen (1 Tipp) (Video 32 [01:24], Video 33 [00:57]).
2.  **Eintrag starten:** Auf das Drei-Punkte-Menü oben rechts tippen und „Add Oil Change Record“ (oder direkt auf „Add Record“) wählen (1 Tipp) (Video 33 [01:25]).
3.  **Arbeiten selektieren (Schritt 1 von 2):** Die durchgeführte Hauptarbeit ist vorausgewählt. Zusätzliche Aufgaben (z. B. „Tires rotated“, „Safety inspection“) können angehakt werden. Klick auf „NEXT“ (1 Tipp) (Video 33 [01:34]).
4.  **Eckdaten pflegen (Schritt 2 von 2):** 
    *   Auf das Feld „Date of Service *“ tippen, im Kalender-Popup das Datum wählen und mit „OK“ bestätigen (3 Tipps) (Video 33 [01:48]).
    *   Auf das Feld „Mileage at Service *“ tippen und den aktuellen Kilometerstand über die Tastatur eintragen (1 Tipp + Tastatur-Tipps) (Video 33 [01:57]).
    *   Über das Dropdown-Feld „Service Shop“ die Werkstatt oder „Self-Service (DIY)“ für Eigenleistungen auswählen (1 Tipp) (Video 33 [02:01]).
5.  **Speichern:** Auf den grünen Button „ADD RECORD“ tippen. Das Dashboard aktualisiert sich sofort und setzt den Status auf Grün (1 Tipp) (Video 33 [02:10]).
*   **Gesamtzahl der Tipps/Klicks:** Ca. 9 Klicks (inklusive Tastatureingaben).

---

## Weitere Bildschirme

### 1. Meine Berichte (Archiv-Übersicht)
*   **Kunden-Archiv (carVertical Web-Plattform):** Erreichbar über das Profil-Dropdown „My account“ -> „My Reports“ (URL: `carvertical.com/en/user/reports`). Zeigt eine Kachelliste aller generierten Berichte mit Fahrzeughersteller-Logo, Modellbezeichnung, Kaufdatum (z. B. „Purchased on 2019-09-18“), der FIN und einem blauen Button „View report“ (Video 7 [06:15]). Im oberen Bereich befindet sich ein permanenter Guthabenzähler („Reports remaining: 2“) mit dem Button „Get more“ (Video 7 [06:15]).
*   **Fahrzeug-Garage (myCARFAX App):** Dient als interaktive Archiv-Übersicht für bis zu 5 registrierte Fahrzeuge des Nutzers, dargestellt mit Bild, Name und roten Aktions-Badges (Video 15 [00:03], Video 31 [00:25]).

### 2. Konto / Anmeldung (Registrierung)
*   **Registrierungs-Bildschirm (Sign Up):** Aufrufbar über „Sign Up“ oben rechts (Video 20 [00:35]). Bietet drei große Social-Login-Buttons: „Continue with Google“, „Continue with Apple“ und „Continue with Facebook“ (Video 2 [01:25], Video 20 [00:38]). Darunter liegen klassische Eingabefelder für „Email“ und „Password“ sowie die Pflicht-Checkbox für AGB und Datenschutz (Video 20 [00:40]). 
*   **Anmelde-Bildschirm (Log In):** Ähnlich aufgebaut mit Social-Login-Buttons, Feldern für E-Mail und Passwort, dem gelben Button „Log In“ sowie den Links „Forgot your password?“ und „New to carVertical? Create a Free Account“ (Video 2 [01:25]).

### 3. Aufbau des Berichts (Detaillierte Struktur von oben nach unten)
*   **Bericht-Header:** Name des Fahrzeugs (z. B. „Ford Mustang“), die maskierte FIN, Kraftstoffart, Baujahr, Getriebetyp, Flagge des Herkunftslandes, Download-Optionen („Full report PDF“ / „Report summary PDF“), ein „Share“-Button sowie das Erstellungs- und ein einmonatiges Ablaufdatum (Video 4 [02:06], Video 18 [00:41]).
*   **Zusammenfassung (Summary/Overview):** Kompakt gestaltetes Kachelsystem mit Ampel-Farbskala (Grün = „Looks good“ / „Keine Probleme“; Gelb/Rot = „Needs attention“ / „Achtung“ / „Beware“) für die Hauptprüfbereiche: Kilometerstand, Schäden, Diebstahl, rechtlicher Zulassungsstatus, offene Sicherheitsrückrufe und gewerbliche Nutzung (Video 2 [01:55], Video 5 [06:29], Video 9 [01:17], Video 18 [00:41]).
*   **Chronologischer Verlauf (Spotted Activity / Timeline):** Vertikale Zeitleiste mit Daten, Ländern (inkl. Flaggen-Icons) und registrierten Ereignissen (z. B. „05/2017 Country unknown - Was manufactured“, „04/2021 Latvia - Ownership changed“) (Video 2 [02:47], Video 16 [01:04], Video 23 [01:36]).
*   **Diebstahl-Prüfung (Theft Check):** Tabellarische Übersicht der abgefragten internationalen Polizeidatenbanken (Tschechien, USA, Italien, Rumänien etc.) mit Statusanzeige (Grün = „No issues found“ / Rot = „Reported!“) (Video 2 [02:28], Video 8 [00:30]).
*   **Kilometerstand (Mileage / Odometer):** 
    *   **Liniendiagramm:** Ein interaktiver Verlaufsgraph über eine Zeitachse (Jahre auf X-Achse, Kilometer auf Y-Achse). Blaue Datenpunkte markieren reale Messungen bei TÜV-Prüfungen oder Werkstattbesuchen. Bei einer Manipulation (plötzlicher Kurvenabfall) wird die betroffene Zone gelb/rot schattiert und mit einer Warnblase („Possible odometer rollback!“) versehen (Video 2 [02:57], Video 11 [01:07], Video 19 [01:15]).
    *   **Zusatzdaten:** Letzter bekannter Stand, statistischer Durchschnittswert für das Modell und Anzahl der gefundenen Einträge (Video 4 [02:48], Video 11 [01:07]).
*   **Schadenregister (Damage / Assessment):**
    *   **Interaktive Grafik:** Eine 2D- oder 3D-Draufsicht/Silhouette des Fahrzeugs, auf der betroffene Unfallzonen (z. B. Kotflügel vorne links, Heck, Dach) gelb oder rot eingefärbt sind (Video 2 [02:09], Video 10 [03:36], Video 16 [00:37], Video 18 [00:53]).
    *   **Kostenschätzung:** Tabellarische Auflistung von Unfällen mit Datum, Land, geschätzter Reparaturkosten-Spanne (z. B. „€10,001 - €15,000“) und betroffenen Baugruppen (Kühlsystem, Karosserieteile) (Video 16 [00:37], Video 30 [00:58]).
*   **Fotogalerie (Photos / Recorded Images):** Ein Raster historischer Unfall-, Auktions- oder Händlerfotos, sortiert nach Aufnahmedatum (z. B. „UPLOADED 2017-04“). Bietet einen Vollbild-Diashow-Modus inklusive Nahaufnahmen der physischen Fahrgestellnummer am Auto (Video 2 [03:08], Video 19 [01:12], Video 29 [00:26]).
*   **Naturkatastrophen-Check:** Interaktive Landkarte zur Abfrage, ob der Fahrzeugstandort jemals in einem offiziellen Katastrophengebiet (Sturm, Flut) registriert war (Video 3 [01:25], Video 9 [01:33], Video 30 [01:09]).
*   **Marktwert (Market Value):** Horizontale Preisskala mit farbigem Balken zur Veranschaulichung der aktuellen Preisspanne für das Modell („Lowest price“, „Average price“, „Highest price“) (Video 9 [01:57], Video 16 [01:02]).
*   **Technische Daten (Specs):** Ausführliche Tabelle zu den Spezifikationen (Herstellungsjahr, Hubraum, Getriebe, Motorleistung, Werks-Ausstattungscodes) (Video 10 [07:13], Video 16 [01:04]).
*   **Modellspezifische Schwachstellen („Pay attention to“):** Liste bekannter Mängel des Fahrzeugtyps als Warnhinweis für die Vor-Ort-Inspektion (z. B. Kettenverschleiß bei TSI-Motoren) (Video 7 [11:04], Video 10 [07:14]).

---

## Einstieg und Bezahlseite

### Wann erscheint die Bezahlseite?
Die Bezahlseite wird im direkten Suchlauf unmittelbar nach der Eingabe der VIN und dem erfolgreichen Durchlaufen des kostenlosen Prechecks („Fahrzeug erkannt, Daten vorhanden“) aufgerufen, noch bevor das Dokument generiert wird (Video 2 [00:35], Video 20 [01:21]).

### Tarifstufen & Preise (Widersprüche aufgelöst nach Aktualität)
*   **carVertical Standard-Endkundenpreise (Web-Version, Stand late 2025/2026):**
    *   **Stufe 1 (Einzelbericht):** Einmalzahlung von **$29.99 USD** (Vollpreis, kein Rabatt) (Video 18 [01:41], Video 20 [01:22]). Im Euroraum liegt dieser Preis bei ca. **19,19 €** (Video 9 [00:24]) bis **24,99 €** (Video 17 [01:01]).
    *   **Stufe 2 („Most popular“ / 2 Berichte):** Preis pro Bericht: **$19.99 USD** (Gesamtpreis: **$39.98 USD**, -33% Rabatt) (Video 18 [01:41]). Im Euroraum: **16,99 € pro Bericht** (Gesamtpreis: **33,98 €**, -35% Rabatt) (Video 19 [00:21]) bzw. **11,99 € pro Bericht** (Gesamtpreis: **23,98 €**) bei Sonderaktionen (Video 9 [00:24]).
    *   **Stufe 3 („Best value“ / 3 Berichte):** Preis pro Bericht: **$17.99 USD** (Gesamtpreis: **$53.97 USD**, -40% Rabatt) (Video 18 [01:41]). Im Euroraum: **13,99 € pro Bericht** (Gesamtpreis: **41,97 €**, -46% Rabatt) (Video 19 [00:21]) bzw. **9,59 € pro Bericht** (Gesamtpreis: **28,78 €**) bei Sonderaktionen (Video 9 [00:24]).
*   **carVertical B2B-Preise für Autohändler (Gewerbliche Großabnehmer, Stand 2026):**
    *   Abnahme eines 100er-Pakets: **8,00 € Netto** (zzgl. MwSt.) pro Abfrage (Video 24 [07:58]).
*   **autoDNA-Preise:**
    *   Standard-Bericht: **24,99 €** (Video 17 [01:01]).
    *   Regionale Zusatzberichte (z. B. Belgien): **9,90 €** (Video 3 [03:24]) bis **6,40 €** im Checkout-Warenkorb (Video 3 [00:24]). Ein USA-Verlaufshistorienbericht wird beim Kauf des Hauptberichts oft als **0,00 €-Beigabe** hinzugefügt (Video 17 [01:06]).
*   **CARFAX & MotorCheck-Preise:**
    *   CARFAX-Einzelbericht (Web): ca. **$44.99 USD** laut Audio (Video 14 [01:30]) bzw. **19,99 €** im europäischen Web-Text (Video 14 [00:57]).
    *   MotorCheck-Einzelbericht: ca. **£9.99** bis **£10.00** (Video 12 [01:00]).

### Testzeit & Gratis-Grenzen
*   **Testzeit:** Eine kostenlose Testzeit existiert für keinen der kommerziellen Dienste (carVertical, autoDNA, CARFAX, MotorCheck). Alle Detailberichte sind sofort kostenpflichtig.
*   **Gratis-Grenze:** 
    *   Der „Precheck“ (die Bestätigung, dass das Fahrzeug existiert und Datensätze in Kategorien vorliegen) ist kostenlos (Video 3 [00:24], Video 20 [01:21]).
    *   Die Wartungs-App `myCARFAX` zur Servicehistorienführung ist komplett kostenfrei und werbefrei nutzbar, limitiert jedoch die „Garage“ auf maximal **5 speicherbare Fahrzeuge** (Video 15 [00:11], Video 31 [00:25]).

---

## Stärken und Beschwerden laut Videos

### Stärken der Plattformen
*   **Zuverlässige Betrugsaufdeckung bei Importen:** carVertical entlarvt zuverlässig wirtschaftliche Totalschäden („Salvage Titles“) aus den USA, die billig in Osteuropa repariert und in Westeuropa als „unfallfrei“ inseriert werden (Video 24 [03:14], Video 25 [01:39]).
*   **Intuitiver Kilometerverlauf:** Tachomanipulationen werden über die Liniendiagramme mit Warn-Markern auch für Laien auf den ersten Blick verständlich visualisiert (Video 2 [02:57], Video 29 [00:21]).
*   **Hoher Nutzwert durch historische Bilder:** Echte Unfall- und Auktionsbilder zeigen den realen Zustand des Autos in der Vergangenheit (Video 2 [03:08], Video 23 [02:51]).
*   **Psychologisch starker Precheck:** Die exakte Modellbestätigung (z. B. „Ford Focus“) vor der Bezahlung nimmt dem Kunden die Sorge, für einen „leeren“ Bericht zu bezahlen (Video 20 [01:21]).
*   **Faires Guthaben-System:** Automatische Credit-Rückerstattung, falls ein Bericht absolut keine Daten enthält, schützt den Kunden vor finanziellen Verlusten (Video 4 [05:45], Video 30 [01:31]).
*   **myCARFAX-Wartungsautomation:** Automatische Echtzeit-Synchronisation mit kooperierenden Werkstätten, sobald das Auto dort gewartet wird (Video 33 [03:43]).

### Beschwerden & Schwachpunkte
*   **Datenlücken bei Privat-Reparaturen:** Schäden, die privat ohne Versicherungsmeldung reguliert wurden, oder Wildunfälle, die nicht an Partnersysteme gemeldet wurden, fehlen in den Berichten komplett (Video 5 [17:48], Video 12 [04:05], Video 22 [04:05]).
*   **Ungenaue Fahrzeug-Wertermittlung:** Die statistischen Wert-Einschätzungen („Valuation“) liegen oft fernab realer Marktpreise (z. B. Schätzung auf £12.500 bei realen Marktangeboten von nur £5.000), da sie aktuelle Wirtschaftslagen und Online-Verkaufsplattformen nicht einbeziehen (Video 9 [02:13], Video 12 [04:55]).
*   **Fehlerhafte FIN-Zuordnungen:** Vereinzelt kommt es zu Modellverwechslungen (z. B. Einstufung einer Toyota-Fortuner-FIN als Toyota Hilux) (Video 4 [05:26]).
*   **Inkonsistente Datenfülle bei autoDNA:** Nutzer sehen vor der Bezahlung nicht, ob sie für 24,99 € einen detaillierten Bericht oder ein fast leeres Dokument erhalten (Video 17 [00:44]).
*   **Schlechter autoDNA-Support:** Kein Live-Chat, Kundenservice reagiert erst nach bis zu 48 Stunden per E-Mail (Video 17 [02:36]).
*   **Nerviges Post-Purchase-Upselling:** CARFAX drängt Nutzer nach dem Berichtskauf mit Händler-Links und Werbeanzeigen (Video 14 [02:35]).

---

## Empfehlungen für unsere App

1.  **Vorschau-Indikatoren zur Vertrauensbildung:** Implementiere vor der Bezahlschranke eine kostenlose Vorschau, die dem Nutzer über einfache Aktivitätsbalken anzeigt, in welchen Bereichen (z. B. Kilometerstand: 13 Einträge; Schäden: 2 Einträge) tatsächlich historische Daten vorliegen.
2.  **DSGVO-konforme Transparenz bei der Datenherkunft:** Biete im Bericht eine klare, verständliche Übersicht, aus welchen Datenbank-Kategorien (Versicherungen, Diebstahlregister, Prüforganisationen) die Daten stammen, um Vorwürfen von Datenschutzverletzungen oder willkürlichen Datensätzen aktiv entgegenzuwirken.
3.  **Integrierter Kombi-Scan mit automatischer Validierung:** Statte die mobile App mit einem OCR- und Barcode-Scanner aus, der Fahrgestellnummern direkt am Türholm oder aus den Fahrzeugpapieren ausliest, die 17 Zeichen verifiziert und eine manuelle Taschenlampen-Zuschaltung im Kamerasuchfeld erlaubt.
4.  **In-App-Gebrauchtwagen-Dashboard („Digitale Garage“):** Erlaube es Nutzern, geprüfte Fahrzeuge dauerhaft kostenlos in einem Dashboard zu speichern, um Wartungsintervalle (Ölwechsel, Reifen) einzupflegen, Belege direkt per Smartphone-Kamera als Foto hochzuladen und anstehende Fristen über eine Ampel-Dringlichkeit zu überwachen.
5.  **Regionale Postleitzahl-basierte Reparaturkalkulation:** Biete im Dashboard ein Werkzeug an, das für anstehende Standardreparaturen (z. B. Bremsscheibenwechsel) die durchschnittlichen Lohn- und Teilekosten basierend auf der Postleitzahl des Nutzers aufschlüsselt.
6.  **Unfall-Klassifizierung und Schadens-Disclaimer:** Unterscheide im Schadensbericht strikt zwischen strukturellen Chassisschäden (Sicherheitsrisiko) und kosmetischen Seitenschäden. Weise zudem proaktiv darauf hin, dass privat regulierte Unfälle ohne Versicherungsmeldung in keinem digitalen System erfasst werden können.
7.  **Fälschungssicherung für gedruckte Berichte:** Generiere auf jedem PDF-Berichtsexport einen dynamischen QR-Code. Autokäufer können diesen bei der Vor-Ort-Besichtigung scannen, um das Dokument in Echtzeit abzugleichen und sicherzustellen, dass der Verkäufer keine manipulierten Ausdrucke vorlegt.
8.  **Händler-Schnittstelle (B2B-Tarif-Toggle):** Platziere direkt auf der Preisseite einen sichtbaren Schalter für gewerbliche Autohändler, der unkompliziert Großkunden-Preise (z. B. Rabatt-Pakete für 50 oder 100 Abfragen) freischaltet.

---

## Lücken (was kein Video zeigt)

*   **Technische Schnittstellen (APIs):** Kein Video demonstriert die genaue technische Integration der Daten-Schnittstellen (APIs) oder wie die Echtzeitabfrage der unterschiedlichen staatlichen und privaten Register im Backend abläuft.
*   **Fahrzeug-Sonderfälle (Oldtimer):** Es wird in keinem Video gezeigt, wie das Abfragesystem mit historischen Fahrzeugen (Oldtimern) umgeht, die eine kürzere Fahrgestellnummer besitzen, welche nicht dem modernen 17-stelligen ISO-Standard entspricht.
*   **Nativer carVertical Mobile-Checkout:** Kein Video zeigt den vollständigen Bezahlprozess innerhalb einer nativen iOS- oder Android-App von carVertical (gezeigt werden nur Desktop-Screencasts oder die mobile Safari-Webansicht; Video 21 zeigt trotz des Titels „Aplicatie Android“ nur eine Play-Store-Suche nach einer Drittanbieter-App).
*   **Rechtliche Detail-Lösungen zur DSGVO:** Es wird nicht gezeigt, wie die datenschutzrechtlichen Löschungsansprüche von Vorbesitzern bezüglich Werkstatt- oder Schadenseinträgen in den jeweiligen Ländern rechtlich gelöst sind.

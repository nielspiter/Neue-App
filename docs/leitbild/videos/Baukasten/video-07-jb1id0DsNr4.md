# Baukasten-Friseur · Video 7: Salonized IFrame Tracking with Google Tag Manager

Link: https://www.youtube.com/watch?v=jb1id0DsNr4 · Zweck: Nr. 1 Salonized: Online-Buchungsformular auf Website einbinden und messen (EN) · ausgewertet 2026-12-14 19:24 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 46536 ein / 7185 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die detaillierte Auswertung des YouTube-Videos für Ihre Produktrecherche:

## Steckbrief

*   **Länge:** 08:26 Minuten (08:26)
*   **Sprache:** Englisch (00:01)
*   **Art:** Technisches Tutorial / Integrationsanleitung (00:03)
*   **Sichtbares Datum / App-Fassung:** 20. November 2025 (sichtbar in der Windows-Taskleiste unten rechts bei 00:00)
*   **Gerät:** Desktop-Webbrowser (Google Chrome auf Windows) (00:00)
*   **Gezeigte Apps:** Google Tag Manager, Google Analytics 4 (GA4), eine Demo-Website namens „Young Barbershop“ (gehostet auf Netlify under `youngbarbars.netlify.app`) mit integriertem Salonized-Buchungs-Widget (00:08), Codify (Code-Editor-Plattform) (01:48).

## Prüfung

Die ersten drei sichtbaren Elemente im Video:
1.  **00:00** – Die Benutzeroberfläche von Google Tag Manager mit dem geöffneten Konto „Young Barbershop“ und der Container-ID `GTM-THNCCGTR`.
2.  **00:00** – Ein kreisförmiges Webcam-Overlay des Sprechers im unteren Drittel des Bildschirms.
3.  **00:00** – Die Windows-Taskleiste am unteren Bildschirmrand mit dem Systemdatum „11/20/2025“ und der Uhrzeit „10:50 PM“.

## Befunde

### Menüleiste (Zahl, Namen, Reihenfolge der Reiter)

1.  **Demo-Website „Young Barbershop“ (00:08):**
    *   Es gibt eine obere Navigationsleiste mit **4 Haupt-Reitern**:
        *   „Home“ (Startseite)
        *   „Our Services“ (Unsere Dienstleistungen)
        *   „About Us“ (Über uns)
        *   „Contact“ (Kontakt)
    *   Rechts daneben befinden sich zwei auffällige Schaltflächen: „Call Now“ (Jetzt anrufen) und „Book No“ (Fehlerhafter Text im Video, gemeint ist „Book Now“ / Jetzt buchen).
2.  **Google Tag Manager (00:00):**
    *   **3 Haupt-Reiter oben:** „Workspace“ (Arbeitsbereich), „Versions“ (Versionen), „Admin“ (Verwaltung).
    *   **6 Menüpunkte in der linken Seitenleiste:** „Overview“ (Übersicht), „Tags“ (Tags), „Triggers“ (Trigger), „Variables“ (Variablen), „Folders“ (Ordner), „Templates“ (Vorlagen).
3.  **Google Analytics 4 (04:59):**
    *   **5 Menüpunkte in der linken Seitenleiste:** „Home“ (Startseite), „Reports“ (Berichte), „Explore“ (Exploratives Analysieren), „Advertising“ (Werbung), sowie ganz unten das Zahnrad-Symbol für „Admin“ (Verwaltung).

### Startseite von oben nach unten

*   **Demo-Website „Young Barbershop“ (00:08):**
    *   **Kopfzeile:** Logo „Young Barbershop“ auf der linken Seite, mittig die Navigationsreiter, rechts die Buttons „Call Now“ und „Book No“.
    *   **Hero-Sektion:** Großer schwarzer Hintergrund mit dem goldenen Schriftzug „Young Barbershop“. Darunter die Sub-Headline: *„Elevate your style with our premium hair coloring and barber services. Discover vibrant, personalized looks crafted by our expert stylists.“* (Werten Sie Ihren Stil mit unseren erstklassigen Haarfärbe- und Barbierservices auf...). Darunter zwei Buttons: „Call Now“ und „Book Now“.
    *   **Inhaltsbereich „Our Work“:** Überschrift „Our Work“ (Unsere Arbeit). Darunter ein eingebettetes YouTube-Video mit dem Titel *„ASMR - RELAXING HOT TOWEL SHAVE EXPERIENCE...“*.
    *   **Widgets:** Unten rechts schwebt dauerhaft ein roter Button mit einem Kalender-Icon und dem Text „Book appointment“ (Termin buchen) (00:12).

### Einstieg/Fragebogen Seite für Seite

Beim Klick auf „Book appointment“ (00:12) öffnet sich das Salonized-IFrame-Widget als modales Fenster über der Website:

1.  **Seite 1 – Dienstleistungsauswahl („Choose services“) (00:13):**
    *   *Kopfzeile:* Links eine britische Flagge zur Sprachauswahl. Titel „Choose services“ (Dienstleistungen auswählen). Rechts ein Schließen-Kreuz („X“).
    *   *Kategoriefilter:* Drei pillenförmige Tabs: „Coupes“ (Haarschnitte), „Barbe“ (Bart), „Coupe de cheveux“ (Haarschnitt).
    *   *Dienstleistungsliste:* Zeigt verfügbare Services mit Dauer und Preis an, z. B. „Coupe de cheveux“ (60 minutes, €30.00) oder „Taille de Barbe“ (30 minutes, €20.00). Ausgewählte Services erhalten ein rotes Häkchen-Symbol.
    *   *Fußzeile:* Zeigt die Summe (z. B. „Total €30,00“) und einen roten Button „Choose time“ (Zeit wählen).
2.  **Seite 2 – Terminauswahl („Choose appointment“) (01:24):**
    *   *Kopfzeile:* Titel „Choose appointment“ (Termin wählen).
    *   *Datumswahl:* Eine horizontale Leiste mit Wochentagen und Daten (z. B. 20. Nov, 21. Nov usw.).
    *   *Zeitraster:* Darunter die Überschrift „Available times on Friday, Nov 21“ (Verfügbare Zeiten am Freitag, 21. Nov) und ein Grid-Layout mit freien Uhrzeiten (z. B. 13:30, 14:00, 14:30 etc.).
3.  **Seite 3 – Kundendaten („Your details“) (01:27):**
    *   *Kopfzeile:* Titel „Your details“ (Ihre Daten). Ein Hinweis „*Required“ (Pflichtfeld).
    *   *Eingabefelder:* „First name“ (Vorname - im Video befüllt mit „Tracking“), „Last name“ (Nachname - befüllt mit „Test“), „Email address“ (E-Mail-Adresse - befüllt mit `test@gmail.com`), „Phone phone“ (Beschriftungsfehler im Widget; zeigt ein Flaggen-Auswahlmenü für die Ländervorwahl und ein Eingabefeld für die Nummer), „Comments“ (Anmerkungen).
    *   *Zusammenfassung:* Auflistung des gewählten Termins, der Dauer und des Gesamtbetrags.
    *   *Zustimmungen:* Zwei Checkboxen: „Save my information for the next time I make an appointment“ (Meine Daten für das nächste Mal speichern) und „I would like to receive newsletters“ (Ich möchte Newsletter erhalten).
    *   *Aktion:* Ein großer roter Button „Confirm appointment“ (Termin bestätigen).
4.  **Seite 4 – Bestätigung („See you soon!“) (01:33):**
    *   Ein großes rotes Häkchen-Symbol mit dem Text „See you soon!“ (Bis bald!).
    *   Anzeige des gebuchten Termins, der Uhrzeit und des Mitarbeiters (z. B. „dan“).
    *   Zwei Aktionsbuttons: „Add to calendar“ (Zum Kalender hinzufügen) und „Book another appointment“ (Einen weiteren Termin buchen).
    *   Unten links ein kleiner grauer Text: „Powered by Salonized“ (Unterstützt durch Salonized).

### Hauptaufgabe Schritt für Schritt mit Zahl der Tipps

**Hauptaufgabe:** Messung von Salonized-IFrame-Buchungen über Google Tag Manager (GTM) und Übergabe an Google Analytics 4 (GA4).

*   **Schritt 1 (00:39):** Google Tag Manager auf der Client-Website einbinden (wird im Video als bereits erledigt vorausgesetzt).
*   **Schritt 2 (00:51):** Den „Preview“-Modus (Vorschau) in GTM starten. URL der Website eingeben und auf „Connect“ klicken (00:55). *(Tipps zur Interaktion: 2)*
*   **Schritt 3 (01:15):** Eine Testbuchung im Widget durchführen, um zu demonstrieren, dass das IFrame-Verhalten standardmäßig keine GTM-Events auslöst. *(Tipps zur Interaktion: 5)*
*   **Schritt 4 (01:47):** Den fertigen JavaScript-Code für den „IFrame Event Listener“ aus der Video-Beschreibung bzw. Codify kopieren (01:52). *(Tipps zur Interaktion: 1)*
*   **Schritt 5 (02:08):** In GTM ein neues Tag erstellen. Tag-Typ „Custom HTML“ (Benutzerdefiniertes HTML) wählen (02:16). Den kopierten Code innerhalb von `<script>`-Tags einfügen (02:20). Als Trigger „All Pages“ (Alle Seiten) wählen (02:42). Das Tag unter dem Namen `cHTML - EventListener` speichern (02:52). *(Tipps zur Interaktion: 7)*
*   **Schritt 6 (03:01):** Den Vorschau-Modus erneut starten, um den Event-Listener zu testen. Erneut eine Testbuchung durchführen (03:17). Im GTM Tag Assistant prüfen, ob das Event `salonized_booking_Submitted` nach der Buchung erfolgreich im DataLayer erscheint (03:37). *(Tipps zur Interaktion: 5)*
*   **Schritt 7 (04:06):** In GTM einen neuen Trigger erstellen. Trigger-Typ „Custom Event“ (Benutzerdefiniertes Ereignis) wählen und den exakten Eventnamen `salonized_booking_Submitted` eintragen (04:17). Den Trigger als `Schedule Call - Trigger` abspeichern (04:26). *(Tipps zur Interaktion: 4)*
*   **Schritt 8 (04:43):** GA4-Anbindung vorbereiten. In GTM ein neues Google-Tag erstellen. Die Mess-ID (`G-N7PJM2CZV8`) aus den GA4-Admin-Einstellungen (Datenströme) kopieren (05:18) und im GTM-Tag einfügen (05:21). Trigger auf „Initialization - All Pages“ setzen (05:24) und das Tag als `GA4 - Config` speichern (05:30). *(Tipps zur Interaktion: 6)*
*   **Schritt 9 (05:53):** Das eigentliche GA4-Event-Tag erstellen. Tag-Typ „Google Analytics: GA4 Event“ wählen. Mess-ID eintragen, Event-Name frei definieren (im Video: `appointment_booked`) (06:14). Als Trigger den zuvor erstellten `Schedule Call - Trigger` zuweisen (06:28). Tag als `GA4 - Appointment Booked` speichern (06:33). *(Tipps zur Interaktion: 6)*
*   **Schritt 10 (06:55):** Gesamttest durchführen. GA4 „DebugView“ öffnen (07:13) und die GTM-Vorschau starten (07:17). Eine vollständige Testbuchung durchführen (07:38). Verifizieren, dass das Event-Tag in GTM feuert (07:58) und das Event `appointment_booked` in Echtzeit in GA4 ankommt (08:05). *(Tipps zur Interaktion: 5)*

*Geschätzte Gesamtzahl der Tipps (Interaktionen wie Klicks, Eingaben, Kopieren) für den gesamten Ablauf:* **ca. 42 Tipps**.

### Ergebnis/Fortschritt/Verlauf

*   Ohne den Custom Event Listener werden Interaktionen innerhalb des Salonized-IFrames im GTM-Vorschaumodus nicht registriert (01:37).
*   Nach der Implementierung des HTML-Skripts liest der Browser die `postMessage`-Daten des IFrames aus. Bei erfolgreicher Buchung wird das GTM-Event `salonized_booking_Submitted` inklusive Kundendaten (Vorname, Nachname, E-Mail, Telefonnummer, gewählte Dienstleistung, Preis) im DataLayer abgebildet (03:41).
*   In Google Analytics 4 (DebugView) ist der erfolgreiche Verlauf sichtbar: Zuerst werden die Standard-Events `session_start` und `page_view` erfasst (07:35), gefolgt von dem benutzerdefinierten Konvertierungs-Event `appointment_booked` unmittelbar nach Klick auf den Bestätigungsbutton im Widget (08:05).

### Einstellungen/Profil

*   Im Video werden keine persönlichen Profileinstellungen oder Kontoeinstellungen des Nutzers gezeigt. Es sind lediglich administrative Ansichten in Google Tag Manager (Workspace-Einstellungen) und Google Analytics (Verwaltung / Datenströme bei 05:05) zu sehen.

### Bezahlseite (wann, Stufen, Preise, Testzeit, Gratis-Grenze)

*   „nicht im Video“. Es wird zu keinem Zeitpunkt eine Preisseite, ein Bezahlprozess oder Informationen zu Tarifen von Salonized, GTM oder GA4 eingeblendet.

### Konto/Anmeldung

*   Der Sprecher arbeitet in bereits angemeldeten Konten (Google Tag Manager und Google Analytics). Ein Registrierungs- oder Login-Prozess wird nicht gezeigt oder erklärt.

### Stärken und Beschwerden

*   **Stärken (aus technischer Sicht im Video):**
    *   Salonized stellt über das IFrame strukturierte Daten (`bookingSubmitted`) via `postMessage` bereit. Dadurch können Entwickler/Marketer auch ohne direkten Zugriff auf den Quellcode des IFrame-Anbieters präzises Conversion-Tracking aufbauen (01:48).
*   **Beschwerden / Schwachstellen (im Video sichtbar):**
    *   *Widget-Fehler:* Auf Seite 3 des Buchungsformulars ist das Feld für die Telefonnummer fehlerhaft mit „Phone phone“ statt „Phone number“ oder „Mobile phone“ beschriftet (01:27).
    *   *Website-Fehler:* Der Buchungsbutton im Header der gezeigten Demo-Website hat einen Tippfehler: „Book No“ statt „Book Now“ (00:08).
    *   *Einschränkung:* Standard-GTM-Funktionen scheitern an IFrame-Barrieren. Ohne manuell eingefügten JavaScript-Code ist keine Erfolgsmessung der Buchungen möglich (01:37).

---

## Was für unsere App wichtig ist

1.  **Vermeidung von IFrames für Kernfunktionen:** Das Video verdeutlicht, wie kompliziert die Datenweitergabe (Tracking, Zustände) zwischen einer Website und einem eingebetteten IFrame ist. Für die eigene App-Entwicklung sollte das Online-Buchungsformular nativ in das System integriert sein, um nahtlosen Datenfluss ohne "Workarounds" (wie PostMessage-Listener) zu garantieren.
2.  **Qualitätssicherung bei Texten (Fehlervermeidung):** Fehler wie „Book No“ (00:08) im Menü oder „Phone phone“ (01:27) im Buchungs-Widget wirken unprofessionell. Alle Schaltflächen und Feldbezeichnungen müssen im eigenen Baukasten-Friseur linguistisch geprüft werden.
3.  **Strukturierte Event-Daten im DataLayer:** Das von Salonized genutzte Muster, bei einer erfolgreichen Buchung ein detailliertes JSON-Objekt (mit Name, Mail, Telefon, Preis, Service-Name) bereitzustellen (03:41), ist vorbildlich. Unsere App sollte standardmäßig eine saubere API- bzw. DataLayer-Schnittstelle für Marketing-Tools anbieten.
4.  **Einfachheit des Onboardings im Widget:** Der 4-stufige Aufbau des Salonized-Widgets (1. Dienstleistung -> 2. Zeit -> 3. Daten eingeben -> 4. Bestätigung) ist logisch, übersichtlich und lässt sich gut als Vorbild für die User Experience (UX) unserer eigenen Buchungslogik nutzen.
5.  **Dauerhafte Erreichbarkeit des Buchungs-Buttons:** Der unten rechts schwebende, auffällige rote Button „Book appointment“ (00:12) sorgt dafür, dass der Nutzer zu jedem Zeitpunkt der Recherche auf der Website mit nur einem Klick den Buchungsprozess starten kann. Dieses Pattern (Floating Action Button) sollte für die Friseur-Websites im Baukasten adaptiert werden.

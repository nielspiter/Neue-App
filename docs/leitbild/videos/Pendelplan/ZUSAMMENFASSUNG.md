# Leitbild aus Videos: Pendelplan

Grundlage: 30 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:18 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: App-Projekt „Getrennte Eltern“

**Ablage-Pfad:** `docs/leitbild/videos/Pendelplan/`  
**Zweck:** Fachtheoretische und praxisorientierte Zusammenfassung der Konkurrenzanalyse basierend auf 29 maschinell ausgewerteten YouTube-Videos (Marktführer: *OurFamilyWizard (OFW)*, *2houses/2homes*, *coParenter*, *TalkingParents*, *AppClose*).

---

## Kurzurteil (3 Sätze)
Etablierte Co-Parenting-Apps fokussieren sich auf absolute Revisionssicherheit, lückenlose Protokollierung und deeskalierende Kommunikationskanäle, um gerichtsfeste Beweismittel für Familiengerichte bereitzustellen. Trotz ihres hohen Funktionsumfangs weisen die Marktführer erhebliche Defizite auf, darunter visuell veraltete Desktop-Weboberflächen, ein Mangel an durchgängigem Deep-Linking bei Push-Benachrichtigungen sowie starre Bezahlschranken. Für die Entwicklung unserer eigenen App liegt der entscheidende Wettbewerbsvorteil in einem modernen Mobile-First-Design, kombiniert mit integrierten Beleg-Scannern (OCR), automatisierten Ferien-Aufteilungstools und einem fairen Familien-Flatrate-Preismodell.

---

## Menüleiste (Tabelle)

Die folgende Tabelle dokumentiert die Struktur und Entwicklung der Hauptnavigationen der analysierten Apps. Bei *OurFamilyWizard* wird die neuere, konsolidierte Desktop-Fassung (ab 2024) gegenüber den älteren Versionen (2011/2018) priorisiert.

| Position | Name original | Name deutsch | Inhalt / Funktion | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- |
| **OFW Desktop (Neu)** | | | | |
| 1 | Calendar | Kalender | Kalenderraster, Feiertage, Umgangsplaner, Terminerstellung | Video 2 (01:22), Video 6 (00:13) |
| 2 | Messages | Nachrichten | Chatverlauf, Korrespondenz, ToneMeter-Prüfung | Video 2 (01:22) |
| 3 | Journal | Tagebuch / Journal | Chronologische Liste aus "Moments" und GPS-Check-ins | Video 2 (01:22), Video 4 (00:08) |
| 4 | Expenses | Ausgaben | Finanz-Dashboard, Kostenaufteilung, OFWPay | Video 2 (01:22), Video 7 (00:10) |
| 5 | Calls | Anrufe | Telefonie (Audio/Video), Anruflisten, Einverständnisverwaltung | Video 2 (01:22), Video 20 (07:32) |
| 6 | Info Bank | Infobank | Stammdaten, Notfallkontakte, medizinische Infos, Dokumente | Video 2 (01:22), Video 3 (00:11) |
| **OFW Mobile (Neu)** | | | | |
| Schnellzugriff | Add Item | Element hinzufügen | Schwebende Schnellstart-Knöpfe für: Pin (Check-in), Kalender (Termin), Dollar (Ausgabe), Umschlag (Nachricht), Kamera (Journal), Dokument (Info Bank) | Video 5 (00:06 / 02:35), Video 29 (00:27) |
| **2houses (Desktop)**| | | | |
| 1 | Calendar | Kalender | Umgangskalender mit Farbcodes und Mustern | Video 10 (00:58), Video 11 (00:37) |
| 2 | Finance | Finanzen | Ausgaben-Tracker, Tortendiagramme | Video 10 (01:25), Video 11 (00:44) |
| 3 | Messages | Nachrichten | Unlöschbarer Chatverlauf | Video 10 (01:25) |
| 4 | Journal | Tagebuch | Notizen zu Befinden, Gesundheit, Fotos | Video 10 (01:25) |
| 5 | Information Bank| Info-Bank | Bankdaten, medizinische Akte, Dokumente | Video 10 (01:25) |
| **coParenter Mobile**| | | | |
| Leiste unten | Navigation | Navigation | Standard-Icons: Home, Messaging, Schedule (Kalender), Search/Explore, Profile/Settings | Video 14 (00:21) |

---

## Startseite (von oben nach unten)

### 1. OurFamilyWizard (OFW) Mobile App (Video 5, 20, 28)
*   **Kopfzeile:** App-Name „OurFamilyWizard“, gefolgt von einer personalisierten Begrüßung (z. B. „Welcome, Taylor“).
*   **Bereich „Notifications“ (Benachrichtigungen):** Drei farblich hervorgehobene Kacheln mit dynamischen Zählern für ausstehende Aktivitäten:
    *   „Unread Messages“ (Ungelesene Nachrichten)
    *   „Reimbursable/Outstanding Expenses“ (Ausstehende Ausgaben)
    *   „Upcoming Events“ (Anstehende Termine)
*   **Bereich „Add Item“ / „Add New“:** Ein Schnellstart-Raster mit Kacheln für den direkten Absprung in Kernaktionen (z. B. „+ Event“, „+ Expense“, „+ Message“, „+ Journal Entry“).
*   **Modul-Raster (ab 2024):** 8 quadratische Kacheln in zweispaltiger Anordnung für die Hauptfunktionen (Calls [mit Label „New!“], Calendar, Messaging, Expenses, ToneMeter, Info Bank, Journal, Pro Access).

### 2. OurFamilyWizard (OFW) Desktop Web-Oberfläche (Video 2, 7, 21, 24, 25)
*   **Top-Header:** Blaue Menüleiste mit den 6/7 Hauptreitern. Rechts daneben Hilfelinks, Support-Hinweise, System-Glocke und das Nutzerprofil mit Initialen-Icon.
*   **Dreispaltiges Hauptlayout:**
    *   *Linke Spalte (Seitenleiste):* Box „Last Viewed“ (unmanipulierbare Anzeige, wann die Kinder oder der Co-Elternteil das System zuletzt aufgerufen haben, inklusive IP/Zeitzone). Darunter im Ausgaben-Modul der Bereich „Totals“ („John owes you: $X / You owe John: $Y“) sowie das jeweilige vertikale Untermenü.
    *   *Mittlere Spalte:* Begrüßungsbanner („Good afternoon“) und darunter das große Arbeitsfenster (z. B. das interaktive Monats-Kalenderraster mit farblichen Eltern-Balken, die Ausgabentabelle oder die Journal-Chronik).
    *   *Rechte Spalte:* Detail-Ansichten des jeweils ausgewählten Eintrags (z. B. „Expense Details“ mit Beleg-Miniatur und der lückenlosen History „Created -> Approved -> Paid“).

### 3. coParenter Mobile App (Video 14)
*   **Kopfzeile:** Logo-Schriftzug „coParenter“ und ein Schnellhilfe-Symbol (`?`).
*   **Hauptbereich oben:** Bildkarussell mit kreisrunden Kinderfotos.
*   **Hauptbereich Mitte:** Ein kompaktes 2x3-Kachelraster für die Kernfunktionen (Messaging, Get Help, Requests, Your Children, Schedule, Check-in).
*   **Hauptbereich unten:** Ein redaktioneller Content-Feed („Article Feed“) mit Ratgeber-Beiträgen für getrennte Eltern (z. B. Oprahs Childhood Trauma Interview).
*   **Fußzeile:** Statische 5-teilige Symbol-Navigationsleiste.

---

## Kernabläufe

### 1. Umgangsplan anlegen (Parenting Schedule)
*Getestet in OFW Web (Video 2, 6, 19, 20, 24, 25, 32); geschätzter Aufwand: 4 bis 8 Klicks.*

1. Klicke im Reiter „Calendar“ in der linken Seitenleiste auf „Parenting Schedule“ bzw. „Parenting schedule builder“ (1 Klick).
2. Klicke auf den Button „New Schedule“ (1 Klick).
3. Trage die Kopfdaten ein:
    *   *Title:* Name des Plans (z. B. „Summer Schedule (Rachel)“). *Tipp: Den eigenen Namen in Klammern ergänzen, um die Urheberschaft für den Partner transparent zu machen.*
    *   *Interval:* Wiederholungsrhythmus aus Dropdown wählen (Standard: „2 Weeks“).
    *   *Begins / Ends:* Start- und Enddatum über das Kalender-Widget wählen.
    *   *Children:* Auswahl der betroffenen Kinder über Checkboxen.
4. Umgangs-Rotation einrichten: Nutze vordefinierte Vorlagen wie „2-2-5-5“ oder „2-2-3“ (1 Klick). Im Zwei-Wochen-Raster werden Übergabezeiten (z. B. „3:30 PM“) und die Zuständigkeiten („Rachel Beck“ oder „Other Parent“) pro Wochentag definiert.
5. Klicke auf „Save“ / „Create“ (1 Klick). Der Plan wird farbcodiert in den Hauptkalender übertragen. *Tipp: Ein separater Ferienplan überschreibt das Standard-Raster für den definierten Zeitraum automatisch.*

### 2. Tauschanfrage erstellen (Schedule Change / Trade/Swap)
*Getestet in OFW Web (Video 19, 20, 24, 25, 32); geschätzter Aufwand: 2 bis 7 Klicks.*

1. Klicke im Kalender-Menü auf „New Schedule Change Request“ / „Trade“ (1 Klick).
2. Wähle den Typ über Radio-Buttons: Einseitige Änderung („One-way change“) oder zweiseitiger Gegentausch („Two-way exchange“). *Tipp: Biete immer einen direkten Gegentausch an, um die Akzeptanz des Partners zu erhöhen.*
3. Definiere das betroffene Zeitfenster („FROM“ / „UNTIL“) über das Datums- und Uhrzeit-Widget.
4. Bei einem Gegentausch: Trage im Feld „In exchange for...“ die angebotenen Ersatzzeiten ein.
5. Setze eine feste Rückmeldefrist im Feld „Respond Before“ / „This offer will expire if not responded to before“. *Tipp: Dies nimmt kurzfristigen Entscheidungsdruck vor Übergaben.*
6. Trage eine Begründung im Freitextfeld „Reason“ ein. *Tipp: Halte den Text extrem kurz, sachlich und geschäftsmäßig.*
7. Klicke auf „Submit Request“ / „Trade“ (1 Klick).
8. Der Empfänger erhält eine Benachrichtigung und klickt auf „Approve“ (Zustimmen), „Decline“ (Ablehnen) oder „Decline & Propose Change“ (Gegenangebot machen). Bei Zustimmung aktualisiert das System den Kalender automatisch in einem Schritt.

### 3. Ausgabe erfassen und aufteilen (Expenses)
*Getestet in OFW Web/Mobile (Video 1, 2, 5, 7, 19, 20, 21, 25, 27, 29, 32); geschätzter Aufwand: 9 bis 10 Klicks.*

1. Navigiere zu „Expenses“ und klicke auf „+ Create expense“ / „Add Expense“ (1 Klick).
2. Wähle im Dropdown „What are you doing?“ die Option „Request reimbursement“ (Rückerstattung anfordern) (1 Klick).
3. Wähle über Radio-Buttons aus, wer wem das Geld schuldet („Who owes“) (1 Klick).
4. Gib den Namen der Ausgabe ein (z. B. „Swimming Lessons“ oder „soccer equipment“).
5. Wähle die Kategorie aus dem Dropdown (z. B. „Sports (75/25)“). *Tipp: Standard-Aufteilungsquoten (z. B. 50/50 oder 70/30) sollten im Vorfeld fest für Kategorien hinterlegt werden, um Rechenfehler und Diskussionen zu vermeiden.*
6. Trage die Gesamtsumme im Feld „Amount“ ein. Das System berechnet die Anteile sofort automatisch.
7. Ordne die Ausgabe im Dropdown „Children“ dem entsprechenden Kind zu.
8. Trage das Kaufdatum bei „Purchase Date“ ein.
9. Beleg über „Receipt File“ -> „Choose File“ anhängen. *Tipp: Das Belegfoto sollte direkt in der App mit der Kamera aufgenommen werden, um Medienbrüche zu vermeiden.*
10. Klicke auf „Create“ / „Save“ (1 Klick). Die Forderung wird an den Partner übermittelt (Status: „Open“).
11. Der Partner klickt nach der Prüfung auf „Approve“ (Genehmigen) oder „Refuse“ (Ablehnen).
12. Die Begleichung kann direkt in der App via „OFWPay“ (Dwolla/Plaid-Schnittstelle) durchgeführt werden.

### 4. Anrufe-Funktion nutzen (Calls)
*Getestet in OFW (Video 2, 5, 6, 7, 18, 19, 20); geschätzter Aufwand: 3 Klicks.*

1. Navigiere zu „Calls“ -> „Manage Consent“ (Einwilligung verwalten). Beide Elternteile müssen die Schieberegler für „Audio Call Consent“ und/oder „Video Call Consent“ auf „ON“ stellen. *Tipp: Diese Zustimmung kann jederzeit widerrufen werden, um Grenzen zu setzen.*
2. Klicke im Calls-Reiter auf „Audio Call“ oder „Video Call“ (1 Klick). *Tipp: Der Anruf läuft verschlüsselt über das Internet (VoIP), es müssen keine privaten Handynummern ausgetauscht werden.*
3. Auf dem Empfängergerät erscheint der Anrufbildschirm mit den Optionen „ANSWER“ und „DECLINE“.
4. Bei Aktivierung einer Aufzeichnung („Recorded Call“): Bestätige die Abfrage „Would you like this call to be recorded?“ vorab mit „Yes, Record“. Der Angerufene wird vor dem Abheben per Audio-Ansage und Texteinblendung gewarnt: „This call is being recorded“. *Tipp: Ein heimliches Mitschneiden ist durch dieses Zwei-Parteien-Einwilligungs-Verfahren technisch ausgeschlossen.*
5. Nach Beendigung wird das detaillierte Protokoll (Stummschaltungen, Kamera-Wechsel) im „Activity Log“ und (je nach Tarifstufe) die Aufnahme/das AI-Transkript im System hinterlegt.

---

## Weitere Bildschirme

### 1. Journal / Check-in
*   **Zweigeteiltes System:** Unterscheidung zwischen „Moments“ (persönliche Zeitleiste) und „Check-ins“ (GPS-Nachweise).
*   **Moments:** Dient dem Austausch von Fotos, Meilensteinen und Erinnerungen. Die Bilder werden beim Hochladen automatisch von EXIF- und GPS-Metadaten gereinigt (Datenschutz für Frauenhäuser/Gefährdungssituationen). Kann privat gehalten oder gezielt geteilt werden.
*   **Check-ins:** Ermöglicht die GPS-basierte Verifizierung bei Übergaben. Ein Check-in ist nur möglich, wenn sich das Mobilgerät im Radius von maximal 500 Fuß (ca. 152 Meter) um die reale Position befindet. Das System erzeugt eine Google-Maps-Karte mit einer Stecknadel und einem manipulationssicheren, unlöschbaren Zeitstempel (Datum, Uhrzeit, Adresse). Vordefinierte Schnell-Buttons („I'm here.“ / „Me too.“) erleichtern die Bedienung.

### 2. Info Bank (Informationsdatenbank)
*   **Zentraler Datensafe:** Strukturierte, unlöschbare Ablage wichtiger Dokumente zur Vermeidung von Informations-Vorenthaltung.
*   **Unterbereiche (Kacheln & Seitenleiste):**
    *   *Family Vitals:* Sozialversicherungsnummer, Geburtsdaten, Blutgruppen, Kleider-, Hosen- und Schuhgrößen (erfordert regelmäßige Pflege).
    *   *Health:* Impfpässe („Immunizations“), Allergien, Medikationen, ärztliche Testergebnisse.
    *   *Education:* Schulen, Stundenpläne, Lehrer-Kontakte, Formulare.
    *   *Activities:* Trainingspläne, Kontaktdaten von Trainern, Hobbys.
    *   *MyFiles:* PDF- und Bildarchiv für Dokumente wie Einverständniserklärungen, Versicherungskarten oder Gerichtsentscheide.
    *   *Financial:* Hinterlegte Bankverbindungen für den direkten Kostenausgleich.

### 3. PDF-Bericht (Reporting)
*   **Gerichtsfeste Exporte:** Alle Bereiche der Apps bieten den Export hochgradig strukturierter, nicht manipulierbarer PDF-Dokumente an.
*   **Sicherheits-Metadaten:** Jedes generierte PDF enthält am Kopf- oder Fußzeilenrand unlöschbare Systeminformationen: Erstellungsdatum, Uhrzeit, Zeitzone, IP-Adresse sowie die Information, welcher Benutzer den Export veranlasst hat.
*   **Verfügbare Berichte:**
    *   *Message Report:* Vollständiger Chatverlauf inklusive sekundengenauer Anzeige, wann eine Nachricht gesendet („Sent“) und wann sie vom Partner das erste Mal geöffnet wurde („First Viewed“).
    *   *Expense Report / Reconciliation Report:* Übersicht aller offenen, abgelehnten und bezahlten Posten zur monatlichen Verrechnung.
    *   *Call Activity Report / Transcripts:* Telefonieprotokolle und AI-generierte Wort-für-Wort-Transkripte der Gespräche.
    *   *Journal Report:* Chronik aller Momente und verifizierten GPS-Check-ins.
    *   *Sign-In History:* Exakte Liste aller Login-Zeiten und genutzter IP-Adressen der Eltern.

---

## Einstieg und Bezahlseite

### 1. Registrierungs-Onboarding (OFW, Video 25)
1.  **Abo-Typ wählen:** Auswahl zwischen „Family Subscription“ (Elternteil) und „Professional Subscription“ (Anwalt, Richter, Mediator).
2.  **Verknüpfungs-Abfrage:** „Does your co-parent already have an OurFamilyWizard account?“ (Ja / Nein).
3.  **Formular Schritt 1:** Eingabe von Vorname, Nachname, E-Mail-Adresse (Bestätigung), Telefonnummer, Rechnungsadresse, Zeitzone, einer Sicherheitsfrage mit Antwort sowie einer 4-stelligen Sicherheits-PIN. Optionale Eingabe der E-Mail-Adresse des Partners zur automatischen Einladung.
4.  **Zahlungsmethode:** Hinterlegen der Zahlungsdaten (Kreditkarte/PayPal).

### 2. Tarife, Preise und Konditionen (Neuere Tarife gelten)

#### A. OurFamilyWizard (OFW)
*   **Gratis-Testphase:** Keine standardmäßige kostenfreie Testphase (Video 2), jedoch eine **30-tägige Geld-zurück-Garantie** (Video 25, 28).
*   **Tarifstufen (jährliche Abrechnung pro Elternteil):**
    *   *„Choose your own“ / À la carte:* **$110.00 / Jahr** (früher $99.00 in V25). Beinhaltet Basisfunktionen, OFWpay, unbegrenzte PDF-Exporte und Profi-Zugang; Dateispeicher: 1 GB. Der deeskalierende Tonalitätsfilter „ToneMeter™“ ist für **$10.00 / Jahr** optional zubuchbar.
    *   *„Essentials“:* **$149.99 / Jahr** (beliebtestes Paket). Inklusive 5 GB Speicher, ToneMeter™ und 45 Telefonminuten pro Monat.
    *   *„Premium“:* **$216.00 / Jahr**. Unbegrenzte Telefonminuten, OFWpay ohne Limits, unbegrenzter Speicherplatz, beglaubigte Berichte.
    *   *„Max“:* **$299.88 / Jahr**. Alles aus Premium, plus Speicherung und AI-Transkription von Telefonaten (Aufnahmen werden für 90 Tage auf dem Server gesichert).
*   **Gebührenbefreiungen (Fee Waivers / Scholarship Accounts):** OFW bietet bedürftigen Eltern (Empfänger von Prozesskostenhilfe, staatlichen Hilfen wie Medicaid oder WIC) sowie Opfern häuslicher Gewalt nach Prüfung eines Härtefallantrags die Vollversion **dauerhaft kostenlos** an (Video 19, 20, 25, 31).
*   **Kostenlose Dritt-Accounts:** Kinder, Großeltern, Nannys („Third-Party Accounts“) sowie verknüpfte Fachkräfte wie Richter oder Mediatoren („Professional Accounts“ / „Pro Access“) nutzen die App über spezielle Zugänge **völlig kostenfrei** (Video 2, 5, 19, 20, 32).

#### B. 2houses / 2homes
*   **Gratis-Testphase:** **14 Tage kostenlos** („14-day trial“) (Video 10). Keine dauerhaft kostenlose Basisversion.
*   **Preismodell:** **$14.17 / Monat** (abgerechnet als **$170.00 jährlich**). 
*   **Besonderheit:** „ONE ACCOUNT, ONE PRICE“ – Eine einzige Lizenz deckt die gesamte Familie (beide Elternteile) ab (Video 10).

#### C. TalkingParents
*   **Preise:** Bietet eine eingeschränkte, kostenlose Web-Option. Die App-Nutzung/Vollversion kostet **$144.00 / Jahr**. Hohe Zusatzgebühren für PDF-Downloads (z. B. $49.99 für temporären 24h-Export-Zugriff) (Video 12, 20).

#### D. AppClose
*   **Preise:** **Komplett kostenlos** (Video 12, 20).

---

## Stärken und Beschwerden laut Videos

### Etablierte Stärken
*   **Manipulationsschutz & Beweiskraft:** Einmal gesendete Nachrichten, hochgeladene Rechnungen und GPS-Check-ins können nachträglich von keinem Nutzer editiert oder gelöscht werden (Video 1, 2, 10, 20, 25, 32).
*   **ToneMeter (KI-Sprachfilter):** Der „emotionale Rechtschreibprüfer“ warnt bereits beim Eintippen vor aggressivem, herabsetzendem oder demütigendem Tonfall und schlägt sachliche Alternativen vor (Video 15, 19, 20, 25, 26, 27).
*   **Lese- und Aufrufsysteme:** Unmanipulierbare Lesebestätigungen („Viewed on [Date/Time]“) entziehen der Gegenseite jegliche Ausrede („Ich habe die Nachricht nie erhalten“) (Video 2, 15, 19, 20, 23, 25).
*   **OFWPay:** Die direkte Kopplung von Rechnungs-Upload, automatischer Anteilsberechnung und digitaler In-App-Bezahlung schützt vor Falschbehauptungen über angebliche Bar- oder Scheckzahlungen (Video 2, 7, 20, 27, 29).
*   **Neutraler Fachkräfte-Zugang:** Anwälte, Mediatoren und Richter können Berichte direkt, kostenlos und für die Eltern völlig unsichtbar exportieren (Video 2, 5, 19, 20, 25).

### Bekannte Schwächen & Beschwerden

#### 1. OurFamilyWizard (OFW)
*   **Veraltetes UI/UX-Design:** Die Benutzeroberfläche wirkt textlastig, kleinteilig und auf Desktop- wie Mobilgeräten stark veraltet (Video 20, 24, 28).
*   **Fehlendes Deep-Linking:** Klickt ein Nutzer auf eine Push-Benachrichtigung über eine Terminänderung, springt die App *nicht* zu dem betroffenen Termin. Man muss manuell in den Posteingang wechseln, die Details lesen und den Termin im Kalender selbst suchen (Video 6, 28).
*   **Fehlendes Kommentarfeld bei Rechnungsablehnung:** Lehnt ein Elternteil eine Ausgabenforderung ab („Refuse“), bietet die Zahlungsmaske keine Möglichkeit zur direkten Begründung. Der Nutzer muss das Modul wechseln und eine separate Nachricht schreiben, um den Grund gerichtlich nachweisbar zu dokumentieren (Video 7).
*   **Technische Instabilität der Mobil-App:** Synchronisationsfehler führen dazu, dass Ausgaben-Einträge auf dem Smartphone mehrfach gespeichert werden müssen, um nicht verloren zu gehen. Uploads größerer Dateien dauern extrem lange und bieten keine Erfolgsbestätigung (Video 28).
*   **Starre Kalenderrechte:** Der Kalender ist nicht vollkommen schreibgeschützt; Co-Eltern können vom anderen erstellte Termine nachträglich bearbeiten oder löschen (Video 6).
*   **Begrenzte Daten-Aufbewahrung:** Transkripte und Aufzeichnungen von Telefonaten werden nach 90 Tagen automatisch und unwiderruflich vom Server gelöscht (Video 19, 20).
*   **ToneMeter-Austricksung:** Missbräuchliche Elternteile nutzen den Filter gezielt, um beleidigende Absichten hinter extrem höflichen Formulierungen zu maskieren („fake nice“) (Video 19).

#### 2. Konkurrenz-Schwächen
*   **2houses:** Keine native OCR-Belegerfassung für Quittungen; die rein manuelle Eingabe aller Finanzdaten wird als extrem mühsam beschrieben (Video 10). Die App neigt auf Mobilgeräten zu häufigen Abstürzen (Video 10).
*   **AppClose:** Rebecca (Video 20) warnt ausdrücklich vor AppClose: Nutzer können dort den Chat eigenständig deaktivieren („disable chat“) und somit die Kommunikation blockieren oder ihr gesamtes Nutzerkonto willkürlich löschen, was wichtige Beweismittel für das Gericht zerstört.

---

## Widersprüche zwischen den Videos

*   **Widerspruch 1: Beleg-Scanner bei 2houses**
    *   *Video 10 (01:45):* Der Tester bemängelt explizit, dass 2houses über keinen Beleg-Scanner verfügt und sämtliche Finanzdaten mühsam manuell eingetippt werden müssen.
    *   *Video 13 (00:23):* Im Werbevideo wird dagegen visuell demonstriert, wie der Vater die Smartphone-Kamera direkt in der 2houses-App öffnet und eine Papierquittung abfotografiert, um sie an die Ausgabe anzuhängen.
*   **Widerspruch 2: Preisgestaltung OurFamilyWizard**
    *   *Ältere Videos (z. B. Video 25 von 2018, 03:09):* Die Jahresgebühr für den À-la-carte-Tarif wird mit $99.00 beziffert, das Komplett-Bundle mit $119.97.
    *   *Neuere Videos (z. B. Video 19/20 von 2024, 41:15 / 48:27):* Der Basistarif kostet inzwischen $110.00/Jahr, das beliebte „Essentials“-Paket liegt bei $149.99/Jahr und das „Max“-Paket bei $299.88/Jahr. *Es gilt die neuere Fassung.*
*   **Widerspruch 3: Menüleisten-Struktur OurFamilyWizard**
    *   *Ältere Versionen (z. B. Video 24 von 2011, 00:04 und Video 25 von 2018, 04:59):* Die Desktop-Menüleiste enthielt die Reiter „Home“ (bzw. Startseite) und „My Account“.
    *   *Neuere Versionen (z. B. Video 2 von 2024, 01:22):* Das System konsolidiert die Navigation auf 6 rein funktionale Reiter (Calendar, Messages, Journal, Expenses, Calls, Info Bank). Die Kontoverwaltung und die Startseite wurden in den oberen rechten Profilbereich ausgelagert. *Es gilt die neuere Fassung.*

---

## Empfehlungen für unsere App

1.  **Konsistentes Deep-Linking für alle Push-Mitteilungen:** Jede System-Benachrichtigung (z. B. neu erstellter Termin, abgesagtes Event, Ausgabenforderung) muss den Nutzer beim Anklicken direkt zum exakten Datensatz im jeweiligen Modul führen, um Suchaufwände zu eliminieren.
2.  **Direktes Begründungs-Pflichtfeld bei Ablehnungen:** Wird eine Ausgabenforderung abgelehnt, muss der Nutzer zwingend im selben Dialogfenster einen Ablehnungsgrund eingeben. Dieser wird fälschungssicher mit der Ausgabe verknüpft, sodass kein unübersichtlicher Wechsel in den Chat erforderlich ist.
3.  **Lückenloser Sperrschutz für Nutzerdaten:** Um Missbrauch vorzubeugen, darf es in unserer App – im Gegensatz zu Standard-Messengern oder AppClose – keine Möglichkeit geben, den Chatpartner zu blockieren, Nachrichten nachträglich zu löschen oder das gesamte Konto einseitig zu löschen, solange ein aktives Verfahren läuft.
4.  **Integriertes Foto-OCR für Belege:** Einbindung einer automatischen Texterkennung (OCR) für Quittungs-Uploads. Die App soll Betrag, Mehrwertsteuer, Händler und Datum direkt aus dem Kamerabild extrahieren und in das Ausgaben-Formular eintragen, um die manuelle Eingabe zu minimieren.
5.  **Automatisierter Ferien- und Feiertags-Halbierungsassistent:** Integration eines intelligenten Kalender-Assistenten. Dieser soll ungerade Ferientage (z. B. 15 Tage Weihnachtsferien) automatisch und fair aufteilen sowie länderspezifische gesetzliche Feiertage blockweise für ein ganzes Jahr zuweisen können.
6.  **Sicherheitsrelevantes EXIF-Scrubbing für Medien:** Zum Schutz von gefährdeten Elternteilen (z. B. bei häuslicher Gewalt) müssen sämtliche hochgeladenen Bilder im Journal oder Chat auf unseren Servern sofort und vollständig von allen GPS- und Kamera-Metadaten gereinigt werden.
7.  **Schnittstelle für rechtliche Vertretung (Pro Access) mit unsichtbarem Monitoring:** Bereitstellung eines kostenfreien, rein lesenden Zugangs für Anwälte, Mediatoren und Beistände. Die Login- und Leseaktivitäten der Fachkräfte dürfen für die Eltern im Alltag nicht sichtbar sein, um neutrale Prüfungen zu gewährleisten.
8.  **KI-gestützter Tonalitätsfilter im Schreibprozess:** Ein Echtzeit-Schreibassistent scannt Nachrichten während der Eingabe auf passiv-aggressive, verletzende oder demütigende Formulierungen und schlägt sachliche, lösungsorientierte Alternativen vor. Wichtig: Die Warnungen sind rein privat und tauchen nicht in den offiziellen Export-Protokollen auf.
9.  **Familien-Flattarif statt doppelter Einzel-Abos:** Einführung eines transparenten Preismodells „Ein Preis für die ganze Familie“ (ähnlich dem 2houses-Muster), um die finanzielle Hürde für einkommensschwächere Elternteile zu senken.

---

## Lücken (was kein Video zeigt)

*   **Der Onboarding-Registrierungsprozess Seite für Seite:** Kein Video zeigt die detaillierten Einzelschritte und Formularmasken der mobilen Ersteinrichtung für getrennte Eltern (Schnitt erfolgt meist direkt in den eingeloggten Zustand).
*   **Schnittstellen-Details für Zahlungen und Bankverknüpfung:** Die genaue visuelle Einrichtung und Authentifizierung der Bankkonten (z. B. via Plaid oder Dwolla) und die Handhabung von Rückbuchungen oder Transaktionsfehlern werden ausgespart.
*   **Datenschutz- und DSGVO-Einstellungen:** Die konkrete Umsetzung von Löschfristen, Datenportabilität und der Umgang mit sensiblen Daten im Sinne der europäischen Datenschutzgrundverordnung werden in den US-zentrierten Videos nicht thematisiert.
*   **Automatisierte Unterhaltsberechnung:** Es wird kein Dashboard gezeigt, das basierend auf den Umgangstagen und dem Einkommen eine automatisierte, staatlich anerkannte Unterhaltsberechnung (z. B. Düsseldorfer Tabelle) vornimmt.

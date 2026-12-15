# Bildschirm-Katalog aus Videos: Pendelplan

Grundlage: 30 Video-Auswertungen (video-NN-*.md). Geschrieben von Claude aus den vorhandenen Auswertungen, 15.12.2026 (ohne neue Gemini-Aufrufe). Vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

**Zuordnung der Videos** (Nr. 1/2/3 laut Zuteilung in `docs/leitbild/videos/werkzeug/SPEC.txt`: OurFamilyWizard · TalkingParents · 2houses):
- **Nr. 1 OurFamilyWizard (OFW):** Video 1–7, 15, 19–25, 28, 29, 32 mit Bildschirmen (18 Videos). Fassungen: Video 24 (Web, Daten von 2011, altes Menü), Video 25 (Web, Juni 2018), Video 15 (UK-Fassung, Daten 2018–2020, App und Web), Video 1 (App, 2020), Video 5, 21, 29 (Animationen bzw. Web, Daten 2022), Video 2, 3, 4, 6, 7 (Web, 2024), Video 19, 20 (Präsentationen April/Mai 2024), Video 28 (Webseite 2024, nur Werbebilder), Video 23 (Web, Februar 2025, neueste belegte Fassung), Video 32 (Titel 2025, gezeigte Daten 2021–2022). Nur Symbol-Animationen: Video 22, 30. Nur Gespräch ohne Bildschirm: Video 17, 18, 26, 27, 31.
- **Nr. 2 TalkingParents:** In keinem Video gezeigt. Nur mündlich erwähnt in Video 12 (07:51), Video 19 (Vergleichstabelle) und Video 20 (46:55).
- **Nr. 3 2houses:** Video 10 (Webseite mit Werbebildern der App, Blogbeiträge 2023/2024) und Video 11 (Werbe-Animation ohne Datum). Kein Video bedient die echte App.
- **Aussortiert (falsches Produkt):** Video 13 zeigt **2homes**, ein anderes Produkt als 2houses (die ZUSAMMENFASSUNG.md behandelt beide fälschlich als eines und leitet daraus einen „Widerspruch Beleg-Scanner“ ab). Video 14 zeigt **coParenter** (weder Nr. 1, 2 noch 3). Beide gehen nicht in den Katalog ein.
- **Ohne Bildschirme:** Video 12 (Anwalt spricht, nur mündlicher Marktüberblick), Video 16 (Auswertung leer, kein Inhalt).
- **Vorsicht Video 19:** Länge 10:59, aber Zeitmarken bis 41:15. Die Zeitmarken sind unplausibel; Inhalte nur zusammen mit Video 20 (gleiche Präsentation, 53:50) verwenden.

Schreibweise der Belege: „V5 (01:21)“ = Video 5, Zeitmarke 01:21. „Tipps“ zählt jede Berührung bzw. jeden Klick ab dem genannten Ausgangsbildschirm; Werte stammen aus den Auswertungen und sind teils geschätzt („ca.“).

---

## Übersicht

| Nr. | App | Name | Zweck in 1 Satz | Erreichbar über | Belege Video-Nr. |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **B1** | Nr. 1 | Webseite mit Anmeldefeld | Werbeseite mit Kurzformular zum Loslegen. | Browser `ourfamilywizard.com` | V5, V25, V28, V29, V32 |
| **B2** | Nr. 1 | Preise auf der Webseite („Plans & Pricing“) | Abo-Stufen und Preise vor der Anmeldung. | B1 → „Learn More“ → „Plans & Pricing“ | V25, V19, V20, V28 |
| **B3** | Nr. 1 | Registrierung | Kontotyp, Frage nach dem anderen Elternteil, langes Kontoformular. | B1 → „Sign Up“ | V25 |
| **B4** | Nr. 1 | Startseite Web („Dashboard“/„Home“) | Begrüßung, Zähler für Offenes, Hilfe-Links. | Anmeldung im Browser | V2, V25 |
| **B5** | Nr. 1 | Startseite App | Begrüßung, drei Zähler, Schnellzugriffe bzw. Kacheln. | App-Start | V5, V19, V20, V28 (Animation: V22, V30) |
| **B6** | Nr. 1 | Kalender Web (Monatsansicht) | Farbiger Monatskalender mit Seitenleiste für Plan, Feiertage, Export. | Reiter „Calendar“ | V2, V6, V23, V24, V25 |
| **B7** | Nr. 1 | Kalender App | Farbcodierte Monatsansicht nach betreuendem Elternteil. | App → Kalender | V1, V15, V32 |
| **B8** | Nr. 1 | Umgangsplan-Übersicht („Parenting Schedule“) | Aktive und inaktive Pläne mit 14-Tage-Vorschau. | B6 → Seitenleiste „Parenting Schedule“ | V2, V6, V25 |
| **B9** | Nr. 1 | Umgangsplan erstellen (neue Fassung) | Intervall, Vorlage („Rotation“), Übergabezeit, Erstellen. | B7 → „+“ bzw. „Parenting schedule builder“ | V5, V29, V32 |
| **B10** | Nr. 1 | Umgangsplan erstellen (alte Fassung) | Titel, Intervall, Zeitraum, Kinder, Tage im Zwei-Wochen-Raster zuweisen. | B8 → „New Schedule“ | V24, V25 |
| **B11** | Nr. 1 | Feiertage („Holidays“) | Liste vordefinierter Feiertage je Jahr, eigene anlegen. | B6 → Seitenleiste „Holidays“ | V2, V6 (alt: V24) |
| **B12** | Nr. 1 | Neuer Termin („New Event“) | Termin mit Bring- und Abhol-Elternteil, Kind, Ort, Erinnerung. | B6 → Plus bzw. „New Event“ | V6, V15 |
| **B13** | Nr. 1 | Termindetails mit Verlauf | Termin ansehen, „History“ zeigt Ersteller und Zeitpunkt. | B6 → Termin antippen | V23, V1 |
| **B14** | Nr. 1 | Tauschanfrage stellen | Zeitraum, Gegentausch, Grund, Antwortfrist eingeben und senden. | B6 → „Schedule Change Request“/„Trade“ | V15, V19, V20, V24, V25, V32 |
| **B15** | Nr. 1 | Tauschanfrage beantworten | Anfrage lesen, genehmigen, ablehnen oder Gegenangebot. | Benachrichtigung bzw. Kalender | V5, V15, V19, V20, V24 |
| **B16** | Nr. 1 | Tausch-Bericht | Liste aller Tauschanfragen eines Zeitraums, drucken als PDF. | B6 → „Report“ | V24, V25 |
| **B17** | Nr. 1 | Nachrichten Web (Ordner) | Posteingang mit Ordnern, „Last Viewed“, Sende- und Lesezeit. | Reiter „Messages“ | V2, V5, V23 |
| **B18** | Nr. 1 | Nachrichten App (Liste) | Liste aller Nachrichten mit Betreff, Datum, Lesezeit. | App → Nachrichten | V15, V29 |
| **B19** | Nr. 1 | Neue Nachricht mit ToneMeter | Nachricht schreiben, Tonfall-Warnung vor dem Senden. | B17/B18 → neue Nachricht | V1, V5, V15 |
| **B20** | Nr. 1 | Systemnachrichten („Notifications“) | Unlöschbare Meldungen über erstellte und gelöschte Termine. | B17 → Seitenleiste „Notifications“ | V23 |
| **B21** | Nr. 1 | Ausgaben-Protokoll Web („Expense Log“) | Tabelle aller Ausgaben, Summen, Filter, Suche. | Reiter „Expenses“ | V2, V7, V21 (alt: V25) |
| **B22** | Nr. 1 | Ausgaben-Liste App | Liste mit Betrag, Aufteilung, Status. | App → Ausgaben | V5, V15, V29, V32 |
| **B23** | Nr. 1 | Neue Ausgabe | Formular mit Schuldner, Name, Kategorie, Betrag, Kind, Datum, Beleg. | B21 → „Create expense“ bzw. App „+ Expense“ | V7, V20 (älter: V1, V15, V25, V32) |
| **B24** | Nr. 1 | Ausgaben-Details | Betrag, Anteil, Beleg, Verlauf, Genehmigen/Ablehnen/Bezahlen. | B21 → Zeile antippen | V2, V7, V15, V21 |
| **B25** | Nr. 1 | Kategorien und Aufteilung | Feste Prozent-Schlüssel je Kategorie anlegen. | B21 → „Categories“ | V2, V5, V7, V29, V32 |
| **B26** | Nr. 1 | Bezahlen mit OFWPay | Offene Ausgaben auswählen und in der App bezahlen. | B22 → Ausgaben auswählen | V5, V29 |
| **B27** | Nr. 1 | OFWPay-Seite | Verknüpftes Konto und Zahlungsgrenze. | B21 → „OFWPay™“ | V7 |
| **B28** | Nr. 1 | Journal Web (Liste und Detail) | Einträge links, Detail mit Karte rechts. | Reiter „Journal“ | V2, V4 |
| **B29** | Nr. 1 | Neuer Moment („New Moment“) | Notiz mit Datum, Freigabe, Anhang, Ort. | B28 → Stift/Plus | V4, V32 (alt: V24) |
| **B30** | Nr. 1 | Journal App | Reiter „All/Moments/Check-ins“ mit Einträgen und Karte. | App → Journal | V1, V15 |
| **B31** | Nr. 1 | Check-in anlegen | Ort bestätigen, kurze Notiz, Speichern mit fester Zeit. | App → Check-in-Symbol | V5, V32, V19, V20 |
| **B32** | Nr. 1 | Anrufe Web („Calls“) | Zustimmungsstand und Restminuten. | Reiter „Calls“ | V2 |
| **B33** | Nr. 1 | Zustimmung zu Anrufen („Manage Consent“) | Schalter für Audio- und Videoanrufe. | B32 bzw. Einstellungen | V5, V20 |
| **B34** | Nr. 1 | Anruf (eingehend, Aufzeichnung) | Vollbild-Anruf, Frage nach Aufzeichnung, Warnhinweis. | B32 → „Audio Call“/„Video Call“ | V20 |
| **B35** | Nr. 1 | Info Bank Übersicht | Zehn Kacheln für Familiendaten. | Reiter „Info Bank“ | V2, V3, V15, V32 |
| **B36** | Nr. 1 | Info-Bank-Unterseiten | Adressbuch, Gesundheit, Stammdaten, Schule mit Formularen. | B35 → Kachel | V3, V15, V19, V32 |
| **B37** | Nr. 1 | Meine Dateien („MyFiles“) | Unlöschbare Ablage mit Speicheranzeige. | B35 → „MyFiles“ | V3, V5, V32 |
| **B38** | Nr. 1 | PDF-Berichte | Gerichtsverwertbare Berichte je Bereich mit Kopfdaten. | jeweiliger Bereich → „Reporting“/Download | V2, V5, V19, V20, V32 |
| **B39** | Nr. 1 | Mein Konto („My Account“) und Profil | Menü für Profil, Sicherheit, Farben, Anmeldeverlauf. | Profil-Symbol oben rechts | V2, V15 |
| **B40** | Nr. 1 | Benachrichtigungs-Einstellungen | Matrix aus E-Mail, SMS, Push je Bereich. | B39 → „Notifications“ | V2, V5 |
| **B41** | Nr. 1 | Nutzerverwaltung („User Management“) | Fachleute und Dritte (Großeltern, Kinder) hinzufügen. | B39 → „User Management“ | V2, V15, V32 |
| **B42** | Nr. 1 | Abrechnung („Billing“) | Aktueller Tarif, Verlängerung, Zahlungsart, Rechnungen. | B39 → „Billing“ | V2 |
| **B43** | Nr. 1 | Fachkräfte-Ansicht („Pro Access“) | Lesezugang für Anwälte und Mediatoren mit Berichten. | eigenes Fachkräfte-Konto bzw. App „Practitioner“ | V5, V15, V20 |
| **B44** | Nr. 3 | 2houses Webseite | Werbeseite mit Funktionsabschnitten. | Browser `2houses.com` | V10 |
| **B45** | Nr. 3 | 2houses Preisseite | Ein Preis für die ganze Familie, 14 Tage Test. | B44 → „Pricing“ | V10 |
| **B46** | Nr. 3 | 2houses App-Ansichten (nur Werbebilder) | Kalender, Finanzen, Journal, Info-Bank als Bilder. | B44 bzw. Werbefilm | V10, V11 |

---

## Bildschirme

### B1: Nr. 1 – Webseite mit Anmeldefeld
- **Zweck:** Einstieg für neue Nutzer; Anmeldung startet im Browser, nicht in der App (V5 03:12: „To sign up, go to OurFamilyWizard.com and click GET STARTED“ = Zum Anmelden auf OurFamilyWizard.com gehen und GET STARTED klicken).
- **Inhalt von oben nach unten (Fassung 2024/2025, V32 01:00, V28 00:00):**
  - Kopfzeile: Logo, „Learn More“ (Mehr erfahren), „Getting Started“ (Erste Schritte), „Contact“ (Kontakt), „Login“ (Anmelden), Knopf „SIGN UP“ (Registrieren).
  - Überschrift „The leading app for more peaceful co-parenting.“ (Die führende App für friedlichere gemeinsame Erziehung).
  - Text „Streamline your parenting schedule, shared expenses, and communication with the #1 court-recommended co-parenting app.“ (Umgangsplan, gemeinsame Ausgaben und Kommunikation mit der von Gerichten am häufigsten empfohlenen App vereinfachen).
  - „4.5 Stars (78.9k Ratings)“ (4,5 Sterne, 78.900 Bewertungen).
  - Felder „Full Name“ (vollständiger Name) und E-Mail, Knopf „GET STARTED“ (Loslegen).
  - Rechts Werbebild mit Smartphone (Kalender, „Expense Log“).
  - V28 (00:25): Werbung „Try us for 30 days“ (30 Tage testen) mit Geld-zurück-Garantie.
- **Knöpfe und Gesten:** „SIGN UP“, „GET STARTED“, „Login“.
- **Weg dorthin:** Browser.
- **Fassungen:** 2018 (V25 00:00) mit Bild „Tools that keep children at the center of co-parenting.“ (Werkzeuge, die Kinder in den Mittelpunkt stellen) und Menü „Learn More, Getting Started, Contact, Login, Sign Up“ plus Lupe.
- **Belege:** V5 (03:12), V25 (00:00), V28 (00:00, 00:25), V29 (01:05), V32 (01:00).

### B2: Nr. 1 – Preise auf der Webseite („Plans & Pricing“)
- **Zweck:** Preise und Stufen vor der Anmeldung. Eine Bezahlseite innerhalb der App ist in keinem Video zu sehen.
- **Inhalt (Fassung 2024, V20 48:27; V19 41:15), alle Preise jährlich je Elternteil:**
  - „Choose your own“ (Wähle selbst): 110 USD (ca. 9,16 USD/Monat).
  - „Essentials“ (Grundpaket, als beliebteste markiert): 149,99 USD (12,50 USD/Monat); 45 Anrufminuten/Monat, 5 GB, ToneMeter.
  - „Premium“: 216 USD (18 USD/Monat); unbegrenzte Anrufe und Speicher, OFWPay ohne Grenze.
  - „Max“: 299,88 USD (24,99 USD/Monat); dazu Anrufaufzeichnung und Abschriften, 90 Tage gespeichert.
- **Gratis/Test:** Keine Gratisstufe. Gebührenerlass („Fee Waiver Program“) für Bedürftige und Opfer häuslicher Gewalt (V20 49:09); Fachleute kostenlos über „Pro Access“. Keine Testzeit in V19/V20; V28 nennt 30 Tage Geld zurück.
- **Fassung 2018 (V25 03:09):** „Choose Your Own“ ab 99 USD (1 oder 2 Jahre, bis 10 GB, ToneMeter +10 USD/Jahr), „Paket A“ 119,97 USD für 1 Jahr, „Paket B“ 209,97 USD für 2 Jahre; „Money Back 30 Day Guarantee“ (30 Tage Geld zurück); „Scholarship Program“ und „Military Family Discount“.
- **Widerspruch:** V19 legt OFWPay schon in „Choose your own“, ToneMeter dort nur gegen Aufpreis; V20 nennt OFWPay erst ab „Essentials“ und Anrufe schon in „Choose your own“. Beide 2024, nicht auflösbar. Mündlich genannte Preise schwanken: „close to 150 per year“ (V12 07:36), „$100 a year“ (V31 00:44). Abo-Ansicht im Konto: siehe B42 (149,00 USD/Jahr).
- **Belege:** V19 (41:11–41:15), V20 (48:27, 49:09), V25 (02:30–03:54), V28 (00:25, 02:49).

### B3: Nr. 1 – Registrierung
- **Zweck:** Konto anlegen; nur in der Fassung 2018 im Browser gezeigt.
- **Inhalt Seite für Seite (V25):**
  1. Kontotyp (04:14): „OFW® Family Subscription“ (Familien-Abo) oder „OFW® Professional Subscription“ (Abo für Fachkräfte).
  2. Frage (04:17): „Does your co-parent already have an OurFamilyWizard account?“ (Hat der andere Elternteil schon ein Konto?) – „Yes“/„No“.
  3. „Schritt 1“ Konto (04:36): „First Name“, „Last Name“, „E-mail“, „Confirm email“, „Phone“ mit Ländervorwahl, Rechnungsadresse (zwei Zeilen, Land, „City“, Bundesland, „Postal code“), „Select a timezone“ (Zeitzone), „Security question“, „Security answer“, „4-Digit Security Code“ (vierstellige PIN), „Select a referral option“ (Wie von uns erfahren), „Do you know your coparent's email address?“ (Kennen Sie die E-Mail des anderen Elternteils?) „Yes“/„No“; rechts Infokasten zum „Tone Meter™“; Knopf „Next step“ (Nächster Schritt).
  4. Schritte 2–4: im Video übersprungen.
- **Weg dorthin:** B1 → „Sign Up“ (1 Tipp), dann 2 Auswahl-Tipps bis zum Formular.
- **Belege:** V25 (04:14–04:42). Für 2houses nur mündlich: anderer Elternteil muss hinzugefügt werden und annehmen (V10 00:38).

### B4: Nr. 1 – Startseite Web („Dashboard“/„Home“)
- **Zweck:** Überblick nach der Anmeldung im Browser.
- **Inhalt von oben nach unten (Fassung 2024, V2 01:22):**
  - Obere Leiste mit 6 Reitern: „Calendar“ (Kalender), „Messages“ (Nachrichten), „Journal“, „Expenses“ (Ausgaben), „Calls“ (Anrufe), „Info Bank“; rechts Plus-Symbol (Schnellerfassung), Glocke, Profil-Symbol.
  - Links Kasten „Last Viewed“ (Zuletzt angesehen) mit Zeitzone „America/New_York“ und Knopf „Update My Profile“ (Profil aktualisieren).
  - Mitte „Good afternoon, [Name]“ (Guten Tag).
  - „Notifications“: „You have 0 missed calls“, „You have 0 unread messages in your inbox“, „You have 1 upcoming events“, „You have 0 outstanding expenses“ (verpasste Anrufe, ungelesene Nachrichten, anstehende Termine, offene Ausgaben).
  - „Resources“: „Knowledge Center“, „Tips & Tricks“, „Video Tutorials“, „Regional Resources“.
  - Rechts „Download the app“ (App laden) mit App Store und Google Play.
  - Fußzeile: „Terms & Conditions“, „Privacy Policy“, „About“, „Help“, „Contact“.
- **Widerspruch Reiterzahl:** V2, V3, V6 zählen 7 (Symbole rechts mitgezählt), V4, V7, V20, V23 zählen 6. Es sind 6 benannte Reiter plus Symbole.
- **Fassung 2018 (V25 04:59/07:25):** Menü „Home“, „Calendar“, „Message Board“, „Info Bank“, „Expense Log“, „My Account“, „Sign Out“; links „Last viewed“ und „Current Time/Zone“; Mitte „Notifications“ mit drei Zeilen (Nachrichten, Termine, Ausgaben); rechts „Our Mobile Offerings“ (App Store, Google Play, Amazon). Fassung 2011 (V24 00:04): „Home, Calendar, Messages, Info Bank, Expenses, Resources, My Account“, „Sign Out“, Kalender mit roter Zahl „31“.
- **Belege:** V2 (01:22), V25 (04:59, 07:25), V24 (00:04), V3 (00:11), V4 (00:08), V6 (00:18), V7 (00:10), V20 (18:43), V23 (00:00).

### B5: Nr. 1 – Startseite App
- **Zweck:** Erster Bildschirm der App mit Zählern für Offenes und Schnellzugriffen.
- **Inhalt (drei belegte Ausprägungen, alle aus Werbe- bzw. Präsentationsbildern):**
  - **V20 (07:32, April 2024) und V19 (04:10):** Schriftzug „OurFamilyWizard“; „Notifications“ mit „Unread Messages: 2“, „Outstanding Expenses: 2“, „Upcoming Events: 3“ (ungelesene Nachrichten, offene Ausgaben, anstehende Termine); darunter 8 Kacheln in zwei Spalten: „Calls“ (mit „New!“), „Calendar“, „Messaging“, „Expenses“, „ToneMeter“, „Info Bank“, „Journal“, „Pro Access“.
  - **V28 (00:03, Webseite 2024):** „Welcome, Taylor“; drei Zählerkacheln (2 / 1 / 3); Kachel „Add New“ (Neu hinzufügen) mit „+ Event“, „+ Expense“, „+ Message“, „+ Journal Entry“; unten Leiste mit 5 Symbolen: Kalender, Liste, Plus (Mitte, blau), Sprechblase, Zahnrad.
  - **V5 (00:06, 02:35, Daten 2022):** „Welcome, Taylor“; „Notifications“ mit „Unread Messages“, „Reimbursable Expenses“, „Upcoming Events“; Bereich „Add Item“ mit 6 Symbolen: Standort (Check-in), Kalender, Dollar (Ausgabe), Umschlag (Nachricht), Kamera/Buch (Journal), Dokument (Info Bank).
  - Nur Animationen ohne Text: 6 Kacheln (V22 00:10) bzw. 5 Kacheln (V30 01:36).
- **Knöpfe und Gesten:** Zähler und Kacheln antippen; Plus für neuen Eintrag.
- **Widerspruch:** Kachel-Startseite (V20) gegen Startseite mit „Add New“ und unterer Leiste (V28). Beide 2024; welche Fassung aktuell ist, ist nicht belegt. Die echte untere Leiste der App ist in keinem Video lesbar (V32 02:10 unscharf).
- **Belege:** V5 (00:06, 02:35), V19 (04:10), V20 (07:32), V28 (00:03), V22 (00:10), V30 (01:36).

### B6: Nr. 1 – Kalender Web (Monatsansicht)
- **Zweck:** Gemeinsamer Kalender mit farbigen Umgangstagen je Elternteil.
- **Inhalt (Fassung 2024, V6 00:13–00:55):**
  - Werkzeugleiste: Drucken, „New Event“ (Neuer Termin), Moment, Einstellungen; Ansichten „Today“, „Day“, „Week“, „Month“, „Year“.
  - Hauptfläche: Monatsraster mit Farbbalken je Elternteil und Terminen; kleines Journal-Symbol mit Zahl an Tagen mit Journal-Eintrag (02:49).
  - Seitenleiste: Mini-Kalender, „Parenting Schedule“ (Umgangsplan), „Holidays“ (Feiertage), „Export“, „Last viewed“ (wann der andere Elternteil den Kalender ansah), „Filters“, „Legend“, „Current Timezone“.
  - Fassung 2025 (V23 00:00): Seitenleiste zusätzlich „Download PDF“.
- **Ältere Fassungen:** 2011 (V24 00:04) Unterleiste „New Event“, „Journal“, „Trade/Swap“, „Report“, Legende mit Farben je Familienmitglied, Freizeit-Symbole an Terminen (00:34). 2018 (V25 08:04) mit Knöpfen „Trade“, „Report“, „Journal“ und Spalte „% Sat“ (Bedeutung unsicher).
- **Schwäche laut Sprecher (V6):** Der andere Elternteil kann eigene Termine ändern oder löschen (05:20); Push-Meldung zu Änderungen führt nicht zum Termin (05:55); ungerade Ferientage von Hand nachrechnen (04:04).
- **Weg dorthin:** Reiter „Calendar“, 1 Tipp.
- **Belege:** V6 (00:13–06:27), V23 (00:00), V24 (00:04–00:34), V25 (08:04), V2 (06:56).

### B7: Nr. 1 – Kalender App
- **Zweck:** Monatskalender auf dem Telefon, Tage in der Farbe des betreuenden Elternteils.
- **Inhalt:** Monatsansicht „October 2019“ (V15 00:09); farbige Markierungen grün, violett, rosa (V1 00:33); Tage grün oder pink je Elternteil (V32 02:10). Termindetail (V15 00:28) mit Titel „Children's Play Rehearsals“, Ort „Community Center“, Zeit „6:45 PM - 8:30 PM“, Datum, „Repeat“ (Wiederholung), „Children“ (Kinder), „Private“ (Yes/No), „Created“ (Erstellt).
- **Hinweis UK-Fassung (V15 00:14):** „First, create your parenting schedule on the OFW Website“ (Umgangsplan zuerst auf der Webseite anlegen) und „You'll then be able to see your colour-coded schedule on the app“ (danach farbig in der App sehen). Neuere Belege (V5, V29) zeigen das Anlegen auch mobil (B9); die neuere Fassung gilt.
- **Belege:** V1 (00:33, 00:35), V15 (00:09–00:38), V32 (02:10).

### B8: Nr. 1 – Umgangsplan-Übersicht („Parenting Schedule“)
- **Zweck:** Bestehende Umgangspläne ansehen.
- **Inhalt (V2 08:09, V6 00:56–01:37):** Reiter „Active“ (Aktiv) und „Inactive“ (Inaktiv); Plan „Week On/Off (edited)“ (Woche an/aus, bearbeitet) mit Erstellung „Sep 18, 2023“ und Ende „May 18, 2034“; farbige 14-Tage-Vorschau; Knöpfe „Show Details“ (Details) und „View History“ (Verlauf).
- **Fassung 2018 (V25 08:58–09:07):** Fenster zeigt bereits einen vordefinierten 2-Wochen-Plan, Knopf „New Schedule“.
- **Prozent-Übersicht der Umgangszeit:** in keinem Video.
- **Weg dorthin:** Reiter „Calendar“ → „Parenting Schedule“, 2 Tipps.
- **Belege:** V2 (08:08–08:09), V6 (00:56–01:22), V25 (08:58).

### B9: Nr. 1 – Umgangsplan erstellen (neue Fassung)
- **Zweck:** Plan aus Vorlage in wenigen Schritten.
- **Inhalt (V5 01:21, V29 00:29, V32 03:27–03:37):** Fenster „Create Parenting Schedule“ (Umgangsplan erstellen); „Interval“ (Intervall) „2 Weeks“; „Rotation“ (Vorlage) „2-2-5-5“ oder eigener Plan („custom schedule“, V32 03:32); „Transition at 3:30 PM“ (Übergabe um 15:30); Schieber „Swap Parenting Days“ (Tage tauschen); kleine Kalender-Vorschau; Knopf „Create“ (Erstellen).
- **Vorlagen laut Präsentation:** „2-2-5“ und „2-2-3“ (V19 16:51).
- **Weg dorthin:** Kalender → „+“ (V5) bzw. Plus bei „Parenting schedule builder“ (V32 03:28).
- **Tipps:** ca. 4 (V5: Plus, Intervall, Rotation, Create).
- **Belege:** V5 (01:19–01:23), V29 (00:29), V32 (03:27–03:37).

### B10: Nr. 1 – Umgangsplan erstellen (alte Fassung)
- **Zweck:** Plan von Hand im Zwei-Wochen-Raster.
- **Inhalt (V25 09:55–11:42, V24 00:04):** Fenster „Create/Edit Parenting Schedule“; „Title“ (z. B. „Summer Schedule (Rachel)“ bzw. „School Year“); „Interval“ „2 Week(s)“; „Begins“ und „Ends“ mit Kalender-Auswahl; Kinder als Kästchen; Raster Montag bis Sonntag, je Tag oben Übergabezeit (z. B. „3:00 PM“) und unten Elternteil („Rachel Beck“, „Other Parent“, „Not Assigned“); „Save“ oben links.
- **Tipps der Sprecherin (V25):** eigenen Namen in den Titel; 2-Wochen-Intervall; Ferien als eigener Plan, der den Standardplan im Zeitraum überschreibt (12:44).
- **Tipps:** 8 Schritte plus je Tag eine Auswahl.
- **Gilt nicht mehr als aktuell:** durch B9 abgelöst (neuere Fassung).
- **Belege:** V24 (00:04, 00:36), V25 (09:55–12:44).

### B11: Nr. 1 – Feiertage („Holidays“)
- **Zweck:** Feiertage dem Plan zuordnen, sie überschreiben den Turnus (V27 06:13, mündlich).
- **Inhalt (V6 01:38–02:04, V2 08:22):** Fenster mit „Year“ (Jahr, „2024“); Liste US-Feiertage („Winter Break - 2nd Half“, „Easter/Spring Break“, „Memorial Day“, „Independence Day“, „Labor Day“, „Thanksgiving“); Knopf „Create New Holiday“ (Neuen Feiertag anlegen).
- **Fassung 2011:** „Assign Common Holidays“ über lange Auswahllisten (V24 00:13).
- **Weg dorthin:** Kalender → „Holidays“, 2 Tipps.
- **Belege:** V2 (08:22), V6 (01:38), V24 (00:13).

### B12: Nr. 1 – Neuer Termin („New Event“)
- **Zweck:** Einzel- oder Serientermin mit Übergabe-Zuständigkeit.
- **Inhalt (V6 02:58–03:59):** „Title“ („Add event title“); „Start Date & Time“, „End Date & Time“; „All Day“ (ganztägig); „Does not repeat“ (Wiederholung); „Event for“ (für wen), „Drop Off Parent“ (bringender Elternteil), „Pick Up Parent“ (abholender Elternteil); „Children“ mit „All Children (1)“; „Location“ („Add location“), „Reminder“ (Erinnerung), „Private event“ (privat), „Notes“; Knopf „Save“.
- **UK-Text (V15 00:29, 00:35):** „You can create single, repeating, shared and private events“ und „You can also colour-code pick-up and drop-off responsibilities“ (einzelne, wiederkehrende, geteilte, private Termine; Bring- und Abholzuständigkeit farbig).
- **Tipps:** ca. 7–10.
- **Belege:** V6 (02:58–03:59), V15 (00:28–00:35).

### B13: Nr. 1 – Termindetails mit Verlauf
- **Zweck:** Nachweis, wer einen Termin wann angelegt hat.
- **Inhalt (V23 01:42–01:53):** Fenster „Event Details“ zum Termin „5:30 PM Dinner…“; aufklappbar „History“ (Verlauf) mit „Created [Name] 09/06/2023 at 4:31 PM“. App-Fassung 2020 (V1 00:35): Termin „Piano Lessons“ mit „Created 09/03/2020“.
- **Mündlich (V27 05:53):** jede Änderung als „Edited by Mom/Dad…“ festgehalten.
- **Weg dorthin:** Reiter „Calendar“ → Termin → „History“, 3 Tipps.
- **Belege:** V23 (01:34–01:53), V1 (00:35), V27 (05:53).

### B14: Nr. 1 – Tauschanfrage stellen
- **Zweck:** Einmalige Änderung der Umgangszeit beantragen, wahlweise mit Gegentausch.
- **Inhalt (neueste belegte Fassungen):**
  - V19/V20 (2024): Wahl „One-way change“ (einseitige Änderung) oder „Two-way exchange“ (Tausch); „Starting“/„Ending“; bei Tausch „In exchange for…“ (im Gegenzug); Grund („I'm requesting parenting responsibility on…“); „Response by“ (Antwort bis).
  - V32 (Daten 2021): „Rowan would like responsibility on:“ (Rowan möchte die Verantwortung am:), „FROM“, „UNTIL“, „REASON“ mit Beispiel „I would like to bring Nina to my sister's party…“.
- **Ältere Fassungen:** UK 2019 (V15 00:39) „Trade Request“ mit Warnung „Requests must be at least 48 hours before the requested date to allow for a response.“ (mindestens 48 Stunden vorher), „Respond By“, „Responsibility Of“, „Start“, „End“, Knöpfe „Trade“/„No Trade“. 2018 (V25 13:35–15:02) „Trade/Swap Request“ mit vorbelegtem Satz „Rachel Beck requests that [Elternteil] take responsibility on…“, „Begins“, „Ends“, Kästchen „This is a trade“, „This offer will expire if not responded to before“ (Ablaufzeit), „Reason“, „Submit Request“. 2011 (V24 00:06) „Trade Request“, „Swap Request“, „Respond Before“, „Reason“ mit Pflichtsternen.
- **Ergebnis:** angefragter Zeitraum grau schraffiert „Trade Req“ im Kalender (V25 15:04).
- **Weg dorthin:** Kalender → „New Schedule Change Request“ bzw. „Trade“.
- **Tipps:** ca. 6–9 (V25: 9 Schritte).
- **Belege:** V15 (00:39–00:47), V19 (18:08–18:59, Zeitmarken unsicher), V20 (31:05), V24 (00:06), V25 (13:35–15:04), V32 (03:45–04:15).

### B15: Nr. 1 – Tauschanfrage beantworten
- **Zweck:** Anfrage annehmen, ablehnen oder Gegenangebot machen; genehmigt ändert den Kalender selbst.
- **Inhalt (V5 01:35, Daten 2022):** Formular „Schedule Change Request“; Text „Sam is requesting Sam take responsibility from: Sat, Sept 13 at 9:00 AM to Sun, Sept 14 at 9:00 AM“ (Sam beantragt die Verantwortung von Sa 13.9. 9 Uhr bis So 14.9. 9 Uhr); Grund „I would like to bring Nina to my sister's party so that she can see her cousins.“; Knöpfe „Approve“ (Genehmigen), „Decline & Make Offer“ (Ablehnen und Gegenangebot), „Decline“ (Ablehnen).
- **Widerspruch Knopfnamen:** V19 (19:16): „Make offer“, „Decline & Propose Change“, „Decline“, „Cancel“; V20 (31:12): „Approve“, „Decline“, „Counter Offer / Propose Change“; V24 (2011): „Approve“, „Reject“, „Reject and Make Offer“, „Cancel“ mit Status „This Trade/Swap request is currently awaiting approval“ (wartet auf Genehmigung). Gemeinsam ist überall: Genehmigen, Ablehnen, Ablehnen mit Gegenangebot.
- **Ergebnis:** „Approved requests automatically update your parenting schedule“ (V15 00:47), Häkchen und Farbwechsel im Kalender.
- **Tipps:** ca. 2 (öffnen, „Approve“).
- **Belege:** V5 (01:34–01:42), V15 (00:47), V19 (19:16–19:30), V20 (31:12, 32:31), V24 (00:11).

### B16: Nr. 1 – Tausch-Bericht
- **Zweck:** Alle Tauschanfragen eines Zeitraums als Nachweis.
- **Inhalt (V25 16:04–17:31):** Fenster „Trade/Swap Report“; „Get report starting on“ und „and ending on“; Knopf „Get Report“; Liste mit Erstelldatum, Fristen, Status („open and waiting“, „was not answered by the deadline“ = nicht fristgerecht beantwortet); „Print“ erzeugt „Trade_Swap_Report.pdf“. V24 (00:14): Kopf „This report generated on 10/18/11 9:09 AM“.
- **Neuere Fassung:** „Schedule Change Request Report“ (V19 19:38, V20 34:15), nur als fertiges PDF gezeigt.
- **Tipps:** 5 (Report, zwei Daten, Get Report, Print).
- **Belege:** V24 (00:14), V25 (16:04–17:31), V20 (34:15).

### B17: Nr. 1 – Nachrichten Web (Ordner)
- **Zweck:** Unveränderliche Nachrichten mit Sende- und Lesezeit.
- **Inhalt (V2 11:46–14:40):** Ordnerleiste „Create message“, „Inbox“, „Sent“, „Drafts“, „Archived“, „All Messages“, „Last Viewed“; je Nachricht „Sent“ (gesendet) und „Viewed“ (gesehen) mit Zeit; „Last Viewed“ zeigt, wann der andere Elternteil den Nachrichtenbereich öffnete (z. B. „05/22/2024, 1:15 PM“); oben rechts Herunterladen und Drucken des Verlaufs.
- **Ordner „Notifications“:** siehe B20.
- **Fachkräfte-Ansicht (V5 02:56):** „Create message“, „Inbox“, „Action Items“ (Handlungsbedarf), „Sent“, „Drafts“, „Archive“, „Folders“.
- **Widerspruch:** V28 (01:05, mündlich) behauptet „no read receipt“ (keine Lesebestätigung). Bildschirmbelege V2, V15, V20, V26 zeigen das Gegenteil; die Bildschirmbelege gelten.
- **Belege:** V2 (11:46–14:40), V5 (02:56), V20 (26:47), V26 (01:24).

### B18: Nr. 1 – Nachrichten App (Liste)
- **Zweck:** Nachrichten auf dem Telefon.
- **Inhalt:** Überschrift „Messages“, Reiter „All Messages“, Zeilen mit Initialen, Name, Datum, Betreff, z. B. „SR Sam Rodgers · Aug 09 · Doctor's Appointment“ (V29 00:27). UK 2019 (V15 00:54–00:58): „All Correspondence“; unter dem Empfänger „Viewed Apr 12, 2019 at 09:51 AM“ mit Hinweis „Look below a person's name to see when they viewed a message“ (unter dem Namen steht, wann gelesen); Anhang `school-trip-announcement.pdf`.
- **Belege:** V15 (00:54–00:58), V29 (00:27).

### B19: Nr. 1 – Neue Nachricht mit ToneMeter
- **Zweck:** Nachricht schreiben; Tonfall-Prüfung warnt vor dem Senden.
- **Inhalt (V1 00:37):** „New Message“; „To: John Adler“, „Subject: Soccer practice“ (Betreff), Feld „Start typing here...“; Knöpfe „Cancel“ und „Send“.
- **ToneMeter (V15 01:03–01:12):** markiert Sätze mit Einstufung: „I know you'll say it's not your fault.“ → „Aggressive“; „Don't be late as usual.“ → „Humiliating“ (demütigend); „Can you at least manage that?“ → „Upsetting“ (verletzend). Text „ToneMeter™ gives you instant feedback on messages“ (sofortige Rückmeldung). V5 (00:49) zeigt Warnung zu „Humiliating“ mit sachlicherem Vorschlag.
- **Mündlich:** prüft den Ton der ganzen Nachricht, nicht nur Wörter (V26 00:54); KI-Schreibhilfe für Kalendernotizen (V27 07:08). Kritik: unzuverlässig (V28 01:16), kann „fake nice“ verdecken (V19 33:34). ToneMeter in Profil abschaltbar („Disable ToneMeter™“, V2 02:12).
- **Belege:** V1 (00:37), V5 (00:49), V15 (01:03–01:12), V26 (00:36–00:54), V27 (07:08).

### B20: Nr. 1 – Systemnachrichten („Notifications“)
- **Zweck:** Unlöschbarer Nachweis über angelegte und gelöschte Termine.
- **Inhalt (V23 00:58–01:21):** Liste von „OFW System Message“ mit Betreff „Event Created“ (Termin erstellt) bzw. „Event Deleted“ (Termin gelöscht); rechts Detail mit Wer, Wann („Jan 22, 2025, 7:46 AM“) und Notiz. Nur archivierbar, nicht löschbar (02:22).
- **Weg dorthin:** „Messages“ → „Notifications“ → Meldung, 3 Tipps.
- **Belege:** V23 (00:53–02:22).

### B21: Nr. 1 – Ausgaben-Protokoll Web („Expense Log“)
- **Zweck:** Alle gemeinsamen Ausgaben, wer wem was schuldet.
- **Inhalt (Fassung 2024, V7 00:10; V21 00:08 von 2022):**
  - Links: blauer Knopf „+ Create expense“; „Totals“ mit „You owe“/„They owe“ (V21: „John owes you: $1,290.63“, „You owe John: $460.13“); Menü „Expense Log“, „Payment Activity“ (V21: „Payments“), „Scheduled Payments“, „Reporting“, „OFWPay™“, „Categories“; „Last Viewed“; „Update My Profile“.
  - Oben: „Create Expense“, „Filter“, Plus, Zahlung („Make payment“), Herunterladen, Drucken; Suche „Search expense log...“.
  - Tabelle: Auswahlkästchen, „Created“, „Expense Name“ (mit Kind-Kürzel und Kaufdatum), „Details“ (Kategorie, Schlüssel z. B. „40/60“, Summe), „Status“ („Open“, „Approved“, „Paid“, „Refused“), „Owes/Paid“ farbig (lila „You owe“, orange „John owes“, grün „John paid“).
  - Filter (V21 01:04): „Select dates“ (Erstell- oder Kaufdatum, „From“/„To“), „Category“, „Status“, „Owes“, „Select parent“.
- **Beispiel (V2 08:55):** „Cavity Filling“ 208,00 USD, 50/50, Anteil 104,00 USD, „Paid OffPay“ (wörtlich so in der Auswertung, gemeint OFWPay).
- **Fassung 2018 (V25 28:31, 29:16):** Reiter „Expense Log“, Knopf „Add Expense“, Spalte „Owes Is Owed“, Farbe je Elternteil.
- **Weg dorthin:** Reiter „Expenses“, 1 Tipp.
- **Belege:** V2 (08:55), V7 (00:10–00:32), V21 (00:08–01:23), V25 (28:31, 29:16).

### B22: Nr. 1 – Ausgaben-Liste App
- **Zweck:** Ausgaben unterwegs.
- **Inhalt:** Einträge mit Betrag, Aufteilung, Status: „Piano Lessons“ 100,00 USD, 80/20, „You owe $80.00“; „School Supplies“ 120,00 USD, 50/50, „Paid OFWpay“ (V5 01:44, V29 00:30). UK 2019 (V15 01:32): „Expense Register“ mit „Paid“, „Partial Payment“ (Teilzahlung), „Open“. V32 (08:26): Büroklammer für Beleg, „Taylor paid $50.00“, „You owe $65.00“.
- **Kritik (V28 01:31–01:39, mündlich):** sperrig; Speichern in der App scheitert oft und braucht mehrere Versuche.
- **Belege:** V5 (01:44), V15 (01:32), V29 (00:30), V32 (08:26).

### B23: Nr. 1 – Neue Ausgabe
- **Zweck:** Ausgabe mit Beleg anlegen; Anteil wird aus der Kategorie berechnet und dem anderen Elternteil vorgelegt.
- **Inhalt neueste Fassung (Web 2024, V7 04:06–04:55; V20 43:15):** Fenster „New Expense“; „Who owes“ (Wer schuldet, Auswahlknöpfe); „Expense Name“; „Category“; „Total“ (Gesamtbetrag); automatische Aufteilung in Prozent und Betrag (z. B. „Taylor $70.00, Sam $30.00“); „Children“; „Purchase Date“; „Receipt“ mit „+ Add File“; Kästchen „Private“; Knopf „Create“.
- **Ältere Fassungen:**
  - App 2020 (V1 00:30): „New Expense“ mit „Type: Request reimbursement“ (Erstattung anfordern), „Title“, „Amount“, „Category: Sports (25/75)“, „Purchase Date“, „Children“, „Receipt“ mit Kamera-Symbol, Schalter „Private Entry“; oben „Cancel“ und „Done“.
  - UK 2019 (V15 01:36–01:44): dazu „To Be Paid: £89.50“ bei 179,00 £ und Beleg `img_4217.png`.
  - Web 2018/2019 (V25 28:31–29:15; V32 08:38): „Create New Expense“ mit „What are you doing?“, „Title“, „Purchase Date“, „Category“ (z. B. „Hockey Expenses (20/80)“), „Amount“, „Children“, „Receipt File“ mit „Browse...“/„Choose File“, „Private“, „Save“.
- **Kamera:** Beleg-Foto direkt in der App (V27 08:59–09:05 mündlich; Kamera-Symbol V1).
- **Tipps:** ca. 10–11 (V7), Web 2018 10 Schritte (V25).
- **Belege:** V1 (00:30), V7 (04:06–04:55), V15 (01:36), V20 (43:15), V25 (28:31–29:16), V27 (08:55–09:05), V32 (08:38).

### B24: Nr. 1 – Ausgaben-Details
- **Zweck:** Eine Ausgabe prüfen, genehmigen, ablehnen oder bezahlen.
- **Inhalt (V7 02:34, V2 11:13, V21 01:11–01:14):** links bezahlter Betrag („You paid $15.00“), Name („Prescriptions“), Gesamt („$30.00“), Kind, Kaufdatum („May 14, 2024“), Belegdatei (`.jpg` bzw. „None“); „Expense Type“ („Reimbursement Request“), „Amount“ ($485.00), „To be Paid“ ($194.00); rechts „History“/„Expense History“ („Created by John Smith 07/15/2022…“, „Approved by Charlie Bell 07/15/2022…“); Knopf „Make Payment“.
- **Antwort-Knöpfe (V15 01:44):** „Approve“ und „Refuse“ mit Text „You can always approve or refuse expense requests“. Abgelehnt erscheint „Refused“ bzw. „You refused $X“ (V7 05:37).
- **Schwäche (V7 07:09):** kein Feld für den Ablehnungsgrund; Begründung nur über Nachrichten.
- **Barzahlung (V7 03:08):** außerhalb von OFWPay muss der Empfänger den Erhalt bestätigen; V32 (09:28): Zahlungen über Venmo, PayPal, Zelle von Hand eintragen.
- **Weg dorthin:** B21 → Zeile, 2 Tipps ab Reiter.
- **Belege:** V2 (11:13–11:43), V7 (02:34–07:52), V15 (01:43–01:46), V21 (01:11–01:14), V32 (09:28).

### B25: Nr. 1 – Kategorien und Aufteilung
- **Zweck:** Feste Prozent-Schlüssel je Ausgabenart.
- **Inhalt Liste (V7 02:12, V2 10:40):** „General (Basic 50/50 Split)“, „Medical / Dental (Basic 50/50 Split)“, „Other (Basic 50/50 Split)“, „Personal (No Split)“ (100/0); Knopf „+ New Category“.
- **Formular (V5 01:51, V29 00:34):** „Category Name“ (z. B. „Extracurriculars“), „Description“ („Music lessons or sports practice“), „Your %“ 80, „Their %“ 20, Knopf „Create“. Web (V32 10:01): „Add Category“ mit „Title“, „Description“, „My %“ 65, „Mary %“ 35.
- **Tipps:** ca. 4.
- **Belege:** V2 (10:40), V5 (01:51–01:57), V7 (02:12–02:30), V29 (00:34–00:40), V32 (10:01).

### B26: Nr. 1 – Bezahlen mit OFWPay
- **Zweck:** Offene Ausgaben in der App überweisen.
- **Inhalt (V5 01:59–02:01, V29 00:41):** „Select Payment Method“ bzw. „Select Expenses“; drei Ausgaben angehakt („School Supplies $60.00“, „Swimming Lessons $70.00“, „New Glasses $85.00“), Summe 215,00 USD; Konto „OFWpay Account…124“ (V29: „…1234“); Knopf „Pay $215.00“.
- **Tipps:** ca. 5 (3 Auswahl, Konto, Bezahlen).
- **Kritik (V7 07:54):** Auszahlung erst 4 Tage später auf dem Bankkonto.
- **Belege:** V5 (01:59–02:01), V29 (00:41–00:44), V7 (07:54).

### B27: Nr. 1 – OFWPay-Seite
- **Inhalt (V7 04:57–05:30):** „Current limit: $1000“ (Grenze), Knopf „+ Add another account“ (weiteres Konto). Konto-Verknüpfung über Bankleitzahl und Kontonummer, Nachweis mit letzten 4 Ziffern und Zeitstempel (V27 08:14–08:31, mündlich).
- **Belege:** V7 (04:57), V27 (08:14–08:31).

### B28: Nr. 1 – Journal Web (Liste und Detail)
- **Zweck:** Momente und Check-ins nachlesen.
- **Inhalt (V4 00:08–01:43, V2 04:09–04:50):** Unterreiter „All“, „Moments“, „Check-ins“; links Liste mit Suche „Search...“; rechts Detail; bei Check-in Karte mit Ort und Zeitstempel (00:43); „Hide History“ (Verlauf ausblenden); bei eigenen privaten Einträgen Symbole Bearbeiten, Drucken, Löschen.
- **Weg dorthin:** Reiter „Journal“, 1 Tipp.
- **Belege:** V2 (04:09–04:50), V4 (00:08–01:43).

### B29: Nr. 1 – Neuer Moment („New Moment“)
- **Zweck:** Notiz oder Foto festhalten, privat oder geteilt.
- **Inhalt (V4 01:04–01:34):** Fenster „New Moment“; „Date“ (vorbelegt „Jun 10, 2024“); „Sharing“ („private >“); Feld „Start typing here“; unten Büroklammer (Anhang) und Stecknadel (Ort); „Save“ oben rechts. App (V32 15:21): „Date“, „Sharing“-Schieber je Person, Text („Nina took home first prize...“), „Location“ („Kenwood Elementary School“), „Cancel“ und „Save“.
- **Fassung 2011 (V24 00:19):** „Create Journal Entry“ mit „Date“, „Entry“, „Private“ oder „Share With“ („All Professionals“, einzelne Personen).
- **Tipps:** 8 (V4).
- **Fotos:** Bild-Metadaten werden beim Hochladen entfernt (V20 35:23, mündlich).
- **Belege:** V4 (01:04–01:34), V24 (00:19), V32 (15:21), V20 (35:23).

### B30: Nr. 1 – Journal App
- **Inhalt (V1 00:16, Daten 2020):** Überschrift „Journal“; Reiter „All“, „Moments“, „Check-ins“; Eintrag „JA John Adler“, „Today at 04:32 PM“, „Just dropped Alex off at soccer practice.“ (Alex gerade beim Fußballtraining abgesetzt), Kartenausschnitt „Bleher Fields“ mit Adresse.
- **UK 2019 (V15 01:18–01:24):** „Moments - Your personal family timeline for uploading photos and sharing important memories.“ (persönliche Familien-Zeitleiste für Fotos und Erinnerungen); „Check-ins - Let your co-parent know you've arrived at changovers and other events with Check-ins“ (dem anderen Elternteil zeigen, dass man bei Übergaben angekommen ist), Beispiel „I am here. We are waiting for Emma to arrive.“ mit Karte.
- **Belege:** V1 (00:09, 00:16), V15 (01:13–01:24).

### B31: Nr. 1 – Check-in anlegen
- **Zweck:** Pünktliche Ankunft mit Ort und fester Zeit belegen.
- **Inhalt (V5 02:05–02:08, Daten 2022):** Karte „Select Location“ („Kenwood Elementary School“), Knopf „Select this location“; dann „New Check In“ mit Datum „Jun 28“, „Sharing“ („TS“), Notiz „Just arrived to pick up Nina at school.“; Knopf „Save“.
- **Anlässe (V32 14:43):** „You're on time at an exchange“ (pünktlich bei Übergabe), „Your co-parent attended an event“, „Your kid arrived at a friend's house“, „Your nanny picked up your child“.
- **Regeln (V20 37:03, V19 31:01–31:09):** nur im Umkreis von 500 Fuß (ca. 150 m) um den echten Standort; Datum nicht änderbar („Cannot edit date“); keine Daueroder Hintergrund-Ortung; auch privat möglich (V19 32:37).
- **Tipps:** 3–4.
- **Belege:** V5 (02:05–02:11), V19 (31:01–32:37, Zeitmarken unsicher), V20 (37:03), V32 (14:28–15:40).

### B32: Nr. 1 – Anrufe Web („Calls“)
- **Inhalt (V2 06:02–06:34):** Bereich „Consent Activity“ (Zustimmung beider Elternteile); Knopf „View Remaining Minutes“; Fenster „Remaining Minutes“ mit „You have 45 min of outgoing calls remaining“ (45 Minuten übrig) und „Next renewal: Jun 01, 2024 at 12:00 AM“.
- **Tipps:** 2.
- **Belege:** V2 (05:57–06:55).

### B33: Nr. 1 – Zustimmung zu Anrufen („Manage Consent“)
- **Inhalt (V5 01:06, V20 12:17):** Schalter „Audio Call Consent“ und „Video Call Consent“; Anrufe erst möglich, wenn beide auf „Yes“; jederzeit widerrufbar.
- **Belege:** V5 (01:06), V20 (12:17), V18 (01:16, mündlich).

### B34: Nr. 1 – Anruf (eingehend, Aufzeichnung)
- **Inhalt (V20):** Knöpfe „Audio Call“/„Video Call“ (12:17); Vollbild beim Empfänger mit „DECLINE“ und „ANSWER“ (10:32); bei Aufzeichnung Frage „Would you like this call to be recorded?“ und „Yes, Record“, Empfänger hört und liest „This call is being recorded“ (15:07); danach „Download Recording“ und „Download Transcript“ (17:14).
- **Hinweis:** Aufzeichnung nur im teuersten Tarif „Max“ (B2), Speicherung 90 Tage.
- **Belege:** V20 (10:32–18:43).

### B35: Nr. 1 – Info Bank Übersicht
- **Inhalt (V3 00:11, V2 05:16, V15 01:53):** Text „Begin by selecting a section from below or to the left“ (Bereich unten oder links wählen); 10 Kacheln „Activities“, „Family Vitals“, „Address Book“, „Financial“, „Child Care“, „Health“, „Education“, „MyFiles“, „Emergency“, „Religion“; gleiche Liste links als Seitenleiste.
- **Sprecher (V3 00:23, 04:14):** nutzt das meiste davon nicht.
- **Weg dorthin:** Reiter „Info Bank“, 1 Tipp.
- **Belege:** V2 (05:16), V3 (00:11), V15 (01:53), V32 (12:54).

### B36: Nr. 1 – Info-Bank-Unterseiten
- **Adressbuch (V3 00:29–00:51):** Tabelle mit Name, E-Mail, Website, Telefon, „Section“, „Private“, „Creator“; „Add“ öffnet „Address Book Entry“ mit „First Name“, „Last Name“, „Company“, „Emergency Contact“, Telefon „Home/Work/Mobile“, „Email“, Adresse, „Social Media“, „Website“, „Members“, „Sharing“, „Notes“, „Section“.
- **Gesundheit (V3 02:38–03:14):** Kacheln „Health Providers“, „Insurance“, „Medication“, „Immunizations“, „Procedures“, „Incidents“, „Health Conditions“, „Test Results“; Ärzteliste mit Plus, Papierkorb, Drucker; Versicherung mit „Policy Number“, „Deductible“, „CoPay“.
- **Stammdaten „Family Vitals“ (V3 02:14, V15 01:50 App):** „Social Security Number“ bzw. UK „National Insurance Number“, „Birthday“, „Eye Colour“, „Hair Colour“, „Sex“, „Blood Type“, „Ethnicity“, „Identifying Marks“, Größen („Shirt Size“, „Pant Size“, „Shoe Size“ u. a.).
- **Schule (V3 03:30–03:41):** „Schools“, „Teachers“, „Class Schedules“ (Wochenplan Montag bis Sonntag).
- **Finanzen (V3 01:30):** „Account Name“, „Account Number“, „Description“.
- **Belege:** V3 (00:29–04:08), V15 (01:50), V19 (33:32), V32 (12:54–14:00).

### B37: Nr. 1 – Meine Dateien („MyFiles“)
- **Inhalt:** Speicheranzeige „87.7 MB of 1.0 GB used“ (V3 01:43) bzw. „215.4 MB of 1.0 GB used“ (V5 02:21); „Sort by Newest“; Dateien wie `fieldtrip_consent_form.pdf`, `first_day_of_school.jpg`, `glasses-prescription.pdf`; Vorschau mit Knopf „Download“ (V5 02:24). Anhänge aus Nachrichten landen automatisch hier und sind nicht löschbar (V3 01:47).
- **Belege:** V3 (01:39–02:13), V5 (02:21–02:24), V32 (12:37).

### B38: Nr. 1 – PDF-Berichte
- **Zweck:** Gerichtsverwertbare Berichte; Text „Everything is recorded into court-admissible PDF reports. Downloadable at any time.“ (V5 00:19).
- **Belegte Berichte:** „Message Report“ (V5 00:45; V32 18:18 mit Erstelldatum, Zahl der Nachrichten, Zeitzone, Eltern, Kindern; Sende- und Erstlesezeit, V20 26:47), „Call Activity Report“ (V20 19:14), „Call Transcript“ (V20 20:53), „Schedule Change Request Report“ (V20 34:15), „Journal Report“ (V20 39:54), „Parent Login Histories“ mit IP-Adressen (V20 46:24), „Payments Report“ (V32 10:46), Ausgaben über „Reporting“ (V2 09:40), Anmeldeverlauf mit „Create Report“ (V2 03:53). Kopf jedes Berichts: Erstellzeit, Zeitzone, IP, wer erstellt hat (V19 39:40).
- **Kosten:** unbegrenzt im Abo (V32 18:38). Bei TalkingParents laut V20 (46:55) 49,99 USD für 24 Stunden PDF-Zugang (mündlich).
- **Belege:** V2, V5, V19, V20, V32 (Zeitmarken oben).

### B39: Nr. 1 – Mein Konto („My Account“) und Profil
- **Inhalt (V2 02:12–04:04, V15 02:10):** Menü „My Profile“, „Billing“, „Login & Security“, „Notifications“, „User Management“, „Color Management“ (Farben je Elternteil), „Sign-in History“ (Anmeldeverlauf mit „Create Report“); V15 zusätzlich „Last viewed“, „Current TimeZone“. „My Profile“: Name, Geburtsdatum, Sprache „English-United States“, roter Knopf „Disable ToneMeter™“, Kontaktdaten.
- **Kritik (V28 02:32):** Privatsphäre-Einstellungen schwer zu finden.
- **Belege:** V2 (02:12–04:05), V15 (02:10), V28 (02:32).

### B40: Nr. 1 – Benachrichtigungs-Einstellungen
- **Inhalt (V2 02:40):** Matrix E-Mail, „Text“ (SMS), Push je Bereich: „Calendar“, „Schedule Change“, „Parenting Schedule“, „Reminders“, „Conflicts“, „Journal“, „Check-Ins“, „Messages“, „Info Bank“, „Expenses“, „Calls“. App (V5 02:35): Schalter „Push Notifications“.
- **Kritik (V2 03:00):** kein Zahlen-Abzeichen am App-Symbol.
- **Belege:** V2 (02:40–03:00), V5 (02:35).

### B41: Nr. 1 – Nutzerverwaltung („User Management“)
- **Inhalt (V2 03:14, V15 02:10):** „Professional Accounts“ (Anwälte, Mediatoren, Therapeuten) mit „Add Pro“; „Child and 3rd Party Accounts“ (Großeltern, Nannys, Kinder) mit „Add 3rd Party“ und „Add Child“. Zusatzkonten kostenlos (V32 02:47).
- **Belege:** V2 (03:14), V15 (02:10), V32 (02:37–03:02).

### B42: Nr. 1 – Abrechnung („Billing“)
- **Inhalt (V2 04:04):** „Current Plan“: „$149.00 annually“, Knopf „Upgrade“; „Subscription Plan Renewed Date: Feb 08, 2024“; Schalter „Auto-Renewal“ (an); „Payment: PayPal“ mit „Change“; „Billing History“ („Feb 08, 2024 | Annual Renewal Subscription | $149.00 | View“).
- **Belege:** V2 (04:04).

### B43: Nr. 1 – Fachkräfte-Ansicht („Pro Access“)
- **Inhalt:** eigene App „Our Family Wizard Practitioner“ (V15 02:05), Text „Added practitioners can review communication, download reports & more“ (V15 02:16); Web-Postfach mit „Action Items“ (V5 02:56); „Client View Mode“ (V20 18:43). Kostenlos, für Eltern unsichtbar (V20 45:03–45:21).
- **Kritik (V31 08:52, mündlich):** Richter und Anwälte loggen sich in der Praxis kaum ein; Eltern drucken aus.
- **Belege:** V5 (02:46–03:00), V15 (02:04–02:16), V20 (18:43, 45:03).

### B44: Nr. 3 – 2houses Webseite
- **Inhalt von oben nach unten (V10 00:00–00:52):** Kopf „Home“, „Features“, „Pricing“, „2houses for professionals“, rechts „Login“, „Get started“, Sprache „EN“; Überschrift „We help separated parents communicate“ (Wir helfen getrennten Eltern zu kommunizieren); Knopf „Get started“, App Store, Google Play; Nutzerzahl „250 000“; Abschnitte „GET ORGANISED - Co parent calendar“ mit „Start scheduling“, „MANAGE FINANCES - An easy and simple management of expenses.“ mit „Manage your expenses“, „SHARE INFORMATION - Custody journal“ mit „Start journaling“.
- **Belege:** V10 (00:00–00:52).

### B45: Nr. 3 – 2houses Preisseite
- **Inhalt (V10 02:22–02:45):** „ONE ACCOUNT, ONE PRICE - For the whole family“ (ein Konto, ein Preis für die ganze Familie); „$14.17 / month*“, „$170.00 billed every 12 months“; „14-day trial“ (14 Tage Test); keine dauerhafte Gratisstufe.
- **Unterschied zu Nr. 1:** ein Preis für beide Eltern statt je Elternteil (B2).
- **Belege:** V10 (02:26–02:42).

### B46: Nr. 3 – 2houses App-Ansichten (nur Werbebilder)
- **Inhalt:** Funktionen laut Bildern „Calendar“, „Finance“, „Messages“, „Journal“, „Information Bank“ (V10 00:58, 01:25, 02:42); Info-Bank-Kategorien „Bank info“, „Medical information“, „On-hand bank info“, „Document Storage“ (V10 01:25); Kalender „September“ mit grün/orangen Balken, „Doctor 2:15PM“, „Picnic!“ (V11 00:37–00:41); „Finances“ mit Tortendiagramm (V11 00:44); „Expenses - 100$ for shoes“ (V11 00:20); Kinderzitat im Journal (V11 01:00); „Sarah's shoe 17“ (V11 01:05); Erinnerung „Reminder! Sarah's immunization“ (V11 01:08). Export als CSV oder PDF laut Text (V10 01:17).
- **Mündlich (V10):** Ausgaben automatisch nach vereinbartem Prozentsatz; Eingabe von Hand, kein Beleg-Scan (01:45); Nachrichten nicht löschbar (01:22); Oberfläche „a bit outdated“ (00:36); Push unzuverlässig (02:11); Abstürze (02:27).
- **Keine Schritt-Abläufe belegt.**
- **Belege:** V10 (00:58–02:58), V11 (00:20–01:17).

---

## Wege

| Nr. | Ablauf | Bildschirm-Folge | Tipps | Belege |
| :--- | :--- | :--- | :--- | :--- |
| W1 | Umgangsplan aus Vorlage anlegen (neu) | B7 Kalender → „+“ → B9 Intervall → Rotation (z. B. 2-2-5-5) → Übergabezeit → „Create“ → B7 farbig | ca. 4–5 | V5 (01:19–01:23), V32 (03:27–03:37) |
| W1a | Umgangsplan von Hand (alt, 2018) | B6 → „Parenting Schedule“ → B8 → „New Schedule“ → B10 Titel, Intervall, Beginn, Ende, Kinder, Raster je Tag → „Save“ | ca. 8 + je Tag 2 Auswahlen | V25 (08:58–11:42) |
| W2 | Tausch beantragen | B6 → „Schedule Change Request“/„Trade“ → B14 Typ, Von/Bis, Gegentausch, Grund, Frist → Senden → Kalender „Trade Req“ | ca. 6–9 | V20 (31:05), V25 (13:35–15:04), V32 (03:45) |
| W3 | Tausch beantworten | Benachrichtigung → B15 → „Approve“ (oder „Decline & Make Offer“) → Kalender ändert sich selbst | ca. 2 | V5 (01:34–01:42), V15 (00:47) |
| W4 | Ausgabe mit Beleg anlegen (Web 2024) | B4 → „Expenses“ → B21 → „+ Create expense“ → B23 Schuldner, Name, Kategorie, Betrag, Kind, Datum, Beleg, Privat → „Create“ | ca. 11–12 | V7 (04:06–04:55) |
| W5 | Ausgabe prüfen und bezahlen | B22 → Ausgaben anhaken → B26 Konto wählen → „Pay $215.00“ (alternativ B24 → „Make Payment“) | ca. 5 | V5 (01:59–02:01), V21 (01:14) |
| W6 | Check-in bei Übergabe | B5 Check-in-Symbol → B31 „Select this location“ → Notiz → „Save“ → erscheint in B30/B28 mit Karte | ca. 3–4 | V5 (02:05–02:08), V1 (00:16) |
| W7 | Journal-Moment anlegen (Web) | B28 → Stift/Plus → B29 Datum, „Sharing“, Text, Anhang, Ort → „Save“ | 8 | V4 (01:04–01:34) |
| W8 | Nachweis: wer hat Termin gelöscht/angelegt | Weg A: „Messages“ → „Notifications“ → B20 Meldung „Event Deleted“; Weg B: B6 → Termin → B13 „History“ | 3 bzw. 3 | V23 (00:53–01:53) |
| W9 | Tausch-Bericht als PDF | B6 → „Report“ → B16 Zeitraum → „Get Report“ → „Print“ → PDF | ca. 5 | V25 (16:04–17:31) |
| W10 | Aufgezeichneter Anruf | B33 beide stimmen zu → B32 → „Audio Call“/„Video Call“ → B34 „Yes, Record“ → Gegenseite „ANSWER“ → später „Download Recording“ | ca. 3 je Seite (ohne Zustimmung) | V20 (12:17–17:14) |

---

## Lücken

- **Nr. 2 TalkingParents:** kein einziger Bildschirm. Belegt sind nur mündliche Angaben: kostenlose Grundstufe (V12 07:56), Preis 144 USD/Jahr und 49,99 USD für 24 Stunden PDF-Zugang (V20 41:18, 46:55). Für einen Vergleich braucht es eigene Videos.
- **Nr. 3 2houses:** nur Werbeseite und Werbe-Animation. Kein echter Bildschirm der App, kein Ablauf mit Tipps, keine Menüleiste der App.
- **Nr. 1 OFW, nicht belegt:**
  - Bezahlseite in der App (wann sie erscheint, Testzeit, Kauf): nur Webseite (B2) und Konto-Abrechnung (B42).
  - Einstieg in der App (Fragebogen, Einladung des anderen Elternteils, erstes Verbinden): nur Web-Registrierung 2018 mit übersprungenen Schritten 2–4 (B3).
  - Untere Menüleiste der App: nur Werbebild (V28) mit 5 Symbolen ohne Beschriftung; Startseite in zwei widersprüchlichen Ausprägungen (B5).
  - Einstellungen und Profil in der App; Konto löschen; Abmelden.
  - Prozent-Übersicht der Umgangszeit: in keinem Video (nur „% Sat“ in V25, Bedeutung unsicher).
  - Speichern-Bildschirm von B9 und Fehlermeldungen (Kritik V28 an fehlschlagendem Speichern ohne Bild).
  - Ferien-Aufteilung bei ungerader Tageszahl: nur Kritik (V6 04:04), kein Bildschirm.
  - Leere Zustände (keine Ausgaben, kein Plan) und Hilfe in der App.
  - Ablehnungs-Dialog einer Ausgabe (nur Status „Refused“ belegt).
- **Qualität der Grundlage:** Video 16 leer; Video 19 mit unplausiblen Zeitmarken; Video 17, 18, 26, 27, 31 ohne Bildschirm (nur Aussagen); Video 22 und 30 nur Symbol-Animationen. Alle Auswertungen sind maschinell (gemini-3.5-flash); wörtliche Texte vor Übernahme stichprobenartig prüfen.
- **Fehler in ZUSAMMENFASSUNG.md:** 2homes (Video 13) wird dort als 2houses behandelt; daraus folgt ein Scheinwiderspruch zum Beleg-Scanner. 2houses hat laut Video 10 keinen Beleg-Scan.
- **Deutsche Fassungen:** keine. Alle gezeigten Oberflächen sind englisch (USA, einmal UK), Feiertage und Rechtsbezüge sind US-spezifisch.

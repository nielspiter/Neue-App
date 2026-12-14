# Leitbild aus Videos: Mitschrift

Grundlage: 6 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 13:12 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die zusammengefasste Leitbild-Beschreibung auf Basis aller 6 vorliegenden maschinellen Video-Auswertungen.

---

## Kurzurteil
Die ausgewerteten Videos zeigen zwei grundsätzlich verschiedene Produktansätze: cloudbasierte KI-Meeting-Assistenten mit Kollaboration, Aufgaben-Extrahierung und Bots (Otter.ai) sowie lokale, datenschutzfokussierte Diktat- und Audio-Tools (Whisper Notes, Apple Sprachmemos). Der Funktionsstandard moderner Transkriptions-Apps umfasst eine Live-Abschrift in Echtzeit, eine automatische Trennung zwischen Zusammenfassung und Transkript sowie ein synchrones Wort-für-Wort-Highlighting bei der Audiowiedergabe. Für ein eigenes App-Projekt bieten die Systeme klare Muster für Benutzeroberflächen und Workflows, offenbaren jedoch Schwächen bei der Aufgaben-Logik, der Transparenz von Exportformaten und der Menükomplexität.

---

## Menüleiste

| Position | Name original | Deutsch | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| Links (Web) / Unten (Mobile) | Home | Startseite | Dashboard mit chronologischer Mitschrift-Liste u. Schnell-Aktionen | V1 [01:36], V2 [01:25], V3 [00:00], V4 [04:42] |
| Links (Web) / Unten (Mobile) | Otter AI Chat / AI Chat | Otter-KI-Chat | Dokumentübergreifender u. zentraler KI-Chatbot | V1 [01:42], V2 [01:25], V3 [05:15], V4 [04:42] |
| Links (Web) | My Conversations / All Conversations | Meine / Alle Gespräche | Filterbare chronologische Listen der Notizen | V1 [01:43] |
| Links (Web) | Search | Suche | Volltext-Suche in Aufnahmen u. Menüs | V2 [01:25], V4 [02:16] |
| Links (Web) / Unten (Mobile) | CHANNELS / # Channels | Kanäle | Zuordnung von Aufnahmen zu Teams u. Projekten | V1 [02:05], V2 [01:25], V3 [04:06], V4 [04:42] |
| Links (Web) / Unten (Mobile) | DIRECT MESSAGES / DMs | Direktnachrichten | 1:1-Kommunikation u. Freigaben mit Kontakten | V1 [02:07], V2 [01:25], V3 [04:41], V4 [04:42] |
| Links (Web/macOS) / Unten (Mobile) | FOLDERS / Folders / Start | Ordner / Kategorien | Verschachtelte Ordnerstruktur (z. B. Aufnahmen, Importiert) | V1 [02:08], V3 [04:59], V5 [01:17] |
| Links (Web) | Apps / INTEGRATIONS | Anwendungen / Integrationen | Anbindungen an Zoom, Slack, Salesforce, HubSpot, CRM | V1 [01:47], V4 [04:50] |
| Unten Mitte (Mobile / macOS) | Record / 🎙️ / Roter Kreis | Aufnahme starten | Prominente Haupt-Schaltfläche zum Starten von Aufnahmen | V3 [01:19], V5 [01:12], V6 [01:10] |
| Unten rechts (Mobile) / Profil (Web) | Account / Profil-Dropdown | Konto / Profil | Kontoeinstellungen, Tarif-Limits, Referral u. Abmelden | V1 [02:02], V2 [04:27], V3 [06:51], V4 [04:42] |
| Obere Sub-Navi (Mobile Home) | Conversations / Calendar / Action Items | Gespräche / Kalender / Aufgaben | Reiter-Wechsel auf der Startseite | V3 [00:00] |
| Obere Sub-Navi (Notiz-Detail) | Summary / Transcript | Zusammenfassung / Abschrift | Umschaltung zwischen KI-Übersicht und Volltext-Transkript | V1 [05:37], V2 [02:20], V4 [04:52] |
| Links (macOS App) | Wörterbuch / Kurzbefehle / Einstellungen | Wörterbuch / Kurzbefehle / Einstellungen | Vokabular-, Shortcut- u. Systemkonfiguration | V5 [01:17] |

---

## Startseite (von oben nach unten)

1. **Kopf- u. Bannerbereich:**
   - **Bannersystem:** Wechselnde Aktions- u. Statushinweise wie Onboarding-Checklisten („Get Started with Notetaker for Sales“, V2 [01:25]), Tarif-Upgrades („Get Otter Pro“, V3 [00:00]), Trial-Ablaufwarnungen („Your Business trial expires in 29 days“, V4 [04:41]) oder Diktat-Tastaturhinweise („Halten Fn um überall zu diktieren!“, V5 [01:11]).
   - **Schnellaktionen & Suche (oben rechts):** Buttons für „Import“, „Record“, „Paste meeting URL“ (V1 [03:08], V2 [01:25], V4 [06:15]) sowie Lupen-Suchleiste (V2 [01:25], V6 [01:10]).
2. **Hauptbereich (Mitte / Links):**
   - **Notiz-Liste:** Chronologisch untergliederte Datumsblöcke (z. B. „Yesterday, May 5“, „Sunday, April 6“, V1 [01:36], V2 [01:25], V3 [00:00], V4 [04:42], V6 [01:10]).
   - **Karten-Inhalt:** Titel der Aufzeichnung, Aufnahmedatum, Audiosekunden/Minuten, Textvorschau und automatische Screenshot-Vorschauen aus Videokonferenzen (V4 [04:42]). Bei System-Apps automatische Benennung nach Standort (V6 [01:47]).
3. **Rechter Seitenbereich (Web-Apps):**
   - **Kalender-Widget:** Monatskalender („Calendar / Action Items“) mit Synchronisations-Buttons zu Gmail/Outlook-Kalendern u. CRM-Systemen (V1 [03:09], V2 [01:25]).
4. **Unten verankerte Leisten:**
   - **KI-Eingabefeld / Aufnahmesteuerung:** Fixiertes Eingabefeld „Otter AI Chat“ („Ask anything about your conversations...“, V1 [01:36]) oder großer Aufnahmeknopf (V3 [01:19], V5 [01:12], V6 [01:10]).

---

## Kernabläufe

### Ablauf 1: Live-Aufnahme u. Transkription im Web (Otter.ai)
*Quellen: V1 [04:36–05:37], V2 [02:19–02:36]* (Neuere Fassung V2 maßgeblich)
1. Klick auf die blaue Schaltfläche „Record“ oben rechts (V2: 02:19) oder Mikrofon unten links (V1: 04:37). *(1 Tipp)*
2. Bestätigung im Dialogfenster (falls Aufnahme in geteiltem Kanal erfolgt, V1: 04:38). *(1 Tipp)*
3. Erteilung der Browser-Mikrofonfreigabe (V1: 04:41).
4. Aufnahme läuft: Gesprochener Text wird in Echtzeit Wort für Wort mit Sprecher u. Zeitstempel transkribiert (V1: 04:44, V2: 02:20).
5. Klick auf „Pause“ in der Leiste zum Unterbrechen (V2: 02:33; in V1 nicht vorgeführt). *(1 Tipp)*
6. Klick auf die rote Stopp-Taste zum Beenden (V1: 05:29, V2: 02:34). *(1 Tipp)*
7. Das System speichert die Datei u. lädt die Ansicht mit den Reitern „Summary“ u. „Transcript“ (V1: 05:30, V2: 02:36).
*Zahl der Tipps/Aktionen:* ca. 3–4 Tipps.

### Ablauf 2: Mobile Direktaufnahme (Otter.ai iOS)
*Quelle: V3 [01:19–01:49]*
1. Tippen auf den zentralen blauen Mikrofon-Knopf in der unteren Menüleiste (01:19). *(1 Tipp)*
2. Wechsel in den Aufnahme-Bildschirm; Live-Abschrift u. Audio-Pegel starten sofort (01:21).
3. Tippen auf das rote Stopp-Icon unten (01:32). *(1 Tipp)*
4. App springt zur Übersicht; Tippen auf den Reiter „Conversations“ (01:38). *(1 Tipp)*
5. Tippen auf die neu erstellte Notiz zur Detailansicht (01:49). *(1 Tipp)*
*Zahl der Tipps:* 4 Tipps.

### Ablauf 3: Systemweites Push-to-Talk Diktieren (Whisper Notes macOS)
*Quelle: V5 [00:33–00:57]*
1. `Fn`-Taste auf der Tastatur drücken u. gedrückt halten (00:33). *(1 Aktion)*
2. Es erscheint das Overlay „Aufnahme...“ mit Wellenanimation am Bildrand.
3. `Fn`-Taste nach dem Sprechen loslassen (00:52). *(1 Aktion)*
4. Das System wechselt zu „Transkribieren...“ u. fügt den fertigen Text nach ca. 2 Sekunden an der Cursor-Position ein (00:57).
*Zahl der Aktionen:* 2 Aktionen (Taste halten/loslassen). *(Hinweis: Keine Live-Abschrift u. keine Pause möglich).*

### Ablauf 4: Manuelle Audioaufnahme u. Bearbeitung (Apple Sprachmemos iOS)
*Quelle: V6 [01:46–03:22, 05:03]*
1. Tippen auf den roten Aufnahme-Knopf am unteren Bildschirmrand (01:46). *(1 Tipp)*
2. Aufnahmeleiste nach oben wischen (Swipe Up) für die Detailansicht (02:04). *(1 Geste)*
3. Tippen auf „Pause“ zum Unterbrechen (02:13). *(1 Tipp)*
4. Tippen auf „Resume“ zum Fortsetzen (02:40). *(1 Tipp)*
5. Tippen auf „Done“ oben rechts zum Speichern (02:17). *(1 Tipp)*
*Zahl der Tipps/Gesten:* 5 Aktionen. *(Hinweis: Keine KI-Transkription enthalten).*

---

## Weitere Bildschirme

### Abschrift-Bildschirm
- **Sprecher:** Anzeige als „Speaker 1 (100%)“ (V1 [06:34]), „Speaker 1 / Speaker 2“ oder Klarnamen (V2 [03:56], V4 [04:55]). Manuelle Namensanpassung u. -zuweisung möglich („add speaker identification“, V2 [04:10]). In V5 u. V6 gibt es keine Sprechererkennung.
- **Zeitmarken:** Anzeige im Format `mm:ss` links neben dem Text (V2 [01:35], V4 [04:55]) oder vor Textblöcken (V1 [05:38]). Kopierfunktion inklusive Zeitstempeln vorhanden (V5 [01:45]).
- **Wort-Markierung beim Abspielen:** Dynamischer Karaoke-Effekt: Das aktuell gesprochene Wort wird während der Audiowiedergabe farbig (blau in V1 [06:37] u. V2 [01:44]; rot in V5 [02:16]) im Transkript hervorgehoben.
- **Markieren:** Sätze können manuell selektiert u. farbig unterlegt („Highlight“) oder mit Kommentaren versehen werden (V1 [06:06], V2 [04:00], V4 [05:01]).
- **Bearbeiten:** Direktes Editieren des Transkripts über die Schaltfläche „Edit“ / „Edit Transcript“ (V1 [05:37], V2 [04:03], V4 [04:54]). V1 bietet eine 5-Sterne-Skala zur Bewertung der Transkript-Qualität (05:39). V4 bettet automatisch Bildschirm-Screenshots in den Textverlauf ein (04:59).

### Liste / Ordner / Suche
- **Liste:** Chronologische Notizliste. Bietet Checkboxen für Mehrfachauswahlen (Batch-Export, Teilen, Löschen) (V1 [02:18]).
- **Ordner u. Kanäle:** Einteilung in thematische „Channels“ (V1 [03:57], V2 [07:03], V3 [04:09], V4 [05:51]) u. Ordner („Folders“, V1 [02:08], V3 [04:59], V5 [01:17]). Papierkorb-Funktion zur Wiederherstellung vorhanden („Trash“ / „Recently Deleted“, V1 [02:13], V3 [06:51], V6 [06:18]).
- **Suche:** Globale Suchleisten (V1 [02:15], V2 [01:25], V4 [02:16], V5 [01:42], V6 [01:10]), gezielte In-Note-Textsuche (V2 [02:58]) u. KI-Freitextsuche in natürlicher Sprache über alle Aufnahmen (V1 [05:52]).

### Teilen / Export (Formate)
- **Teilen:** Freigabe-Dialoge mit Rechteverwaltung („Can view“ / „Collaborator“) u. Link-Erstellung (V2 [05:06]), Direktanschluss an Slack („Post to Slack“, V1 [06:34], V2 [05:18], V4 [04:50]) u. E-Mail-Einladungen (V1 [03:57], V3 [07:08]).
- **Export-Formate:** Der Button „Export“ ist in den Listen- u. Tarifmenüs zu sehen (V1 [02:18], V2 [08:00], V4 [07:21]). **In keinem Video werden konkrete Dateiformat-Optionen (wie TXT, PDF, DOCX) beim Anklicken aufgeklappt oder im Detail gezeigt.** V5 bietet Audio-Export u. Text-Zwischenablage (01:42, 02:05). V6 unterstützt „Save to Files“ u. App-Weiterleitungen (03:29).

### Einstellungen / Profil
- **Profilbereich:** Aufruf über Name/Workspace oben links (V1 [02:02], V2 [04:27], V4 [04:42]) oder Reiter „Account“ (V3 [06:51]).
- **Kontoeinstellungen („Account Settings“):** Untergliederung in die Reiter „General“, „Meetings“, „Plan“, „Apps“, „Notifications“ u. „Security“ (V1 [01:47], V2 [04:29]).
- **Vokabular-Verwaltung („Manage Vocabulary“):** Option zum Einpflegen von Eigennamen, Fachbegriffen u. Abkürzungen zur KI-Erkennungsverbesserung (V2 [04:36]).
- **Lokale Speicherverwaltung:** Einstellungen zum automatischen Löschen alter Audiodateien u. Transkripte nach Zeiträumen (1 Woche bis 1 Jahr) (V5 [04:03]).
- **Audio-Optionen (ohne KI):** Schalter für Stille überspringen („Skip Silence“), Rauschunterdrückung („Enhance Recording“) u. Abspielgeschwindigkeit (V6 [05:03]).

---

## Einstieg und Bezahlseite

### Einstieg u. Fragebogen
- **Anmeldung:** Registrierung über Google, Microsoft, Apple-ID oder E-Mail-Eingabe (V1 [01:05], V2 [01:12]).
- **Onboarding-Fragebogen („Let's get to know you“):** Wird in V1 [01:28] gezeigt mit Abfrage von Abteilung (*Customer Support, HR, IT, Marketing, Product, Sales etc.*) u. Rolle (*Senior Leader, Manager, Individual Contributor*). In V2, V3, V4, V5 u. V6 wird kein Fragebogen gezeigt.

### Bezahlseite u. Tarifstufen
*Hinweis zur Fassung:* Die neueren Fassungen (V2 aus 2026 / V4) gelten vor älteren (V1 aus 2024).

- **Wann sie erscheint:** Bei Klick auf „Upgrade Plan“ / „Upgrade to Pro“ im Profilmenü (V1 [02:02], V2 [04:36], V3 [06:57]), über den Banner am oberen Bildrand (V3 [00:00], V4 [04:41]) sowie über den Navigationspunkt „Pricing“ auf der Website (V2 [07:36], V4 [09:39]).
- **Pläne u. Preise (Otter.ai, jährliche Abrechnung):**
  - **Basic:** $0 / Kostenlos (V1 [08:05], V2 [07:36], V4 [09:39]).
  - **Pro:** $8.33 USD pro Nutzer/Monat („Save up to 51%“, V1 [08:07], V2 [07:36]).
  - **Business:** $20.00 USD pro Nutzer/Monat („Save 33%“, V1 [08:09], V2 [07:36], V4 [09:39]).
  - **Enterprise:** Preis auf Anfrage („Schedule a Demo“, V1 [08:06], V2 [07:36]).
- **Widerspruch bei Testzeiten (Trials):**
  - *Widerspruch:* V1 [00:54] u. die Pricing-Seite in V4 [09:39] nennen **7 Tage** kostenlose Testzeit („Business Trial - Free for 7 Days“). Im Dashboard-Banner in V4 [04:41] wird jedoch eine **29-tägige** Testphase angezeigt („Your Business trial expires in 29 days“). V2 [07:36] zeigt auf der Aufpreisseite keine zeitliche Testphase (der Basic-Plan dient als dauerhafter Gratis-Zugang).
- **Gratis- u. Tarif-Grenzen:**
  - **Basic:** 300 Transkriptionsminuten pro Monat, max. 30 Minuten pro Gespräch, Import von 3 Dateien insgesamt (V1 [08:21], V2 [07:44]).
  - **Pro:** 1200 Transkriptionsminuten pro Monat, max. 90 Minuten pro Gespräch, Import von 10 Dateien pro Monat, bis zu 100 Vokabeleinträge (V1 [08:16], V2 [08:03], V3 [00:00]).
  - **Business:** 6000 Transkriptionsminuten pro Monat, max. 4 Stunden pro Gespräch, unbegrenzter Datei-Import (V1 [08:32], V2 [08:21], V4 [09:39]).
- **Andere Preismodelle:** Whisper Notes nutzt ein Einmalkauf-Modell ohne Abo (konkreter Betrag nicht im Bild, V5 [04:38]); Apple Sprachmemos ist komplett gratis (V6).

---

## Stärken und Beschwerden laut Videos

### Stärken
1. **Multifaktorieller Aufnahmestart:** Einbindung von Live-Aufnahme, Datei-Uploads u. Einladung von Meeting-Bots über Links (V1, V2, V4).
2. **Aufbereitung in zwei Reitern:** Strikte visuelle Trennung von Zusammenfassung/Action Items („Summary“) u. Rohdaten („Transcript“) (V1, V2, V4).
3. **Synchrone Text-Audio-Wiedergabe:** Wort-für-Wort-Mitlesen durch farbige Hervorhebung während des Abspielens (V1, V2, V5).
4. **Fachjargon-Verwaltung:** Eigenes Wörterbuch zur Hinterlegung von Fachbegriffen u. Namen verbessert Transkriptionsqualität (V2).
5. **Datenschutz u. Lokale Verarbeitung:** Offline-Transkription ohne Server-Zwang bei Einmalkauf (V5).
6. **Visueller Kontext:** Automatische Einbettung von Präsentations-Screenshots in den Transkriptionstext (V4).
7. **Audio-Werkzeuge:** Rauschunterdrückung, Stille-Überspringen u. selektives Überschreiben in der Wellenform (V6).

### Beschwerden u. Schwächen
1. **Verwirrende Aufgaben-Sichtbarkeit:** *Widerspruch/Problem in V3 [02:28 vs. 03:45]:* In der mobilen App tauchen erstellte Handlungspunkte („Action Items“) erst dann auf der Hauptübersicht auf, wenn sie einer Person explizit zugewiesen wurden.
2. **Fehlende Live-Ansicht bei Offline-Tools:** Transkription erfolgt bei Whisper Notes erst nach dem Aufnahmestopp, nicht während des Sprechens (V5 [00:52]).
3. **Bot-Fokussierung geht zu Lasten von Präsenzaufnahmen:** Web-Interfaces verstellen den direkten Zugriff auf einfache Aufnahmeknöpfe zugunsten von Online-Meeting-Links (V4).
4. **Unklare Testzeit-Angaben:** Abweichende Banner- u. Landingpage-Angaben zur Testdauer (7 vs. 29 Tage, V4).

---

## Empfehlungen für unsere App

1. **Zentraler 1-Tap Aufnahmeknopf:** Einen prominenten, fixierten Aufnahme-Button in der Mitte der Hauptnavigationsleiste platzieren (analogen zu V3 u. V6), um Spontanaufnahmen ohne Menüumwege zu ermöglichen.
2. **Duale Reiter-Struktur für Mitschriften:** Notiz-Detailansichten oben strikt in „Zusammenfassung“ (inkl. KI-Gliederung) u. „Transkript“ (Volltext) unterteilen (V1, V2, V4).
3. **Synchroner Karaoke-Modus:** Beim Abspielen der Audiodatei das aktuelle Wort dynamisch hervorheben (V1, V2, V5), um Korrekturen zu erleichtern.
4. **Dynamisches Vokabular-Register:** Eine Einstellungs-Seite für benutzerspezifische Begriffe u. Abkürzungen integrieren, um KI-Erkennungsfehler bei Branchensprache zu minimieren (V2).
5. **Sofortige Sichtbarkeit von Aufgaben:** Extrahierte Aufgaben („Action Items“) sofort im Dashboard anzeigen, ohne eine Zuweisung an Personen vorauszusetzen (Behebung der Schwäche aus V3).
6. **Automatisierte Speicher-Bereinigung:** Lokale Lösch-Regeln für alte Audiadateien (z. B. nach 30 Tagen) anbieten, um Smartphone-Speicher zu schonen (V5).
7. **Standortbasierte Titel-Vorschläge:** Aufnahmen ohne Titel automatisch mit dem aktuellen Ort/Adresse benennen (V6).
8. **Dokumenten-KI-Chat in der Seitenleiste:** KI-Fragemöglichkeit direkt neben oder unter dem Transkript verankern, ohne den Kontext zu wechseln (V1, V4).
9. **Transparente Datenverarbeitung u. Einwilligung:** Vor dem Start von Gruppenaufnahmen einen klaren UI-Hinweis zur Einholung der Einwilligung aller Gesprächspartner anzeigen (V2).

---

## Lücken (was kein Video zeigt)

- **Konkrete Export-Formate:** In keinem der Videos werden die spezifischen Format-Optionen (z. B. TXT, PDF, DOCX, Subtitles/SRT) im Export-Drop-down-Menü aufgeklappt oder vorgeführt.
- **Verhalten bei abgebrochener Netzverbindung:** Kein Video zeigt den Ablauf oder das Sync-Verhalten, wenn eine Online-Transkription während der Aufnahme die Verbindung verliert.
- **Detaillierte Menü-Inhalte der Profil-Einstellungen:** Die Unterseiten für Sicherheit, Benachrichtigungen u. Workspace-Verwaltung werden in den Web- u. Mobile-Videos (V4, V6) nur namentlich gestreift, aber nicht im Detail geöffnet.
- **Rechtliche Einwilligungs-Popups:** Es werden verbal Verhaltensregeln erwähnt (V2), aber keine systemseitigen Dialogfenster zur rechtssicheren Einwilligung der Gesprächspartner gezeigt.
- **Genaue Preisangabe bei Einmalkauf:** Das Video zu Whisper Notes (V5) nennt das Modell einer Einmalzahlung, zeigt jedoch den konkreten Preis mit Währung nicht auf dem Bildschirm.

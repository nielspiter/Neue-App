# Bildschirm-Katalog aus Videos: Mitschrift

Grundlage: 45 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:35 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Bildschirm-Katalog: Transkriptions-Apps

## Übersicht

Dieser Katalog basiert auf den maschinellen Auswertungen von 44 Videoanalysen der Marktführer und Mitbewerber (Marktführer Nr. 1: **Otter.ai**, Nr. 2: **Plaud Note/Pro**, Nr. 3: **Whisper Notes** / **Apple Sprachmemos**). 

| Nr. | Bildschirmname | Zweck in einem Satz | Erreichbar über | Belege (Video-Nr.) |
| :--- | :--- | :--- | :--- | :--- |
| **B1** | Onboarding & Fragebogen | Registrierung, Bedarfsanalyse und optionale Hardware-Kopplung beim ersten App-Start. | App-Start (0 Tipps) | Video 1, 10, 18, 30, 35, 36, 37, 38, 39, 43, 45, 46 |
| **B2** | Startseite / Dashboard | Zentrale Steuerung, chronologische Mitschriftenliste, Schnellstart-Aufnahme und Widgets. | App-Start / Onboarding-Abschluss | Video 1, 2, 3, 10, 12, 17, 18, 20, 21, 22, 26, 28, 29, 30, 32, 33, 35, 36, 37, 38, 39, 44, 45, 46 |
| **B3** | Aufnahme-Bildschirm | Durchführung der Live-Aufnahme mit Audio-Wellenform, Timer und Echtzeit-Transkription. | B2 -> Tipp auf Aufnahme-Knopf | Video 3, 5, 6, 7, 10, 12, 13, 14, 18, 22, 28, 29, 30, 32, 33, 35, 36, 38, 40, 45, 46 |
| **B4** | Detailansicht / Mitschrift | Anzeige des Rohtranskripts mit Sprechern, Audio-Playback und der KI-Zusammenfassung. | B2 -> Tipp auf eine gespeicherte Mitschrift | Video 1, 2, 3, 4, 7, 10, 13, 14, 15, 16, 21, 22, 24, 25, 26, 28, 29, 30, 32, 33, 35, 36, 37, 38, 39, 42, 43, 44, 45, 46 |
| **B5** | KI-Chatbot (In-App / Global) | Interaktive Befragung einzelner Mitschriften oder des gesamten Archivs zur Extraktion von To-Dos. | B2 (globaler Chat) oder B4 (Notiz-Chat) | Video 1, 3, 10, 14, 19, 21, 22, 24, 25, 26, 30, 33, 37, 42, 46 |
| **B6** | Ordner & Kanäle | Thematische Strukturierung von Mitschriften, globale Suchmaske und Multi-Select-Export. | B2 -> Sidebar-Navigation / Suchlupe | Video 1, 2, 3, 10, 12, 15, 16, 21, 22, 24, 26, 28, 29, 30, 32, 37, 39, 45, 46 |
| **B7** | Konto & App-Einstellungen | Konfiguration von Erkennungssprachen, Profilen, Benachrichtigungen und API-Schnittstellen. | B2 -> Tipp auf Profilbild/Zahnrad | Video 1, 2, 3, 5, 10, 12, 15, 20, 21, 28, 30, 35, 37, 39, 40 |
| **B8** | Bezahlseite & Tarife | Auswahl von Monats-/Jahresabonnements, Minuten-Zukäufen und Visualisierung von Limits. | B2 -> Upgrade-Banner oder B7 -> "Plans" | Video 1, 2, 3, 4, 9, 10, 15, 16, 18, 19, 20, 21, 22, 24, 28, 30, 34, 35, 36, 37, 42, 45 |

---

## Bildschirme

### B1: Onboarding & Fragebogen

*   **Zweck:** Registrierung des Nutzerkontos, Durchführung der initialen Bedarfsanalyse über einen Fragebogen und optionale Kopplung externer Hardware-Aufnahmegeräte.
*   **Inhalt von oben nach unten:**
    1.  `"Create Account"` *(Konto erstellen)* oder `"Capture conversations live with AI"` *(Gespräche live mit KI erfassen)* [V7, V10, V18, V28].
    2.  Anmeldeoptionen (Schaltflächen):
        *   `"Continue with Google"` *(Mit Google fortfahren)*
        *   `"Continue with Microsoft"` *(Mit Microsoft fortfahren)*
        *   `"Continue with Apple"` *(Mit Apple fortfahren)*
        *   `"Continue with Email"` *(Mit E-Mail fortfahren)* / `"Continue with work email"` *(Mit geschäftlicher E-Mail fortfahren)* [V3, V7, V10, V18, V28, V43].
    3.  Einwilligungs-Checkboxen am unteren Rand:
        *   `"I agree to the Terms of Service and Privacy Policy"` *(Ich stimme den Nutzungsbedingungen und der Datenschutzrichtlinie zu)* [V43, V45].
        *   `"Keep me updated with Plaud's latest news and offers"` *(Halte mich über die neuesten Nachrichten und Angebote von Plaud auf dem Laufenden)* [V43].
    4.  Fragebogen zur Personalisierung `"Let's get to know you"` *(Lernen wir dich kennen)* / `"Let's personalize your experience with Otter"` *(Lass uns deine Erfahrung mit Otter personalisieren)* [V1, V28, V30]:
        *   Frage: `"In which department do you work?"` *(In welcher Abteilung arbeitest du?)* mit den auswählbaren Kacheln: `"Customer Support"`, `"HR/People"`, `"IT"`, `"Marketing"`, `"Product/Engineering"`, `"Operations"`, `"Research"`, `"Sales"`, `"Other"` [V1, V30, V35].
        *   Frage: `"What is your role?"` *(Was ist deine Rolle?)* mit Auswahlmöglichkeiten: `"Senior Leader"`, `"Manager"`, `"Individual Contributor"` [V1, V30].
    5.  Einrichtungsassistent für Kalender-Verknüpfung `"Get automatic meeting notes"` *(Automatische Meeting-Notizen erhalten)*:
        *   Schalter: `"Automatically share meeting notes with your calendar event guests"` *(Meeting-Notizen automatisch mit Gästen des Kalenderereignisses teilen)* [V7, V10, V28].
        *   Button: `"Enable automatic notes"` *(Automatische Notizen aktivieren)* / `"Skip"` *(Überspringen)* [V7].
*   **Knöpfe und Gesten:**
    *   Tipp auf eine OAuth-Anmeldeschaltfläche öffnet das System-Login-Popup des jeweiligen Anbieters.
    *   Tipp auf die Kachel `"Other"` im Abteilungsfragebogen öffnet ein Freitextfeld `"Type department here"` *(Abteilung hier eingeben)* [V35].
    *   Tipp auf `"Done"` *(Fertig)* oder `"Next"` *(Weiter)* speichert die Profildaten und führt direkt zur Startseite (B2).
*   **Weg dorthin:** 0 Tipps (wird beim ersten App-Start automatisch geladen).
*   **Unterschiede der Apps:**
    *   *Otter.ai (Marktführer Nr. 1):* Bietet eine 5-stufige geführte Onboarding-Kette zur Kalender- und Slack-Kopplung, die konsequent über einen `"Skip"`- oder `"Remind me later"`-Button übersprungen werden kann [V18, V28, V36].
    *   *Plaud Note/Pro (Nr. 2):* Verwendet anstelle des Abteilungs-Fragebogens einen physischen Kopplungs-Assistenten: `"Select a Plaud device"` (Note Pro, Note, NotePin S, NotePin) $\rightarrow$ `"Searching..."` $\rightarrow$ `"Connect Note Pro"` $\rightarrow$ Haken-Symbol `"Ready to use"` $\rightarrow$ schwarzer Button `"Get started"` [V37, V38, V43, V46].
    *   *Apple Sprachmemos (Nr. 3):* Verzichtet komplett auf Registrierung, Onboarding und Fragebogen. Beim ersten Start erscheint lediglich die iOS-Systemabfrage zur Freigabe des Standorts [V6].
*   **Belege:** Video 1 (01:28), Video 7 (00:16), Video 10 (01:18), Video 18 (00:24), Video 28 (00:54), Video 30 (01:28), Video 35 (00:41), Video 36 (01:37), Video 37 (00:42), Video 38 (00:34), Video 43 (00:12), Video 45 (00:45), Video 46 (00:33).

---

### B2: Startseite / Dashboard

*   **Zweck:** Anzeige der chronologischen Mitschriftenliste, Schnellzugriff auf manuelle Live-Aufnahmen, Kalender-Integrationen und Übersicht über das verbleibende monatliche Freiminuten-Kontingent.
*   **Inhalt von oben nach unten:**
    1.  **Kopfzeile:**
        *   Profil-Avatar und Kontoname oben links (z. B. `"Fatima Bakhtiar"`, `"Ed ROLLER"`) [V10, V20, V21, V28].
        *   Plus-Schaltfläche `"Create Workspace"` *(Arbeitsbereich erstellen)* direkt darunter [V10, V28].
        *   Globales Suchfeld mittig: `"Search..."` / `"Ask or search"` *(Fragen oder Suchen)* mit Tastatur-Shortcut `"Ctrl+K"` [V20, V21, V28, V29, V35].
        *   Aktionsknöpfe oben rechts: `"Import"` *(Importieren)* und der blau hervorgehobene Button `"Record"` / `"Record/Import"` *(Aufnehmen/Importieren)* [V1, V2, V10, V17, V20, V21, V22, V28, V29].
    2.  **Seitenleiste (Sidebar links - Otter Web-App):**
        *   `"Home"` *(Startseite)*
        *   `"My Conversations"` *(Meine Gespräche)* / `"My Notes"` *(Meine Notizen)*
        *   `"Shared with me"` *(Mit mir geteilt)*
        *   `"All Conversations"` *(Alle Gespräche)*
        *   `"Apps"` *(Anwendungen)*
        *   Sektionen: `"CHANNELS"`, `"DIRECT MESSAGES"`, `"FOLDERS"` mit jeweils einem `"+"`-Symbol [V1, V2, V10, V17, V20, V21, V22, V28, V29, V30].
    3.  **Hauptbereich (Mitte):**
        *   Begrüßungstext: `"Hope your afternoon's going well, Click."` *(Hoffe, Ihr Nachmittag läuft gut, Click.)* [V17] / `"Good evening Fatima"` *(Guten Abend Fatima)* [V10].
        *   Interaktive Onboarding-Checkliste `"Getting Started"` *(Erste Schritte)* mit Fortschrittsbalken (z. B. `"Connect your calendar"`, `"Record your first conversation"`) [V10, V20, V28, V29].
        *   **Chronologischer Aktivitäts-Feed:** Gruppiert nach Datumsüberschriften (z. B. `"Today, Feb 16"`, `"Yesterday, Apr 28"`). Jedes Listenelement zeigt den Meeting-Titel, das Erstelldatum, die Audiodauer, Sprecher-Initialen und ein Vorschaubild der automatischen Screenshots [V1, V2, V3, V4, V10, V17, V18, V20, V21, V22, V28, V29, V30, V35, V36].
        *   Fest im Dashboard verankertes Chat-Eingabefeld am unteren Rand: `"Ask Otter anything about your conversations..."` *(Frage Otter irgendetwas zu deinen Gesprächen...)* [V1, V20, V22, V28, V29, V30].
    4.  **Rechter Seitenbereich (Kalender-Widget):**
        *   Überschrift `"Record upcoming meetings"` / `"Record scheduled meetings"` *(Geplante Meetings aufnehmen)* mit den Buttons `"Google"` und `"Outlook"` zur Kalender-Anbindung [V2, V10, V17, V21, V22, V28, V35, V36].
    5.  **Statusanzeige unten links:**
        *   Aktueller Tarif `"Basic (Free)"` und verbrauchtes Kontingent, z. B. `"0 of 300 monthly minutes used"` *(0 von 300 monatlichen Minuten verbraucht)*, sowie der lila Link `"Get Otter Pro"` [V1, V10, V20, V28, V29, V30, V35, V36].
*   **Knöpfe und Gesten:**
    *   Klick auf `"Record"` startet die Live-Aufnahme (Übergang zu B3).
    *   Klick auf `"Import"` öffnet das Drag-and-Drop-Dateiupload-Fenster für Audiodateien.
    *   Klick auf eine Notizkarte im Feed öffnet die Detailansicht der Mitschrift (B4).
    *   Klick auf eine Kalenderkarte in der rechten Spalte erlaubt es, den automatischen Beitritt des Aufzeichnungs-Bots über einen Umschalter zu aktivieren [V36].
*   **Weg dorthin:** 1 Tipp (nach App-Start und Onboarding direkt erreichbar).
*   **Unterschiede der Apps:**
    *   *Otter.ai (Marktführer Nr. 1):* Extrem schnittstellenlastig mit direkter Kalender-Anzeige in der rechten Spalte und permanentem KI-Chat-Eingabefeld am unteren Bildschirmrand [V1, V20, V22, V28].
    *   *Plaud Note/Pro (Nr. 2):* Deutlich reduzierteres Design. Kopfzeile mit `"All files"`, Suchlupe und Profil-Icon. Hauptbereich listet chronologische Aufnahmen (z. B. `"2025-06-21 22:03:14"`). Unten rechts befindet sich der blaue Balken `"Fast Transfer"` (zeigt den Fortschritt der kabellosen Audioübertragung vom Hardware-Diktiergerät an) [V15, V37, V38, V44]. Unten mittig ein dominanter, schwarzer `"+"`-Knopf [V37].
    *   *Whisper Notes:* Die Startseite listet direkt die transkribierten Sprachnotizen als lesbare Karten im Hauptbildschirm auf. Am unteren Rand schwebt eine Aktionsleiste mit einem roten Aufnahme-Knopf und einem Import-Button [V12].
    *   *Apple Sprachmemos:* Extrem flache Hierarchie ohne Tab-Bar. Zeigt nur die Liste `"All Recordings"` *(Alle Aufnahmen)*, eine Suchleiste `"Search"`, ein `"Edit"`-Symbol oben rechts sowie einen großen, kreisrunden roten Aufnahme-Knopf am unteren Bildschirmrand [V6, V14].
*   **Belege:** Video 1 (01:36), Video 2 (01:25), Video 3 (00:00), Video 10 (02:44), Video 12 (00:00), Video 17 (00:00), Video 18 (00:48), Video 20 (00:00), Video 21 (02:32), Video 22 (00:40), Video 26 (00:43), Video 28 (01:25), Video 29 (00:00), Video 30 (01:35), Video 32 (00:04), Video 33 (03:12), Video 35 (01:04), Video 36 (04:04), Video 37 (00:53), Video 38 (00:39), Video 39 (01:21), Video 44 (02:13), Video 45 (02:11), Video 46 (00:32).

---

### B3: Aufnahme-Bildschirm

*   **Zweck:** Durchführung und Überwachung einer laufenden Audioaufnahme inklusive Live-Pegelanzeige, Timer und Echtzeit-Spracherkennung (Karaoke-Effekt).
*   **Inhalt von oben nach unten:**
    1.  **Statuszeile oben:**
        *   Titel der aktuellen Notiz (standardmäßig `"Note"` oder der vom System automatisch ermittelte GPS-Standortname, z. B. `"Broadway, Unit 804 22"`) [V3, V6, V10, V13, V35].
        *   Laufende Zeitanzeige im Format `mm:ss` (z. B. `"0:06"`) [V3, V12].
    2.  **Live-Visualisierungsbereich:**
        *   Dynamische, rote oder blaue Wellenform-Pegelanzeige zur akustischen Kontrolle [V3, V6, V12, V13, V38, V40, V45].
    3.  **Live-Transkriptionsbereich:**
        *   Anzeige des aktuell erkannten Texts, der sich in Echtzeit Wort für Wort aufbaut [V1, V3, V10, V22, V28, V29, V30, V36].
        *   Zugeordnetes Sprecher-Label (z. B. `"Speaker 1"`, `"Unknown Speaker"` oder der Name des Kontoinhabers `"John D"`) [V3, V22, V29, V36].
    4.  **Rechtlicher Warnhinweis (am unteren Rand des Transkriptionsbereichs schwebend):**
        *   Blaues Banner mit weißer Schrift: `"Always get permission before recording"` *(Holen Sie vor der Aufnahme immer die Erlaubnis ein)* mit einem Schließen-Kreuz (`"x"`) [V7, V18, V30].
    5.  **Upgrade-Aufforderung (Popup im Free-Tarif):**
        *   `"You get 30 minutes of transcription per conversation. Upgrade for more!"` *(Sie erhalten 30 Minuten Transkription pro Gespräch. Upgrade für mehr!)* [V10, V22, V35, V36].
    6.  **Steuerungsleiste am unteren Bildschirmrand:**
        *   Runder, roter oder blauer Stopp-Knopf (Quadrat-Symbol im Kreis) [V3, V7, V10, V12, V13, V14, V18, V28, V29, V30, V32, V35, V36].
        *   Pause-Knopf (Symbol mit zwei vertikalen Strichen) [V3, V6, V10, V18, V28, V29, V30, V32, V45].
*   **Knöpfe und Gesten:**
    *   Tipp auf den "Pause"-Knopf friert den Timer und die Wellenform ein; der Knopf wechselt zu `"Resume"` *(Fortsetzen)* [V6].
    *   Tipp auf den quadratischen roten "Stopp"-Knopf beendet die Audioaufzeichnung dauerhaft. Es erscheint kurz ein Ladekreis `"Processing conversation..."` *(Unterhaltung wird verarbeitet...)* und die App springt zurück zur Startseite (B2) mit einer Bestätigungs-Toastmeldung: `"Recording saved in My Conversations"` [V10, V28, V29, V32, V35, V36].
*   **Weg dorthin:** 1 Tipp ab Startseite (Tipp auf `"Record"`-Button [V3, V7, V10, V18, V28, V29, V30, V35, V36]).
*   **Unterschiede der Apps:**
    *   *Otter.ai (Marktführer Nr. 1):* Zeigt eine vollständige Live-Transkription direkt während des Sprechens an [V1, V22, V28, V30].
    *   *Plaud Note/Pro (Nr. 2):* Bietet in der App einen multimodalen Aufnahmebildschirm, bei dem man während der Aufnahme ein Kamera-Symbol antippen kann, um Fotos von Präsentationsfolien zu machen und diese an die aktuelle Zeitmarke zu heften. Ebenso können Textnotizen parallel eingetippt werden [V38]. (Standardmäßig wird jedoch offline direkt am physischen Gerät aufgenommen – Taste gedrückt halten $\rightarrow$ Gehäuse vibriert einmal $\rightarrow$ rote LED leuchtet) [V15, V37, V44].
    *   *Apple Sprachmemos:* Keine Live-Transkription während des Einsprechens [V6, V14]. Die Mitschrift wird erst asynchron nach dem Speichern verarbeitet [V14]. Bietet einen "Wipe-Up" (Wischgeste nach oben), um die Wellenform im Vollbildmodus anzuzeigen [V6].
*   **Belege:** Video 3 (01:19), Video 6 (01:47), Video 7 (01:14), Video 10 (04:15), Video 12 (00:01), Video 13 (00:00), Video 14 (01:05), Video 18 (01:01), Video 22 (05:15), Video 28 (03:52), Video 29 (00:13), Video 30 (04:37), Video 32 (00:00), Video 33 (00:30), Video 35 (02:59), Video 36 (04:19), Video 38 (01:11), Video 40 (00:30), Video 45 (02:30), Video 46 (00:37).

---

### B4: Detailansicht / Mitschrift

*   **Zweck:** Detaillierte Auswertung einer beendeten Mitschrift über ein Zwei-Reiter-System, das die unstrukturierte Sprachaufnahme in eine gegliederte KI-Zusammenfassung und ein interaktives Wortprotokoll aufteilt.
*   **Inhalt von oben nach unten:**
    1.  **Dokumenten-Kopfzeile:**
        *   Titel der Notiz (z. B. `"Notetaker Demo with Josh"`, `"PM Interview"`) mit Stiftsymbol `"Edit"` zum Umbenennen [V1, V10, V22, V25, V28].
        *   Metadatenzeile: Erstellungsdatum, Uhrzeit, Gesamtlänge und der Name des Eigentümers (z. B. `"Owner: Fatima Bakhtiar"`) [V10, V22, V25, V32, V35].
        *   Rollen- und Freigabestatus: `"Shared with: Michelle, vick"` [V25].
    2.  **Das Zwei-Reiter-System (Tabs direkt unter dem Header):**
        *   `"Summary"` *(Zusammenfassung)* und `"Transcript"` *(Abschrift)* [V1, V2, V4, V7, V10, V14, V22, V26, V28, V29, V30, V32, V35, V36].
    3.  **Inhalt unter dem Reiter „Summary“ (Zusammenfassung):**
        *   `"SUMMARY KEYWORDS"` *(Zusammenfassungs-Schlüsselwörter)*: Eine Reihe horizontaler, interaktiver Tags (z. B. `meetings, ai, transcription`) [V10, V25, V33, V35, V36].
        *   `"Action Items"` *(Aufgaben)*: Eine Liste automatisch extrahierter To-Dos, versehen mit einer quadratischen Checkbox zum interaktiven Abhaken und einer Personenzuweisung (`"Assign to"`) [V1, V10, V20, V28, V30, V32, V35].
        *   `"Outline"` *(Gliederung)*: Eine hierarchische, chronologische Gliederung der Themen mit Zeitangaben (z. B. `0:00-0:04 Welcome`) [V1, V30, V36, V38].
    4.  **Inhalt unter dem Reiter „Transcript“ (Abschrift):**
        *   Sprecher-Verzeichnis am Anfang mit prozentualer Redezeit: z. B. `"Speaker 1 (63%), Speaker 2 (37%)"` [V1, V22, V28, V30, V35, V36].
        *   Abschnittweise Textdarstellung: Links ein rundes Sprecher-Avatar, der Sprechername (z. B. `"Lisa"`, `"Charlie"`) und die exakte Zeitmarke (z. B. `"0:39"`, `"1:21"`) [V1, V2, V4, V7, V10, V14, V18, V20, V21, V22, V28, V29, V30, V33, V35, V36].
        *   *Wort-Hervorhebung beim Abspielen:* Das aktuell abgespielte Wort wird im laufenden Text hellblau oder grün hinterlegt (Karaoke-Effekt) [V1, V2, V7, V12, V13, V18, V21, V26, V28, V30, V33, V36].
    5.  **Schwebendes Text-Kontextmenü (wird bei gedrücktem Finger auf einem Wort aktiv):**
        *   Optionen: `"Highlight"` *(Hervorheben)* (gelb/blau), `"Comment"` *(Kommentieren)*, `"Action Item"` *(Aufgabe erstellen)*, `"Add Photo"` *(Foto hinzufügen)*, `"Copy"` *(Kopieren)*, `"Share"` *(Teilen)* [V7, V10, V18, V21, V22, V28, V30, V33, V35, V36].
    6.  **Audio-Player (fixiert am unteren Bildschirmrand):**
        *   Bedienelemente: Großer Play/Pause-Button, Zeitleiste mit Wellenform, Vor- und Zurückspul-Buttons, Geschwindigkeitsregler (z. B. `"1.0x"`, `"1.5x"`) und der lila Schalter `"Skip silence"` *(Stille überspringen)* [V1, V10, V13, V21, V26, V28, V29, V30, V33, V35, V43].
*   **Knöpfe und Gesten:**
    *   Tipp auf eine Zeitmarke im Transcript springt mit der Audiowiedergabe exakt an diese Sekunde [V15, V21, V22, V31, V32, V42].
    *   Tipp auf ein "Action Item" führt direkt zur entsprechenden Textstelle im vollständigen Transkript [V22].
    *   Tipp auf `"Copy Summary"` kopiert den gesamten KI-Zusammenfassungstext direkt in die Zwischenablage [V32].
    *   Klick auf das Drei-Punkte-Menü (`"..."`) oben rechts öffnet die Optionen `"Export"` und `"Rematch Speaker"` [V21, V33, V35].
*   **Weg dorthin:** 1 Tipp ab Startseite (Tipp auf das gewünschte Dokument in der Liste).
*   **Unterschiede der Apps:**
    *   *Otter.ai (Marktführer Nr. 1):* Bietet das klassische Zwei-Reiter-System (`Summary` / `Transcript`) und fokussiert die direkte Zuweisung von Action Items an Teammitglieder [V1, V10, V28].
    *   *Plaud Note/Pro (Nr. 2):* Verwendet eine vierstufige Reiter-Navigation unter der Wellenform: `"Overview"`, `"Transcript"`, `"Summary"`, `"Mind map"`. Der Reiter `"Mind map"` rendert eine interaktive, zoombare Grafik der Mitschrift [V15, V37, V39, V45, V46]. Bietet zudem das Schnittwerkzeug `"Trim"`, das über `"Smart Clip"` Sprechpausen und Stille automatisch erkennt und zur Löschung vorschlägt [V37].
    *   *Apple Sprachmemos:* Zeigt die Abschrift in einem einzigen, unstrukturierten Textblock ohne Sprechererkennung. Das aktuell gesprochene Wort wird hellweiß hervorgehoben, während der restliche Text abgedunkelt ist [V13, V14].
*   **Belege:** Video 1 (05:37), Video 2 (02:20), Video 4 (04:52), Video 7 (01:34), Video 10 (04:50), Video 13 (00:42), Video 14 (01:11), Video 15 (07:00), Video 21 (02:46), Video 22 (01:31), Video 25 (00:07), Video 26 (00:08), Video 28 (07:30), Video 29 (00:47), Video 30 (05:37), Video 32 (00:42), Video 33 (03:23), Video 35 (02:03), Video 36 (05:30), Video 37 (01:10), Video 38 (01:52), Video 39 (01:41), Video 42 (00:57), Video 44 (02:19), Video 45 (03:23), Video 46 (01:05).

---

### B5: KI-Chatbot (In-App / Global)

*   **Zweck:** Verwendung eines interaktiven KI-Assistenten, um Fragen zu den Inhalten einzelner Aufzeichnungen oder des gesamten Archivs zu beantworten, Berichte zu schreiben und E-Mails zu generieren.
*   **Inhalt von oben nach unten:**
    1.  **Kopfzeile:**
        *   Titel: `"Otter Chat"` / `"AI Chat"` / `"Ask Plaud"` [V24, V25, V26, V37].
        *   Hinweistext im Fenster: `"Ask questions about any meeting..."` *(Fragen zu jedem Meeting stellen...)* [V20] / `"Ask AI anything about this conversation..."` *(Frage KI alles zu diesem Gespräch...)* [V14].
    2.  **Vorgeschlagene Fragen (Quick-Prompts als anklickbare Pillen):**
        *   Schaltfläche: `"What were Michelle's top 3 talking points?"` [V25].
        *   Schaltfläche: `"Summarize this interview"` [V25].
    3.  **Verlauf des Chats:**
        *   Einträge der Benutzer mit Profilbild und Name (z. B. `"Richard Tasker"`).
        *   @-Erwähnungen von Kollegen im Chatverlauf: z. B. `"@Vick Adonay take a look"` [V25].
        *   Generierte Antworten des Assistenten (z. B. formatierte Tabellen mit To-Dos oder fertige E-Mail-Entwürfe) [V21, V22, V25].
    4.  **Eingabebereich am unteren Rand:**
        *   Eingabeschlitz: `"Ask Otter about this conversation"` *(Otter über dieses Gespräch fragen)* [V25] / `"Ask Plaud anything"` *(Plaud alles fragen)* [V37].
        *   Senden-Symbol (Papierflieger) auf der rechten Seite [V25, V28].
*   **Knöpfe und Gesten:**
    *   Klick auf eine vorgeschlagene Frage startet sofort die KI-Generierung im Chatfenster.
    *   Tipp auf das Freitextfeld öffnet die Tastatur. Durch Eingabe von `"Write a thank you email to Michelle"` wird eine fertige Mail-Vorlage entworfen [V25].
    *   Hover/Geste über einer KI-Nachricht blendet ein `"Copy"`-Symbol (Doppelblatt) ein. Ein Tipp darauf kopiert die Nachricht mit der Toastmeldung `"Message copied to clipboard"` in die Zwischenablage [V25].
*   **Weg dorthin:**
    *   *In-App-Notiz-Chat:* 2 Tipps ab Startseite (Tipp auf eine Mitschrift $\rightarrow$ Tipp auf den rechten Reiter `"AI Chat"` / `"Otter Chat"` [V10, V21, V22, V24, V25]).
    *   *Globaler Archiv-Chat:* 1 Tipp ab Startseite (Tipp auf den Hauptreiter `"Otter AI Chat"` in der linken Sidebar [V1, V2, V10, V19, V20, V28, V30]).
*   **Unterschiede der Apps:**
    *   *Otter.ai (Marktführer Nr. 1):* Ermöglicht vollwertige Team-Kollaboration direkt im Chat. Kollegen können per `@Name` eingeladen werden, treten dem Chatraum bei und stellen eigene Fragen an die KI zum selben Dokument [V25].
    *   *Plaud Note/Pro (Nr. 2):* Bietet die globale KI-Suche `"Ask Plaud anything"`. Klickt man auf die Lupe auf der Startseite und gibt eine Frage ein (z. B. `"Wann war ich im Laden?"`), scannt das System alle 48+ Dokumente im Hintergrund, zeigt den Status `"Scanning all files..."` und gibt die Antwort inklusive Quellenbeleg aus [V37].
    *   *Apple Sprachmemos:* Bietet keinerlei KI-Chat- oder Suchfunktionen.
*   **Belege:** Video 1 (01:42), Video 10 (06:10), Video 14 (02:42), Video 19 (00:43), Video 20 (00:55), Video 21 (07:22), Video 22 (01:14), Video 24 (00:15), Video 25 (00:07), Video 26 (00:24), Video 30 (05:51), Video 33 (03:48), Video 37 (20:25), Video 42 (01:48), Video 46 (01:22).

---

### B6: Ordner & Kanäle

*   **Zweck:** Strukturierte Ablage von Mitschriften in Projekten (Kanälen), Organisation über Ordnerstrukturen und Durchführung globaler Suchabfragen oder Sammelexporte.
*   **Inhalt von oben nach unten:**
    1.  **Sidebar / Navigations-Overlay (von oben nach unten):**
        *   Überschrift: `"Folders"` *(Ordner)* / `"My folders"` *(Meine Ordner)* [V1, V15, V37, V39].
        *   Suchfeld: `"Search in Files"` *(In Dateien suchen)* [V15, V39, V45].
        *   Standard-Filter: `"All Files"`, `"Uncategorized"`, `"Trash"` [V15, V39, V45].
        *   Erstellte Ordner mit Icons und Farb-Badges (z. B. der rot markierte Ordner `"Microbiology (BIO220)"` [V15] oder `"test(1)"` [V39]).
        *   Schaltfläche: `"+ New folder"` / `"+" Symbol` zum Erstellen neuer Ordner [V15, V37, V39, V45, V46].
    2.  **Ordner-Erstellungs-Popup (bei Klick auf "+"):**
        *   Eingabefeld: `"Name"` *(Pflichtfeld)* [V37].
        *   Farbauswahl: `"Color"` (Zeigt 8 bunte Kreise zur farblichen Kennzeichnung) [V37].
        *   Symbolauswahl: `"Icon"` (Zeigt ein Raster mit 48 verschiedenen Symbolen, z. B. Haus, Auto, Buch) [V37, V39].
    3.  **Listen-Aktionsleiste im Multi-Select-Modus (am unteren Rand schwebend):**
        *   Checkboxen neben den Dateinamen in der Hauptliste [V1, V12, V30, V40, V45].
        *   Aktionsknöpfe: `"Bulk Copy"` *(Sammelkopie)*, `"Bulk Copy with Date/Time"`, `"Bulk Export Audio"`, `"Merge"` *(Zusammenführen)* [V12, V40].
*   **Knöpfe und Gesten:**
    *   Langes Drücken auf eine Datei in der Liste öffnet das Kontextmenü mit der Option `"Move to Folder"` [V39, V45].
    *   Wischgeste nach links auf einer Aufnahme in der Liste löscht die Datei direkt in den Papierkorb [V6].
    *   Klick auf `"Merge"` (Zusammenführen) verbindet mehrere ausgewählte Audiodateien zu einer einzigen Mitschrift [V40].
*   **Weg dorthin:** 1 Tipp ab Startseite (Tipp auf das Hamburger-Menü oben links oder das `"+"`-Symbol in der Sidebar [V10, V37, V39]).
*   **Unterschiede der Apps:**
    *   *Otter.ai (Marktführer Nr. 1):* Nutzt eine an Slack angelehnte Struktur mit `"CHANNELS"` für Teams und `"FOLDERS"` zur privaten Organisation [V1, V30, V36].
    *   *Plaud Note/Pro (Nr. 2):* Fokussiert bunte Ordner mit anpassbaren Icons [V37] und bietet die mächtige `"Merge"`-Funktion zur Zusammenführung mehrerer Aufnahmen [V40].
    *   *Whisper Notes:* Strukturierte Aufteilung in der Sidebar nach `"Schnell"`, `"Aufnahmen"`, `"Importiert"` und einem `"Wörterbuch"` [V5].
    *   *Apple Sprachmemos:* Sehr einfaches Ordner-Menü, erreichbar über den Zurück-Pfeil `<`. Listet nur `"All Recordings"`, `"Watch Recordings"` und den Papierkorb `"Recently Deleted"` [V6].
*   **Belege:** Video 1 (02:08), Video 2 (07:03), Video 3 (04:06), Video 10 (08:16), Video 12 (00:06), Video 15 (09:12), Video 16 (05:51), Video 21 (02:32), Video 22 (00:40), Video 24 (00:15), Video 26 (00:08), Video 28 (03:14), Video 29 (00:05), Video 30 (02:08), Video 32 (00:20), Video 37 (02:15), Video 39 (02:35), Video 45 (05:45), Video 46 (01:15).

---

### B7: Konto & App-Einstellungen

*   **Zweck:** Verwaltung des Benutzerprofils, Festlegung der primären Erkennungssprache, Konfiguration automatischer Bot-Beitritte für Kalender-Meetings und Anbindung von Drittanbieter-APIs.
*   **Inhalt von oben nach unten:**
    1.  **Profil-Header:**
        *   Benutzerbild, Name (z. B. `"Fatima Bakhtiar"`, `"Chris"`) und E-Mail-Adresse [V10, V21, V28, V30, V39, V45].
        *   Mitgliedschaftsstatus: z. B. `"Basic (Free)"` [V10, V28, V30] oder `"Pro Plan - 1198mins left (1200mins in total)"` [V45].
    2.  **Die horizontale Reiterleiste (Web-App - Otter):**
        *   Genau **7 Reiter** in folgender Reihenfolge von links nach rechts:
            1. `"General"` *(Allgemein)*
            2. `"Meetings"` *(Meetings)*
            3. `"Plans"` *(Pläne)*
            4. `"Integrations"` *(Integrationen)*
            5. `"Notifications"` *(Benachrichtigungen)*
            6. `"Templates"` *(Vorlagen)*
            7. `"Security"` *(Sicherheit)* [V20].
    3.  **Inhalt unter „General“ (Allgemein):**
        *   Sprachauswahl `"Transcript Language"` / `"Language"`: Dropdown-Menü mit den Optionen `"English (US)"`, `"English (UK)"`, `"Spanish"`, `"French"` [V2, V21, V28].
        *   Vokabular-Verwaltung `"Manage Vocabulary"`: Eingabefeld zum Hinterlegen von Eigennamen, Fachbegriffen und Abkürzungen zur Verbesserung der Erkennung [V2, V21].
    4.  **Inhalt unter „Meetings“ (Meetings) / „Otter Notetaker“:**
        *   Umschalter: `"Auto-join all meetings"` *(Allen Meetings automatisch beitreten)* [V10, V20].
        *   Sicherheits-Schieberegler: `"Send pre-recording email"` *(E-Mail vor der Aufzeichnung senden)* [V21].
    5.  **Inhalt unter „Apps“ (Anwendungen) / „Integrations“:**
        *   Kachelliste verknüpfbarer Drittanbieter-Tools mit den Schaltflächen `"Add"` / `"Connect"` oder `"Disconnect"`: Slack, Salesforce, HubSpot, Zoom, Dropbox, Google, Microsoft [V1, V10, V21, V28, V30].
    6.  **Sicherheitsoptionen am unteren Rand:**
        *   Kippschalter: `"App lock"` *(App-Sperre via Face ID oder Geräte-Passcode)* [V37, V45].
        *   Roter Button: `"Delete account"` *(Konto löschen)* [V21].
*   **Knöpfe und Gesten:**
    *   Tippen auf das Dropdown-Menü `"Language"` öffnet die Liste aller 31 unterstützten Weltsprachen [V12, V27].
    *   Kippen des Schalters `"Auto speaker labeling"` aktiviert die automatische Sprechertrennung nach dem Upload [V37].
*   **Weg dorthin:** 2 Tipps ab Startseite (Tipp auf Profil-Icon oben links $\rightarrow$ Tipp auf `"Account Settings"` / `"Preferences"` [V2, V10, V20, V21, V28, V30, V37]).
*   **Unterschiede der Apps:**
    *   *Otter.ai (Marktführer Nr. 1):* Fokussiert die detailreiche Konfiguration des automatischen Kalender-Bots (`"OtterPilot"`) und dessen API-Freigaben [V20, V21].
    *   *Plaud Note/Pro (Nr. 2):* Zeigt im Profil eine Nutzungsstatistik mit drei großen Kacheln: `"Days"` (z. B. 40), `"Recordings"` (z. B. 137), `"Hours"` (z. B. 41.3 h) [V37]. Bietet zudem die Unterseite `"My PLAUD NOTE"` zur Verwaltung der Hardware (Akkustand in %, Speicherplatz von 64 GB, Firmware-Update, Mikrofon-Verstärkung in dB) [V15, V39, V40].
    *   *Whisper Notes:* Extrem detaillierte lokale Optionen: Schalter `"Bei Anmeldung starten"`, Schalter `"Dock-Symbol ausblenden"`, Schalter `"Automatisch in Zwischenablage kopieren"` und Speicherbereinigung (`"Alle Nachrichten automatisch löschen älter als eine Woche bis ein Jahr"`) [V5, V12].
*   **Belege:** Video 1 (01:47), Video 2 (04:29), Video 3 (06:51), Video 5 (02:52), Video 10 (03:19), Video 12 (00:10), Video 15 (09:16), Video 20 (00:14), Video 21 (03:31), Video 28 (02:47), Video 30 (07:49), Video 35 (03:54), Video 37 (09:15), Video 39 (01:31), Video 40 (00:03).

---

### B8: Bezahlseite & Tarife

*   **Zweck:** Upgrade des kostenlosen Kontos auf ein kostenpflichtiges Abonnement, Zukauf von Transkriptionsminuten und Übersicht der jeweiligen Tarifgrenzen.
*   **Inhalt von oben nach unten:**
    1.  **Abrechnungs-Umschalter (Toggle-Button oben):**
        *   Kippschalter: `"Monthly"` *(Monatlich)* vs. `"Annual"` / `"Yearly"` *(Jährlich - spart bis zu 51%)* [V1, V2, V10, V19, V20, V28, V30, V35].
    2.  **Tarif-Tabelle (Spaltenweise Gegenüberstellung der Tarife):**
        *   **Basic (Free / Kostenlos) - Spalte:**
            *   Preis: `"$0"` / `"Free"` [V1, V19, V20, V28, V30].
            *   Grenzen: `"300 monthly transcription minutes"` *(300 Minuten pro Monat)*, `"30 minutes per conversation"` *(maximal 30 Minuten pro Gespräch)* und `"3 audio or video files lifetime per user"` *(maximal 3 Datei-Importe insgesamt über die gesamte Lebensdauer des Kontos)* [V1, V2, V10, V19, V20, V21, V22, V28, V30, V35, V36].
        *   **Pro - Spalte:**
            *   Preis: `"$8.33 /user/month"` (bei jährlicher Abrechnung) [V1, V2, V10, V19, V20, V28, V30, V35] bzw. `"$16.99 /user/month"` (bei monatlicher Abrechnung) [V9, V19, V20, V28, V30, V35].
            *   Grenzen: `"1200 monthly transcription minutes"` *(1200 Minuten pro Monat)*, `"90 minutes per conversation"` *(maximal 90 Minuten pro Gespräch)*, `"10 imports of audio/video files per month"` *(10 Imports pro Monat)* [V1, V2, V19, V20, V28, V30, V35].
        *   **Business - Spalte:**
            *   Preis: `"$20.00 /user/month"` (bei jährlicher Abrechnung) [V1, V2, V10, V19, V20, V28, V30, V35] bzw. `"$30.00 /user/month"` (bei monatlicher Abrechnung) [V9, V19, V20, V28, V30, V35].
            *   Grenzen: `"6000 monthly transcription minutes"` *(6000 Minuten pro Monat)*, `"4 hours per conversation"` *(maximal 4 Stunden pro Gespräch)*, unbegrenzter Datei-Import [V1, V2, V19, V20, V28, V30].
        *   **Enterprise - Spalte:**
            *   Preis: Keine Angabe, Button `"Schedule a Demo"` *(Demo vereinbaren)* [V1, V2, V19, V20, V28, V30].
    3.  **Hinweis zu Bildungsrabatten (unten platziert):**
        *   Link: `"Student & Teacher Discount"` *(Rabatt für Studierende und Lehrkräfte)* [V20, V28].
    4.  **Kreditkarten-Eingabemaske (im Checkout-Fenster):**
        *   Felder: Kartennummer, Ablaufdatum, CVC, Postleitzahl [V10, V35].
        *   Bestätigungstext: `"Subscription renews on May 1, 2024"` [V10].
*   **Knöpfe und Gesten:**
    *   Tipp auf den Toggle `"Annual"` rechnet die Preise in der Tabelle sofort auf die vergünstigten Monatsraten bei jährlicher Abbuchung um.
    *   Tipp auf `"Try Pro for Free"` / `"Start 7-day free trial"` unter der Business-Spalte öffnet das Checkout-Formular für die kostenlose Testphase [V9, V20, V30].
*   **Weg dorthin:** 1 Tipp ab Startseite (Tipp auf den permanent sichtbaren lila Link `"Get Otter Pro"` / `"Try Pro for Free"` unten links [V1, V10, V20, V28, V30, V35, V36]).
*   **Unterschiede der Apps:**
    *   *Otter.ai (Marktführer Nr. 1):* Lockt mit 7 Tagen kostenloser Testphase des Business-Tarifs, erfordert dafür jedoch zwingend Kreditkartendaten und die Buchung von mindestens 2 Lizenzen [V9, V30].
    *   *Plaud Note/Pro (Nr. 2):* Bietet neben dem Pro-Abo ($12.99 monatlich / $79.00 jährlich) und dem Unlimited-Abo ($29.90 monatlich / $239.99 jährlich) [V15, V42, V45] auch **Einmalzahlungen für Minuten-Pakete** ohne Abonnement an: 120 Minuten (£2.99), 600 Minuten (£12.99), 3000 Minuten (£59.99), 6000 Minuten (£99.99) – diese Minuten sind sofort verfügbar und für 2 Jahre gültig [V37].
    *   *Apple Sprachmemos:* Komplett kostenlos. Keine Bezahlseite, keine Abonnements, keine künstlichen Limits [V6, V14].
*   **Belege:** Video 1 (08:04), Video 2 (07:36), Video 3 (06:56), Video 4 (09:39), Video 9 (01:28), Video 10 (01:07), Video 15 (12:12), Video 16 (01:13), Video 18 (00:41), Video 19 (01:29), Video 20 (01:58), Video 21 (11:34), Video 22 (05:58), Video 24 (04:21), Video 28 (11:12), Video 30 (08:04), Video 34 (04:23), Video 35 (05:48), Video 36 (01:15), Video 37 (23:00), Video 42 (03:25), Video 45 (05:54).

---

## Wege (Bildschirm-Folgen)

Die folgenden Klickpfade beschreiben die wichtigsten Anwendungsfälle Schritt für Schritt, basierend auf den realen Bedienungen in den Videos.

### Weg 1: Onboarding und Bedarfsanalyse (Otter.ai)
*   **Ziel:** Erstmalige Einrichtung des Kontos, Beantwortung des Fragebogens und Erreichen des Dashboards.
*   **Pfad:** App-Start (B1) $\rightarrow$ Tipp auf `"Continue with Google"` (B1) $\rightarrow$ Bestätigung der Google-Berechtigung (B1) $\rightarrow$ Auswahl der Abteilung `"Sales"` (B1) $\rightarrow$ Auswahl der Rolle `"Manager"` (B1) $\rightarrow$ Tipp auf `"Done"` (B1) $\rightarrow$ Dashboard geladen (B2).
*   **Zahl der Tipps:** 6 Tipps.
*   **Belege:** Video 10 (01:07-02:44), Video 30 (00:51-01:35).

---

### Weg 2: Manuelle Live-Aufnahme starten, stoppen und Mitschrift öffnen (Otter.ai Web)
*   **Ziel:** Schnelles Festhalten eines Vor-Ort-Gesprächs direkt über das Computermikrofon.
*   **Pfad:** Dashboard (B2) $\rightarrow$ Klick auf blauen Button `"Record"` oben rechts (B2) $\rightarrow$ Browser-Mikrofon-Berechtigung mit `"Allow"` bestätigen (B3) $\rightarrow$ Infobox `"You get 30 minutes..."` über das `"x"` schließen (B3) $\rightarrow$ Aufnahme läuft live (B3) $\rightarrow$ Klick auf rote quadratische Schaltfläche `"Stop"` (B3) $\rightarrow$ Klick auf die verarbeitete Aufnahme `"Note"` im chronologischen Verlauf auf dem Dashboard (B2) $\rightarrow$ Detailansicht öffnet sich im Reiter `"Summary"` (B4).
*   **Zahl der Tipps:** 6 Tipps.
*   **Belege:** Video 10 (04:15-04:50), Video 28 (03:07-08:24), Video 30 (04:36-05:36), Video 35 (02:59-03:28).

---

### Weg 3: Virtuellen Meeting-Bot beitreten lassen und aufzeichnen (Otter.ai Web via Google Meet)
*   **Ziel:** Automatische Mitschrift einer Online-Konferenz durch manuelle Übergabe der URL.
*   **Pfad:** Dashboard (B2) $\rightarrow$ Einfügen der Google-Meet-URL in das Feld `"Paste meeting URL to record"` in der rechten Spalte (B2) $\rightarrow$ Klick auf `"Record"` (B2) $\rightarrow$ Im Google-Meet-Konferenzfenster auf `"Admit"` klicken, um den Bot `"Benutzer's Notetaker"` zuzulassen (B3) $\rightarrow$ Bot transkribiert live im Konferenz-Hintergrund (B3) $\rightarrow$ Klick auf `"Stop Notetaker"` im Otter-Webfenster (B3) $\rightarrow$ Bestätigung im Popup `"Yes, turn it off"` (B3) $\rightarrow$ Klick auf die fertige Besprechungskarte im Feed (B2) $\rightarrow$ Detailansicht öffnet sich (B4).
*   **Zahl der Tipps:** 7 Tipps.
*   **Belege:** Video 21 (04:43-05:41), Video 28 (03:20-08:24).

---

### Weg 4: Externe Audiodatei hochladen und KI-Zusammenfassung generieren (Plaud Note iOS)
*   **Ziel:** Nachträgliche Transkription einer vorab aufgenommenen Audiodatei.
*   **Pfad:** Dashboard (B2) $\rightarrow$ Tipp auf den Button `"Import"` / `"+"` (B2) $\rightarrow$ Auswahl der Audiodatei über die iOS-Dateiauswahl (B2) $\rightarrow$ Synchronisation startet über den Fortschrittsbalken `"Fast Transfer"` (B2) $\rightarrow$ Tipp auf die importierte Datei in der Liste (B2) $\rightarrow$ Tipp auf den blauen Button `"+ Generate"` am unteren Rand (B4) $\rightarrow$ Auswahl `"Auto generation"` und Klick auf `"Generate now"` (B4) $\rightarrow$ Detailansicht mit Summary und Mind-map wird geladen (B4).
*   **Zahl der Tipps:** 7 Tipps.
*   **Belege:** Video 12 (00:14-00:16), Video 15 (05:34-10:49), Video 37 (10:13-12:24), Video 44 (02:13-07:23).

---

### Weg 5: Audio-Trimmen und Rauschunterdrückung anwenden (Apple Sprachmemos)
*   **Ziel:** Kürzen einer Audioaufnahme und Verbesserung der Verständlichkeit ohne KI-Einsatz.
*   **Pfad:** Dashboard (B2) $\rightarrow$ Tipp auf eine Mitschrift in der Liste (B2) $\rightarrow$ Tipp auf das Schieberegler-Symbol `"Options"` unten links (B4) $\rightarrow$ Schalter `"Enhance Recording"` aktivieren (B4) $\rightarrow$ Tipp auf das gelbe Scheren-Symbol `"Trim"` oben rechts (B4) $\rightarrow$ Verschieben der gelben Ränder auf der Wellenform (B4) $\rightarrow$ Tipp auf `"Trim"` und anschließend auf `"Save"` (B4).
*   **Zahl der Tipps/Gesten:** 7 Aktionen.
*   **Belege:** Video 6 (03:06-03:19, 05:03-05:38).

---

### Weg 6: KI-Chatbot befragen und fertige E-Mail kopieren (Otter.ai Web)
*   **Ziel:** Schnelles Formulieren einer professionellen Follow-up-E-Mail auf Basis des Transkripts.
*   **Pfad:** Detailansicht der geöffneten Mitschrift (B4) $\rightarrow$ Klick auf den rechten Seitenreiter `"Otter Chat"` / `"AI Chat"` (B4) $\rightarrow$ Fokus in das Textfeld `"Ask Otter..."` setzen (B5) $\rightarrow$ Eingabe des Befehls: `"Write a thank you email to Michelle"` (B5) $\rightarrow$ Klick auf das Senden-Symbol (B5) $\rightarrow$ KI generiert den Entwurf im Chatfenster (B5) $\rightarrow$ Bewegen des Mauszeigers über die Nachricht und Klick auf das Doppelblatt-Icon `"Copy"` (B5) $\rightarrow$ Toast-Bestätigung `"Message copied to clipboard"` erscheint (B5).
*   **Zahl der Tipps:** 7 Tipps/Interaktionen (exklusive Texteingabe).
*   **Belege:** Video 25 (00:07-01:39).

---

### Weg 7: Farbigen Themen-Ordner anlegen und Datei einsortieren (Plaud Note iOS)
*   **Ziel:** Strukturierung des Mitschriften-Verlaufs über angepasste Ordner.
*   **Pfad:** Dashboard (B2) $\rightarrow$ Tipp auf die drei Punkte `"..."` neben einer Aufnahme in der Liste (B2) $\rightarrow$ Tipp auf `"Move to folder"` im Kontextmenü (B6) $\rightarrow$ Tipp auf das `"+"`-Symbol oben rechts in der Ordnerliste (B6) $\rightarrow$ Eingabe des Ordnernamens (B6) $\rightarrow$ Auswahl einer Farbe aus den 8 Kreisen (B6) $\rightarrow$ Auswahl eines Icons aus den 48 Symbolen (B6) $\rightarrow$ Tipp auf `"Done"` (B6) $\rightarrow$ Datei ist im neu erstellten Ordner abgelegt (B2).
*   **Zahl der Tipps:** 8 Tipps (exklusive Texteingabe).
*   **Belege:** Video 37 (02:15-02:36).

---

### Weg 8: Globaler Archiv-Scan nach gesprochenen Schlüsselmomenten (Plaud Note iOS)
*   **Ziel:** Aufspüren einer Aussage über alle jemals getätigten Aufzeichnungen hinweg.
*   **Pfad:** Dashboard (B2) $\rightarrow$ Tipp auf das Lupe-Symbol `"Search"` oben rechts (B2) $\rightarrow$ Freitext-Eingabe der Frage in der Leiste `"Ask Plaud anything"` (z. B. `"Wann war ich im Laden?"`) (B5) $\rightarrow$ System sucht mit der Live-Anzeige `"Scanning all files..."` im Archiv (B5) $\rightarrow$ KI-Antwort mit exakter Datums- und Inhaltsangabe wird ausgegeben (B5).
*   **Zahl der Tipps:** 3 Tipps (exklusive Texteingabe).
*   **Belege:** Video 37 (20:25-20:54).

---

## Widersprüche

Bei der Analyse der Videoaufzeichnungen wurden folgende inhaltliche und visuelle Widersprüche zwischen den verschiedenen Ständen der App-Versionen identifiziert:

1.  **Otter.ai - Freiminuten-Kontingent im Basic-Tarif (Volumen-Konflikt):**
    *   *Soll-Stand 2025/2026 (Videos 1, 2, 3, 14, 18, 19, 20, 21, 22, 28, 30, 35, 36):* Die Benutzeroberfläche zeigt in der Statusleiste unten links ausnahmslos ein monatliches Limit von **300 Minuten** an (`"0 of 300 monthly minutes used"` / `"300 mins left"`).
    *   *Abweichung (Video 33, Zeitmarke 00:21):* Der Sprecher erklärt mündlich, dass der kostenlose Tarif ein Kontingent von **600 Minuten** pro Monat beinhaltet. 
    *   *Auflösung:* Da die Videos aus dem Zeitraum 2025/2026 (z. B. Video 19, 20, 28) einheitlich 300 Minuten im Interface ausweisen, gilt das 300-Minuten-Limit als aktueller Soll-Stand; die Angabe von 600 Minuten aus Video 33 ist veraltet.
2.  **Otter.ai - Dauer der Business-Testphase (Zeit-Konflikt):**
    *   *Variante A (7 Tage):* Die Registrierungsseiten in Video 1 (00:54), Video 9 (03:24) und Video 10 (01:07) bewerben eine Testphase von **7 Tagen** (`"Business Trial - Free for 7 Days"`).
    *   *Variante B (14 Tage):* Die Weboberfläche in Video 17 (00:00) zeigt unten links den Status `"Business Trial 14 days left"`. Video 21 (02:05) zeigt den Button `"Try it free for 14 days"`.
    *   *Variante C (29 Tage):* Das Weboberflächen-Banner in Video 4 (04:41) zeigt `"Your Business trial expires in 29 days"`.
    *   *Auflösung:* Es liegt ein offensichtlicher Widerspruch in der Standarddauer der Testphase vor. Diese variiert in den Live-Oberflächen der Videos zwischen 7, 14 und 29 Tagen.
3.  **Plaud Note - Starter-Plan Freiminuten (Volumen-Konflikt):**
    *   *Variante A (300 Minuten):* Video 15 (09:51) und Video 37 (12:35) zeigen im Profil den `"Starter Plan"` mit einem Freikontingent von **300 Minuten pro Monat** (`"300 mins left"`).
    *   *Variante B (1000 Minuten):* Video 39 (01:31) zeigt in der Profilansicht des Starter-Plans ein Kontingent von **1000 Minuten** (`"1000mins"` / `"7mins left (1000mins in total)"`).
    *   *Auflösung:* Da Video 37 explizit auf den Stand von Februar 2026 datiert ist, gilt das Limit von 300 Freiminuten pro Monat als aktuelle Fassung; die 1000 Minuten aus Video 39 sind veraltet oder entsprechen einer Sonderaktion.
4.  **Plaud Note - Monatspreis des Pro-Abonnements (Preis-Konflikt):**
    *   *Variante A ($17.99):* Video 15 (12:23) zeigt einen Monatspreis von **$17.99** pro Monat bei monatlicher Abrechnung.
    *   *Variante B ($12.99 / $12.90):* Video 45 (05:59) zeigt **$12.99** pro Monat bei monatlicher Abrechnung. Video 42 (03:25) zeigt **$12.90** bei monatlicher Abrechnung.
    *   *Auflösung:* Es liegt ein Widerspruch bei den In-App-Preisen für das monatliche Pro-Abonnement vor ($17.99 vs. $12.99 / $12.90). Gemäß der neueren Fassung (Video 15 ist auf Juni 2025 datiert, Video 45 zeigt den Stand von Juli 2024) hat Plaud die Preise für die monatliche Option im Verlauf auf $17.99 angehoben.

---

## Lücken

Die Auswertung der 44 Video-Mitschriften offenbart, dass bestimmte Bildschirme, Menüpunkte und Systemabläufe in keinem der Videos vollständig oder im Detail gezeigt wurden. Für die Implementierung unserer eigenen App müssen diese Lücken durch logische Design-Entscheidungen gefüllt werden:

1.  **Otter.ai - Das detaillierte Export-Format-Auswahlmenü (Dateisystem-Lücke):**
    *   *Beschreibung:* In den Videos 1 (02:18), 10 (04:59), 35 (05:21) und 36 (06:22) klicken die Nutzer zwar in der Listenansicht oder im Drei-Punkte-Menü auf `"Export"`. Jedoch bricht das Video an dieser Stelle ab oder zeigt kein Untermenü mit den konkreten Dateiendungen (wie z. B. .docx, .pdf, .txt, .srt) zur Auswahl an. Die genaue visuelle Gestaltung des Export-Wechsels (Dropdown vs. Checkboxen) bleibt unsichtbar. 
    *   *Einzige Ausnahme:* Video 21 (07:37) zeigt das Export-Menü, allerdings nur in der Desktop-Web-App, nicht in der mobilen iOS/Android-App.
2.  **Plaud Note/Pro - Passwort-Änderungsmaske (Sicherheits-Lücke):**
    *   *Beschreibung:* In Video 39 (03:42) navigiert die Anleitung zwar in den Einstellungen über den Pfad `"Me"` $\rightarrow$ `"Account & Profile"` $\rightarrow$ `"Change password"`. Der tatsächliche Eingabebildschirm (mit den Feldern für Altes Passwort, Neues Passwort und Passwort-Bestätigung) wird jedoch übersprungen und nicht im Video gezeigt.
3.  **Whisper Notes - Bezahl- und Checkout-Bildschirm (Monetarisierungs-Lücke):**
    *   *Beschreibung:* Im Audio-Kommentar von Video 5 (04:38) wird zwar verbal erwähnt, dass es sich um eine sensationelle, einmalige Zahlung ohne Folgeabonnements handelt. Die App-Oberfläche zeigt jedoch in den Videos 5 und 12 an keiner Stelle die eigentliche Bezahlseite, den In-App-Kauf-Dialog oder ein Kreditkarten-Formular.
4.  **Apple Sprachmemos - Einwilligungserklärung (Rechts-Lücke):**
    *   *Beschreibung:* Da es sich bei Apple Sprachmemos um eine native, komplett gebührenfreie iOS-System-App handelt, existieren weder Registrierungsmasken noch Bezahlseiten. Auch Dialoge zur Einholung der rechtlichen Einwilligung von Gesprächspartnern vor dem Start einer Aufnahme fehlen in den Videos 6, 13 und 14 vollständig.

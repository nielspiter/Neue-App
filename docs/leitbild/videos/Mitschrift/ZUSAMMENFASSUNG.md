# Leitbild aus Videos: Mitschrift

Grundlage: 45 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:34 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: Meeting- und Transkriptions-Apps

## Kurzurteil
Die untersuchten Anwendungen zeigen eine deutliche Entwicklung von rein textbasierten Transkriptionen hin zu kollaborativen, KI-gestützten Wissensdatenbanken mit integrierten Chats, automatischen Gliederungen und interaktiven To-Do-Listen. Während webbasierte Online-Assistenten wie Otter.ai durch starke Plattform-Integrationen glänzen, aber datenschutzrechtliche Bedenken und restriktive Free-Limits aufwerfen, bieten hardwaregestützte Lösungen wie Plaud eine datensparende und bot-freie Offline-Aufzeichnung. Für das Leitbild unserer App gilt es, diese Ansätze zu vereinen, indem wir den Fokus auf absolute Privatsphäre, flexible Bearbeitungswerkzeuge und eine intuitive, barrierefreie Nutzerführung legen.

---

## Menüleiste

Die Menü- und Navigationsstrukturen unterscheiden sich stark nach Anbieter, Betriebssystem und Plattform:

| Position / Plattform | Name original | Name deutsch | Inhalt / Funktion | Quelle (Video-Nr.) |
| :--- | :--- | :--- | :--- | :--- |
| **Seitenleiste links** (Otter Web-App) | `Home`, `Otter AI Chat`, `My Conversations`, `All Conversations`, `Apps`, `Channels`, `DIRECT MESSAGES`, `FOLDERS` | Startseite, Otter-KI-Chat, Meine Gespräche, Alle Gespräche, Anwendungen, Kanäle, Direktnachrichten, Ordner | Globale Navigation im Web-Dashboard. Am unteren Ende befindet sich die Kontingent-Anzeige (`Basic Free`) mit Upgrade-Button. | Video 1 (01:36), Video 2 (01:25), Video 10 (02:44), Video 17 (00:00), Video 28 (01:25), Video 30 (01:35) |
| **Untere Menüleiste** (Otter Mobile iOS/Android) | `Home`, `# Channels`, `Record` (Mikrofon-Button), `AI Chat`, `Account` | Startseite, Kanäle, Aufnahme, KI-Chat, Konto/Profil | Hauptnavigation auf mobilen Endgeräten. Der blaue, kreisrunde Aufnahme-Knopf ist mittig platziert und optisch hervorgehoben. | Video 3 (00:00), Video 7 (00:32), Video 18 (00:48) |
| **Obere Reiter** (Otter Home-Untermenü) | `Conversations`, `Calendar`, `Action Items` | Unterhaltungen, Kalender, Aufgaben/Aktionspunkte | Filterung der Startseiten-Inhalte nach Gesprächen, verknüpften Kalenderdaten oder generierten To-Dos. | Video 3 (00:00), Video 7 (00:47), Video 18 (00:48), Video 26 (00:43) |
| **Obere Reiter** (Mitschrift-Detailansicht) | `Summary`, `Transcript` (bzw. `Transcription`) | Zusammenfassung, Abschrift | Umschalten in einer geöffneten Notiz zwischen der KI-generierten Auswertung und dem vollständigen Text. | Video 1 (05:30), Video 2 (02:20), Video 14 (02:42), Video 26 (00:08), Video 28 (08:24), Video 32 (00:42) |
| **Seitenleiste links** (Plaud Web-App) | `All Files`, `Recents`, `Folder`, `Trash` | Alle Dateien, Zuletzt verwendet, Ordner, Papierkorb | Dateiverwaltung und Ordnerstrukturen im Desktop-Browser. | Video 46 (01:15) |
| **Untere Menüleiste** (Plaud Mobile App) | `Files` (Ordner-Icon), `+` (Record-Icon), `Me` (Profil-Icon) | Dateien, Aufnahme, Mein Profil | Hauptnavigation der Plaud-App zur Dateiverwaltung, manuellen Aufnahme und Profilverwaltung. | Video 15 (05:34), Video 38 (00:38), Video 45 (02:11) |
| **Obere Reiter** (Plaud Detailansicht) | `Overview`, `Transcript`, `Summary`, `Mind map` (bzw. `Sources`, `Notes`) | Übersicht, Abschrift, Zusammenfassung, Mindmap (bzw. Quellen, Notizen) | Detaillierte Unterteilung einer geöffneten Aufnahme in Rohdaten (Abschrift/Quellen) und strukturierte KI-Ergebnisse (Zusammenfassung/Mindmap). | Video 15 (07:00), Video 37 (01:10), Video 39 (01:41), Video 43 (00:52), Video 46 (01:05) |
| **Seitenleiste links** (Whisper Notes Mac-App) | `Start` (`⚡️ Schnell`, `🎙️ Aufnahmen`, `📥 Importiert`), `📖 Wörterbuch`, `⌨️ Kurzbefehle`, `⚙️ Einstellungen` | Start (Schnell, Aufnahmen, Importiert), Wörterbuch, Kurzbefehle, Einstellungen | Strukturierung der Offline-Transkriptions-App für Desktop. | Video 5 (01:17) |
| **Untere Steuerungsleiste** (Apple Sprachmemos im Bearbeitungsmodus) | `REPLACE`, Aufnahme-Knopf, `Trim`, `Delete`, `Done` | Ersetzen, Aufnahme, Trimmen, Löschen, Fertig | Werkzeugleiste zur Audiobearbeitung und Wellenform-Manipulation. | Video 14 (01:11) |

---

## Startseite

Die Startseiten weisen je nach Fokus (Web-Assistent, Offline-App oder Hardware-Begleiter) deutliche strukturelle Unterschiede auf:

### 1. Web-Assistenten (Beispiel: Otter.ai Web-Dashboard)
Der Bildschirm ist dreispaltig aufgebaut (Video 21, 22, 28, 30, 35):
*   **Obere Kopfzeile:** Beinhaltet das Firmenlogo, ein globales Suchfeld (`Search` / `Ask or search`), Schaltflächen für Kamera/Video-Integration, den Datei-Import (`Import`), einen blauen, prominenten Button für manuelle Aufnahmen (`Record`) und das Profilbild des Nutzers mit einer Benachrichtigungsglocke.
*   **Hauptbereich (Mitte links):**
    *   **Einstiegs-Checkliste („Getting Started“):** Interaktiver Kasten mit Fortschrittsbalken zur Einrichtung (z. B. Kalender verbinden, erste Testdatei transkribieren/abspielen).
    *   **Aktivitäts-Feed:** Eine chronologisch nach Datum gruppierte Liste (z. B. „Yesterday, Feb 15“, „Today, Feb 16“) mit Kacheln vergangener Aufzeichnungen. Jede Kachel enthält den Titel, das Vorschaubild von im Meeting geteilten Screenshots, die Uhrzeit, die Dauer und eine kurze Textzusammenfassung.
    *   **KI-Eingabefeld (unten fixiert):** Ein lila umrahmter Texteingabebereich („Ask Otter anything about your conversations...“) zur sprach- und dokumentenübergreifenden Abfrage der KI-Wissensdatenbank.
*   **Rechte Seitenleiste (Kalender-Widget):**
    *   Besteht aus den drei Reitern `Meetings`, `Calendar` und `Action Items`.
    *   Zeigt eine Monatsübersicht des Kalenders (z. B. „Nov 2024“) mit geplanten Terminen. Enthält Buttons zur Direktverknüpfung von Google- oder Outlook-Kalendern sowie ein Eingabefeld, um Online-Meeting-Links (Zoom, Teams, Google Meet) direkt einzufügen, damit der Aufzeichnungs-Bot („OtterPilot“) beitreten kann.

### 2. Hardware-gestützte Apps (Beispiel: Plaud Mobile App)
Die Benutzeroberfläche ist minimalistisch und funktional aufgebaut (Video 15, 37, 38, 45, 46):
*   **Kopfzeile:** Oben links befindet sich ein Dropdown-Pfeil neben dem Text „All files“ (inklusive der Anzahl in Klammern, z. B. „All Files (48)“), der ein Filter- und Sortier-Menü öffnet. Rechts daneben liegen Symbole für die globale KI-Suche („Search or Ask Plaud“) und das Profil-Icon (Silhouette für Einstellungen).
*   **Hauptbereich:** Eine chronologisch absteigende Liste der importierten Sprachaufnahmen. Jede Zeile zeigt das Erstellungsdatum, die Uhrzeit, das Dateiformat (z. B. MP3), die Dateigröße, die Aufnahmedauer und zugewiesene farbige Ordner-Labels.
*   **Fußbereich:** Am unteren Rand befindet sich eine Statusanzeige zur Synchronisation vom Hardware-Gerät über Bluetooth/WLAN-Wettlauf („Fast Transfer“), visualisiert durch einen blauen Ladebalken (z. B. „1 File / 50%“). Darunter liegt die dreiteilige Haupt-Menüleiste.

### 3. Einfache Offline-Apps (Beispiel: Apple Sprachmemos / Whisper Notes)
Die Hierarchie ist extrem flach gehalten (Video 6, 12, 13):
*   **Kopfzeile:** Suchleiste („Suchen“ / „Say 'Record Voice Memo'“) mit integrierter Sprachsteuerung. Oben links ein Zurück-Pfeil zur Ordnerübersicht, oben rechts ein Bearbeiten-Symbol.
*   **Hauptbereich:** Eine schlichte, vertikal scrollbare Liste bisheriger Aufnahmen mit Titel (standardmäßig benannt nach der Straße des Aufnahmeorts), Aufnahmedatum und Dauer. Ein kleines Sprechblasen-Symbol in der Zeile signalisiert, ob eine Transkription vorliegt.
*   **Unterer Rand:** Zentraler, großer roter Aufnahme-Button (Kreis-Symbol) zum direkten Starten ohne Umwege.

---

## Kernabläufe

### 1. Live-Aufnahme in einer Mobile-App (Beispiel: Otter iOS/Android)
*(Ablauf aufgezeigt in Video 3, 7 und 18)*
1.  **Aufnahme starten (Tipp 1):** Tippen auf den großen blauen Mikrofon-Knopf in der Mitte der unteren Navigationsleiste.
2.  **Berechtigung erteilen (Tipp 2):** Bestätigen des iOS/Android-Systemdialogs zum Mikrofon-Zugriff („Zulassen“).
3.  **Hinweis schließen (Tipp 3):** Schließen des lila Pop-up-Banners, das auf die 30-Minuten-Freigrenze pro Gespräch hinweist. Die Live-Transkription startet sofort im Hintergrund; gesprochener Text wird in Echtzeit Wort für Wort unter dem Label `Speaker 1` angezeigt.
4.  **Pause (Optional - Tipp 4):** Tippen auf den Pause-Button (zwei vertikale Striche) unten links, um die Aufnahme temporär zu unterbrechen.
5.  **Aufnahme beenden (Tipp 5):** Tippen auf den roten, quadratischen Stopp-Knopf. Eine Toast-Meldung („Recording saved in My Conversations“) bestätigt das Sichern.
6.  **Ergebnis öffnen (Tipp 6):** Tippen auf die Registerkarte `Conversations` auf der Startseite und Auswählen der neu erstellten Notiz.
*   **Gesamtzahl der Interaktionen:** ca. 5 bis 6 Tipps/Gesten.

### 2. Hardware-synchronisierter Ablauf (Beispiel: Plaud Note / Note Pro)
*(Ablauf aufgezeigt in Video 15, 37, 39, 44 und 45)*
1.  **Hardware-Start (1 physischer Druck):** Physische Taste am Diktiergerät für 1 Sekunde gedrückt halten. Das Gerät vibriert einmal kurz und eine rote LED leuchtet auf (Aufnahme läuft lokal offline auf dem Gerät).
2.  **Highlight setzen (Optional - 1 physischer Druck):** Während des Gesprächs kurz die Taste drücken, um an der aktuellen Zeitmarke ein visuelles Lesezeichen für die KI-Auswertung zu setzen.
3.  **Hardware-Stopp (1 physischer Druck):** Taste für 2 Sekunden gedrückt halten. Das Gerät vibriert zweimal, die LED erlischt und die Datei wird auf dem 64-GB-Speicher gesichert.
4.  **App-Synchronisation (Tipp 1):** PLAUD App auf dem Smartphone öffnen (die Bluetooth/WLAN-Verbindung startet automatisch).
5.  **Daten übertragen (Tipp 2):** Auf den blauen Button `Fast Transfer` in der App tippen und die Systemabfrage zum Beitritt in das WLAN-Netzwerk des Geräts mit „Verbinden“ bestätigen.
6.  **Datei öffnen (Tipp 3):** Auf die frisch übertragene Audiodatei in der Liste tippen.
7.  **KI-Analyse starten (Tipp 4):** Auf die Schaltfläche `+ Generate` am unteren Bildschirmrand tippen.
8.  **Optionen wählen (Tipp 5):** Im Popup-Fenster das gewünschte Gliederungs-Template (z. B. „Meeting Note“, „Lecture“), die Aufnahmesprache und das KI-Modell (z. B. GPT-4o) festlegen und auf `Generate now` tippen. Nach einer Ladeanimation erscheint das fertige Protokoll.
*   **Gesamtzahl der Interaktionen:** 3 physische Aktionen am Gerät, ca. 5 manuelle Tipps in der App.

### 3. Systemweites Diktieren am PC (Beispiel: Whisper Notes Mac-App)
*(Ablauf aufgezeigt in Video 5)*
1.  **Diktat starten (1 Aktion):** `Fn`-Taste auf der physischen Tastatur drücken und gedrückt halten. Es erscheint ein kleines Overlay-Fenster „Aufnahme...“ mit Wellenanimation am unteren Bildschirmrand über allen geöffneten Programmen.
2.  **Einsprechen (0 Aktionen):** Text frei in das Mikrofon sprechen. Eine Live-Abschrift während des Sprechens erfolgt *nicht*.
3.  **Diktat beenden (1 Aktion):** `Fn`-Taste loslassen. Das Overlay wechselt zu „Transkribieren...“ und anschließend zu „Fertig“. Der fertige Text wird nach ca. 2 Sekunden Verzögerung automatisch an der aktuellen Cursor-Position im aktiven Texteditor eingefügt.
*   **Gesamtzahl der Interaktionen:** 2 Tastatur-Aktionen (Taste drücken + loslassen).

---

## Weitere Bildschirme

### 1. Detail- und Abschrift-Bildschirm
*   **Sprecher-Erkennung:**
    *   *Otter.ai:* Teilt Textabschnitte automatisch verschiedenen Sprechern zu (`Speaker 1`, `Speaker 2`). Im `Summary`-Reiter wird die Sprecherverteilung prozentual aufgelistet (z. B. „Lisa (79%), Charlie (21%)“). Ein Klick auf das Sprechersymbol öffnet das Pop-up `Suggested Speakers`, um Namen zuzuordnen. Diese Benennung wird rückwirkend auf die gesamte Audio-Stimme im Dokument angewendet (Video 20, 33).
    *   *Plaud:* Erkennt Sprecher und weist Standard-Labels zu (`Speaker 1`). Sprechernamen lassen sich manuell umbenennen; Checkboxen erlauben es, den neuen Namen nur auf das aktuelle Segment oder auf alle Abschnitte dieses Sprechers anzuwenden (Video 37).
    *   *Apple Sprachmemos / Whisper Notes:* Bieten **keine** Sprechertrennung. Der gesamte Text wird in einem einzigen, unstrukturierten Textblock dargestellt (Video 14).
*   **Zeitmarken:**
    *   *Otter.ai / Plaud:* Zeitstempel stehen in grauer, unaufdringlicher Schrift links vor jedem Sprecherabschnitt (z. B. „0:02“ oder „00:04:35“). Über dem Transkript bietet Plaud zudem eine strukturierte `Outline` (Gliederung) mit festen Zeitfenstern (z. B. „0:00-0:04 Welcome“, Video 38).
    *   *Whisper Notes:* Zeitstempel werden nicht im Fließtext angezeigt. Beim Kopieren aus der App existiert jedoch die Option `Copy with Timestamps`, welche die Zeiten im Zwischenablagetext ergänzt (Video 12).
    *   *Apple Sprachmemos:* Zeigt lediglich den globalen Fortschritts-Timer im Player unten an; im Abschrift-Text selbst sind keine Zeitmarken enthalten (Video 13).
*   **Wort-Markierung beim Abspielen („Karaoke-Effekt“):**
    *   *Otter.ai / Whisper Notes / Apple Sprachmemos:* Beim Abspielen des Audios wird das aktuell gesprochene Wort synchron und wortgenau farbig hervorgehoben (Blau bei Otter, Rot bei Whisper Notes V5, Grün bei Whisper Notes V12, Hellweiß mit abgedunkeltem Resttext bei Apple Sprachmemos V13). Bei Apple Sprachmemos signalisiert ein kleines Sprechblasen-Icon in der Liste, ob ein Transkript abspielbar ist.
    *   *Plaud:* Bietet **keine** Einzelwort-Hervorhebung. Es wird stattdessen der gesamte, aktive Textblock visuell markiert. Ein Button `Jump to current playback` springt im Text automatisch zum aktuellen Abspielpunkt (Video 37).
*   **Markieren (Highlighting):**
    *   *Otter.ai:* Das Auswählen von Sätzen öffnet ein Schwebemenü mit den Optionen `Highlight` (gelbe/grüne Textmarkierung), `Comment` (Kommentar hinzufügen), `Action Item` (Aufgabenerstellung) und `Share`. Ein Filter erlaubt es, das Dokument auf „nur markierte Highlights“ zu reduzieren (Video 18, 30).
    *   *Plaud:* Markierungen können direkt während der laufenden Aufnahme durch kurzen Druck auf die Hardware-Taste oder per Tippen in der App gesetzt werden. Die gesetzten Stellen erscheinen im Reiter `Highlights` als übersichtliche Textkarten (Video 38, 46).
*   **Bearbeiten:**
    *   *Text-Editoren:* Sowohl Otter als auch Plaud bieten ein Stift-Symbol (`Edit` / `Edit Transcript`) über dem Text. Otter schaltet den Editor abschnittsweise frei, um versehentliches Löschen in anderen Bereichen zu verhindern (Video 33). Nach manuellen Textänderungen fordert ein gelbes Banner bei Otter dazu auf, die KI-Zusammenfassung an die Änderungen anzupassen (`Update the summary to match your changes`, Video 20).
    *   *Audio-Bearbeitung (Apple Sprachmemos):* Bietet hochentwickelte Werkzeuge direkt in der Wellenform. Über die Option `REPLACE` kann die Abspielposition an eine beliebige Stelle geschoben und der alte Ton mit neuer Sprache überschrieben werden. Zudem steht ein Trimm-Werkzeug mit gelben Auswahlschiebern zur Verfügung (Video 6).
    *   *Audio-Schnitt (Plaud):* Bietet die Funktion `Smart Clip`, die per KI Sprechpausen und Stille automatisch erkennt, zur Löschung markiert und anzeigt, wie viel Dateilänge dadurch eingespart wird (Video 37).

### 2. Liste, Ordner und Suche
*   **Otter.ai:** Notizen werden in einer vertikalen, chronologischen Feed-Liste auf der Startseite dargestellt. Auf der linken Seite befindet sich eine Navigation, die an Team-Kollaborations-Tools wie Slack angelehnt ist. Es lassen sich Projekt-Kanäle (`CHANNELS`) und klassische `FOLDERS` über ein `+`-Symbol anlegen. Die Suche erfolgt über ein globales Suchfeld. Zudem bietet der `Otter AI Chat` eine semantische Freitext-Suche über alle importierten Dokumente hinweg (z. B. „Wann wurde der Produkt-Launch besprochen?“, Video 1, 22).
*   **Plaud:** Die Startseite listet alle synchronisierten Audiodateien chronologisch auf. Eigene Ordner lassen sich über ein Seitenmenü anlegen, wobei der Nutzer Name, eine von 8 Ordnerfarben und eines von 48 Symbolen (Icons) frei wählen kann (Video 37).
    *   *Widerspruch & Usability-Kritik (Video 15, 10:41):* Der Tester bemängelt, dass Dateien, die einem Ordner zugewiesen wurden, in der Hauptansicht nicht automatisch eingeklappt werden, was die Liste bei vielen Aufnahmen unübersichtlich macht.
    *   *KI-Suche („Ask Plaud“):* Ein Klick auf das Lupen-Symbol öffnet eine KI-Suchmaske. Das System scannt alle Abschriften im Hintergrund („Scanning all files...“) und liefert eine konkrete, quellenbelegte Antwort basierend auf allen Aufnahmen (Video 37).
    *   *Widerspruch & Usability-Kritik (Video 37, 21:18):* Der Sprecher kritisiert, dass der globale Such-Chatverlauf sofort unwiderruflich gelöscht wird, sobald man das Suchfenster schließt.
*   **Whisper Notes:** Ordner werden in der linken Seitenleiste unter `Start` in die drei Standard-Filter `Schnell`, `Aufnahmen` und `Importiert` aufgeteilt (Video 5).
*   **Apple Sprachmemos:** Ordnerstrukturen sind über einen Zurück-Pfeil erreichbar (`All Recordings`, `Watch Recordings`, `Recently Deleted`). Dateien können per Wischgeste nach links gelöscht und im Papierkorb (`Recently Deleted`) wiederhergestellt werden (Video 6). Die Suche filtert ausschließlich nach Titeln.

### 3. Teilen und Export (Dateiformate)
*   **Otter.ai:** Bietet einen prominenten blauen Button `Share` sowie die Direkt-Optionen `Copy Summary` und `Post to Slack`. Über das Export-Menü lässt sich der Umfang (Zusammenfassung, Gliederung, Abschrift mit/ohne Sprecher und Zeitstempel) konfigurieren.
    *   *Exportformate (Video 21, 07:37):* `.docx`, `.pdf`, `.txt`, `.srt` (SRT-Untertitel sind im Gratis-Tarif gesperrt) sowie `.mp3` (reiner Audio-Export).
    *   *Rechteverwaltung:* Beim Teilen via Link kann zwischen `Collaborator` (kann bearbeiten, mitschreiben, exportieren) und `Viewer` (kann nur lesen und exportieren) unterschieden werden (Video 7).
*   **Plaud:** Ermöglicht das Erstellen eines Web-Links (`web.plaud.ai`), über den Dritte ohne App-Zwang Zugriff auf die Aufzeichnung haben.
    *   *Sicherheits-Feature:* Der geteilte Link läuft standardmäßig nach **7 Tagen** automatisch ab (Video 39).
    *   *Exportformate (Video 15, 37, 39, 46):* Text kann als `.txt`, `.md` (Markdown), `.docx` (MS Word) und `.pdf` exportiert werden. Mindmaps lassen sich als Bilddatei (`.jpeg` / `.png`) sichern. Audioaufnahmen können als unkomprimiertes `.wav` oder komprimiertes `.mp3` exportiert werden.
    *   *Integrationen:* Unterstützt direkte Workflows („AutoFlow“) zur Weiterleitung an Slack, Google Drive, Notion, Microsoft OneDrive, Zapier und E-Mail (Video 38).
*   **Whisper Notes:** Erlaubt das Kopieren des Texts mit oder ohne Zeitstempel in die Zwischenablage sowie den Export der Audio-Datei (Video 12).
*   **Apple Sprachmemos:** Bietet ein Standard-Teilen-Menü (`Kopieren`, `Teilen`, `In Dateien sichern`, `In Dropbox sichern`). Konkrete Dateiformate werden im Menü nicht aufgeführt (Video 6).

### 4. Einstellungen und Profil
*   **Otter.ai:** Das Einstellungs-Menü („Account Settings“) gliedert sich in folgende Reiter (Video 1, 2, 20):
    *   `General`: Profilname, E-Mail-Adresse, Abteilung, Rolle, standardmäßige Abschriftsprache.
    *   `Meetings`: Standard-Freigabeeinstellungen für geteilte Notizen und Konfiguration des automatischen Beitritts des OtterPilot-Bots.
    *   `Plan`: Tarifübersicht und Kontingent.
    *   `Apps`: Verknüpfungen mit Slack, Salesforce, HubSpot, Zoom, Dropbox, Google (Kalender/Kontakte) und Microsoft.
    *   `Notifications`: Push- und E-Mail-Präferenzen für Mitschriften und Freigaben.
    *   `Security`: Sicherheits- und Passwort-Einstellungen (Video 20, 28).
*   **Plaud:** Das Profil-Menü („Me“) zeigt Nutzungsstatistiken (Anzahl der aktiven Tage, Gesamtzahl der Aufnahmen, transkribierte Gesamtstunden). Unter `Preferences` befinden sich die Transkriptionssprache (inkl. „Auto“-Erkennung), Kippschalter für automatische Sprecherbenennung, benutzerdefiniertes Vokabular und eine App-Sperre via Face ID/Touch ID (Video 37). Unter `My PLAUD NOTE` lassen sich der Akkustand, der freie Gerätespeicher (64 GB eMMC), die Mikrofon-Verstärkung (in dB) und Firmware-Updates verwalten (Video 15, 39).
*   **Whisper Notes:** Bietet in den Desktop-Einstellungen (Video 5, 12):
    *   `Allgemein`: Autostart bei Anmeldung, Dock-Symbol ausblenden.
    *   `Erscheinungsbild`: Design-Auswahl (System, Hell, Dunkel).
    *   `Transkription`: Sprachauswahl (Auto oder spezifische Sprache) und Erkennungsmodus (Schnell oder Genau, wobei Letzterer 1,6x langsamer transkribiert).
    *   `Verhalten`: Automatisch in die Zwischenablage kopieren (Kippschalter), Soundeffekte.
    *   `Speicher`: Speicherbelegung nach Aufnahmetypen, Schalter für „Zu große Audiodateien automatisch löschen“ und automatisches Löschen alter Nachrichten nach vordefinierten Zeiträumen (1 Woche bis 1 Jahr).
    *   `Erweitert`: Satzzeichen-Eingabe, initialer Prompt, Tastatur-Kurzbefehle.

### 5. Einwilligung der Gesprächspartner und Datenschutz
*   **Rechtliche Warnungen im UI:**
    *   *Otter.ai:* Zeigt auf dem ersten Begrüßungsbildschirm im Onboarding (Video 35) sowie als permanenten, blauen Banner während einer laufenden Live-Aufnahme (Video 7, 18) den dezenten Hinweis: „Always get permission before recording“ (Holen Sie vor der Aufnahme immer die Einwilligung ein).
    *   *Plaud / Apple Sprachmemos:* Bieten **keinerlei** rechtliche Warnungen oder Hinweise bezüglich der Einwilligung von Gesprächspartnern im Interface (Video 3, 15, 37).
*   **Transparenz bei Online-Meetings (Bots):**
    *   Bei Bot-basierten Tools (Otter, MeetGeek, Fathom, Leexi) wählt sich ein sichtbarer, virtueller Teilnehmer in die Videokonferenz ein (z. B. unter dem Namen „[Nutzername]'s Notetaker“). Da der Host den Bot aktiv zulassen (`Admit`) muss, findet eine implizite Einwilligung statt (Video 21, 28, 34).
    *   In den Otter-Einstellungen lässt sich die Option `Send pre-recording email` aktivieren, die alle Kalender-Gäste vorab automatisch über die geplante Aufzeichnung informiert (Video 21).
*   **Bot-freie Aufnahme (Unsichtbarkeit):**
    *   Systeme wie Plaud, Bluedot, Krisp oder Cluely zeichnen das System-Audio oder Raum-Audio diskret auf, ohne dass ein sichtbarer Bot dem Gespräch beitritt. Bluedot wirbt aktiv mit dem Slogan: „Niemand weiß, dass aufgezeichnet wird. Es gibt keinen störenden Bot“ (Video 16, 02:48). Cluely bietet zudem einen „Inkognito-Modus“, bei dem das Aufnahme-Overlay selbst beim Teilen des Bildschirms für andere Teilnehmer unsichtbar bleibt (Video 16, 08:08).
*   **Datenschutznutzung für KI-Training:**
    *   *Otter.ai (Wichtiger Kritikpunkt):* Standardmäßig werden alle Aufnahmen und Abschriften der Nutzer verwendet, um die KI-Modelle von Otter zu trainieren. Nur Enterprise-Kunden haben in den Einstellungen die Möglichkeit, diesem Daten-Opt-Out zu widersprechen („Only Enterprise can opt out“, Video 21, 12:28).

---

## Einstieg und Bezahlseite

### 1. Einstieg und Onboarding-Fragebogen
*   **Registrierung:** Die Registrierung erfolgt plattformübergreifend via OAuth über Google, Microsoft, Apple-Konten oder die manuelle Eingabe einer E-Mail-Adresse. Bei der Registrierung von Plaud müssen Nutzungsbedingungen und Datenschutzrichtlinien über Checkboxen bestätigt werden (Video 38).
*   **Otter Onboarding-Fragebogen („Let's get to know you“):**
    Nach der Registrierung öffnet sich ein mehrstufiges Modal-Fenster (Video 1, 30):
    *   *Frage 1:* „In which department do you work?“ (In welcher Abteilung arbeitest du?) mit Auswahlfeldern: `Customer Support`, `HR/People`, `IT`, `Marketing`, `Product/Engineering`, `Operations`, `Research`, `Sales`, `Other` (bei Auswahl von „Other“ öffnet sich ein manuelles Texteingabefeld).
    *   *Frage 2:* „What is your role?“ (Was ist deine Rolle?) mit Auswahlfeldern: `Senior Leader`, `Manager`, `Individual Contributor`.
    *   *Schritt 3 (Google Calendar):* Abfrage zur Freigabe des Google-Kontos zur Kalender-Synchronisation (`See and download any calendar...`).
    *   *Schritt 4 (Software-Auswahl):* Frage „Which video conference software do you use?“ mit Buttons für `Google Meet`, `Zoom`, `Microsoft Teams`, `Other` (Video 10).

### 2. Bezahlseite, Tarife und Limits (Stand: Ende 2026)

#### A. Otter.ai
Die Bezahlseite wird in der Web-App im Einstellungs-Reiter `Plans` aufgerufen. Ein Toggle-Schalter steuert die Abrechnung (Monatlich vs. Jährlich mit bis zu 51 % Ersparnis).

*   **Basic-Tarif (Kostenlos):**
    *   *Preis:* $0.
    *   *Grenzen:* 300 Transkriptionsminuten pro Monat; maximale Aufnahmedauer von **30 Minuten** pro Gespräch. Der Verlauf zeigt dauerhaft nur die 25 neuesten Gespräche an. Importe von Audio-/Videodateien sind auf insgesamt **3 Importe für die gesamte Lebensdauer des Kontos** („lifetime per user“) beschränkt. Der KI-Chat ist auf maximal 20 Fragen pro Monat limitiert. Die Wiedergabegeschwindigkeit im Player ist auf 1x gesperrt. Maximal 5 Einträge im eigenen Vokabular (Video 19, 21).
    *   *Widerspruch (Video 33):* Der Sprecher nennt in diesem älteren Video 600 kostenlose Freiminuten. Alle aktuelleren Quellen aus 2025 und 2026 bestätigen jedoch übereinstimmend das Limit von 300 Minuten.
*   **Pro-Tarif:**
    *   *Preis:* $16.99 USD pro Nutzer/Monat bei monatlicher Abrechnung (reduziert auf $8.33 USD bei jährlicher Abrechnung, d. h. $99.99/Jahr).
    *   *Grenzen:* 1200 Transkriptionsminuten pro Monat; maximale Aufnahmedauer von 90 Minuten pro Gespräch. Import von bis zu 10 Audio-/Videodateien pro Monat. Eigenes Vokabular für bis zu 100 Begriffe. Schaltet variable Wiedergabegeschwindigkeiten (0.5x bis 2x) und die Funktion „Stille überspringen“ frei (Video 19, 28).
*   **Business-Tarif:**
    *   *Preis:* $30.00 USD pro Nutzer/Monat bei monatlicher Abrechnung (reduziert auf $19.99 USD bzw. $20.00 USD bei jährlicher Abrechnung).
    *   *Grenzen:* 6000 Transkriptionsminuten pro Monat (bzw. unbegrenzte Meetings, Video 19); maximale Aufnahmedauer von 4 Stunden pro Gespräch. Unbegrenzter Datei-Import. Automatisches Beitreten des Bots zu bis zu 3 parallelen Meetings (Video 19, 28).
*   **Business Trial (Probezeit):**
    *   Bietet einen 7-tägigen kostenlosen Test des Business-Tarifs.
    *   *Bedingungen:* Angabe einer Kreditkarte ist zwingend erforderlich („Credit card required“); Mindestabnahme von 2 Lizenzen („minimum 2 seats“, Video 9, 30).
    *   *Widerspruch (Video 4 vs. Video 17 vs. Video 21):* In Video 4 wird im Interface ein Banner mit „29 days left“ für den Business-Trial gezeigt, in Video 17 steht „14 days left“ (Video 21 nennt ebenfalls eine 14-tägige Testphase). Die standardmäßige reguläre Testphase auf der Preisseite beträgt jedoch 7 Tage.

#### B. Plaud App
Die Upgrade-Optionen werden über die Profilseite aufgerufen.

*   **Starter-Tarif (Kostenlos):**
    *   *Preis:* $0 (nach dem einmaligen Hardware-Kauf des Recorders für $159 USD / £149).
    *   *Grenzen:* **300 Transkriptionsminuten pro Monat** kostenlos. Sprecher-Labels und professionelle Zusammenfassungsvorlagen (Templates) sind nicht enthalten.
    *   *Widerspruch (Video 39, 2023):* In diesem veralteten Video wird ein monatliches Starter-Limit von „1000mins“ im Profil eingeblendet. Alle aktuelleren Quellen aus 2025/2026 listen das kostenlose Starter-Kontingent übereinstimmend mit 300 Minuten.
*   **Pro-Tarif:**
    *   *Preis:* $12.90 bis $12.99 USD pro Monat bei monatlicher Abrechnung (reduziert auf $8.33 USD bei jährlicher Abrechnung, d. h. $79.00 bis $99.00/Jahr).
    *   *Grenzen:* 1200 Transkriptionsminuten pro Monat. Schaltet Sprecher-Labels, eigene KI-Vorlagen, Branchen-Glossare und fortgeschrittene KI-Modelle (GPT-4o, Claude 3.5, Gemini 2.5) frei (Video 15, 42, 45).
*   **Unlimited-Tarif:**
    *   *Preis:* $29.90 bis $29.99 USD pro Monat bei monatlicher Abrechnung (reduziert auf $19.99 USD bei jährlicher Abrechnung, d. h. $239.99/Jahr).
    *   *Grenzen:* Unbegrenzte Transkriptionsminuten (Video 15, 42, 44).
*   **Zusatz-Minutenpakete (Transcription Quota - Einmalzahlungen):**
    Nutzer können zusätzliches, 2 Jahre gültiges Kontingent erwerben (Video 15, 37, 45):
    *   120 Minuten: $2.99 USD / £2.99
    *   600 Minuten: $9.99 bis $12.99 USD / £12.99
    *   3.000 Minuten: $49.99 bis $59.99 USD / £59.99
    *   6.000 Minuten: $89.00 bis $99.99 USD / £99.99
*   **Probezeit (Trial):** Beim Neukauf des Hardware-Geräts ist eine 3-monatige (Video 45) bzw. 7-tägige (Video 15) Pro-Mitgliedschaft kostenlos enthalten.

#### C. Whisper Notes
*   *Preise:* Einmalige Zahlung beim Kauf im App Store, es entstehen keine laufenden Abonnement-Kosten oder Minuten-Einschränkungen (Video 5).

#### D. Apple Sprachmemos
*   *Preise:* Vollständig gebührenfrei, keine Minute- oder Import-Limits (Video 6, 14).

---

## Stärken und Beschwerden

### 1. Otter.ai
*   **Stärken:**
    *   Äußerst sauberes, intuitives und gut strukturiertes Web- und Mobile-Interface (Video 22).
    *   Hervorragende Präzision und schnelle Reaktionszeit des integrierten KI-Chats beim Beantworten komplexer inhaltlicher Fragen zu einzelnen Meetings (Video 21).
    *   Der globale KI-Chat kann über alle historischen Dokumente hinweg suchen und Antworten sprachunabhängig (z. B. auf Englisch für ein spanisches Transkript) zusammenfassen (Video 28).
    *   Automatische Einbettung von Screenshots aus geteilten Präsentationen direkt in das Transkript-Protokoll (Video 22).
    *   Erstellung maßgeschneiderter Zusammenfassungs-Stile durch vordefinierte Vorlagen (z. B. „Sales“ oder „Team Meeting“, Video 22).
*   **Beschwerden / Schwächen:**
    *   Extrem aggressive Paywall-Strategie im kostenlosen Tarif (Sperrung von Uploads nach insgesamt 3 Dateien über die gesamte Lebensdauer, Begrenzung des Verlaufs auf nur 25 Einträge, Video 19, 21).
    *   Fehlende Privatsphäre: Nutzerdaten werden standardmäßig ungefragt zum KI-Modelltraining verwendet; ein Opt-out ist zahlenden Enterprise-Kunden vorbehalten (Video 21, 12:28).
    *   Harte 90-Minuten-Begrenzung pro Aufnahme selbst im bezahlten Pro-Plan (Video 19).
    *   Fehleranfällige Sprecherzuordnung: Teilnehmer in Konferenzen (z. B. Google Meet) werden trotz sichtbarer Namen fälschlicherweise als generischer „Speaker 1“ deklariert (Video 21).
    *   Echtzeit-Sprachsteuerung („Hey Otter“) reagierte im Praxistest nicht (Video 21).
    *   Langsame Verarbeitungsgeschwindigkeit bei manuellen Uploads im Vergleich zur Konkurrenz (Video 24).

### 2. Plaud Note / Note Pro
*   **Stärken:**
    *   Sichere Offline-Aufnahme unabhängig vom Smartphone-Akku und ohne Störungen durch eingehende Telefonanrufe (Video 44).
    *   Physischer Vibrationssensor (VCS) erlaubt das problemlose Aufzeichnen von Telefonaten auf iOS und Android (Video 15).
    *   Nützliches haptisches Vibrationsfeedback am Gerät beim Starten (1x Vibration) und Stoppen (2x Vibration) (Video 40).
    *   Hocheffektive KI-Rauschunterdrückung und Raum-Echo-Filterung („AI Speech Enhancement“, Video 15).
    *   Kostenlose KI-Zweitverwertung: Ist ein Transkript einmal generiert, kosten nachträgliche Gliederungen, Notizen, Mindmaps oder Vorlagen-Wechsel kein weiteres Minutenkontingent (Video 37).
    *   Erstellung von ansprechenden, interaktiven Mindmaps und visuellen Flussdiagrammen aus Besprechungstexten (Video 37).
*   **Beschwerden / Schwächen:**
    *   Sehr teures jährliches Abonnement für den Unlimited-Tarif ($240 USD/Jahr, Video 15).
    *   Eigene, mühsam erstellte Prompts und Vorlagen werden nach Ablauf der Testphase hinter der Bezahlschranke blockiert (Video 15).
    *   Schwerer Spracherkennungs-Fehler: Steht die Erkennungssprache auf „Auto“, transkribiert das System englische Aufnahmen fälschlicherweise oft als Walisisch (Video 37).
    *   Unzuverlässige automatische Sprecherzuordnung und gelegentliche Knistergeräusche bei Telefonaufzeichnungen (Video 37, 42).
    *   Verlust des globalen KI-Chatverlaufs („Ask Plaud“), sobald der Suchbildschirm geschlossen wird (Video 37).

### 3. Whisper Notes
*   **Stärken:**
    *   Bequemes systemweites Diktieren direkt in jedes beliebige Eingabefeld am Mac mittels physischer Hotkey-Steuerung (`Fn`-Taste, Video 5).
    *   Detaillierte, integrierte Speicherplatzverwaltung mit automatischem Lösch-Kippschalter für alte Audiodateien (Video 5).
*   **Beschwerden / Schwächen:**
    *   Keine Echtzeit-Transkription (Text erscheint erst zeitverzögert nach Beendigung des Aufnahmevorgangs, Video 5).

### 4. Apple Sprachmemos
*   **Stärken:**
    *   Vollständig kostenlos ohne Minutenbeschränkung (Video 14).
    *   Ausgezeichnete Werkzeuge zur direkten Audiobearbeitung (Schnitt, Überschreiben von Passagen direkt in der Wellenform, Rauschunterdrückung und automatisches Überspringen von Sprechpausen, Video 6).
*   **Beschwerden / Schwächen:**
    *   Unterstützt die Transkriptionsfunktion aktuell ausschließlich in englischer Sprache (Video 14).
    *   Keine Sprechertrennung und keine Live-Transkription während der laufenden Aufnahme (Video 14).

---

## Empfehlungen für unsere App

1.  **Datenschutz als zentrales Alleinstellungsmerkmal (USP) etablieren:**
    Da Marktführer wie Otter.ai Nutzerdaten in Standard-Tarifen ungefragt zum KI-Modelltraining verwenden (Video 21), sollte unsere App mit einer garantierten No-Training-Policy und optionaler, lokaler On-Device-Transkription (Whisper) für maximale Privatsphäre werben.
2.  **Visueller Lesezeichen-Button („Highlight“) im Aufnahmeschnittstelle:**
    In Anlehnung an Plauds physische Markierungstaste (Video 38) sollte unsere App während der Live-Aufnahme einen prominent platzierten „Wichtig-Button“ bieten. Dieser setzt eine Zeitmarke im Roh-Audio, wodurch die KI diese Abschnitte in der späteren Zusammenfassung besonders gewichtet.
3.  **Persistente globale Chat-Historie implementieren:**
    Um den kritisierten Plaud-Fehler (sofortiger Datenverlust beim Schließen des globalen KI-Chats, Video 37) zu vermeiden, sollte unsere App eine dauerhafte Chatverlaufs-Historie (analog zu ChatGPT) bieten, in der Nutzer geräte- und mitschriftübergreifend suchen können.
4.  **Haptisches Vibrationsfeedback simulieren:**
    Um eine intuitive Blindbedienung des Smartphones (z. B. in der Hosentasche) zu ermöglichen, sollte unsere Software das haptische Feedback von Plaud (einmaliges Vibrieren bei Aufnahmestart, zweifaches Vibrieren bei erfolgreichem Stopp, Video 40) über die Vibrations-Engine des Handys imitieren.
5.  **Robustes „Merge“-Werkzeug für Aufnahmefragmente:**
    Oft entstehen durch Verbindungsabbrüche oder kurze Unterbrechungen mehrere Dateifragmente. Unsere App sollte eine Dateiauswahl mit einer direkten „Zusammenführen“-Funktion (`Merge`, Video 40) bieten, um zusammenhängende Audiospuren und deren Transkripte verlustfrei zu verschmelzen.
6.  **Geführtes Onboarding-Tutorial mit Dummy-Mitschrift:**
    Anstatt neue Nutzer mit einer leeren App allein zu lassen, sollte nach der Erstregistrierung eine Beispiel-Notiz geladen werden. Ein interaktiver, überspringbarer 5-Schritt-Guide (wie in Video 20 gezeigt) führt den Nutzer spielerisch an Kernfunktionen wie KI-Chat, Text-Markierung und Sprecher-Renaming heran.
7.  **Schnittpausen-Entfernung („Skip Silence“) vor Transkription:**
    Die Integration eines Audio-Algorithmus zur automatischen Entfernung von Sprechpausen (wie Apples „Skip Silence“, Video 6) spart dem Nutzer wertvolle Transkriptionsminuten und reduziert gleichzeitig unsere Serverlast bei der KI-Verarbeitung.
8.  **Vollwertiger Markdown-Export (.md):**
    Neben Standard-Formaten (PDF, TXT, DOCX) sollte unsere App einen sauberen Markdown-Export anbieten, um Entwickler und Nutzer moderner Notizsysteme (z. B. Obsidian) optimal zu bedienen.

---

## Lücken

Die gesichteten Video-Analysen lassen folgende praxisrelevante Detailfragen offen:

*   **Offline-Registrierung:** Kein Video zeigt, wie das Registrierungs- und Login-Verfahren bei Whisper Notes (iOS/Mac) abläuft oder ob die App vollständig anonym ohne Erstellung eines Benutzerkontos genutzt werden kann.
*   **PDF- und DOCX-Export-Qualität:** Obwohl Export-Optionen für PDF, TXT und DOCX in den Menüs angewählt werden, zeigt kein Video den tatsächlichen optischen Aufbau oder die Formatierungsqualität der exportierten Dokumente.
*   **Härtetest bei extremem Lärm:** Es wird zwar theoretisch von Rauschunterdrückung und Sprachverbesserung gesprochen (Plaud, Apple Sprachmemos), es fehlt jedoch ein praktischer Audiotest in einer extrem lauten Umgebung (z. B. im Straßenverkehr oder in einer gefüllten Messehalle).
*   **Anpassung von Team-Lizenzen:** Es wird nicht gezeigt, wie die Abrechnung und Zuweisung von zusätzlichen Workspace-Lizenzen (z. B. bei Otter oder Plaud) abläuft, wenn Teammitglieder mitten im laufenden Abrechnungsmonat hinzugefügt oder entfernt werden.

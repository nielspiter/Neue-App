# Leitbild aus Videos: Nachgefragt

Grundlage: 37 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:17 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Dieses Dokument fasst die Befunde aus den vorliegenden Video-Auswertungen zu einer einheitlichen, sachlichen Leitbild-Beschreibung für das App-Projekt zusammen. Widersprüche zwischen den Versionen werden unter Angabe der Video-Nummer und der Zeitmarke ausgewiesen; bei Abweichungen gilt die neuere Fassung (2026).

**Ablage-Kontext:** `docs/leitbild/videos/Nachgefragt/`

---

## Kurzurteil
Die analysierten Videos zeigen, dass moderne KI-Anwendungen über hochentwickelte Sprach- und Bilderkennungsfunktionen verfügen, die älteren Menschen theoretisch einen barrierefreien Zugang bieten können. In der Praxis scheitert die Nutzung für Senioren jedoch häufig an unbeschrifteten Symbolen, englischen Fachbegriffen und tief verschachtelten Einstellungsmenüs sowie an verwirrenden Medienbrüchen, wenn die App in die Systemeinstellungen des Smartphones umleitet. Ein erfolgreiches Leitbild für unsere App erfordert daher zwingend flache Hierarchien, durchgehend deutsch beschriftete Schaltflächen mit hohem Kontrast sowie eine vollständig in der App verbleibende Bedienung.

---

## Menüleiste

Innerhalb der offiziellen ChatGPT-App existiert auf dem Hauptbildschirm **keine klassische Menüleiste (Tab-Bar) am unteren Rand** (bestätigt durch Videos 4, 6, 11, 12, 13, 14, 20, 22, 27, 28, 31, 33, 39). Es gibt jedoch Ausnahmen bei anderen gezeigten Systemen und Mitbewerbern:

| Position | Name original | Name deutsch | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **Bing-App (unten)** | Hamburger, Alerts, Copilot-Logo, Search, Apps | Menü/Startseite, Benachrichtigungen, Copilot-Knopf, Suche, Apps | 5 Symbole für die Hauptnavigation der Bing-Such-App | Video 7 (00:09) |
| **Bing-Suche (oben)** | SEARCH, CHAT, IMAGES, VIDEOS, NEWS | SUCHEN, CHAT, BILDER, VIDEOS, NEUIGKEITEN | 5 Reiter zur Filterung der Suchergebnisse | Video 7 (00:20) |
| **Google-App (unten)** | Home, Search, Tabs, Notifications | Startseite, Suchen, Tabs, Mitteilungen | 4 Navigationsreiter der Google-Such-App | Video 17 (00:32), Video 40 (00:32) |
| **Google Lens (oben)** | Google Photos | Google Fotos | Zurück-Pfeil, Suchzeile („Über dieses Bild fragen“), Optionen | Video 18 (01:39) |
| **Google Lens (unten)** | All Mode, Exact matches, Visual matches | Alles-Modus, Genaue Treffer, Visuelle Treffer | Filter-Schaltflächen für die Bildsuche | Video 18 (01:40) |
| **ChatGPT-Web (oben)** | Chat, Work | Chat, Arbeit | Zwei Reiter zur Auswahl des Arbeitsbereichs | Video 16 (01:07) |
| **ChatGPT-App (unten in Seitenleiste)** | Chat | Chat | Grüner Button zum Zurückkehren zum Chatfenster | Video 31 (00:16), Video 35 (00:22) |

---

## Startseite (von oben nach unten)

Die Startseite der App gliedert sich in drei Hauptbereiche:

### 1. Kopfzeile (Top-Bar)
*   **Links:** Symbol zum Öffnen der Seitenleiste. 
    *   *Widerspruch/Entwicklung:* In älteren Versionen und Web-Ansichten wird hier das dreizeilige Hamburger-Menü (`≡`) verwendet (Video 5 bei 03:40, Video 10 bei 04:41, Video 20 bei 00:56, Video 22 bei 00:23, Video 32 bei 01:01). In den neueren iOS-App-Fassungen (2026) besteht das Icon aus **zwei horizontalen Linien** (Video 1 bei 02:07, Video 3 bei 04:24, Video 14 bei 00:26, Video 24 bei 00:00, Video 28 bei 01:44, Video 31 bei 00:13, Video 36 bei 00:12, Video 39 bei 00:10).
*   **Mitte:** Dropdown-Menü zur Modellauswahl. Je nach Version steht dort `"ChatGPT 3.5"` (Video 14), `"ChatGPT 4 >"` (Video 21), `"ChatGPT 4o >"` (Video 13, 24, 39), `"ChatGPT 5 >"` (Video 1 - unsicher) oder `"ChatGPT o1"` (Video 12). Wenn kein Konto angemeldet ist, steht dort mittig nur `"ChatGPT"` (Video 4, 20, 22). In Web-Ansichten steht dort `"New chat"` (Video 5).
*   **Rechts:** Symbol für einen neuen Chat (Stift auf Papier / Quadrat mit Stift; Video 2, 3, 12, 13, 14, 24, 31, 39). Ist der Nutzer nicht angemeldet, befindet sich hier ein ovaler Knopf `"Sign up"` bzw. `"Registrieren"` (Video 4, 20, 22, 23).
*   *Optionale Elemente:* Einige Versionen zeigen oben rechts oder mittig zusätzlich `"+ Upgrade"` (Video 3, 28, 31, 37) bzw. einen lila-blauen Button `"Upgrade"` (Video 2). Bei aktiviertem zeitlich begrenztem Chat erscheint das Label `"Temporary Chat"` (Video 10, 23, 36) oder die Statusmeldung `"Memory off"` (Video 31, 37).

### 2. Hauptbereich (Mitte)
*   **Hintergrund:** Standardmäßig weiß (Video 1, 3, 6, 10, 14, 20, 24, 31, 36, 37, 39), im Dunkelmodus schwarz/dunkelgrau (Video 2, 12, 30, 34). In der Mitte ist oft das hellgraue App-Logo platziert (Video 20, 24).
*   **Begrüßungstext:** Zentrale Überschrift wie `"What can I help with?"` (Video 10, 12, 36), `"Where should we begin?"` (Video 9), `"What are you working on?"` (Video 30), `"What's on your mind today?"` (Video 34) oder `"Hello. What do you need help with?"` (Video 27).
*   **Vorschlagskarten (Prompt-Kacheln):** Zwei bis vier horizontal angeordnete, abgerundete Karten mit Beispielfragen für den Schnelleinstieg (z. B. „Erstelle eine Illustration für eine Bäckerei“ oder „Gib mir Tipps gegen Aufschieberitis“; Video 1, 2, 4, 12, 13, 14, 20, 22, 23, 24, 31, 33, 34, 35, 36, 37, 39).

### 3. Fußbereich (Eingabezeile & Disclaimer)
*   **Eingabezeile:** Abgerundetes Textfeld mit Platzhaltern wie `"Ask anything"` (Video 1, 2, 9, 20, 22, 27, 34), `"Ask ChatGPT"` (Video 3, 4, 26, 28, 31, 36, 37), `"Message ChatGPT"` (Video 13, 33) oder `"Message"` (Video 6, 12, 21, 24, 39). Knöpfe sind direkt integriert (Details siehe unten unter *Eingabezeile*).
*   **Disclaimer (ganz unten):** Ein kleingedruckter Hinweistext: `"ChatGPT can make mistakes. Check important info."` (Video 10, 27, 32).

---

## Kernabläufe

### 1. Ablauf „Frage tippen → Antwort“
*   **Schritt 1:** Nutzer tippt in das Eingabefeld (z. B. `"Ask anything"`) -> Die Bildschirmtastatur klappt nach oben. *(1 Tipp)* (Video 1, 2, 3, 20, 22, 40).
*   **Schritt 2:** Nutzer gibt die Frage über die Tastatur ein (z. B. `"Give me five easy lunch ideas"`). *(Tastaturanschläge)*
*   **Schritt 3:** Nutzer tippt auf den Sende-Knopf (schwarzer oder blauer Kreis mit weißem Pfeil nach oben/rechts). *(1 Tipp)* (Video 1, 2, 3, 20, 22, 40).
*   **Ergebnis:** Die Antwort wird live Wort für Wort (Streaming) im Chatfenster aufgebaut.
*   **Zahl der Tipps:** **2 Tipps** (zzgl. Tastatureingabe).

### 2. Ablauf „Frage sprechen → Antwort“
Es existieren zwei unterschiedliche sprachliche Workflows in den Modellen:

#### A. Diktierfunktion (Speech-to-Text)
*   **Schritt 1:** Nutzer tippt auf das Mikrofon-Symbol in oder neben der Eingabezeile. *(1 Tipp)* (Video 1, 6, 11, 14, 40).
*   **Schritt 2:** Nutzer spricht die Frage laut ein (die App zeigt ein wellenförmiges Aufnahmefeld oder den Status `"Transcribing..."` an). *(0 Tipps)*
*   **Schritt 3:** Das System wandelt das Gesprochene in Text im Eingabefeld um. Bei manchen Versionen muss zum Beenden der Aufnahme auf `"done"` (Video 11) oder ein Stopp-Symbol (Video 6) getippt werden. *(0 bis 1 Tipp)*
*   **Schritt 4:** Nutzer tippt auf den Sende-Pfeil. *(1 Tipp)*
*   **Zahl der Tipps:** **2 bis 3 Tipps**.

#### B. Interaktiver Sprachmodus (Advanced Voice Mode / Live-Gespräch)
*   **Schritt 1:** Nutzer tippt auf das Wellen- oder Kopfhörer-Symbol rechts neben der Eingabezeile. *(1 Tipp)* (Video 2, 11, 12, 13, 14, 33).
*   **Schritt 2:** Der Vollbild-Sprachmodus startet. Der Nutzer spricht seine Frage direkt ein (z. B. `"Tell me a joke"`). Die KI hört zu, verarbeitet die Sprache und antwortet direkt akustisch (kein Sende-Knopf erforderlich). *(0 Tipps)*
*   **Schritt 3:** Zum Beenden des Gesprächs tippt der Nutzer auf das `"X"`-Symbol unten rechts. *(1 Tipp)* (Video 11, 12, 13, 14, 33).
*   **Zahl der Tipps:** **2 Tipps** (1 Tipp zum Starten, 1 Tipp zum Beenden).

### 3. Ablauf „Foto → Frage → Antwort“
Auch hier gibt es zwei technologische Umsetzungen:

#### A. Statischer Foto-Upload (Galerie / Kamera-Aufnahme)
*   **Schritt 1:** Tipp auf das Plus-Symbol `"+"` links in der Eingabezeile. *(1 Tipp)* (Video 3, 21, 24, 28).
*   **Schritt 2:** Im Popup-Menü Tippen auf `"Photos"` / `"Attach Photos"` (Fotogalerie) oder `"Camera"` (Kamera). *(1 Tipp)* (Video 21, 24, 28).
*   **Schritt 3:** Bild in der Galerie auswählen oder ein Foto schießen. *(1 Tipp)* (Video 24, 28).
*   **Schritt 4:** Tipp auf `"Done"` / `"Next"` oder das Bestätigungshäkchen, um das Foto als Miniaturansicht in das Textfeld einzufügen. *(1 Tipp)* (Video 21, 24, 28).
*   **Schritt 5:** Frage über die Tastatur eintippen (z. B. `"What do you see in this image?"`). *(Tastaturanschläge)*
*   **Schritt 6:** Tipp auf den Sende-Knopf. *(1 Tipp)* (Video 24, 28).
*   **Ergebnis:** Das Foto wird hochgeladen, erscheint rechtsbündig im Chatverlauf, und die KI generiert darunter eine textliche Analyse.
*   **Zahl der Tipps:** Ca. **5 bis 7 Tipps** (zzgl. Tastatureingabe).

#### B. Echtzeit-Kamera-Chat (Live-Video-Erkennung via Vision)
*   **Schritt 1:** Sprachmodus über das Wellen- bzw. Kopfhörer-Symbol starten. *(1 Tipp)* (Video 12, 13).
*   **Schritt 2:** Im aktiven Sprachmodus auf das Kamera-Symbol unten links tippen. *(1 Tipp)* (Video 12, 13). (Ein Live-Videofenster öffnet sich).
*   **Schritt 3:** Die Kamera auf das Objekt richten (z. B. eine handschriftliche Matheaufgabe) und die Frage einfach verbal stellen (z. B. `"Hilf mir, das zu lösen"`). Es muss kein Foto ausgelöst werden. *(0 Tipps)*
*   **Ergebnis:** Die KI analysiert den Videostream in Echtzeit und antwortet direkt per Sprache.
*   **Schritt 4:** Tipp auf das `"X"`-Symbol, um den Chat zu beenden. *(1 Tipp)* (Video 12, 13).
*   **Zahl der Tipps:** **3 Tipps**.

---

## Weitere Bildschirme

### 1. Seitenleiste (Einträge und Reihenfolge)
Die Seitenleiste wird über das Menü-Symbol (2 oder 3 Linien) oben links geöffnet (Video 1, 2, 3, 21, 30, 31, 39). Die Einträge lauten von oben nach unten:
1.  **Suchfeld:** `"Search"` / `"Chats suchen"` mit Lupe (Video 1, 2, 10, 16, 21, 30, 31, 39).
2.  **Schnellzugriffe / Modelle:** `"ChatGPT"` (Neuer Chat; Video 1, 10, 39), `"Images"` (Video 2, 10, 31, 36, 39), `"Library"` (Video 1, 16, 35), `"Projects"` (Video 2, 3, 11, 16, 30, 31, 35) sowie `"Explore GPTs"` (Video 10, 21, 30, 39).
3.  **Kürzliche Verläufe (Recent):** Chronologische Liste vergangener Chats, sortiert nach Abschnitten wie `"Today"` (Heute) und `"Yesterday"` (Gestern) (Video 9, 21, 39).
4.  **Profilbereich (ganz unten):** Profilbild, Name des Nutzers (z. B. `"Robert"`, `"Sandip Banerjee"`) und drei Punkte `...` oder ein Zahnrad für den Zugriff auf die Einstellungen (Video 1, 10, 21, 35, 39).
*   *Widerspruch Web-Version vs. App:* In Webbrowser-Schnittstellen befinden sich Optionen wie `"Clear conversations"` (Gespräche löschen), `"Dark mode"` und `"Log out"` direkt in der Seitenleiste (Video 5, 32). In nativen Apps sind diese tief im Einstellungsmenü des Profils abgelegt (Video 21, 31, 39).

### 2. Eingabezeile (Knöpfe)
*   **Plus-Knopf `+` (links):** Öffnet ein Popup-Menü mit Optionen wie `"Camera"`, `"Photos"` (oder `"Attach Photos"`), `"Files"`, `"Create Image"`, `"Search the Web"`, `"Deep research"` und `"Thinking"` (Video 2, 3, 22, 26, 27).
*   **Mikrofon-Symbol (rechts im Textfeld):** Startet das Diktat (Sprache-zu-Text) (Video 1, 2, 20, 22, 28, 33, 35, 36, 39).
*   **Wellensymbol / Kopfhörer (rechts außen):** Startet den interaktiven Live-Sprachmodus (Video 1, 2, 11, 12, 13, 14, 20, 22, 28, 33, 35, 39).
*   **Senden-Pfeil `↑`:** Ersetzt die Symbole für Diktat/Sprachmodus auf der rechten Seite, sobald Text eingegeben wird (Video 1, 2, 3, 11, 20, 22, 24, 28).
*   **Stopp-Quadrat:** Ersetzt den Sende-Pfeil, während die KI eine Antwort generiert, um den Prozess sofort abzubrechen (Video 5, 10, 40).

### 3. Sprachmodus (Bildschirm, Unterbrechen, Stimme wechseln)
*   **Bildschirm:** Vollbildanzeige mit weißem (Video 3, 13, 33) oder schwarzem (Video 12) Hintergrund. In der Mitte befindet sich eine große, animierte, blau-weiße oder blau-violett leuchtende, pulsierende Kugel („Orb“ / „Wölkchen“), die auf Sprache reagiert (Video 2, 3, 10, 12, 13, 14, 33, 35).
*   **Steuerungselemente (unten):** Kamera-Icon (Live-Kamera aktivieren), Mikrofon-Stummschaltung, Drei-Punkte-Menü `...` für Optionen, rotes/weißes Kreuz `X` zum Auflegen/Beenden (Video 12, 13, 14, 33).
*   **Unterbrechen (Barge-in):** Unterstützt natürliches Dazwischensprechen. Sobald der Nutzer spricht, während die KI antwortet, stoppt das System sofort die Audioausgabe und hört zu (Video 2, 11, 12, 13).
*   **Stimmenauswahl („Choose a voice“):** Horizontal scrollbares Menü mit farbigen Kreis-Covern. Verfügbare Stimmen sind u. a. `"Santa"` (Weihnachtsedition), `"Monday"`, `"Breeze"`, `"Vale"`, `"Maple"`, `"Cove"`, `"Ember"`, `"Spruce"`, `"Juniper"` (Video 12, 33, 35).

### 4. Sprach-Einstellungen
Erreichbar unter `Settings > Speech` / `Voice` (Video 6, 21, 35):
*   `Voice`: Auswahl der Standard-Stimme.
*   `Main Language`: Einstellung der Hauptsprache (standardmäßig auf `"Auto-Detect"` / Automatische Erkennung).
*   Schalter für `"Background conversations"` (Gespräche im Hintergrund fortführen).

### 5. Anmeldung und Registrierung
*   **Startseite (unangemeldet):** Bietet die Schaltflächen `"Continue with Apple"` (Apple-ID), `"Continue with Google"`, `"Sign up with email"` und `"Log in"` (Video 2, 6, 10, 22, 23, 26).
*   **Sicherheits-Verifizierung:** Bei manueller Registrierung wird ein 6-stelliger Einmalcode per E-Mail versendet, der manuell eingetippt werden muss (Video 9, 10, 17).
*   **Anmeldefreie Nutzung:** Ein unregistrierter Einstieg ist über den Button `"Try it first"` (Video 26) oder direkt durch Tippen auf `"Continue"` auf der Willkommensseite möglich (Video 4, 20, 22, 23). Allerdings blockiert die App Komfortfunktionen wie den Sprachmodus oder Bild-Uploads, solange kein Login erfolgt (Sperr-Popups; Video 22 @ 00:40, Video 26 @ 00:35).

### 6. Daten- und Gedächtnis-Einstellungen (Memory / Verlauf)
Das System erlaubt die detaillierte Steuerung der gelernten Fakten:
*   **Gedächtnis-Aktivierung:** Unter `Settings > Personalization > Memory` steuert der Schalter `"Reference saved memories"` (Auf gespeicherte Erinnerungen beziehen) die Nutzung des Gedächtnisses (Video 10, 34, 35, 36, 37, 39).
*   **Gedächtnis verwalten:** Der Punkt `"Saved memories"` / `"Manage Memory"` listet alle von der KI gelernten Fakten über den Nutzer auf (z. B. „Niyas hat einen Hund“). Einträge können einzeln über ein Mülleimer-Symbol gelöscht oder über `"Clear ChatGPT's memory"` komplett zurückgesetzt werden (Video 10, 35, 38, 39).
*   **Verlauf & Training deaktivieren:** Unter `Settings > Data controls` deaktiviert der Schalter `"Improve model for everyone"` bzw. `"Chat History & Training"` das Speichern zukünftiger Verläufe und deren Nutzung für das KI-Training (Video 10, 21, 37, 38).
*   **Temporärer Chat:** Durch Aktivierung von `"Temporary Chat"` im Startbildschirm-Dropdown wird ein Chat gestartet, der weder im Verlauf gespeichert noch für das Training genutzt wird (Video 10, 23, 36).

---

## Einstieg und Bezahlseite

*   **Wann erscheint die Bezahlseite:** Der Aufruf erfolgt über den Button `"+ Upgrade"` / `"Upgrade"` auf dem Startbildschirm oder in den Einstellungen unter `Account > Subscription > Upgrade to ChatGPT Plus` (Video 1, 2, 3, 10, 16, 21).
*   **Stufen und Preise** (Preise gem. Stand November 2026; Video 10 @ 03:24, Video 16 @ 00:29):
    *   **Free:** **$0 / Monat**. Umfasst einfachen Text-Chat und begrenzten Zugriff auf erweiterte Funktionen (Sprachmodus, Bilderstellung, Dateianalysen).
    *   **Go:** **$8 / Monat**. Erweitertes Kontingent für Bilderstellung und Sprach-Chats, längeres Gedächtnis (Video 3, 10, 16).
    *   **Plus:** **$20 / Monat** (bzw. **£19.99 / Monat** im UK-Store; Video 6 @ 03:50). Unbegrenzter Text-Chat, Zugriff auf fortschrittliche Modelle (GPT-4), Mail-/Kalender-Anbindung, 20 GB Dateispeicher.
    *   **Pro:** **Ab $100 / Monat** (aufgeteilt in die Stufen `"Pro 100"`, `"Pro 200"`, `"Pro 500"` für jeweils $100, $200 und $500 monatlich) für intensive berufliche Nutzung (Video 16 @ 01:11).
*   **Testzeit:** Eine kostenlose Testphase wird in den Tarifen nicht angeboten (Video 16).
*   **Gratis-Grenze:** Bei Erreichen des täglichen Limits im Free-Tarif blockiert das System weitere Eingaben mit Meldungen wie `"You've reached your limit for today"` (Video 10 @ 03:48, 12:12).
*   **Kündigungsweg:** Die Kündigung muss zwingend auf der Plattform erfolgen, auf der bezahlt wurde. Bei Web-Kauf unter `Settings > Billing > Cancel plan` (Video 16 @ 01:25), bei In-App-Kauf auf dem iPhone im App Store unter *Abonnements* (Video 16 @ 01:48) bzw. auf Android im Google Play Store unter *Zahlungen & Abonnements* (Video 16 @ 02:03).
    *   *Wichtiger Warnhinweis:* Das Löschen der App oder des Kontos kündigt das Abonnement **nicht** (Video 16 @ 02:53).

---

## Stärken und Beschwerden laut Videos

### Stärken
*   **Hürdenloser Test-Einstieg:** Möglichkeit, die App direkt nach der Installation ohne Zwangsregistrierung im Textmodus auszuprobieren (Video 4, 20, 22, 23, 26).
*   **Hervorragende Audio-Erfahrung:** Flüssiger Echtzeit-Sprachmodus mit lebendigen, natürlich modulierten Stimmen und reibungsloser Unterbrechungs-Erkennung (Barge-In) (Video 11, 12, 13, 33).
*   **Leistungsstarke Vision-Erkennung:** Extrem präzise Echtzeit-Identifikation von Objekten, Dokumenten und mathematischen Formeln per Live-Kamera ohne manuelles Auslösen (Video 12, 13, 21).
*   **Automatisierte Dokumentation:** Automatische Abspeicherung eines Text-Transkripts inklusive genutzter Websuch-Quellen nach Beenden eines Sprach-Chats im regulären Verlauf (Video 13).
*   **Transparente Gedächtniskontrolle:** Detaillierte, editierbare Textauflistung aller Fakten, die sich die App über den Nutzer gemerkt hat (Video 10, 39).
*   **Nachträgliche Antwort-Modifikation:** Bequeme Vereinfachung oder Verkürzung generierter Antworten über ein einfaches Klickmenü (z. B. Option `"Simpler"`; Video 40).

### Beschwerden & Schwachstellen
*   **Registrierungs-Hürden:** Der reguläre Onboarding-Prozess mit E-Mail-Bestätigung, reCAPTCHA-Bilderrätseln und SMS-Verifizierungscodes ist für ältere Menschen extrem kompliziert (Video 5).
*   **Versteckte Abonnements:** Die Gefahr, im App Store gefälschte Klon-Apps („lookalikes“) herunterzuladen, die für eigentlich kostenfreie Funktionen teure Abos verlangen (Video 10, 23).
*   **Intransparente Kündigungen:** Frustration bei Nutzern, die fälschlicherweise glauben, mit der Deinstallation der App auch ihr kostenpflichtiges Abonnement zu beenden (Video 16).
*   **Unangekündigte Funktionssperren:** Komfort-Features wie der Sprachmodus oder Bild-Uploads werden im Testmodus frei auf dem Bildschirm angezeigt, blockieren dann aber unvermittelt bei Benutzung und fordern eine Registrierung (Video 22, 26).
*   **Werbung im Chat:** Einblendung von Werbeanzeigen (`Sponsored`) unter den Antworten in der Gratis-Version und in günstigen Tarifen (Video 10 @ 12:34).

---

## Empfehlungen für unsere App

1.  **Seniorengerechte Eingabezeile mit Textbeschriftungen:** Anstatt unbeschrifteter, filigraner Icons für Kamera, Galerie und Sprachmodus (wie bei ChatGPT ab Video 21 @ 00:37) müssen alle Funktionsknöpfe in unserer App vergrößert, kontrastreich und mit klaren deutschen Begriffen wie „Sprechen“ oder „Foto aufnehmen“ versehen sein.
2.  **Einfache In-App-Auswahl statt System-Medienbrüchen:** Wir vermeiden Weiterleitungen in die Systemeinstellungen des Smartphones. Einstellungen wie der Wechsel der App-Sprache (Gegenbeispiel ChatGPT Video 31 @ 00:28) oder die Vergabe von Mikrofon- und Kamerarechten werden direkt in unserer App gelöst und verständlich auf Deutsch erklärt.
3.  **Flache Menü-Hierarchien für Privatsphäre und Gedächtnis:** Optionen zum Ein- und Ausschalten des Verlaufs oder zum Einsehen der gespeicherten persönlichen Details werden nicht in tief verschachtelten Untermenüs vergraben (wie bei ChatGPT unter *Settings > Personalization > Memory*). Wir platzieren einen direkten Menüpunkt „Datenschutz & mein Profil“ in der Haupt-Seitenleiste.
4.  **Ein-Klick-Registrierung und offener Testmodus:** Wir übernehmen den barrierefreien Testmodus („Zuerst ausprobieren“) für Textfragen. Eine optionale Registrierung für erweiterte Funktionen lösen wir komfortabel über einen Ein-Klick-Anmeldebutton (z. B. via Apple-ID) und verzichten vollständig auf komplizierteSMS-Codes oder Bilderrätsel.
5.  **Dauerhaft sichtbarer, unmissverständlicher Sende-Knopf:** Der Sende-Button darf nicht erst dynamisch erscheinen, sobald Text getippt wird. Er muss als dauerhafte, große Schaltfläche mit der Aufschrift „Frage senden“ neben dem Textfeld platziert sein.
6.  **Integrierter Schieberegler für die Schriftgröße:** Um Senioren den umständlichen Weg über das iOS-Kontrollzentrum zu ersparen (Video 1 @ 07:51), integrieren wir direkt in unseren App-Einstellungen eine stufenlose Anpassung der Textgröße für alle Bildschirme.
7.  **Unmissverständliche Kündigungs- und Limit-Aufklärung:** Wir beugen Missverständnissen vor, indem wir in den Kontoeinstellungen explizit darauf hinweisen, dass das Löschen der App ein Abonnement nicht automatisch kündigt, und bieten eine leicht verständliche Anleitung für den Kündigungsweg im App Store an.

---

## Lücken (was kein Video zeigt)

Die folgenden Aspekte des App-Betriebs und der Benutzeroberfläche werden in keinem der ausgewerteten Videos gezeigt oder thematisiert:

*   **Der vollständige, fehlerfreie Workflow einer statischen Foto-Aufnahme direkt aus dem In-App-Kameramodus heraus bis zur Antwort:** Entweder wird der Upload aus der Galerie gezeigt (Video 24, 28), der Kamera-Zugriff wird mangels Rechten abgebrochen (Video 28 @ 00:46), oder es wird ausschließlich Live-Video-Streaming (Vision) demonstriert (Video 12, 13).
*   **Die visuelle Darstellung des eigentlichen In-App-Bezahlvorgangs auf dem Smartphone:** Kein Video zeigt das Aufpoppen der offiziellen Apple App Store oder Google Play Store Zahlungsmasken (Face ID Bestätigung, Kreditkartenauswahl auf dem Mobiltelefon). Es wird lediglich die Weboberfläche bei der Kreditkarteneingabe gezeigt (Video 16 @ 00:46).
*   **Ein vollständiges Sprach-zu-Sprach-Gespräch in deutscher Sprache:** Alle gezeigten Dialoge im Advanced Voice Mode finden ausnahmslos auf Englisch statt.
*   **Der direkte Übergang von einer Kontingentsperre („Sie haben Ihr Limit erreicht“) in den Upgrade-Bezahlprozess:** Es wird nicht gezeigt, ob und wie der Nutzer direkt aus einer Sperrmeldung heraus barrierefrei ein Abonnement abschließen kann.
*   **Die Kündigung eines Abonnements über alternative Drittanbieter-Zahlungswege:** Es werden ausschließlich die Kündigungspfade über Apple-Abonnements, Google-Abonnements oder direkt über Kreditkarte im Web-Interface (Stripe) gezeigt. Gängige Mobil-Zahlungswege wie PayPal oder Klarna werden nicht behandelt.

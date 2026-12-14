# Bildschirm-Katalog aus Videos: Haltungscheck

Grundlage: 46 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:33 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Bildschirm-Katalog: Trainings-Tagebuch & Haltungscheck

**Ablagepfad:** `docs/leitbild/videos/Haltungscheck/`  
**Hintergrund:** Chat „Trainings-Tagebuch · Leitbild“ (Zweig `claude/training-leitbild`), basierend auf Suchergebnissen aus `docs/leitbild/videos/Haltungscheck/suche.md` (13.12.2026 23:56 UTC).  
**Zweck:** Analyse und Strukturierung von Benutzeroberflächen, Abläufen und Designmustern der Marktführer (Hevy als Nr. 1, Strong als Nr. 2, Fitbod als Nr. 3) zur Definition des eigenen Leitbilds.

---

## Übersicht

Die folgende Tabelle gibt eine Übersicht über alle analysierten Bildschirme der untersuchten Apps (Hevy, Strong, Fitbod), ihren primären Zweck und ihre Erreichbarkeit im jeweiligen System.

| Nr. | Bildschirmname | Zweck in einem Satz | Erreichbar über | Belege (Video-Nr.) |
| :--- | :--- | :--- | :--- | :--- |
| **B1** | Willkommen & Registrierung | Einstiegsbildschirm zur Erstellung eines Benutzerkontos oder zum Login. | Erststart der App | V1, V7, V8, V9, V18, V22, V30, V36, V40 |
| **B2** | Einheitenauswahl & Maße | Festlegung der globalen Maßeinheiten für Gewichte, Distanzen und Körpermaße. | Onboarding-Ablauf nach Registrierung | V7, V8, V9, V18 |
| **B3** | Onboarding-Fragebogen | Erfassung nutzerspezifischer Fitnessdaten, Ziele und Ausstattungsmerkmale. | Onboarding-Ablauf nach Einheitenauswahl | V22, V32, V50 |
| **B4** | Health-Integration | Abfrage der Berechtigungen zur Synchronisation mit externen Gesundheitsplattformen. | Onboarding-Ablauf oder Einstellungen | V1, V8, V9, V22, V50 |
| **B5** | Home / Social Feed | Zentraler Feed zur Anzeige von Aktivitäten, Trainings-Beiträgen und Interaktionen. | Menüleiste (Tab „Home“ / „Feed“) | V1, V2, V3, V4, V7, V9, V14, V22, V24, V25, V30, V33 |
| **B6** | Startseite Training | Haupt-Hub zum Starten leerer Einheiten, eigener Routinen oder vordefinierter Pläne. | Menüleiste (Tab „Workout“ / „Start Workout“) | V1, V2, V3, V4, V5, V7, V8, V9, V14, V15, V18, V19, V22, V23, V24, V25, V30, V31, V34, V35, V36, V42, V44, V46, V47, V48, V49, V50 |
| **B7** | Übungsverzeichnis & Suche | Datenbank zur Auswahl, Filterung und Suche von Trainings- und Haltungsübungen. | Menüleiste (Tab „Exercises“) oder „+ Add Exercise“ | V1, V3, V4, V7, V9, V11, V14, V15, V21, V24, V25, V26, V31, V33, V34, V35, V36, V37, V42, V43, V44, V45, V47, V49, V50, V51 |
| **B8** | Übungs-Detailseite | Anzeige von 2D/3D-Ausführungsanimationen, Zielmuskeln, Rekorden und Verlauf. | Tipp auf Übungsname im Verzeichnis oder Log | V2, V3, V4, V5, V6, V10, V11, V12, V19, V21, V22, V24, V25, V26, V28, V31, V33, V34, V36, V37, V42, V43, V44, V45, V47, V48, V49, V50, V51 |
| **B9** | Eigene Übung erstellen | Eingabemaske zur Definition benutzerdefinierter Übungen mit Typen und Muskelgruppen. | Button „Create“ / „+ Custom Exercise“ | V5, V7, V10, V11, V12, V24, V25, V26, V28, V31, V33, V36, V42 |
| **B10** | Aktives Training | Echtzeit-Eingabemaske für das Protokollieren von Sätzen, Gewichten und Notizen. | Button „Start Empty Workout“ oder „Start Routine“ | V1, V2, V5, V7, V9, V15, V18, V19, V21, V22, V23, V24, V25, V26, V31, V32, V33, V34, V35, V36, V37, V38, V39, V41, V42, V43, V44, V45, V46, V47, V48, V49, V50 |
| **B11** | Pausen-Timer | Automatisches oder manuelles Overlay zur Überwachung der Satzpausen. | Nach Abhaken eines Satzes oder Timer-Icon | V1, V2, V4, V5, V6, V15, V19, V21, V22, V23, V24, V25, V31, V33, V34, V35, V36, V39, V42, V44, V46, V47, V48, V49 |
| **B12** | Satztyp-Auswahl | Menü zur Deklaration von Aufwärm-, Arbeits-, Versagens- oder Reduktionssätzen. | Tipp auf Satznummer im aktiven Training | V1, V3, V5, V6, V9, V10, V12, V19, V21, V23, V25, V26, V28, V32, V34, V36, V38, V39, V44 |
| **B13** | Hantelscheiben-Rechner | Grafische Orientierungshilfe zur korrekten Bestückung von Langhantelstangen. | Tastatur-Schnittstelle im aktiven Training | V4, V15, V33, V34, V36, V44 |
| **B14** | Routine-Editor | Entwurfsmaske zum Anlegen, Strukturieren und Abspeichern von Trainingsplänen. | Button „New Routine“ / „+ Template“ | V1, V2, V3, V4, V8, V9, V10, V11, V15, V19, V24, V26, V28, V31, V34, V35, V36, V42, V44 |
| **B15** | Routinen-Explorer | Übersicht und Suchfunktion für vorgefertigte Programme und Vorlagen. | Button „Explore Routines“ / „Explore“ | V1, V2, V4, V7, V8, V9, V18, V22, V24, V25, V30, V34, V35, V36, V39, V40, V42, V49 |
| **B16** | Trainings-Zusammenfassung | Visualisierter Erfolgsbildschirm nach dem Abspeichern eines Trainings. | Button „Finish“ -> „Save“ / „Log Workout“ | V1, V2, V7, V9, V15, V18, V22, V23, V24, V25, V26, V34, V35, V36, V42, V44, V46, V47, V49 |
| **B17** | Trainingsverlauf | Chronologische Historie aller beendeten Trainingseinheiten. | Menüleiste (Tab „History“ / „Log“) | V3, V4, V9, V14, V15, V19, V22, V24, V25, V26, V34, V35, V36, V37, V38, V39, V42, V44, V45, V46, V47, V48, V49 |
| **B18** | Statistiken & Diagramme | Analytische Aufbereitung der Leistungsdaten über frei wählbare Zeiträume. | Dashboard oder Profilseite | V1, V2, V3, V4, V5, V6, V9, V14, V15, V21, V22, V23, V24, V25, V26, V28, V30, V31, V33, V36, V37, V42, V43, V44, V45, V46, V47, V48, V49 |
| **B19** | Körpermaße | Protokollierung und Verlaufskontrolle von Körpergewichten und Umfängen. | Dashboard-Button „Measures“ | V1, V2, V3, V4, V8, V9, V14, V15, V22, V23, V24, V25, V34, V36, V37, V42, V44, V45, V47, V48, V49 |
| **B20** | Athletenvergleich | Vergleichende Analyse von Trainingskennzahlen und Rekorden zweier Profile. | Button „Compare“ auf fremden Profilen | V4, V7, V22, V33, V42, V43, V44 |
| **B21** | Bezahlseite | Verkaufsmaske für Pro/Elite-Upgrades mit Abos und Preisübersichten. | Profil -> „Manage Subscription“ oder gelber PRO-Button | V1, V3, V4, V7, V8, V9, V12, V14, V18, V22, V23, V24, V26, V28, V31, V36, V42, V44, V45, V46, V47, V49, V50 |
| **B22** | App-Einstellungen | Konfigurationsmenü für Einheiten, Privatsphäre, Designs und Datenimporte. | Zahnrad-Icon im Profil-Tab | V3, V4, V5, V6, V14, V22, V24, V25, V28, V31, V36, V37, V38, V42, V44 |
| **B23** | Benutzerprofil | Öffentliche oder private Übersicht der eigenen Aktivitäten, Meilensteine und Follower. | Menüleiste (Tab „Profile“ / „You“) | V1, V2, V3, V4, V6, V7, V8, V9, V14, V15, V19, V22, V23, V24, V25, V26, V28, V30, V31, V34, V36, V37, V38, V42, V43, V44, V45, V46, V47, V48 |

---

## Bildschirme

### B1: Willkommen & Registrierung
* **Zweck:** Einstiegsbildschirm für neue und bestehende Nutzer zur Erstellung eines Benutzerkontos oder zum Anmelden.
* **Inhalt von oben nach unten:**
  1. Hevy- oder Strong-Logo mit App-Grafik/Hintergrundbild im Fitnessstudio.
  2. Begrüßungs-Slogan: `"Sign up to get started 🏋️"` / `"Sign up to get started 🥳"` (*Registrieren, um loszulegen*) bzw. `"Connect with athletes who share your goals"` (*Verbinde dich mit Athleten, die deine Ziele teilen*).
  3. Schaltfläche: `"Sign up with Google"` / `"Sign in with Google"` (*Mit Google registrieren / anmelden*).
  4. Schaltfläche: `"Sign up with Email"` / `"Sign up with Apple"` (*Mit E-Mail registrieren / Mit Apple registrieren*).
  5. Textlink: `"Already have account? Log in"` (*Bereits ein Konto? Anmelden*).
  6. *(Nach Wahl von Registrieren)* Eingabefeld: `"Username"` (*Benutzername*). Falls besetzt, erscheint rote Fehlermeldung: `"Username already exists"` (*Benutzername existiert bereits*).
  7. *(Bei Strong)*: Option `"Continue with Facebook"` (*Mit Facebook fortfahren*).
* **Knöpfe und Gesten:**
  * Tipp auf *Google / Apple / Facebook*: Öffnet das jeweilige System-Anmeldefenster. Nach erfolgreicher Authentifizierung Weiterleitung zu **B2**.
  * Tipp auf *Email*: Öffnet Formular zur Eingabe von E-Mail, Passwort (min. 6 Zeichen) und Username.
  * Tipp auf *Log in*: Öffnet Anmeldebildschirm mit Feldern für E-Mail/Username und Passwort.
  * Tipp auf *Continue* (nach Username-Eingabe): Führt bei erfolgreicher Echtzeit-Verfügbarkeitsprüfung des Benutzernamens zu **B2**.
* **Weg dorthin:** Start der App (0 Tipps).
* **Unterschiede:**
  * **Hevy:** Verpflichtende Vergabe eines Benutzernamens mit Echtzeit-Validierung vor dem Weitergehen.
  * **Strong:** Bietet auf dem Willkommens-Screen direkt ein `"Skip"` (*Überspringen*) oben links an, um die App ohne Registrierung zu nutzen.
* **Belege:** V1 [00:27], V7 [00:00], V8 [00:42], V9 [04:41], V18 [00:14], V36 [01:39], V40 [00:38].

---

### B2: Einheitenauswahl & Maße
* **Zweck:** Erstkonfiguration der globalen Anzeige- und Messparameter unmittelbar nach der Kontoerstellung.
* **Inhalt von oben nach unten:**
  1. Überschrift: `"Select Units"` (*Einheiten auswählen*).
  2. Sektion: `"Weight"` (*Gewicht*) mit Umschalt-Segmenten `"kg"` (metrisch, standardmäßig ausgewählt) und `"lbs"` (imperial).
  3. Sektion: `"Distance"` (*Distanz*) mit Segmenten `"kilometers"` (standardmäßig ausgewählt) und `"miles"`.
  4. Sektion: `"Body Measurements"` (*Körpermaße*) mit Segmenten `"cm"` und `"in"` (standardmäßig ausgewählt).
  5. Blauer Haupt-Aktionsbutton: `"Continue"` (*Weiter*).
* **Knöpfe und Gesten:**
  * Tipp auf die Segmente: Ändert die Auswahl der jeweiligen Einheit (Zustandswechsel wird visuell durch blaue Füllung markiert).
  * Tipp auf *Continue*: Speichert die Präferenzen und leitet weiter zu **B3** bzw. **B21** (Paywall).
* **Weg dorthin:** Registrierungsabschluss in **B1** (1 Tipp).
* **Unterschiede:** Keine maßgeblichen Unterschiede in den Hevy-Versionen belegt. Strong und Fitbod integrieren diese Abfrage direkt in ihre Einstellungsmenüs oder führen sie im Rahmen eines breiteren Onboarding-Fragebogens (**B3**) durch.
* **Belege:** V7 [00:21], V8 [01:23], V9 [06:03], V18 [00:18].

---

### B3: Onboarding-Fragebogen
* **Zweck:** Gezielte Bedarfs- und Zielanalyse zur Bereitstellung personalisierter Trainingsprogramme oder Vorlagen.
* **Inhalt von oben nach unten:**
  * *(Bei Hevy Trainer - V32 / Fitbod - V50):* Segmentierter Fortschrittsbalken am oberen Bildschirmrand.
  * *(Onboarding Hevy - V22):*
    1. Seite 1: `"When is your birthday?"` (*Wann ist dein Geburtstag?*) mit einem Scroll-Rad für Monat, Tag und Jahr. Hinweis: `"Data pre-filled from Apple Health"` (*Daten aus Apple Health vorausgefüllt*).
    2. Seite 2: `"What is your weight?"` (*Was ist dein Gewicht?*) mit Registern für `"Kilograms"` / `"Pounds"` und Scroll-Rad.
    3. Seite 3: `"What is your height?"` (*Was ist deine Größe?*) mit Registern für `"Centimeters"` / `"Feet and inches"` und Scroll-Rad.
    4. Seite 4: `"What is your top goal?"` (*Was ist dein Hauptziel?*) mit Kacheln `"Build Muscle"` (*Muskeln aufbauen*), `"Gain Strength"` (*Kraft aufbauen*) und `"Fat Loss"` (*Fettabbau*).
    5. Seite 5: `"How much training experience do you have?"` (*Wie viel Trainingserfahrung hast du?*) mit Auswahl `"Beginner (0-1 years)"` (*Anfänger*), `"Intermediate (1-3 years)"` (*Fortgeschritten*) und `"Advanced (3+ years)"` (*Erfahren*).
    6. Seite 6: `"Would you like to build your own workouts or be guided?"` (*Möchtest du eigene Workouts erstellen oder angeleitet werden?*). Optionen: `"I want to build my own workouts"` / `"I want to be guided"`.
    7. Seite 7: `"What equipment do you have available?"` (*Welches Equipment hast du zur Verfügung?*) mit Checkboxen: `"Full Gym"`, `"Barbell"`, `"Dumbbell"`, `"Machine"`.
    8. Seite 8: `"How often do you want to work out?"` (*Wie oft möchtest du trainieren?*) mit Zahlen `"1 per week"` bis `"6 per week"`. Option `"5 per week"` ist mit blauem Label `"Recommended"` (*Empfohlen*) markiert.
* **Knöpfe und Gesten:**
  * Scroll-Gesten auf den Rädchen: Ändert numerische Werte.
  * Tipp auf eine Kachel/Option: Wählt den Parameter aus und hebt ihn farbig hervor.
  * Tipp auf den blauen/roten Button `"Continue"` / `"Next"`: Wechselt zur nächsten Frage im Ablauf.
* **Weg dorthin:** Einheitenauswahl in **B2** abgeschlossen (1 Tipp).
* **Unterschiede:**
  * **Hevy:** Fokussiert sich im klassischen Onboarding auf grundlegende biometrische Daten und Trainingspräferenzen (V22). Im Hevy-Trainer-Ablauf (V32) werden spezifische Fitnessstufen und Fokusbereiche (z. B. `"Chest"` / `"Balanced Program"`) abgefragt.
  * **Fitbod:** Integriert tiefe Abfragen zur Konsistenz (`"Fitness Habit"`, z. B. `"I struggle with consistency"`) und lässt den Nutzer den Trainingsort direkt nach Studiogröße (`"Large Gym"` / `"Small Gym"`) filtern (V50).
* **Belege:** V22 [03:42–04:06], V32 [00:25–00:45], V50 [00:35–00:55].

---

### B4: Health-Kopplung
* **Zweck:** Einholung der Berechtigungen für den Austausch von Fitness-, Aktivitäts- und Gewichtsdaten mit Apple Health oder Android Health Connect.
* **Inhalt von oben nach unten:**
  1. Header-Grafik mit einem Briefumschlag- oder Health-Plattform-Symbol.
  2. Titel: `"Health Connect"` oder `"Enable Health Connect"` / `"Enable Apple Health"`.
  3. Beschreibungstext: `"Enable permissions to Android Health Connect so Hevy can report data about your workouts and measurements."` (*Berechtigungen aktivieren, damit Hevy Trainingsdaten und Maße melden kann*).
  4. Optionale Funktions-Auflistung mit Schaltern für Datenklassen: `"Body fat"` (*Körperfett*), `"Weight"` (*Gewicht*), `"Exercise"` (*Training*), `"Heart rate"` (*Herzfrequenz*), `"Total calories burned"` (*Kalorienverbrauch*).
  5. Haupt-Aktionsbutton: `"Enable Health Connect"` / `"Get started"`.
  6. Text-Link darunter: `"Not Now"` (*Jetzt nicht*).
* **Knöpfe und Gesten:**
  * Tipp auf *Enable*: Öffnet den systemseitigen Berechtigungsdialog von Android (Health Connect) oder iOS (Apple Health), in dem der Nutzer Schieberegler aktivieren und bestätigen muss. Danach Weiterleitung zu **B21** (Paywall).
  * Tipp auf *Not Now*: Überspringt die Integration und führt direkt zur Paywall.
* **Weg dorthin:** Onboarding-Fragebogen (**B3**) beendet bzw. nach der Einheitenauswahl (**B2**) (1 Tipp).
* **Unterschiede:** Keine maßgeblichen Unterschiede; Hevy und Fitbod nutzen die nativen System-Dialoge nach Aktivierung durch den In-App-Trigger.
* **Belege:** V1 [01:37], V8 [01:43–01:59], V9 [06:36–06:51], V22 [03:42], V50 [00:51].

---

### B5: Home / Social Feed
* **Zweck:** Einstiegs- und Interaktionsbildschirm für soziale Netzwerkaktivitäten, in dem Workouts von Freunden, gefolgten Athleten und eigene Logs dargestellt werden.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Ganz links Dropdown-Menü `"Home"`. Rechts daneben Lupe-Symbol (`"Search user"` / *Nutzer suchen*), Glocken-Symbol (Benachrichtigungen) und Sprechblasen- oder Chat-Symbol (V4, V30, V33).
  2. **Aktions-Banner:** Saisonal eingeblendete Werbebanner, z. B. `"50% OFF Summer Sale!"` mit Countdown-Timer (V3).
  3. **Aktivitätszusammenfassung:** Eigene Kurzstatistik am oberen Rand, z. B. `"0min"`, `"1,000 kg"` (V7).
  4. **Begrüßungskarte:** Willkommensgruß des Gründers Guillem Ros: `"Hey [Username]! My name is Guillem, I built Hevy...` mit einem blauen `"Follow"`-Button (V1, V14, V30).
  5. **Suggested Athletes (Vorgeschlagene Athleten):** Horizontales, wischbares Karussell mit Profilbildern und blauen `"Follow"`-Knöpfen sowie der Schaltfläche `"+ Invite a friend"` (*Freund einladen*) (V1, V14, V22, V30).
  6. **Feed-Einträge (Chronologische Liste):** 
     * Kopfbereich: Profilbild, Name (z. B. `"guillemros"`), Workout-Titel (z. B. `"Afternoon workout"`), Distanz/Volumen, verzeichnete Rekorde (V14, V22).
     * Anatomische Muskelkarte: Visuelle Vorschau der trainierten Muskelgruppen (V26).
     * Interaktions-Leiste: Like-Symbol (Herz/Daumen hoch), Kommentarfeld (`"Add a comment..."`) und Teilen-Symbol (V3, V14, V22).
  7. **Abschluss-Hinweis:** Am Ende des Feeds erscheint die Meldung: `"No more content 🥳"` (*Kein weiterer Inhalt*).
* **Knöpfe und Gesten:**
  * Wischgeste vertikal: Scrollt durch die Beiträge gefolgter Athleten.
  * Tipp auf *Follow*: Abonniert einen vorgeschlagenen Athleten direkt aus dem Feed.
  * Tipp auf *Like (Herz/Daumen)*: Markiert einen Beitrag als „Gefällt mir“.
  * Tipp auf das Tab-Icon *Workout* in der Menüleiste: Wechselt direkt zu **B6**.
* **Weg dorthin:** Startseite der App nach erfolgreicher Ersteinrichtung bzw. Klick auf den Tab „Home“ / „Feed“ in der Menüleiste (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Extrem ausgeprägter Fokus auf die Social-Feed-Komponente als Standard-Einstiegs-Tab (V24).
  * **Strong (Nr. 2):** Besitzt laut V14, V43, V45 **keine Community-Funktion** und keinen Social Feed. Der erste Reiter ist dort das persönliche Profil oder der Trainingsverlauf.
  * **Fitbod (Nr. 3):** Besitzt ebenfalls keinen integrierten Social Feed im Stile eines Netzwerks, sondern fokussiert sich auf reine Trainingslogs.
* **Belege:** V1 [01:58–02:08], V3 [00:47], V4 [00:55], V7 [01:05–01:09], V14 [00:30–00:43], V22 [01:12], V24 [05:43], V30 [00:26–01:03], V33 [00:23].

---

### B6: Startseite Training
* **Zweck:** Zentraler Ausgangspunkt zum Starten einer Trainingseinheit, zum Verwalten und Bearbeiten von Vorlagen (Routines) und zum Durchsuchen von vorgefertigten Trainingsprogrammen.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Links Dropdown-Menü `"Routines"` / `"Workout"` (V32). Rechts oben das Zahnrad-Symbol für Einstellungen und ein gelbes, auffälliges `"PRO"`- oder `"PRO"-Badge` (V7, V18, V31, V36).
  2. **Sektion „Quick Start“ (Schnellstart):** Ein dominanter, schwarzer oder blauer Haupt-Aktionsbutton mit dem Text `"+ Start Empty Workout"` / `"Start an Empty Workout"` (*Leeres Training starten*) und einem Plus-Symbol (V1, V7, V14, V18, V34, V35, V36).
  3. **Sektion „Routines“ (Routinen):** Darunter die Überschrift `"Routines"`. Zwei nebeneinanderliegende quadratische Kacheln:
     * Links: `"New Routine"` / `"+ Template"` (*Neue Routine / Vorlage*) mit einem Dokumenten- oder Kalender-Plus-Symbol (V7, V14, V18, V34, V35, V36).
     * Rechts: `"Explore Routines"` / `"Explore"` (*Routinen erkunden*) mit einer Lupe oder einem Kompass-Symbol.
  4. **Ordner-Struktur (Routinen-Ordner):** Einklappbare Ordner-Karten zur Organisation (z. B. `"2026 Winter Cut (5)"` oder `"Starting Strength (2)"`) (V24, V48).
  5. **Routinen-Liste (My Routines / My Templates):** Karten der angelegten Trainingsschablonen (z. B. `"Heavy Push"`). Jede Kachel zeigt:
     * Routinenname (z. B. `"Friday: Chest + Arms"`).
     * Eine Kurzübersicht der enthaltenen Übungen als Textzeile (z. B. `"Squat x5, Bench Press x5..."`).
     * Einen blauen/grünen Button: `"Start Routine"` / `"Start Workout"` (V4, V24, V42, V48).
  6. **Infobanner / Hilfecenter:** Am unteren Rand eine dunkelblaue Karte mit der Aufschrift `"How to get started"` (*Wie man anfängt*) mit einem Pfeil nach rechts (V7, V15, V18).
* **Knöpfe und Gesten:**
  * Tipp auf *Start Empty Workout*: Öffnet unmittelbar **B10** zur Echtzeit-Erfassung ohne Vorlage.
  * Tipp auf *New Routine*: Führt zu **B14** (Routine-Editor).
  * Tipp auf *Explore*: Führt zu **B15** (Explorer).
  * Tipp auf *Start Routine* auf einer Routinenkarte: Startet das Training direkt mit dieser Vorlage und führt zu **B10**.
  * Gedrückthalten einer Routine-Karte: Ermöglicht das Verschieben per Drag & Drop in Ordner (V31, V10).
* **Weg dorthin:** Klick auf den Reiter „Workout“ / „Start Workout“ in der Menüleiste (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Nutzt standardmäßig einklappbare Ordner und einen schwarzen Hauptbutton für das leere Training.
  * **Strong (Nr. 2):** Der Schnellstart-Button `"Start an Empty Workout"` ist auffallend blau oder orange. In der Gratis-Version blockieren nicht löschbare Beispiel-Vorlagen („Example Templates“) dauerhaft den unteren Bereich der Liste, was in V42 als störend bemängelt wird.
  * **Fitbod (Nr. 3):** Zeigt direkt im Trainingsreiter den Zustand der Muskelerschöpfung in Prozenten an, bevor der schwebende rote Button `"Start Workout"` gedrückt wird (V49, V50).
* **Belege:** V1 [02:27], V4 [01:56], V7 [00:34], V8 [03:37], V9 [11:06], V14 [02:04], V15 [04:47–05:08], V18 [01:05], V22 [05:36], V24 [04:38], V30 [01:09], V34 [00:14], V35 [00:00], V36 [06:50], V42 [01:23], V44 [01:03], V47 [00:41], V48 [00:05], V49 [01:14], V50 [01:09].

---

### B7: Übungsverzeichnis & Suche
* **Zweck:** Umfassende Datenbank zur Recherche, Filterung und Auswahl von standardisierten und selbst erstellten Übungen.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Überschrift `"Add Exercise"` / `"Exercises"`. Rechts oben befindet sich der Button `"Create"` / `"+ Custom Exercise"` (*Erstellen / Eigene Übung*) zum Anlegen neuer Übungen (V7, V11, V14, V34, V37).
  2. **Suchzeile:** Eingabefeld `"Search exercise"` / `"Search"` mit Lupe-Symbol. Reagiert in Echtzeit bei Eingabe (V1, V6, V7, V14, V34, V37).
  3. **Filter-Dropdowns:** Zwei nebeneinanderliegende Filterknöpfe:
     * Links: `"All Equipment"` (*Alle Geräte / Ausrüstung*).
     * Rechts: `"All Muscles"` (*Alle Muskeln / Körperteile*) (V1, V4, V7, V14, V34, V37).
  4. **Muskelgruppen-Piktogramme (nur bei Hevy):** Horizontale Liste oder Raster mit Symbolen für Abdominals, Abductors, Adductors, Biceps, Calves, Chest, Glutes, Hamstrings, Lats, Lower Back, Quadriceps, Shoulders, Triceps etc. (V1).
  5. **Übungsliste (Ergebnisse):** Gliedert sich in `"Popular Exercises"` (*Beliebte Übungen*) bzw. `"Recent Exercises"` (*Kürzlich verwendet*) und `"All Exercises"`. Jede Zeile zeigt:
     * Links ein kreisrundes, animiertes Vorschaubild (Bewegungsablauf) oder ein Strichmännchen-Symbol (V1, V14, V33).
     * Mittig den Übungsnamen (z. B. `"Bench Press (Barbell)"`) und die betroffene Muskelgruppe (z. B. `"Chest"`).
     * Rechts eine kreisförmige Checkbox für die Mehrfachauswahl (V1, V7, V14, V34).
     * In der Strong-App wird ganz rechts zusätzlich die persönliche Bestleistung angezeigt (z. B. `"235 lb x 1"`) (V37).
  6. **A-Z Schnell-Scrollleiste:** Alphabetische Schnellwahlleiste am rechten Bildschirmrand zur schnellen Navigation bei langen Listen (V14, V34, V37, V38).
  7. **Hinzufügen-Balken (schwebend am unteren Rand):** Breiter, blauer oder grüner Button mit der Aufschrift `"Add X exercises"` (*X Übungen hinzufügen*) (V1, V6, V7).
* **Knöpfe und Gesten:**
  * Tipp auf eine Übungszeile: Markiert das Auswahlhäkchen.
  * Tipp auf das blaue Fragezeichen-Symbol oder den Übungsnamen: Führt direkt zur Übungs-Detailseite (**B8**).
  * Tipp auf *Add*: Übernimmt die ausgewählten Übungen in den aktuellen Trainings-Log (**B10**) oder Editor (**B14**) und schließt das Verzeichnis.
  * Swipe vertikal auf der A-Z-Leiste: Springt direkt zum entsprechenden Anfangsbuchstaben in der Liste.
* **Weg dorthin:** Tipp auf den Button `"+ Add Exercise"` im aktiven Training (**B10**) oder im Routine-Editor (**B14**) (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Bietet feingliedrige, grafische Muskelgruppen-Piktogramme direkt unter der Suchleiste und zeigt Live-GIF-Animationen in der Liste.
  * **Strong (Nr. 2):** Nutzt eine markante A-Z Schnellwahlleiste am rechten Rand und blendet persönliche Bestleistungen direkt in der Suchliste ein. Hat ein schlichteres Strichmännchen-Design.
  * **Fitbod (Nr. 3):** Unterteilt die Suche strikt in zwei voneinander getrennte, icon-basierte Raster („Explore by Muscle Groups“ / „Explore by Equipment“) (V51).
* **Belege:** V1 [02:44–03:15], V4 [02:00], V7 [00:42–00:45], V11 [01:02], V14 [01:00–01:08], V14 [02:50–03:13], V18 [01:13], V24 [10:44], V25 [00:27], V26 [01:05], V31 [01:19], V33 [01:11], V34 [00:31], V37 [00:11–00:12], V38 [01:44], V39 [00:02], V41 [00:24], V42 [05:04], V47 [02:10], V51 [00:50–00:54].

---

### B8: Übungs-Detailseite
* **Zweck:** Detaillierte Informationsseite zu einer spezifischen Übung mit Bewegungsvideos, Muskelkarten, bebilderten Anleitungen und historischen Leistungsdaten.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Name der Übung als Überschrift (z. B. `"Bench Press (Barbell)"`). Oben rechts Button `"Edit"` / `"See Your Stats"` (*Bearbeiten*) (V22, V37).
  2. **Navigationsreiter (Tabs unter dem Header):**
     * Bei Hevy (V3, V22, V24, V26): `"Summary"` (*Zusammenfassung*), `"History"` (*Verlauf*), `"How to"` (*Anleitung*), `"Leaderboard"` (*Bestenliste*).
     * Bei Strong (V6, V36, V37, V48): `"About"` (*Info*), `"History"`, `"Charts"` (*Diagramme*), `"Records"` (*Rekorde*).
  3. **Visualisierung (im About-/Summary-Tab):**
     * Eine animierte Loop-Grafik (GIF oder kurzes Video) der Übungsausführung (V3, V22, V24, V26, V36, V37, V48).
     * **Anatomische Muskelkarte:** 2D- oder 3D-Körpermodell. Primär beanspruchte Muskeln leuchten rot (z. B. Quadrizeps bei Kniebeugen), sekundäre Muskeln gelb oder blau (V21, V22, V26).
  4. **Metadaten-Box:**
     * `"Primary"` (*Hauptmuskel*, z. B. `"Upper Back"`).
     * `"Secondary"` (*Hilfsmuskeln*, z. B. `"Lats, Biceps"`).
     * `"Equipment"` (*Ausrüstung*, z. B. `"Barbell"`) (V22).
  5. **Anleitungstext (im How to-Tab):** Nummerierte, schrittweise Textanleitung (z. B. Schritt 1 bis 7) (V3, V22, V26, V36, V37).
  6. **Interaktives Liniendiagramm:** Visualisiert die Kraftentwicklung über wählbare Zeiträume (Dropdown: `"Year"` / `"Last 12 weeks"`). Umschaltknöpfe für Metriken: `"Heaviest Weight"` (*Schwerstes Gewicht*), `"One Rep Max"` / `"1RM"` (*Maximalgewicht für 1 Wiederholung*) und `"Best Set Volume"` (*Bestes Satzvolumen*) (V3, V19, V21, V25, V26, V28).
  7. **Personal Records (Persönliche Rekorde):** Boxen für historische Höchstwerte:
     * `"Heaviest Weight"` (z. B. `"140 lbs"`).
     * `"Best 1RM"` (z. B. `"191.78 lbs"`).
     * `"Best Set Volume"`.
     * `"Best Session Volume"` (V4, V19, V22, V25, V26).
  8. **Tabelle „Set Records / Reps“:** Matrix von 1 bis 12 Wiederholungen mit Angabe der jeweils historischen Bestleistung und dem Datum (V19, V26, V36, V37).
  9. **Historische Liste (im History-Tab):** Chronologische Liste aller vergangenen Einheiten, die diese spezifische Übung enthielten, mit exakten Gewichten und Wiederholungen (V22, V24, V36, V37).
* **Knöpfe und Gesten:**
  * Wischgeste horizontal auf dem Liniendiagramm: Aktiviert ein Fadenkreuz zur präzisen Anzeige einzelner Datenpunkte mit Datum (V37).
  * Tipp auf die Tab-Reiter: Wechselt die Informationskategorie.
  * Tipp auf den Drei-Punkte-Button im Diagramm (bei Strong): Öffnet Option `"+ Add to Profile"` zum Pinnen des Charts auf das Dashboard (V37).
* **Weg dorthin:** Tipp auf einen Übungsnamen im Verzeichnis (**B7**) oder im aktiven Training (**B10**) (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Bietet im Summary-Tab integrierte Leaderboards (Bestenlisten) unter den globalen Nutzern und zeigt anatomisch differenzierte 3D-Muskelkarten.
  * **Strong (Nr. 2):** Strukturiert die Historie und die Diagramme in getrennte Reiter. Bietet die Möglichkeit, spezifische Diagramme direkt aus diesem Screen auf das Profil-Dashboard (**B23**) zu pinnen.
  * **Fitbod (Nr. 3):** Das Anleitungsvideo lässt sich in der Abspielgeschwindigkeit anpassen (z. B. `"0.5 x"` für Zeitlupe) und verfügt über umschaltbare Kameraperspektiven (V49).
* **Belege:** V2 [03:57–04:09], V3 [01:04–01:26], V4 [06:43–07:03], V6 [02:12–02:42], V11 [02:05], V12 [01:06], V19 [03:02–03:04], V21 [00:04–00:07], V22 [06:51–07:07], V24 [06:18–06:30], V24 [13:20–13:48], V25 [01:40–01:44], V26 [00:31–00:33], V26 [01:12], V28 [03:42–03:43], V36 [03:40–04:25], V37 [00:17–02:37], V42 [06:58–07:08], V43 [01:05], V44 [01:21], V45 [01:37], V47 [03:06–04:27], V48 [01:21], V49 [04:53–05:15], V50 [01:21–01:31].

---

### B9: Eigene Übung erstellen
* **Zweck:** Eingabemaske zur Anlage nutzerdefinierter Übungseinträge, wenn diese nicht in der standardmäßigen Bibliothek vorhanden sind.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Überschrift `"Create Custom Exercise"` / `"Create"` / `"Create New Exercise"`. Speichern-Button `"Save"` oben rechts.
  2. **Eingabefeld Name:** Textzeile `"Exercise Name"` / `"Name"` (z. B. `"Meadows Row"` oder `"Superman Holds"`).
  3. **Eingabefeld Übungstyp (Dropdown):** `"Exercise Type"` zur Festlegung der Datenfelder. Optionen:
     * `"Weight & Reps"` (*Gewicht & Wiederholungen* - Standard).
     * `"Reps Only"` (*Nur Wiederholungen*).
     * `"Weighted Bodyweight"` (*Körpergewicht mit Zusatzgewicht*).
     * `"Assisted Bodyweight"` (*Unterstütztes Körpergewicht*).
     * `"Duration"` (*Dauer*).
     * `"Weight & Duration"`.
     * `"Weight & Distance"`.
  4. **Eingabefeld Ausrüstung (Dropdown):** `"Equipment"` (z. B. `"Dumbbell"`, `"Kettlebell"`, `"Barbell"`, `"None"`).
  5. **Eingabefeld Hauptmuskelgruppe:** `"Primary Muscle Group"` mit Auswahlliste (z. B. `"Lower Back"` oder `"Cardio"`).
  6. **Eingabefeld Hilfsmuskeln:** `"Other Muscles"` / `"Secondary Muscle Group"` zur Mehrfachauswahl sekundärer Muskeln.
  7. **Medien-Upload:** Option `"Add Image"` / `"Add Photo"` zum Verknüpfen eines eigenen Fotos aus der Mediathek oder Aufnahme via Kamera.
* **Knöpfe und Gesten:**
  * Tipp auf *Save*: Validiert die Eingaben, speichert die Übung ab, versieht sie mit einem grauen `"Custom"`-Badge im Verzeichnis und schließt die Maske.
  * Tipp auf *Add Image*: Öffnet den systemseitigen Fotozugriff.
* **Weg dorthin:** Übungsverzeichnis (**B7**) öffnen -> Tipp auf `"Create"` / `"+ Custom Exercise"` oben rechts (2 Tipps).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Erlaubt neben Bildern auch das Hochladen eigener Demovideos für selbst erstellte Übungen, die direkt im Kopfbereich der Detailseite abgespielt werden (V3). Unterscheidet sehr detailliert zwischen den physikalischen Erfassungsmodi (z. B. assisted vs. weighted Bodyweight, V11).
  * **Strong (Nr. 2):** Besitzt eine etwas vereinfachtere Maske ohne tiefe Differenzierung der Bodyweight-Modi, erlaubt aber das Hinzufügen von Ausführungshinweisen.
  * **Fitbod (Nr. 3):** Besitzt laut V49 **keine Funktion zur Erstellung eigener Übungen**, was als erhebliche Schwäche des Systems bemängelt wird.
* **Belege:** V5 [10:04], V7 [00:42], V10 [14:25], V11 [01:32–03:49], V11 [04:24–05:45], V12 [01:06], V24 [10:41–10:43], V25 [00:27], V25 [01:47], V26 [01:19], V28 [03:45], V31 [01:21–01:53], V36 [05:30], V42 [05:30].

---

### B10: Aktives Training
* **Zweck:** Das funktionale Herzstück der Apps. Eine hochgradig interaktive Eingabemaske zur Echtzeit-Erfassung von Trainingsleistungen, Gewichten, Wiederholungen, Sätzen und Notizen während der physischen Aktivität.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Titel `"Log Workout"` / `"Afternoon Workout"` (bzw. Name der ausgeführten Routine, z. B. `"Push Day"`). Ganz oben links der Live-Zähler (Dauer, Volumen, Sätze, z. B. `"Duration: 1h 15min"`, `"Volume: 6,800 kg"`, `"Sets: 18"`). Ganz oben rechts der markante, blaue oder grüne Button `"Finish"` (*Beenden / Fertigstellen*) mit einem Häkchen- oder Zielflaggen-Symbol (V7, V21, V24, V26, V36).
  2. **Trainingsnotiz-Feld:** Eingabezeile `"Add notes here..."` für das gesamte Workout (V9, V34).
  3. **Übungs-Blöcke (Karten je Übung):**
     * Übungsname als Überschrift, rechts daneben drei blaue Punkte `...` für das Kontextmenü (Reorder, Replace, Superset).
     * Zeile `"Add routine notes here"` für spezifische Übungshinweise (V1, V9).
     * **Satz-Tabelle (Spalten):**
       * `"SET"` (*Satz*): Nummerierte Arbeitssätze (1, 2, 3) oder Symbole (gelbes „W“ für Warm-up, „F“ für Failure, „D“ für Drop-Satz) (V1, V32, V34, V36).
       * `"PREVIOUS"` (*Vorheriges*): Zeigt in grauer, inaktiver Schrift die Werte der letzten Woche an (z. B. `"100 kg x 10"`), um progressive Steigerung zu erleichtern (V1, V9, V24, V34, V35, V36).
       * `"KG"` / `"LBS"`: Numerisches Eingabefeld für das Gewicht.
       * `"REPS"` / `"KM"` / `"TIME"`: Numerisches Eingabefeld für Wiederholungen oder Dauer.
       * **Häkchen-Spalte (ganz rechts):** Kreisrundes, graues Kontrollkästchen. Bei Aktivierung färbt es sich sofort grün (Hevy, Strong) oder blau (Fitbod) und markiert den Satz als erledigt (V1, V7, V9, V34, V35, V36, V44).
     * Button `"+ Add Set"` (*Satz hinzufügen*) direkt unter der Tabelle (V1, V34, V36).
  4. **Pausen-Timer-Leiste (schwebend am unteren Rand):** Sobald ein Satz abgehakt wird, startet am unteren Rand der schwarze oder blaue Timer-Balken mit dem Countdown und den Knöpfen `"-15"`, `"+15"` und `"Skip"` (V1, V9, V31, V33).
  5. **Workout-Aktionsknöpfe:** Ganz unten die Buttons `"+ Add Exercise"` (*Übung hinzufügen*) (V1, V7, V34, V35, V36) und `"Cancel Workout"` / `"Discard Workout"` (*Abbrechen / Verwerfen*) in Rot (V2, V4, V34, V46).
* **Knöpfe und Gesten:**
  * Tipp auf *Häkchen*: Aktiviert das Kontrollkästchen (wird grün), startet den Pausen-Timer und kopiert bei Strong automatisch die Werte des vorherigen Satzes in die nächste leere Zeile (V36).
  * Tipp auf *PREVIOUS-Wert*: Kopiert die Vorwochenwerte per Autofill direkt in die aktuellen Eingabefelder (V19, V34, V35, V36).
  * Wischgeste nach links auf einer Satzzeile: Löscht die Zeile und blendet ein rotes Feld `"Delete"` ein (V19, V34, V36, V38, V44).
  * Gedrückthalten eines Übungsblocks: Ermöglicht das vertikale Umsortieren der Übungsreihenfolge via Drag & Drop (V19, V36, V44).
  * Tipp auf *Finish*: Validiert das Training und leitet weiter zu **B16** (Zusammenfassung). Bei unvollständigen Sätzen öffnet sich das Warn-Popup `"Invalid Sets"` (V25, V44).
* **Weg dorthin:** Startseite Training (**B6**) -> Tipp auf `"+ Start Empty Workout"` oder `"Start Routine"` (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Bietet eine integrierte, anpassbare Tastatur für RPE-Schnelleingaben über eine farbige Skala (z. B. `"9.5 Extremely Hard Effort"`) (V5). Ermöglicht das Minimieren des aktiven Log-Screens in eine schmale, im Hintergrund laufende Fußleiste, sodass der Nutzer während des Trainings die restliche App durchsuchen kann (V24).
  * **Strong (Nr. 2):** Zeigt direkt im aktiven Screen den `"progressive overload indicator"` an – ein farbiges Prozent-Badge (z. B. `"+11%"`), das die Volumensteigerung zur Vorwoche in Echtzeit berechnet (V46). Besitzt keine Pausenfunktion im Training; Schließen oder Abbrechen führt zum kompletten Datenverlust (V46).
  * **Fitbod (Nr. 3):** Blendet nach jedem Satz ein modales Feedback-Fenster `"Rate Your Last Set"` ein (Skala 0 bis 4+), um die Gewichts-KI für den nächsten Satz anzupassen (V50).
* **Belege:** V1 [03:57–04:18], V2 [10:01–11:55], V5 [01:35–02:30], V7 [00:34–00:54], V9 [17:42–23:25], V15 [02:26–02:44], V18 [01:11–01:27], V19 [00:21–01:18], V21 [00:00–00:02], V22 [02:24], V22 [06:34–06:41], V23 [00:32–00:39], V24 [05:14–05:15], V24 [12:16–12:28], V25 [02:00–02:35], V26 [01:38], V31 [03:35], V32 [00:07], V32 [00:47], V33 [00:05], V33 [01:40], V34 [00:16–03:10], V35 [00:10], V35 [00:56–01:00], V36 [07:45–11:43], V37 [00:17], V38 [00:22], V38 [01:52–02:03], V39 [00:03–00:13], V41 [00:20], V41 [01:06], V42 [05:01], V42 [06:43], V43 [00:21], V44 [02:53–03:22], V45 [00:00], V45 [00:10], V46 [06:34–06:55], V46 [07:33], V47 [06:56–08:08], V48 [00:08], V49 [02:54–03:20], V50 [01:07–01:09].

---

### B11: Pausen-Timer
* **Zweck:** Visueller Countdown im Vollbild- oder Overlayout-Format zur exakten Steuerung und Einhaltung der Regenerationszeiten zwischen den Trainingssätzen.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Sätze- und Übungsinformationen, z. B. `"Next Set: 45 lb x 10 / Tap anywhere to return"` (*Nächstes Set: 45 lb x 10 / Tippen zum Zurückkehren*) (V39).
  2. **Fortschrittsanzeige:** Ein großer, kreisförmiger (Strong, Fitbod) oder linearer (Hevy) blauer Balken, der im Zentrum die verbleibende Pausenzeit rückwärts zählt (z. B. `"02:59"`) (V6, V33, V34, V46, V47, V49).
  3. **Optionale Einstellungskachel (Zahnrad oben rechts in Strong):** `"Timer Increment"` (5s, 15s, 30s), `"Override Mute Switch"` (Stummschaltung umgehen - an/aus), `"Auto Full Screen"`, `"Auto Start"` (V39).
  4. **Aktionsknöpfe zur Zeitanpassung:**
     * Linker Knopf: `"-15"` / `"-10s"` / `"-30 seconds"`.
     * Rechter Knopf: `"+15"` / `"+10s"` / `"+30 seconds"`.
     * *(Bei Strong)*: Optionale Stufen-Vorgaben: `"1:00"`, `"2:00"`, `"3:00"`, `"5:00"` (V35, V50).
  5. **Überspringen-Button:** Großer, blauer oder orangefarbener Button `"Skip"` / `"Skip Timer"` (*Überspringen*) (V1, V6, V34, V35, V39).
* **Knöpfe und Gesten:**
  * Tipp auf *Skip*: Bricht den Countdown sofort ab, schließt den Timer und führt zurück zu **B10**.
  * Tipp auf die Anpassungsknöpfe: Zieht Zeit ab oder fügt Zeit hinzu, der Kreisbalken passt sich dynamisch an.
  * Tipp auf freien Bildschirmbereich (bei Strong): Minimiert den Timer und hält ihn als schmale Statusleiste am oberen Rand (`"Rest - 1:52"`) aktiv (V6).
* **Weg dorthin:** Satz im aktiven Training (**B10**) abhaken (Häkchen auf Grün setzen) (0 Tipps, da automatischer Trigger).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Läuft standardmäßig als schmale, elegante Leiste am unteren Bildschirmrand, blockiert somit nicht die Eingabe weiterer Sätze.
  * **Strong (Nr. 2):** Schaltet sich standardmäßig als dominanter Vollbild-Kreis-Countdown ein. Signalisiert das Ende der Pause durch einen akustischen "Ding" / Gong-Ton (V36, V42).
  * **Fitbod (Nr. 3):** Verwendet eine sehr große, kontrastreiche Schriftdarstellung direkt in der unteren Fußleiste (V49).
* **Belege:** V1 [05:04–05:27], V2 [10:19–10:43], V4 [03:12–03:33], V5 [01:38–02:00], V6 [01:08–01:20], V15 [02:37], V19 [00:40], V19 [01:15–01:18], V22 [02:29], V22 [06:41], V24 [12:48–12:50], V25 [02:13], V31 [02:52–03:39], V33 [00:07], V34 [01:53–02:08], V34 [02:48–02:53], V35 [01:04–01:09], V36 [10:08–10:29], V39 [00:15–00:16], V42 [10:57–11:27], V44 [03:00], V46 [07:37], V47 [07:15–07:16], V48 [00:15–00:25], V49 [03:14–03:15].

---

### B12: Satztyp-Auswahl
* **Zweck:** Kontextmenü zur präzisen Einteilung und Kennzeichnung von Sätzen, um statistische Verfälschungen (z. B. durch Aufwärmsätze) zu vermeiden.
* **Inhalt von oben nach unten:**
  1. Überschrift: `"Select Set Type"` (*Satztyp auswählen*).
  2. Option 1: `"W Warm Up Set"` / `"Warm-up"` (*Aufwärmsatz*, gekennzeichnet mit einem prägnanten gelben Buchstaben „W“).
  3. Option 2: `"1 Normal Set"` / `"Normal"` (*Normaler Arbeitssatz*, durchnummeriert).
  4. Option 3: `"F Failure Set"` / `"Failure"` (*Muskelversagenssatz*, gekennzeichnet mit einem roten Buchstaben „F“).
  5. Option 4: `"D Drop Set"` / `"Drop Set"` (*Reduktionssatz*, gekennzeichnet mit einem violetten/blauen Buchstaben „D“).
  6. Option 5: `"X Remove Set"` (*Satz entfernen*).
* **Knöpfe und Gesten:**
  * Tipp auf eine Option: Schließt das Menü, ändert den Buchstaben/Typ in der Sätze-Tabelle in **B10** und führt zurück zum aktiven Log.
* **Weg dorthin:** Tipp auf die Satznummer oder den Satzbuchstaben in der Tabelle des aktiven Trainings (**B10**) (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Die Farbkodierung (gelbes W, rotes F, violettes D) wird visuell sauber im gesamten Trainings-Log und in den Auswertungsstatistiken durchgezogen (V19).
  * **Strong (Nr. 2):** Sätze, die als „Warmup“ deklariert werden, werden von der App automatisch aus der Berechnung des bewegten Gesamtvolumens sowie aus den persönlichen Bestleistungsstatistiken ausgeschlossen, um verfälschte PRs zu verhindern (V44, V48).
* **Belege:** V1 [03:48], V3 [07:15], V5 [02:00], V6 [01:31–01:34], V9 [15:32–17:20], V10 [31:26–32:50], V12 [00:37], V19 [01:31–01:38], V21 [00:35], V23 [00:39], V25 [02:29], V26 [01:38], V28 [03:22], V32 [00:47], V34 [01:21–01:28], V36 [08:21], V38 [00:29–00:32], V39 [00:08–00:09], V44 [02:16–02:22].

---

### B13: Hantelscheiben-Rechner
* **Zweck:** Mathematisches und visuelles Werkzeug, das dem Nutzer anzeigt, welche Hantelscheiben auf jeder Seite einer Langhantel montiert werden müssen, um das Zielgewicht zu erreichen.
* **Inhalt von oben nach unten:**
  1. Überschrift: `"Plate Calculator"` (*Scheibenrechner*).
  2. Sektion: `"Target Barbell Weight"` / `"Target Weight"` (*Zielgewicht*, z. B. `"165 lbs"` / `"185 lbs"`).
  3. Sektion: `"Bar"` / `"Bar Weight"` (*Eigengewicht der Stange*, z. B. `"Olympic Bar - 45 lb"` / `"20 kg"`).
  4. **Grafische Anzeige:** Visueller Querschnitt einer Langhantelstange. Farbige Scheibensymbole (z. B. rot für 45 lbs/20 kg, blau für 20 lbs, etc.) werden nebeneinander aufgestreckt dargestellt, inklusive der exakten Stückzahl pro Seite (z. B. `"45 lb x 1"`, `"5 lb x 1"`) (V6, V33, V44).
  5. Sektion: `"Available Equipment"` (*Verfügbares Equipment*) mit Ein-/Ausschaltern für vorhandene Scheibenpaare (V33).
  6. Button am unteren Rand: `"Calculator"` / `"Done"`.
* **Knöpfe und Gesten:**
  * Tipp auf die Scheiben-Checkboxen: Deaktiviert nicht vorhandene Scheibengewichte, der Rechner berechnet die Kombination sofort neu.
  * Tipp auf *Done*: Schließt das Overlay und übernimmt das Gewicht.
* **Weg dorthin:** Tipp auf ein Gewicht-Eingabefeld im aktiven Training (**B10**) -> Tipp auf das Rechner-/Scheiben-Icon auf der Zahlentastatur (2 Tipps).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Der Rechner passt sich dynamisch an das in den Profileinstellungen hinterlegte Equipment an (V33).
  * **Strong (Nr. 2):** Ist als exklusives PRO-Feature deklariert. In der Free-Version blockiert eine Paywall den Aufruf direkt auf der Tastatur (V36).
* **Belege:** V4 [03:56], V15 [02:42], V33 [01:40–01:52], V34 [01:36–01:41], V36 [10:59], V44 [03:07–03:13].

---

### B14: Routine-Editor
* **Zweck:** Entwurfs- und Planungsbildschirm zur Erstellung wiederverwendbarer Trainingsvorlagen (Routinen), um Trainingsabläufe im Vorfeld zu strukturieren.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Überschrift `"Create Routine"` / `"New Routine"`. Ganz oben rechts der blaue Button `"Save"` / `"Save Routine"` (*Speichern*) (V1, V9, V10).
  2. **Titel-Eingabefeld:** Eingabezeile `"Routine title"` (*Titel der Routine*, z. B. `"Legs"` oder `"Lean Muscle Build"`) (V1, V2, V9, V10).
  3. **Zusammenfassungs-Daten:** Kompakte Anzeige von geschätzter Dauer (z. B. `"1h 1m"`), Anzahl der Übungen und Gesamtzahl der Sätze (V1, V11).
  4. **Übungs-Einträge:** Untereinander angeordnete Karten der hinzugefügten Übungen mit Satzrastern (Sets, Reps, Weight).
  5. **Notizfeld pro Übung:** Eingabezeile `"Add routine notes here"` (V9).
  6. **Zentraler Aktionsbutton:** Großer, blauer Button `"+ Add exercise"` / `"+ Add Exercise"` (*Übung hinzufügen*) (V1, V2, V9, V10).
* **Knöpfe und Gesten:**
  * Tipp auf *+ Add Exercise*: Führt zu **B7** (Übungsverzeichnis) zur Übungsauswahl.
  * Tipp auf *Save*: Validiert die Vorlage (Titel vorhanden, mindestens 1 Übung) und speichert sie unter „My Routines“ ab.
* **Weg dorthin:** Startseite Training (**B6**) -> Klick auf `"New Routine"` / `"+ Template"` (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Bietet eine automatische Muskelgruppen-Visualisierung („Routine Summary“) direkt im Editor an, die die beanspruchten Muskeln in Prozent aufteilt (V10, V11). Die Erstellung ist auch am PC über das Web-Interface möglich und synchronisiert in Echtzeit (V9, V10, V11).
  * **Strong (Nr. 2):** Erlaubt die Zuweisung von Routinen in Ordner direkt im Editor-Schritt (V34). Hat in der Free-Version eine harte Grenze von maximal 3 speicherbaren Routinen (V42).
* **Belege:** V1 [02:39], V2 [04:19–07:01], V3 [06:51], V4 [01:57], V8 [03:42–03:45], V9 [12:00], V10 [29:38–32:55], V11 [06:00], V15 [03:08–03:11], V19 [00:12], V24 [10:41–10:43], V26 [01:04], V28 [02:41–03:24], V31 [00:17–01:08], V34 [03:59–04:11], V35 [01:21–01:31], V36 [06:57–07:32], V42 [01:23], V44 [01:42–02:51].

---

### B15: Routinen-Explorer
* **Zweck:** Katalog vorgefertigter Programme, Splits und Workouts, unterteilt nach Erfahrungsstufen, Zielen und Equipment.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Überschrift `"Explore"` / `"Explore Routines"`.
  2. **Filterleiste:** Drei Buttons nebeneinander: `"Filters"`, `"Level"` (*Erfahrungsstufe*, Beginner/Intermediate/Advanced), `"Goal"` (*Ziel*, Strength/Hypertrophy) und `"Equipment"` (V1, V7, V8).
  3. **Kategorie-Buttons:** Kachel-Buttons für Schnell-Auswahlen: `"At home"` (*Zu Hause*), `"Travel"` (*Reisen*), `"Dumbbells Only"` (*Nur Kurzhanteln*), `"Band"`, `"Cardio & HIIT"`, `"Gym"`, `"Bodyweight"`, `"Suspension Band"` (V7, V8).
  4. **Programm-Karten:** Große Kacheln für mehrwöchige Programme, z. B. `"Beginner 5x5"`, `"PUSH PULL LEGS"`, `"Madcow 5x5"`. Jede Karte zeigt Tage/Woche, Fokus und den Aktions-Button `"Save Program"` / `"Show all"` (V7, V8, V30).
* **Knöpfe und Gesten:**
  * Tipp auf *Save Program*: Lädt das gesamte Programm inklusive aller Einzel-Routinen in das persönliche Verzeichnis des Nutzers in **B6** (V30).
  * Tipp auf eine Kategorie (z. B. *Travel*): Filtert die darunter liegende Routinen-Liste auf diesen Einsatzzweck.
* **Weg dorthin:** Startseite Training (**B6**) -> Tipp auf `"Explore Routines"` / `"Explore"` (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Bietet eine breite Palette an kostenlosen Programmen direkt zum Speichern (V30).
  * **Strong (Nr. 2):** Besitzt standardmäßig 5 feste, nicht löschbare Beispiel-Routinen (V42).
  * **Fitbod (Nr. 3):** Generiert basierend auf den Profileinstellungen dynamisch neue Trainingsvorschläge („Saved Workouts“), statt starre, statische Programmlisten zu nutzen.
* **Belege:** V1 [02:26], V2 [02:48], V4 [01:57], V7 [01:20–01:30], V8 [03:50–03:55], V9 [11:06], V18 [01:05], V22 [05:36], V24 [15:46–16:45], V25 [01:18], V30 [01:18–01:34], V34 [00:14], V35 [00:00], V36 [06:50], V39 [00:02], V42 [01:29], V49 [01:28].

---

### B16: Trainings-Zusammenfassung
* **Zweck:** Gamifizierter Erfolgs- und Bestätigungsbildschirm, der dem Nutzer unmittelbar nach dem Abspeichern eines Trainings visuelle Belohnung und statistische Kennzahlen präsentiert.
* **Inhalt von oben nach unten:**
  1. **Erfolgs-Animation:** Konfetti-Regen am oberen Bildschirmrand mit der Überschrift `"Nice work!"` / `"Good job!"` / `"Well Done!"` (V7, V18, V34, V35, V36).
  2. **Meilenstein-Hinweis:** Textzeile wie `"This is your 1st workout"` oder `"You completed your 4th workout!"` (V7, V18, V35).
  3. **Gamification-Vergleich:** Humorvoller grafischer Vergleich des bewegten Gesamtgewichts, z. B. `"You lifted a total of 600 kg. That's like lifting a motorcycle!"` (*...wie ein Motorrad*) bzw. Hubschrauber- oder T-Rex-Grafik (V18, V24, V26).
  4. **Leistungskennzahlen-Grid (Tabelle):**
     * `"Duration"` (*Dauer*, z. B. `"58min"`).
     * `"Volume"` (*Gesamtgewicht*, z. B. `"11,100 lbs"`).
     * `"Sets"` (*Sätze*, z. B. `"12"`).
     * `"PRs"` (*Persönliche Rekorde*, z. B. `"3 PRs"`) (V24, V34, V35, V36, V47).
  5. **Kalender-Vorschau:** Monatskalender mit markiertem Trainingstag zur Streaks-Anzeige (V1).
  6. **Teilen-Bereich (Social Sharing):** Buttons zum direkten Export für Instagram Stories, Facebook, Download oder als Link (V1, V7, V26, V34).
  7. **Abschluss-Button:** Großer, blauer oder grüner Button `"Done"` / `"X"` (*Fertig*) (V1, V7, V18, V34).
* **Knöpfe und Gesten:**
  * Tipp auf *Done*: Schließt das Overlay dauerhaft, speichert die Daten in der Historie und führt zurück zur Startseite (**B5** / **B6**).
* **Weg dorthin:** Im aktiven Training (**B10**) -> Tipp auf `"Finish"` -> Tipp auf `"Save"` in der Speichermaske (2 Tipps).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Verwendet sehr kreative Gamification-Vergleiche (Motorrad, Hubschrauber) zur Steigerung der Motivation (V18, V24).
  * **Strong (Nr. 2):** Fragt direkt auf diesem Bildschirm via Pop-up ab, ob das gerade beendete freie Training dauerhaft als Schablone („Save as Routine“) gespeichert werden soll (V34, V35, V36, V47).
  * **Fitbod (Nr. 3):** Startet bei Erreichen persönlicher Rekorde eine Konfetti-Animation und listet die Kalorienverbrennung prominent auf (V49).
* **Belege:** V1 [06:12–06:18], V2 [12:01], V7 [01:03–01:04], V9 [28:03–28:08], V15 [02:26], V18 [01:32], V22 [07:50], V23 [01:00], V24 [10:16–10:19], V25 [03:07], V26 [03:15–03:22], V34 [03:34–03:52], V35 [01:20], V36 [12:27–12:36], V42 [08:32], V44 [03:34], V46 [08:30], V47 [08:47–08:57], V49 [03:54–03:59].

---

### B17: Trainingsverlauf
* **Zweck:** Chronologisches Archiv aller jemals absolvierten Trainingseinheiten zur Kontrolle und nachträglichen Bearbeitung.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Überschrift `"History"` / `"Activities"`. Oben rechts der blaue Button `"Calendar"` (*Kalender*) (V14, V37, V38, V47).
  2. **Chronologische Liste (Karten):** Nach Monaten gruppiert (z. B. `"September 2020"`). Jede Karte enthält:
     * Name des Workouts (z. B. `"Afternoon Workout"` / `"PTP: Upper Power"`).
     * Wochentag, Datum und Uhrzeit (z. B. `"Wednesday, 2 Sep, 2:10 PM"`).
     * Graue Metrik-Zeile: Trainingsdauer, Gesamtvolumen, Sätze und PRs (V26, V34, V38, V47).
     * Anatomische Muskel-Heatmap (nur bei Hevy): Vorschau der beanspruchten Muskeln (V26).
     * Tabellarische Übungsliste mit den absolvierten Sätzen und dem jeweils berechneten 1RM-Wert pro Satz (V37, V39, V47).
     * Drei Punkte `...` oben rechts an jeder Karte für administrative Optionen (Edit, Delete, Save as Routine) (V38, V47).
* **Knöpfe und Gesten:**
  * Tipp auf eine Trainingskarte: Klappt die detaillierte Sätze- und Notizenübersicht aus.
  * Tipp auf die drei Punkte `...`: Öffnet Optionsmenü. Auswahl von `"Edit Workout"` führt direkt in den Bearbeitungsmodus von **B10** zur nachträglichen Korrektur (V38).
  * Geste „Pull to sync“: Herunterwischen aktualisiert und synchronisiert die Daten mit der Cloud (V47).
* **Weg dorthin:** Klick auf den Reiter „History“ / „Log“ / „Profile (Activities)“ in der Menüleiste (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Begrenzt den einsehbaren Verlauf in der Gratis-Version künstlich auf **3 Monate** („Last 3 months“). Ältere Daten sind vorhanden, werden aber im UI ausgeblendet (V3, V23).
  * **Strong (Nr. 2):** Bietet einen unbegrenzten Verlauf in der Gratis-Version und verfügt über eine hochgelobte CSV-/Spreadsheet-Exportfunktion (V14).
  * **Boostcamp (Sonderfall in V15):** Bietet ebenfalls unbegrenzten Verlauf kostenfrei an.
* **Belege:** V3 [11:13], V4 [01:20], V9 [11:53], V14 [02:16], V14 [03:24], V15 [05:06], V19 [03:02], V22 [07:50], V24 [05:34], V25 [01:53], V26 [00:12], V34 [03:55–03:56], V35 [01:20], V36 [03:07], V37 [02:35], V38 [00:07–01:14], V39 [00:19–00:22], V42 [04:41], V44 [00:51–00:57], V45 [00:30], V46 [03:58], V47 [00:58–01:13], V48 [01:11], V49 [04:08].

---

### B18: Statistiken & Diagramme
* **Zweck:** Detaillierte analytische Auswertung aller Trainingsaktivitäten, Volumenentwicklungen und Muskelbeanspruchungen über frei definierbare Zeiträume.
* **Inhalt von oben nach unten:**
  1. **Zeitfilter-Bar:** Schnellwahltasten für den Analyse-Zeitraum: `"Last 7 days"`, `"Last 30 days"`, `"Last 3 months"`, `"Year"`, `"All time"` (V4, V25).
  2. **Muscle Split (Spinnendiagramm):** Ein visuelles Netzdiagramm zur Verteilung der Belastung auf die sechs Hauptbereiche: Back, Chest, Core, Shoulders, Arms, Legs (V2, V4, V25, V31, V33).
  3. **Körper-Heatmap:** Anatomische Grafik der Vorder- und Rückseite des menschlichen Körpers. Muskelgruppen werden je nach Trainingsbelastung farbig hervorgehoben (V2, V24, V26).
  4. **Säulendiagramm Trainingsdauer:** Visualisierung der wöchentlichen Trainingszeit (z. B. `"Workout Duration Weekly"`), filterbar nach Duration, Volume und Reps (V1, V24, V28).
  5. **Textbasierte Kennzahlen:**
     * `"Workouts"` (Gesamtanzahl).
     * `"Total Volume"` (Gesamtvolumen).
     * `"Avg. Workout Volume"` (Durchschnitt).
     * `"Avg. Workout Reps"`.
     * `"Avg. Workout Duration"`.
     * `"Avg. Weekly Rest Days"` (Durchschnittliche Ruhetage) (V4, V31).
  6. **Main Exercises (Hauptübungen):** Auflistung der am häufigsten ausgeführten Übungen mit Ausführungszähler (z. B. `"Stretching 16 times"`) (V4, V26, V31).
* **Knöpfe und Gesten:**
  * Tipp auf die Balken im Diagramm: Blendet per Tooltip exakte Einzeldaten ein (z. B. `"Aug 21 Duration: 3h 14min"`).
  * Tipp auf *Compare* (bei Hevy): Führt zu **B20** (Vergleich).
* **Weg dorthin:** Dashboard auf der Profilseite (**B23**) -> Tipp auf `"Statistics"` (2 Tipps).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Das wöchentliche Aktivitätsdiagramm ist direkt im Kopfbereich des Hauptprofils platziert (V24).
  * **Strong (Nr. 2):** Arbeitet stark mit einzeln anheftbaren Diagramm-Karten (Widgets), die auf der Profil-Startseite gesammelt dargestellt werden.
  * **Fitbod (Nr. 3):** Besitzt eine Erholungs-Heatmap, die in Prozentwerten die Regeneration einzelner Muskelgruppen anzeigt und vom Anwender manuell per Schieberegler justiert werden kann (V49).
* **Belege:** V1 [02:13–02:24], V2 [07:41–08:35], V3 [02:41–03:12], V4 [01:20], V4 [04:27–04:51], V5 [04:32], V6 [02:46–02:50], V9 [11:09–11:33], V14 [00:54–00:59], V15 [03:59–04:10], V21 [00:20–00:24], V22 [07:51], V23 [02:34], V24 [14:31–15:46], V25 [01:27–01:36], V26 [00:48–00:55], V28 [01:05], V30 [02:24–02:25], V31 [02:04–02:32], V33 [00:47], V36 [02:18], V37 [00:20–01:11], V42 [12:40], V43 [00:39], V44 [00:30–00:35], V45 [00:30–00:34], V46 [03:50], V47 [01:17–01:25], V48 [00:45], V49 [04:11–04:24].

---

### B19: Körpermaße
* **Zweck:** Kontrollbildschirm zur manuellen Dokumentation und grafischen Verlaufskontrolle von Körpergewicht, Fettanteil und Umfängen.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Überschrift `"Measurements"` / `"Measure"`. Haupt-Button `"+ Add Measurement"` / `"+ Widget"` (V34, V37, V48).
  2. **Gliederung (Kategorien):**
     * `"CORE"`: Gewicht, Körperfett, Kalorienzufuhr.
     * `"BODY PART"`: Umfänge für Hals, Schultern, Brust, Bizeps links/rechts, Unterarm, Taille, Hüfte, Oberschenkel (V37, V44).
  3. **Interaktives Liniendiagramm:** Zeigt den Gewichtsverlauf über die Zeit mit Trendlinie (V2, V4, V37).
  4. **Chronologische Liste (History):** Tabellarische Auflistung aller Einträge mit Datum, Uhrzeit und genauem Messwert (z. B. `"September 6, 2020 at 3:23 PM - 186.5 lb"`) (V37).
* **Knöpfe und Gesten:**
  * Tipp auf *Add Measurement*: Öffnet numerische Eingabemaske zur schnellen Werterfassung.
* **Weg dorthin:** Dashboard auf der Profilseite (**B23**) -> Tipp auf `"Measures"` (2 Tipps).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Bietet eine automatische Synchronisation aller Werte aus Android Health Connect oder Apple Health, sodass Daten nicht manuell getippt werden müssen (V8, V9).
  * **Strong (Nr. 2):** Sperrt in der Free-Version alle detaillierten Körpermaße (Bizeps, Brust etc.) hinter der Pro-Schranke. Nur Gewicht, Fett und Kalorien sind kostenlos eintragbar (V42, V45).
* **Belege:** V1 [02:13], V2 [08:28], V3 [06:34], V4 [01:37], V8 [04:00], V9 [11:09], V14 [01:20], V15 [03:50], V22 [07:51], V23 [02:35], V24 [13:30], V25 [01:51], V34 [00:10], V36 [02:57], V37 [01:18–01:23], V42 [12:45–12:50], V44 [01:28–01:32], V45 [01:23], V47 [10:33], V48 [00:45].

---

### B20: Athletenvergleich
* **Zweck:** Direktes Gegenüberstellungs-Dashboard zweier Profile zur Analyse von gemeinsamen Rekorden und Kraftwerten.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Titel `"Comparison"` / `"Compare"`. Namen beider Athleten mit Profilbildern.
  2. **Zeitfilter:** standardmäßig `"Last 30 days"`.
  3. **Gegenüberstellungs-Balken:** Direkter Kennzahlvergleich mit Prozentbalken (Blau vs. Rot):
     * `"Workout Count"` (*Anzahl der Workouts*).
     * `"Workout Time"` (*Trainingszeit in Stunden*).
     * `"Total Volume"` (*Gesamtvolumen*).
     * Markierung `"STRONGER"` an dem Athleten mit dem höheren Wert (V4, V33).
  4. **Gemeinsame Übungsrekorde (Exercises in Common):** Tabelle mit direktem Vergleich bei identischen Übungen (z. B. Squat), unterteilt in One Rep Max, Heaviest Weight und Best Set (Volume) (V4, V33).
* **Knöpfe und Gesten:**
  * Tipp auf eine Übungszeile: Zeigt Detaildiagramme des direkten Leistungsverlaufs beider Personen auf einer Linie an (V4).
* **Weg dorthin:** Öffnen eines fremden Profils (**B23**) -> Tipp auf den blauen Button `"Compare"` / `"Vergleich"` (2 Tipps).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Bietet dieses Feature nativ an, um Gamification und Konkurrenzdenken im Social Feed zu fördern (V33).
  * **Strong (Nr. 2) & Fitbod (Nr. 3):** Besitzen **keinen Athletenvergleich** im System, da keine sozialen Netzwerkkomponenten integriert sind.
* **Belege:** V4 [05:58], V7 [01:10], V22 [01:12], V33 [00:47–00:53], V42 [12:40], V43 [00:39], V44 [00:54].

---

### B21: Bezahlseite
* **Zweck:** Kommerzielle Paywall zur Präsentation der Pro-Funktionen und zum Abschluss kostenpflichtiger Abonnements oder Einmalkäufe.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Titel `"HEVY PRO"` / `"HEVY pro 50% OFF"` bzw. `"Get Strong PRO"` (V3, V23, V34).
  2. **Untertitel:** Slogan wie `"Full Access - Get access to all PRO features and take your training to the next level."` (*Voller Zugriff - Erhalte Zugriff auf alle PRO-Funktionen...*) (V1, V34).
  3. **Karussell / Vergleichstabelle (Free vs. Pro):**
     * `"Unlimited Routines"` / `"Create Unlimited Routines"` (Free: max. 4 Routinen | Pro: unbegrenzt) (V1, V8, V9, V23, V24).
     * `"Unlimited Custom Exercises"` (Free: max. 7 eigene Übungen | Pro: unbegrenzt) (V8, V23).
     * `"Measurement Tracking"` (Free: limited | Pro: unbegrenzt) (V8).
     * `"Unlimited Graph History"` / `"Unlimited History"` (Free: 3 Monate | Pro: unbegrenzt) (V1, V8, V23).
     * `"Advanced Stats"` (Free: gesperrt | Pro: freigeschaltet) (V8).
  4. **Tarif-Stufen & Preis-Optionen (Hevy):**
     * **PRO MONTHLY:** `$4.99` / `$3.99` / `$2.99` monatlich (V1, V9, V12, V24).
     * **PRO YEARLY:** `$38.99` / `$31.99` / `$23.99` jährlich abgerechnet (hervorgehoben mit `"SAVE 33%"` / `"SAVE 50%"`) (V1, V3, V9, V12, V22, V23, V24).
     * **PRO LIFETIME:** `$119.99` / `$104.99` / `$74.99` / `$79.99` Einmalzahlung (`"Pay once"`) (V1, V3, V9, V12, V22, V23, V24).
  5. **Tarif-Stufen & Preis-Optionen (Strong):**
     * **Strong PRO 1 Month:** `$4.99` / Monat (V42, V44).
     * **Strong PRO 12 Months:** `$29.99` / Jahr (V36, V42, V44).
     * **Strong PRO Forever (Lifetime):** `$99.99` / `$99.00` einmalig (V42, V44, V46).
  6. **Tarif-Stufen & Preis-Optionen (Fitbod):**
     * **Monthly:** `$12.99` / Monat (V49).
     * **Yearly:** `$79.99` / `$119.99` bis `$149.99` / Jahr (V49, V50).
  7. **Kündigungshinweis:** Textzeile `"Cancel your subscription at any time."` (*Abonnement jederzeit kündbar*) (V7).
  8. **Haupt-Aktionsbutton:** `"Subscribe to Yearly plan"` / `"Unlock 60-Days Free"` (V1, V7, V36).
  9. **Textlink am unteren Rand:** `"Not now"` / `"Skip"` / `"No, thanks"` (V1, V7, V9, V18).
* **Knöpfe und Gesten:**
  * Tipp auf eine Tarif-Kachel: Ändert die aktive Auswahl.
  * Tipp auf den Aktionsbutton: Startet den systemseitigen In-App-Kauf (App Store / Google Play).
  * Tipp auf *Not now / Skip*: Schließt die Paywall ohne Kauf und führt zurück zum vorherigen Bildschirm.
* **Weg dorthin:** Onboarding-Ablauf nach der Health-Einrichtung (**B4**), Klick auf das gelbe `"PRO"`-Label oder Klick auf `"Manage Subscription"` in den Einstellungen (**B22**) (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Bietet flexible Einteilungen und transparente Vergleichstabellen direkt auf der Paywall. Besitzt in 2026-Videos standardmäßig Lifetime-Optionen für $74.99.
  * **Strong (Nr. 2):** Lockt beim Erst-Onboarding mit einer langen `"60-Days Free"` Testphase vor dem Jahresabo (V36). Besitzt ebenfalls eine Lifetime-Option für $99.99.
  * **Fitbod (Nr. 3):** Hat das teuerste Abo-Modell ($119.99 - $149.99 jährlich) und sperrt die Nutzung nach exakt **3 aufgezeichneten Test-Workouts** komplett (kein echtes Free-Modell vorhanden, V49, V50).
* **Belege:** V1 [01:10–01:20], V3 [00:47], V3 [10:46–12:03], V7 [00:29–00:31], V8 [02:00], V8 [02:09–02:48], V9 [08:17], V9 [31:34], V12 [00:51], V14 [00:44], V14 [01:57], V14 [03:32–03:41], V18 [00:57], V22 [02:43], V22 [16:25], V23 [02:48–02:59], V24 [18:42–19:07], V26 [00:25], V26 [04:56], V28 [01:40], V31 [01:09], V36 [02:05], V42 [01:44], V42 [12:40], V44 [00:36], V44 [05:08–05:13], V45 [00:19], V45 [00:45], V46 [08:51–10:18], V47 [11:17–11:41], V49 [06:39–07:04], V50 [03:44].

---

### B22: App-Einstellungen
* **Zweck:** Zentrales Konfigurationsmenü zur Definition von Anzeige- und Verhaltensregeln, Integrationen, Designs und Daten-Exportern.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Überschrift `"Settings"` / `"Preferences"`. Zurück-Pfeil oben links (V3, V31, V38).
  2. **Kategorie-Block „Account“:**
     * `"Profile"` (*Profil anpassen*) (V5, V28).
     * `"Account"` (*Kontodaten*) (V5, V24).
     * `"Manage Subscription"` (*Abonnement verwalten*) (V5, V24).
  3. **Kategorie-Block „Preferences“:**
     * `"Privacy & Social"`: Schalter für `"Private Profile"` und `"Default Workout Visibility"` (V3, V5).
     * `"Units"` (*Einheiten*): Anpassung von kg/lbs und cm/in (V3, V5).
     * `"Theme"` (*Erscheinungsbild*): Optionen `"Use OS Setting"`, `"Dark 😈"` / `"True Black"`, `"Light 💡"` (V3, V5, V28, V33).
     * `"Language"` (*Sprache*) (V5).
  4. **Kategorie-Block „Workout Settings“:**
     * Schalter für `"Timer Sound"`, `"Sounds Volume"`, `"Keep Awake During Workout"` (*Display anlassen*) (V3).
     * Schalter für `"RPE Tracking"` (Aktivierung der gefühlten Belastungsskala) (V3, V22).
     * Schalter für `"Inline Timer"`, `"Smart Superset Scrolling"` (V3).
  5. **Kategorie-Block „Integrations“:**
     * `"Connect with STRAVA"` (V3).
     * `"Apple Health"` / `"Google Fit"` (V5, V22).
     * `"Connect to ChatGPT"` / AI-Plugins (V3, V5).
  6. **Kategorie-Block „Data“:**
     * `"Export & Import Data"` / `"Export Data"` (Zweck: CSV-Export) (V5, V28).
  7. **Abmelde-Button:** Roter Button `"Log Out"` am Ende der Liste (V28, V38, V44).
* **Knöpfe und Gesten:**
  * Tipp auf eine Zeile: Öffnet das entsprechende Untermenü oder schaltet einen Systemschalter um.
* **Weg dorthin:** Benutzerprofil (**B23**) -> Tipp auf das Zahnrad-Symbol oben rechts (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Bietet eine direkte ChatGPT-Anbindung zum Import extern generierter Routinen (V5).
  * **Strong (Nr. 2):** Der CSV-Datenexport ist sehr prominent platziert, da dieses Feature bei Strong-Nutzern als Branchenstandard gilt (V14, V28).
* **Belege:** V3 [03:13–06:14], V4 [01:20], V5 [04:16], V6 [00:13], V14 [00:54], V22 [07:52], V24 [06:45], V25 [01:27], V28 [01:40], V31 [00:05], V36 [02:18], V37 [00:10], V38 [00:05], V42 [12:40], V44 [00:29].

---

### B23: Benutzerprofil
* **Zweck:** Öffentliche oder private Repräsentationsseite des Nutzers mit seinen Meilensteinen, der Aktivitätsübersicht und dem Zugang zum statistischen Dashboard.
* **Inhalt von oben nach unten:**
  1. **Kopfzeile:** Ganz oben links Button `"Edit Profile"` (Hevy) bzw. das Zahnrad-Symbol für Einstellungen (Strong) oben rechts (V4, V37, V38).
  2. **Benutzer-Eckdaten:** Kreisrundes Profilbild, Name (z. B. `"Nige Chadwick"`), Username (z. B. `"@mrchadders"`), Wohnort und Biografie (`"Bio"`, z. B. `"Trying to gain muscle!"`) (V2, V23, V25).
  3. **Netzwerk-Zahlen:** Drei nebeneinanderliegende Zähler für `"Workouts"` (Anzahl), `"Followers"` (Abonnenten) und `"Following"` (Gefolgt) (V1, V2, V4, V7, V23, V24).
  4. **Profilvollständigkeits-Balken:** Statusleiste `"Your profile is 80% finished"` (*Dein Profil ist zu 80% fertig*) (V1, V7, V8, V14, V30).
  5. **Aktivitäts-Balkendiagramm:** Visualisierung der Wochenaktivität (umschaltbar zwischen `"Duration"`, `"Volume"`, `"Reps"`, z. B. `"4 hours this week"`) (V2, V4, V7).
  6. **Dashboard-Schaltflächen (2x2 Grid):** Vier quadratische, markante Tasten:
     * `"Statistics"` (*Statistiken* -> führt zu **B18**).
     * `"Exercises"` (*Übungen* -> führt zu **B7**).
     * `"Measures"` (*Körpermaße* -> führt zu **B19**).
     * `"Calendar"` (*Kalender*) (V1, V2, V4, V7, V8, V9, V14, V22, V24, V25, V30).
  7. **Trainings-Feeds (Eigene Chronik):** Liste der selbst in der Vergangenheit absolvierten Workouts untereinander mit Datum, Dauer und Gesamtgewicht (V2, V4, V8, V22).
* **Knöpfe und Gesten:**
  * Tipp auf die Dashboard-Schaltflächen: Führt direkt zur jeweiligen Unterseite.
  * Tipp auf *Edit Profile*: Öffnet Maske zur Änderung öffentlicher Daten (Name, Bio, Website, Geburtstag).
* **Weg dorthin:** Klick auf den Reiter „Profile“ / „You“ in der Menüleiste (1 Tipp).
* **Unterschiede:**
  * **Hevy (Nr. 1):** Das Dashboard ist als standardmäßige Kachel-Schnittstelle aufgebaut und direkt in die Aktivitäten-Chronik integriert.
  * **Strong (Nr. 2):** Ermöglicht die freie Platzierung von Widgets (z. B. tägliche Nährwertaufnahmen / Makros als Kreischart) direkt auf diesem Hauptprofil-Screen (V34, V37, V47).
  * **Fitbod (Nr. 3):** Nutzt kein klassisches soziales Profil, sondern steuert über diesen Bereich die „Gym Profiles“ zur Anpassung des KI-Equipments.
* **Belege:** V1 [02:13–02:24], V2 [07:32–08:42], V3 [00:45], V4 [01:20], V6 [00:12–00:13], V7 [01:10–01:13], V8 [04:00], V9 [11:09], V14 [00:54], V15 [04:47], V19 [00:10], V22 [07:50], V23 [01:00], V24 [05:34], V25 [01:27], V26 [00:48], V28 [01:05], V30 [02:23–02:24], V34 [00:10], V36 [02:18], V37 [00:10], V38 [00:05], V42 [12:40], V43 [00:39], V44 [00:29], V45 [01:21], V46 [03:50], V47 [01:17], V48 [00:45].

---

## Nachgewiesene Widersprüche

Bei der maschinellen Auswertung der Videos haben sich an einigen Stellen widersprüchliche Darstellungen ergeben. Diese werden im Folgenden unter Angabe der Video-Nr. und der Zeitmarke benannt. Gemäß den Regeln gilt die neuere/aktuellere Fassung vor der älteren.

### 1. Anzahl der Reiter in der Hevy-Menüleiste
* **Widerspruch:** 
  * In **V1 [01:57]**, **V3 [08:40]**, **V15 [04:47]** und **V30 [00:20]** wird die Menüleiste am unteren Bildschirmrand von Hevy mit **3 Reitern** gezeigt (*Home/Feed, Workout, Profile*).
  * In **V7 [00:34]** (Dezember 2025) wird dieselbe Menüleiste mit **4 Reitern** dargestellt (*Home, Workout, Exercises, Profile*).
  * In **V4 [01:20]**, **V5 [00:45]**, **V8 [03:37]**, **V9 [11:06]**, **V22 [01:12]**, **V26 [00:48]** und **V31 [00:05]** hat Hevy **5 Reiter** (*Home, Social/Explore, Workout, Statistics, Profile*).
* **Auflösung:** Die neuere Fassung (2026-Videos wie V22, V24, V31) zeigt standardmäßig ein **5-Reiter-System** auf iPhones/iOS, während V30 (2026, Android-Fokus) und V3 (Japanischer Test-Account) ein **3-Reiter-System** nutzen. Hevy verwendet demnach je nach Plattform (iOS vs. Android) oder Onboarding-Entscheidung (guided vs. custom) eine modular angepasste Navigationsleiste. Für unser Leitbild empfiehlt sich die Fokussierung auf eine klare, einheitliche Benutzeroberfläche (3 oder 4 feste Reiter).

### 2. Hevy Pro Abonnement-Preise (USD)
* **Widerspruch:**
  * **V1 [01:10]** (Fassung von 2023): PRO Monthly = `$4.99`, PRO Yearly = `$38.99`, PRO Lifetime = `$119.99`.
  * **V9 [08:17]** (Fassung von 2024): PRO Monthly = `$3.99`, PRO Yearly = `$31.99`, PRO Lifetime = `$104.99` (Web-App: `$2.99 / $23.99 / $74.99`).
  * **V12 [00:51]** (Fassung von 2025): PRO Monthly = `$2.99`, PRO Yearly = `$23.99`, PRO Lifetime = `$79.99`.
  * **V22 [02:43]** (Fassung von 2026): PRO Yearly = `$31.99`, PRO Lifetime = `$104.99`.
  * **V23 [02:48]** & **V24 [18:42]** (Fassung von November/Januar 2026): PRO Yearly = `$23.99`, PRO Lifetime = `$74.99` (PRO Monthly = `$2.99`).
* **Auflösung:** Es liegt eine Preisanpassung oder ein signifikanter Preisunterschied zwischen den Mobile-App-Käufen (In-App) und den Web-App-Käufen (Direktkauf auf `hevyapp.com` bzw. `hevy.com`) vor, wie in **V9 [31:34]** explizit belegt ist. Die neueren Fassungen von Ende 2026 (V23, V24) listen das Standard-Jahresabo für **`$23.99`** und Lifetime für **`$74.99`** als reguläre Tarife auf.

### 3. Fitbod Pro Abonnement-Preise (USD)
* **Widerspruch:**
  * **V49 [06:59–07:04]** (Fassung von 2020): Monthly Plan = `$12.99`, Yearly Plan = `$79.99`.
  * **V50 [03:44]** (Fassung von 2026): Yearly Plan = `$119.99` bis `$149.99`.
* **Auflösung:** Gemäß der Regel „neuere Fassung gilt vor älterer“ hat sich der jährliche Abonnement-Preis von Fitbod bis zum Jahr 2026 signifikant auf einen Bereich zwischen **`$119.99 und $149.99`** erhöht.

---

## Wege (Abläufe als Bildschirm-Folge)

Die folgenden typischen Abläufe beschreiben die Navigation durch die App-Landschaften, gemessen in Interaktionen (Tipps) ab dem Startbildschirm.

### Weg 1: Freies Training starten & sofort loggen (Quick Start)
*Zweck:* Der schnellste Weg im Studio, um ohne vordefinierten Plan ein freies Training aufzuzeichnen.
* **Bildschirm-Folge:**
  **B6** (Startseite Training) $\rightarrow$ [Tipp auf `"+ Start Empty Workout"`] $\rightarrow$ **B10** (Aktives Training) $\rightarrow$ [Tipp auf `"+ Add Exercise"`] $\rightarrow$ **B7** (Übungsverzeichnis) $\rightarrow$ [Tipp auf gewünschte Übung, Tipp auf `"Add"`] $\rightarrow$ **B10** (Aktives Training) $\rightarrow$ [Eingabe von Gewicht/Wiederholungen, Tipp auf graues Häkchen] $\rightarrow$ **B11** (Pausen-Timer startet automatisch im Overlay, Tipp auf `"Skip"`) $\rightarrow$ **B10** (Satz ist grün markiert, Tipp auf `"Finish"` oben rechts) $\rightarrow$ [Bestätigung im Popup] $\rightarrow$ **B16** (Trainings-Zusammenfassung) $\rightarrow$ [Tipp auf `"Done"`] $\rightarrow$ **B6** (Zurück zur Trainings-Startseite).
* **Zahl der Tipps:** ca. 8–10 Tipps.

### Weg 2: Training aus einer gespeicherten Routine starten
*Zweck:* Starten einer vordefinierten Vorlage (z. B. Push-Tag) zur schnellen Durchführung.
* **Bildschirm-Folge:**
  **B6** (Startseite Training) $\rightarrow$ [Tipp auf `"Start Routine"` auf einer Routinenkarte] $\rightarrow$ **B10** (Aktives Training mit vorausgefüllten Übungen und Sätzen) $\rightarrow$ [Tipp auf die grauen Vorwochen-Werte unter `"PREVIOUS"` zur automatischen Übernahme] $\rightarrow$ [Tipp auf graues Häkchen] $\rightarrow$ **B11** (Pausen-Timer startet automatisch) $\rightarrow$ **B10** (Tipp auf `"Finish"`) $\rightarrow$ **B16** (Trainings-Zusammenfassung).
* **Zahl der Tipps:** ca. 5 Tipps.

### Weg 3: Eine neue Routine erstellen (Vorlagenplanung)
*Zweck:* Strukturieren und Abspeichern eines eigenen Trainingsplans für zukünftige Einheiten.
* **Bildschirm-Folge:**
  **B6** (Startseite Training) $\rightarrow$ [Tipp auf `"New Routine"` / `"+ Template"`] $\rightarrow$ **B14** (Routine-Editor) $\rightarrow$ [Eingabe `"Routine title"`, Tipp auf `"+ Add Exercise"`] $\rightarrow$ **B7** (Übungsverzeichnis) $\rightarrow$ [Haken bei 3 Übungen setzen, Tipp auf `"Add"`] $\rightarrow$ **B14** (Routine-Editor) $\rightarrow$ [Eintragen der Ziel-Sätze und Rep-Bereiche, Tipp auf `"Save"` oben rechts] $\rightarrow$ **B6** (Routine erscheint in der Liste).
* **Zahl der Tipps:** ca. 7–9 Tipps.

### Weg 4: Eine eigene, benutzerdefinierte Übung anlegen
*Zweck:* Hinzufügen einer speziellen Haltungs- oder Dehnübung, die nicht in der Standard-App enthalten ist.
* **Bildschirm-Folge:**
  **B23** (Profil-Tab) / **B7** (Übungs-Tab) $\rightarrow$ [Tipp auf `"Exercises"` / `"Create"`] $\rightarrow$ **B9** (Eigene Übung erstellen) $\rightarrow$ [Eingabe Name, Dropdown-Auswahl Typ, Ausrüstung, Muskelgruppen, Klick auf `"Add Image"`] $\rightarrow$ [Bild bestätigen, Tipp auf `"Save"` oben rechts] $\rightarrow$ **B7** (Neue Übung erscheint in der Liste mit grauem `"Custom"`-Tag).
* **Zahl der Tipps:** ca. 6 Tipps.

### Weg 5: Ein bereits absolviertes Training nachträglich korrigieren
*Zweck:* Korrektur von Tippfehlern bei Gewichten oder Zeiten in einer vergangenen Einheit.
* **Bildschirm-Folge:**
  **B23** (Profil-Tab) $\rightarrow$ [Tipp auf `"History"` / `"Activities"`] $\rightarrow$ **B17** (Trainingsverlauf) $\rightarrow$ [Tipp auf drei Punkte `...` an der Trainingskarte] $\rightarrow$ [Tipp auf `"Edit Workout"`] $\rightarrow$ **B10** / **B14** (Bearbeitungs-Log) $\rightarrow$ [Tippen auf den fehlerhaften Zahlenwert im Raster, neuen Wert tippen, Tipp auf `"Save"` oben rechts] $\rightarrow$ **B17** (Aktualisierter Trainingsverlauf).
* **Zahl der Tipps:** ca. 5 Tipps.

### Weg 6: Das Onboarding bei Erstnutzung durchlaufen
*Zweck:* Komplette Ersteinrichtung der App von der Registrierung bis zur Trainingsbereitschaft.
* **Bildschirm-Folge:**
  **B1** (Registrierung) $\rightarrow$ [Eingabe Username/E-Mail, Tipp auf `"Continue"`] $\rightarrow$ **B2** (Einheitenauswahl) $\rightarrow$ [Einheiten kg/cm wählen, Tipp auf `"Continue"`] $\rightarrow$ **B3** (Fragebogen) $\rightarrow$ [Ziele, Erfahrung, Equipment wählen, Tipp auf `"Continue"`] $\rightarrow$ **B4** (Health-Kopplung) $\rightarrow$ [Tipp auf `"Sync / Enable"`, Freigabe bestätigen] $\rightarrow$ **B21** (Bezahlseite/Paywall) $\rightarrow$ [Tipp auf `"Skip"` / `"Not now"` oben rechts] $\rightarrow$ **B6** (Startseite Training geladen).
* **Zahl der Tipps:** ca. 8–12 Tipps.

---

## Lücken

Die folgenden Bildschirme oder Funktionsbereiche werden in den ausgewerteten Videos zwar namentlich erwähnt oder kurz in Einstellungs-Menülisten gezeigt, jedoch an keiner Stelle visuell am Bildschirm durchgescrollt oder in ihrer praktischen Bedienung demonstriert:

* **Datenschutz-Einstellungen im Detail:** Der Menüpunkt `"Privacy & Social"` wird in den Einstellungslisten aufgeführt (V3, V5, V31), aber die Unterseite mit den genauen Schaltern zur Freigabe einzelner Daten oder Profilsperren wird in keinem Video geöffnet.
* **Der ChatGPT-Verknüpfungs-Ablauf:** Die Option zur Verbindung der App mit ChatGPT wird in Einstellungslisten (V3, V5) gezeigt und die Routinen-Vorschau in ChatGPT wird in V5 kurz visualisiert. Der tatsächliche technische Koppelungs- oder Authentifizierungsprozess innerhalb der App wird jedoch übersprungen.
* **Zahlungstransaktions-Bildschirme:** Die In-App-Bezahlseiten (Paywalls) werden zwar detailliert dargestellt (B21), die darauf folgenden systemseitigen Transaktionsdialoge (z. B. Apple App Store Face-ID-Bestätigung oder Google Play Zahlungsabwicklung) werden jedoch in allen Videos geschnitten oder ausgeblendet.
* **Direktnachrichten / Chat-Schnittstelle:** Auf der Hevy-Startseite (B5) ist ein Sprechblasen-Symbol für Direktnachrichten zu sehen (V19, V33). Die dahinterliegende Chat-Oberfläche oder der Nachrichten-Posteingang wird in keinem Video geöffnet oder demonstriert.
* **Benutzer blockieren und melden:** Der Pfad zur Blockierung eines Nutzers über das Drei-Punkte-Menü auf dessen Profil wird in V33 gezeigt (Optionen `"Report User"` / `"Block User"`). Der darauffolgende Bestätigungsdialog oder die Maske zur Eingabe eines Meldegrundes wird nicht dargestellt.
* **Die Wear OS-App im aktiven Betrieb:** Im Gegensatz zur Apple Watch (V2, V24, V26, V44, V46, die ausführlich am Handgelenk vorgeführt wird) wird die Wear OS-Smartwatch-App in V21 und V23 nur auf Produktbildern illustriert, aber nicht im echten Trainingsbetrieb mit Sätzen und Live-Timer gezeigt.

# Leitbild aus Videos: Haltungscheck

Grundlage: 46 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:31 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die sachliche, strukturierte Zusammenfassung der vorliegenden Video-Auswertungen zu einer umfassenden Leitbild-Beschreibung für das App-Projekt „Haltungscheck“.

---

## Kurzurteil (3 Sätze)

Die Analyse etablierter Fitness-Tracking-Anwendungen wie Hevy und Strong zeigt, dass der Schlüssel zur Nutzerzufriedenheit in einem ablenkungsfreien, hürdenarmen Logging-Interface mit automatischer Werte-Vorbefüllung („Previous“-Daten) und nahtlos integrierten Pausen-Timern liegt. Während die Möglichkeit zur Trainingsplanung am PC (Web-App) einen massiven Produktivitätsgewinn darstellt, führen künstliche Funktionseinschränkungen der Gratis-Versionen (wie stark begrenzte Verlaufshistorien oder starre Trainings-Splits) zu erheblichem Nutzerwiderstand. Für unser Haltungscheck-Projekt empfiehlt sich ein werbefreies Freemium-Modell mit dauerhaft unbegrenztem Verlauf, das durch intuitive, interaktive Muskel-Heatmaps und modular anpassbare Profil-Widgets eine hohe Motivation zur Haltungsverbesserung erzeugt.

---

## Menüleiste

Die führenden Apps nutzen am Smartphone primär eine feste untere Menüleiste (Tab-Bar) mit 3 bis 5 Reitern, während Desktop-Web-Apps auf eine linke Seitenleiste oder eine obere Kopfzeile setzen.

| Position | Name original | Deutscher Name (Bedeutung) | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **Reiter 1 (Links)** | `Home` / `Feed` / `Profile` | Startseite / Feed / Profil | Sozialer Aktivitäten-Feed (Hevy), Suchzeile, Benachrichtigungen, Interaktionen (Likes, Kommentare), Profilübersicht (Strong). | Hevy (V1, V2, V3, V4, V7, V8, V9, V14, V15, V24, V25, V30), Strong (V6, V15, V34, V35, V36, V37, V38, V42, V44, V45, V47, V48) |
| **Reiter 2** | `Explore` / `History` / `Train` | Entdecken / Verlauf / Trainieren | Such- und Filterfunktionen für vorgefertigte Pläne/Programme, Übungsdatenbank, chronologischer Verlauf vergangener Einheiten, Muskelregeneration (Fitbod). | Hevy (V4, V5, V8, V24, V26, V31), Strong (V14, V15, V34, V36, V37, V38, V42, V44, V45, V47, V48), Boostcamp (V15), Fitbod (V49) |
| **Reiter 3 (Mitte)** | `Workout` / `Start Workout` / `+` | Training / Training starten | Zentraler Startpunkt: Button „Leeres Training starten“, Auflistung eigener und beispielhafter Routinen/Vorlagen, Erstellung neuer Schablonen. | Hevy (V1, V2, V3, V4, V5, V7, V8, V9, V14, V15, V18, V19, V24, V25, V30, V31), Strong (V6, V14, V15, V34, V35, V36, V37, V38, V39, V42, V44, V47, V48) |
| **Reiter 4** | `Statistics` / `Analytics` / `Measure` | Statistiken / Analysen / Messen | Detaillierte Trainingsstatistiken (Volumen, Dauer, Reps), Spinnendiagramme (Muscle Split), Heatmaps, Körpermessungen (Gewicht, KFA), Erholungsstatus. | Strong (V6, V15, V34, V36, V37, V38, V42, V44, V45, V47, V48), Hevy (V4, V5, V9, V31), Boostcamp (V15), Fitbod (V49) |
| **Reiter 5 (Rechts)** | `Profile` / `Settings` / `Store` | Profil / Einstellungen / Shop | Benutzerkennzahlen (Workouts, Follower), Dashboard mit anpassbaren Widgets (Makros, Gewicht), App-Einstellungen (Designs, Einheiten), Pro-Upgrades. | Hevy (V1, V2, V3, V4, V5, V7, V8, V9, V10, V14, V15, V18, V19, V24, V25, V26, V30, V31), Strong (V6, V14, V15, V34, V35, V36, V37, V38, V39, V42, V44, V45, V46, V47, V48) |

### Widersprüche & Versionen-Abwägung zur Menüleiste
*   **Widerspruch Hevy-Reiteranzahl:** Es gibt eine deutliche Diskrepanz bezüglich der Reiteranzahl bei Hevy. Ältere Videos (z. B. V4 aus 2022, V8, V26 aus 2025, V31) zeigen eine **5-Reiter-Navigation** (Home, Explore, Workout, Social/Athletes, Profile) [V8 bei 03:37; V26 bei 00:48]. Videos wie V7 (Dez 2025), V14 und V24 (Jan 2026) zeigen ein **4-Reiter-Design** (Home, Workout, Exercises, Profile) [V7 bei 00:34; V24 bei 04:38]. Die neueren Videos aus dem Jahr 2026 (V2, V3, V15, V30) zeigen jedoch durchgehend eine reduzierte **3-Reiter-Navigation** (Home, Workout, Profile) [V2 bei 01:48; V30 bei 00:20].
    *   *Abwägung:* Da die neueren 2026er-Fassungen (V2, V3, V15, V30) einheitlich das fokussierte 3-Reiter-Konzept abbilden, gilt dieses als aktuellste, gültige Version.
*   **Widerspruch Strong-Tab-Belegung:** Der fünfte Reiter bei Strong wechselt in den Videos zwischen „Store/Upgrade“ (V6, V14, V36, V44) und „Measure/Measurements“ (V15, V34, V37, V38, V42, V44, V45, V47, V48).
    *   *Abwägung:* Aus V36 [02:18] und V44 [00:27] geht hervor, dass sich der fünfte Reiter nach der Aktivierung der Pro-Version (oder im eingeloggten Pro-Zustand) automatisch von „Upgrade“ zu „Measurements“ umstellt.

---

## Startseite (von oben nach unten)

Die Startseite unterscheidet sich grundlegend nach dem gewählten Hauptreiter:

### 1. Trainings-Startseite (Reiter „Workout“ / „Start Workout“)
*   **Kopfzeile:** Ganz oben links steht der Titel (z. B. „Workout“ oder „Start Workout“). Oben rechts befindet sich oft ein gelbes „PRO“-Badge (Hevy/Strong), ein Einstellungen-Zahnrad (Strong) oder ein blaues Symbol des Vitruvianischen Menschen für Körperdaten-Messungen (Hevy V19 [00:12]).
*   **Schnellstart-Bereich („Quick Start“):** Ein prominenter, breiter Button zum sofortigen Einstieg: „+ Start Empty Workout“ (Hevy: V1, V7, V15, V18, V19, V24, V25, V30) oder „Start an Empty Workout“ (Strong: V14, V15, V34, V35, V36, V42, V44, V47, V48).
*   **Vorlagen-Bereich („Routines“ / „Templates“):** Darunter befinden sich Buttons wie „+ New Routine“ / „+ Template“ und „Explore Routines“ (Routinen erkunden) zur Erstellung und Suche von Plänen.
*   **Ordner-Strukturen:** Einklappbare Ordner-Kategorien (z. B. „2026 Winter Cut“ (Hevy V24 [10:10]) oder „Deload“ (Strong V46 [04:47])), in denen Workouts gruppiert sind.
*   **Routinen-Liste:** Karten der erstellten Pläne mit Namen (z. B. „Heavy Push“), einer Vorschau-Zeile der enthaltenen Übungen, der geschätzten Dauer, einer Muskel-Heatmap (Hevy V22 [05:36]) sowie dem blauen Button „Start Routine“.
*   **Minimiertes Live-Workout:** Ein schmales, farbig markiertes (z. B. grünes oder blaues) schwebendes Banner direkt über der Menüleiste, das eine im Hintergrund laufende Trainingseinheit mit Live-Timer anzeigt (Hevy V24 [04:38], V30 [01:01]).

### 2. Soziale Startseite (Reiter „Home“ / „Feed“ bei Hevy)
*   **Kopfzeile:** Dropdown-Pfeil neben „Home“, Lupe (Suche), Benachrichtigungsglocke, Briefumschlag-Symbol für Nachrichten (V22 [01:12]).
*   **Begrüßung:** Personalisierte Begrüßungskarte des Gründers Guillem Ros mit der Schaltfläche „Follow“ (V1 [01:58], V22 [01:12], V30 [00:26]).
*   **Vorgeschlagene Athleten („Suggested Athletes“):** Horizontales, scrollbares Karussell mit Nutzerkarten (Profilbild, Name, „Follow“-Button) und der Schaltfläche „+ Invite a friend“ (V1, V7, V22, V30).
*   **Aktivitäten-Feed:** Chronologisch sortierte Workout-Beiträge gefolgter Athleten. Jeder Post enthält Name, Datum, Workout-Dauer, bewegtes Gesamtvolumen, Sätze, Rekorde, eine Liste absolvierter Übungen, optional angehängte Fotos/Videos sowie Interaktions-Buttons (Likes, Kommentare, Teilen) (V1, V2, V3, V22, V25, V26, V33).

---

## Kernabläufe

### Kernablauf 1: Standard-Trainings-Logging (Hevy / Strong)
*(Gezeigte/erklärte Tipps im Ablauf: ca. 6 (Hevy V1) bis ca. 14 (Strong V36))*

1.  **Sitzung starten:** Den Reiter „Workout“ wählen. Auf „+ Start Empty Workout“ (leeres Training) oder unter einer Vorlage auf „Start Routine“ tippen. Falls bereits ein Training im Hintergrund läuft, warnt die App („You have a workout in progress“) und bietet an, dieses fortzusetzen („Resume“) oder ein neues zu starten (V1 [04:41], V30 [02:14]).
2.  **Übungen hinzufügen:** Auf den blauen Button „+ Add Exercise“ tippen. Es öffnet sich die Übungssuche mit Suchzeile und Filter-Dropdowns für „All Equipment“ (Ausrüstung) und „All Muscles“ (Muskeln) (V1 [02:44], V34 [00:30]). Die gewünschten Übungen anhaken (Miniatur-Animationen laufen daneben) und über „Add [X] exercises“ in den Log übernehmen (V1 [03:12], V24 [14:02]).
3.  **Sätze protokollieren:** Unter der Übung befindet sich eine Tabelle mit den Spalten „SET“ (Satznummer/Typ), „PREVIOUS“ (Leistung der letzten Session), „KG“/„LBS“ und „REPS“ (Wiederholungen). Der Nutzer trägt das aktuelle Gewicht und die Wiederholungszahl ein (V1 [03:57], V18 [01:16], V34 [02:43]).
    *   *Tipp (Autofill):* Ein Klick auf die grauen Werte der „Previous“-Spalte kopiert diese direkt als aktuellen Satz (V19 [01:04], V34 [03:04], V35 [01:42]).
    *   *Satz-Typ deklarieren:* Ein Tippen auf die Satznummer öffnet das Menü „Select Set Type“. Sätze können als „W“ (Warm Up / Aufwärmen), „1“ (Normal), „F“ (Failure / Muskelversagen) oder „D“ (Drop Set / Reduktionssatz) deklariert werden (V1 [03:48], V19 [01:31], V34 [01:21], V44 [02:16]).
4.  **Satz bestätigen:** Durch Tippen auf das graue Häkchen-Symbol ganz rechts wird der Satz als erledigt markiert; die Zeile färbt sich grün (V1 [05:04], V19 [00:33], V34 [02:47]).
5.  **Pause (Rest Timer):** Sobald der Satz abgehakt ist, startet automatisch der Pausen-Timer. Dieser läuft entweder als schmale schwarze Leiste am unteren Rand (Hevy V1 [05:04], V19 [00:40], V33 [00:07]) oder als Vollbild-Kreis-Overlay (Strong V6 [01:08], V34 [02:48], V35 [01:04]). Der Timer bietet Anpassungsknöpfe („+10s / +15s“, „-10s / -15s“) sowie einen „Skip“-Button (Überspringen) (V1 [05:24], V34 [02:53]). Nach Ablauf ertönt ein Signal.
6.  **Sitzung beenden:** Oben rechts auf „Finish“ (Beenden) tippen (V1 [05:50], V18 [01:25], V34 [03:29]). 
    *   *Plausibilitätsprüfung:* Bei ungewöhnlich kurzer Dauer fragt Hevy nach („Unusual Workout Duration“) (V1 [05:51], V9 [27:14]). 
    *   *Offene Sätze:* Strong fragt nach, ob unvollständige Sätze als erledigt markiert oder verworfen werden sollen (V42 [08:32], V44 [03:30]).
    *   *Abbrechen:* Ein Abbruch via „Discard/Cancel Workout“ verlangt eine Sicherheitsbestätigung im Dialogfeld (V2 [12:33], V4 [04:11], V36 [12:26], V46 [08:31]).
7.  **Zusammenfassung / Speichern:** Auf der „Save Workout“-Seite können Fotos/Videos angehängt, eine Beschreibung eingetippt, das genutzte Fitnessstudio verortet („Gym Tagging“, V5 [03:22]) und die Sichtbarkeit (Everyone/Friends/Private) eingestellt werden (V1 [06:09], V24 [09:42], V25 [03:07]).
8.  **Erfolgsbildschirm (Gamification):** Es erscheint eine Bestätigung („Nice work!“ / „Well Done!“) mit Konfetti-Animation, Kalender-Monatsübersicht (Tage mit absolvierten Trainings sind farblich markiert) und spielerischen Meilenstein-Vergleichen (z.B. „Du hast 600 kg gehoben. Das ist, als würde man ein Motorrad/einen Hubschrauber anheben!“ oder „T-Rex-Gewichtsvergleich“) (V1 [06:12], V18 [01:32], V24 [10:16], V26 [03:22], V34 [03:34], V35 [01:20]).

### Kernablauf 2: KI-gestütztes und regenerationsbasiertes Training (Fitbod)
*(Gezeigte/erklärte Tipps im Ablauf: ca. 4 (V49))*

1.  **Sitzungs-Generierung:** Die App generiert vollautomatisch ein fertiges Tages-Workout basierend auf dem hinterlegten Ausrüstungs-Profil („Gym Profile“), dem Fitnessziel und der prozentualen Muskelregeneration (V49 [01:14], V50 [01:24]).
2.  **Sitzung starten:** Tippen auf den schwebenden roten Button „Start Workout“ (V49 [02:54]).
3.  **Satz eintragen & bewerten:** Nach Ausführung eines Satzes auf „LOG SET“ tippen (Häkchen wird grün) (V49 [03:14]). Unmittelbar danach fragt die App die Anstrengung ab („Rate Your Last Set“ auf einer Skala von „Too Easy“ bis „Max Effort“) (V50 [01:07]).
4.  **Pause:** Der Pausen-Timer („Rest“) läuft unten ab; die Zeit kann sekundenweise über Plus/Minus-Tasten angepasst werden (V49 [03:15]).
5.  **Anstrengungsbewertung & Beenden:** Nach allen Übungen wird eine Gesamtanstrengungsskala („Exertion Rating“, z. B. „Hard“) ausgefüllt (V49 [03:27]). Tippen auf „Finish Workout“ (V49 [03:45]) und Bestätigung via „Log Workout“ (V49 [03:47]).
6.  **Zusammenfassung:** Die „Workout Summary“ zeigt Gesamtdauer, Übungsanzahl, Volumen, verbrannte Kalorien und feiert Rekorde (PRs) mit Konfetti (V49 [03:54]).

---

## Weitere Bildschirme

### 1. Routinen / Vorlagen
*   **Erstellung & Bearbeitung:** Ermöglicht das Vordefinieren von Übungsabfolgen, Ziel-Sätzen, Gewichten und Pausenzeiten. Übungen können neu angeordnet, ausgetauscht („Replace Exercise“) oder per Drag-and-Drop verschoben werden (V1 [03:31], V10 [57:07], V34 [02:24]).
*   **Supersätze:** Mehrere Übungen lassen sich direkt zu Supersätzen koppeln (lila markiert in Hevy; rot/grün/blau markiert in Strong, um verschachtelte Supersätze visuell abzugrenzen) (V9 [08:23], V11 [11:07], V34 [00:46], V41 [00:36]).
*   **Routinen-Ordner:** Organisation von Vorlagen in einklappbaren Ordnern (per Drag-and-Drop sortierbar), um visuelle Überladung zu vermeiden (Hevy: V9 [36:13], V24 [10:10], V31 [00:17]; Strong Pro: V36 [04:21], V42 [03:58]).
*   **Ergänzende Funktionen:**
    *   *Speichern nach freiem Training:* Am Ende eines freien, ungeplanten Trainings fragt Strong automatisch: „Save as Template?“ (V35 [01:21], V36 [12:27], V47 [08:48]).
    *   *AI-Trainer / Plugins:* Hevy Pro enthält den regelbasierten „Hevy Trainer“ für automatische Gewichtsprogression (V32 [00:21]). Zudem können Trainingspläne extern über ChatGPT generiert und per Knopfdruck („Save Program to Hevy“) in die App importiert werden (V5 [04:21]).
    *   *Widerspruch Übungstausch Web vs. Mobile:* In Hevy Web-App fehlt im Vergleich zur Mobile-App die Schaltfläche „Replace Exercise“ beim Bearbeiten von Routinen (V10 [101:25]).

### 2. Übungs-Seite (Katalog & Detailansicht)
*   **Such- und Filterfunktion:** Katalog gegliedert nach Muskelgruppen und Ausrüstung (V1 [02:46], V49 [02:09], V51 [00:50]). Suchzeile reagiert in Echtzeit und zeigt bereits während der Eingabe kleine animierte Bewegungs-Icons (V33 [01:11]).
*   **Detail-Reiter der Übungsseite:**
    1.  `About` / `Summary` (Info):
        *   Animierte Loop-Grafik (GIF/Video-Dauerschleife) der Bewegungsausführung (V3 [01:04], V36 [03:43], V44 [01:21]). Bei Fitbod lässt sich der Kamerawinkel wechseln und die Geschwindigkeit anpassen (z.B. 0.5x, V49 [04:54]).
        *   Anatomische Muskelkarte (3D/2D-Modell): Primär beanspruchte Muskeln leuchten rot, sekundäre Muskeln gelb oder blau (V2 [03:57], V21 [00:05], V22 [06:51], V24 [06:18], V26 [00:31]).
        *   Textliche, durchnummerierte Schritt-für-Schritt-Anleitung (V2 [03:57], V3 [02:49], V22 [07:07], V44 [01:21]).
        *   Persönliche Rekorde (PRs) in Boxen: „Heaviest Weight“ (Schwerstes Gewicht), „Best 1RM“ (Einer-Wiederholungs-Maximum), „Best Set Volume“, „Best Session Volume“ (V3 [01:04], V4 [06:43], V19 [03:04], V36 [04:25]).
        *   „Strength Level“: Prozentualer Kraftniveau-Vergleich mit anderen Hebern gleichen Alters und Gewichts (Klassen: Beginner, Intermediate, Advanced, Elite) (V3 [01:04], V10 [105:38], V26 [02:21]).
    2.  `History` (Verlauf): Chronologische Liste aller jemals absolvierten Sätze, Gewichte und berechneten 1RM-Werte für diese spezifische Übung (V3 [01:04], V6 [02:12], V24 [06:30], V37 [02:35]).
    3.  `Charts` (Diagramme): Interaktive Liniendiagramme für die Gewichtsentwicklung über Zeit (Filter z.B. „Last 3 months“ oder „Year“). Bietet Optionen für „Heaviest Weight“, „One Rep Max“ und „Best Set Volume“ (V3 [01:04], V4 [06:43], V6 [02:21], V19 [03:03], V37 [00:20]).
    4.  `Records` (Rekorde): Allzeit-Bestleistungen und eine tabellarische Auflistung der besten Leistungen sortiert nach Wiederholungszahl (1-12 Reps) samt theoretisch berechnetem Maximalgewicht (V37 [01:52], V42 [07:08], V47 [04:19]).
    5.  `Leaderboard` (Bestenliste): Rangliste unter App-Nutzern (V3, V10, V26).
*   **Eigene Übungen erstellen („Custom Exercises“):** Über „+ Custom/Create Exercise“. Eingabe von Name, Übungstyp (Weight Reps, Reps Only, Duration, etc.), Ausrüstung und Primär- sowie Sekundärmuskeln. Möglichkeit, eigene Bilder oder Ausführungsvideos hochzuladen (V3 [10:04], V5 [01:10], V11 [01:32], V31 [01:10]).
    *   *Widerspruch Bearbeitung Web vs. Mobile:* In der Hevy Web-App können eigene Übungen zwar erstellt, aber im Gegensatz zur mobilen App nicht editiert oder gelöscht werden (V28 [04:10]).

### 3. Verlauf / Statistik
*   **Dashboard-Schnellzugriff:** Im Profil-Reiter führen vier quadratische Kacheln direkt zu den Unterseiten: „Statistics“ (Statistiken), „Exercises“ (Übungen), „Measures“ (Körpermaße) und „Calendar“ (Kalender) (V1 [02:13], V2 [07:32], V3 [00:45], V24 [05:34], V34 [00:10]).
*   **Kalender:** Monatskalender-Raster, bei dem Tage mit absolvierten Workouts durch farbige Punkte (blau bei Hevy, grün/orange bei Strong) markiert sind. Tippen auf einen Tag öffnet die detaillierten Sätze der Session (V4 [01:49], V8 [04:00], V24 [14:05], V25 [01:53], V37 [01:23]).
*   **Fortschritts-Diagramme:**
    *   Balkendiagramm der wöchentlichen/monatlichen Trainingszeit (Metriken umschaltbar zwischen „Duration“, „Volume“ und „Reps“) (V1 [02:13], V2 [07:32], V22 [07:51]).
    *   *Muscle Split / Heatmap:* Radar-/Spinnendiagramm zur Muskelgruppenverteilung der letzten 30 Tage (V2 [07:51], V4 [04:27], V24 [14:56]). Graphische, farbig markierte Anatomie-Anzeige des Körpers (Vorder- und Rückseite) zur Visualisierung beanspruchter Muskeln (V15 [04:04], V24 [15:23], V26 [00:12]).
    *   *Körpermessungen („Measures“):* Gewicht, Körperfettanteil und Körperteil-Umfänge (Brust, Taille, Arme) als Liniendiagramme mit historischer Verlaufsliste (V2 [08:28], V4 [01:37], V37 [01:18], V44 [01:28]).
    *   *Athleten-Vergleich:* Direktvergleich zweier Nutzer bezüglich Volumen, Trainingszeit und 1RM bei identischen Übungen über farbige Balkendiagramme (V4 [05:58], V33 [00:47]).
    *   *Fitbod Recovery:* Visuelle 3D-Körper-Heatmap der Regeneration in Prozent (V49 [04:11]).
*   **Widerspruch Verlaufs-Einschränkung:**
    *   *Hevy Free:* Schränkt den einsehbaren Statistik-Verlauf hart auf die letzten 3 Monate ein (V3 [00:45], V23 [01:37]).
    *   *Strong Free & Boostcamp Free:* Bieten unbegrenzten Zugriff auf den gesamten Trainingsverlauf in der Gratis-Version (V15 [05:06], V47 [11:41]).

### 4. Profil
*   **Profilbereich:** Zeigt Avatar-Bild, Name/Username, Biografie, Web-Link, Statusbezeichnung (z. B. „Lifter“) und Zähler für Workouts, Followers und Following. Hevy integriert einen Statusbalken zur Erhöhung der Profilvollständigkeit („Your profile is 80% finished“) (V1 [02:13], V8 [04:00], V22 [07:50], V30 [02:24]).
*   **Dashboard-Widgets (Strong):** Das Profil-Dashboard lässt sich flexibel mit Kacheln/Widgets bestücken, z. B. „Daily Macros“ (Nährstoff-Kreisdiagramm für Kalorien, Protein, Fett, Kohlenhydrate), „Calories This Week“ (Balkendiagramm) oder spezifische Übungsdiagramme (V6 [02:46], V34 [00:10], V37 [01:11], V44 [00:30], V48 [00:45]).
*   **Chronik:** Scrollbare, chronologisch sortierte Liste der in der Vergangenheit absolvierten Trainingseinheiten.

---

## Einstieg und Bezahlseite

### Onboarding-Einstiegs-Ablauf (Seite für Seite)
1.  **Anmelde-Schnittstelle:** Registrierung über E-Mail/Passwort oder Social Logins („Sign up with Google“, „Sign up with Apple“, „Continue with Facebook“) (V1 [00:27], V9 [04:41], V36 [01:39], V40 [00:38]).
2.  **Benutzername erstellen:** Eingabefeld für den Wunschnamen. Echtzeit-Validierung verhindert die Registrierung bei bereits vergebenem Namen durch eine rote Fehlermeldung: „Username already exists“ (Hevy V7 [00:20], V8 [01:12]).
3.  **Einheiten-Auswahl („Select Units“):** Direktes Festlegen der Einheiten für Gewicht (kg / lbs), Distanz (kilometers / miles) und Körpermaße (cm / in) zur Vermeidung späterer Konfigurationsfehler (V7 [00:21], V8 [01:23], V9 [06:03], V18 [00:18]).
4.  **Health-Einbindung:** Berechtigungsabfragen für Apple Health (iOS) oder Android Health Connect zur Synchronisation von Fitness- und Körperdaten (V8 [01:43], V9 [06:36], V18 [01:37], V44 [03:41]).
5.  **Paywall / Bezahlseite:** Wird in fast allen Onboarding-Prozessen direkt nach der Ersteinrichtung vorgeschaltet (überspringbar via „Skip“ / „Not now“) (V7 [00:29], V8 [02:00], V9 [08:17], V18 [00:57], V36 [02:05]).
6.  **E-Mail-Einwilligung:** Bildschirm „Can we send you emails?“ mit Häkchen-Optionen für Tipps, neue Funktionen und Angebote (V7 [00:32], V8 [02:59], V9 [08:23], V18 [00:58]).
7.  **Marketing-Befragung:** Frage „How did you hear about Hevy/Fitbod?“ mit einer Auswahlliste (TikTok, App Store, Google Search, Friends or Family, ChatGPT, etc.) (V7 [00:33], V8 [03:23], V9 [08:36], V50 [03:34]).
8.  **Demokarte / Onboarding-Karussell:** Kurze interaktive Informationskarten zur Veranschaulichung der Logging-Funktionen (V8 [03:18], V9 [08:27], V18 [01:01]).
9.  *Abweichung Fitbod-Fragebogen (V50 [00:35]):* Fitbod schaltet vor die Körperdaten eine gezielte Befragung zu Fitness-Zielen (Muscle building, weight loss), Trainings-Gewohnheiten, Trainings-Erfahrung (Beginner, Intermediate, Advanced) und dem Trainingsort zwecks KI-Plangenerierung.

### Bezahlseiten-Konditionen (Preise und Währungen)

Die Tarife weisen je nach Währung, Plattform (iOS App Store vs. Web-App) und Auswertungsjahr erhebliche Unterschiede auf.

#### Hevy Pro Tarife

*   **US-Dollar ($) – App Store (V9 [08:17], V22 [02:43]):**
    *   *Monthly:* **$3.99** / Monat (in V22 als $4/Monat mündlich erwähnt).
    *   *Yearly:* **$31.99** / Jahr (kennzeichnet 33 % Ersparnis).
    *   *Lifetime:* **$104.99** Einmalzahlung.
*   **US-Dollar ($) – Web-Version (V9 [03:14], V12 [00:51], V24 [18:42], V28 [01:40]):**
    *   *Monthly:* **$2.99** / Monat (auch in V24 als aktive Option für $2.99 gelistet).
    *   *Yearly:* **$23.99** / Jahr (in V23 als $23.99/Jahr gelistet).
    *   *Lifetime:* **$74.99** Einmalzahlung.
*   **Indian Rupees (Rs / ₹) (V7 [00:29]):**
    *   *Monthly:* **Rs 820** / Monat.
    *   *Yearly:* **Rs 6,700** / Jahr.
    *   *Lifetime:* **Rs 11,900** einmalig.
*   **Nigerian Naira (₦) (V8 [02:09]):**
    *   *Monthly:* **₦2,480.00** / Monat.
    *   *Yearly:* **₦6,700.00** / Jahr (beinhaltet 7 Tage kostenlose Testphase).
    *   *Lifetime:* **₦26,000.00** einmalig.
*   **Japanese Yen (¥) (V3 [10:48]):**
    *   *Monthly:* **¥300** / Monat.
    *   *Yearly:* **¥1.300** im 1. Jahr (Folgejahre ¥2.600 / Jahr).
    *   *Lifetime:* **¥11.800** einmalig.

#### Strong Pro Tarife (USD, V36 [02:05], V42 [01:44], V44 [05:09], V46 [09:55], V47 [11:18])
*   *Monthly:* **$4.99** / Monat (beinhaltet 1 Monat kostenlose Testphase, V42 [02:01]).
*   *Yearly:* **$29.99** / Jahr (in V46 als CAD $40 / USD $30 gelistet; V36 zeigt 60 Tage kostenlose Testphase bei Registrierung [02:05]).
*   *Lifetime:* **$99.99** einmalig (in V46 als CAD $130 / USD $99 gelistet).

#### Fitbod Elite Tarife (USD, V49 [07:04], V50 [03:44])
*   *Monthly:* **$12.99** / Monat.
*   *Yearly:* **$79.99** / Jahr (ältere Fassung V49); neuere 2026er-Fassung (V50) zeigt eine Erhöhung auf **$119.99 bis $149.99** / Jahr.

#### Sonstige Tarife
*   *Hevy Coach (V27 [02:26]):* **$25 / Monat** für 1 bis 10 Klienten (beinhaltet 30 Tage kostenlose Testphase ohne Kreditkarte).
*   *Handler (V23 [04:08]):* **$79.99 / Jahr** (beinhaltet 7 Tage Testphase).

#### Gratis-Grenzen (Freemium-Einschränkungen)
*   **Hevy Free:** Komplett werbefrei. Limitiert auf maximal 4 Routinen, maximal 7 eigene Übungen und maximal 3 Monate Verlaufsgrafiken (ältere Trainingsdaten bleiben auf den Servern gespeichert, sind aber erst nach Pro-Upgrade wieder sichtbar) (V1, V3, V8, V9, V23, V24).
*   **Strong Free:** Komplett werbefrei (V42, V44). Limitiert auf maximal 3 eigene Routinen/Templates (V36, V42, V46, V47). Der Scheibenrechner (Plate Calculator), der Aufwärm-Rechner, detaillierte Körpermaße-Einträge und alle Fortschritts-Diagramme sind gesperrt (V36, V44, V47).
*   **Boostcamp Free:** Werbefrei. Unbegrenzter Verlauf, unbegrenzte eigene Programme, Plate Calculator, PR-Tracking und RPE-Eingabe sind komplett gratis. Pro-Features umfassen die automatische Progression und Muskel-Heatmaps (V15 [05:28]).
*   **Fitbod Free:** Kein Freemium-Modell. Nur die ersten **3 Workouts** dürfen kostenlos protokolliert werden, danach sperrt die Paywall die gesamte Anwendung (V49, V50, V51).

### Widersprüche & Versionen-Abwägung bei Preisen
*   **Widerspruch Hevy-Preise:** In den Videos werden stark schwankende US-Dollar-Preise genannt. Video 1 (Nov 2023) nennt **$38.99/Jahr** und **$119.99/Lifetime** [01:10]. Die neueren Videos aus dem Jahr 2026 (V23, V24) dokumentieren deutlich niedrigere Preise von **$2.99/Monat, $23.99/Jahr** und **$74.99/Lifetime** [V23 bei 02:48; V24 bei 18:42].
    *   *Abwägung:* Da die 2026er-Daten jünger sind, gelten die gesenkten Tarife ($2.99 / $23.99 / $74.99) als die aktuell gültige Preisstruktur für Hevy Pro im US-App-Store.
*   **Widerspruch Fitbod-Jahrespreis:** Video 49 (2020) zeigt **$79.99/Jahr** [06:59], während das neuere Video 50 (2026) einen Preis von **$119.99 bis $149.99/Jahr** angibt [03:44].
    *   *Abwägung:* Es gilt der neuere, deutlich gestiegene Preis aus 2026 ($119.99 bis $149.99).

---

## Stärken und Beschwerden laut Videos

### Hevy Workout Tracker
*   **Stärken:**
    *   Vollkommen werbefreie Basisversion (V12, V23).
    *   Sehr modernes, sauberes, leicht zu navigierendes UI (V12, V14, V22, V24, V26, V27).
    *   Hervorragende, komplett autark auf der Apple Watch / WearOS nutzbare Smartwatch-App (Sätze loggen und beenden ohne Handy-Interaktion, V2, V23, V24, V26).
    *   Offline-Nutzung möglich; Daten werden bei Netzempfang im Hintergrund synchronisiert (V23).
    *   Sehr komfortable Planung und Erstellung von Routinen am Desktop-PC (Web-App) mit automatischer Synchronisation zum Smartphone (V9, V11, V28).
    *   Zellgenaue Satz-Klassifizierung (W, F, D) und intuitive RPE-Anstrengungsskala (V3, V12, V25, V26).
    *   Sehr nützliches „Autofill“-Feature: Ein Klick auf den grauen Text der vorherigen Einheit („PREVIOUS“) trägt das Gewicht und die Wiederholungen sofort ein (V19 [01:04]).
    *   Workout-Minimierung: Ein laufendes Training lässt sich in eine schmale, grüne Fußzeile minimieren, um währenddessen ungehindert im Übungsverzeichnis oder dem Verlauf nachzuschlagen (V24 [05:13], V30 [02:21]).
    *   Präzises, dreistufiges Notizsystem (Übungsnotiz, Routinennotiz, Trainingsnotiz, V5).
*   **Beschwerden / Schwächen:**
    *   Künstliche 3-Monate-Verlaufssperre in der Gratisversion enttäuscht Langzeitnutzer (V3, V23).
    *   Das wichtige RPE-Tracking ist standardmäßig deaktiviert und tief in den Einstellungen versteckt (V3, V22).
    *   Kein Fortsetzen eines versehentlich abgespeicherten Trainings möglich (V22).
    *   Die Bezeichnung „Routine“ für ein einzelnes Tagestraining ist unlogisch und zwingt Nutzer zu Ordner-Workarounds für echte Wochenpläne (V24 [10:13]).
    *   Der Social-Media-Feed auf dem ersten Hauptreiter ist für isoliert trainierende Solo-Nutzer unbrauchbar und verschwendet Platz (V24 [05:55]).
    *   Medien-Bugs: Bild-Uploads schlagen in der Web-Applikation gelegentlich fehl (V11 [05:10]). Eigene Übungen können im Web zwar erstellt, aber nur mobil editiert oder gelöscht werden (V28 [04:10]).
    *   Der Trainingsplaner sperrt alternative Trainingsfrequenzen und zwingt den Nutzer in starre vordefinierte Splits (z. B. 4 Tage = zwingend Upper/Lower Split) (V22 [13:12]).

### Strong Workout App
*   **Stärken:**
    *   Ästhetisches, minimalistisches Design ohne störende Werbebanner im Stil eines digitalen Notizbuchs (V14, V15, V42, V43, V45).
    *   Schnelles Vorbefüllen des nächsten Satzes spart Tipparbeit (V36 [11:34]).
    *   „Replace Exercise“-Funktion erlaubt das flexible Tauschen von Übungen mitten im aktiven Training bei belegten Geräten (V34 [01:04], V36 [09:44], V42).
    *   Anpinnbare Dashboard-Widgets im Profil erlauben ein hochgradig personalisiertes Tracking (V6, V37, V38, V42, V44, V45).
    *   Hervorragender Daten-Export für Tabellenkalkulationen (CSV) (V14 [03:24]).
    *   Nahtloser Deep-Link-Import: Workout-Links aus Drittanbieter-Plattformen öffnen direkt die App (oder den App Store) und laden das geteilte Training sofort fehlerfrei (V40).
*   **Beschwerden / Schwächen:**
    *   Eklatanter Entwicklungsstillstand; seit Jahren werden (außer Bugfixes) keine neuen Funktionen integriert (V42, V44).
    *   Sehr restriktives Gratis-Limit von nur 3 Vorlagen zwingt schnell zum teuren Kauf (V36, V42, V45, V46).
    *   Die 5 mitgelieferten Standard-Beispielroutinen lassen sich weder bearbeiten noch löschen und verstopfen das UI (V42 [01:31]).
    *   **Kritisches Defizit:** Keine Pausenfunktion im aktiven Training. Ein laufendes Workout kann nur weiterlaufen oder komplett abgebrochen werden, wobei alle aktuellen Daten unwiderruflich verloren gehen (V46 [08:11]).
    *   Die automatische 1RM-Berechnung liefert teilweise physikalisch unrealistische Fantasiewerte (V42 [07:32]).
    *   Kritik an der Integration von unerwünschten KI-Features in neueren Versionen („AI slop“, V45 [00:45]).
    *   Fehlerhafte Volumenberechnung bei Kurzhantelübungen (verdoppelt das Gewicht standardmäßig automatisch, führt bei einarmigen Übungen zu falschen Daten) (V47 [10:49]).
    *   Gelegentliche Datumsfehler bei Synchronisationen (V46 [05:00]).

### Fitbod AI
*   **Stärken:**
    *   Sehr geringe Einstiegshürde durch vollautomatische Generierung von Tages-Workouts (V50 [02:04]).
    *   Hervorragende Übungs-Demovideos mit anpassbaren Kamerawinkeln und regelbarer Abspielgeschwindigkeit (V49 [04:54]).
    *   Sehr übersichtliche, detaillierte 3D-Heatmap der Muskel-Ermüdung und Regeneration (V49 [04:11]).
*   **Beschwerden / Schwächen:**
    *   Absolut keine Möglichkeit, eigene, benutzerdefinierte Übungen zu erstellen (V49 [05:21]).
    *   Keine Ordnerstruktur für gespeicherte Pläne (V49 [05:28]).
    *   Hartes Paywall-Limit nach nur 3 Workouts; kein echtes Freemium-Modell (V49, V51).
    *   **Hauptbeschwerde:** Die Übungs-Demovideos enthalten keinerlei Ton, Sprachhinweise oder Coaching-Erklärungen. Es wirkt wie eine reine, stumme Videobibliothek (V50 [04:12]).
    *   Der KI-Algorithmus wird für Fortgeschrittene schnell monoton und repetitiv; zudem reagiert er nicht auf die tagesaktuelle körperliche Verfassung des Nutzers (V50 [02:53], V51 [00:59]).

---

## Empfehlungen für unsere App

1.  **Hürdenfreier und schneller Einstieg (Low Friction):** Unser Haltungscheck muss sofort nach Abschluss des Onboardings eine erste, maßgeschneiderte Analyse oder ein vorgefertigtes Haltungsprogramm bereitstellen, anstatt den Nutzer mit einer leeren Bibliothek allein zu lassen.
2.  **Multitasking & Fortsetzungs-Garantie im Check:** Eine aktive Haltungs-Session muss jederzeit pausiert, in eine schmale Statusleiste am unteren Bildschirmrand minimiert (wie das Hevy-Workout-Collapse) und später am Tag fortgesetzt werden können. Ein versehentliches Beenden oder eine App-Unterbrechung (z. B. durch ein Telefonat) darf niemals zu Datenverlust führen.
3.  ** previous-Wert-Vorschau & Ein-Klick-Autofill:** Beim Erfassen von Haltungsparametern (z. B. Dehnungszeit in Sekunden oder Schmerzniveaus) müssen die Werte der letzten Session direkt hellgrau im Eingabefeld eingeblendet werden. Ein einfacher Klick auf diese Werte übernimmt sie sofort per Autofill.
4.  **Anatomische Haltungs-Heatmaps zur Fehlstellungsvisualisierung:** Wir sollten das regenerative Muskel-Heatmap-Prinzip adaptieren: Eine interaktive 3D/2D-Körpergrafik (Vorder-, Seiten- und Rückansicht) hebt verkürzte oder überdehnte Muskelpartien farbig hervor (z. B. rot für akute Nackenverspannung, gelb für leichte LWS-Fehlhaltung), um dem Nutzer sofort visuelles Feedback zu seinem Haltungsstatus zu liefern.
5.  **Anheftbare Dashboard-Widgets für Haltungsfortschritte:** Das Dashboard auf der Profil-Startseite muss frei konfigurierbare Widgets erlauben. Nutzer können so für sie wichtige Graphen (z.B. den Verlauf des Nacken-Kopfwinkels, schmerzfreie Tage oder wöchentliche Haltungs-Übungsminuten) direkt anpinnen.
6.  **Audiovisuelles Coaching für Haltungs- und Dehnübungen:** Da stumme Demovideos (wie bei Fitbod kritisiert) kein echtes Training ersetzen, müssen unsere Übungsanleitungen zwingend mit präzisen, abschaltbaren Audio-Coaching-Hinweisen versehen werden (z. B. akustisches Signal bei Erreichen der Dehnungsdauer, Live-Sprachkorrekturen wie „Schultern aktiv nach hinten-unten ziehen“).
7.  **Farbliche Kopplung von Haltungs-Kombinationen:** Wenn Übungen zwingend nacheinander ausgeführt werden müssen (z. B. erst Brustmuskel dehnen, dann oberen Rücken kräftigen), sollten diese im Log über das Supersatz-Muster mit klaren, farbigen vertikalen Verbindungslinien optisch als zusammenhängende Blöcke geklammert werden.
8.  **Detaillierte Haltungs- und Belastungsklassifizierung:** Integrieren einer schnellen Einstufung der Übungsausführung direkt am Zeilenrand (analog zur Satz-Klassifizierung): Der Nutzer markiert die Dehnung/Übung als „Schmerzfrei“, „Leichtes Ziehen“ oder „Fehlhaltung/Abbruch“, um die spätere Analyse der Haltungsqualität zu schärfen.
9.  **Vollwertiger Web-Editor zur Plan-Konfiguration:** Da komplexe Planungen und das Anlegen eigener Übungen mit Texteingaben und Bild-Uploads am Desktop-PC nachweislich als wesentlich komfortabler empfunden werden, sollte eine Web-Oberfläche zur reinen Trainingsplanung mit fehlerfreier Echtzeit-Synchronisation zur mobilen App bereitgestellt werden. Administrative Daten-Aktionen (Erstellen, Bearbeiten, Löschen) müssen dabei auf allen Plattformen gleichwertig ausführbar sein.
10. **Faires, transparentes Freemium-Modell mit Lifetime-Option:** Wir sollten auf nervige Werbebanner und künstliche Daten-Sperren (wie das Sperren des Verlaufs nach 3 Monaten) verzichten, um maximales Nutzervertrauen aufzubauen. Die Monetarisierung erfolgt stattdessen über Komfortfunktionen (z. B. unbegrenzte Pläne, tiefe statistische Analysen, Therapeuten-Export). Neben den Abo-Modellen ist zwingend eine einmalige Lifetime-Kaufoption anzubieten.

---

## Lücken (was kein Video zeigt)

*   **Der eigentliche visuelle Haltungscheck:** Keines der 31 ausgewerteten Videos zeigt die tatsächliche technische Umsetzung oder den Interface-Ablauf einer sensorgestützten oder videobasierten Symmetrie- und Haltungsanalyse (z. B. über die Smartphone-Kamera), obwohl dies die namensgebende Kernfunktion einer „Haltungscheck-App“ ist.
*   **Reaktion auf akute körperliche Beschwerden:** Kein Video demonstriert ein Interface-Muster, wie die App reagiert, wenn der Nutzer vor oder während einer Einheit akute Schmerzen angibt (z. B. ein Sofort-Abbruch-Sicherheitsventil mit direktem Vorschlag für regenerative Entlastungsübungen, die den regulären Plan dynamisch überschreiben).
*   **Offline-Verhalten auf der Bezahlseite:** Es wird an keiner Stelle gezeigt oder erklärt, wie sich die Paywall oder der Kaufprozess verhält, wenn sich der Nutzer im Offline-Modus (z. B. in einem Empfangsloch im Keller-Fitnessstudio) befindet.
*   **Zusammenführung hybrider Datenquellen:** Kein Video zeigt die detaillierte Benutzeroberfläche zur simultanen Zusammenführung und Bereinigung von Konflikten, wenn Daten sowohl aus Apple Health (iOS) als auch Android Health Connect (Android) parallel in dasselbe Benutzerkonto einfließen (z. B. bei der Nutzung von Geräten beider Ökosysteme).
*   **Web-Interface zur Übungs-Bearbeitung:** Obwohl Video 28 [04:10] explizit erwähnt, dass das Löschen und Editieren eigener Übungen in der Web-App gesperrt ist und nur mobil funktioniert, zeigt kein Video die tatsächliche administrative Fehlermeldung oder den genauen UI-Zustand dieser Web-Einschränkung.

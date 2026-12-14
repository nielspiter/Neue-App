# Leitbild aus Videos: Haltungscheck

Grundlage: 6 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 13:09 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

## Kurzurteil (3 Sätze)
Die analysierten Apps (vorrangig Hevy, ergänzt durch Strong) konzentrieren sich auf eine hocheffiziente Protokollierung von Krafttrainingseinheiten durch tabellarische Satz-Eingaben, automatisierte Pausen-Timer und umfangreiche Übungskataloge mit Fortschrittsanalysen. Während ältere Fassungen und Tutorials auf eine schlanke 3-Reiter-Struktur setzten, erweitert die neuere App-Fassung von Hevy das System um ein 5-Reiter-Layout, eine gym-optimierte Spezialtastatur, ein dreistufiges Notizsystem sowie externe KI-Imports. Das Freemium-Geschäftsmodell schränkt die Anzahl speicherbarer Routinen sowie die historische Verlaufsansicht ein, um Nutzer in kostenpflichtige Abonnements oder Lifetime-Lizenzen zu führen.

---

## Menüleiste

Es besteht ein strukturrelevanter Widerspruch zwischen den App-Fassungen bezüglich der Anzahl und Anordnung der Hauptreiter in der unteren Navigationsleiste:
* **3-Reiter-Struktur:** Gezeigt in Video 1 (01:57), Video 2 (01:48) und Video 3 (00:30, 00:45) für Hevy.
* **5-Reiter-Struktur:** Gezeigt in Video 4 (00:55), Video 5 (00:45 – neuere Funktionsübersicht) für Hevy sowie Video 6 (00:13) für Strong.

Da Video 5 den neuesten Funktionsstand („Latest Features“) abbildet, gilt für das aktuelle Hevy-Design die 5-Reiter-Navigation.

| Position | Name original | Deutsch | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **1 (ganz links)** | `Home` | Startseite / Feed | Social-Activity-Feed (Trainings von Freunden/eigenen), Benachrichtigungen, Suche, Athleten-Vorschläge. | Vid 1 (01:58), Vid 2 (01:33), Vid 3 (08:40), Vid 4 (00:55), Vid 5 (00:45) |
| **1 (Strong)** | `Profile` | Profil | Profilübersicht, Wochentrainings-Diagramm, Direkt-Links zu Routinen, Übungen und Messungen. | Vid 6 (00:13) |
| **2** | `Workout` / `Routines` | Training / Routinen | Liste der eigenen Routinen („My Routines“), Programme erkunden („Explore“), Knopf für leeres Training. | Vid 1 (02:09), Vid 2 (02:31), Vid 3 (06:52), Vid 4 (01:56), Vid 5 (00:45), Vid 6 (00:14) |
| **3 (nur 5-Reiter)** | `+` / `Start` | Neues Training | Prominenter Zentral-Button zum direkten Starten einer freien Trainingseinheit. | Vid 4 (00:55), Vid 5 (00:45), Vid 6 (00:13) |
| **4 (nur 5-Reiter)** | `Statistics` / `Charts` | Statistiken / Diagramme | Analyse-Dashboard, Spinnendiagramme (Muscle Split), Auswertungs-Grafiken über Zeiträume. | Vid 4 (04:27), Vid 5 (04:32), Vid 6 (02:21) |
| **3 bzw. 5 (ganz rechts)** | `Profile` / `Settings` | Profil / Einstellungen | Nutzerstatistiken, persönliche Rekorde, Körpermaße, Kalender, App-Einstellungen (Zahnrad). | Vid 1 (02:13), Vid 2 (07:32), Vid 3 (00:45), Vid 4 (01:20), Vid 5 (04:15), Vid 6 (00:13) |

---

## Startseite (von oben nach unten)

Die Startseite (Reiter `Home`) fungiert bei Hevy als zentraler Social-Feed. Bei Strong (Video 6, 00:12) existiert diese Seite nicht; dort bildet das eigene Profil die Startansicht.

Aufbau bei Hevy von oben nach unten:
1. **Kopfzeile:** Dropdown „Home“, Suchfeld („Search user“ / Nutzersuche), Benachrichtigungssymbol (Glocke) und Chat-Symbol (Vid 1 01:58, Vid 4 00:55).
2. **Aktions-/Rabatt-Banner (optional):** Zeitlich begrenzte Hinweise wie „50% OFF Summer Sale!“ mit Countdown-Timer (Vid 3 00:47).
3. **Begrüßungs- & Netzwerkbereich:** Gründer-Begrüßungskarte („Guillem Ros“ mit Follow-Button), Karussell „Suggested Athletes“ (Vorgeschlagene Athleten), „+ Invite a friend“ (Freund einladen), „Discover Athletes“ und „Connect Contacts“ (Vid 1 01:58–02:05, Vid 3 08:40, Vid 4 00:55).
4. **Social-Activity-Feed:** Chronologische Liste absolvierter Trainingseinheiten von gefolgten Nutzern oder eigenen Einheiten (Vid 1 06:19, Vid 2 01:33, Vid 3 00:47, Vid 4 00:55):
   - Profilbild, Benutzername, Routinen-Name (z. B. „Push and Pull“, „After work cardio“).
   - Eckdaten: Dauer, bewegtes Gesamtgewicht („Volume“), Distanz, Durchschnitts-Puls via Apple Health (Vid 3 09:15), erzielte persönliche Rekorde („New Record“).
   - Detaillierte Übungs- und Satzliste inklusive Satzanzahl und Wiederholungen.
   - Optional angehängte Fotos/Spiegelfotos.
   - Interaktionsleiste: Gefällt-mir-Button (Herz/Daumen), Kommentarfeld („Add a comment...“) und Teilen-Funktion („Share“).

---

## Kernabläufe

### Ablauf „Training starten → Übung hinzufügen → Satz eintragen → Pause → Beenden → Zusammenfassung“

1. **Training starten:** In der Menüleiste den Reiter `Workout` wählen (oder zentralen `+`-Button drücken). Auf „+ Start Empty Workout“ / „Free Workout“ tippen (Vid 1 02:27, Vid 4 01:59, Vid 6 00:21) oder unter einer vorhandenen Routine auf „Start Routine“ tippen (Vid 1 04:40, Vid 2 09:46, Vid 4 03:04). Läuft im Hintergrund eine Sitzung, erscheint der Dialog „You have a workout in progress“ zur Wahl zwischen Fortsetzen und Neustart (Vid 1 04:41).
2. **Übung hinzufügen:** Auf die blaue Schaltfläche „+ Add Exercise“ tippen (Vid 1 02:44, Vid 4 02:00, Vid 6 00:23). Es öffnet sich die Suche mit Filtern nach Muskelgruppen („All Muscles“ / „Chest“ / „Biceps“) und Gerätetypen („All Equipment“ / „Barbell“ / „Dumbbell“) (Vid 1 02:46, Vid 2 04:19, Vid 3 06:54, Vid 4 02:03). Übungen anhaaken und gesammelt per Knopf (z. B. „Add 3 exercises“) übernehmen (Vid 1 03:15, Vid 6 00:39).
3. **Satz eintragen:** Unter jeder Übung befindet sich eine Tabelle mit den Spalten `SET`, `PREVIOUS`, `KG`/`LBS` und `REPS`. Werte manuell eingeben. 
   - *Neuere Fassung (Vid 5 01:51):* Eingabe über eine app-eigene Spezialtastatur mit `+`/`-`-Schaltflächen, Weiter-Pfeil und RPE-Farbskala (gefühlte Anstrengung 1–10).
   - *Zusatzwerkzeuge:* Aufruf des Scheibenrechners (`Plate Calculator`) direkt aus dem Gewichtsfeld (Vid 4 03:56, Vid 6 01:36) oder Nutzung des Aufwärm-Rechners (`Warm Up Calculator`) (Vid 6 01:43).
   - *Satztyp wählen:* Antippen der Satznummer erlaubt die Typisierung: Aufwärmsatz (`W`), Normaler Satz (`1`), Muskelversagen (`F` – rot markiert), Reduktionssatz (`D` / Drop Set) (Vid 1 03:48, Vid 3 07:15, Vid 6 01:31).
   - *Abhaken:* Tippen auf das graue Kästchen rechts färbt die Zeile grün und schließt den Satz ab (Vid 1 05:04, Vid 2 10:18, Vid 6 00:54). Neue Zeilen werden über „+ Add Set“ ergänzt (Vid 1 04:07, Vid 6 00:43).
4. **Pause (Rest Timer):** Startet nach dem Abhaken eines Satzes automatisch am unteren Bildschirmrand als Countdown (Vid 1 05:04, Vid 2 10:19, Vid 4 03:33, Vid 6 01:08). Zeigt den Rückwärtszähler sowie Knöpfe für `-15s` / `+15s` (bei Strong `-30s` / `+30s`) und `Skip` (Überspringen). Der Timer lässt sich bei Strong in die obere Statusleiste minimieren (Vid 6 01:18).
5. **Beenden:** Oben rechts auf „Finish“ oder unten auf „Finish Workout“ tippen (Vid 1 05:50, Vid 6 00:59). Bei sehr kurzer Dauer warnt Hevy vor unplausibler Zeit („Unusual Workout Duration“) (Vid 1 05:51). Strong fordert eine Bestätigung im Modal „Are you finished with this workout?“ (Vid 6 01:00). Beim Abbrechen („Discard Workout“) sichert ein Modal vor versehentlichem Löschen (Vid 2 12:33, Vid 4 02:41). Auf der Folgeseite „Save Workout“ können Gyms verortet, Fotos angehängt, Notizen erstellt und Sichtbarkeiten gewählt werden (Vid 1 06:09, Vid 5 03:22).
6. **Zusammenfassung:** Erfolgsmeldung („Nice work!“ / „Workout Complete“). Zeigt Gesamtdauer, Gesamtvolumen, absolvierte Sätze, Muskelgruppen-Aufteilung („Muscle Split“), Pulsverlauf, erzielte persönliche Rekorde („New Record“) sowie Kalendereinträge und Teilen-Optionen (Vid 1 06:12, Vid 2 11:56, Vid 3 02:40, Vid 4 05:20, Vid 6 01:03).

**Zahl der Praxistipps in den Videos zu diesem Ablauf:**
- Video 1: 6 Tipps
- Video 2: ca. 4 Tipps
- Video 3: ca. 3 Tipps
- Video 4: ca. 5 Tipps
- Video 5: ca. 4 Tipps
- Video 6: 4 Tipps

---

## Weitere Bildschirme

### Routinen
- Verwalter für Trainingspläne unter `Workout` → `My Routines` (Vid 1 04:36, Vid 2 02:31, Vid 4 01:57).
- Erstellen via `+ New Routine`: Titel vergeben, Übungen hinzufügen, Satzzahlen, Ziel-Wiederholungen („Reps“ oder „Rep Range“ 6–10) und individuellen Rest-Timer pro Übung festlegen (Vid 1 02:39–04:01, Vid 3 07:49).
- Übungs-Aktionen über `...`: Neu anordnen (`Reorder`), Ersetzen (`Replace`), zu Supersätzen verbinden (`Add To Superset`, farblich hervorgehoben) (Vid 1 03:31, Vid 3 08:23, Vid 5 00:58).
- *Neuere Features (Vid 5):* Verletzungs-Manager („Injuries“) markiert ungeeignete Übungen („May affect your injury“). Beim Ersetzen einer Übung wird gefragt, ob die Änderung dauerhaft (`Yes`) oder nur für das heutige Training (`No`) gilt (Vid 5 01:07). Zudem Import von Trainingsplänen aus ChatGPT via Plugin möglich („Save Program to Hevy“) (Vid 5 04:21).
- Erkunden-Funktion (`Explore` / `Programs`): Vorlagen sortiert nach Level, Ziel und Equipment (Vid 2 02:48).
- Gratis-Limit: max. 4 eigene Routinen (Vid 1 01:15, Vid 3 10:54).

### Übungs-Seite
- Katalog- und Detailansicht einzelner Übungen mit bis zu 4 Reitern (Vid 2 03:57, Vid 3 01:04, Vid 4 06:43, Vid 6 02:12):
  1. `Summary` (Zusammenfassung): Anatomische Grafik für Primär-/Sekundärmuskeln, Ausführungs-GIFs/Videos, Gewichtsdiagramme und persönliche Rekorde (`Heaviest Weight`, `Best 1RM`, `Best Set Volume`). Teilweise Kraftstufen-Vergleich (`Strength Level`) (Vid 3 01:04).
  2. `History` (Verlauf): Chronologische Liste aller bisher absolvierten Sätze dieser Übung.
  3. `How to` (Anleitung): Nummerierte Schritt-für-Schritt-Textanleitung zur Bewegungsausführung.
  4. `Leaderboard` / `Charts` (Bestenliste / Diagramme): Nutzer-Ranglisten oder erweiterte Fortschrittsgrafiken.
- *Eigenes Video:* Bei benutzerdefinierten Übungen (`Custom`) kann ein eigenes Video für die Kopfansicht hochgeladen werden (Vid 3 10:04).

### Verlauf / Statistik
- Dashboard-Zugang über das Profil oder eigenen Statistik-Reiter (Vid 1 02:13, Vid 4 04:27).
- Visualisierungen:
  - Wochentrainings-Balkendiagramme für `Duration` (Dauer), `Volume` (Volumen) und `Reps` (Wiederholungen) (Vid 1 02:13, Vid 2 07:32, Vid 4 01:20, Vid 6 00:13).
  - Netz-/Spinnendiagramm für die Muskelgruppen-Verteilung (`Muscle Split`) der letzten 30 Tage (Vid 2 07:51, Vid 4 04:27).
  - Körperdaten-Verlauf (`Measures`): Liniendiagramme für Gewicht und Körperfett (Vid 2 08:28, Vid 4 01:37).
  - Kalenderansicht (`Calendar`): Monatsansicht mit blauen Punkten an absolvierten Trainingstagen (Vid 1 06:12, Vid 4 01:49).
  - Direktvergleich (`Comparison`): Vergleich zweier Nutzer bezüglich 1RM und Volumen (Vid 4 05:58).
  - Dashboard-Pinning (Strong, Vid 6 02:46): Beliebige Verlaufsdiagramme lassen sich per Pinnnadel-Icon fest auf dem Statistik-Dashboard verankern.
- Gratis-Limit: Verlaufs-Historie auf 3 Monate begrenzt (`Last 3 months`) (Vid 1 01:18, Vid 3 11:13).

### Profil
- Kopfbereich: Avatar, Name, Benutzername, Bio, Web-Link, Statusleiste zum Vollständigkeitsgrad des Profils (z. B. 80 % in Vid 1 02:13), Kennzahlen für Workouts, Followers und Following (Vid 1 02:13, Vid 2 07:32, Vid 3 00:42, Vid 4 01:20).
- Haupt-Kacheln: Direktzugriffe auf `Statistics`, `Exercises`, `Measures` und `Calendar`.
- Darunter: Chronologischer Aktivitäts-Feed aller eigenen vergangenen Trainings.
- Einstellungen (Zahnrad-Symbol):
  - *Workout Settings:* Töne (Timer Sound, Check Volume), Scheibenrechner (`Plate Calculator`), `RPE Tracking`, `Smart Superset Scrolling`, Display anlassen (`Keep Awake During Workout`) (Vid 3 04:16–06:14).
  - *Privatsphäre & Einheiten:* `Private Profile`, Standard-Sichtbarkeit, Einheiten (`kg`/`lbs`, `cm`/`in`, `km`/`mi`), Design (`Dark`, `Light`, `OS Setting`) (Vid 3 03:36–03:41).
  - *Integrationen:* Strava, Apple Health, ChatGPT (Vid 3 03:55, Vid 5 04:16).

---

## Einstieg und Bezahlseite

### Erstmaliger Einstieg (Onboarding)
Beim ersten App-Start wird ein Anmeldebildschirm („Sign up to get started 🏋️“) mit den Optionen „Sign up with Google“ und „Sign up with Email“ angezeigt (Vid 1 00:27). Es folgen erklärende Grafiken („Measure progress“) mit Beispiels-Liniendiagrammen (Vid 1 01:38).

### Bezahlseite und Abonnements (Hevy Pro)
Der Aufruf der Bezahlseite erfolgt über Banner auf dem Profil („HEVY pro - Unlock“, Vid 2 08:43), Aktionsbanner im Feed („50% OFF Summer Sale!“, Vid 3 00:47) oder die App-Einstellungen unter `Manage Subscription` (Vid 5 04:16).

**Preise und Abrechnungsmodelle laut Bildschirmdarstellung:**

* **US-Dollar-Fassung (Video 1, 01:10–01:20):**
  - `PRO MONTHLY`: **$4.99** / Monat (monatliche Abrechnung).
  - `PRO YEARLY`: **$38.99** / Jahr (jährliche Abrechnung, hervorgehoben mit „SAVE 33%“).
  - `PRO LIFETIME`: **$119.99** (Einmalzahlung für lebenslangen Zugriff).

* **Yen-Fassung / Rabatt-Aktion (Video 3, 10:48):**
  - `PRO Monthly`: **¥300** / Monat (monatliche Abrechnung).
  - `PRO Yearly`: **¥1.300** im 1. Jahr (jährliche Abrechnung, „SAVE 50%“; Folgejahre: ¥2.600 / Jahr).
  - `PRO Lifetime`: **¥11.800** (Einmalzahlung).

*Hinweis zu den übrigen Videos:* In Video 2 (08:43), Video 4 (00:09, 07:24), Video 5 (05:11) und Video 6 wird die Bezahlseite nicht mit Preisen eingeblendet. Video 5 betont mündlich, dass bis auf den regelbasierten „Trainer“ alle neuen Features im kostenlosen Tarif enthalten sind.

**Einschränkungen der Gratis-Version („Free Plan“):**
- Maximal **4 Routinen** speicherbar (Vid 1 01:15, Vid 3 10:54).
- Verlaufshistorie auf **3 Monate** beschränkt (Vid 1 01:18, Vid 3 11:13).
- Maximal **7 eigene Übungen** anlegbar (Vid 3 10:46).

---

## Stärken und Beschwerden laut Videos

### Stärken (Muster)
1. **Gym-optimierte Spezialtastatur:** Integrierte `+`/`-`-Knöpfe, direkte RPE-Skala und Weiter-Taste verhindern lästige Kontextwechsel beim Tippen (Vid 5 01:51).
2. **Flexible Pausen-Timer:** Automatischer Start beim Abhaken eines Satzes mit Schnell-Schaltflächen (`+15s`/`-15s`) sowie Minimierbarkeit in die Statusleiste (Vid 1 05:04, Vid 6 01:18).
3. **Dreistufiges Notizsystem:** Klare Trennung zwischen angepinnten Übungs-Notizen (Geräteeinstellungen), Routinen-Notizen und einmaligen Trainings-Notizen (Vid 5 02:30).
4. **Integre Zusatzrechner:** Direkt aus den Gewichtsfeldern erreichbare Scheibenrechner (`Plate Calculator`) und Aufwärmrechner (`Warm Up Calculator`) (Vid 4 03:56, Vid 6 01:36, 01:43).
5. **Visuelle Feedback-Grafiken:** Spinnendiagramme zur Muskelverteilung und farbige Rekord-Overlays („New Record“) direkt nach dem Satz-Abhaken (Vid 2 11:56, Vid 4 04:27).
6. **Eigene Videos bei Custom-Übungen:** Upload-Möglichkeit für Videos bei selbst erstellten Übungen (Vid 3 10:04).
7. **Eigenständige Smartwatch-Steuerung:** Apple Watch-App erlaubt Satz-Logging und Gewichts-/Wiederholungsanpassungen per Drehregler ohne Smartphone (Vid 2 10:01).

### Beschwerden / Schwächen
1. **Kurzhantel-Gewichtsverwirrung:** Hevy erwartet bei Kurzhantel-Übungen die Summe beider Hanteln (z. B. 50 lbs statt 25 lbs pro Hand). Nutzer, die nur das Einzelgewicht eintragen, verfälschen unbewusst ihre Volumen-Statistik (Vid 4 04:30).
2. **Versteckte RPE-Funktion:** RPE-Tracking ist ab Werk in den Einstellungen deaktiviert und muss vom Nutzer erst manuell gesucht und eingeschaltet werden (Vid 3 03:13).
3. **Irrelevante Vergleichsfunktionen:** Das Feature „Strength Level“ (Vergleich eigener Leistungen mit Alters-/Gewichtsklassen) wird als praxisfremd für Bodybuilder bewertet (Vid 3 01:04).
4. **Frühzeitiger Timer-Start bei Supersätzen:** Der Pausentimer startet teilweise direkt nach der ersten Übung eines Superset-Paares, anstatt das Ende der gesamten Kombination abzuwarten (Vid 3 08:23).
5. **Manuelle Watch-Synchronisation nötig:** Fehlende automatische Hintergrund-Synchro erfordert teilweise einen manuellen „Sync Routines“-Button auf der Smartwatch (Vid 2 08:43).

---

## Empfehlungen für unsere App

1. **Eigene Zahlentastatur für schnelle Eingaben:** Entwicklung eines Custom-Numpads mit großen `+`/`-`-Schaltflächen für Gewicht und Wiederholungen sowie direkten Umschaltern für Satztypen und RPE.
2. **Minimierbarer, intelligenter Rest-Timer:** Pausenzeiten automatisch beim Satz-Abhaken aktivieren. Der Timer muss sich als schmale Statusleiste am Rand ablegen lassen, um weitere Eingaben nicht zu blockieren, und Schnellknöpfe (`+15s`, `-15s`, `Skip`) bieten.
3. **Eindeutiges Gewichts-Labeling bei Kurzhanteln:** Klare Beschriftung der Eingabefelder (z. B. umschaltbar zwischen „Gewicht pro Hand“ und „Gesamtgewicht“), um Fehleingaben in der Volumenberechnung auszuschließen.
4. **Direkt integrierter Hantelscheiben-Rechner:** Ein Icon in der Gewichts-Satzzeile soll per Tap ein visuelles Pop-up öffnen, das exakt anzeigt, welche Scheiben auf die Stange geladen werden müssen.
5. **Dreistufiges Notiz-Konzept:** Trennung von dauerhaften Geräte-Hinweisen (z. B. „Sitzhöhe 4“), routinenspezifischen Ausführungstipps und einmaligen Tagebucheinträgen für die aktuelle Einheit.
6. **Absicherung gegen Datenverlust:** Ein Bestätigungs-Dialog vor dem Verwerfen („Discard Workout“) oder beim vorzeitigen Beenden einer Einheit schützt vor unbedachten Wischgesten im Fitnessstudio.
7. **Pinnbare Dashboard-Widgets:** Nutzern die Möglichkeit geben, bevorzugte Diagramme (z. B. 1RM-Fortschritt einer Hauptübung oder Muskelgruppen-Verteilung) per Stecknadel auf ihr persönliches Statistik-Dashboard zu pinnen.
8. **Transparente Satztyp-Klassifizierung:** Standardisiertes Umschalten zwischen Aufwärmsätzen (`W`), normalen Sätzen, Versagenssätzen (`F`) und Reduktionssätzen (`D`) mit farblicher Hervorhebung in den Tabellenzeilen.

---

## Lücken (was kein Video zeigt)

Keines der ausgewerteten Videos zeigt die folgenden Aspekte oder Funktionsbereiche:
- **Vollständiger Registrierungsprozess:** Der Ablauf von der Ersteingabe der Nutzerdaten bis zum Erstellen des allerersten Trainings wird in keinem Video Schritt für Schritt durchgegangen (es sind nur die Anmelde-Schaltflächen in Vid 1 00:27 zu sehen).
- **Offline-Funktionalität:** Verhalten der Apps und Synchronisation von Trainingsdaten bei fehlender Mobilfunk- oder WLAN-Verbindung im Kellerstudio.
- **Export- und Import-Prozesse in der Praxis:** Die Menüpunkte für Datenexport/Import (z. B. CSV, JSON) werden zwar in den Einstellungen aufgelistet (Vid 5 04:16), deren konkrete Durchführung oder Dateiformate werden jedoch nicht vorgeführt.
- **Vollständiger Bezahlvorgang:** Die Interaktion mit den Store-Bezahlsystemen (Apple In-App-Kauf / Google Play Billing) wird vor dem Klick auf den finalen Kauf-Button abgebrochen.
- **Detaillierte Rechte- und Benachrichtigungsverwaltung:** Die genaue Konfiguration von System-Benachrichtigungen, Push-Mitteilungen oder feingliedrigen Datenschutz-Einstellungen für soziale Interaktionen.
- **Web-App-Interface:** Es wird ausschließlich das Verhalten auf mobilen Endgeräten (iOS, Android, Apple Watch) gezeigt; eine Desktop- oder Browser-Version der Anwendungen wird in keinem Video vorgeführt.

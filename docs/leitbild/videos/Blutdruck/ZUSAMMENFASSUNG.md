# Leitbild aus Videos: Blutdruck

Grundlage: 21 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:14 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

## Kurzurteil

Die analysierten Videoaufzeichnungen zeigen mobile Anwendungen (primär *SmartBP* sowie Vergleichsprodukte wie *Qardio*), die eine hochgradig automatisierte Erfassung, Strukturierung und Analyse von Blutdruckdaten sowie kardiovaskulären Zusatzparametern ermöglichen. Der funktionale Schwerpunkt liegt auf der nahtlosen Integration von Bluetooth-Schnittstellen zu zertifizierten Messgeräten, der datenschutzkonformen Interaktion mit Apple Health (inklusive Siri-Sprachsteuerung) und dem Export detaillierter, mehrseitiger PDF-Verlaufsberichte für das ärztliche Fachpersonal. Während die Benutzeroberflächen durch direkte Eingabemasken und automatische Zusatzberechnungen wie den Pulsdruck (PP) überzeugen, offenbaren vereinzelte Mitbewerber-Apps erhebliche Mängel in Form von medizinisch fehlerhaften Warnschwellen und unzuverlässigen, kamerabasierten Messfunktionen.

---

## Menüleiste

Die Navigationsstruktur unterscheidet sich je nach App-Fassung, Betriebssystem und Entwicklungsstand. Für das im Fokus stehende Produkt *SmartBP* ergibt sich folgende Struktur der Standardreiter am unteren Bildschirmrand:

| Position | Name original | Deutsch (Sinnübersetzung) | Inhalt / Funktion | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `Home` (bzw. `Input` / `Record`) | Startseite / Erfassung | Eingabeblöcke für SYS, DIA, Puls und Gewicht; Schnellzugriff auf Erinnerungen; Zusammenfassungs-Tabelle. | Video 1 [00:00], Video 6 [00:00], Video 9 [00:19], Video 19 [00:00] |
| 2 | `Insights` (bzw. `Report` / `Stats`) | Erkenntnisse / Analysen | Verlaufsdiagramme, Häufigkeitsverteilungen und fortgeschrittene statistische Vergleiche. | Video 1 [01:14], Video 6 [00:11], Video 9 [00:19], Video 8 [00:06], Video 19 [00:00] |
| 3 | `History` (bzw. `Add` / `Track` / `Chart`) | Verlauf (bzw. Hinzufügen / Diagramme) | Chronologische Liste aller Messungen; getrennt nach Einzelwerten, Tageszeit-Zusammenfassungen und EKG-Kurven. | Video 1 [00:47], Video 2 [12:46], Video 3 [00:00], Video 6 [00:20], Video 8 [00:06], Video 9 [00:19] |
| 4 | *Variiert stark* (siehe Widersprüche) | Medikamente / Profil / EKG / Artikel | Verwaltung der Arzneieinnahme, Profilauswahl, gesundheitliche Fachartikel oder detaillierte EKG-Listen. | Video 1 [01:26], Video 6 [00:00], Video 9 [00:19], Video 17 [00:00], Video 19 [00:00] |
| 5 | `More` (bzw. `Settings`) | Mehr / Einstellungen | Technische Systemkonfiguration, Bluetooth-Messgerätekoppelung, Cloud-Anbindung, Daten-Import/Export. | Video 1 [00:37], Video 3 [00:00], Video 6 [00:00], Video 9 [00:19] |

### Widersprüche und Abweichungen der Menüleiste zwischen den Videos:
*   **Reiter-Benennungen (SmartBP):** In älteren App-Versionen (z. B. Video 3, Datenstand 2018–2022) heißen die Reiter noch `Record`, `History`, `Chart`, `Stats` und `Settings` [00:00]. In neueren Versionen ab 2023/2024 (Video 1, 6, 9) etablierte sich die Aufteilung in `Home`, `Insights`, `History` und `More`.
*   **Zentrale Aktionsschaltfläche:** Android-Fassungen (Video 2 [12:46]) sowie ältere iPad-Stände (Video 10 [00:23]) verzichten auf den Verlaufstyp an Position 3 und platzieren stattdessen ein auffälliges, türkises Plus-Symbol (`+` / `Add`) als zentralen Einstiegspunkt in der Menüleiste.
*   **Der vierte Reiter (SmartBP):** Die Belegung der vierten Position variiert extrem zwischen den Versionen:
    *   In Video 1 [01:26] und Video 2 [14:37] lautet der Reiter `Meds` (Medikamenten-Tracking).
    *   In Video 6 [00:00] lautet er `Primary` (Profilverwaltung).
    *   In Video 9 (neuere iOS 18 Version 9.1.7) lautet er `Pranam` (Krone-Symbol / Premium-Gesundheitsinhalte) [00:19].
    *   In Video 17 [00:00] lautet er `Articles` (Informationsartikel).
    *   In Video 19 [00:00] lautet er `Analysis` (grafische Herzfrequenzanalyse).
    *   *Abwägung:* Für das aktuelle Leitbild gilt die neueste App-Version (Video 9), bei welcher der vierte Reiter durch das meditative Premium-Angebot `Pranam` ersetzt wurde.
*   **Gegenentwurf Qardio:** Die App *Qardio* (Video 14) verwendet eine reduzierte 3-Reiter-Leiste am unteren Rand: `MEASUREMENT` (Messung), `HISTORY` (Verlauf), `REMINDERS` (Erinnerungen) [00:20]. Im Android-Bereich (Video 16) weicht dies völlig ab und nutzt ein seitliches Ausklappmenü (Navigation Drawer) mit 9 Menüpunkten [02:10].

---

## Startseite

Am Beispiel der bewährten *SmartBP*-Struktur (Video 1, 6, 9, 17) baut sich der Hauptbildschirm (`Home` / `Input`) von oben nach unten wie folgt auf:

1.  **Kopfzeile:** Aktueller Datums- und Uhrzeitstempel des letzten erfassten Eintrags (z. B. „01 Nov 24, 10:28 am“) mit einem Dropdown-Pfeil zur manuellen Zeitanpassung.
2.  **Messwerte-Eingabeblöcke:** Vier große, quadratische Kacheln zur direkten Erfassung/Anzeige der Vitalparameter:
    *   `SYS mmHg` (Systole) – Standardwert/Voreinstellung: `120` (Video 2 [09:46]).
    *   `DIA mmHg` (Diastole) – Standardwert/Voreinstellung: `80` (Video 2 [09:46]).
    *   `Pulse BPM` (Herzfrequenz) – Standardwert/Voreinstellung: `72` (Video 2 [09:46]).
    *   `Weight kgs` bzw. `lbs` (Körpergewicht) – Standardwert: `70.0 kg` / `160.0 lbs` (Video 2 [09:46], Video 17 [00:04]).
3.  **Indikatoren für hämodynamische Zusatzdaten:** Direkt unter den Eingabeblöcken befinden sich kleinzeilige Berechnungen:
    *   `PP` (Pulse Pressure / Pulsdruck in mmHg).
    *   `MAP` (Mean Arterial Pressure / Mittlerer arterieller Druck in mmHg).
    *   `BMI` (Body-Mass-Index, wird teilweise aufgeführt, Video 10 [00:32]).
4.  **Aktions- und Statusknöpfe:** Zwei nebeneinander liegende, abgerundete Schaltflächen:
    *   `Reminders` (Erinnerungen) mit Glocken-/Wecker-Symbol.
    *   `Notifications` (Mitteilungen) mit roter Badge-Ziffer für ungelesene Nachrichten.
5.  **Sektion „Summary“ (Statistische Kurz-Zusammenfassung):**
    *   Ein Dropdown-Filter zur Festlegung des Analysezeitraums (standardmäßig vorbelegt mit „Past 2 Weeks“ / Letzte 2 Wochen).
    *   Eine kompakte Tabelle mit Zeilen für `SYS` und `DIA` sowie Spalten für `Avg` (Durchschnitt), `Low` (Tiefstwert), `High` (Höchstwert) und `StdDev` (Standardabweichung).
6.  **Aktionskarten („Do More With SmartBP“):** Grafisch hervorgehobene Verweise wie „Connect your BP Monitor“ (Blutdruckmessgerät verbinden), „Track your BP regularly“ oder „Manage your meds“ (Video 1 [01:23]).
7.  **Zusatzbereiche (je nach Version):**
    *   Anzeige der anstehenden Medikamenteneinnahme („Next medication“) mit der Schnelloption „Mark all as taken“ (Video 1 [01:55]).
    *   Vorschau der letzten drei Messprotokolle („Past 3 Records“) direkt als scrollbare Karten am Fußende der Seite (Video 19 [00:00]).

---

## Kernabläufe

### 1. Ablauf „Wert manuell eintragen“ (SmartBP)
Dieser Ablauf beschreibt die direkte Tastatureingabe auf dem Startbildschirm:
1. Auf das Feld `SYS` tippen. Der Ziffernblock öffnet sich automatisch (Video 6 [00:01]) – **1 Tipp**.
2. Systolischen Wert (dreistellig, z. B. 1, 2, 0) über die Tastatur eingeben – **3 Tipps**.
3. Auf das Feld `DIA` tippen (Video 6 [00:02]) – **1 Tipp**.
4. Diastolischen Wert (zweistellig, z. B. 8, 0) eingeben – **2 Tipps**.
5. Auf das Feld `Pulse` tippen (Video 6 [00:03]) – **1 Tipp**.
6. Pulsfrequenz (z. B. 7, 2) eingeben – **2 Tipps**.
7. Auf das Feld `Weight` tippen und das Gewicht per Scrollrad anpassen (Video 6 [00:04]) – **1 Tipp** + **1 Wischgeste**.
8. Auf dem Bildschirm nach unten wischen, um die Sektion „Notes“ (Details) zu öffnen – **1 Wischgeste**.
9. Auf das Dropdown-Feld `Tags` tippen, ein passendes, zeitbasiertes Schlagwort (z. B. „Before Lunch“ unter „TIME BASED“) auswählen und mit „Done“ bestätigen (Video 6 [00:06]) – **2 Tipps**.
10. Auf die optionalen Dropdown-Menüs für `Measurement Site` (Messort, z. B. „Left Arm“) und `Measurement Location` (Körperhaltung, z. B. „Seated“) tippen und die Werte festlegen (Video 2 [10:49]) – **4 Tipps**.
11. Auf den großen, farbig hinterlegten Button `Save` (Speichern) tippen (Video 6 [00:09]) – **1 Tipp**.
*   **Gesamtzahl der Interaktionen:** Ca. 17 Tipps/Wischgesten bei vollständiger Detailerfassung (Video 2 [12:20]), reduziert auf ca. 7 bis 8 Tipps bei reiner Werte- und Schnell-Tag-Eingabe (Video 6 [00:10]).
*   **Erfolgsbestätigung:** System-Overlay „A new Blood Pressure Data has been saved to History“ erscheint (Video 1 [00:35]).

### 2. Ablauf „Werte erfassen via Bluetooth-Kopplung“ (SmartBP / Qardio)
1. In den App-Einstellungen unter `BP Monitor` den Schalter `BP Monitor Auto Connect` aktivieren – **1 Tipp** (Video 17 [00:00]).
2. Den System-Bluetooth-Zugriff im iOS/Android-Pop-up mit „OK“ bestätigen – **1 Tipp** (Video 17 [00:01]).
3. Am physischen Blutdruckmessgerät (z. B. *Transtek* oder *Microlife*) die „START“-Taste drücken – **1 physischer Knopfdruck** (Video 17 [00:06], Video 18 [00:48]).
4. Die Manschette führt die Messung durch. Die App zeigt das automatische Verbindungsfenster „BP Monitor Connected“ (Video 17 [00:09]).
5. Nach Beendigung des Messvorgangs werden die Daten automatisch an das Smartphone übertragen. Die App zeigt kurz eine Lade-Animation („Loading...“) und trägt die Werte direkt ohne weiteres Zutun („Zero-Tap“) in die Maske und den Verlauf ein (Video 17 [00:14]).
*   **Gesamtzahl der Interaktionen:** 2 Bildschirm-Tipps in der App, 1 physischer Knopfdruck am Gerät.

### 3. Ablauf „Eintrag per Sprachbefehl über Siri“ (SmartBP unter iOS 18)
1. Siri per Sprachbefehl aktivieren: „Hey Siri, log my blood pressure for today“ – **0 Tipps** (Video 9 [00:36]).
2. Auf die System-Rückfrage „OK, what's your Blood Pressure?“ die Werte laut einsprechen: „Systolic is 120, Diastolic is 80“ – **0 Tipps** (Video 9 [00:40]).
3. Siri blendet eine grüne Bestätigungskarte ein: „Logged“ (Video 9 [00:44]).
4. Den Pulswert nachreichen: „Log my heart rate of 60“ einsprechen – **0 Tipps** (Video 9 [00:45]).
5. Siri speichert die Daten in Apple Health, welche automatisch im Hintergrund mit der SmartBP-Datenbank abgeglichen werden (Video 9 [01:16]).
6. Auf das App-Icon auf dem Home-Bildschirm tippen, um die Daten im Verlauf zu prüfen – **1 Tipp** (Video 9 [00:53]).
*   **Gesamtzahl der Interaktionen:** 0 Klicks für den Erfassungsprozess, 1 optionaler Kontrollklick.

---

## Weitere Bildschirme

### Verlauf / Liste
Unter dem Reiter `History` befindet sich das zentrale Archiv der Daten, gegliedert in drei obere Unter-Reiter (Video 1 [00:47], Video 6 [00:20]):
*   **„All“ (Einzelprotokolle):** Chronologisch absteigend sortierte Datenkarten. Jede Karte enthält:
    *   Werte-Block mit farbig hinterlegtem Feld (z. B. roter Kasten für erhöhte Werte wie `180-80 mmHg` oder grüner Kasten für Normalwerte).
    *   Zusatzdaten für Puls (`BPM`) und Gewicht (`Weight`).
    *   Zeitstempel (z. B. „Thu, 22 Aug 2024 at 04:27 PM“).
    *   Farbigen Indikatorpunkt mit dem Statustext der Risikokategorie (z. B. „Stage 1“).
    *   Kopfleisten-Buttons für Cloud-Speicherung, Apple-Health-Synchronisation und Export.
    *   Fußzeilen-Buttons für Sortierung (`Sort`), Filterung (`Filter`) und Suche.
*   **„Summary“ (Zusammenfassungen):** Eine nach Datum gruppierte Übersicht, die Messwerte gezielt nach Tageszeiten („AM“ / Vormittag und „PM“ / Nachmittag) strukturiert und entsprechende Mittelwerte ausgibt (Video 6 [00:21]).
*   **„ECG“ (EKG-Protokolle):** Liste von EKG-Aufzeichnungen, die neben dem Datum und der durchschnittlichen Herzfrequenz eine Mini-Wellenform der EKG-Linie sowie Statusmeldungen (z. B. „Sinus Rhythm, 73 BPM Average“) abbildet (Video 6 [00:26], Video 19 [01:02]).

### Diagramme und Zeiträume
Die grafischen Auswertungen befinden sich unter dem Reiter `Insights` (bzw. `Stats` in älteren Versionen) und teilen sich in drei Ansichten (Video 1 [01:14], Video 6 [00:11]):
*   **„Graph“ (Zeitverlauf):** Zwei oder drei übereinander angeordnete Liniendiagramme. Das obere zeigt die Verläufe von Systole und Diastole (rote bzw. blau-grüne Kurven), das mittlere die Pulsfrequenz (rosa Kurve) und das untere den Gewichtsverlauf (Video 2 [13:30], Video 20 [00:09]).
*   **„Stats“ (Häufigkeitsverteilung):** Vertikale Säulendiagramme zur prozentualen Verteilung der Messwerte auf definierte Blutdruckbereiche (z. B. „Systolic Analysis“, „Diastolic Analysis“), die visualisieren, wie viel Prozent der Messungen in den jeweiligen Risikobereich fallen (Video 1 [01:17], Video 10 [00:34]).
*   **„Analysis“ (Fortgeschrittene Analyse):** Bietet komplexe Werkzeuge wie:
    *   `Correlation`: Ein mathematisches Streudiagramm (Scatterplot) zur Berechnung des Pearson-Korrelationskoeffizienten zwischen Systole und Diastole (Video 6 [00:17]).
    *   `Compare A&B`: Ein Filter-Vergleichstool, mit dem zwei Datenreihen gegenübergestellt werden können (z. B. Werte während einer „DASH-Diät“ vs. „Alle Daten“), um Verhaltensänderungen zu bewerten (Video 6 [00:12], Video 10 [00:37]).
*   **Zeiträume:** Direkt über oder unter den Grafiken befinden sich Schnellauswahl-Tasten für die Intervalle `1D` (1 Tag), `1W` (1 Woche), `2W` (2 Wochen), `1M` (1 Monat), `3M` (3 Monate), `1Y` (1 Jahr), `All` (Gesamtverlauf) sowie `Custom` für frei definierbare Datumsbereiche (Video 2 [13:24], Video 10 [00:34]).

### Farbige Einteilung

#### SmartBP-Klassifizierung (Video 1 [00:52], Video 6 [00:20], Video 10 [00:34]):
Die Grenzwerte werden ohne explizite namentliche Nennung einer medizinischen Richtlinie (wie AHA oder ESH) in fünf Bereiche eingeteilt:
*   **Grün:** Normalwerte (z. B. `0–119 mmHg` Systole / `80–119 mmHg` Diastole).
*   **Gelb / Hellorange:** „Stage 1“ (Stufe 1, z. B. `120–139 mmHg` Systole).
*   **Orange / Rot:** „Stage 2“ (Stufe 2, z. B. `140–159 mmHg` Systole).
*   **Dunkelrot:** Stark erhöhte Werte (z. B. `160–500 mmHg` Systole bzw. `>=180 mmHg`).

#### Qardio-Klassifizierung (Citiert explizit die WHO-Richtlinie, Video 11 [00:40], Video 14 [02:26]):
Verwendet eine 6-stufige Farbskala:
*   `Optimal` (Dunkelgrün)
*   `Normal` (Grün)
*   `High-Normal` (Hellgrün/Gelb)
*   `Grade 1 Hypertension` (Gelb)
*   `Grade 2 Hypertension` (Orange)
*   `Grade 3 Hypertension` (Rot)

#### Systemfehler bei Fremdanbietern (Video 21 [00:16]):
Die App *Smart; blood pressure app* („BP Tracker“) deklariert einen normalen Wert von `130/80 mmHg` fälschlicherweise als rote, akut gefährliche „Hypertensive Crisis“ (Hypertonie-Krise).

### Bericht / PDF für den Arzt
Die PDF-Berichterstellung wird über ein Drucker-Icon in den Grafiken oder den Button „Share PDF Report“ im Verlauf initiiert (Video 1 [00:52], Video 2 [13:50]). Der exportierte Report ist mehrseitig und enthält folgende Datenstrukturen (Video 1 [00:56], Video 2 [14:02], Video 10 [00:57], Video 19 [01:15]):
*   **My Personal Information (Patienten-Stammdaten):** Name, Alter, Geschlecht, Körpergröße, Gewicht, berechneter BMI und Raucherstatus.
*   **Statistischer Kopfbereich:** Definition des Auswertungszeitraums („Date Range“), Anzahl der Messungen und berechnete Blutdruck-Durchschnittswerte.
*   **Visuelle Analysen:** Integrierte Liniendiagramme des zeitlichen Verlaufs, Balkendiagramme der Risikoverteilung sowie aufgezeichnete EKG-Wellenformen.
*   **Tabellarische Rohdatenauflistung:** Spaltenweise Sortierung nach Datum, Uhrzeit, `SYS (mmHg)`, `DIA (mmHg)`, `Pulse (bpm)`, `Weight` sowie der farblich markierten Risikokategorie.
*   **Dateiformate:** Beim Teilen über das E-Mail-System werden standardmäßig zwei separate Dokumente namens `SmartBP.pdf` und `ECG-Data.pdf` erzeugt (Video 10 [00:53]).

### Erinnerungen
Die Konfiguration der Erinnerungsfunktionen erfolgt über ein dezidiertes Menü mit folgendem Umfang:
*   **Aktivierungsschalter (Toggles):** Getrennte Aktivierungsschalter für Erinnerungen zu „Blood Pressure“ (Blutdruck), „Medicine“ (Medikamente), „Weight“ (Gewicht), „ECG“ (EKG) und „Share Report“ (Bericht teilen) (Video 3 [01:07], Video 19 [01:32]).
*   **Medikamenten-Planung („Meds“, Video 1 [01:26]):** Eingabe des Arzneimittelnamens (z. B. „Lisinopril“), der Dosierung (z. B. „5 mg“), Zuweisung eines Pillen-Symbols und Erstellung eines detaillierten Zeitplans (Startdatum, feste Uhrzeit, Wochentage).
*   **Wearable-Integration (Video 15 [00:16]):** Auf der Apple Watch werden Erinnerungen als Push-Mitteilung inklusive einer wöchentlichen Erfolgsserie („weekly streak“) dargestellt, bei der durchgeführte Messungen im Kalender grün abgehakt und direkt über eine „Start“-Schaltfläche in der Nachricht ausgelöst werden können.

### Apple Health
Die Verknüpfung mit der iOS-Systemdatenbank erfolgt über den Reiter `History` -> Button `Health` (Video 1 [00:47], Video 9 [00:20]).
*   **Lese- und Schreibberechtigungen (iOS-Dialog, Video 9 [00:21]):**
    *   *Schreibrechte (Daten in Health speichern):* Diastolischer Blutdruck, Herzfrequenz, Systolischer Blutdruck, Gewicht.
    *   *Leserechte (Daten aus Health importieren):* Elektrokardiogramme (EKG) sowie Begleitsymptome (z. B. Brustenge/Schmerz, Schwindel, Ohnmacht, Müdigkeit, Herzrasen, Atemnot).
*   **Automatischer Abgleich:** Nach erteilter Freigabe synchronisiert die App Daten im Hintergrund. Bei Sprachbefehlen über Siri schreibt iOS die Werte in die Health-App, von wo aus *SmartBP* sie beim Start ausliest (Video 9 [01:16]).

### Profil / Einstellungen
*   **Onboarding-Fragebogen (Video 2 [03:12]):** Beim ersten App-Start erfasst ein Einrichtungs-Assistent Vitalparameter und Gewohnheiten: Schlafverhalten („How many hours do you usually sleep?“), Ernährungsgewohnheiten („diet“), sportliche Aktivitäten („exercise“), bestehende Vorerkrankungen („medical conditions“), Größe und Gewicht.
*   **Registrierungsmaske (Video 2 [03:52], Video 19 [01:45]):** Erstellung eines Cloud-Kontos mit Vorname, Nachname, E-Mail-Adresse und Passwort (Richtlinie: mind. 8 Zeichen, Groß-/Kleinschreibung, Ziffern). Verifizierung über einen E-Mail-Code.
*   **Multi-User-Support (Mehrbenutzerverwaltung, Video 3 [01:25], Video 8 [00:11]):** Ermöglicht das Anlegen und Verwalten mehrerer unabhängiger Profile (z. B. „Brian“, „Amy“, „John“) auf einem Gerät, umschaltbar über ein Dropdown-Menü im Kopfbereich des Erfassungsbildschirms.
*   **Einstellungsliste „More“ (Video 17 [00:00]):** Enthält Funktionsschalter für: *Blood Glucose Tracker*, *BP Monitor Auto Connect*, *Tag Manager*, *Remember Tags*, *Widgets*, *Limit Values*, *Biometric Passcode*, *Apple HealthKit Auto-Sync*, *Weight Monitoring* und *Dark Mode*.
*   **Hardware-Spezifische Einstellungen (Qardio, Video 14 [00:33]):** Schieberegler für automatische Mehrfachmessungen („Number of measurements“: 1 bis 3 aufeinanderfolgende Messungen mit definierter Pause zur Errechnung eines präzisen Mittelwerts) sowie die Option, während des Messvorgangs eine beruhigende Foto-Diashow einzublenden.

---

## Einstieg und Bezahlseite

Die getesteten Applikationen bieten unterschiedliche Monetarisierungsmodelle. Die Preisgestaltung und Leistungsklassen teilen sich wie folgt auf:

### 1. SmartBP (Video 1 [02:14], Video 2 [04:47])
Die Paywall („Unlock unlimited access“) kann über ein „X“-Symbol geschlossen werden, um die werbefinanzierte Gratis-Version mit Basis-Eintragsfunktionen zu nutzen.
*   **Gratis-Leistungsumfang (Free):** Einfache Auswertungen limitiert auf maximal 30 Tage; reiner Rohdatenexport per E-Mail (keine grafischen PDF-Berichte); Beschränkung auf ein einziges Profil; Einblendung von Werbung; keine Apple-Watch-Kopplung; kein geräteübergreifender Cloud-Sync.
*   **Premium-Modelle:**
    *   `Annual` (Jährliches Abonnement): **$39.99 / Jahr** (entspricht laut Anzeige $0.77 / Woche).
    *   `Lifetime` (Lebenslanger Einmalkauf): **$89.99** (einmalig).
*   **Premium-Leistungsumfang:** Unbegrenzte Verlaufsanalysen (>30 Tage); Erstellung, Druck und Export mehrseitiger PDF-Berichte; unbegrenzte Profile unter einem Account; vollständige Werbefreiheit; Apple Watch-Anbindung und automatischer Cloud-Sync zwischen mehreren Geräten.

### 2. Welltory Pro (Mitbewerber, Video 5 [02:18])
*   `Annual` (Jährlich): **$99.00 / Jahr** (entspricht $8.25 / Monat).
*   `Lifetime` (Lebenslang): **$399.00** (einmalig).
*   *Einschränkung:* Der automatische Import von Blutdruckgeräten ist komplett für Gratis-Nutzer gesperrt.

### 3. Bloodpressure Health Monitor (Mitbewerber, Video 21 [00:47])
*   `Testzeitraum`: 3 Tage kostenloser Testlauf.
*   `Monthly` (Monatliches Abonnement): **₹ 869 / Monat** (Indische Rupien).
*   `Lifetime` (Einmalkauf): **₹ 2,499** (einmalig).

### 4. Blood Pressure Tracker (Mitbewerber, Video 11 [02:10])
*   In-App-Käufe im Google Play Store gelistet von **₹ 110.00 bis ₹ 1,150.00** pro Artikel. Der E-Mail-Datenexport an den Arzt ist hier ausschließlich zahlenden Premium-Nutzern vorbehalten.

---

## Stärken und Beschwerden laut Videos

### Stärken
*   **Ergonomischer Direktzugriff (SmartBP):** Die Platzierung der primären Eingabefelder direkt auf der Startseite ermöglicht eine extrem schnelle Erfassung ohne verschachtelte Pop-up-Menüs (Video 6 [00:00]).
*   **Hämodynamischer Mehrwert:** Die automatische, hintergrundbasierte Berechnung von Pulsdruck (PP), mittlerem arteriellem Druck (MAP) und BMI liefert Ärzten wertvolle diagnostische Zusatzdaten (Video 10 [00:32]).
*   **Effiziente Bluetooth-Kopplung:** Die Integration eines „Zero-Tap“-Imports über Bluetooth-Messgeräte (z. B. Omron, Microlife, Transtek) eliminiert Tippfehler und senkt die Barriere für ältere Anwender (Video 17 [00:14], Video 18 [01:19]).
*   **Siri-Sprachsteuerung:** Die barrierefreie Werterfassung per Spracheingabe unter iOS 18 bietet maximalen Komfort bei körperlichen Einschränkungen (Video 9 [00:36]).
*   **Hochwertige Verlaufstrennung:** Die Unterteilung der Historie in Einzelwerte, eine strukturierte AM/PM-Tageszeitengruppierung und separate EKG-Sichten sorgt für exzellente Übersicht (Video 6 [00:20]).
*   **Fortgeschrittene Datenanalyse:** Vergleiche von Datensätzen („Compare A vs B“) zur Analyse von Verhaltensänderungen (z. B. Diät-Auswirkungen) (Video 10 [00:37]).
*   **Fehlermeldungen bei Hardware-Nutzung (Qardio):** Erkennt die App eine falsch angelegte Manschette, bricht sie den Vorgang mit einer klaren, klärenden Fehlermeldung ab, anstatt verfälschte Messergebnisse zu speichern (Video 16 [06:06]).

### Beschwerden und Schwächen
*   **Synchronisationsverzögerung:** Bei der Übernahme von Sprachdaten aus Apple Health kann es zu Verzögerungen von einigen Sekunden kommen, die einen manuellen App-Refresh erfordern (Video 9 [01:28]).
*   **Unzuverlässige Sensor-Spielereien:** Kamerabasierte Pulsmessungen über das Auflegen des Fingers auf die Smartphone-Linse (bei Mitbewerbern) erweisen sich als technisch unzuverlässig, fehleranfällig und beschädigen die medizinische Glaubwürdigkeit (Video 21 [00:40]).
*   **Aggressive Bezahlschranken:** Das vollständige Sperren elementarer Basisfunktionen wie dem E-Mail-Export an den Arzt (wie beim *Blood Pressure Tracker*, Video 11 [02:22]) oder Werbebanner direkt im Einstellungsmenü (Video 21 [00:47]) führen zu starker Nutzerfrustration.
*   **Medizinische Falschangaben:** Die fehlerhafte Einstufung normaler Blutdruckwerte als akuter Notfall („Hypertensive Crisis“ bei *Smart; blood pressure app*, Video 21 [00:16]) gefährdet die Patientensicherheit und erzeugt unbegründete Ängste.
*   **Komplizierte Klickwege bei System-Apps:** Um in *Apple Health* manuell einen Blutdruckwert einzutragen, sind bis zu 12 Klicks über tief verschachtelte Suchmenüs erforderlich, sofern der Bereich nicht manuell favorisiert wurde (Video 12, 13).

---

## Empfehlungen für unsere App

1.  **Ein-Klick-Erfassung im Fokus:** Die Eingabemaske für Systole, Diastole und Puls muss ohne vorherige Navigationsschritte direkt beim Öffnen der App auf der Startseite aktiv sein.
2.  **Beruhigendes UX-Design bei Messbegleitung:** Während eines aktiven Bluetooth-Messvorgangs sollte die App beruhigende visuelle Elemente (z. B. eine harmonische Bild-Diashow oder Atem-Animationen) einblenden, um den Stresspegel des Nutzers zu senken und Verfälschungen des Ruhedrucks zu minimieren.
3.  **Hintergrund-Kopplung mit „Zero-Tap“-Garantie:** Nach der einmaligen Bluetooth-Kopplung muss der Import nach dem physischen Messvorgang vollautomatisch im Hintergrund ablaufen, gefolgt von einer unmittelbaren, unaufdringlichen Erfolgsbestätigung auf dem Screen.
4.  **Kontextualisierte Fehlermeldungen bei Abbruch:** Sollte eine Hardware-Messung scheitern, darf die App nicht mit einem kryptischen Code abbrechen. Es muss eine verständliche Erklärung ausgegeben werden (z. B. „Haben Sie sich während der Messung bewegt?“ oder „Manschette zu locker“).
5.  **Optionale, automatisierte Dreifachmessung:** Integration einer zuschaltbaren Funktion, die automatisch drei Messungen im Abstand von 60 Sekunden durchführt und den medizinisch präziseren Mittelwert berechnet und speichert.
6.  **Grenzwerte-Transparenz mit Warn-Validierung:** Jede farbliche Klassifizierung muss auf einer offiziell in den Einstellungen einsehbaren medizinischen Richtlinie (z. B. WHO oder ESC/ESH) basieren. Bevor eine Warnmeldung ausgegeben wird, muss die App prüfen, ob es sich um eine valide Messung handelt, um Panikreaktionen zu vermeiden.
7.  **Zweistufiger Detailgrad:** Bei der manuellen Eingabe werden zuerst ausschließlich die Zahlenwerte erfasst. Erst nach einem Wisch oder Klick öffnet sich die optionale zweite Stufe für situative Kontextdaten (Armauswahl, Haltung, Symptome, Tags).
8.  **Integrierter Vorher-Nachher-Vergleich:** Ein dediziertes Analysewerkzeug, das die Durchschnittswerte zweier Phasen (z. B. „Woche vor Medikamentenanpassung“ vs. „Woche danach“) visuell gegenüberstellt, um Therapieerfolge direkt sichtbar zu machen.

---

## Lücken

Die gesichteten Videoaufzeichnungen lassen folgende technische und funktionale Fragestellungen unbeantwortet:

*   **Fehleingaben-Validierung:** Kein Video zeigt, wie die Apps auf unplausible manuelle Eingaben reagieren (z. B. wenn der Nutzer versehentlich Systole und Diastole vertauscht oder extreme Tippfehler wie eine Systole von `12` statt `120` eingibt).
*   **Lokaler Datenschutz:** Es fehlen jegliche Informationen darüber, ob und wie die sensiblen Gesundheitsdaten lokal auf dem Gerät verschlüsselt werden und ob die Apps ohne aktive Internetverbindung (vollständiger Offline-Modus) uneingeschränkt nutzbar sind.
*   **CSV-Importstrukturen:** Während der Export im CSV-Format erwähnt wird, zeigt kein Video, wie ein Import von historischen Daten aus Drittanbieter-Excel-Tabellen abgewickelt wird.
*   **System-Mitteilungen:** Die genaue Konfiguration der Push-Mitteilungen (z. B. Anpassung von Alarmtönen, Schlummerfunktionen für Erinnerungen oder Systemberechtigungen) wird auf keinem Bildschirm vorgeführt.

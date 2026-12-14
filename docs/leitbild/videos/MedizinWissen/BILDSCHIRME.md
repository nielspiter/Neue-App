# Bildschirm-Katalog aus Videos: MedizinWissen

Grundlage: 45 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:36 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Bildschirm-Katalog: Medizin-Wissen-Apps

Dieser Katalog dokumentiert den Aufbau, die Funktionen und Arbeitsabläufe führender medizinischer Wissensplattformen (AMBOSS, UpToDate, Medscape) basierend auf den vorliegenden Video-Auswertungen. Die Dokumentation ist strikt sachlich gehalten und beruht ausschließlich auf den in den Quellen genannten Daten.

---

## Übersicht

| Nr. | Name des Bildschirms | Zweck in einem Satz | Erreichbar über | Belege (Video-Nr.) |
|---|---|---|---|---|
| **B1** | Dashboard / Startseite | Zentrale Anlaufstelle für Schnellstarts, Verlauf, Suchmaske und News-Feeds. | App-Start / Login | V1, V2, V5, V6, V7, V8, V10, V11, V12, V13, V17, V18, V19, V25, V30, V32, V33, V37, V38, V39, V40, V43, V47, V50 |
| **B2** | Registrierung & Studienprofil | Erfassung persönlicher und professioneller Nutzerdaten zur Personalisierung von Inhalten. | Link "Register" oder "Account" | V3, V5, V6, V11, V13, V15, V16, V17, V19, V30, V34, V38, V39, V48, V49 |
| **B3** | Artikelansicht / Monographie | Detailliertes medizinisches Nachschlagewerk mit strukturierten Kapiteln, Toggles und Querverweisen. | Suche oder Bibliotheksreiter | V1, V2, V3, V5, V6, V7, V10, V11, V12, V13, V14, V17, V18, V19, V22, V25, V28, V29, V32, V33, V37, V39, V40, V42, V43, V47 |
| **B4** | Qbank - Sitzungserstellung | Individuelle Zusammenstellung von Übungsfragen anhand von Filtern. | Hauptmenü "Qbank" -> "Create Session" | V2, V5, V6, V7, V8, V11, V13, V18, V22, V30, V32, V33 |
| **B5** | Qbank - Lernmodus (Study Mode) | Interaktives Beantworten klinischer Vignetten mit sofortigem Feedback und Hilfestellungen. | Sitzungsstart mit "Study Mode" | V2, V5, V6, V7, V8, V9, V10, V11, V13, V14, V17, V18, V22, V25, V28, V30, V32, V33 |
| **B6** | Qbank - Prüfungsmodus (Exam Mode) | Simulation realer Staatsexamina unter Zeitdruck ohne direkte Hilfestellung. | Sitzungsstart mit "Exam Mode" | V6, V8, V11, V13, V17, V32, V33 |
| **B7** | Qbank - Sitzungsauswertung | Grafische und zeitliche Leistungsanalyse einer abgeschlossenen Fragensitzung. | Beenden eines Fragenblocks / "See Analysis" | V5, V6, V8, V13, V14, V18, V30, V32, V33 |
| **B8** | Performance-Analyse & Lernempfehlungen | Übergreifender Lernfortschritt mit Peer-Group-Vergleichen und dynamischen Themenprioritäten. | Hauptmenü "Analysis" | V5, V6, V7, V8, V11, V13, V17, V18, V22, V25, V30, V31, V32, V33, V39 |
| **B9** | Lernplan / Study Plans | Strukturierter, kalendarischer oder crashkursartiger Leitfaden für Examen und Famulaturen. | Hauptmenü "Study Plans" | V5, V6, V11, V13, V17, V19, V30 |
| **B10** | Anki-Add-on | Einblendung kontextbezogener Kurzdefinitionen und Lexikon-Seitenspalten in externen Karteikarten. | Mouseover in der Anki-App | V1, V4, V5, V6, V13, V17, V21, V29 |
| **B11** | Interaktive Medien (Visualizer) | Dreidimensionale, zoombare oder schichtweise steuerbare Anatomie-, Histo- und Radiologiebilder. | Medien-Klick im Artikel / Qbank | V1, V6, V7, V11, V13, V14, V17, V18, V22, V25, V30, V32, V33, V43 |
| **B12** | KI-Modus (AI Search Chat) | KI-gestützte Beantwortung komplexer klinischer Anfragen basierend auf verifizierten Quellen. | Reiter "AI Mode" / URL-Chat | V6, V17, V26, V27 |
| **B13** | Wechselwirkungsprüfung (Drug Interactions) | Interaktiver Abgleich mehrerer Arzneistoffe auf gefährliche Kombinationen. | Kachel/Reiter "Drug Interactions" | V12, V15, V16, V34, V38, V39, V40, V42, V43, V45, V46 |
| **B14** | Medizinische Rechner (Calculators) | Tool zur Berechnung klinischer Scores und Werteumrechnungen. | Kachel/Reiter "Calculators" | V6, V12, V15, V16, V30, V34, V38, V39, V40, V43, V46 |
| **B15** | Bezahlseite & Shop | Übersicht der Lizenzstufen, Campuslizenzen, Testzeiträume und Upgrades. | Hauptmenü "Shop" / "Account" -> "Zugang" | V1, V2, V5, V6, V7, V8, V11, V13, V18, V21, V25, V32, V33, V39 |

---

## Bildschirme

### B1: Dashboard / Startseite

#### Zweck
Zentrale Anlaufstelle für Schnellstarts, Suche, News-Feeds und Verlauf.

#### Inhalt von oben nach unten
1. **Suchfeld**:
   * *AMBOSS*: `"Search..."` (V1, V2, V5), `"Find AMBOSS content"` (V6) bzw. `"Krankheiten, Arzneimittel, Stichwörter suchen..."` (V13).
   * *UpToDate*: `"Search UpToDate"` mit Mikrofon-Symbol für Sprachsteuerung (V37, V38, V39, V40).
   * *Medscape*: `"Search Drugs & Diseases"` (V47).
2. **Globale Navigation**:
   * *AMBOSS (Seitenleiste Web-App)*: `"Dashboard"` / `"Overview"`, `"Study plans"`, `"Library"` (mit `"Articles"`, `"Qbank"`), `"Analysis"`, `"Store"` / `"Shop"`, `"Account"`, `"Help Center & Legal Info"` (V1, V5, V11, V13).
   * *AMBOSS (Mobil)*: Drei-Striche-Symbol (Burger-Menü) (V19).
   * *UpToDate (Web)*: Horizontale Reiter `"Contents"`, `"Calculators"`, `"Drug Interactions"`, `"UpToDate Pathways"` (V38, V40, V42).
   * *UpToDate (Mobile Sidebar)*: `"Home"`, `"Contents"`, `"Calculators"`, `"Drug Interactions"`, `"History & Bookmarks"`, `"CME / MOC / State"`, `"Settings"` (V16, V39).
   * *Medscape (Mobile Feed)*: Kacheln für `"Drugs"`, `"Conditions"`, `"Procedures"`, `"Drug Interaction Checker"`, `"Pill Identifier"` (V47).
3. **Zuletzt gelesen / Verlauf**:
   * *AMBOSS*: Sektion `"Letzte Kapitel"` (z.B. `"Phlebothrombose"`, `"Aspirationsprophylaxe"`) (V13, V19).
   * *UpToDate*: Drei personalisierte Reiter: `"History"`, `"Most Viewed"`, `"Bookmarks"` (V37, V38, V39, V40).
4. **Kürzliche Fragensitzungen**:
   * *AMBOSS*: `"Recent Question Sessions"` / `"Letzte Sitzungen"` mit Fortschrittsbalken und Buttons wie `"RESUME"` / `"Starten"` (V2, V13).
5. **Neuigkeiten / Empfehlungen**:
   * *AMBOSS*: `"News"`-Feed (z. B. `"Anki - Lernen mit digitalen Karteikarten"`) (V13, V19).
   * *Medscape*: `"Medscape Today • News from across Medicine"` (V47).
6. **CME-Zähler (UpToDate & Medscape)**:
   * Dauerhafte Einblendung des Fortbildungspunkte-Status, z. B. `"CME 287.5"` (V37, V38, V39, V40).

#### Knöpfe und Gesten
* **Suche aktivieren**: Klick ins Suchfeld öffnet die Tastatur und zeigt den Verlauf (`"SEARCH HISTORY"`) an (V6).
* **Sitzung fortsetzen**: Klick auf `"RESUME"` / `"Fortsetzen"` öffnet die Qbank direkt bei der letzten ungelösten Frage (V2).
* **Modus-Umschaltung (AMBOSS)**: Dropdown-Auswahl oben links wechselt die gesamte UI zwischen `"Student"` und `"Clinician"` (V17) bzw. zwischen `"Klinische Praxis"`, `"Klinisches Studium"` und `"Vorklinisches Studium"` (V19).
* **Burger-Menü**: Tippen auf das Hamburger-Symbol öffnet die App-Navigation auf mobilen Geräten (V16, V19, V39, V43).

#### Weg dorthin
* **0 Klicks**: Direkt nach dem Starten und Einloggen in die App bzw. das Web-Portal.

#### Unterschiede der Apps
* **AMBOSS (Nr. 1)**: Starker Fokus auf die Verzahnung von Bibliothek und Qbank; das Dashboard bietet Direktzugriff auf Fragenblöcke und differenzierte Lernempfehlungen.
* **UpToDate (Nr. 2)**: Reduziertes Interface, bei dem die Suche und der CME-Punktestand im Fokus stehen. Bietet ein separates Offline-Download-Banner (`"Download content to use UpToDate offline"`) direkt auf der Startseite (V37).
* **Medscape (Nr. 3)**: Listet Direkt-Werkzeuge und medizinische News-Artikel direkt untereinander im vertikalen Feed auf (V47).

#### Belege
* V1 (01:20), V2 (03:55), V5 (01:02), V6 (03:16), V11 (00:13), V13 (00:54), V16 (02:28), V17 (02:24), V18 (08:50), V19 (01:01), V32 (04:14), V33 (05:00), V37 (00:16), V38 (01:21), V39 (03:52), V40 (01:34), V43 (00:00), V47 (00:02).

---

### B2: Registrierung & Studienprofil

#### Zweck
Erfassung persönlicher und beruflicher Profildaten zur Freischaltung und Personalisierung der Lerninhalte und Lizenzen.

#### Inhalt von oben nach unten
1. **Persönliche Daten (About You)**:
   * Felder für `"First Name"` (Vorname), `"Last Name"` (Nachname), `"Email Address"` und `"ZIP/Postal Code"` (Postleitzahl) (V5, V15, V16, V38, V39, V48).
2. **Berufliches Profil (Your Professional Profile)**:
   * Dropdown `"Profession"` / `"Beruf & Studium"` (z. B. `"Medical Student"`, `"Physician"`, `"Nursing"`) (V13, V16, V38, V39, V48, V49).
   * Dropdown `"Specialty"` (Fachgebiet) und `"Role"` (Rolle/Status) (V16, V38, V39, V48).
   * Feld `"Medical School"` (Hochschule/Universität) und `"Year of Birth"` (Geburtsjahr) (V13, V48, V49).
3. **Zugangsdaten erstellen**:
   * Eingabefelder für `"Username"` und `"Password"` (mit Passwort-Richtlinien: 8–24 Zeichen, mind. 1 Großbuchstabe, mind. 1 Zahl/Sonderzeichen) (V15, V16, V38, V39).
4. **Institutionelle Lizenz (Campus-Lizenz)**:
   * Dropdown zur Auswahl der Universität (z. B. `"Emory University"`, `"Riga Stradins University"`, `"Aachen"`) zur Aktivierung über Single Sign-On, IP-Erkennung oder WLAN (V6, V11, V13, V17).

#### Knöpfe und Gesten
* **Passwort einblenden**: Klick auf `"Show"` neben dem Passwortfeld demaskiert die Eingabe (V48).
* **Code senden / einlösen**: Button `"Send Verification Code"` sendet einen Bestätigungscode per E-Mail, der danach in das eingeblendete Feld `"Verification Code"` eingegeben wird (V39).
* **Speichern**: Klick auf `"Save changes"` / `"Update"` sichert die Profileinstellungen (V11, V17, V49).

#### Weg dorthin
* **1 Klick** vom Startbildschirm: Klick auf `"Register"`, `"Sign Up"` oder `"Account"`.

#### Unterschiede der Apps
* **AMBOSS (Nr. 1)**: Verlangt die Angabe des Studienabschnitts (z.B. `"Vorklinik und Physikum"`, `"Klinik und 2. STEX"`, `"Ärztin/Arzt"`), um die Stofftiefe der Artikel anzupassen (V13).
* **UpToDate (Nr. 2)**: Setzt eine Registrierung aus dem physischen IP-Bereich (WLAN/Netzwerk) der Klinik voraus, um die Campuslizenz für den mobilen App-Zugriff freizuschalten (V15, V16, V34, V38).
* **Medscape (Nr. 3)**: Erfasst detaillierte Newsletter-Wünsche (`"Member Newsletter Center"`) direkt im Anschluss an die Registrierung (V48, V49).

#### Belege
* V5 (05:01), V6 (07:52), V11 (02:16), V13 (01:09), V15 (00:50), V16 (01:30), V17 (02:35), V34 (00:54), V38 (01:07), V39 (01:56), V48 (00:24), V49 (01:16).

---

### B3: Artikelansicht / Monographie

#### Zweck
Strukturiertes Nachschlagen medizinischen Fachwissens mit anpassbaren Detailgraden und interaktiven Elementen.

#### Inhalt von oben nach unten
1. **Header-Metadaten**:
   * Artikeltitel (z. B. `"Breast cancer"`, `"Pneumonia"`, `"Metformin"`) (V1, V7, V47).
   * Status der letzten Überarbeitung (z. B. `"Last updated: Jul 17, 2019"`, `"This topic last updated: Oct 25, 2023"`) (V1, V37, V40, V42).
2. **Zielgruppen- & Filter-Umschalter**:
   * *AMBOSS*: Kippschalter für `"High-Yield"` / `"Physikum-Fokus"`, `"Learning Radar"` und `"Highlight"` / `"Schlüsselwissen"` (V1, V11, V13, V17).
   * *AMBOSS*: Modus-Schalter zwischen `"CLINICAL SCIENCES"`, `"CLINICIAN"` und `"LEARNED"` (V1, V3, V11, V17).
   * *UpToDate*: Filter-Schaltflächen für `"All"`, `"Adult"`, `"Pediatric"`, `"Patient"`, `"Graphics"` (V37, V40).
3. **Inhaltsverzeichnis / Sektionen (Linke Spalte / Outline)**:
   * Vertikale, scrollbare Gliederung mit Abschnitten wie `"Summary"`, `"Epidemiology"`, `"Diagnostics"`, `"Treatment"` (V1, V13, V30, V32, V33, V40, V42).
4. **Strukturierter Haupttext**:
   * Fließtext in Stichpunkten, Tabellen, klickbaren Hyperlinks (blau unterstrichen) und farbigen Boxen (z. B. rote `"Cave"`, grüne/blaue `"Klinik-"` bzw. `"Merke"`-Kästen) (V13, V14, V19, V22).
5. **Eigene Notizen & Ergänzungen**:
   * Textfeld am Ende jeder Sektion zum Einfügen privater Ergänzungen mit dem Button `"Änderungen speichern"` (V13, V14, V22, V25).

#### Knöpfe und Gesten
* **Sektionen steuern**: Klick auf `"EXPAND ALL SECTIONS"` / `"ALLE SEKTIONEN ÖFFNEN"` (auch via Leertaste bedienbar) klappt alle Akkordeons auf (V3, V13, V22).
* **Qbank-Verknüpfung (AMBOSS)**: Button `"QBANK SESSION"` am Artikelanfang startet sofort eine spezifische Fragensitzung zu genau diesem Thema (V3, V11, V17, V22).
* **Jump (Lexidrug)**: Button `"jump"` öffnet eine Index-Übersicht zur alphabetischen oder kapitelbasierten Navigation (V43).
* **Teilen & Drucken**: Icons für `"Share"` und `"Print"` in der oberen Steuerungsleiste (V28, V39, V42, V47).

#### Weg dorthin
* **2 Klicks** ab Dashboard: 
  1. Klick in die Suchleiste und Begriffseingabe (z. B. "Diabetes").
  2. Klick auf den passenden Vorschlag in der Suchergebnisliste (V10, V19, V39, V40).

#### Unterschiede der Apps
* **AMBOSS (Nr. 1)**: Bietet ein interaktives Lernradar, das Begriffe rot unterstreicht, die der Nutzer in der Qbank zuvor falsch beantwortet hat (V13, V17, V22).
* **UpToDate (Nr. 2)**: Rein textbasierte, wissenschaftliche Monographien ohne spielerische Elemente, jedoch mit expliziter Listung der beteiligten Fachautoren (z. B. `"Author: Richard H Sterns, MD"`) (V37, V40).
* **Medscape (Nr. 3)**: Extrem strukturierte, rein mobile Menüführung, bei der die Abschnitte (z. B. `"Dosage & Indications"`, `"Interactions"`) erst auf Unterseiten führen (V47).

#### Belege
* V1 (01:20), V3 (00:36), V5 (02:29), V6 (22:08), V7 (05:37), V10 (00:06), V11 (01:31), V12 (00:14), V13 (06:50), V14 (01:09), V17 (05:01), V18 (09:35), V19 (02:16), V22 (01:27), V25 (01:31), V28 (00:03), V29 (01:44), V30 (00:29), V32 (22:05), V33 (19:29), V37 (00:18), V39 (07:11), V40 (02:50), V42 (01:28), V43 (01:30), V47 (00:11).

---

### B4: Qbank - Sitzungserstellung

#### Zweck
Individuelle Zusammenstellung und Filterung von Übungsfragen zur gezielten Vorbereitung auf Examina.

#### Inhalt von oben nach unten
1. **Reiter zur Modus-Vorauswahl**:
   * Optionen: `"Exam Preparation"` (Prüfungsvorbereitung), `"Custom Session"` (Individuelle Sitzung), `"By Organ"`, `"By Symptom"`, `"Quick Session"` (V7, V8, V18, V32, V33).
2. **Themen- und Quellen-Auswahl**:
   * Bereich `"Include questions from"`: Auswahl nach `"Exams"`, `"Systems"`, `"Discipline"`, `"Symptoms"` oder `"Articles"` (V5, V6, V11, V17, V30).
3. **Fragen-Filter (Schnittmenge)**:
   * **Schwierigkeitsgrad**: Skala von 1 bis 5 Hammer-Symbolen (1 = leicht, 5 = schwer) (V2, V6, V7, V8, V11, V13, V18, V30).
   * **Status**: Filter nach `"Not yet answered"` (Noch nicht beantwortet), `"Answered correctly"`, `"Answered incorrectly"`, `"Answered correctly with help"` (V5, V6, V7, V8, V11, V13, V17, V18).
   * **Extras**: Checkbox `"Questions with images only"` (Nur Bildfragen) (V5, V6, V7, V8, V13, V17, V18).
4. **Sitzungsparameter**:
   * Textfeld `"SESSION TITLE"` / `"Study Session Name"`.
   * Zahlenfeld `"QUESTION COUNT"` (gezeigt: 3, 20, 40 bis zu max. 1000 Fragen pro Block) (V5, V6, V13, V17, V30, V32).
5. **Modus-Auswahl**:
   * Radio-Buttons `"Study mode"` (Lernmodus) und `"Exam mode"` / `"Exam Simulation"` (Prüfungsmodus) (V5, V6, V7, V8, V11, V13, V17, V18, V30, V32).

#### Knöpfe und Gesten
* **Filter anwenden**: Klick auf Filterbereiche (z. B. `"Systems"`) öffnet ein modales Overlay-Fenster mit Checkboxen, Bestätigung über den Button `"DONE"` (V5).
* **Starten**: Klick auf den grünen Button `"START"` / `"Loslegen"` oder den blauen Button `"Get Started!"` generiert die Fragen und startet den Block (V5, V6, V8, V11, V13, V18, V30, V32).

#### Weg dorthin
* **1 Klick** ab Dashboard: Klick auf das Seitenleisten-Symbol `"Qbank"` und Auswahl der Kachel `"Create a Qbank Session"` (V5, V6, V18, V30, V32).

#### Unterschiede der Apps
* Dieses Feature ist **exklusiv in AMBOSS (Nr. 1)** integriert. UpToDate (Nr. 2) und Medscape (Nr. 3) bieten in den vorliegenden Video-Analysen keine vergleichbare interaktive Qbank-Erstellung für Fragenprüfungen an.

#### Belege
* V2 (02:15), V5 (02:33), V6 (11:09), V7 (13:25), V8 (05:42), V11 (02:02), V13 (17:09), V18 (21:38), V30 (03:14), V32 (05:01), V33 (05:48).

---

### B5: Qbank - Lernmodus (Study Mode)

#### Zweck
Interaktives Lösen klinischer Fallgeschichten mit unmittelbarer Auswertung, differenzierter Fehlerbegründung und direktem Theorie-Abgleich.

#### Inhalt von oben nach unten
1. **Kopfzeile**:
   * Anzeige des Fortschritts (z. B. `< 1 / 24 >`), Angabe der Herkunft der Frage (z. B. `"2022 H/F"`).
   * Werkzeugleiste: Buttons für `"Labs"` (Laborwerte-Referenztabelle), `"Calculator"` (Taschenrechner), `"Notes"`, `"Reverse Color"`, `"Text Zoom"` (V6, V7, V8, V11, V17, V32, V33).
2. **Klinische Vignette**:
   * Ausführlicher Fallbericht mit Anamnese, Vitalwerten, Laborbefunden und eingebetteten Bildern (Röntgen, CT, Histo) (V7, V13, V14, V25).
3. **Werkzeugleiste zur Bearbeitung (links neben der Frage)**:
   * **Textmarker** / `"KEY INFO"`: Hebt diagnostisch entscheidende Begriffe gelb oder blau unterstrichen im Text hervor (V2, V6, V7, V8, V9, V11, V13, V17, V25, V30).
   * **Oberarztkommentar** / `"ATTENDING TIP"`: Blendet ein gelb/rotes Hinweisfeld mit einem klinischen Gedankengang zur Differenzialdiagnose ein (V2, V6, V7, V8, V9, V11, V13, V14, V17, V18, V25, V28, V30).
4. **Antwortoptionen (Multiple Choice)**:
   * Fünf bis sechs Radio-Buttons (A bis E/F) mit der Option zum Durchstreichen (Ausschlussprinzip via `"X"`-Symbol) (V7, V13, V14, V17, V22, V25, V30).
5. **Direkte Auswertung & Erklärung**:
   * *Falsche Antwort*: Option wird rot hinterlegt mit einem X-Symbol; darunter klappt eine spezifische Begründung auf, warum diese Option unzutreffend ist. Die richtige Lösung wird noch nicht verraten, eine **"Zweite Chance"** (erneutes Tippen) ist möglich (V2, V13, V17, V18, V22, V30).
   * *Richtige Antwort*: Option wird grün markiert mit einem Häkchen; die prozentuale Antwortverteilung der Community wird eingeblendet (z. B. `"70%"`), und alle Antwort-Erklärungen klappen auf (V2, V9, V11, V13, V17, V18, V22, V25, V30).

#### Knöpfe und Gesten
* **Split-Screen öffnen**: Klick auf den Buch-Icon-Link `"Zugehörige Lernkarte öffnen"` unter der Erklärung teilt den Bildschirm. Rechts öffnet sich der Bibliotheksartikel, wobei die zur Frage passende Textstelle **grün markiert** ist (V2, V7, V11, V13, V14, V17, V18, V22, V25, V30, V33).
* **Weiterspringen**: Klick auf `"NEXT"` / `"Vorherige"` / `"Nächste"` (V5, V6, V11, V13, V17, V32, V33).

#### Weg dorthin
* **5 Klicks** ab Dashboard (über B4) oder **1 Klick** direkt aus einem Bibliotheksartikel über den Button `"QBANK SESSION"` (V3, V11, V17, V22).

#### Unterschiede der Apps
* Dieses Feature ist **exklusiv in AMBOSS (Nr. 1)** integriert. UpToDate (Nr. 2) und Medscape (Nr. 3) besitzen in den Video-Quellen keine interaktive Qbank-Lernumgebung.

#### Belege
* V2 (01:43), V5 (01:13), V6 (13:57), V7 (14:37), V8 (14:13), V9 (00:02), V10 (00:14), V11 (00:48), V13 (20:07), V14 (00:57), V17 (18:53), V18 (24:52), V22 (03:12), V25 (00:10), V28 (00:08), V30 (04:09), V32 (11:56), V33 (11:52).

---

### B6: Qbank - Prüfungsmodus (Exam Mode)

#### Zweck
Realisierungsnahe Simulation von Staatsexamina (z. B. USMLE, Physikum) unter identischen Softwarebedingungen und Zeitdruck zur Prüfungsselbsteinschätzung.

#### Inhalt von oben nach unten
1. **Kopfzeile (Exam-Software-Look)**:
   * Blauer Balken mit Countdown-Uhr, z. B. `"Block Time Remaining: 59:46"` (V6, V8, V17, V32).
   * System-Schaltflächen: `"Mark"`, `"Previous"`, `"Next"`, `"Lab Values"`, `"Notes"`, `"Calculator"`, `"Reverse Color"`, `"Text Zoom"`, `"End Block"` (V6, V8, V11, V17, V32).
2. **Klinische Vignette**:
   * Fallbeschreibung ohne farbliche System-Markierungen (kein automatisiertes Highlighting oder Key Info verfügbar) (V6, V17).
3. **Antwortoptionen (A bis E/F)**:
   * Einfache Auswahlknöpfe. Es erfolgt nach dem Anklicken **keine Farb-Rückmeldung** (kein Rot/Grün) und es werden keine Erklärungen ausgegeben (V13, V17, V32).
4. **Navigations-Tabelle**:
   * Tabelle am unteren Rand, um zwischen den Fragen eines Blocks (z. B. 1 bis 40) hin- und herzuwechseln (V8, V32).

#### Knöpfe und Gesten
* **Proceed to Next Item**: Speichert die gewählte Option im Hintergrund und lädt die nächste Frage (V11, V32).
* **End Block**: Beendet den Prüfungsblock vorzeitig. Falls Fragen ungelöst sind, erscheint ein Popup: `"Warning - This block is incomplete! Number of unanswered items: 37..."` mit den Optionen `"End Block"` (Trotzdem beenden) oder `"Remain In Block"` (V6, V8, V17, V32).

#### Weg dorthin
* **5 Klicks** ab Dashboard über die Sitzungserstellung (B4), bei der im Feld `"Qbank Style"` der Radio-Button `"Exam Mode"` / `"Exam Simulation"` ausgewählt und gestartet wurde.

#### Unterschiede der Apps
* Dieses Feature ist **exklusiv in AMBOSS (Nr. 1)** integriert. Es simuliert exakt das offizielle Design der US-amerikanischen NBME- bzw. USMLE-Prüfungssoftware (V6, V17, V32).

#### Belege
* V6 (14:57), V8 (22:17), V11 (01:52), V13 (24:46), V17 (18:01), V32 (06:41), V33 (11:18).

---

### B7: Qbank - Sitzungsauswertung

#### Zweck
Sofortige statistische Detail-Auswertung und Fehlereinordnung einer beendeten Kreuz-Sitzung.

#### Inhalt von oben nach unten
1. **Kennzahlen-Zusammenfassung (Header)**:
   * `"40/40 QUESTIONS COMPLETED"` (Gelöste Fragen) (V5).
   * `"68% CORRECT"` (Erfolgsquote) (V5).
   * `"01m 07s TIME PER QUESTION"` (Durchschnittliche Bearbeitungszeit) (V5, V32).
   * `"04h 45m TOTAL TIME SPENT"` (Gesamtzeit) (V5, V32).
2. **Sitzungs-Zeitachse (Session Timeline)**:
   * Horizontaler Balken mit Segmenten für jede Frage. Farbkodierung: Grün (richtig), Gelb (richtig mit Hilfe), Rot (falsch/unbeantwortet). Klick/Hover auf ein Segment zeigt die verbrauchte Zeit in Sekunden und das genaue Fachgebiet an (V8, V32, V33).
3. **Ergebnis-Diagramm**:
   * Kreisdiagramm (Donut-Chart) `"68% CORRECT + WITH HELP"`, aufgeteilt in: Richtig, Richtig mit Hilfe, Falsch (V5, V8, V11, V13, V30, V32, V33).
4. **Vergleichsgruppen-Analyse (Peer Group Comparison)**:
   * Gaußsche Glockenkurve mit Kennzeichnung des eigenen Perzentil-Rangs (z. B. `"77. Perzentil"`) im Vergleich zur Gesamt-Nutzerschaft (V5, V11, V13).
5. **Fachgebiets-Aufschlüsselung**:
   * Balkendiagramme (Rot/Grün-Verlauf) für Wissensstände in den betroffenen Fächern (V8, V32, V33).
6. **Spezifische Lernempfehlungen**:
   * Liste `"Recommendations for Learning Cards (Total)"` (z. B. `"Infective endocarditis 16%"`) mit Direktlinks zum Nachlesen der fehlerhaften Themen (V8, V32, V33).

#### Knöpfe und Gesten
* **See Analysis**: Button in der Qbank leitet nach dem Beenden eines Fragenblocks direkt auf diesen Bildschirm weiter (V5, V30, V32).
* **Repeat / Resume Session**: Buttons am unteren Rand ermöglichen das direkte Wiederholen der falschen Fragen oder das Fortsetzen der unvollständigen Sitzung (V30).

#### Weg dorthin
* **1 Klick** nach der Beantwortung der letzten Frage einer Qbank-Sitzung oder Klick auf `"See Analysis"` beim vorzeitigen Beenden (V5, V30, V32).

#### Unterschiede der Apps
* Dieses Feature ist **exklusiv in AMBOSS (Nr. 1)** integriert. Es bietet die direkte Brücke zwischen Auswertung und Theorie-Nachschlagewerk.

#### Belege
* V5 (01:10), V6 (15:31), V8 (23:49), V13 (25:45), V14 (01:33), V18 (23:49), V30 (04:51), V32 (07:28), V33 (08:14).

---

### B8: Performance-Analyse & Lernempfehlungen

#### Zweck
Übergreifendes, cloudbasiertes Leistungs-Dashboard zur langfristigen Überwachung des Wissenszuwachses mit automatisierten, priorisierten Lernplänen.

#### Inhalt von oben nach unten
1. **Metriken-Dashboard (Header)**:
   * Anzahl aller absolvierten Fragen (z. B. `"623 / 2712 USMLE STEP 1 QUESTIONS"`) (V11).
   * Prozentuale Gesamt-Erfolgsquote (z. B. `"70% CORRECT"`) (V11, V17).
   * Globaler Perzentil-Rang (z. B. `"87th PERCENTILE"`) (V11, V17).
2. **Historische Verlaufskurven**:
   * Liniendiagramm `"SUCCESS RATE OVER TIME (DAILY VS. CUMULATIVE)"` für den zeitlichen Leistungsverlauf über 2 Wochen, 8 Wochen oder 6 Monate (V7, V8, V13, V14, V22, V25, V32, V33).
   * Balkendiagramm `"ANSWER BREAKDOWN OVER TIME"` (Anzahl täglich bearbeiteter Fragen) (V7, V8, V13, V14, V22, V25, V32, V33).
3. **Profil-Vergleiche (Donut-Charts)**:
   * Vier Kreisdiagramme nebeneinander: `"OVERALL RESULTS"`, `"INITIAL ANSWER PROFILE"`, `"LATEST ANSWER PROFILE"` (Erstversuch vs. Letztversuch) und `"QBANK COMPLETION"` (V7, V8, V13, V14, V22, V25, V33).
4. **Schwachstellen-Lernempfehlungen**:
   * Box `"Study Recommendations for USMLE Step 1"` mit Reitern `"ARTICLES"`, `"DISCIPLINE"`, `"SYSTEMS"` (V5, V6, V11, V17, V30).
   * Priorisierte To-Do-Liste von Themen mit einem rot-grünen Fortschrittsbalken und der historischen Examensrelevanz (**"IMPPact / Impact-Score"** dargestellt als Hämmerchen 1–5) (V13, V17).

#### Knöpfe und Gesten
* **Zeitraum filtern**: Klick auf Filtertasten oben wechselt den Kurvenverlauf zwischen `"gesamtem Zeitraum"`, `"letzten 6 Wochen"` und `"letzten 2 Wochen"` (V13, V14, V22, V32, V33).
* **+ QBANK / Kreuzen-Button**: Ein Klick auf das Qbank-Symbol direkt neben einer Lernempfehlung startet sofort eine maßgeschneiderte Fragensitzung zu genau dieser Schwachstelle (V5, V11, V17, V22).

#### Weg dorthin
* **1 Klick** ab Dashboard: Klick auf das Balkendiagramm-Symbol `"Analysis"` / `"Auswertung"` in der Hauptnavigationsleiste (V11, V13, V22, V25).

#### Unterschiede der Apps
* **AMBOSS (Nr. 1)**: Bietet ein hochgradig vernetztes Auswertungs-Ökosystem, das Wissenslücken berechnet (Kombination aus Fehlerrate und Examenshäufigkeit) und mit dem interaktiven Lernradar in den Fachtexten synchronisiert (V13, V17, V22).
* **UpToDate (Nr. 2)**: Besitzt kein statistisches Lern-Dashboard; trackt lediglich die erworbenen Fortbildungspunkte im `"CME History"`-Protokoll (V39, V40).
* **Medscape (Nr. 3)**: Kein vergleichbares Analyse-Dashboard vorhanden.

#### Belege
* V5 (02:09), V6 (15:31), V7 (20:38), V8 (23:48), V11 (02:21), V13 (26:07), V17 (30:59), V18 (08:50), V22 (04:56), V25 (01:04), V30 (04:53), V31 (00:27), V32 (27:37), V33 (28:31), V39 (04:22).

---

### B9: Lernplan / Study Plans

#### Zweck
Geführter, tages- oder wochenbasierter Strukturierungs-Assistent zur Bewältigung von Staatsexamina (z.B. USMLE, Physikum) oder Famulaturen.

#### Inhalt von oben nach unten
1. **Lernplan-Kategorien**:
   * Reiter für `"High-Yield Exam Prep"`, `"Medical Licensing Exams"`, `"Clinical Clerkships"`, `"Subspecialties & Intern Bootcamp"` (V6, V17).
2. **Auswahl vordefinierter Pläne**:
   * Kacheln für vorgefertigte Standardpläne (z. B. `"USMLE Step 1 (81 blocks)"`, `"Step 1 Condensed (30 Topics in 30 Days)"`, `"Physikum Frühjahr 2023"`) (V5, V6, V13, V17).
3. **Individueller Lernplan-Assistent (Step-by-Step Builder)**:
   * *Schritt 1 (Goal)*: Eingabefelder `"WHAT ARE YOU STUDYING FOR?"` und `"EXAM DATE"` / `"Finish studying on"` (V11, V17).
   * *Schritt 2 (Routine)*: Schieberegler `"HOURS PER DAY"` und Checkboxen für die wöchentlichen `"STUDY DAYS"` (V11, V17).
4. **Lernplan-Dashboard (Wochen- & Tagesansicht)**:
   * Hierarchische Gliederung nach Modulwochen (z. B. `"Week 1"` bis `"Week 8"`) und einzelnen Studientagen (z. B. `"Day 1: Bacteria overview"`) (V6, V11).
   * Tages-Soll-Vorgabe: Exakte Anzahl zu lesender Artikel (z. B. `"0/1 Article"`) und zu kreuzender Fragen (z. B. `"0/5 Questions"`) mit Fortschrittsbalken (V6, V17).

#### Knöpfe und Gesten
* **Lernplan erstellen**: Klick auf `"Create study plan"` / `"Create plan"` berechnet in Echtzeit den wöchentlichen Lernaufwand und baut den Kalender auf (V6, V11, V17).
* **Tag starten**: Klick auf `"Jetzt Tag X des Kreuzplans kreuzen"` leitet direkt in die vorbereitete Qbank-Sitzung für diesen Tag weiter (V22).

#### Weg dorthin
* **1 Klick** ab Dashboard: Klick auf den Menüpunkt `"Study Plans"` / `"Lernpläne"` in der Hauptnavigation (V5, V11, V13, V17).

#### Unterschiede der Apps
* Dieses Feature ist **exklusiv in AMBOSS (Nr. 1)** integriert. Es taktet den Lernstoff taggenau ein und synchronisiert den täglichen Bearbeitungsstatus in Echtzeit.

#### Belege
* V5 (01:02), V6 (16:05), V11 (02:15), V13 (03:49), V17 (32:39), V19 (05:21), V30 (05:10).

---

### B10: Anki-Add-on

#### Zweck
Automatisches Erkennen und Verlinken medizinischer Fachbegriffe direkt in der externen Lernkartei-Software Anki via Hover-Popups und integriertem Lexikon-Seitenpanel.

#### Inhalt von oben nach unten
1. **Hervorhebung in der Lernkarte**:
   * Text der Anki-Karte (z. B. `"What is triple negative breast cancer?"` oder `"Gram staining"`). Medizinische Begriffe sind automatisch grün oder blau gepunktet unterstrichen (V1, V21, V29).
2. **AMBOSS Pop-up-Kästchen (Maus-Hover)**:
   * **Begriffstitel**: (z. B. `"HER2/neu"`, `"cyanide"`).
   * **Definition**: Kompakte medizinische Kurzerklärung des Begriffs.
   * **Bilder-Karussell**: Scrollbare, hochauflösende histologische/pathologische Abbildungen oder Schemata direkt im Pop-up mit seitlichen Pfeiltasten (V21, V29).
   * **Navigations-Pfad**: Blauer Direkt-Link zur passenden Stelle in der Online-Bibliothek (z. B. `"Breast cancer -> Diagnostics"`) (V1, V5, V21, V29).
3. **Integriertes Lexikon-Seitenpanel (AMBOSS Viewer beta)**:
   * Schiebt sich auf der rechten Seite direkt im Anki-Programmfenster auf. Es rendert den vollständigen, originalen AMBOSS-Fachartikel inklusive Gliederung und Toggles (V17, V29).
4. **Zwei-Wege-Sync Widget (Anki-Startseite)**:
   * Widget auf der Anki-Startseite zeigt automatisch Qbank-Sitzungen an, die exakt zu den kürzlich gelernten ("matured") Anki-Karten passen (V17).

#### Knöpfe und Gesten
* **Gestensteuerung / Shortcuts**: Pop-ups und das Seitenpanel lassen sich vollständig über Tastatur-Shortcuts oder Controller-Tasten (Gamepad-Mapping) steuern (z. B. `Option+F` für nächstes Pop-up, `Option+A` für Seitenleiste) (V29).
* **Breite anpassen**: Die vertikale Trennlinie zwischen der Anki-Lernkarte und dem AMBOSS-Viewer-Panel lässt sich per Maus stufenlos verschieben (V29).

#### Weg dorthin
* **Mouseover-Geste**: Einfaches Bewegen des Mauszeigers über einen unterstrichenen Begriff auf einer geöffneten Anki-Lernkarte (V1, V5, V21, V29).

#### Unterschiede der Apps
* **AMBOSS (Nr. 1)**: Bietet ein hochentwickeltes, tiefintegriertes Add-on für Anki (Zwei-Wege-Synchronisation zwischen Kartenauswahl im Anki-Browser und Qbank-Sitzungen) (V17, V21, V29).
* **UpToDate (Nr. 2)**: Listet im Web-Konto den Link `"UpToDate for Anki Add-On"`, eine direkte Funktion wird in den Videos jedoch nicht gezeigt (V39).
* **Medscape (Nr. 3)**: Bietet keine Anki-Anbindung.

#### Belege
* V1 (00:58), V4 (00:00), V5 (02:55), V6 (04:57), V13 (04:35), V17 (22:05), V21 (00:02), V29 (00:12).

---

### B11: Interaktive Medien (Visualizer)

#### Zweck
Anschauliche Visualisierung und spielerische Abfrage komplexer anatomischer, histologischer und radiologischer Befunde direkt im Lernkontext.

#### Inhalt von oben nach unten
1. **Röntgenbild- & CT-Viewer mit Overlays**:
   * Radiologisches Graustufenbild (z. B. Becken, Thorax bei Pneumonie oder Appendizitis) (V18, V25, V30).
   * Button **`"OVERLAY"`**: Schaltet eine farbige (grün/blau schattierte) Maske ein, die pathologische Areale (z. B. Frakturen, Infiltrate oder epidurale Hämatome) exakt nachzeichnet und visuell hervorhebt (V1, V5, V11, V14, V17, V18, V22, V25, V28, V30, V32, V33).
2. **Histologie- & Mikroskopie-Bilder (Smart Zoom)**:
   * Hochauflösendes histologisches Gewebepräparat mit roten Stecknadeln ("Landmarks") an pathologischen Schlüsselstellen (V1, V13, V22, V30).
   * Klick auf eine Stecknadel öffnet eine Textbox mit Erklärungen (z. B. `"Sclerotic glomerulus"`) (V1, V30).
   * Button **Pin-Auge-Symbol**: Blendet alle Markierungsnadeln aus, um das Gewebe im "Selbttest-Modus" zu mikroskopieren (V30).
3. **Interaktives 3D-Anatomiemodell (z. B. Schädel)**:
   * Dreidimensionales, zoombares Knochenmodell (V6, V30).
   * Klicks auf Knochen markieren diese grün und blenden die Bezeichnung ein (z. B. `"Frontal bone"`) (V30).
   * **Schnittwerkzeug (Schere)**: Ermöglicht das virtuelle Wegschneiden von Strukturen zur Freilegung tieferer Schichten (V30).
4. **CT-Schichtbild-Scroller (Schnittbilddiagnostik)**:
   * Schnittbildaufnahme mit einem vertikalen Schieberegler auf der rechten Seite, um stufenlos durch alle axialen Gewebeschichten ("Slices") zu scrollen (V6, V12, V30).
   * **Messwerkzeug (Lineal)**: Erlaubt das präzise Einzeichnen von Distanzlinien im CT-Bild zur Vermessung in Zentimetern und Winkeln (V30).

#### Knöpfe und Gesten
* **START QUIZ / Illustrations- und Tabellenquiz**: Blendet in Grafiken oder Tabellen alle Beschriftungen aus und fragt diese interaktiv ab (V13, V17).
* **Zoom-Geste**: Stufenloses Zoomen in Gewebepräparate oder CT-Bilder per Mausrad, Pinch-Geste auf dem iPad oder über die Plus-/Minus-Tasten (V12, V13, V28, V30).

#### Weg dorthin
* **1 Klick** direkt auf das Bild-Vorschaubild (Thumbnail) innerhalb eines Artikels (B3) oder einer Qbank-Frage (B5) (V13, V14, V22, V28, V30).

#### Unterschiede der Apps
* **AMBOSS (Nr. 1)**: Bietet hochentwickelte Eigenentwicklungen mit interaktiver Messsensorik, stufenloser Mikroskopie-Simulation und vollständigen 3D-Modellen (V6, V30).
* **UpToDate (Nr. 2)**: Stellt Bildgrafiken, Tabellen und Behandlungsalgorithmen in einem separaten Raster-Tab `"Graphics"` links neben dem Fachartikel dar, jedoch ohne freie 3D- oder Scroller-Interaktionen (V39, V40).
* **Medscape (Nr. 3)**: Einfache, statische Bildanzeige im Monographie-Menü unter `"Images"` (V47).

#### Belege
* V1 (02:08), V6 (43:50), V7 (09:47), V11 (03:51), V12 (00:36), V13 (09:52), V14 (01:04), V17 (08:20), V18 (12:45), V22 (02:02), V25 (01:52), V30 (06:09), V32 (12:47), V33 (13:38), V43 (03:31).

---

### B12: KI-Modus (AI Search Chat)

#### Zweck
KI-gestützte, fehlertolerante Beantwortung komplexer medizinischer Fragestellungen durch direkte Abfrage verifizierter Systemdatenbanken inklusive Belegnachweis.

#### Inhalt von oben nach unten
1. **Modus-Header**:
   * Dunkelgrüner Hintergrund mit dem animierten Logo `"AMBOSS AI Mode"` (V26) bzw. das Omni-AI-Interface (V27).
2. **Such- / Chateingabe**:
   * Zentrales Textfeld mit leuchtendem Rahmen und grünem Sende-Pfeil (V26).
   * Dropdown-Menüs über der Eingabe zur Auswahl der Datenverbindung und des Modells (z. B. `"BigQuery Demo"`) (V27).
3. **Transparente Lade-Zustände**:
   * Rotierender Ladekreis mit Status-Updates: `"Stelle Informationen aus AMBOSS-Kapiteln zusammen..."` und `"Optimiere die Antwort..."` (V26) bzw. Retry-Meldung: `"The first thing I tried didn't quite work. Please wait a little while I try again..."` (V27).
4. **Strukturierte Antwort (Auf einen Blick)**:
   * Ausgabe der Antwort in knappen Bulletpoints und übersichtlichen Tabellen (V26).
   * **Inline-Zitate**: Jedes medizinische Statement ist mit einem hellblauen klickbaren Kasten **`[AMBOSS-Kapitel]`** verknüpft (V26).
5. **Smarte Vorschläge (Auto-Vorschläge)**:
   * Anklickbare Buttons für Folgefragen (z. B. `"what should I ask next"`), falls die vorherige Abfrage nicht zum aktuellen Lernbereich passt (V27).

#### Knöpfe und Gesten
* **Toggle Results**: Umschalter wechselt direkt zwischen der grafischen Diagramm-Ansicht (`"Chart"`) und den tabellarischen Rohdaten (`"Results"`), um Berechnungen manuell zu prüfen (V27).
* **Quellen-Vorschau**: Klick auf ein Inline-Zitat öffnet ein kleines Tooltip-Fenster (`"AMBOSS - Hypothyreose"`) mit einer Voransicht der Quelle, ohne die Suchseite zu verlassen (V26).

#### Weg dorthin
* **1 Klick** ab Dashboard: Klick auf den Reiter `"AI Mode"` in der oberen Navigationsleiste (V6) bzw. Eingabe von `"/chat"` in der URL-Zeile (V27).

#### Unterschiede der Apps
* **AMBOSS (Nr. 1)**: Bietet eine voll integrierte, quellenbelegte KI-Lösung, die ausschließlich auf der eigenen, fachärztlich geprüften Bibliothek aufbaut und Halluzinationen verhindert (V6, V26). Zudem gibt es ein Custom GPT-Modell `"AMBOSS Medical Knowledge"` im ChatGPT Store (V17).
* *Vergleichssystem "Omni"*: Das in Video 27 gezeigte BI-Analysetool entscheidet selbstständig über das beste Ausgabeformat (Auto-Viz, z. B. KPI-Kachel oder Liniendiagramm) (V27).

#### Belege
* V6 (19:15), V17 (25:54), V26 (00:00), V27 (00:08).

---

### B13: Wechselwirkungsprüfung (Drug Interactions)

#### Zweck
Systematischer Abgleich mehrerer verordneter Arzneimittel auf gefährliche chemisch-pharmakologische Wechselwirkungen am Point-of-Care.

#### Inhalt von oben nach unten
1. **Eingabemaske**:
   * Textfeld `"Enter Item Name"` mit Autocomplete-Suchfunktion (schlägt bereits ab dem 3. Buchstaben passende Freifeld-Wirkstoffe und Handelsnamen vor) (V43, V45, V46).
2. **ITEM LIST (Artikelliste)**:
   * Übersicht aller hinzugefügten Medikamente (z. B. `"Warfarin"`, `"Aspirin"`, `"Grüner Tee"`, `"Isotretinoin"`) jeweils mit einem blauen `"X"`-Löschsymbol (V43, V45, V46).
3. **Risiko-Legende / Ampelsystem**:
   * Farbige Risikobewertungsskala am oberen Rand:
     * **Rotes X**: `"Avoid combination"` (Kombination vermeiden)
     * **Orangenes D**: `"Consider therapy modification"` (Therapiemodifikation erwägen)
     * **Gelbes C**: `"Monitor therapy"` (Therapie überwachen)
     * **Hellgrünes B**: `"No action needed"` (Keine Maßnahme erforderlich)
     * **Dunkelgrünes/Blaues A**: `"No known interaction"` (Keine bekannte Wechselwirkung) (V42, V45, V46).
4. **Ergebnisliste (Results)**:
   * Tabelle aller riskanten Interaktions-Paare mit dem farbcodierten Buchstaben-Icon (z. B. `"D"`) und dem betroffenen Mechanismus (V45, V46).

#### Knöpfe und Gesten
* **Analyze / Analysieren**: Blauer Button startet den Berechnungsabgleich im Hintergrund (V43, V45, V46).
* **Clear List**: Button leert die gesamte Artikelliste mit einem Klick (V46).
* **Details öffnen**: Klick auf ein gelistetes Ergebnis öffnet die ausführliche Monografie mit `"Severity"` (Schweregrad), `"Reliability Rating"`, `"Patient Management"` (klinische Handlungsempfehlungen) und Literaturbelegen (V45, V46).

#### Weg dorthin
* **1 Klick** ab Dashboard: Klick auf die Kachel `"Interactions"` (Mobile App) oder den Reiter `"Drug Interactions"` in der Hauptmenüleiste (V42, V43, V45, V46).

#### Unterschiede der Apps
* **UpToDate (Nr. 2)**: Kooperiert mit der Fachdatenbank **Lexicomp** (V42, V43, V45). Bietet ein extrem detailliertes "Advanced"-Modul für klinische Empfehlungen (V40).
* **Medscape (Nr. 3)**: Bietet ein integriertes Tool `"Drug Interaction Checker"`, das direkt über die Startseite erreichbar ist (V47).

#### Belege
* V12 (00:14), V15 (00:40), V16 (02:34), V34 (00:43), V38 (00:49), V39 (04:13), V40 (07:33), V42 (02:49), V43 (02:19), V45 (00:54), V46 (02:01), V47 (00:02).

---

### B14: Medizinische Rechner (Calculators)

#### Zweck
Schnelle Berechnung und Bewertung klinischer Scores und Werteumrechnungen direkt am Patientenbett.

#### Inhalt von oben nach unten
1. **Kategorie-Auswahl**:
   * Registerkarten `"By Specialty"` (Sortierung nach Fachgebiet) und `"Alphabetical"` (Alphabetische Gesamtliste) (V40, V43, V46).
2. **Rechner-Suche**:
   * Suchfeld zur Eingabe des gesuchten Scores (z. B. `"apgar"`, `"4T score"`, `"Temperature conversion"`) (V43, V46).
3. **Interaktive Eingabemaske (Formular)**:
   * *Beispiel Apgar-Score*: Radio-Buttons für die 5 Kriterien (Herzfrequenz, Atmung, Muskeltonus, Hautfarbe, Reflexe) (V40).
   * *Beispiel Temperatur-Umrechnung*: Eingabefeld `"FROM"` (z. B. `38 °C`) und Ausgabefeld `"TO"` (z. B. `100.4 °F`) (V46).
4. **Dynamische Ergebnisanzeige**:
   * Echtzeit-Ausgabe des berechneten Scores directly unter dem Formular. Farbcodierung: Grün für unauffällige Werte (z.B. Apgar 7–10), Rot für kritischen Distress (z.B. Apgar 0–6) (V40).

#### Knöpfe und Gesten
* **Reset form**: Button leert alle Eingabefelder mit einem Klick für die nächste Patientenmessung (V40).

#### Weg dorthin
* **1 Klick** ab Dashboard: Klick auf den Reiter `"Calculators"` in der Menüleiste oder die Kachel auf dem Homescreen (V16, V40, V43, V46).

#### Unterschiede der Apps
* **UpToDate (Nr. 2) & Medscape (Nr. 3)**: Bieten hochentwickelte, in den Klinikalltag integrierte Rechnersammlungen für unzählige Scores direkt auf der Startseite (V16, V40, V43).
* **AMBOSS (Nr. 1)**: Listet `"Calculators"` im Clinical-Care-Menü auf (V6), bietet im Vorklinik-Modus jedoch keine prominenten Rechner-Kacheln auf der Startseite.

#### Belege
* V6 (04:47), V12 (00:46), V15 (00:40), V16 (02:34), V30 (02:07), V34 (00:43), V38 (00:49), V39 (07:21), V40 (05:20), V43 (03:48), V46 (01:10).

---

### B15: Bezahlseite & Shop

#### Zweck
Übersicht und Auswahl der verschiedenen Tarife, Upgrades, Campuslizenzen und Teststatus-Aktivierungen.

#### Inhalt von oben nach unten
1. **Trial-Status (Testphase)**:
   * Kachel `"Trial"`: Informiert über die Restlaufzeit der kostenlosen Testphase (z. B. `"trial valid from 14:24 04/05/2016 until 04/06/2016"` – zeigt 5 Tage Testzeit an) (V7, V8, V13, V32, V33).
2. **Gutscheincode-Eingabe (Aktivieren)**:
   * Kachel `"Activate Code"` / `"Freischaltcode einlösen"`: Textfeld `"ENTER YOUR UNIQUE CODE"` zur Eingabe von Gutscheinen oder Aktionscodes (z. B. `AMBOSS-KPJX-2W41-C1KM`) (V6, V7, V8, V13, V32, V33).
3. **Klinik- & Campuslizenz**:
   * Kachel `"Campus License"`: Dropdown-Menü `"Select your university campus"` zur kostenfreien Freischaltung über verknüpfte Universitätsschnittstellen (V7, V8, V13, V32, V33).
4. **Tariftabelle (Abonnement-Stufen)**:
   * **Plus-Tarif** (Unbegrenzte Bibliothek & unbegrenzte Fragen):
     * Option `"1 MONTH PLUS"`: $59.00 / Monat (V2).
     * Option `"3 MONTHS PLUS"`: $149.00 (V2).
     * Option `"12 MONTHS PLUS"`: $379.00 (V2) bzw. $365.00 (V32, V33).
   * **Standard-Tarif** (Unbegrenzte Bibliothek & 50 Qbank-Fragen pro Monat):
     * Option `"1 MONTH Standard"`: $9.99 / Monat (V2).
     * Option `"12 MONTHS Standard"`: $89.00 (V2) bzw. $45.00 (V32, V33).
   * **Sonder-Tarife / Einmalzahlungen**:
     * `"Student Life"` (Zahlung für das gesamte Studium): $1,199.00 einmalig (V6) bzw. $899.00 (V2).

#### Knöpfe und Gesten
* **Widerspruch & Neuregelung (Preise)**: 
  > **Widerspruch & Priorität (AMBOSS-Preise)**: Ältere Videos aus 2018 (V32, V33) listen Plus-Tarife ab $48/Monat. Video 2 (2020) zeigt Plus-Tarife ab $59/Monat. Das aktuellste Video 6 (Stand 2026) dokumentiert die gültige Preisstufe mit Jährlich $12.42/Monat (abgerechnet als $149.00/Jahr), Monatlich $19.99/Monat und Student Life einmalig $1,199.00. **Die 2026er Preise aus Video 6 gelten vor den älteren Preisangaben.**

#### Weg dorthin
* **1 Klick** ab Dashboard: Klick auf den Reiter `"Shop"` / `"Store"` in der Hauptnavigation oder über `"Account"` -> `"Zugang"` / `"Membership & licenses"` (V5, V6, V13, V32).

#### Unterschiede der Apps
* **AMBOSS (Nr. 1)**: Bietet ein zweistufiges Abo-Modell (Standard vs. Plus) und ist im Vorklinik-/Klinikbereich stark über Campuslizenzen organisiert (V13).
* **UpToDate (Nr. 2)**: Unterscheidet im Shop-Bereich zwischen `"Basic version"` und `"UpToDate Advanced"`, wobei Letzteres klinische Entscheidungspfade exklusiv freischaltet (V40).
* **Medscape (Nr. 3)**: Komplett kostenfrei nutzbar (`"for free"`), es existiert keine Bezahlschranke in der App (V47, V48).

#### Belege
* V1 (02:40), V2 (00:00), V5 (04:19), V6 (10:47), V7 (23:31), V8 (25:52), V11 (00:13), V13 (02:49), V18 (08:50), V21 (00:23), V25 (02:05), V32 (29:32), V33 (31:17), V39 (05:07).

---

## Wege (Arbeitsabläufe)

### Weg 1: Schnellrecherche & Artikelansicht (Point-of-Care-Suche)
* **Ziel**: Schnelles Auffinden und Lesen von Therapie-Empfehlungen bei einem akuten Krankheitsbild.
* **Ablauf**: 
  1. Start auf dem Dashboard (**B1**). Klick in das obere Suchfeld (Suchzeile aktiviert sich, Tastatur fährt hoch). [1 Klick]
  2. Eingabe des Begriffs (z.B. `"Stroke"` oder `"Diabetes"`). Automatische Dropdown-Vorschläge laden live.
  3. Klick auf den passenden Vorschlag (z.B. `"Stroke (Cerebrovascular accident)"`). Der Artikel (**B3**) öffnet sich direkt. [1 Klick]
  4. Im linken Outline-Verzeichnis auf `"SUMMARY"` oder `"Treatment"` klicken, um die detaillierten Stichpunkte zu lesen. [1 Klick]
* **Gesamtzahl der Klicks**: 3 Klicks.

### Weg 2: Qbank-Sitzung erstellen & im Lernmodus kreuzen
* **Ziel**: Erstellen einer kurzen Fragerunde zu einem schwachen Organsystem zur aktiven Wiederholung.
* **Ablauf**:
  1. Start auf dem Dashboard (**B1**). Klick auf das Qbank-Symbol in der Navigationsleiste. [1 Klick]
  2. Klick auf den Button `"Create a Session"`. Die Filtermaske (**B4**) öffnet sich. [1 Klick]
  3. Klick auf `"Systems"`, Auswahl von `"Nervous System"` im modalen Fenster, Bestätigung mit `"DONE"`. [2 Klicks]
  4. Auswahl des Schwierigkeitsgrads (z.B. Hämmerchen 2 und 3) und Eingabe von `"10"` im Feld `"QUESTION COUNT"`. [2 Klicks]
  5. Auswahl des Radiobuttons `"Study mode"` (Lernmodus) und Klick auf den grünen Button `"START"`. Die erste Frage (**B5**) lädt. [2 Klicks]
* **Gesamtzahl der Klicks**: 8 Klicks.

### Weg 3: Anki-Lernkarte mit Detailrecherche über das Add-on
* **Ziel**: Vertiefung von Detailwissen einer Anki-Karteikarte im AMBOSS-Lexikon ohne Programmwechsel.
* **Ablauf**:
  1. Start im externen Programm Anki (**B10**). Eine Karteikarte wird gelernt.
  2. Der Mauszeiger wird über einen blau/grün unterstrichenen Fachbegriff (z. B. `"Gram staining"`) bewegt. Ein Popup-Fenster mit einer Kurzdefinition und Bildern öffnet sich automatisch. [0 Klicks / Hover-Geste]
  3. Klick auf den blauen Navigationslink im Popup (z. B. `"General bacteriology -> Distinguishing characteristics"`). Das seitliche Lexikonpanel (**B3**) schiebt sich rechts im Anki-Fenster auf und rendert den vollständigen Artikel. [1 Klick]
  4. Mit der Maus den Schieberegler `"High-Yield"` in der Leiste des Panels anklicken, um den Text auf das Wesentliche zu komprimieren. [1 Klick]
* **Gesamtzahl der Klicks**: 2 Klicks.

### Weg 4: Medikamenten-Wechselwirkungs-Check am Point-of-Care
* **Ziel**: Überprüfung, ob zwei Medikamente (z. B. Warfarin und Aspirin) bei einem Patienten gemeinsam verordnet werden dürfen.
* **Ablauf**:
  1. Start auf dem Dashboard (**B1**). Klick auf die Kachel `"Drug Interactions"` / `"Interactions"`. Das Tool (**B13**) öffnet sich mit leerer Liste. [1 Klick]
  2. Klick in das Suchfeld `"Enter Item Name"`, Eingabe von `"warfarin"`. Klick auf den passenden Dropdown-Vorschlag. Das Medikament wird der Liste hinzugefügt. [2 Klicks]
  3. Erneuter Klick ins Suchfeld, Eingabe von `"aspirin"`. Klick auf den passenden Dropdown-Vorschlag. Das zweite Medikament wird hinzugefügt. [2 Klicks]
  4. Klick auf den blauen Button `"Analyze"`. Die Ergebnisseite lädt und zeigt das Warn-Icon `"D"` (Therapiemodifikation erwägen) an. [1 Klick]
  5. Klick auf das Ergebnis, um die detaillierte Monografie mit Management-Empfehlungen und Dosierungen zu lesen. [1 Klick]
* **Gesamtzahl der Klicks**: 7 Klicks.

### Weg 5: Klinischer Rechner für Neugeborenen-Apgar-Score
* **Ziel**: Schnelle Berechnung des Apgar-Scores direkt im Kreißsaal auf dem Smartphone.
* **Ablauf**:
  1. Start auf dem mobilen Dashboard (**B1**). Tippen auf die Kachel `"Calculators"` (Rechner). Die Suchliste (**B14**) öffnet sich. [1 Tipp]
  2. Klick in das Suchfeld, Eingabe von `"apgar"` und Tippen auf den Treffer `"Apgar score in newborns"`. Das Berechnungsformular lädt. [2 Tipps]
  3. Auswählen der 5 Kriterien über die Radio-Buttons (z. B. Herzfrequenz > 100, kräftiges Schreien, aktiver Tonus, rosiger Körper, Husten/Niesen). [5 Tipps]
  4. Der berechnete Score (z. B. `"9 Punkte"`) wird sofort grün markiert unter dem Formular angezeigt.
  5. Nach dem Notieren der Werte Klick auf `"Reset form"`, um den Rechner für den nächsten Einsatz zu leeren. [1 Tipp]
* **Gesamtzahl der Tipps**: 9 Tipps.

### Weg 6: Registrierung eines Accounts und Studienprofil-Einstellung
* **Ziel**: Erstmalige Anmeldung und Verknüpfung der App mit einer Campus-Lizenz.
* **Ablauf**:
  1. Start auf dem unregistrierten Web-Dashboard (**B1**). Klick auf den Button `"Register"` / `"Registrieren"` oben rechts. Das Formular (**B2**) lädt. [1 Klick]
  2. Ausfüllen der Pflichtfelder (Name, E-Mail, gewünschter Username und Passwort). [8 Klicks / Tipp-Aktionen]
  3. Klick auf das Dropdown `"Campus License"`, Eingabe und Auswahl der eigenen Universität (z. B. `"Aachen"`), um den Single Sign-On zu starten. [2 Klicks]
  4. Klick auf die Checkbox `"Nutzungsbedingungen akzeptieren"` und Klick auf den Button `"Submit"` / `"Registrierung absenden"`. [2 Klicks]
* **Gesamtzahl der Klicks**: 13 Klicks.

---

## Lücken

Die folgenden Bildschirme und Teilbereiche wurden in den vorliegenden Video-Auswertungen **nicht visualisiert** und stellen Dokumentationslücken dar:

1. **Interaktiver, schrittweiser Onboarding-Fragebogen bei Erstregistrierung (AMBOSS & UpToDate)**:
   * *Befund*: Es wird zwar die Profilkonfiguration unter `"Career & study profile"` (B2) gezeigt, ein interaktiver Onboarding-Pfad (z. B. geführte Einführungs-Bildschirme direkt nach dem ersten Login) fehlt jedoch in allen Videos.
2. **Kreditkarten-Zahlungsmasken und direkte Checkout-Prozesse**:
   * *Befund*: Der Einstieg in den Shop (B15) und die Tariftabellen werden gezeigt, der tatsächliche Bezahlvorgang (Eingabe von Zahlungsdaten, Bestätigungsdialoge der Banken) wird jedoch in keinem Video demonstriert.
3. **Globale Einstellungs- und Konfigurations-Bildschirme (AMBOSS & UpToDate)**:
   * *Befund*: Die Profilbearbeitung bei Medscape (V49) ist detailliert belegt. Bei AMBOSS und UpToDate wird der Bereich `"Account & Settings"` zwar in der Menüleiste gelistet (V6, V11, V13, V32), eine Live-Demonstration allgemeiner Systemeinstellungen (z. B. Benachrichtigungen, Dark-Mode-Umschalter, Offline-Speicherplatz-Verwaltung) fehlt jedoch vollständig.
4. **Interaktive Qbank-Fragenumgebung für Medscape**:
   * *Befund*: Während AMBOSS eine voll funktionsfähige Qbank zeigt, blendet Medscape in Video 19 unter `"Kreuzen"` lediglich ein statisches Fenster ein, das mit dem Stempel `"Bald verfügbar!"` blockiert ist. Eine echte Qbank von Medscape wird nicht gezeigt.

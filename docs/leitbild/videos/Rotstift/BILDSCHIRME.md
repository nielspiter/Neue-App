# Bildschirm-Katalog aus Videos: Rotstift

Grundlage: 45 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:39 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Bildschirm-Katalog der Hausaufgaben-Hilfe-Apps

Dieser Katalog dokumentiert die Benutzeroberflächen und Arbeitsabläufe der marktführenden Hausaufgaben-Hilfe-Apps (**Gauth**, **Photomath** und **Brainly**) basierend auf den vorliegenden maschinellen Videoauswertungen. Er dient als strukturelle und funktionale Vorlage für das UI/UX-Sollbild der App *Rotstift*.

**Ablage-Kontext:** `docs/leitbild/videos/Rotstift/`  
**Projekt-Zweig:** `claude/hausaufgaben-leitbild`  
**Soll-Stand:** 14.12.2026  

---

## Übersicht

Die folgende Matrix bietet eine systemübergreifende Übersicht aller dokumentierten Bildschirme der führenden Apps.

| Nr. | Bildschirm-Name | Zweck in einem Satz | Erreichbar über | Belege (Video-Nr.) |
| :--- | :--- | :--- | :--- | :--- |
| **B1** | Kamera-Startseite (Home / Scanner) | Erfassung von Aufgaben per Kamera für eine automatische KI-Lösung. | App-Start (Standard-Einstieg) | V4, V6, V7, V9, V11, V12, V14, V16, V17, V18, V19, V20, V21, V25, V27, V29, V31, V32, V33, V34, V35, V37, V38, V39, V40, V42, V43, V44, V45, V46, V47, V48, V49 |
| **B2** | Onboarding / Einstieg & Registrierung | Initiale Einrichtung der App, Erhebung von Nutzerdaten und visuelle Feature-Tour. | Erstmaliger App-Start nach der Installation | V19, V32, V34, V40, V46, V48, V49 |
| **B3** | Bildzuschnitt (Crop-Modus) | Manuelle oder automatische Eingrenzung des Fotos auf eine einzige Frage. | Nach Drücken des Kamera-Auslösers | V4, V5, V6, V7, V9, V11, V12, V14, V18, V19, V20, V21, V25, V27, V29, V31, V32, V33, V34, V35, V37, V38, V39, V40, V44, V45, V46 |
| **B4** | Lade- / Verarbeitungs-Bildschirm | Visualisierung des Rechen- und Texterkennungsfortschritts (OCR/KI). | Nach Bestätigung des Bildausschnitts | V4, V5, V6, V7, V10, V11, V12, V16, V20, V21, V29, V32, V34, V39, V45, V46 |
| **B5** | Klassenstufen-Abfrage (Grade Select) | Didaktische Anpassung des Schwierigkeitsgrades des Lösungswegs. | Nach Bildzuschnitt (nur Gauth) | V18, V29 |
| **B6** | Ergebnis-Ansicht (Standard KI-Lösung) | Anzeige der finalen Lösung inklusive strukturierter Rechen- und Erklärschritte. | Automatisch nach der Bildverarbeitung | V1, V2, V4, V5, V6, V7, V10, V11, V12, V14, V15, V16, V18, V20, V23, V25, V27, V29, V31, V32, V33, V34, V35, V37, V38, V39, V40, V43, V44, V45, V46, V47 |
| **B7** | Multimediale Lernhilfe (Study Feature) | Generierung von Study Guides, Flashcards und interaktiven Quizzes aus einem Scan. | Foto-Abgabe im Modus „Study“ | V9, V19, V21 |
| **B8** | Live Tutor & Whiteboard-Session | Interaktive Sprach-Erklärung auf einem dynamischen virtuellen Notizblatt. | Aufruf des Tutor-Modus / Experten-Buttons | V6, V7, V23, V28 |
| **B9** | Manueller Rechner & Einheitenkonverter | Händische Formeleingabe über eine mathematische Tastatur und Maßeinheiten-Wechsel. | Tippen auf Rechner-Icon im Hauptmenü | V16, V17, V18, V19, V20, V22, V27, V29, V31, V32, V33, V35, V44 |
| **B10** | Explore-Bereich (Lern-Tools) | Zugriff auf Buch-Zusammenfassungen, Schreib-Assistenten und Fokus-Timer. | Tippen auf „Explore“ in der Menüleiste | V8, V27 |
| **B11** | Verlauf & Lesezeichen (Q&A History) | Chronologische Archivierung aller bereits gelösten Aufgaben zum Wiederaufruf. | Über Profil oder Direkt-Icon auf Startseite | V4, V18, V20, V22, V29, V33, V34, V35, V40, V45 |
| **B12** | Profil & Einstellungen | Verwaltung des Accounts, Verfolgung von Rankings und täglichen Belohnungen. | Tippen auf „Profile“ in der Menüleiste | V4, V18, V19, V20, V29, V46, V49 |
| **B13** | Bezahlseite (Paywall) | Abschluss eines monatlichen, vierteljährlichen oder jährlichen Plus-Abonnements. | Klick auf „Upgrade“- oder „Unlock“-Schaltflächen | V4, V5, V19, V20, V31, V32, V33, V42, V46 |
| **B14** | In-App Hilfe-Center / Fehlerbehebung | Bereitstellung von FAQs, Kündigungsanleitungen und Fehlerbehebungs-Routen. | Hamburger-Menü -> Einstellungen / Support | V30, V42, V46 |

---

## Bildschirme

### B1: Kamera-Startseite (Home / Scanner)

*   **Zweck:** Zentrale Benutzeroberfläche zur Erfassung gedruckter oder handschriftlicher Aufgaben per Smartphone-Kamera.
*   **Inhalt von oben nach unten:**
    1.  *Android-/iOS-Systemstatusleiste:* Zeigt Uhrzeit, Netzwerk- und Akkustatus (V4, V6, V9, V17, V19, V20, V29, V31).
    2.  *Kopfzeilen-Menü:*
        *   **Gauth:** Links roter Geschenkkorb-Button `"Gift"` (V9, V19); mittig Suchleiste `"Search"` (V9, V19) oder umschaltbarer Schalter Kamera-Icon/`"Search"` (V21); rechts Galerie-Icon (V9, V21, V25) oder Verlaufssymbol oben links (V17, V18, V19).
        *   **Photomath:** Oben links Hamburger-Menü-Symbol (drei waagerechte Striche) (V11, V12, V16, V31, V32, V33, V34, V35, V38, V39, V42, V44); oben Mitte Lehrbuch-Icon (V33, V39) oder Slider-Umschalter `"Camera"`/`"Keyboard"` (V40); oben rechts Blitz-Symbol, Galerie-Import, Hilfe-Fragezeichen (V11, V12, V16, V31, V32, V33, V34, V35, V38, V39, V42, V44).
        *   **Brainly:** Oben links Logo-Schriftzug `"Brainly"`, rechts Profil-Avatar (V46); oder zentraler Sucher-Balken `"Type your question / See if it's already answered"` (V46).
    3.  *Kamerasucher (Livebild):*
        *   **Gauth:** Zentrales, feines, weißes Fadenkreuz `"+"` (V9, V14, V17, V18, V19, V21, V25, V27, V29). Kontextabhängige Text-Overlays: `"Ace your homework"` (V9, V19, V29) oder `"Snap your notes, study guides, or textbooks"` (V9, V19, V21).
        *   **Photomath:** Rechteckiger Sucherrahmen mit hervorgehobenen Ecken und feinem Kreuz `"+"` im Zentrum (V11, V12, V16, V31, V32, V33, V34, V35, V37, V38, V39, V44, V45). Darunter Textanweisung: `"Take a picture of a math problem"` (Mache ein Foto von einer Matheaufgabe) (V11, V12, V16, V31, V32, V33, V34, V35, V39, V42, V44, V45).
    4.  *Fächerwahl-Slider (horizontal wischbare Kategorien direkt über dem Auslöser):*
        *   **Gauth:** Modi: `"Study"` (Lernen), `"General"` (Allgemein), `"Math"` (Mathematik), `"History"` (Geschichte), `"Biology"` (Biologie), `"Physics"` (Physik), `"Economics"` (Wirtschaft), `"Chemistry"` (Chemie), `"Literature"` (Literatur), `"Translate"` (Übersetzen), `"Geometry"` (Geometrie), `"Language"` (Sprache) (V4, V6, V7, V9, V14, V17, V18, V19, V20, V21, V25, V27, V29).
        *   **Photomath / Brainly:** Keine Fächerwahl im Kameramodus vorhanden.
    5.  *Untere Steuerungsleiste:*
        *   **Gauth:** Links Galerie-Icon (V14, V17, V18, V19, V20, V21, V25, V27, V29); mittig großer, runder Auslöser-Knopf (wechselt Farbe/Symbol je nach Fach: `"Math"` = rot/lila mit `"Σ"`, `"Translate"` = blau mit `"A/文"`, `"Physics"`/`"Chemistry"` = lila mit Erlenmeyerkolben, `"Biology"` = grün mit Pflanze, `"Study"` = violett mit Buch) (V4, V6, V9, V14, V17, V18, V19, V20, V21, V25, V27, V29); rechts Mülleimer-Symbol (V4, V9, V19, V25), Taschenlampe (V17, V21, V27) oder Glühbirnen-Symbol (V20).
        *   **Photomath:** Links Button `"Calculator"` (Taschenrechner) (V11, V12, V16, V31, V32, V33, V34, V35, V37, V39, V44); mittig roter (V11, V12, V16, V32, V33, V34, V35, V37, V38, V39, V44) oder mintgrüner (V31) Auslöser-Knopf; rechts Galerie-Symbol und Blitz-Symbol (V11, V12, V16, V31, V32, V33, V34, V35, V39, V44) oder Verlauf-Icon (V33, V34, V35, V44).
    6.  *Haupt-Menüleiste (Tab-Bar ganz unten):*
        *   **Gauth:** 2 Reiter (`"Home"`, `"Profile"`, V4, V6, V7, V14, V17, V18, V19, V20, V25, V29); oder 4 Reiter (`"Home"`, `"Test Prep"`, `"Explore"`, `"Profile"`, V9, V21; bzw. `"Home"`, `"AI Course"`, `"Ask Gauth"`, `"Profile"`, V14); oder 3 Reiter (`"Home"`, `"Explore"`, `"Profile"`, V27); oder iOS 3 Reiter (`"Home"`, `"Tutor"`, `"Study"`, V23).
        *   **Brainly:** 3 Reiter (`"Home"` [Haus], `"Test Prep"` [Buch], `"Profile"` [Person], V46) oder 5 Reiter (`"Search"` [Lupe], `"Give Answer"` [Geschenkbox], `"Tutor"` [Doktorhut], `"Textbooks"` [Offenes Buch], `"Profile"` [Person], V47).
*   **Knöpfe und Gesten:**
    *   *Wischen auf dem Fächer-Slider:* Wechselt den KI-Erkennungskontext sowie das Design (Farbe/Symbol) des Auslösers (V17, V19, V20, V21).
    *   *Tippen auf Galerie-Symbol:* Öffnet die iOS-/Android-System-Foto-Mediathek (B2-Option) (V14, V17, V18, V21, V27, V29).
    *   *Tippen auf Auslöser-Knopf:* Macht ein Foto, friert den Bildschirm ein und öffnet B3 (Zuschnitt) (V4, V6, V7, V9, V14, V17, V18, V19, V20, V21, V25, V27, V29, V31, V32, V33, V34, V35, V37, V38, V39, V40, V44).
    *   *Tippen auf Taschenrechner-Button:* Wechselt direkt zu B9 (Manueller Rechner) (V16, V17, V27, V29, V31, V32, V33, V34, V35, V39, V44).
    *   *Tippen auf Profil-Reiter:* Wechselt zu B12 (Profil) (V4, V6, V14, V18, V19, V20, V21, V25, V27, V29, V46, V47, V49).
*   **Weg dorthin:** 0 Tipps (direkter App-Start).
*   **Unterschiede:**
    *   *Gauth (Nr. 1):* Integriert eine wischbare Fächerleiste direkt auf dem Scan-Screen (Ergonomie-Vorteil) und passt das Auslöser-Symbol dynamisch an das Fach an (z. B. lila Erlenmeyerkolben für Chemie).
    *   *Photomath (Nr. 2):* Extrem reduzierter Fokus; besitzt keine untere Menüleiste auf dem Haupt-Screen, sondern konzentriert sich rein auf den Kamerasucher und lagert sekundäre Funktionen in ein Hamburger-Seitenmenü aus.
    *   *Brainly (Nr. 3):* Die Kamera startet nicht direkt, sondern wird als Option `"Scan to solve"` bzw. `"SCAN & SOLVE"` auf einem Dashboard-Einstieg aufgerufen (V46, V47).
*   **Belege:** V4 (01:07), V6 (00:28), V7 (00:43), V9 (00:00), V11 (00:13), V12 (00:13), V14 (00:21), V16 (00:13), V17 (00:00, 01:31), V18 (00:39), V19 (00:19), V20 (00:27), V21 (00:06), V25 (00:03), V27 (00:20, 00:30), V29 (00:39), V31 (00:25), V32 (00:31), V33 (00:28), V34 (00:51), V35 (00:18), V37 (01:09), V38 (00:39), V39 (00:26), V40 (00:07, 00:17), V42 (00:08), V43 (00:30, 00:35), V44 (00:46), V45 (00:02), V46 (00:53), V47 (00:32), V48 (01:19), V49 (00:34).

---

### B2: Onboarding / Einstieg & Registrierung

*   **Zweck:** Initiale Abfrage persönlicher Daten (Alter, Land, Rolle) und optionale Erstellung eines Benutzerkontos bei der Erstinstallation.
*   **Inhalt von oben nach unten:**
    1.  *Gauth (V19):*
        *   Slide 1: `"Instant Answers"` (Sofortige Antworten), Text: `"Instant Answers – Snap and solve any homework with Gauth in seconds"`. Roter Button `"Continue"`.
        *   Slide 2: `"Top Accuracy"` (Höchste Genauigkeit), Text: `"Top Accuracy – Reliable solutions delivered by the most advanced AI"`. Balkendiagramm vergleicht Gauth (mit Krone und `"TOP"`) mit Standard-KI. Roter Button `"Continue"`.
        *   Slide 3: `"Master All Subject"` (Meistere alle Fächer), Text: `"Master All Subject – One app for every subject you need help with"`. Roter Button `"Continue"`.
        *   Slide 4: Systemabfrage für Berechtigungen: `"Allow Gauth to take pictures and record video?"` (Optionen: `"DENY"`, `"ALLOW"`).
    2.  *Photomath (V34, V40):*
        *   Slide 1: `"Welcome to Photomath"`. Frage: `"How old are you?"` mit Nummern-Eingabefeld. Rote Schaltfläche `"Next"`. Kleingedrucktes: `"Don't worry, you can use Photomath regardless of your age!"`.
        *   Slide 2: Frage: `"Which best describes you?"` (Auswahl-Tasten: `"Student"`, `"Parent"`, `"Teacher"`). Rote Schaltfläche `"Next"`.
        *   Slide 3 (Vorteils-Tour): `"Scan math problems for instant results"` / `"Visualize each step with Animated Tutorials"` / `"Compare solutions for popular textbook and word problems"`. Gelbe Badges `"FREE"` oder `"PLUS"`. Buttons: `"SKIP"` (links unten) und `"DONE"` (rechts unten).
    3.  *Brainly (V46, V48, V49):*
        *   Slide 1 (Land): `"Where are you from?"` (alphabetische Liste von Ländern zum Scrollen: `"United Kingdom"`, `"Angola"`, `"Argentina"`, etc.).
        *   Slide 2 (Einstieg): Logo, Text `"Brainly / Homework help, 24/7"`. Tasten: `"JOIN FOR FREE"` und `"Log in"`.
        *   Slide 3 (Optionen): `"Join Brainly / You must be 13 or older"`. Registrierungs-Schaltflächen: `"Sign up with Apple"`, `"Sign up with Google"`, `"Continue with Facebook"`, `"Sign up with email"`.
        *   Slide 4 (E-Mail-Einstieg): Eingabefeld `"Email"`, Button `"SIGN UP"`.
        *   Slide 5 (Username): `"First, we need to know what to call you"`. Eingabefeld vorausgefüllt mit E-Mail-Präfix (z. B. `"foxyttvids"`), Untertext `"Tap to change"`. Button `"NEXT"`.
        *   Slide 6 (Passwort): `"Next up, your password"`, Untertext: `"Pick 6-32 of your favorite characters."`. Passwortfeld mit Augensymbol, Button `"NEXT"`.
        *   Slide 7 (Profil): Dropdown `"United States"`, Feld `"Age"`. Button `"NEXT"`.
        *   Slide 8 (Rolle/AGB): `"Finally, tell us how you identify"`. Checkboxen: `"I’m a student"`, `"I’m a parent"`. Checkbox: `"I agree to the Terms of Use and Privacy Policy."` (muss aktiv angehakt werden). Button `"SIGN UP"`.
        *   Slide 9 (Verifizierung): Pop-up `"Check your inbox"`. Text: `"Tap the link in the email we sent you to confirm your account..."`. Button `"OK"`.
*   **Knöpfe und Gesten:**
    *   *Tippen auf „Continue“ / „Next“ / „NEXT“:* Führt zum nächsten Formularschritt.
    *   *Tippen auf „Sign up with Apple/Google/Facebook“:* Öffnet den jeweiligen System-OAuth-Dialog.
    *   *Aktivieren des AGB-Häkchens:* Schaltet den finalen Registrierungs-Button frei (V49).
*   **Weg dorthin:** Automatisches Laden beim ersten Öffnen der installierten App.
*   **Unterschiede:**
    *   *Gauth (Nr. 1) & Photomath (Nr. 2):* Verlangen für die grundlegende Nutzung *keine* Registrierung. Photomath erfragt lediglich Alter und Rolle, um direkt die Kamera freizugeben (Zero-Friction-Ansatz).
    *   *Brainly (Nr. 3):* Setzt eine harte Registrierungsschranke; erfordert zwingend Name, Passwort, Rolle, Alter und eine verifizierende E-Mail-Bestätigung vor der ersten aktiven Lösung (V46, V49).
*   **Belege:** V19 (00:00), V32 (00:23), V34 (00:20), V40 (00:09, 00:11), V46 (00:18), V48 (01:14), V49 (00:49).

---

### B3: Bildzuschnitt (Crop-Modus)

*   **Zweck:** Eingrenzung des aufgenommenen Fotos auf eine spezifische Aufgabe, um Störtexte von dicht bedruckten Buchseiten auszublenden.
*   **Inhalt von oben nach unten:**
    1.  *Kopfzeile (Hinweistext):*
        *   **Gauth / Brainly:** `"Crop just one question inside the frame"` (Schneide nur eine Frage im Rahmen aus / innerhalb des Rahmens zu) (V4, V5, V6, V7, V14, V18, V19, V20, V25, V27, V29) oder `"Crop one question inside the frame"` (V14).
        *   **Photomath:** `"Focus by adjusting the corners"` (Fokussiere durch Anpassen der Ecken) (V12, V32, V35) oder `"Crop by adjusting the corners"` (V34).
    2.  *Hauptbereich:* Das aufgenommene Foto mit einem darübergelegten, hellen oder gepunkteten rechteckigen Rahmen mit vier weißen/roten Eckmarkierungen (V14, V18, V19, V27, V31, V32, V33, V34, V35, V39, V44).
    3.  *Untere Kontrollzeile:*
        *   **Gauth:** Links Zurück- / Drehen-Symbol (V4, V14); mittig roter Bestätigungsknopf mit weißem Häkchen `"✓"` (V4, V14, V18, V20, V25, V27); rechts Zuschneiden- / Zurücksetzen-Symbol (V5, V14). Im Modus `"Study"` befindet sich rechts der rote Button `"Next >"` (V9, V19, V21).
        *   **Photomath:** Links Zurücksetzen- / Abbrechen-Symbol (V11, V35, V44); mittig roter Kreis mit Häkchen `"✓"` (V11, V44) oder rechts Drehen-Symbol (V11, V44). Bei V35 links grauer Button `"Cancel"` (Abbrechen) und rechts `"Solve"` (Lösen).
*   **Knöpfe und Gesten:**
    *   *Ziehen der Rahmenecken (Wischgeste):* Stufenlose manuelle Größenanpassung des Scan-Fensters auf dem eingefrorenen Bild (V14, V18, V20, V27, V29, V31, V32, V35, V44).
    *   *Tippen auf das Häkchen „✓“ / „Solve“ / „Next >“:* Bestätigt den Bildausschnitt und leitet das Bild an B4 (Ladebildschirm) weiter.
*   **Weg dorthin:** 2 Tipps ab Start (Kamera ausrichten -> Auslöser tippen).
*   **Unterschiede:**
    *   *Gauth (Nr. 1) & Photomath (Nr. 2):* Nutzen einen manuell verstellbaren Rahmen mit weißen oder roten Ecken. Photomath bietet in Tablet-Ansichten (V35) klar benannte Text-Tasten (`"Cancel"` / `"Solve"`), sonst fast identische UI-Muster wie Gauth.
    *   *Brainly (Nr. 3):* Verwendet eine automatische Zuschneide-Vorauswahl („Brainly crops it for you“), die der Nutzer optional manuell anpassen kann (V46).
*   **Belege:** V4 (01:49), V5 (05:22), V6 (01:01, 01:56), V7 (00:55), V9 (00:44), V11 (00:34), V12 (00:35), V14 (00:41), V18 (01:00), V19 (00:45), V20 (01:10, 03:19), V21 (00:35), V25 (00:40), V27 (01:00), V29 (00:46), V31 (00:30), V32 (01:09), V33 (00:28), V34 (00:56), V35 (00:38), V38 (00:12), V39 (00:30), V44 (00:46), V45 (00:02), V46 (01:42).

---

### B4: Lade- / Verarbeitungs-Bildschirm

*   **Zweck:** Überbrückung der Verarbeitungszeit und Visualisierung des Server-Uploads sowie der algorithmischen Formelerkennung.
*   **Inhalt von oben nach unten:**
    1.  *Gauth (V4, V6, V10, V20, V21, V29):*
        *   Zentrale Scan-Grafik oder ByteDance-X-Lade-Logo (V20, V21).
        *   Slogans: `"Brainpower in action"` (Gehirnschmalz in Aktion) (V4, V20) oder `"Answer is arriving shortly..."` / `"Arriving shortly..."` (Antwort kommt in Kürze...) (V6, V20).
        *   Fortschrittsanzeige bei Web-Uploads (V10): `"Uploading 17% ... 100%"` und `"Image uploaded."`.
        *   Modell-Fortschrittsliste (V29):
            *   `"Gauth AI solving capabilities"` (Modell-Logos: Gauth AI, Gauth Plus, GPT-4o, Gemini 1.5 Pro).
            *   `"Understanding the question"` (Schlüssel-Häkchen: Subject, Question Type, Key Concepts).
            *   `"Generating answer"`.
    2.  *Photomath (V11, V12, V16, V34, V39, V45):*
        *   Roter Splashscreen mit weißem Logo-Kreis (`"X ="`) und dem Schriftzug `"photomath"` (V11, V12, V16, V34, V39, V45).
    3.  *Brainly (V46):*
        *   Blaue Scan-Animation des Math Solvers (V46).
*   **Knöpfe und Gesten:** Keine (automatischer Übergang zur Ergebnisseite B6 nach ca. 4–6 Sekunden Verarbeitungszeit).
*   **Weg dorthin:** 3 Tipps ab Start (Kamera -> Auslöser -> Zuschnitt -> Bestätigung).
*   **Unterschiede:**
    *   *Gauth (Nr. 1):* Zeigt hochgradig informative Lade-Zustände an (genutzte Modelle, Fortschritt der Inhalts-Klassifizierung), was die gefühlte Wartezeit verkürzt.
    *   *Photomath (Nr. 2):* Nutzt eine schlichte, statische Brand-Ladekarte (Splashscreen).
*   **Belege:** V4 (01:51), V6 (01:58), V7 (02:01), V10 (00:43), V11 (00:12), V12 (00:12), V16 (00:11), V20 (01:22, 03:23), V21 (01:07), V29 (01:00), V34 (00:16), V39 (00:23), V45 (00:00), V46 (01:47).

---

### B5: Klassenstufen-Abfrage (Grade Select)

*   **Zweck:** Erfassung der Klassenstufe des Schülers unmittelbar nach der Foto-Bestätigung, um den didaktischen Erklärgrad der Lösung anzupassen.
*   **Inhalt von oben nach unten:**
    1.  *Überschrift:* `"Grade of the question"` (Klassenstufe der Frage) (V18, V29).
    2.  *Auswahloptionen (3 große Schaltflächen untereinander):*
        *   `"High school"` (Highschool/Oberstufe / Oberstufe) (V18, V29).
        *   `"College or university"` (College oder Universität) (V18, V29).
        *   `"Others"` (Andere) (V18, V29).
*   **Knöpfe und Gesten:**
    *   *Tippen auf eine Klassenstufe (z. B. „High school“):* Legt das Profil-Niveau für diese Abfrage fest und startet automatisch die Ladeanzeige B4.
*   **Weg dorthin:** 3 Tipps ab Start (Kamera -> Auslöser -> Zuschnitt -> Häkchen-Bestätigung).
*   **Unterschiede:** Dieses Feature wird in den Berichten exklusiv für Gauth dokumentiert (V18, V29); Photomath und Brainly überspringen diesen didaktischen Zwischenschritt im Standard-Scan-Fluss.
*   **Belege:** V18 (01:06), V29 (00:57).

---

### B6: Ergebnis-Ansicht (Standard KI-Lösung)

*   **Zweck:** Anzeige der berechneten mathematischen oder naturwissenschaftlichen Lösung mit detaillierten Rechenwegen und Erklär-Hintergründen.
*   **Inhalt von oben nach unten:**
    1.  *Kopfzeile:*
        *   **Gauth:** Zurück-Pfeil links, Titel `"Question"` (Frage), oben rechts Teilen-Icon und Speichern/Lesezeichen-Icon (V4, V7, V14, V18, V27, V29).
        *   **Photomath:** Zurück-Pfeil `"Solutions"`, oben rechts Teilen-Symbol (V12, V31).
    2.  *Aufgaben-Vorschau:* Bildbereich des zugeschnittenen Originalfotos der Frage (V4, V6, V7, V10, V14, V18, V25, V27, V29, V31, V32).
    3.  *KI-Modell-Wechsel (Modellauswahl-Reiter):*
        *   **Gauth:** Bereich `"AI Assistant"` mit horizontal wischbaren Modell-Reitern: `"Gauth AI"`, `"Gauth AI Pro"`, `"GPT-5.5"` (oder `"GPT-4o"`), `"Gemini 1.5 Pro"` (bzw. `"Gemini 3.1 Pro"`), `"claude-Opus"`, `"Grok-4"`, `"Ask Expert"` (V6, V7, V14, V23, V27, V29).
        *   **Photomath:** Reiter `"ANIMATED TUTORIAL"` mit gelbem `"PLUS"`-Badge (V11, V12, V31, V38, V39).
    4.  *Bereich „Answer“ (Endergebnis):*
        *   Prominente, fettgedruckte und rot markierte Darstellung der finalen Lösung (z. B. `"x = 31"`, `"x = 6"`, `"10 cm."`, `"x = -4/3"`) (V4, V6, V7, V10, V12, V14, V25, V27, V29, V31, V32, V35, V37, V38, V39, V40, V43, V44).
        *   Photomath bietet hier parallel `"Alternative Forms"` (Bruchdarstellung, gemischte Zahl, Dezimalzahl) (V12, V32, V35).
    5.  *Bereich „Explanation“ / „Solving Steps“ (Herleitung):*
        *   Nummerierte, textlich und formelhaft aufgeschlüsselte Rechenschritte (z. B. `"1. Factor the numerator"`, `"2. Simplify the expression"`, `"Step 1: Distribute the 3 across the terms..."`) (V1, V2, V4, V7, V10, V14, V25, V27, V29, V32, V35, V37, V38, V39, V40, V44, V45).
        *   **Gauth Pro:** Zuklappbarer Kasten `"Deep thinking"` (Tiefes Nachdenken) mit Sekundenanzeige (z. B. `"4s"`, `"5s"`) und dem Button `"See all"` zum Aufklappen des logischen Denkpfads der KI (V6, V23).
        *   **Photomath:** Lösungsschritte enthalten blaue Fragezeichen-Symbole `"Why"` (Warum?) für Regel-Popups (V11, V12, V31, V34).
        *   **Photomath Graph (unten):** Koordinatensystem `"GRAPH"` mit gezeichneten Funktionsgraphen und dem Button `"Explore Graph"` (V12, V31, V32, V35, V44).
    6.  *Bewertungs- und Feedback-Zeile:*
        *   `"Rate our service"` mit Daumen-hoch/Daumen-runter (V4, V6, V18, V20, V25) oder die Tasten `"Helpful"` / `"Unhelpful"` (V7, V10, V14, V23, V27, V29, V35).
    7.  *Tutor-Sicherheitsnetz:*
        *   Box `"Still feeling stuck? Send your question to an expert"` (Antwort ab 10 Minuten für die schwersten 5 % der Aufgaben) mit dem goldenen/roten Button `"Send to an expert PLUS"` bzw. `"Send to an expert"` (V4, V5, V6, V18, V20, V25).
    8.  *Permanente Chat-Eingabe (ganz unten):*
        *   **Gauth:** Eingabefeld `"+ Ask Gauth..."` / `"Ask a follow-up..."` / `"Confused? Ask follow-up..."` (V6, V7, V10, V14, V20, V23, V27).
        *   **Photomath:** Roter Button `"Show Solving Steps →"` (V11, V12, V16, V31, V32, V35, V44).
        *   **Brainly:** Label `"Verified answer • checked by experts"`, darunter die KI-Buttons `"Simplify / Explain it in easier words"` (Vereinfachen) und `"Expand / Add more detail and an example"` (Erweitern) (V46).
*   **Knöpfe und Gesten:**
    *   *Tippen auf ein alternatives KI-Modell:* Berechnet die Aufgabe in Echtzeit mit der gewählten Engine neu (V6, V7, V14, V23, V29).
    *   *Tippen auf das Lesezeichen-Symbol:* Speichert den Screen in B11 (Verlauf).
    *   *Tippen auf das Folgefragen-Eingabefeld:* Öffnet die Tastatur zur manuellen Texteingabe.
    *   *Tippen auf „Show Solving Steps“ (Photomath):* Öffnet die detaillierten Lösungsschritte.
*   **Weg dorthin:** Ca. 3-4 Tipps ab Start (Foto aufnehmen -> Zuschnitt -> Bestätigung).
*   **Unterschiede:**
    *   *Gauth (Nr. 1):* Ermöglicht das direkte Vergleichen verschiedener KI-Modelle (GPT, Gemini, Claude) auf ein und demselben Screen und bietet eine permanente Chat-Zeile am unteren Rand.
    *   *Photomath (Nr. 2):* Konzentriert sich auf visuelle Hilfsmittel wie automatische Graphen-Plots und „Why“-Buttons, um mathematische Regeln bei Berührung einzublenden.
    *   *Brainly (Nr. 3):* Verwendet von menschlichen Experten geprüfte Antworten und bietet dedizierte KI-Schalter, um den Erklärtext auf Knopfdruck zu vereinfachen oder zu verlängern (V46).
*   **Belege:** V1 (00:45), V2 (00:31), V4 (01:53, 02:52), V5 (01:27, 05:30), V6 (01:58, 02:01), V7 (00:58, 01:12), V10 (00:24, 00:46), V11 (00:40, 00:55), V12 (00:40, 00:49), V14 (00:48, 01:37), V15 (02:30), V16 (00:48), V18 (01:11, 01:21), V20 (01:27, 03:27), V23 (00:50, 01:06), V25 (00:43), V27 (01:11, 01:23), V29 (01:03, 01:29), V31 (00:39, 00:48), V32 (01:18, 02:27), V33 (00:57, 01:17), V34 (00:57, 01:09), V35 (00:44, 00:58), V37 (01:20, 01:50), V38 (00:16, 00:20), V39 (00:39, 00:48), V40 (00:25, 01:08), V43 (00:35, 00:39), V44 (01:10, 01:24), V45 (00:14, 00:16), V46 (01:11, 01:47), V47 (01:20).

---

### B7: Multimediale Lernhilfe (Study Feature)

*   **Zweck:** Vollautomatische Umwandlung von Notizseiten, Arbeitsblättern oder Dokumenten in strukturierte Zusammenfassungen, Karteikarten und Quizzes.
*   **Inhalt von oben nach unten:**
    1.  *Kopfzeile:* Titel `"Review"` (Überprüfung) (V9) oder `"Study"` (Lernen) (V21). Links Zurück-Pfeil, Mitte Miniatur des Quellfotos (`"1/1"`), rechts Drei-Punkte-Menü (V9, V21).
    2.  *AI Assistant Umschalt-Tabs:*
        *   `"Study Guide"` (Lernhilfe - standardmäßig aktiv) (V9, V19, V21).
        *   `"Flashcards"` (Lernkarten) (V9, V19, V21).
        *   `"Quiz"` (Test/Abfrage) (V9, V19, V21).
    3.  *Inhaltsanzeige je nach Tab:*
        *   **„Study Guide“:** Aufklappbare Text-Abschnitte (mit kleinen Pfeil-Symbolen `v`) (V21). Enthält strukturierte Gliederungen mit Emojis und Fettungen (V9, V21). Gezeigt am Beispiel von Henri Fayols Management-Prinzipien (V9).
        *   **„Flashcards“:** Automatisch generierte Karteikarten (z. B. `"Flashcards (6)"`) mit Vorderseite (Frage) und Rückseite (Definition/Antwort) zum Anklicken (V9, V19, V21).
        *   **„Quiz“:** Multiple-Choice-Fragen (z. B. `"Quiz (8)"` oder `"Quiz (12)"`) mit Optionen (A, B, C) (V9, V19, V21). Bei Auswahl einer Antwort färbt sich die Option rot (falsch) oder grün (korrekt) und blendet sofort die Kachel `"Explanation"` (Erklärung) ein (V9).
    4.  *Interaktive Schnellregler (unter dem Text):*
        *   `"Refine"` (Anpassen) – öffnet das Textfeld `"How should we regenerate this?"` für manuelle KI-Prompts (V9, V21).
        *   `"More detailed"` (Detaillierter) und `"More concise"` (Kompakter) als Schnellwahltasten zur Textlängen-Steuerung (V9, V19, V21).
    5.  *Eingabefeld ganz unten:* `"Ask follow-up..."` (Folgefrage stellen...) (V9, V19, V21).
*   **Knöpfe und Gesten:**
    *   *Tippen auf die AI Assistant-Tabs:* Wechselt das Ausgabeformat (Study Guide -> Flashcards -> Quiz) (V9, V19, V21).
    *   *Tippen auf eine Antwort-Option im Quiz:* Löst die Rot-/Grün-Validierung und die Erklärung aus (V9).
    *   *Tippen auf „More detailed“ / „More concise“:* Passt die Informationstiefe der KI-Zusammenfassung an (V9, V19, V21).
    *   *Tippen auf das Drei-Punkte-Menü oben rechts:* Öffnet ein Bottom-Sheet mit `"Share"` (Teilen) und `"Feedback"` (V9, V21).
*   **Weg dorthin:** 3-4 Tipps ab Start (Fächerleiste auf Modus "Study" stellen -> Foto schießen -> Bestätigen -> "Next >" tippen).
*   **Unterschiede:** Dieses Feature wird exklusiv für Gauth dokumentiert (V9, V19, V21). Brainly besitzt im Bereich "Test Prep" (V46) ein ähnliches Quiz-Generierungs-Verfahren aus PDFs, verzichtet jedoch auf die direkte Integration von Flashcards und Study Guides auf ein und demselben Ergebnis-Screen.
*   **Belege:** V9 (00:47, 00:58, 01:10), V19 (00:47), V21 (01:08, 01:30, 01:55).

---

### B8: Live Tutor & Whiteboard-Session

*   **Zweck:** Interaktive 1-zu-1-Erklärung komplexer Lerninhalte mithilfe einer gesprochenen KI-Stimme und eines animierten, handschriftlichen Whiteboards oder Vermittlung an einen menschlichen Experten.
*   **Inhalt von oben nach unten:**
    1.  *Einstiegs-Bildschirm (iOS, V23):*
        *   Oben links: Profilbild einer blonden Tutorin.
        *   Überschrift: `"Where shall we start today?"` (Wo sollen wir heute anfangen?).
        *   Auswahl-Cards (untereinander):
            *   `"Break down a tough topic"` mit Tortenstück-Emoji 🍰 (V23).
            *   `"Get ready for a test"` mit Raketen-Emoji 🚀 (V23).
            *   `"Walk through a problem"` mit Glühbirnen-Emoji 💡 (V23).
        *   Unten: Rotes Mikrofon-Symbol im Kreis, links daneben Tastatur-Symbol (V23).
    2.  *Whiteboard-Oberfläche (während der Session, V6, V7, V23, V28):*
        *   Statusanzeige: `"Preparing live session..."` (V6) oder `"Thinking it through"` / `"Preparing our session"` (V7).
        *   Zentrales Whiteboard: Schrittweise, handschriftliche Visualisierung mathematischer Formeln (z. B. `"Inverse Formula"`, `"1. Find Determinant"`, `"Key Concept"`) (V6, V7).
        *   Begleitender Text-Output der gesprochenen, weiblichen KI-Stimme, unterteilt mit Emojis und Bulletpoints (V7, V23, V28).
        *   Steuerungsleiste unten: Pause, Wiederholen, Spracheingabe-Umschalter, Mikrofon-Knopf (V7).
    3.  *Menschliche Experten-Überleitung (V6):*
        *   Status-Meldung: `"Inviting the best expert..."`.
        *   Ergebnisanzeige: Handschriftlicher Lösungsweg eines menschlichen Tutors (z. B. `"Oliver - 13.1k Answers"`) auf Karoblatt-Optik (V6).
*   **Knöpfe und Gesten:**
    *   *Tippen auf das Mikrofon-Symbol:* Aktiviert die Spracheingabe für mündliche Rückfragen des Nutzers (V7, V23, V28).
    *   *Tippen auf Pause / Wiederholen:* Steuert die Wiedergabe des KI-Sprechers (V7).
*   **Weg dorthin:** 2 Tipps ab Start (Tutor-Reiter in der Menüleiste wählen -> Thema anklicken / Aufgabe scannen).
*   **Unterschiede:**
    *   *Gauth (Nr. 1):* Bietet einen echten, sprachgesteuerten KI-Tutor mit dynamischem Whiteboard (V6, V7, V23, V28) sowie eine Online-Vermittlung an menschliche 24/7-Tutoren.
    *   *Photomath (Nr. 2):* Besitzt keinen interaktiven Tutor, bietet jedoch animierte, schrittweise gezeichnete Herleitungen („Animated Tutorials“) (V11, V12, V31, V37, V38, V39).
*   **Belege:** V6 (04:35, 06:11), V7 (01:52, 02:11), V23 (01:32, 01:45, 02:11), V28 (00:29).

---

### B9: Manueller Rechner & Einheitenkonverter

*   **Zweck:** Händisches Eintippen komplexer Formeln bei schlechter Kameraerkennung sowie Umrechnung physikalischer Maßeinheiten.
*   **Inhalt von oben nach unten:**
    1.  *Kopfzeile:*
        *   Titel `"Calculator"` mit dem Eingabe-Platzhalter `"Type a math problem..."` (V16, V17).
        *   Umschalt-Reiter am oberen Rand: `"Scientific"` (Wissenschaftlich - standardmäßig aktiv) und `"Converter"` (Konverter) oder `"Graphing"` (Grafisch) (V17, V19, V20, V22).
    2.  *Formel-Eingabefeld:*
        *   Formatiert Eingaben (z. B. Divisionen) in Echtzeit als mathematisch korrekten Bruch mit horizontalem Bruchstrich (V16).
        *   Blendet bei unvollständigen Formeln eine rote Warnung ein: `"Please enter a complete math problem so we can solve it!"` (V16).
        *   Ergebnis-Vorschau: Zeigt sofort ein schnelles Ergebnis unter `"Alternative Form"` (z. B. `"≈ -3.08292"`) (V16).
    3.  *Rechner-Funktionsleiste (über der Tastatur):*
        *   Symbole: `"abc"` (Wechsel zu Buchstaben), Uhr-Symbol (Rechner-Verlauf), Cursortasten (links/rechts), Löschtaste (V16).
    4.  *Rechner-Tastatur:*
        *   Tasten für komplexe mathematische Operationen (`sin`, `cos`, `tan`, `log`, `ln`, `nCr`, `nPr`, Potenzen, Wurzeln) und ein großes Ziffernpad (V17, V19, V20, V22).
    5.  *Einheitenumrechner (Konverter-Ansicht, V19, V20, V27):*
        *   Schaltfläche `"Select unit"` (Einheit auswählen) mit den scrollbaren Kategorien: `"Length"` (Länge), `"Area"` (Fläche), `"Volume"` (Volumen), `"Speed"` (Geschwindigkeit), `"Weight"` (Gewicht), `"Time"` (Zeit), `"Temp"` (Temperatur), `"Angle"` (Winkel), `"Acceleration"` (Beschleunigung) (V19, V20, V27).
        *   Zwei Eingabefelder für die Umrechnungsmaße (z. B. von `"mm"` in `"cm"`) samt virtuellem Nummernblock (V19).
    6.  *Roter Aktions-Button ganz unten:*
        *   `"Show Solution ->"` / `"Lösung zeigen ->"` oder roter `"Enter"`-Knopf (V16, V17, V44).
*   **Knöpfe und Gesten:**
    *   *Tippen auf „Converter“:* Wechselt in den Umrechner-Modus (V19, V20, V27).
    *   *Tippen auf „Graphing“:* Öffnet ein interaktives 2D-Koordinatensystem für mathematische Funktionen (V17, V18).
    *   *Tippen auf „Show Solution“:* Leitet die eingegebene Formel an die Standard-Ergebnisseite B6 weiter (V16).
*   **Weg dorthin:** 1 Tipp ab Start (Tippen auf `"Calculator"`-Knopf unten links, V11, V31, etc. oder zentrales Taschenrechner-Icon, V19).
*   **Unterschiede:**
    *   *Gauth (Nr. 1):* Bietet einen vollwertigen Einheitenkonverter (V19, V20, V27) und einen Koordinaten-Plotter (`"Graphing"`, V17). Der Rechner wird oft als zentraler Floating-Button in der Tab-Navigation platziert (V19).
    *   *Photomath (Nr. 2):* Platziert das Rechner-Symbol direkt auf dem Startbildschirm unten links neben dem Auslöser (V11) und bietet tiefgehende Notations-Optionen (z. B. Anpassung des Dezimaltrennzeichens Punkt/Komma oder der Schreibweise periodischer Dezimalzahlen, V33).
*   **Belege:** V16 (00:30), V17 (00:30, 00:38), V18 (02:17, 02:22), V19 (01:26, 01:30), V20 (02:07, 02:11), V22 (04:31, 04:32), V27 (01:42, 01:45), V29 (01:48), V33 (03:10), V44 (01:40).

---

### B10: Explore-Bereich (Lern-Tools)

*   **Zweck:** Integration produktivitätsfördernder Zusatzfunktionen wie Buch-Zusammenfassungen, eines KI-Schreib-Assistenten und eines Fokus-Timers.
*   **Inhalt von oben nach unten:**
    1.  *Kopfzeile:* Titel `"Explore"` (Entdecken) (V27).
    2.  *Bereich „Book Summary“ (Zusammenfassung):*
        *   Suchleiste: `"Search by book title, author"`.
        *   Kachel für Buchempfehlungen (z. B. `"Macbeth"` von William Shakespeare) mit der Schaltfläche `"Start reading"` (V27).
        *   Detailansicht `"Book Overview"` mit Kurzbeschreibung und den Modulen: `"Summary"`, `"Analysis"`, `"Quotes"`, `"Characters"`, `"Themes"`, `"Symbols"` (V27).
    3.  *Bereich „Writing Assistant“ (Schreib-Assistent):*
        *   Kacheln/Tabs: `"General"`, `"Outline"`, `"Essay"`, `"Modify"` (V27).
        *   Outline-Eingabemaske: Feld für Ideen-Eingabe, Button zum Anhängen von Fotos, Dropdown-Wahl für Typ (`"Type"`: `"Auto"`, `"Expository"`, `"Reflection"`) und Niveau (`"Proficiency Level"`: `"Foundation"`, `"Intermediate"`, `"Advanced"`) (V27).
    4.  *Bereich „Focus“ (Fokus-Timer) (V8, V27):*
        *   Große kreisförmige Timer-Uhr im Zentrum des Screens (V8, V27).
        *   Vertikales Scrollrad zur freien Zeiteinstellung der Lernsitzung von **5 Minuten bis zu 2 Stunden** (V27).
        *   Lofi-Musik-Anzeige (z. B. `"A cozy day"`) (V27).
        *   Animierte Grafik eines lernenden Mädchens mit dem Slogan: `"Let's keep working hard"` (V27).
        *   Kontrollleiste unten: Pause, Stopp und `"Next"` (Nächstes Lied) (V27).
*   **Knöpfe und Gesten:**
    *   *Vertikales Scrollen auf dem Zeitrad:* Stellt die Timer-Minuten ein (V27).
    *   *Tippen auf „Start reading“:* Öffnet das literarische Buchmodul (V27).
    *   *Tippen auf „Start Writing“ (Writing Assistant):* Startet den Generierungsprozess (V22).
*   **Weg dorthin:** 1 Tipp ab Kamera-Startseite (Tippen auf den Reiter `"Explore"` in der unteren Menüleiste, V27).
*   **Unterschiede:** Dieses Feature-Set wird exklusiv für Gauth dokumentiert (V8, V27). Photomath und Brainly weisen in den vorliegenden Berichten keine vergleichbaren Fokus-Timer oder Buch-Zusammenfassungstools auf.
*   **Belege:** V8 (02:23), V22 (04:05), V27 (02:08, 02:54, 03:17, 03:33).

---

### B11: Verlauf & Lesezeichen (Q&A History)

*   **Zweck:** Chronologische Auflistung und Verwaltung aller bisher gescannten Aufgaben für ein schnelles Wiederholen.
*   **Inhalt von oben nach unten:**
    1.  *Kopfzeile:* Titel `"Q&A History"` (Fragen- und Antworten-Verlauf) (V4, V18, V20, V22, V29) oder `"scanner history"` (V40, V45).
    2.  *Umschalt-Reiter (V29):* `"Search"` (Suche) und `"Writing"` (Schreiben).
    3.  *Chronologische Liste:* Sortiert nach Datum (z. B. `"Sept. 21"` oder `"2024-09-16"`) mit quadratischen Bildkacheln der gescannten Originalaufgaben und dem Text `"General solution"` (V18, V22, V29).
*   **Knöpfe und Gesten:**
    *   *Tippen auf eine Verlauf-Kachel:* Öffnet direkt die vollständige, bereits berechnete Schritt-für-Schritt-Lösung B6 (V29).
*   **Weg dorthin:**
    *   *Gauth:* 2 Tipps ab Start (Profil-Tab öffnen -> Menüpunkt `"Q&A history"` antippen) (V4, V18, V20, V22, V29).
    *   *Photomath:* 1 Tipp ab Start (Tippen auf Verlauf-Symbol unten rechts im Kamerabild, V33, V34, V35, V40, V45).
*   **Unterschiede:**
    *   *Gauth (Nr. 1):* Integriert den Verlauf im Profil-Tab (V18, V20) oder im PDF-Helper (V22) und stellt die Einträge als Bildkacheln dar.
    *   *Photomath (Nr. 2):* Bietet einen schnelleren Zugriff über ein direktes Verlauf-Symbol auf der Kamera-Startseite (V33, V34).
*   **Belege:** V4 (01:17), V18 (01:43, 02:01), V20 (03:37), V22 (02:58, 03:03), V29 (02:17, 02:18), V40 (01:38), V45 (00:02).

---

### B12: Profil & Einstellungen

*   **Zweck:** Verwaltung des Benutzerkontos, Einsicht in gesammelte Belohnungen und Aktivierung von Premium-Lizenzen.
*   **Inhalt von oben nach unten:**
    1.  *Profil-Header:*
        *   **Gauth / Brainly:** Graues Standard-Avatarbild, rechts der Benutzername (z. B. `"pepito124"` oder `"foxytechtips"`) und der Rang (z. B. `"BEGINNER"` / Anfänger) (V46, V49). Bei nicht angemeldeten Konten steht dort groß `"Sign in >"` (Anmelden) (V4, V18, V20, V29).
        *   Oben rechts: Einstellungs-Zahnrad-Symbol (V29).
    2.  *Plus-Upgrade-Banner:*
        *   **Gauth:** Orangefarbenes/lila Werbebanner mit Slogans wie `"PLUS Free trial - Subscribe for exclusive benefits / Unlock >"` (V18, V20, V29) oder `"Gauth PLUS 3-Day Free Trial / US$0 Upgrade"` (V4).
        *   **Brainly:** Blaues Banner `"LEARN MORE / Try Brainly Plus free for 7 days"` (V46).
    3.  *Feature-Vergleichstabelle (V4, V19, V20):*
        *   Gegenüberstellung von `"Free"` vs. `"PLUS"`. PLUS hat ein grünes Häkchen bei unbegrenzten Top-Modellen, schneller Verarbeitung und 24/7-Nachhilfe; Free hat an diesen Stellen einen grauen Strich.
    4.  *Menüliste (untereinander):*
        *   `"Q&A history"` (Fragen- und Antworten-Verlauf) (V18, V20, V29, V49).
        *   `"Reminder"` (Erinnerung) (V18, V20, V29).
        *   `"Feedback"` / `"Rückmeldung"` (V18, V20, V29, V49).
        *   `"Settings"` (Einstellungen) (V46, V49).
        *   `"My questions"` (Meine Fragen) (V46, V49).
    5.  *Gamification- & Referral-Bereich (unten):*
        *   **Gauth:** Bereich `"Daily reward"` (Tägliche Belohnung) – ein 7-Tage-Kalender-Grid mit Punkten (`"+5"`, `"+15"`) und dem pinken Button `"Check in"` (V29).
        *   **Gauth:** Bereich `"Invite friends. Free points"` – eine Skala von 1 bis 5 Einladungen mit dem Button `"Share"`, um einen Einladungscode (z. B. `"HQDHSK"`) zu generieren (V18, V20, V29).
        *   **Gauth:** Eingabefeld `"Input friend's code"` für einen 6-stelligen Code (V18).
        *   **Brainly:** Bereich `"NEXT RANK: HELPING HAND"` mit einem grünen Fortschrittsbalken (`"25/100 points"`), einem gelben Balken für `"0/0 brainliest answers"` und gesperrten Abzeichen-Icons (Badges) (V49).
        *   **Brainly:** Statistik-Spalten: `"25 POINTS"`, `"0 ANSWERS"`, `"0 THANKS"` (V49).
*   **Knöpfe und Gesten:**
    *   *Tippen auf „Sign in >“:* Leitet weiter zur Registrierungsseite B2.
    *   *Tippen auf „Unlock“ / „Upgrade“:* Öffnet die Bezahlseite B13 (V18, V20, V29, V46).
    *   *Tippen auf „Check in“:* Löst Punktegutschrift aus, öffnet das Pop-up `"Points received / +5 points"` mit Bestätigung `"Got it"` (V29).
    *   *Tippen auf „Share“:* Generiert den Einladungscode und öffnet das System-Teilungsmenü (V18).
*   **Weg dorthin:** 1 Tipp ab Kamera-Startseite (Reiter `"Profile"` bzw. `"Me"` in der unteren Navigation).
*   **Unterschiede:**
    *   *Gauth (Nr. 1):* Gamifiziert das Profil stark über tägliche Punktebelohnungen und ein Freunde-Werben-System (Referral), wodurch Premium-Lizenzen kostenlos freigespielt werden können.
    *   *Brainly (Nr. 3):* Nutzt ein Community-Rang-System (z. B. "Helping Hand"), Punkte-Guthaben und sammelbare Medaillen (Badges) (V49).
*   **Belege:** V4 (01:16), V18 (01:43), V19 (01:10), V20 (03:37), V29 (02:02, 02:03), V46 (03:45, 03:46), V49 (01:54).

---

### B13: Bezahlseite (Paywall)

*   **Zweck:** Abschluss eines Abonnements zur dauerhaften Freischaltung aller Pro-/Plus-Vorteile.
*   **Inhalt von oben nach unten:**
    1.  *Testphase-Ankündigung:*
        *   **Gauth:** `"PLUS Free trial - Subscribe for exclusive benefits"` (V20) oder `"Gauth PLUS 3-Day Free Trial"` (V4).
        *   **Photomath:** `"Try Plus for 7 days / Choose plan for after your first week"` (V31, V32, V42) oder `"Try Plus for ₹0.00"` (V33).
        *   **Brainly:** `"Try Brainly Plus free for 7 days / First-time users only"` (V46).
    2.  *Tarif-Auswahl (vertikal untereinander angeordnet):*
        *   **Gauth (Ägyptisches Pfund EGP, V20):**
            *   `"1 Month"`: `"EGP179.99/month"`.
            *   `"3 Months"`: `"EGP140.00/month"` (Gesamtpreis `"EGP419.99"`).
            *   `"12 Months"`: `"EGP95.83/month"` (Gesamtpreis `"EGP1149.99"`).
            *   *(US-Preise laut V5: Monthly $11.99, Quarterly $31.99, Annual $99.99)*.
        *   **Photomath (Britische Pfund £, V42):**
            *   `"12 months / £4.84 per month"` (Gesamtzahlung: `"£57.99"`), schwarzer Badge: `"Save 46%"` / `"Save 49%"`.
            *   `"6 months / £8.00 per month"` (Gesamtzahlung: `"£47.99"`).
            *   `"1 month / £9.99 per month"`.
            *   *(Andere Länder: Monthly $12.99 CAD bei V31, Annual ₱1,450.00 PHP bei V32, Annual ₹2,699.00 INR bei V33)*.
        *   **Brainly (V46):**
            *   Kacheln: `"Monthly"` (Billed once a month) und `"Yearly"` (Billed once a year).
    3.  *Kleingedruckter Hinweistext / AGB:*
        *   Gauth: `"Get 3 days free trial, then EGP419.99/quarter. Unlock 100 points immediately"` (V20).
        *   Photomath: `"Try Plus for NPR0.00"` / `"Try Plus for ₹0.00"` (V33, V42).
    4.  *Betriebssystem-Bezahldialog (Google Play / App Store System-Overlay, V32, V42):*
        *   Zeigt die verknüpfte Gmail-/Apple-Adresse und das Startdatum des Abos (z. B. `"Starting Jul 18, 2025"`, V32).
*   **Knöpfe und Gesten:**
    *   *Tippen auf eine Tarif-Kachel:* Markiert den ausgewählten Plan (V20, V42).
    *   *Tippen auf den Bezahl-Button („Try Plus...“ / „Unlock“):* Startet den Google Play/App Store-Zahlungsprozess (V32, V42).
*   **Weg dorthin:** 2 Tipps ab Start (Profil-Tab öffnen -> auf lila/orangefarbenes Plus-Banner tippen).
*   **Unterschiede:**
    *   *Gauth (Nr. 1):* Bietet eine kurze 3-tägige Testphase (V4, V19, V20) und schaltet sofort 100 Bonuspunkte für den Live-Tutorendienst frei.
    *   *Photomath (Nr. 2):* Bietet eine 7-tägige Testwoche (V31, V32, V33, V42) und wirbt intensiv mit prozentualen Ersparnis-Badges (z. B. „Save 46%“).
    *   *Brainly (Nr. 3):* Bietet ebenfalls eine 7-tägige Testphase exklusiv für Erstnutzer (V46).
*   **Belege:** V4 (01:16), V5 (06:34), V19 (01:10), V20 (03:39, 03:40), V31 (01:12, 01:28), V32 (02:04, 02:13), V33 (06:01), V42 (00:30, 00:31), V46 (03:49).

---

### B14: In-App Hilfe-Center / Fehlerbehebung

*   **Zweck:** Bereitstellung von FAQs, Kündigungsanleitungen und technischen Fehlerbehebungs-Pfaden bei App-Abstürzen.
*   **Inhalt von oben nach unten:**
    1.  *Photomath Hilfe-Center (V42):*
        *   Kategorie `"Photomath Plus"`, darunter Kündigungsartikel `"Cancel Photomath Plus subscription"` (V42).
        *   Getrennte Text-Reiter für Betriebssysteme: `"Android"` und `"iPhone & iPad"` (V42).
        *   *Dargestellter Android-Pfad:* Play Store -> Abonnements -> Auswählen -> „Abonnement kündigen“ (V42).
        *   *Dargestellter iOS-Pfad:* Einstellungen -> Apple-ID -> Abonnements -> Auswählen -> „Kündigen und bestätigen“ (V42).
    2.  *Gauth Android-System-Fehlerbehebung (V30):*
        *   Weg: Systemeinstellungen -> Apps -> `"Gauth"` -> Speicher -> `"Clear cache"` (Cache leeren) und `"Clear data"` (Daten löschen) (V30).
        *   Weg Deinstallation: App-Info -> `"Uninstall"` -> Play Store -> Suche `"gauth"` -> blauer Button `"Install"` (V30).
    3.  *Brainly Kündigungsanleitung (V46):*
        *   Detaillierte Demonstration des exakten iOS-Kündigungspfads, da das bloße Löschen der App das kostenpflichtige Abo nicht beendet (V46).
*   **Knöpfe und Gesten:**
    *   *Tippen auf den Reiter „Android“ oder „iPhone & iPad“:* Wechselt die dargestellte Text-Anleitung (V42).
*   **Weg dorthin:** 2-3 Tipps ab Start (Hamburger-Menü oben links öffnen -> `"Help center"` antippen -> Artikel auswählen, V42).
*   **Unterschiede:**
    *   Da In-App-Abonnements direkt über Apple/Google verwaltet werden, können die Apps das Abo nicht direkt per Knopfdruck beenden. Photomath (V42) und Brainly (V46) lösen dies, indem sie dem Nutzer bebilderte, bequeme Schritt-für-Schritt-Anleitungen direkt im In-App-Hilfe-Center bereitstellen.
*   **Belege:** V30 (00:21, 00:33, 01:07), V42 (00:18, 00:43, 00:51, 01:03), V46 (04:06).

---

## Wege

Die folgenden Klickpfade dokumentieren die wichtigsten Nutzungsabläufe vom App-Start bis zur gewünschten Aktion.

### Weg 1: Foto-Lösung mit Fächerwahl (Gauth Standard-Weg)
Kamera-Startseite (**B1**) $\rightarrow$ Fächer-Slider nach links wischen und Fach `"Math"` auswählen [**1 Geste**] $\rightarrow$ Kamera ausrichten und den roten `"Σ"`-Auslöser drücken [**1 Tipp**] $\rightarrow$ Bildzuschnitt-Bildschirm (**B3**) anpassen [**1 Geste**] $\rightarrow$ auf lila Häkchen-Button `"✓"` tippen [**1 Tipp**] $\rightarrow$ im Overlay Klassenstufen-Abfrage (**B5**) auf `"High school"` tippen [**1 Tipp**] $\rightarrow$ Ladebildschirm (**B4**) wird automatisch durchlaufen $\rightarrow$ Ergebnisseite (**B6**) öffnet sich automatisch.  
*   **Gesamtzahl der Interaktionen/Tipps:** **5 Tipps/Gesten**.

### Weg 2: Foto-Lösung (Photomath Standard-Weg)
Kamera-Startseite (**B1**) $\rightarrow$ Kamera ausrichten und den weißen Sucherrahmen an den Ecken ziehen, um die Aufgabe einzugrenzen [**2 Tipps/Gesten**] $\rightarrow$ den roten, runden Auslöser-Knopf drücken [**1 Tipp**] $\rightarrow$ die Ergebnisseite (**B6**) öffnet sich automatisch $\rightarrow$ auf die rote Schaltfläche `"Show Solving Steps"` tippen [**1 Tipp**] $\rightarrow$ detaillierte Rechenschritte ansehen.  
*   **Gesamtzahl der Interaktionen/Tipps:** **4 Tipps/Gesten**.

### Weg 3: Lernhilfe-Generierung aus Schulnotizen (Gauth „Study“-Modus)
Kamera-Startseite (**B1**) $\rightarrow$ Fächer-Slider auf den Modus `"Study"` wischen [**1 Geste**] $\rightarrow$ Kamera auf die handschriftlichen Notizen ausrichten und den lila Auslöser-Knopf drücken [**1 Tipp**] $\rightarrow$ im Vorschau-Bildschirm Bildzuschnitt (**B3**) kontrollieren und unten rechts auf den roten Button `"Next >"` tippen [**1 Tipp**] $\rightarrow$ Wartebildschirm (**B4**) wird automatisch durchlaufen $\rightarrow$ die Multimediale Lernhilfe-Ansicht (**B7**) öffnet sich im Tab `"Study Guide"`.  
*   **Gesamtzahl der Interaktionen/Tipps:** **3 Tipps/Gesten**.

### Weg 4: Manueller Rechner & Einheitenkonverter (Gauth)
Kamera-Startseite (**B1**) $\rightarrow$ auf das Taschenrechner-Symbol in der Mitte der unteren Hauptmenüleiste tippen [**1 Tipp**] $\rightarrow$ Manueller Rechner (**B9**) öffnet sich $\rightarrow$ oben auf den Reiter `"Converter"` tippen [**1 Tipp**] $\rightarrow$ Maßeinheiten-Konverter ist einsatzbereit.  
*   **Gesamtzahl der Interaktionen/Tipps:** **2 Tipps**.

### Weg 5: Manueller Taschenrechner (Photomath)
Kamera-Startseite (**B1**) $\rightarrow$ unten links auf den Button `"Calculator"` tippen [**1 Tipp**] $\rightarrow$ Manueller Rechner (**B9**) öffnet sich $\rightarrow$ mathematische Formel eintippen und auf die rote Schaltfläche `"Show Solution ->"` tippen [**1 Tipp**] $\rightarrow$ die Ergebnisseite (**B6**) öffnet sich.  
*   **Gesamtzahl der Interaktionen/Tipps:** **2 Tipps** (ohne Formeleingabe).

### Weg 6: Manuelle Frage in der Community veröffentlichen (Brainly)
Kamera-Startseite (**B1**) $\rightarrow$ auf die Dashboard-Schaltfläche `"Type your question"` tippen [**1 Tipp**] $\rightarrow$ Frage eintippen und Suche auf der Tastatur ausführen [**1 Tipp**] $\rightarrow$ da keine Lösung vorhanden, unten rechts auf das schwebende Plus-Symbol `"+"` tippen [**1 Tipp**] $\rightarrow$ im Formular auf den Button `"+ SUBJECT"` tippen [**1 Tipp**] $\rightarrow$ in der Liste nach unten scrollen und Fach `"Geography"` auswählen [**1 Tipp**] $\rightarrow$ auf den blauen Button `"ASK QUESTION"` tippen [**1 Tipp**] $\rightarrow$ im Punkte-Auswahlrad `"CHOOSE POINTS"` die Punkte einstellen und mit `"OK"` (Häkchen-Symbol) bestätigen [**1 Tipp**] $\rightarrow$ Frage wird im Forum hochgeladen.  
*   **Gesamtzahl der Interaktionen/Tipps:** **7 Tipps** (ohne Texteingabe).

### Weg 7: Tägliche Punkte-Belohnung einlösen (Gauth Gamification)
Kamera-Startseite (**B1**) $\rightarrow$ unten rechts auf den Reiter `"Profile"` tippen [**1 Tipp**] $\rightarrow$ Profilseite (**B12**) öffnet sich $\rightarrow$ im Bereich `"Daily reward"` auf den pinken Button `"Check in"` tippen [**1 Tipp**] $\rightarrow$ Punkte-Pop-up mit `"Got it"` bestätigen [**1 Tipp**] $\rightarrow$ Punkte werden gutgeschrieben.  
*   **Gesamtzahl der Interaktionen/Tipps:** **3 Tipps**.

### Weg 8: Plus-Abo kündigen über das Hilfe-Center (Photomath)
Kamera-Startseite (**B1**) $\rightarrow$ oben links auf das Hamburger-Menü tippen [**1 Tipp**] $\rightarrow$ im Seitenmenü auf `"Help center"` tippen [**1 Tipp**] $\rightarrow$ In-App Hilfe-Center (**B14**) öffnet sich $\rightarrow$ die Kategorie `"Photomath Plus"` durch Antippen ausklappen [**1 Tipp**] $\rightarrow$ auf den Kündigungsartikel `"Cancel Photomath Plus subscription"` tippen [**1 Tipp**] $\rightarrow$ detaillierte Kündigungsschritte für iOS/Android werden angezeigt.  
*   **Gesamtzahl der Interaktionen/Tipps:** **4 Tipps**.

---

## Lücken

Die folgenden Bildschirme und Teilbereiche wurden in den vorliegenden, maschinellen Video-Auswertungen **nicht oder nur unvollständig** abgebildet und stellen funktionale Lücken im vorliegenden Benchmark-Material dar:

1.  **Detaillierte App-Einstellungen (Settings):** Kein Video zeigt das eigentliche Einstellungs-Menü der Apps im Detail. Zwar werden die Menüpunkte `"Settings"` in den Seitenleisten (V18, V20, V42, V49) gezeigt, ein Klick darauf wird jedoch in keinem Video ausgeführt. Die exakten Konfigurationsoptionen (z. B. Datenschutz-Einstellungen, Benachrichtigungs-Optionen) bleiben unklar.
2.  **Erfolgreicher Kauf-Abschluss (Success-Screen):** Es wird zu keinem Zeitpunkt der vollständige Checkout-Prozess bis zum finalen Bezahl-Erfolgsbildschirm gezeigt. Die Videos enden stets auf der Tarifauswahl oder dem noch unbestätigten System-Bezahldialog (V32, V42). Der Übergang von "Zahlung ausgeführt" zur aktivierten Pro-/Plus-Benutzeroberfläche fehlt.
3.  **Aktiver Chatverlauf mit menschlichen Tutoren (Live Chat):** Die reale Echtzeit-Interaktion (Tippen von Nachrichten, Absenden, Empfang von Antworten) mit einem echten, menschlichen Experten in einem Chatfenster wird in keinem Video live vorgeführt. Es werden lediglich Wartebildschirme (V6) und nachträglich hochgeladene, statische Tutor-Lösungen (V6) gezeigt.
4.  **Google- / Apple-Anmeldeseiten (Credentials-Input):** Bei den Registrierungsflüssen (B2) wird zwar auf die Schaltflächen `"Sign up with Apple/Google"` getippt (V46, V49), die darauffolgenden Eingabemasken für Passwörter, Zwei-Faktor-Authentifizierungen oder Registrierungs-Codes werden in den Videos jedoch übersprungen, geschwärzt oder abgebrochen.
5.  **Offline-Modus:** Kein Video zeigt das Verhalten der Benutzeroberfläche bei fehlender Internetverbindung. Da die Texterkennungs- und Rechenoperationen meist serverseitig laufen, fehlen visuelle Informationen zu Offline-Meldungen, Retry-Buttons oder Offline-Zwischenspeicherungs-Dialogen.

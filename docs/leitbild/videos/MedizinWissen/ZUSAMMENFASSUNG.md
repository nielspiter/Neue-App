# Leitbild aus Videos: MedizinWissen

Grundlage: 35 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:17 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: App-Projekt „Medizin-Wissen“

**Ablage:** `docs/leitbild/videos/MedizinWissen/`  
**Projekt-Zweig:** `claude/medizinwissen-leitbild`  
**Letzter Stand der Auswertung:** 14.12.2026  

---

## Kurzurteil (3 Sätze)
Die analysierten Medizin-Wissen-Plattformen zeigen eine hochentwickelte Kombination aus einem fundierten, dynamisch anpassbaren digitalen Nachschlagewerk und einer hochgradig interaktiven Fragenbank (Qbank). Ein zentrales Qualitätsmerkmal ist das nahtlose "Cross-Linking", das Theorie und Praxis über Splitscreen-Ansichten, bildschirmfüllende radiologische Befund-Overlays und automatisierte Anki-Schnittstellen fehlerfrei miteinander verknüpft. Das System fungiert durch rollenbasierte Modi (wie "Student" und "Clinician") sowohl als hocheffizientes Werkzeug zur Prüfungsvorbereitung als auch als mobiler Point-of-Care-Begleiter im Klinikalltag.

---

## Menüleiste

Die Navigationsstruktur hat über die Jahre eine wesentliche Entwicklung vollzogen. Während in der älteren Desktop-Web-Version ein horizontales Kopfmenü Standard war, etablierte sich in neueren Fassungen eine vertikale, linke Seitenleiste. 

*Widerspruch & Abwägung:* Video 22 (Fassung 2014) zeigt eine obere, horizontale Menüleiste mit 7 Reitern. Alle neueren Videoauswertungen (u. a. Video 1, 5, 11, 13, 17, 18, 25, 30, 32, 33) zeigen eine linke, vertikale Seitenleiste. Gemäß dem Auftrag gilt die neuere Fassung: Die vertikale linke Seitenleiste wird als Standard-Layout definiert.

### Globale Hauptnavigation (Web-Desktop)

| Position | Name original | Name deutsch | Inhalt | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- |
| Seitenleiste (oben) | `Overview` / `Home` / `Übersicht` | Übersicht / Startseite | Dashboard, Schnellzugriffe, Verlauf der Sitzungen, personalisierter Erfolgs-Donut | Video 5 (01:02), Video 13 (00:54), Video 17 (02:24), Video 18 (08:50) |
| Seitenleiste (Mitte) | `Study plans` / `Lernpläne` | Lernpläne | Vorgefertigte Examens-Lernpläne, Semester-Lernpläne, individueller Lernplan-Generator | Video 1 (01:20), Video 13 (03:49), Video 17 (02:24) |
| Seitenleiste (Mitte) | `Library` / `Knowledge Library` / `Bibliothek` | Bibliothek / Enzyklopädie | Nachschlagewerk, strukturiert nach Vorklinik/Klinik/Fächern; Untermenüs für Artikel und Videos | Video 1 (01:20), Video 11 (00:13), Video 13 (03:52), Video 30 (00:28) |
| Seitenleiste (Mitte) | `Qbank` / `Fragen` | Fragenbank | Sitzungserstellung ("Create a Session"), bisherige Fragensitzungen, Kreuz-Verlauf | Video 1 (01:20), Video 13 (03:56), Video 17 (02:24) |
| Seitenleiste (Mitte) | `Analysis` / `Auswertung` | Analyse / Statistiken | Erfolgsquoten-Verlauf, Kreisdiagramme zum Antwortprofil, IMPPact-basierte Lernempfehlungen | Video 1 (01:20), Video 11 (00:13), Video 13 (03:59), Video 17 (02:24) |
| Seitenleiste (Mitte) | `Shop` / `Store` | Shop | Abonnements, Upgrade-Möglichkeiten, Zusatz-Lizenzen | Video 1 (02:40), Video 2 (03:55), Video 13 (04:01) |
| Seitenleiste (unten) | `Account` | Konto | Profil- und Studienschwerpunkt-Einstellungen, Code-Aktivierung, Campus-Lizenzen | Video 5 (01:02), Video 11 (00:13), Video 13 (04:01) |
| Seitenleiste (unten) | `Help Center` / `Kontakt & Info` / `Help & privacy` | Hilfe & Rechtliches | Support-Formular, Hilfe-Datenbank, Datenschutzerklärung | Video 1 (01:20), Video 13 (04:01), Video 30 (00:28) |

### Modusspezifische Menüstrukturen (Neuere Fassungen)
In der neuesten Version (Video 6, Stand 2026; Video 30, Stand 2024) existieren zwei getrennte Benutzeroberflächen-Welten, die über einen globalen Kopf-Umschalter gesteuert werden:
*   **Bereich „Learning“ (Lern-Modus):** Enthält die Reiter *Overview, AI Mode, Qbank, Analysis, Score predictor, Study plans & courses, Library* (Video 6 bei 03:07).
*   **Bereich „Clinical Care“ (Klinik-Modus):** Enthält die Reiter *Overview, AI Mode, Library, Drugs, Quick guides, Flowcharts, Calculators* (Video 6 bei 04:47 / 18:10).

---

## Startseite (von oben nach unten)

### Desktop-Web-Interface (Lern-Modus)
1.  **Kopfzeile (Top Bar):** 
    *   Links: Logo-Schaltfläche mit integriertem Dropdown-Moduswähler („Student“ vs. „Clinician“ [Video 17, 03:32] oder „Vorklinik und Physikum“ vs. „Klinik und 2. STEX“ vs. „Ärztin/Arzt“ [Video 13, 01:38]).
    *   Mitte: Breites horizontales Suchfeld mit dem Platzhalter „Krankheiten, Arzneimittel, Stichwörter suchen...“ / „Search diseases, drugs, keywords...“ [Video 13, 04:08; Video 17, 04:01].
    *   Rechts: Profil-Icon mit Benutzernamen, Lizenzstatus und Schnellknopf „Log out“ [Video 6, 03:07; Video 33, 05:00].
2.  **Hauptbereich links (Zweidrittel-Breite):**
    *   *News-Feed (nur DE-Version):* Kacheln für neue Features, Podcasts und Aktualisierungen (z. B. „Anki - Lernen mit digitalen Karteikarten“) [Video 13, 04:24; Video 19, 01:01].
    *   *Sektion „Meine Qbank-Sitzungen“ / „Latest sessions“:* Eine tabellarische Auflistung der letzten Kreuz-Sitzungen mit den Spalten: Sitzungsname, Erstellungsdatum, Fortschrittsbalken (rot-grün visualisiert) und einem grünen Aktions-Button („Fortsetzen“ / „Resume“ / „Ansehen“) [Video 2, 03:56; Video 13, 04:50; Video 17, 03:59; Video 33, 05:00].
    *   *Sektion „Zuletzt gelesen“ / „Recently viewed articles“:* Direktlinks zu den letzten geöffneten Fachartikeln und Medien-Inhalten [Video 6, 04:25; Video 13, 04:38; Video 17, 02:18].
3.  **Rechte Spalte (Eindrittel-Breite):**
    *   *Widget „Study analysis“ (Lernanalyse):* Ein Donut- oder Kreisdiagramm, das die Erfolgsquote (z. B. „88% CORRECT + USING HINTS“) und die absolute Anzahl beantworteter Fragen im Verhältnis zum aktuellen Lernziel visualisiert [Video 6, 04:29; Video 17, 02:22].
    *   *Aktionsschaltfläche:* Ein grüner, prominenter Button „Fragensitzung erstellen“ / „Create a question session“ [Video 6, 04:29; Video 17, 03:59].
    *   *Werbe-/Info-Widget:* Temporäre Kampagnen-Banner (z. B. „Refer a Friend!“ [Video 32, 04:14]) oder eine grafische Dekoration (z. B. Kaffeetassen-Illustration [Video 7, 03:40]).

### Mobile Smartphone-App (Klinik-Modus / UpToDate-Muster)
*Widerspruch & Abwägung:* Während AMBOSS mobil zwei getrennte Apps für „Wissen“ und „Kreuzen“ nutzt (Video 13, 34:55), setzt das UpToDate-Schnittstellendesign (Video 16, 37) auf eine integrierte App mit starkem Suchfokus.
1.  **Header:** Name des Nutzers, CME-Zähler (medizinische Fortbildungspunkte) links, Hamburger-Menü rechts [Video 16, 02:28; Video 37, 00:16].
2.  **Mitte:** Zentrales, großes Suchfeld „Search UpToDate“ mit Mikrofon-Symbol für die direkte Sprachsuche [Video 16, 02:28; Video 37, 00:16].
3.  **Klinische Werkzeuge („Clinical Tools“):** Vier Kacheln für *Drugs (Medikamente)*, *Conditions (Erkrankungen)*, *Guidelines (Leitlinien)* und *Calculators (Rechner)* [Video 12, 00:46].
4.  **Reiter-Bereich:** Drei nebeneinanderliegende Registerkarten für den Schnellzugriff: *History (Verlauf)*, *Most Viewed (Am häufigsten angesehen)* und *Bookmarks (Lesezeichen)* [Video 37, 00:16; Video 38, 01:21].
5.  **Offline-Banner:** Ein blauer Balken zur Aktivierung des Offline-Inhalts-Downloads [Video 37, 00:16].

---

## Kernabläufe

### 1. Qbank-Kreuzsitzung (Lernmodus) erstellen und durchführen
Dieser Ablauf führt den Nutzer vom Dashboard über die Filtermaske hin zum aktiven Fragen-Review mit didaktischen Hilfen.

1.  **Sitzungserstellung aufrufen:** Klick auf „Qbank“ in der linken Leiste und Auswahl von „Create a Session“ / „Individuelle Sitzung“ [Video 5, 02:33; Video 13, 17:09].
2.  **Themenfilter definieren:** Auswahl der Prüfung (z. B. „USMLE Step 1“) [Video 17, 15:43]. Filterung nach „Organsystemen“, „Fächern“ oder Verknüpfung mit bestimmten „Kapiteln“ der Bibliothek [Video 13, 17:24; Video 17, 16:01].
3.  **Kriterien einschränken:** Festlegung des Schwierigkeitsgrads anhand eines Hammer-Systems (1 = sehr leicht bis 5 = sehr schwer) [Video 2, 02:15; Video 13, 18:48]. Status filtern auf „Noch nicht beantwortet“ [Video 13, 19:05]. Aktivierung von Spezialfiltern wie „Nur Fragen mit Abbildungen“ [Video 5, 02:51; Video 13, 19:05].
4.  **Parameter einstellen & Modus wählen:** Eingabe der Fragenanzahl (z. B. 10–12 Fragen) [Video 24, 00:52]. Auswahl des Radio-Buttons „Lernmodus“ / „Study mode“ (erlaubt sofortige Korrektur und Hilfen) [Video 5, 02:54; Video 13, 19:24]. Klick auf den grünen Button „Loslegen“ / „Start“ [Video 13, 20:03; Video 17, 17:59].
5.  **Fragen-Bildschirm laden:** Der Falltext (Vignette) mitsamt Laborwerten, eventuellen radiologischen Medien und den Antwortoptionen (A–E/F) wird aufgebaut [Video 2, 01:43; Video 13, 20:14].
6.  **Automatischen Textmarker nutzen (Hilfe 1):** Klick auf „KEY INFO“ hebt prüfungsrelevante Schlüsselwörter im Falltext automatisch gelb oder blau hervor [Video 2, 05:01; Video 13, 20:44; Video 28, 00:08].
7.  **Oberarzt-Tipp einholen (Hilfe 2):** Klick auf das Glühbirnen- bzw. Arzt-Icon („ATTENDING TIP“) blendet ein gelbes Textfeld mit einem dezenten, klinisch leitenden Hinweis ein [Video 2, 05:14; Video 13, 23:48; Video 28, 00:09].
8.  **Laborwertsuche öffnen (Hilfe 3):** Klick auf „LABS“ öffnet ein Overlay-Fenster mit einer durchsuchbaren Referenzwert-Tabelle, ohne dass die Frage geschlossen werden muss [Video 5, 01:14; Video 13, 17:41; Video 17, 18:01].
9.  **Ausschlussprinzip anwenden (Hilfe 4):** Klick auf das kleine „X“-Symbol neben unplausiblen Antwortoptionen streicht diese visuell durch [Video 13, 24:12; Video 28, 01:06].
10. **Antwort abgeben (Zwei-Stufen-Feedback):** Auswahl einer Option. Bei einer fehlerhaften Antwort färbt sich die Option rot (X) [Video 2, 04:12; Video 13, 21:08]. Die richtige Lösung wird noch nicht verraten; der Nutzer erhält eine zweite Chance („Zweitwahl“) [Video 2, 04:12; Video 13, 21:08].
11. **Richtige Antwort & Erklärungen sichten:** Bei korrekter Antwort färbt sich die Option grün (Häkchen) [Video 13, 21:30]. Unter allen Antwortoptionen klappen sofort detaillierte ärztliche Begründungen auf, warum eine Option richtig oder falsch ist [Video 2, 01:54; Video 13, 21:40].
12. **Theoretische Vertiefung via Split-Screen:** Klick auf den blauen Link „Zugehörige Lernkarte öffnen“ unter der Erklärung [Video 22, 04:10]. Der Bildschirm teilt sich: Links bleibt die Frage, rechts öffnet sich der Bibliotheksartikel, in dem die lösungsrelevanten Absätze grün markiert sind [Video 2, 07:18; Video 13, 22:34; Video 22, 04:15].
*   *Zahl der System-Tipps / interaktiven Hilfen:* **5 Hilfsmittel** direkt an der Frage (Key Info, Attending Tip, Labs, Antwort-Ausschluss, Split-Screen-Kopplung) plus **2-Wege-Schnittstellen** (Notizen [Video 13, 14:40], Anki-Anbindung [Video 17, 21:49]).
*   *Quellen:* [Video 2, Video 5, Video 6, Video 11, Video 13, Video 17, Video 22, Video 25, Video 28, Video 30, Video 32, Video 33].

### 2. Suchen und Verwenden des KI-Lernmodus (AI Mode)
Dieser Ablauf beschreibt die intuitive, quellenbasierte Freitextsuche über künstliche Intelligenz.

1.  **AI Mode aktivieren:** Aufruf des Reiters „AI Mode“ in der oberen Leiste oder Aktivierung des „AI Mode“-Toggles in der Suche [Video 6, 03:07; Video 26, 00:01].
2.  **Freitext-Frage eingeben:** Formulierung einer komplexen, klinischen Frage im Eingabefeld (z. B. „Wie hoch sollte das TSH bei einer Frau mit Kinderwunsch sein...?“) und Absenden [Video 26, 00:02; Video 27, 00:50].
3.  **Lade-Status sichten:** Das System zeigt transparent an, welche Aktionen im Hintergrund laufen (z. B. „Stelle Informationen aus AMBOSS-Kapiteln zusammen...“, „Optimiere die Antwort...“ oder eine automatische Retry-Fehlerbehandlung) [Video 26, 00:06; Video 27, 03:38].
4.  **Ergebnisanalyse:** Die Antwort wird gegliedert in kurzen Bulletpoints („Auf einen Blick“) und übersichtlichen Vergleichstabellen ausgegeben [Video 26, 00:08; Video 27, 01:03].
5.  **Quellenverifizierung per Tooltip:** Am Ende jedes Faktums ist ein blaues Verlinkungssymbol `[AMBOSS-Kapitel]` platziert. Klick darauf öffnet ein schwebendes Popover-Vorschaufenster (z. B. „AMBOSS - Hypothyreose“), das direkt zum Fachartikel führt [Video 26, 00:11].
*   *Zahl der System-Tipps / interaktiven Hilfen:* **2 Hilfen** (Smarte, kontextabhängige Folgefragen-Schaltflächen [Video 27, 01:37], Toggle-Schalter zwischen grafischer Visualisierung und Rohdaten-Tabelle [Video 27, 04:12]).
*   *Quellen:* [Video 6, Video 26, Video 27].

### 3. Registrierungs- und mobiler Synchronisations-Ablauf (UpToDate)
Dieser Ablauf sichert die Verknüpfung einer institutionellen (Klinik-/Campus-)Lizenz mit der mobilen App des Nutzers.

1.  **Erstregistrierung am PC:** Der Nutzer muss sich zwingend an einem Desktop-Rechner im physischen Netzwerk (IP-Bereich) der Klinik oder Universität befinden [Video 15, 00:14; Video 16, 00:50].
2.  **Bibliotheks-Gateway nutzen:** Aufruf des Bibliotheksportals und Klick auf das lizenzierte Fachportal [Video 16, 01:21; Video 38, 00:38].
3.  **Formular ausfüllen:** Klick auf „Register“ oben rechts [Video 16, 01:28; Video 38, 00:52]. Eingabe von Name, E-Mail-Adresse (Tipp: unbedingt die Universitäts-E-Mail nutzen zur schnellen Verifizierung [Video 16, 01:35]), Fachbereich, Rolle sowie Erstellung von Benutzernamen und Passwort [Video 15, 00:50; Video 16, 01:30].
4.  **Lizenzbedingungen bestätigen:** Aktivierungscode eingeben oder Bestätigungs-E-Mail öffnen und den Nutzungsbedingungen zustimmen [Video 16, 01:45; Video 38, 01:19].
5.  **App-Installation:** App Store (iOS) oder Google Play Store (Android) auf dem Smartphone öffnen, die kostenlose App herunterladen [V15, 01:11; Video 16, 01:48].
6.  **Erst-Login in der App:** Öffnen der mobilen App und einmaliges Anmelden mit den am Desktop erstellten Benutzerdaten [Video 15, 01:20; Video 16, 02:00]. (Tipp: Niemals manuell ausloggen, damit die App dauerhaft angemeldet bleibt und im Notfall sofort einsatzbereit ist [Video 16, 02:49]).
7.  **90-Tage-Netzwerk-Loop:** Um den Premium-Zugang aufrechtzuerhalten, muss sich der Nutzer mindestens einmal alle 30 Tage (Video 15) bzw. alle 90 Tage (Video 34, Video 38) im WLAN-Netzwerk der Klinik anmelden bzw. von dort im Webportal einloggen.
*   *Zahl der System-Tipps / interaktiven Hilfen:* **3 Tipps** (E-Mail-Wahl zur Verifizierung [Video 16], Login-Speicherung/Log-Out-Vermeidung [Video 16], automatische Erkennung der Campus-Lizenz bei IP-Abgleich [Video 38]).
*   *Quellen:* [Video 15, Video 16, Video 34, Video 38].

---

## Weitere Bildschirme

### Artikelansicht / Enzyklopädie
Der Aufbau eines Fachartikels (Lernkarte) im Nachschlagewerk gliedert sich systematisch in folgende Elemente:
*   **Header-Steuerung:** Enthält den Titel des Kapitels, das Datum der letzten redaktionellen Bearbeitung sowie Umschalter für den Wissensfokus:
    *   *High-Yield-Schalter (Physikum-Fokus / Schlüsselwissen):* Filtert redundante Details aus. Der Artikel schrumpft zusammen; prüfungsrelevante Stichpunkte werden fettgedruckt und farblich (gelb) markiert. Je intensiver das Gelb, desto häufiger wurde das Thema geprüft [Video 13, 29:49; Video 17, 12:47; Video 22, 02:50].
    *   *Learning Radar (Lernradar):* Schalter unterstreicht im Fachartikel genau diejenigen Fachbegriffe rot oder orange, die der Nutzer in seinen Kreuzsitzungen zuvor falsch beantwortet hat [Video 13, 29:10; Video 17, 12:24; Video 32, 25:09].
    *   *Zielgruppen-Filter:* Schnelles Umschalten zwischen "CLINICAL SCIENCES" (Studentenmodus) und "CLINICIAN" (Ärztlicher Praxismodus für Dosierungen und Notfallmanagement) [Video 3, 00:36; Video 11, 01:31; Video 28, 00:04].
*   **Inhaltsübersicht:** Ein linksseitig (bzw. auf Mobilgeräten einklappbares) Inhaltsverzeichnis mit Kapitelsprungmarken (*Summary, Epidemiology, Etiology, Diagnostics, Treatment*) [Video 1, 01:20; Video 11, 01:36; Video 19, 02:16].
*   **Strukturierter Fachtext:** Verzicht auf Fließtext; Aufbau in hierarchischen Bullet-Points [Video 13, 07:04]. Fachbegriffe sind blau unterstrichen und öffnen bei Hovern/Tippen Popover-Fenster mit Kurzdefinitionen, Medikamentendosierungen, Kontraindikationen und Weichen-Links zu anderen Fachkapiteln [Video 3, 01:31; Video 19, 02:29; Video 29, 01:21].
*   **Interaktive Spezial-Lernmodule:**
    *   *Illustrationsquiz:* Anatomische Grafiken, bei denen die Beschriftungen ausgeblendet werden und über ein interaktives Quiz abgefragt werden [Video 13, 09:52; Video 17, 08:58].
    *   *Tabellenquiz:* Tabellenzellen (z. B. zu Medikamentenwirkungen) sind unscharf maskiert und werden erst per Klick aufgedeckt [Video 13, 11:15; Video 17, 09:31].
    *   *SmartZoom (Virtuelles Mikroskop):* Stufenloses Zoomen in hochauflösende Histo-Präparate inklusive klickbarer Stecknadeln (Landmarks) und zuschaltbarem Histo-Trainer-Video [Video 1, 02:08; Video 13, 12:52; Video 30, 06:55].
    *   *Befund-Viewer mit Röntgen/CT-Overlays:* Radiologische Schnittbilder (CT, MRT, Röntgen) verfügen über einen "Overlay"-Button, der pathologische Befunde (z. B. Flüssigkeitsansammlungen, Frakturen) farbig markiert, mitsamt radiologischem Befundbericht und einem Schichten-Scrollbalken [Video 1, 02:18; Video 22, 02:01; Video 30, 07:53].
    *   *Eigene Ergänzungen (Notizen):* Ein Freitext-Eingabefeld mit Textformatierung am Ende jedes Artikelabschnitts ermöglicht das Abspeichern und Teilen eigener Vorlesungsnotizen [Video 13, 14:40; Video 14, 01:27; Video 22, 04:24].

### Analyse / Fortschritt
*   **Session-Timeline:** Ein horizontaler Verlaufsbalken direkt nach Abschluss einer Kreuzsitzung schlüsselt jede Frage farbcodiert auf (Grün = richtig, Rot = falsch) mitsamt der verbrauchten Zeit pro Frage [Video 8, 23:49; Video 32, 07:37].
*   **Kreisdiagramme (Pie Charts):** Visualisierung der Erfolgsquote in Donut-Form, aufgeteilt nach „Quote jemals“, „Erstversuch“ und „Letzter Versuch“ [Video 13, 26:07; Video 25, 01:06].
*   **Peer-Group-Vergleich:** Eine Gaußsche Normalverteilungskurve ordnet die eigene Leistung im Perzentil-Verhältnis zu allen anderen Studenten mit demselben Lernziel ein [Video 5, 02:09; Video 11, 00:28; Video 13, 25:45; Video 29, 02:05].
*   **Intelligente Lernempfehlungen:** Dynamische Schwachstellen-Auflistung, geordnet nach Kapiteln, Fächern oder Organsystemen. Das System berechnet die Relevanz, indem es die persönliche Fehlerquote mit der offiziellen Prüfungshäufigkeit (z. B. "IMPPact-Score" in Deutschland oder NBME-Frequenz in den USA) gewichtet. Jede Empfehlung besitzt einen "+ QBANK"-Button zum One-Click-Start einer gezielten Wiederholungssitzung [Video 5, 02:13; Video 11, 02:35; Video 13, 26:50].

### Lernplan
*   **Prüfungs-Lernpläne:** Vorgefertigte, tagesbasierte Stoffpläne für Staatsexamina (z. B. „Physikum“ oder „USMLE Step 1“ mit Blöcken wie „Innere Medizin Tag 10“) [Video 13, 30:18; Video 17, 32:50; Video 22, 03:01].
*   **Individueller Lernplan-Assistent (Custom Study Plan Builder):**
    *   *Schritt 1:* Auswahl der Zielprüfung (z. B. „Shelf - Surgery“), des Prüfungsdatums sowie Festlegung des Kriterien-Präferenzrahmens für Fragen [Video 11, 02:16; Video 17, 33:22].
    *   *Schritt 2:* Eingabe der täglichen Lernzeit per Schieberegler (z. B. "1h 30m") und Auswahl der wöchentlichen Lerntage. Das System berechnet in Echtzeit, ob das Ziel realistisch erreicht werden kann, und generiert ein Dashboard mit Wochen-Modulen (z. B. "Week 1" bis "Week 8") [Video 11, 02:17; Video 17, 33:35].

### Anki-Zusatz (Lernkarten-Integration)
Das Anki-Desktop-Add-on (Schnittstelle zur Enzyklopädie) bietet folgende Kernfunktionen:
1.  **Automatische Begriffserkennung:** Alle medizinischen Fachbegriffe auf den Anki-Karteikarten werden im Text automatisch blau oder orange gepunktet unterstrichen [Video 1, 00:58; Video 21, 00:59; Video 29, 01:17].
2.  **Mouseover-Pop-ups:** Fährt der Nutzer über den Begriff, erscheint ein Pop-up-Kästchen mit Definition, Pfadzuordnung und histologischen/anatomischen Bildern [Video 1, 01:15; Video 21, 00:59; Video 29, 01:21].
3.  **In-App Artikel-Viewer:** Ein Klick auf den Verweis im Pop-up öffnet das AMBOSS-Lexikon direkt in einer ausziehbaren rechten Seitenleiste innerhalb des Anki-Programmfensters, ohne dass ein Browser gestartet werden muss [Video 29, 01:39].
4.  **Zwei-Wege-Synchronisation:** 
    *   Ein Qbank-Widget auf dem Anki-Startbildschirm generiert automatisch Fragenblöcke, die exakt zu den kürzlich gelernten ("matured") Anki-Karteikarten passen [Video 17, 27:47].
    *   Falsch beantwortete Qbank-Fragen bieten einen „GET ANKI CARDS“-Button, über den sich ein Suchcode für den Anki-Browser kopieren lässt, um gezielt die zugehörigen Karteikarten zu wiederholen [Video 6, 14:13; Video 17, 29:57].
5.  **Barrierefreie Controller-Steuerung:** Vollständige Konfigurierbarkeit von Tastatur-Shortcuts, die auf Gaming-Controller (z. B. PlayStation-Gamepad) gemappt werden können, um Pop-ups gelenkschonend ohne Maus zu öffnen, durchzublättern und zu schließen [Video 29, 02:27 / 02:51].

---

## Einstieg und Bezahlseite

### Registrierungs-Onboarding
Beim ersten Einstieg erfasst ein Modal-Fragebogen („Current study objective“) das Ausbildungsstadium des Nutzers:
*   *Stufe 1:* Angabe des Landes und der Universität (z. B. Ägypten, USA, Deutschland) [Video 6, 07:53; Video 13, 01:09].
*   *Stufe 2:* Studienabschnitt (Vorklinik/Klinik) und das angestrebte Examen (z. B. Physikum, USMLE Step 1, National EMLE) [Video 6, 08:17; Video 13, 01:38].
*   *Stufe 3:* Zieldatum des Examens zur Berechnung des individuellen Lernplans [Video 6, 08:42].
*   *Stufe 4:* Bestätigung der Heilberufszugehörigkeit zur Aktivierung von Medikamenten-Handelsnamen [Video 13, 01:56].

### Bezahlseite & Shop-Tarife
Der Aufruf der Bezahlseite erfolgt über den Menüpunkt "Shop" oder "Account > Zugang" [Video 13, 02:49; Video 33, 30:17].

*Widerspruch & Abwägung bezüglich Preisen:* Die Preise variieren stark nach Veröffentlichungsjahr der Videos und Währung:
*   *Fassung 2018 (Video 32, 33 in USD):* Standard-Tarif (50 Fragen/Monat) ab 5 $/Monat (12 Monate: 45 $); Plus-Tarif (unbegrenzt) ab 48 $/Monat (12 Monate: 365 $).
*   *Fassung 2020 (Video 2 in USD):* Standard-Tarif ab 9.99 $/Monat (12 Monate: 89 $); Plus-Tarif ab 59 $/Monat (12 Monate: 379 $).
*   *Fassung 2026 (Video 6 in USD) – Aktuell gültige Fassung:*
    *   **Monthly (Monats-Abo):** 19.99 $ / Monat.
    *   **Yearly (Jahres-Abo):** 12.42 $ / Monat (Einmalabrechnung von 149.00 $ / Jahr).
    *   **Student Life (Lebenslange Lizenz fürs Studium):** Einmalzahlung von 1.199.00 $.
    *   *Upgrade:* Unbegrenztes Fragenkreuzen erfordert ein optionales „Questions Upgrade“-Zusatzpaket.

### Testzeitraum & Sonderkonditionen
*   **Reguläre Testphase (Gratis-Grenze):** Unverbindliche, kostenlose Testphase von **5 Tagen** nach Registrierung [Video 5, 04:53; Video 13, 02:49; Video 22, 05:15; Video 32, 29:35].
*   **UpToDate-Garantie:** 30 Tage Geld-zurück-Garantie [Video 2, 00:00; Video 6, 10:48].
*   **Stipendien-Modell (Global Education Fund):** Während Krisenzeiten (z. B. COVID-19) existierte ein 2-Millionen-Dollar-Stipendienfonds, der bedürftigen Studierenden nach Einreichen eines Begründungsformulars 3 Monate unbegrenzten Gratiszugriff (Qbank, Library, Mobile Apps) gewährte [Video 1, 04:11; Video 5, 05:01].

---

## Stärken und Beschwerden laut Videos

### Stärken (UX & Didaktik)
*   **Nahtlose Split-Screen-Integration:** Die unmittelbare Verknüpfung von falsch beantworteten Fragen mit den exakten, grün markierten Belegstellen im Theorie-Artikel verhindert Medienbrüche [Video 2, 07:18; Video 13, 22:34; Video 18, 28:07].
*   **Didaktisch gestuftes Hilfesystem:** Werkzeuge wie "KEY INFO" und "ATTENDING TIP" leiten den Denkprozess an, anstatt direkt die Lösung zu verraten [Video 2, 05:01; Video 13, 23:48; Video 22, 03:35].
*   **Visuelle Diagnostik-Overlays:** Das zuschaltbare Einzeichnen pathologischer Strukturen auf Röntgen-, CT- und Gewebeschnitten erleichtert das visuelle Lernen enorm [Video 1, 02:18; Video 22, 02:07; Video 30, 07:53].
*   **Zweistufige Texthierarchie (High-Yield):** Die dynamische Komprimierung langer Lehrbuchtexte auf examensrelevante Kernaussagen per Schieberegler spart Zeit bei der schnellen Visitenrecherche [Video 11, 03:09; Video 18, 08:33].
*   **Smarte KI-Antwortbelegbarkeit:** Der AI-Lernmodus verweist über direkte, inline-platzierte Quellenlinks auf Enzyklopädieartikel und verhindert so KI-Halluzinationen [Video 26, 00:08].
*   **Komfortabler dauerhafter Login:** Die mobile App speichert den Anmeldezustand dauerhaft ab, um im klinischen Alltag ohne ständige Passworteingabe sofort einsatzbereit zu sein [Video 16, 02:49].

### Beschwerden & Schwächen
*   **Mangelndes Videomaterial:** Die plattforminterne Videobibliothek und die Anzahl an Erklärvideos ist im Vergleich zur Texttiefe sehr klein und ausbaufähig [Video 6, 35:46].
*   **Lästiger Re-Verifizierungs-Loop:** Der mobile App-Zugang bei institutionellen Lizenzen (z. B. UpToDate) erfordert eine strikte Anmeldung im physischen Klinik-WLAN alle 30 bis 90 Tage. Versäumt der Nutzer dies, sperrt sich die App abrupt [Video 15, 01:31; Video 34, 01:56].
*   **Doppelte manuelle Dokumentationsarbeit:** Da die Plattform kein integriertes, strukturiertes Werkzeug zum Exportieren oder Zusammenfassen von Fragenkommentaren besitzt, weichen Nutzer auf manuelle Zusatzarbeit in externen Textverarbeitungsprogrammen (z. B. Microsoft Word) aus [Video 5, 04:09].
*   **Hürden bei der Registrierung:** Die Erstregistrierung für Uni-Lizenzen ist teilweise hochgradig kompliziert und zwingend an Desktop-PCs im Kliniknetzwerk gebunden, was eine spontane Mobile-Nutzung verhindert [Video 15, 00:14; Video 38, 01:30].
*   **Synchronisationsfehler:** Gelegentliche Synchronisationsprobleme zwischen Mobilgerät und Web bei Lesezeichen und Suchverläufen [Video 37, 01:10].
*   **Statischer Urlaubssemester-Lernplan:** Automatische Semesteraktualisierungen im Lernplaner müssen bei Urlaubs- oder Freisemestern fehleranfällig manuell korrigiert werden [Video 13, 01:25].

---

## Empfehlungen für unsere App

*Ausgestaltung von Produkt- und UX-Mustern, basierend auf den identifizierten Schwachstellen der Konkurrenz.*

1.  **Integrierter Single-App-Modus-Wechsel:** Statt wie AMBOSS zwei separate Apps zu erzwingen (Wissen vs. Kreuzen), sollte unsere App als konsolidierte All-in-One-Lösung konzipiert werden. Über einen gut erreichbaren Profil-Schalter in der Hauptnavigation wechseln die Suchalgorithmen und Ansichten nahtlos zwischen „Prüfungsvorbereitung“ (High-Yield-Fokus und Qbank) und „Stations-Dienst“ (Notfall-Checklisten, Arzneimittel-Rechner, Dosierungen).
2.  **Fehler-Debugging mit zweiter Chance:** Falsch gewählte Optionen in der Fragenbank sollten die Frage nicht sofort auflösen. Die gewählte Option wird als falsch markiert, und das System blendet einen dezenten, klinischen „Dozenten-Tipp“ sowie eine farbige Texthervorhebung in der Fallbeschreibung ein. Der Nutzer muss aktiv einen zweiten Lösungsversuch unternehmen, was den Lerneffekt im Vergleich zum passiven Durchlesen steigert.
3.  **Vollintegrierte Notiz-Export-Engine:** Um den Medienbruch hin zu Microsoft Word zu verhindern, integrieren wir ein aktives Notizen-System. Nutzer können Textpassagen markieren, mit eigenen Notizen versehen und diese am Ende einer Lerneinheit mit einem Klick strukturiert als interaktives PDF-Repetitorium exportieren oder direkt in einen personalisierten Karteikarten-Stapel überführen.
4.  **Hintergrund-Standort-Authentifizierung:** Die lästige 90-Tage-Anmeldehürde im Campus-Netzwerk wird benutzerfreundlich gelöst. Die App verifiziert die B2B-Lizenz im Hintergrund automatisch über GPS-Geofencing oder eine verschlüsselte Router-Erkennung im Klinik-WLAN bei Dienstantritt, ohne dass der Nutzer den Lern- oder Recherchefluss unterbrechen muss.
5.  **Interaktive Gamifizierung von Bildbefunden:** Statische Abbildungen werden konsequent vermieden. Jedes anatomische Schema und Gewebepräparat verfügt über einen „Blindtest-Modus“: Alle Beschriftungspfeile werden ausgeblendet, und der Nutzer muss die Strukturen über ein integriertes Zuordnungs-Quiz aktiv benennen, um visuelle Diagnostik spielerisch zu trainieren.
6.  **Dynamische KI-Ladezustände:** Bei komplexen KI-Suchanfragen im AI-Mode verwenden wir statt eines starren Ladebalkens einen dynamischen Statustext, der in Echtzeit die Arbeitsschritte der KI kommuniziert (z. B. „Durchsuche S3-Leitlinien für Kardiologie...“, „Gleiche Medikamenten-Wechselwirkungen ab...“). Das schafft Vertrauen und erhöht die gefühlte Systemgeschwindigkeit.
7.  **Smarte Fehlertoleranz bei der Suche:** Klinische Freitexteingaben müssen auch bei massiven Tippfehlern oder unvollständiger Nomenklatur (z. B. „Pleural E“ statt „Pleuraeffusion“) sofort die signifikantesten Kernartikel mit einer auffälligen „TOP“-Plakette priorisieren, um im hektischen Notaufnahmedienst Zeitverluste zu minimieren.

---

## Lücken

*Diese Aspekte der Plattform-Funktionalität und -Technik werden in keinem der Videos gezeigt oder erklärt:*

*   **Der kommerzielle B2C-Bezahlprozess:** Kein Video zeigt den exakten Ablauf des Bezahlvorgangs (Eingabemasken für Kreditkarten, PayPal-Schnittstelle oder die In-App-Kauf-Abwicklung über Google Play / Apple App Store).
*   **Offline-Synchronisationskonflikte:** Kein Video demonstriert, wie das System reagiert, wenn ein Nutzer auf zwei verschiedenen Mobilgeräten parallel offline Fragen kreuzt und diese danach asynchron wieder mit der Cloud verbindet.
*   **Die datenschutzrechtliche Absicherung:** Die technische Umsetzung der DSGVO-Konformität bei der Erfassung von sensiblen, nutzerspezifischen Studiendaten oder die Verknüpfung mit Single-Sign-On-Systemen (wie Shibboleth/OpenAthens) von Klinik-IT-Abteilungen wird nicht dargestellt.
*   **Die Redaktions- und Update-Pipeline:** Wie die medizinische Redaktion neue Leitlinien-Updates und Studienergebnisse im Hintergrund programmtechnisch in die bestehende Enzyklopädie einpflegt, ohne den Live-Betrieb zu stören, bleibt unbeleuchtet.
*   **Der Lösch- und Kündigungsprozess:** Es wird an keiner Stelle visualisiert, wie Nutzer ein Abonnement direkt im Interface kündigen oder ihr Benutzerkonto mitsamt allen gespeicherten Leistungsdaten DSGVO-konform vollständig löschen können.

# Leitbild aus Videos: MedizinWissen

Grundlage: 45 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:34 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: App-Projekt „Medizin-Wissen“

**Ablage:** `docs/leitbild/videos/MedizinWissen/`  
**Datenstand:** 14.12.2026  

---

## Kurzurteil
Die analysierten Videoauswertungen zeigen ein hochgradig integriertes digitales Ökosystem, das eine medizinische Fachbibliothek nahtlos mit einer interaktiven Fragenbank (Qbank), fortgeschrittenen Analysewerkzeugen sowie KI-Modulen verknüpft. Die Systeme (AMBOSS, UpToDate, Medscape) passen sich durch dedizierte Arbeitsmodi (z. B. Student vs. Clinician) flexibel an die Bedürfnisse der Nutzer in der Ausbildung sowie im stressigen Klinikalltag am Point-of-Care an. Durch tiefgreifende Drittanbieter-Integrationen (wie Anki), interaktive diagnostische Overlays und mobile Offline-Fähigkeiten wird ein unterbrechungsfreier Lern- und Arbeitsfluss etabliert.

---

## Menüleiste

Die Navigationskonzepte variieren je nach Plattform, Endgerät und Aktualität der Systemfassung. Das modernste Navigationskonzept (AMBOSS 2026, Video 6) nutzt eine duale Menüführung, bei welcher der globale Hauptmodus in einer oberen Leiste gewählt wird und dadurch die Inhalte der linken Seitenleiste dynamisch angepasst werden.

### Vergleichstabelle der globalen Navigationselemente

| Position / Plattform | Name original (Modus/Reiter) | Name deutsch (Übersetzung) | Inhalt / Funktion | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- |
| **AMBOSS Web (Obere Hauptleiste, 2026)** | `Learning` | Lernen | Fokus auf Vorklinik, Klinik und Examensvorbereitung (USMLE, Physikum). | Video 6 (03:07) |
| | `Clinical Care` | Klinische Versorgung | Fokus auf Stationsalltag, Leitlinien, Notfall-Checklisten und Medikamente. | Video 6 (03:07) |
| | `Teaching` | Lehre | Dozentenfunktionen und universitäre Lehrmodule. | Video 6 (03:07) |
| **AMBOSS Web (Seitenleiste unter „Learning“, 2026)** | `Overview` | Übersicht | Startseite mit Suchverlauf, zuletzt gelesenen Artikeln und Schnellstart. | Video 6 (03:07) |
| | `AI Mode` | KI-Modus | Chatbasierte, leitliniengeprüfte Suche mit Belegen. | Video 6 (03:07) |
| | `Qbank` | Fragenbank | Individuelle Kreuzsitzungen und Prüfungs-Archiv. | Video 6 (03:07) |
| | `Analysis` | Analyse | Leistungskurven, Perzentil-Rang und statistische Auswertung. | Video 6 (03:07) |
| | `Score predictor` | Punkte-Vorhersage | Examensnoten-Schätzung basierend auf bisherigen Kreuzdaten. | Video 6 (03:07) |
| | `Study plans & courses` | Lernpläne & Kurse | Tages- und Wochen-Stundenpläne für Prüfungen. | Video 6 (03:07) |
| | `Library` | Bibliothek | Medizinisches Nachschlagewerk nach Fächern/Organen. | Video 6 (03:07) |
| **AMBOSS Web (Seitenleiste unter „Clinical Care“, 2026)** | `Overview` / `AI Mode` / `Library` | Übersicht / KI-Modus / Bibliothek | Angepasste clinician-spezifische Startseite und Fachbibliothek. | Video 6 (04:47) |
| | `Drugs` | Medikamente | Monografien, Dosierungsrechner und Handelsnamen. | Video 6 (04:47) |
| | `Quick guides` | Schnellanleitungen | Akut-Handlungsanweisungen mit interaktiven Checklisten. | Video 6 (04:47) |
| | `Flowcharts` | Ablaufdiagramme | Interaktive Entscheidungsbäume für Notfälle. | Video 6 (04:47) |
| | `Calculators` | Rechner | Medizinische Scores und klinische Formeln. | Video 6 (04:47) |
| **UpToDate Mobile (Hamburger-Menü, 2023/2024)** | `Home` / `Contents` | Startseite / Inhalte | Kernzugang zur Wissensdatenbank. | Video 16 (02:34), Video 39 (07:21) |
| | `Calculators` | Rechner | Medizinische Scores (z. B. APGAR). | Video 16 (02:34), Video 39 (07:21) |
| | `Drug Interactions` | Wechselwirkungen | Abgleich von Arzneimittelkombinationen. | Video 16 (02:34), Video 39 (07:21) |
| | `UpToDate Pathways` | Pathways | Interaktive klinische Entscheidungspfade (Advanced). | Video 16 (02:34), Video 39 (07:21) |
| | `History & Bookmarks` | Verlauf & Lesezeichen | Zuletzt gelesene Themen und Favoriten. | Video 16 (02:34), Video 39 (07:21) |
| | `CME / MOC / State` | CME-Fortbildungspunkte | Tracking und Einlösung von CME-Punkten. | Video 16 (02:34), Video 39 (07:21) |
| | `Settings` / `Help` | Einstellungen / Hilfe | Systemparameter und Supportkanäle. | Video 16 (02:34), Video 39 (07:21) |
| **Medscape Consult (Feed-Filter, 2018)** | `Recent Posts` / `Top Posts` | Kürzliche / Beliebte Beiträge | Filtern von Falldiskussionen im Community-Feed. | Video 50 (01:09) |
| | `[Fachrichtung]` | z. B. Anästhesiologie | Dynamischer, auf die eigene Rolle angepasster Feed. | Video 50 (01:09) |

---

## Startseite (von oben nach unten)

Die Benutzeroberfläche teilt sich strukturell in Desktop-Webbrowser- und Smartphone-App-Ansichten.

### 1. Web-Startseite (am Beispiel AMBOSS 2026, Video 6)
*   **Kopfbereich:** Dropdown-Wähler für das globale Ausbildungs- oder Arbeitsziel (z. B. „USMLE Step 2 CK“), rechts daneben der persönliche Profilbereich („[Name] - Medical Student“), der Direktlink zum „Shop“ sowie die globale Suche.
*   **Globales Suchfeld:** Mittig platziert mit dem Platzhalter `Find AMBOSS content`. Es enthält einen integrierten Schnellumschalter für den „AI Mode“, einen „Search“-Button und wird durch den Shortcut `Ctrl+K` fokussiert. Beim Aktivieren klappt die „SEARCH HISTORY“ (Suchverlauf) mit den letzten Suchanfragen auf.
*   **Zweigeteilter Hauptbereich:**
    *   **Linke Spalte („Continue your study...“):**
        *   *Lernpläne:* Kachel für aktive „Study plans & courses“.
        *   *Zuletzt bearbeitet (Qbank):* Kachel „Latest question sessions“ mit Fortschrittsbalken und Direkt-Button zum Fortsetzen („Resume“).
        *   *Zuletzt gelesen (Bibliothek):* Direktlinks zu kürzlich geöffneten Artikeln („Recently viewed articles“) sowie Shortcuts zu Spezialinhalten (z. B. „3D Anatomy“, „AMBOSS animations“).
    *   **Rechte Spalte (Fortschritt & Schnellstart):**
        *   *Analyse-Kachel:* Donut-Diagramm („Study analysis“) mit prozentualer Erfolgsquote (z. B. „88% Correct + using hints“) und der Gesamtzahl beantworteter Fragen.
        *   *Direkt-Aktion:* Großer, grüner Button „Create a question session“ zur Erstellung neuer Testreihen.

### 2. Mobile Startseite (am Beispiel UpToDate / Medscape, Video 16, 19, 37, 39, 43, 47)
*   **Kopfzeile:** Linksbündig das Nutzerprofil mit dem aktuellen CME-Fortbildungspunktestand (z. B. „John Smith | CME 287.5“), rechtsbündig der Hamburger-Menü-Button für die Navigation.
*   **Suchfeld:** Großes, zentrales, abgerundetes Textfeld („Search UpToDate“ / „Search Library“) mit einer Lupe am linken Rand und einem Mikrofon-Symbol für die Sprachsuche („Voice Search“) am rechten Rand.
*   **Schnellauswahl-Kacheln („Clinical Tools“):** 4–5 quadratische Knöpfe mit Icons für den Direktaufruf klinischer Werkzeuge:
    1.  `Arzneimittel` / `Drugs` (mit Partner-Zusatz oder Handelsnamen-Freigabe).
    2.  `Erkrankungen` / `Conditions`.
    3.  `Flussdiagramme` / `Flowcharts` / `Guidelines`.
    4.  `Rechner` / `Calculators`.
    5.  `Trissel's IV Compatibility` (Spezial-Kachel für Infusionskompatibilität in Video 43).
*   **Personalisierungs-Bereich (Reiter):** Drei nebeneinanderliegende Registerkarten zur Schnellnavigation:
    *   `History` (Zuletzt gelesen / Verlauf)
    *   `Most Viewed` (Am häufigsten angesehen)
    *   `Bookmarks` (Lesezeichen / Favoriten)
*   **Offline-Banner (Video 37):** Blau umrandeter Kasten mit der Aufforderung `Download content to use UpToDate offline` und einem Download-Aktionsknopf.
*   **Footer:** Logo des betreibenden Verlags (Wolters Kluwer) sowie die installierte Versionsnummer.

---

## Kernabläufe

### 1. Qbank-Sitzung erstellen und durchführen (Lernmodus)
Der Prozess zur interaktiven Wissensüberprüfung umfasst folgende Schritte (Quellen: Video 5, 6, 13, 17, 30, 32, 33):

1.  **Sitzungs-Initiierung:** Klick auf „Qbank“ in der Menüleiste und Auswahl von „Create a Qbank Session“ bzw. „Individuelle Sitzung“ (1 Klick).
2.  **Themenfilter festlegen:** Auswahl der Quell-Prüfung (z. B. „USMLE Step 2 CK“ / „Physikum“) und Eingrenzung nach Organsystemen, Symptomen, Fächern oder spezifischen Bibliothekskapiteln (2 Klicks).
3.  **Sitzungskriterien konfigurieren:**
    *   Festlegen des Schwierigkeitsgrads anhand des „Hammer-Systems“ (1 bis 5 Hämmerchen, von „sehr leicht“ bis „sehr schwer“).
    *   Filtern nach Bearbeitungs-Status („Not yet answered“, „Incorrectly answered“ etc.).
    *   Aktivieren von Zusatzfiltern (z. B. „Questions with images only“ oder „IMPPact-relevante Themen“).
    *   Eingabe der Fragenanzahl (Question Count, z. B. 10 bis 40 Fragen; maximal 1000 pro Block).
4.  **Modus-Wahl:** Auswahl von „Study mode“ (Lernmodus) über Radiobuttons (1 Klick).
5.  **Sitzung starten:** Klick auf den grünen Button „Start“ bzw. „Loslegen“ (1 Klick).
6.  **Fragenbearbeitung & Hilfsmittelführung:** Die klinische Vignette (Falltext) wird mit den Antwortoptionen (A–E/F) geladen. Der Nutzer kann im Fragenfenster auf **insgesamt 7 integrierte Hilfswerkzeuge/Tipps** zurückgreifen:
    *   *Tipp 1 (KEY INFO):* Hebt die entscheidenden Schlagwörter im Falltext gelb/blau hervor (Tastatur-Shortcut: `Q`).
    *   *Tipp 2 (ATTENDING TIP / Oberarzt-Tipp):* Blendet ein Hinweisfeld mit einem klinischen Gedankengang ein, ohne die Lösung direkt vorwegzunehmen (Tastatur-Shortcut: `P`).
    *   *Tipp 3 (LABS):* Öffnet ein durchsuchbares Overlay mit medizinischen Labor-Referenzwerten.
    *   *Tipp 4 (Durchstreich-Funktion):* Ermöglicht das visuelle Ausschließen unplausibler Antwortoptionen per Klick auf ein kleines „X“.
    *   *Tipp 5 (GET ANKI CARDS):* Sucht und listet passende Anki-Lernkarten auf.
    *   *Tipp 6 (ADD NOTES):* Fügt persönliche Notizen direkt an die Frage an.
    *   *Tipp 7 (IMAGE OVERLAY):* Blendet bei Fragen mit Röntgen- oder CT-Bildern farbige Befundmarkierungen ein.
7.  **Antwortabgabe und binnendifferenziertes Feedback:** Nach Auswahl einer falschen Antwort wird diese rot markiert. Die richtige Lösung wird noch nicht verraten, der Nutzer erhält im Lernmodus eine **zweite Chance** („Zweitwahl“), um eine andere Option anzuklicken.
8.  **Detaillierte Auswertung:** Nach korrekter Beantwortung (grüner Haken) klappen für alle Antwortoptionen (richtige wie falsche) detaillierte pathophysiologische Begründungen auf. Community-Statistiken zeigen die prozentuale Antwortverteilung aller Nutzer an.
9.  **Wissensrückkopplung (Split-Screen):** Ein Klick auf den Button „Zugehörige Lernkarte öffnen“ teilt den Bildschirm. Rechts öffnet sich der Bibliotheksartikel, wobei die exakte Textpassage, welche die Frage beantwortet, **grün hervorgehoben** ist.

### 2. Arzneimittel-Wechselwirkungs-Check (Drug Interactions)
Der Prozess zur Überprüfung potenzieller Risiken bei Medikamenten-Kombinationen (Quellen: Video 40, 42, 43, 45, 46):

1.  **Tool-Einstieg:** Klick auf die Kachel „Drug Interactions“ auf der Startseite oder im Hamburger-Menü (1 Klick).
2.  **Erstes Element suchen:** Klick in das Eingabefeld „Enter item name“. Bei der Freitexteingabe unterstützen **zahlreiche Autocomplete-Vorschläge** (bis zu 18 Vorschläge live), die exakt nach Applikationsform (z. B. systemisch vs. oral inhalation) und Stoffklasse unterscheiden.
3.  **Element hinzufügen:** Auswahl des gewünschten Wirkstoffs, Markenprodukts oder frei verkäuflichen Genussmittels (z. B. „Grüner Tee“) aus der Vorschlagsliste. Das Element erscheint in der aktiven „Item List“ (1 Klick).
4.  **Weitere Elemente hinzufügen:** Wiederholung des Such- und Auswahlschritts für alle weiteren zu prüfenden Substanzen.
5.  **Analyse ausführen:** Klick auf den blauen Button „Analyze“ (1 Klick).
6.  **Visuelle Risikobewertung erfassen:** Die Ergebnisseite präsentiert eine farbcodierte Ampel-Klassifizierung der Wechselwirkungen:
    *   `X` (Rot): *Avoid combination* (Kombination strikt vermeiden).
    *   `D` (Orange): *Consider therapy modification* (Therapieanpassung erwägen).
    *   `C` (Gelb): *Monitor therapy* (Therapie engmaschig überwachen).
    *   `B` (Hellgrün): *No action needed* (Keine Maßnahme erforderlich).
    *   `A` (Blau): *No known interaction* (Keine Wechselwirkung bekannt).
7.  **Spezifische Monografie aufrufen:** Klick auf den verlinkten Befund öffnet die wissenschaftliche Begründung mit detaillierten Abschnitten zu Patientenmanagement, biologischem Interaktionsmechanismus, betroffenen Kombinationspartnern und Literaturquellen (1 Klick).
8.  **Zurücksetzen:** Klick auf „Clear List“ leert alle Einträge für eine neue Prüfung (1 Klick).

### 3. Arzneimittel-Identifikation (Drug ID)
Der strukturierte Prozess zur Identifikation unbekannter Tabletten anhand physischer Merkmale (Quelle: Video 43):

1.  **Tool-Einstieg:** Klick auf die Startseiten-Kachel „Drug ID“ (1 Klick).
2.  **Merkmals-Spezifikation (Formular):**
    *   *Prägung:* Eingabe von Text-/Zahlenprägungen der Tablette bei „Imprint Side 1“ oder „Side 2“.
    *   *Darreichungsform:* Auswahl unter „Dosage Form“ (z. B. Tippen auf „Tablet“) (1 Klick).
    *   *Form:* Auswahl der Geometrie unter „Shape“ (z. B. Tippen auf „6 sided“ / sechseckig) (1 Klick).
    *   *Farbe:* Auswahl der Farbe unter „Color“ (z. B. Tippen auf „Orange“) (1 Klick).
3.  **Echtzeit-Trefferabgleich:** Eine dynamische Anzeige meldet bereits während der Parameterauswahl die exakte Zahl der Übereinstimmungen (z. B. „Matches: 4“).
4.  **Ergebnisse anfordern:** Klick auf den Button „Find a Match“ (1 Klick).
5.  **Visuelle Verifikation:** Die App generiert eine Trefferliste mit hochauflösenden Vorder- und Rückseiten-Fotos der Tabletten mitsamt Generika-Name, Hersteller und Wirkstärke.

### 4. Chatbasierte KI-Suche (AI Mode)
Der Ablauf einer komplexen, freiformulierten Fachabfrage über das integrierte KI-System (Quelle: Video 26, 27):

1.  **Abfrage eingeben:** Tippen einer komplexen Frage (z. B. „Wie hoch sollte das TSH bei einer Frau mit Kinderwunsch sein...“) in die Suchmaske und Klick auf den Sende-Button (1 Klick).
2.  **Transparente Status-Anzeige:** Das System visualisiert die im Hintergrund ablaufenden Bearbeitungsschritte textuell über rotierende Status-Meldungen:
    *   *Schritt 1:* „Stelle Informationen aus AMBOSS-Kapiteln zusammen...“ (Datenbeschaffung aus verifizierter Fachbibliothek).
    *   *Schritt 2:* „Optimiere die Antwort...“ (Strukturierung und Leitlinien-Abgleich).
3.  **Strukturierte Ergebnisausgabe:** Die Antwort wird unter der Sektion „Auf einen Blick“ in prägnanten Bulletpoints und übersichtlichen Wenn-Dann-Tabellen ausgegeben.
4.  **Quellen-Verifikation (Inline-Zitate):** Jedes von der KI generierte medizinische Statement ist am Zeilenende mit einem hellblauen Quellensymbol verknüpft (z. B. `[AMBOSS-Kapitel]`).
5.  **Vorschau-Tooltip:** Das Tippen/Hovern über das Quellensymbol öffnet ein schwebendes Vorschaufenster (z. B. „AMBOSS - Hypothyreose“), das den Zielartikel anzeigt, ohne die Chatseite direkt zu verlassen (1 Klick).

---

## Weitere Bildschirme

### 1. Artikelansicht (Library / Learning Card)
*   **Strukturierte Gliederung:** Ein linkes, ständig mitlaufendes Inhaltsverzeichnis ermöglicht das direkte Springen zu Kernkapiteln (Abstract, Ätiologie, Pathophysiologie, Diagnostik, Therapie). Alle Sektionen sind standardmäßig eingeklappt (Akkordeon-Struktur) und können gesammelt über den Button „EXPAND ALL SECTIONS“ (oder per Leertaste in der Web-Fassung) geöffnet werden.
*   **Rollen-Umschalter:** Ein Modus-Kippschalter im Artikelkopf erlaubt den nahtlosen Wechsel der Inhaltstiefe zwischen „CLINICAL SCIENCES“ (tiefes Grundlagen- und Prüfungswissen) und „CLINICIAN“ (kompaktes Praxiswissen, Notfall-Checklisten, Arzneimitteldosierungen am Point-of-Care).
*   **Informationsreduktion (High-Yield):** Ein Schieberegler „High-Yield“ komprimiert den Artikel auf prüfungsrelevante Kernaussagen. Unwichtige Textpassagen werden ausgeblendet oder ausgegraut, während examensrelevante Schlüsselbegriffe gelb hervorgehoben werden (Farbintensität zeigt die historische Fragehäufigkeit im Examen an).
*   **Lernradar:** Ein zuschaltbarer Filter markiert Fachbegriffe im Text rot, die der Nutzer in seinen persönlichen Kreuzsitzungen zuvor falsch beantwortet hat.
*   **Interaktives Bildmaterial & Spezial-Viewer:**
    *   *SmartZoom:* Virtuelle Mikroskopie für Histo-Präparate mit stufenlosem Zoom und ein-/ausblendbaren klickbaren Nadelmarkierungen (Landmarks) für den Selbttest.
    *   *Befund-Overlays:* Röntgen-, CT- und MRT-Aufnahmen besitzen ein zuschaltbares Overlay. Bei Aktivierung werden pathologische Zonen farbig markiert und mit radiologischen Befundtexten unterlegt.
    *   *Schnittbild-Scroller (Video 30):* Ein vertikaler Schieberegler erlaubt das schichtweise Durchscrollen von axialen CT-Scans inklusive digitaler Messwerkzeuge für Distanzen und Winkel.
    *   *3D-Anatomiemodell (Video 30):* Vollständig rotier- und zoombares 3D-Modell (z. B. Schädel) mit integrierter Schere (Schnittwerkzeug zum Freilegen tieferer Strukturen) und zuschaltbaren Labeln.
    *   *Checklisten (Video 12):* Interaktive, abhaksbare Behandlungsschritte für akute Notfälle direkt in der Artikelansicht.
    *   *Quizzes:* Integrierte Tabellenquizzes (ausgegraute Zellen werden per Klick aufgedeckt) und anatomische Beschriftungsquizzes.
*   **Personalisierung:** Am Ende jeder Sektion befindet sich das Eingabefeld „Your notes“ / „Eigene Ergänzungen“ mit einem Rich-Text-Editor zur dauerhaften Speicherung persönlicher Ergänzungen, die auch mit Kollegen geteilt werden können.

### 2. Analyse, Fortschritt & Score Predictor
*   **Statistik-Dashboard (Performance):**
    *   *Erfolgskurven:* Liniendiagramme zeigen die Erfolgsquote im Zeitverlauf (täglich vs. kumulativ) über verschiedene Zeitfilter (gesamter Zeitraum, 6 Wochen, 2 Wochen).
    *   *Aktivitäts-Diagramm:* Balken- oder Flächendiagramme visualisieren das tägliche Fragenbeantwortungs-Volumen.
    *   *Antwortprofile (Vier Donut-Charts):* „Overall Results“, „Initial Answer Profile“ (Erstversuche), „Latest Answer Profile“ (Letzte Versuche) und „Qbank Completion“ (Fertigstellungsgrad der Fragenbank).
    *   *Peer-Group-Vergleich:* Darstellung der eigenen Leistung als Perzentil-Rang auf einer Gaußschen Normalverteilungskurve.
*   **Punkte-Vorhersage (Score Predictor):** Bietet eine datenbasierte Prognose des kommenden Prüfungsergebnisses (z. B. „Predicted Score: 265“, „99% Probability of passing“), ergänzt durch einen zeitlichen Verlaufsgraphen und eine Tabelle manuell eingetragener Testprüfungen.
*   **Lernempfehlungen (Study Recommendations):**
    *   Eine dynamische To-do-Liste von Themenfeldern (nach Artikeln, Disziplinen oder Systemen sortiert), bei denen die höchsten Fehlerraten vorliegen.
    *   *Berechnungsgrundlage:* Kombiniert die persönliche Fehlerquote mit der Relevanzgewichtung des Themas (z. B. historische IMPPact- oder NBME-Prüfungshäufigkeit).
    *   *Direktaktion:* Jede Empfehlung besitzt einen `+ QBANK`-Button, um sofort eine spezifische Übungssitzung zu dieser Schwachstelle zu starten.

### 3. Lernplan (Study plans)
*   **Vorgefertigte Examenspläne:** Strukturierte Stoffverteilungspläne für Staatsexamen, Facharztprüfungen oder Semesterklausuren (z. B. „Step 1 Condensed: 30 Topics in 30 Days“).
*   **Tages-Aufgaben-Module:** Jeder Lerntag (z. B. „Tag 10 - Innere Medizin“) listet präzise die zu lesenden Artikel und die zu kreuzenden Fragenblöcke mit einem täglichen Fortschrittsbalken auf.
*   **Custom Study Plan Builder (Lernplan-Generator):**
    *   *Schritt 1 (Ziele definieren):* Auswahl der Prüfung, Eingabe des Prüfungsdatums (Ziel-Enddatum) und Definition der zu berücksichtigenden Fragen-Historie (z. B. „nur falsch beantwortete Fragen“).
    *   *Schritt 2 (Routine festlegen):* Schieberegler zur Festlegung der täglichen Lernstunden und Checkboxen für die wöchentlichen Lerntage. Das System berechnet in Echtzeit, ob das Lernvolumen im definierten Zeitraum bewältigt werden kann.

### 4. Anki-Zusatz (Plugin & Integrationen)
*   **Begriffs-Erkennung auf Lernkarten:** Das installierte Desktop-Add-on erkennt medizinische Fachbegriffe auf Anki-Karteikarten automatisch und unterstreicht sie farbig (Farbe im Add-on-Einstellungsmenü frei konfigurierbar).
*   **Hover-Pop-up-Lexikon:** Fährt der Nutzer mit der Maus über den unterstrichenen Begriff, öffnet sich direkt in Anki ein Pop-up-Kästchen mit Begriffstitel, Abkürzungen, Kurzdefinition und einem wischbaren Bilder-Karussell (Gewebeschnitte, anatomische Schemata).
*   **In-App-Viewer (Sidebar):** Ein Klick auf den Verweis im Pop-up öffnet den vollständigen Bibliotheksartikel in einer stufenlos anpassbaren rechten Seitenleiste („AMBOSS viewer“) direkt innerhalb der Anki-Anwendung, ohne dass ein externer Webbrowser gestartet werden muss.
*   **Ergonomische Shortcuts & Controller-Support:** Tastatur-Shortcuts (z. B. Pop-up öffnen, durchblättern, schließen, Seitenleiste toggeln) können auf die Tasten eines externen Gaming-Controllers (z. B. PlayStation-Gamepad) gemappt werden.
*   **Zwei-Wege-Synchronisation (Anki <-> Qbank):**
    *   *Anki-Startseite:* Ein Qbank-Widget zeigt automatisch Fragen an, die thematisch zu den kürzlich gelernten („matured“) Anki-Karten passen.
    *   *Anki-Browser:* Der Nutzer kann getaggte Karten markieren und über einen Button „Start AMBOSS Qbank Session“ eine spezifische Fragensitzung zu genau diesen Karten in der Anki-Seitenleiste starten.
    *   *Qbank-Export:* In einer falsch beantworteten Qbank-Frage öffnet der Button „GET ANKI CARDS“ ein Fenster mit den passenden AnKing-Karten. Der Button „Copy Anki query“ kopiert einen spezifischen Suchcode, der im Anki-Browser eingefügt werden kann, um die exakten Karteikarten aufzurufen.

### 5. Konto / Anmeldung / Abgleich
*   **Registrierungs- und Onboarding-Profileinstellungen:**
    *   Unter „Career & study profile“ werden detaillierte Nutzerprofile erfasst: Ausbildungsstatus (Medizinstudent, Arzt, Pflegekraft), Universität, Abschlussjahr, sekundäre E-Mail-Adresse und das aktuelle Prüfungsziel mitsamt Zieldatum.
    *   *Nachteilsausgleich:* Option zur Aktivierung verlängerter Prüfungszeiten im System.
    *   *Heilberufe-Freigabe:* Häkchen-Option zur Bestätigung der Heilberufszugehörigkeit, um die Anzeige verschreibungspflichtiger Medikamenten-Handelsnamen freizuschalten.
*   **Login-Optionen:** Klassisch per E-Mail und Passwort (inklusive Passwort-Sichtbarkeitsschalter „Show“), alternative Logins über Facebook, Google sowie institutionalisierte Zugänge über Single Sign-On (SSO, OpenAthens, Shibboleth).
*   **Cloud-Synchronisation:** Alle persönlichen Ergänzungen, Lesezeichen, Notizen, der Suchverlauf und der Lernfortschritt in der Fragenbank werden automatisch serverseitig mit dem Benutzerkonto synchronisiert. Die Daten bleiben auch bei vorübergehender Pausierung des Abonnements dauerhaft erhalten.
*   **Gerätelimitierung:** Zur Missbrauchsvermeidung von institutionellen Accounts ist der aktive Login pro Benutzerkonto auf maximal zwei mobile Geräte gleichzeitig limitiert.

---

## Einstieg und Bezahlseite

### 1. Registrierungs- und Verifizierungsmodelle
*   **Klassischer Einstieg:** Registrierung via Webbrowser durch Ausfüllen des Datenprofils, Anfordern eines 6-stelligen Bestätigungscodes per E-Mail und Aktivieren des Kontos.
*   **Institutioneller Zugang (Campus- und Klinik-Lizenzen):**
    *   *WLAN-Erkennung:* Automatische Lizenzfreischaltung, wenn das Gerät im physischen Netzwerk der Universität oder Klinik registriert wird.
    *   *Institutions-Sign-In:* Dropdown-Auswahl der Hochschule zur Freischaltung über Single Sign-On (Shibboleth/OpenAthens).
    *   *Gutscheincodes:* Eingabefeld „Redeem a code“ / „Freischaltcode einlösen“ in den Kontoeinstellungen zur Aktivierung spezifischer Zugänge.
*   **Re-Verifizierungs-Hürde:** Institutionelle Zugänge erfordern zur Missbrauchs- und Lizenzkontrolle einen regelmäßigen Online-Abgleich. Der mobile App-Zugang verfällt, wenn sich der Nutzer nicht mindestens einmal alle 90 Tage (früher 30 Tage, siehe Widersprüche) aus dem physischen Netzwerk der Institution oder über deren Bibliotheksportal neu authentifiziert.

### 2. Tarife und Bezahlstufen (Quellen: Video 2, 6, 32, 33)
Preise werden transparent in Stufen angeboten (Sonderangebote wie Gruppenrabatte oder Stipendien-Guthaben sind über Freischaltformulare aktivierbar).

**Gültiges 2026-Preismodell (Video 6):**
*   **Abonnement-Optionen:**
    *   `Monthly` (Monatliche Abrechnung): **$19.99 / Monat**
    *   `Yearly` (Jährliche Abrechnung, 38 % Ersparnis): **$12.42 / Monat** (abgerechnet als $149.00 / Jahr)
    *   `Student Life` (Einmalzahlung für das gesamte Studium): **$1,199.00**
*   **Add-on-Optionen:** „Questions Upgrade“ für unbegrenzten Zugang zur Fragenbank (für Standard-Abonnements).

**Historisches, abgelöstes US-Preismodell (Video 32, 33 - siehe Widersprüche):**
*   *STANDARD-Tarife (Unbegrenzte Bibliothek & 50 Fragen/Monat):* 1 Monat: $5.00 | 3 Monate: $13.00 | 6 Monate: $24.00 | 12 Monate: $45.00
*   *PLUS-Tarife (Unbegrenzte Bibliothek & Unbegrenzte Fragen):* 1 Monat: $48.00 | 3 Monate: $123.00 | 6 Monate: $235.00 | 12 Monate: $365.00

**Zahlungsgarantien und Testlaufzeiten:**
*   **Gratis-Testzeit:** Standardmäßig **5 Tage** kostenloser Testzugang bei Neuregistrierung (Video 5, 11, 21, 30, 32, 33).
*   **Geld-zurück-Garantie:** **30 Tage** Geld-zurück-Garantie bei Unzufriedenheit (Video 2, 6, 8).
*   **Gratis-Grenze:** Kostenlose Testzugänge erlauben das Sichten einer limitierten Anzahl an Artikeln und Fragen, bevor die Paywall blockiert.

---

## Stärken und Beschwerden

### Stärken laut Videos
*   **Didaktische Verzahnung:** Der nahtlose Übergang von falsch beantworteten Fragen zu den passenden, grün hervorgehobenen Lösungsabschnitten in den Bibliotheksartikeln (Split-Screen) eliminiert zeitaufwendige Quellensuchen.
*   **Point-of-Care-Werkzeuge:** Der sofortige Zugriff auf Notfall-Checklisten, Arzneimittel-Wechselwirkungen und medizinische Rechner direkt auf der mobilen Startseite erleichtert die Arbeit auf Station.
*   **Adaptierbare Informationstiefe:** Die Möglichkeit, Artikel per Knopfdruck auf „High-Yield“-Fakten zu reduzieren oder zwischen Studierenden- und Kliniker-Ansichten zu wechseln, verhindert Informationsüberlastung.
*   **Interaktive Medienführung:** CT-Schnittbild-Scroller, virtuelle Gewebemikroskope (SmartZoom) mit ausblendbaren Landmarks und farbige Röntgen-Overlays unterstützen visuelle Lerntypen effektiv.
*   **Schnittstellen-Erweiterbarkeit:** Die Zwei-Wege-Integration mit Anki erlaubt das Nutzen der Fachbibliothek direkt in externen Karteikarten-Programmen.
*   **Evidenzbasierter KI-Modus:** Der „AI Mode“ liefert schnelle, gut strukturierte Antworten, bei denen jede Behauptung transparent mit Quellenzitaten belegt und im Tooltip vorschau-fähig ist.

### Beschwerden und Schwächen laut Videos
*   **Mühsame Re-Verifizierung:** Die Pflicht zur physischen Neuanmeldung im Kliniknetzwerk alle 90 Tage zur Aufrechterhaltung des mobilen App-Zugangs wird als lästige Hürde empfunden.
*   **Redundante Datenpflege:** Das Fehlen einer globalen Speichertaste in der Profilverwaltung zwingt Nutzer dazu, jede Unterrubrik (Adresse, Rolle, Präferenzen) einzeln über separate „Update“-Buttons zu sichern.
*   **Künstliche Funktionseinschränkungen:** Sperrung fortschrittlicher Leitlinien-Tools (Pathways, Lab Interpretation) hinter teureren Premium-Lizenzen (Advanced-Tarife) sowie Zusatzkosten für Meditricks-Eselsbrücken trotz aktiver Campuslizenz.
*   **Unvollständige Funktionsbereiche:** Das Fragen-Kreuzen (Qbank) für Pflegeberufe und CNE-Fortbildungen ist teilweise noch nicht einsatzbereit („Bald verfügbar“-Platzhalter).
*   **Überschaubare Videobibliothek:** Die Plattformen sind primär text- und fragenbasiert aufgebaut; das Angebot an strukturierten Erklärvideos ist vergleichsweise gering.
*   **Altmodisches UI/UX-Design:** Speziell die Benutzeroberfläche von UpToDate wird von Nutzern teilweise als altmodisch empfunden; es fehlen integrierte Zitations-Werkzeuge.

---

## Empfehlungen für unsere App

1.  **Integrierter Single-App-Moduswechsel:** Statt wie die Konkurrenz zwei getrennte mobile Apps anzubieten („Wissen-App“ und „Kreuzen-App“), sollte unsere App als All-in-One-Anwendung konzipiert werden. Über einen gut erreichbaren Tab-Switch wechselt die Oberfläche fließend zwischen Lern-Bibliothek, interaktivem Kreuzen und schnellen Point-of-Care-Hilfen.
2.  **Kontextuelle Inline-Hilfen für Fachbegriffe:** Jeder medizinische Begriff in unseren Texten und Fragen sollte mit einem interaktiven Tooltip hinterlegt sein. Bei Berührung öffnet sich ein schwebendes Mini-Erklärfenster (Kurzdefinition + medizinisches Bild), ohne dass der Nutzer den Lesefluss unterbrechen muss.
3.  **GPS- und Geofencing-Lizenzprüfung:** Um die lästige 90-Tage-Campus-Anmeldung der Konkurrenz zu umgehen, sollte unsere App eine Hintergrund-Verifizierung via GPS oder Klinik-WLAN-Erkennung nutzen. Sobald sich das Smartphone im Bereich des lizenzierten Krankenhauses befindet, verlängert sich die mobile Lizenz geräuschlos im Hintergrund.
4.  **Auto-Visualisierung für klinische Daten:** Unser KI-Suchschlitz sollte mit einer „Auto-Viz“-Logik ausgestattet werden. Gibt ein Nutzer Laborparameter oder Therapieverläufe ein, entscheidet das System selbstständig, ob die Antwort als prägnante Bulletpoints, strukturierte Dosis-Tabelle oder interaktiver Krankheitsverlauf-Graph visualisiert wird.
5.  **Gamifizierung statischer Abbildungen:** Wir sollten alle anatomischen und histologischen Grafiken von Anfang an mit einem integrierten „Quiz-Modus“ ausstatten. Auf Knopfdruck werden alle Beschriftungen verdeckt, und der Nutzer kann sich spielerisch selbst abfragen (aktives Erinnern statt passives Betrachten).
6.  **Schnittstellenoffener Export (Anki/Notizen):** Im Gegensatz zur Konkurrenz, bei der eigene Notizen im System gefangen sind, sollte unsere App eine offene Export-Schnittstelle bieten. Gelesene Artikelabschnitte oder falsch beantwortete Fragen inklusive Erklärung können mit einem Klick direkt als fertig formatierte Anki-Karteikarten exportiert oder in externen Notizprogrammen (z. B. Notion) abgelegt werden.
7.  **Zweistufiges Antwort-Feedback:** Bei fehlerhaften Eingaben im Übungsmodus wird die falsche Antwort rot markiert und sofort ein gezielter didaktischer Hinweis (Dozenten-Tipp) eingeblendet, warum dieser Denkpfad falsch ist. Die korrekte Lösung bleibt verdeckt, um den Nutzer zum erneuten Nachdenken anzuregen.
8.  **Globale Speichertaste im Profil:** Zur Steigerung der Usability wird die Profilverwaltung mit einer einzigen, persistenten Speichertaste am unteren Bildschirmrand versehen. Alle Änderungen (Rolle, Fachrichtung, Benachrichtigungs-Präferenzen) werden in einer einzigen Transaktion synchronisiert.

---

## Lücken

Die folgenden Aspekte werden in keinem der analysierten Videos visuell oder inhaltlich dargestellt:
*   **Technischer Synchronisations-Algorithmus:** Wie der Datenabgleich und Konfliktlösungen bei gleichzeitiger Offline-Nutzung auf mehreren Geräten im Hintergrund gelöst werden.
*   **Kaufprozess hinter der Paywall:** Der genaue Ablauf des Bezahlvorgangs (z. B. Kreditkarten-Eingabemasken, Anbindung von Apple Pay oder Google Pay).
*   **Integration lokaler Hausleitlinien:** Wie eine Klinik eigene, abweichende Hausleitlinien oder spezifische Antibiogramme in die Standard-Enzyklopädie einspeisen kann, ohne die globale Redaktionsdatenbank zu überschreiben.
*   **Leistungsgrenzen des Offline-Modus:** Ob hochkomplexe interaktive Medien (wie das rotierende 3D-Schädelmodell oder der CT-Schnittbild-Scroller) vollständig offline auf dem Mobilgerät gerendert werden können oder dafür eine aktive Serververbindung zwingend erforderlich ist.

---

## Widersprüche zwischen den Videos

### 1. Re-Verifizierungs-Intervall für mobilen Zugang (UpToDate)
*   **Video 15 (Zeitmarke 01:31):** Hier wird explizit erklärt, dass der mobile Zugang über eine Universitätslizenz nach genau **1 Monat (30 Tage)** verfällt und eine Neuanmeldung am Campus-PC erfordert.
*   **Video 34 (Zeitmarke 01:56), Video 38 (Zeitmarke 02:06) & Video 39 (Zeitmarke 07:36):** Diese neueren Videos dokumentieren ein Re-Verifizierungs-Intervall von **90 Tagen**.
*   *Abwägung:* Das neuere Intervall von **90 Tagen** gilt als aktueller Standard.

### 2. AMBOSS-Preise und Tarifstruktur
*   **Video 32 (Zeitmarke 30:31) & Video 33 (Zeitmarke 31:18) [Stand 2018]:** Weisen zwei starre Tarifklassen aus: *Standard* (Bibliothek flat + 50 Fragen/Monat ab $5/Monat) und *Plus* (Bibliothek flat + Qbank flat ab $48/Monat).
*   **Video 2 (Zeitmarke 00:00) [Stand 2020]:** Zeigt signifikant erhöhte Plus-Tarife (1 Monat Plus für $59.00, 12 Monate Plus für $379.00).
*   **Video 6 (Zeitmarke 10:49) [Stand 2026]:** Präsentiert ein völlig verändertes Tarifmodell mit den Hauptstufen *Monthly* ($19.99/Monat), *Yearly* ($12.42/Monat) und der Lifetime-Einmalzahlung *Student Life* ($1,199.00). Fragenflatrates werden hier flexibel über ein „Questions Upgrade“ als Add-on zugebucht.
*   *Abwägung:* Das modernere, flexiblere Preismodell aus **Video 6 (2026)** gilt als aktuell gültige Fassung.

### 3. AMBOSS-Menüstruktur im Web-Interface
*   **Video 1 (01:20), Video 2 (03:55), Video 8 (05:36) & Video 25 (00:05):** Zeigen eine einfache linke Seitenleiste mit 5 bis 6 Standard-Icons (Overview, Library, Qbank, Analysis, Shop/Store, Account).
*   **Video 5 (01:02) & Video 11 (00:13):** Listen eine erweiterte Seitenleiste mit 7 bzw. 8 Navigationspunkten (inkl. „Help Center & Legal Info“).
*   **Video 6 (03:07) [Stand 2026] & Video 17 (03:32):** Zeigen eine völlig neue Struktur mit einer globalen oberen Navigationsleiste (Learning, Clinical Care, Teaching), die den Inhalt der linken Seitenleiste dynamisch austauscht und den „AI Mode“ als eigenen Menüpunkt integriert.
*   *Abwägung:* Die dynamische, dreigeteilte Struktur aus **Video 6 (2026)** stellt die gültige, modernere Fassung dar.

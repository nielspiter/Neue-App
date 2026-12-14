# Flug-Tracker · Video 34: How To Track Any Aircraft (using Flightradar24)

Link: https://www.youtube.com/watch?v=THQKBMBEt40 · Zweck: Nr. 2 Flightradar24: Flugzeug suchen und verfolgen, Grundlagen · ausgewertet 2026-12-14 19:09 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 36890 ein / 7339 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die systematische Auswertung des bereitgestellten Videos für das App-Projekt „Flug-Tracker“ im Zweig `claude/flugtracker-leitbild`. 

*Hinweis zum Auftrag:* Da dieses Video (Video Nr. 34) die Web-Oberfläche von **Flightradar24** behandelt, wurden alle geforderten Punkte des Projekt-Chats auf dieses Video angewendet. Elemente, die spezifisch für Flighty oder mobile Apps sind (wie iOS-Live-Aktivitäten oder der dortige Einstiegs-Fragebogen), werden gemäß den Regeln wahrheitsgemäß als „nicht im Video“ ausgewiesen.

---

### Ablage-Pfad:
`docs/leitbild/videos/Startbahn/`

---

## Steckbrief

*   **Länge:** 06:39 Minuten
*   **Sprache:** Englisch
*   **Art:** Rundgang / Tutorial (Grundlagen zur Flugsuche und -verfolgung)
*   **Sichtbares Datum oder App-Fassung:** Erstellungsdatum im Video sichtbar als 07. September 2021 (03:41, 05:50). Web-Oberfläche von Flightradar24.
*   **Gerät:** Web-Browser (Desktop-Ansicht)
*   **Welche App(s) gezeigt werden:** Flightradar24 (Web-Version)

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video zur Identifikation:
1.  **00:01** Eine Weltkarte voller gelber Flugzeug-Icons (USA und Atlantik im Fokus).
2.  **00:01** Die linke Seitenleiste mit der Überschrift „Most tracked flights“ (Meistverfolgte Flüge) und einer Liste von Flügen (Platz 1: GCIRM).
3.  **00:01** Ein blaues Banner unten rechts mit der Aufschrift „Remove ads“ (Werbung entfernen) über einer Google-Anzeige.

---

## Befunde

### Menüleiste
*   **Obere Navigationsleiste (Web-Interface) (00:00):**
    *   Anzahl der Reiter: 8 Text-Links neben dem Logo.
    *   Reihenfolge und Namen: 
        1. „Apps“ (Apps)
        2. „Add coverage“ (Abdeckung hinzufügen)
        3. „Data / History“ (Daten / Verlauf)
        4. „Subscription plans“ (Abonnements)
        5. „Social“ (Soziale Medien)
        6. „Press“ (Presse)
        7. „About“ (Über uns)
        8. „Commercial services“ (Gewerbliche Dienste)
    *   Rechte Seite der oberen Leiste: Suchfeld „Search“ (Suchen) und Ansichts-Umschalter „View Map/List“ (Karte/Liste anzeigen).
*   **Untere Symbolleiste (Utility-Bar) (00:11):**
    *   Sechs runde Icons in der Mitte: 
        1. „Settings“ (Einstellungen)
        2. „Weather“ (Wetter)
        3. „Filters“ (Filter)
        4. „Bookmarks“ (Lesezeichen)
        5. „Widgets“ (Widgets)
        6. „Playback“ (Wiedergabe)

### Startseite von oben nach unten (00:00)
1.  **Kopfzeile:** Flightradar24-Logo, die 8 Hauptreiter der Website, Suchleiste und UTC-Uhrzeit (17:43 Uhr).
2.  **Hauptbereich (Zentrum):** Große interaktive Weltkarte mit tausenden Flugzeug-Icons.
3.  **Seitenleiste links:**
    *   „Most tracked flights“ (Meistverfolgte Flüge): Top 5 Liste mit Live-Zuschauerzahlen.
    *   „Statistics“ (Statistiken): Dropdown mit Live-Tracking-Zahlen.
    *   „Tweets“ (Beiträge von X/Twitter).
    *   „Blog posts“ (Blogbeiträge).
    *   Download-Buttons für den App Store und Google Play.
4.  **Fußzeile:** Die untere Symbolleiste mit den 6 Steuerungs-Icons (Settings, Weather, etc.) und ein „Upgrade“-Knopf unten links.

### Einstieg/Fragebogen Seite für Seite
*   **Nicht im Video:** Es wird kein Registrierungsprozess, Onboarding oder Fragebogen gezeigt. Der Nutzer befindet sich direkt auf der fertigen Benutzeroberfläche.

### Hauptaufgabe Schritt für Schritt

#### Kernaufgabe 1: Flugzeug auf der Karte suchen, Details aufrufen und verfolgen (01:58)
*   **Schritt 1 (01:58):** Karte mit der Maus verschieben („Pan“) und über das Scrollrad oder die Plus/Minus-Knöpfe zoomen („Zoom in and out“), um den gewünschten Luftraum einzugrenzen.
*   **Schritt 2 (02:04):** Den Mauszeiger über ein Flugzeug-Icon bewegen. Es erscheint ein kleines Overlay mit dem Rufzeichen („Call sign“) des Flugzeugs. *(Tipp 1: Ermöglicht schnelle Identifikation ohne Klicken).*
*   **Schritt 3 (02:11):** Das Flugzeug-Icon direkt anklicken. Es erscheint eine blaue Verbindungslinie auf der Karte, die den bisherigen Flugweg zeigt.
*   **Schritt 4 (02:12):** Auf der linken Seite öffnet sich die Detailkarte des Fluges mit folgenden Elementen von oben nach unten:
    *   Rufzeichen/Flugnummer („QR725 / QTR86E“) und Fluggesellschaft („Qatar Airways“).
    *   Foto des konkreten Flugzeugs (Quelle: jetphotos.com).
    *   Start- und Zielflughafen mit 3-Letter-Code („DOH“ nach „ORD“).
    *   Flugzeiten: Geplante („Scheduled“), tatsächliche („Actual“) und geschätzte („Estimated“) Abflugs- und Ankunftszeiten sowie der Verspätungsstatus (z. B. „+2:50 PM“).
    *   Fortschrittsbalken mit Flugzeug-Icon, verbleibender Distanz (z. B. „11,417 km“) und verbleibender Zeit („13:25“).
*   **Schritt 5 (02:32):** In der Detailkarte nach unten scrollen, um technische Daten zu sehen: Flugzeugtyp („Boeing 777-302(ER)“), Registrierung („A7-BEF“), Alter („Age“), kalibrierte Höhe („Calibrated altitude“), Steig-/Sinkrate („Vertical speed“), Geschwindigkeit über Grund („Ground speed“) und historische Flüge des Flugzeugs. *(Tipp 2: Manche tieferen historischen Daten sind mit einem kleinen Vorhängeschloss versehen und erfordern ein Abo, aber die Basisdaten sind gratis).*
*   *Anzahl der Tipps für Aufgabe 1: 2 Tipps.*

#### Kernaufgabe 2: Gezielte Suche nach einem Flugzeug oder Flug (03:01)
*   **Schritt 1 (03:05):** Auf die Suchleiste „Search“ oben rechts klicken.
*   **Schritt 2 (03:09):** Suchbegriff eingeben. Möglich sind: Registrierungsnummer des Flugzeugs, Rufzeichen oder die Flugnummer (z. B. „ek215“).
    *   *(Tipp 3: Die Registrierungsnummer befindet sich am Flugzeugheck nahe dem Leitwerk (03:18)).*
    *   *(Tipp 4: Die Flugnummer steht auf der Buchungsbestätigung oder kann über Google Flights/Skyscanner ermittelt werden (03:22)).*
*   **Schritt 3 (03:12):** Aus der Dropdown-Ergebnisliste den passenden Live-Flug oder einen geplanten Flug auswählen.
*   **Schritt 4 (03:31):** Wenn das Flugzeug gerade in der Luft ist, zoomt die Karte automatisch auf die aktuelle Position des Flugzeugs und öffnet die linke Detailkarte.
*   **Schritt 5 (03:37):** Wenn das Flugzeug aktuell nicht fliegt, öffnet sich eine Übersichtsseite mit dem Flugverlauf („Flight history“) der letzten Tage (Flugnummern, Abflugorte, Status „Landed“).
*   *Anzahl der Tipps für Aufgabe 2: 2 Tipps.*

#### Kernaufgabe 3: Filter anwenden (03:45)
*   **Schritt 1 (03:50):** Den Knopf „Filters“ (Filter) in der Fußzeile anklicken. Es öffnet sich das linke Filter-Menü.
*   **Schritt 2 (03:56):** Auf „+ New filter“ (Neuer Filter) klicken. Ein Dropdown mit Filtertypen erscheint (Call Sign/Airline, Airport, Altitude, Speed, Aircraft Type, Reg).
*   **Schritt 3 (04:01):** Filtertyp „Call sign (Airline)“ wählen und den dreistelligen ICAO-Code der Airline eingeben (z. B. „DLH“ für Lufthansa, „UAL“ für United, „BAW“ für British Airways). *(Tipp 5: Wenn man den ICAO-Code nicht weiß, kann man ihn einfach im Internet suchen (04:23)).* Die Karte zeigt sofort nur noch Flugzeuge dieser Fluggesellschaft.
*   **Schritt 4 (04:29):** Filtertyp „Aircraft type (ICAO)“ wählen, um nach Flugzeugmodellen zu filtern. Den ICAO-Typencode eingeben (z. B. „B744“ für Boeing 747-400 oder „A388“ für Airbus A380). *(Tipp 6: Auch diese Typencodes lassen sich über Google finden (04:58)).* Die Karte zeigt nur noch dieses Modell.
*   *Anzahl der Tipps für Aufgabe 3: 2 Tipps.*

### Ergebnis/Fortschritt/Verlauf
*   **Live-Fortschritt (02:15):** Ein Fortschrittsbalken im linken Menü visualisiert den aktuellen Weg zwischen Start- und Zielflughafen inklusive gelaufener Zeit und Restdistanz.
*   **Historischer Verlauf (Playback) (05:50):** Über den Button „Playback“ in der Fußzeile öffnet sich eine Zeitleiste am unteren Bildschirmrand. Hier kann ein Datum (z. B. „Tue, 07 Sep 2021“) und eine Uhrzeit eingestellt werden, um Flugbewegungen der Vergangenheit beschleunigt abzuspielen (05:53).

### Einstellungen/Profil
*   **Karteinstellungen („Settings“) (05:14):**
    *   Wahl aus 9 Kartendesigns („Map Style“): „Terrain“ (Standard), „Roadmap“, „Greyscale“, „Radar (blue)“, „Radar (dark)“, „Aubergine“, „Satellite“, „Hybrid“, „Black/White“ (05:15).
    *   Helligkeitsregler („Brightness“) als Schieberegler (05:24).
    *   Tag-/Nachtgrenze („Day/Night line“) über einen Kippschalter an-/ausschaltbar (05:25).
*   **Profil/Konto:** Nicht im Video (keine Profileinstellungen oder Login-Prozesse zu sehen).

### Bezahlseite
*   **Wann sie erscheint / getriggert wird:** 
    *   Beim Versuch, Premium-Daten wie detaillierte Wetterebenen („Weather“) hinzuzufügen (05:30).
    *   Im Filter-Menü bei erweiterten Einstellungen (Anzeige: „7-DAY FREE TRIAL“ / 7 Tage kostenlos testen) (04:08, 04:40).
    *   Bei gesperrten technischen Daten im Flug-Detailfenster (02:43).
*   **Stufen, Preise, Gratis-Grenze:** Nicht im Video (Preise und exakte Abo-Modelle werden im Video nicht eingeblendet oder vorgelesen). Es wird lediglich erwähnt, dass viele Basisdaten kostenlos sind und erweiterte Features ein Abonnement benötigen.

### Konto/Anmeldung
*   **Nicht im Video:** Es wird kein Anmeldevorgang oder die Erstellung eines Kontos gezeigt.

### Stärken und Beschwerden

*   **Stärken laut Video:**
    *   Sehr hohe Detailtiefe der Flugdaten (Alter, MSN, vertikale Geschwindigkeit) direkt abrufbar (02:32).
    *   Visuelle Unterscheidbarkeit der Flugzeug-Icons auf der Karte anhand der Triebwerksanzahl und Flugzeuggröße (z. B. 4 Triebwerke bei A380/B747, schmale Rumpfsymbole für B757) (01:19).
    *   Farbcodierung der Icons zur Erkennung der Tracking-Technologie (Gelb = ADS-B, Blau = Satellit) (01:43).
*   **Beschwerden / Einschränkungen im Video:**
    *   Prominente Werbeeinblendungen in der kostenfreien Version (Werbebanner rechts unten blockiert Kartensicht) (00:01).
    *   Wichtige Komfortfunktionen wie detailliertes Wetter (05:33) oder unbegrenzte Filter und historische Flugdaten (02:43) erfordern zwingend ein kostenpflichtiges Abonnement.

---

## Was für unsere App wichtig ist

1.  **Visuelles Feedback beim Hovern/Tippen:** Flightradar24 zeigt beim bloßen Bewegen des Cursors über ein Flugzeug das Rufzeichen an (02:04). Für unsere App sollten wir ein ähnliches, extrem schnelles visuelles Feedback (z. B. durch ein dezentes Pop-up beim Antippen oder Halten) integrieren, ohne dass der Nutzer direkt die Detailseite öffnen muss.
2.  **Visuelle Flugzeug-Diversifikation:** Die Flightradar-Karte nutzt maßgeschneiderte Icons je nach Flugzeugtyp (Größe, Triebwerksanzahl, Privatjet vs. Passagierflugzeug) (01:19). Das erhöht die Hochwertigkeit der Karte enorm. Für unser Leitbild sollten wir ebenfalls ein Set aus 4–6 unterschiedlichen Flugzeug-Icons für die Kartendarstellung entwerfen.
3.  **Such-Flexibilität:** Die Suche erlaubt die schmerzfreie Eingabe von Flugnummern, Registrierungen oder Airlines in *einem einzigen* Suchfeld (03:08). Dieses intuitive „Single-Search-Field“-Muster sollten wir unbedingt für unsere App übernehmen.
4.  **Flugverlauf als Fallback:** Sucht der Nutzer nach einem Flugzeug, das aktuell nicht in der Luft ist, zeigt Flightradar eine übersichtliche Tabelle vergangener und zukünftiger Flüge an (03:37). Ein solcher „Fallback-Verlauf“ verhindert Sackgassen in der User-Journey unserer App.
5.  **Kompakte Detail-Hierarchie:** Das Detailfenster (02:12) ist meisterhaft strukturiert: Wichtigste Live-Daten (Flugnummer, Foto, Route, Fortschritt) oben, komplexe technische Daten (Höhe, Geschwindigkeit, Alter) erst nach dem Scrollen. Dieses Muster (Wichtiges zuerst, Details progressiv enthüllen) ist Pflicht für unser UI.

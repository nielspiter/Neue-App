# Leitbild aus Videos: JagdKarte

Grundlage: 25 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:16 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die sachliche Zusammenfassung der Video-Auswertungen als strukturiertes Leitbild für das App-Projekt „JagdKarte“, abgelegt unter `docs/leitbild/videos/JagdKarte/`.

---

## ## Kurzurteil (3 Sätze)
Der Markt für Jagd-Apps wird von hochintegrierten Plattformen (wie MyHunt/Jagdgefährte und onX Hunt) dominiert, die Luftbildkartierung, kollaborative Revierorganisation und präzise Witterungsdaten auf einer mobilen Oberfläche bündeln. Während komplexe Desktop-Behelfe (QGIS) oder kostenlose Google-Workarounds maximale Detailtiefe ohne Abogebühren bieten, scheitern sie im Jagdalltag an extrem hohem Einrichtungsaufwand und manuellen Synchronisationsbrüchen. Eine erfolgreiche Jagd-App muss daher den manuellen Aufwand durch smarte Importfunktionen minimieren, jagdrelevante Wetterbedingungen direkt visuell an Karten-Pins koppeln und intuitive Daten-Feeds für das Revier-Team bereitstellen.

---

## ## Menüleiste

Die Navigationsstruktur unterscheidet sich je nach Plattform, Version und Anbieter. Die Auswertungen zeigen für die Haupt-App (*Jagdgefährte / MyHunt / MyFieldsports*) eine deutliche Weiterentwicklung von einer zentralen Plus-Schaltfläche in der unteren Leiste hin zu einem schwebenden Aktions-Button (FAB) auf der Karte, was die Tab-Bar für funktionale Reiter freigibt.

### Mobile App-Menüleisten (Vergleich der Versionen und Mitbewerber)

| Position | Name original | Deutsch | Inhalt / Funktion | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- |
| **Jagdgefährte (Mobil, Neue Android-Fassung, 2024)** | | | *(HINWEIS: Das „+“-Symbol ist als schwebender Button auf der Karte platziert)* | **Video 21 (00:12)** |
| 1. Reiter | `"Map"` | Karte | Vollbild-Satellitenkarte des Reviers | Video 21 (00:12), Video 22 (00:13) |
| 2. Reiter | `"Feed"` / `"News"` | Neuigkeiten | Social-Feed der Jagdgemeinschaft / News | Video 21 (00:12), Video 22 (00:11) |
| 3. Reiter | `"Hunts"` / `"Hunt"` / `"Logbook"` | Jagden / Tagebuch | Jagdtagebuch, Abschussliste, Sichtungsverlauf | Video 21 (00:12), Video 22 (00:11), Video 23 (03:02) |
| 4. Reiter | `"Chat"` | Chat | Interner Revier-Chat & Aktivitäts-Protokoll | Video 21 (00:12), Video 23 (00:10) |
| 5. Reiter | `"Profile"` | Profil | Nutzerdaten, Ausrüstung, Dokumente, Abzeichen | Video 21 (00:12), Video 22 (00:11), Video 23 (00:10) |
| **Jagdgefährte (Mobil, Ältere/iOS-Fassung)** | | | *(HINWEIS: Zentraler Aktionsknopf in der Menüleiste)* | **Video 2 (00:07), Video 20 (00:15)** |
| 1. Reiter | `"Profil"` / `"News-Feed"` | Profil / News | Nutzerprofil bzw. News-Beiträge | Video 2 (00:07), Video 20 (00:35) |
| 2. Reiter | `"Meldung"` / `"Mappemonde"` | Karte | Satellitenkarte / Weltkarte | Video 2 (00:07), Video 20 (00:15), Video 24 (00:07) |
| **Mitte** | **Grüner Plus-Button `"+"`** | **Aktionsmenü** | **Zentraler Erstell-Button für Reviere und POIs** | **Video 2 (00:07), Video 24 (00:07)** |
| 3. Reiter | `"Tagebuch"` / `"Territoire"` | Tagebuch / Revier | Jagdtagebuch bzw. eigene Reviereinstellungen | Video 2 (00:07), Video 24 (00:07) |
| 4. Reiter | `"Mehr"` / `"Carnet de..."` | Mehr / Abschussbuch | Einstellungen bzw. Beuteregister | Video 2 (00:07), Video 24 (00:07) |
| **onX Hunt (Mobil)** | | | | **Video 4 (10:56), Video 14 (04:04)** |
| 1. Reiter | `"Map Layers"` | Kartenebenen | Verwaltung und Auswahl von Overlays | Video 14 (04:04) |
| 2. Reiter | `"Offline Maps"` | Offline-Karten | Herunterladen und Verwalten von Kartensegmenten | Video 14 (04:04) |
| 3. Reiter | `"My Content"` | Meine Inhalte | Gespeicherte Wegpunkte, Linien, Flächen, Ordner | Video 14 (04:04) |
| 4. Reiter | `"Tools"` / `"Tracker"` | Werkzeuge / Tracker | Messwerkzeuge bzw. GPS-Spuraufzeichnung | Video 4 (10:56), Video 14 (04:04) |
| 5. Reiter | `"Go Hunt"` | Los jagen | Startet aktiven Jagdmodus | Video 14 (04:04) |
| **Huntstand (Mobil)** | | | | **Video 27 (10:06)** |
| 1. Reiter | `"OBJECTS"` | Objekte | Wegpunkte und Kartenelemente | Video 27 (10:06) |
| 2. Reiter | `"HARVESTS"` | Abschüsse | Eingetragene Erlegungen | Video 27 (10:06) |
| 3. Reiter | `"SIGHTINGS"` | Sichtungen | Eingetragene Wildbeobachtungen | Video 27 (10:06) |
| 4. Reiter | `"TRAILCAMS"` | Wildkameras | Wildkamera-Verwaltung | Video 27 (10:06) |
| 5. Reiter | `"RESERVE"` | Reservierungen | Hochsitz-Buchungen | Video 27 (10:06) |

### Web- und Desktop-Menüleisten

*   **Jagdgefährte Web-App (Seitenleiste links, von oben nach unten; Video 7, 8, 19):**
    1.  *Logo-Icon:* Zurück zur Hauptseite/Home (Video 19, 00:15).
    2.  *Profil-Icon:* „Dein Jagdgefährten-Profil“ (Video 8, 00:18; Video 19, 00:15).
    3.  *Karten-Icon:* Führt zur „Private Jagdkarte“ (Video 8, 00:18; Video 19, 00:15).
    4.  *Ordner- oder Jagd-Icon:* Jagdmenü / Reviereinstellungen (Video 8, 00:18; Video 19, 00:15).
    5.  *Logbuch-Icon:* Jagdtagebuch (Video 19, 00:15).
    6.  *Wetter-Icon:* Wetterdaten (Video 19, 00:15).
    7.  *Zahnrad-Icon:* Systemeinstellungen (Video 19, 00:15).
*   **onX Hunt Web-App (Seitenleiste links, von oben nach unten; Video 4, 5, 14):**
    1.  *Rotes „X“:* Menü einklappen/ausklappen (Video 4, 01:13).
    2.  *Lupe („Search“):* Ortssuche (Video 4, 00:00; Video 14, 00:53).
    3.  *„Map Layers“ / „Layers“:* Ebenenverwaltung (Video 4, 03:40; Video 14, 00:53).
    4.  *„My Content“:* Gespeicherte Revierelemente und Ordner (Video 4, 02:44; Video 14, 00:53).
    5.  *„Offline Maps“:* Offline-Kartenverwaltung (Video 4, 01:13; Video 14, 00:53).
    6.  *„Tools“ / „Settings“:* Zeichenwerkzeuge & Einstellungen (Video 4, 05:47; Video 14, 00:53).
    7.  *„ELITE“ / „The Benefits“:* Premium-Vorteile (Video 4, 00:49; Video 14, 00:53).
*   **Revierwelt Webportal (Seitenleiste links; Video 11, 00:17):**
    1. „ÜBERSICHT“ (Dashboard), 2. „Finanzen“, 3. „Abschussplanung & Streckenliste“, 4. „Revierüberwachung“ (Kameras), 5. „Wildvermarktung“, 6. „Aswertungen“ [sic], 7. „Mitteilungen“, 8. „Ortung & Routen“, 9. „KONFIGURATION“ (inkl. Unterpunkt „Reviergrenze bearbeiten“), 10. „SEITENMENÜ“.

### Widersprüche in der Menüführung (Abwägung)
*Widerspruch bei Jagdgefährte/MyHunt:* Die Reiterbezeichnungen und die Platzierung der Erstellungsfunktion variieren in den Videos massiv. 
*   **Ältere Versionen** (Video 2, 20, 24, 25) binden das grüne „+“-Symbol als permanenten, zentralen Reiter direkt in die untere Tab-Bar ein.
*   **Neuere Versionen** (Video 17, 21, 22, 23) verlagern das „+“ als schwebenden Button (FAB) direkt auf die Karte (unten rechts). Dadurch verändert sich die Tab-Bar auf ein klassisches 4- bis 5-Reiter-Modell.
*   **Abwägung:** Die neuere Fassung (FAB auf der Karte, z. B. Video 21 aus 2024) gilt. Das Aktionsmenü sollte über ein schwebendes „+“ auf der Karte gelöst werden, um die Navigationsleiste für funktionale Hauptreiter (Karte, Tagebuch, Chat/Aktivität, Profil) freizuhalten.

---

## ## Startseite (von oben nach unten)

### Jagdgefährte / MyHunt (Mobile App)
1.  **Kopfzeile:** Ein Dropdown-Feld zur Revierauswahl (z. B. `"Hunting Ground 01"` oder `"Mein Jagdrevier"`) mit einem Pfeil-nach-unten-Symbol (Video 1, 01:58; Video 21, 00:21). Oben links befindet sich teils das App-Logo (Video 17, 00:34).
2.  **Karten-Funktionen (oben rechts):** Drei untereinander schwebende, runde Symbole:
    *   Wetter-Symbol (Sonne/Wolke) (Video 17, 00:34; Video 21, 00:21).
    *   Kartenebenen-Symbol (übereinanderliegende Rauten/Quadrate) (Video 17, 00:34; Video 21, 00:21).
    *   GPS-Ortung (Fadenkreuz/Kompass) (Video 17, 00:34; Video 21, 00:21).
3.  **Kartenbereich (Mitte):** Eine vollflächige Satelliten-/Hybridkarte (standardmäßig Google Maps, Video 18, 00:13) mit einer farbigen (grün/blau/türkis), dünnen Reviergrenze (Video 18, 00:13; Video 21, 00:21) und gesetzten Pins für Reviereinrichtungen.
4.  **Zentraler Aktionsknopf (unten rechts):** Ein schwebender runder Button (orange oder gelb) mit weißem `"+"` (Video 17, 00:34; Video 21, 00:29).
5.  **Karten-Widget / Drawer (unten, über der Karte schwebend):** Ein hochziehbares Info-Panel, das im halb geöffneten Zustand stündliche Wettervorhersagen (Uhrzeit, Wettersymbole, Temperaturen) (Video 20, 00:06) oder Revier-Mitglieder, Einrichtungen und den Button „Interessenspunkt erstellen“ anzeigt (Video 26, 00:02).
6.  **Navigationsleiste:** Ganz unten abschließend (Video 21, 00:12).

### onX Hunt (Mobile App)
1.  **Kopfzeile:** Drei-Strich-Menü („Burger-Menü“) links, Logo `"ON X HUNT"` mittig, Suchlupe rechts (Video 15, 00:07).
2.  **Wetter-Widget (oben rechts):** Direkt auf der Karte schwebende Anzeige von Temperatur (z. B. `"79°"`) und Windgeschwindigkeit/-richtung (z. B. `"6 SE"` mit Richtungspfeil) (Video 15, 00:07).
3.  **Kartenbereich (Mitte):** Satellitenbild mit Grundstücksgrenzen und farbigen Wegpunkten. Unter dem Wetter-Widget befindet sich ein Kompass-Symbol zum Zentrieren (Video 15, 00:07).
4.  **Werkzeug-Overlay („Tools“, unten):** Ein ausklappbares Menüfeld mit 8 Schnellzugriff-Schaltflächen (Route erstellen, Entfernung messen, Fläche zeichnen, Foto/Wegpunkt hinzufügen etc.) (Video 15, 00:08).

---

## ## Kernabläufe

### 1. Ablauf: Revier anlegen → Grenze zeichnen → Speichern

#### Variante A: Manuelles Zeichnen der Grenze (Mobile App)
*Gesamtzahl der Tipps/Klicks: ca. 22 (Quelle: Video 2, 00:08–00:58; Video 24, 00:07–00:54; Video 25, 00:07–00:52).*
1.  Auf den zentralen grünen/orangefarbenen Plus-Button `"+"` in der Menüleiste tippen (00:08). *(1 Tipp)*
2.  Im aufpoppenden Aktionsmenü die Option `"Revier erstellen"` (Wappen-Symbol) auswählen (00:11). *(1 Tipp)*
3.  Im Erklärungs-Fenster `"Trage die Reviergrenzen ein"` auf den Button `"Los geht's"` tippen (00:17). *(1 Tipp)*
4.  Im Suchdialog `"Ort suchen"` auf `"Überspringen"` (Passer/Saltar) tippen, falls der aktuelle Bildschirmausschnitt bereits korrekt ist (00:28). *(1 Tipp)*
5.  Nacheinander auf die Satellitenkarte tippen, um die Eckpunkte (gelbe/orange Kreise) des Revier-Polygons zu setzen. Die App verbindet die Punkte automatisch mit einer Linie (00:34–00:41). *(4 Tipps für ein Viereck)*
6.  Unten rechts auf den Button `"Weiter"` bzw. im Pop-up `"Fertigstellen oder Auswählen?"` auf `"Fertig"` (Listo/Terminer) tippen (00:41–00:43). *(2 Tipps)*
7.  In das aufgerufene Eingabefeld `"Namen eingeben..."` den Namen des Reviers (z. B. „Dein Revier“) über die Tastatur eingeben (00:47–00:54). *(ca. 11 Tipps/Tastenschläge)*
8.  Unten rechts auf `"Weiter"` (Suivant/Siguiente) tippen, um die Erstellung abzuschließen (00:58). *(1 Tipp)*

#### Variante B: Erstellung über vordefinierte Landparzellen (Flurstücke, Mobile App)
*Gesamtzahl der Tipps/Klicks: ca. 12 (Quelle: Video 17, 00:35–01:21).*
*(Hinweis: Funktion laut Sprecher nur verfügbar für AT, CH, FR, ES).*
1.  Auf dem Kartenbildschirm oben rechts auf das Lupen-Symbol klicken (00:35). *(1 Tipp)*
2.  Ortsnamen (im Video: „Bregenz“) eingeben und den Treffer aus der Dropdown-Liste auswählen (00:38–00:43). Die Karte zoomt automatisch auf das Zielgebiet. *(1 Tipp + Tastatur)*
3.  Unten rechts auf die orangefarbene `"+"`-Schaltfläche tippen (00:47). *(1 Tipp)*
4.  Die Option `"Revier erstellen"` und anschließend die Schaltfläche `"Landparzelle"` auswählen (00:52–00:58). *(2 Tipps)*
5.  Die Karte mit zwei Fingern (Pinch-Geste) vergrößern, bis die weißen Grenzen der Landparzellen auf der Karte sichtbar werden (01:01). *(1 Tipp / Schiebebewegung)*
6.  Auf die gewünschte Parzelle auf der Karte tippen und unten auf die grüne Schaltfläche `"Landparzelle"` klicken. Das Flurstück färbt sich orange (01:10–01:13). *(2 Tipps)*
7.  Nacheinander auf `"Beenden"` (01:15), `"Weiter"` (01:18) und im Erfolgs-Popup `"Glückwunsch!"` erneut auf `"Weiter"` (01:21) klicken, um das Revier zu speichern. *(3 Tipps)*

#### Variante C: Geodaten-Import (Web-Version)
*Gesamtzahl der Tipps/Klicks: ca. 10 (Quelle: Video 19, 00:19–01:06).*
1.  Auf das Karten-Symbol in der linken Navigationsleiste klicken (00:19). *(1 Tipp)*
2.  Auf den gelben Button mit dem `"+"`-Symbol unten rechts klicken (00:25). *(1 Tipp)*
3.  Im Menü die Option `"REVIER IMPORTIEREN (KML / GPX)"` wählen (00:27). *(1 Tipp)*
4.  Im Overlay-Fenster `"DATEI AUSWÄHLEN..."` anklicken (KML- und GPX-Dateien werden unterstützt) und Datei hochladen (00:32). *(1 Tipp + Dateiauswahl)*
5.  Auf die grün leuchtende Schaltfläche `"REVIER IMPORTIEREN"` klicken. Die Grenzen erscheinen als grüne Punktlinie (00:40). *(1 Tipp)*
6.  *(Optional: Grenzpunkte per Drag-and-Drop verschieben (00:45) oder einen Punkt anklicken und löschen (00:53)).*
7.  In das Textfeld oben links klicken, den automatisch generierten Namen (z. B. „revier_poly_3857“) löschen, den neuen Namen (z. B. „Revier 03“) eingeben (00:57–01:03). *(1 Tipp + Tastatur)*
8.  In der oberen Menüleiste auf die Schaltfläche `"SPEICHERN"` klicken (01:06). *(1 Tipp)*

---

### 2. Ablauf: „Einrichtung/Hochsitz setzen“

#### Variante A: Standard-Einrichtung (Mobile App)
*Gesamtzahl der Tipps/Klicks: ca. 17 (Quelle: Video 18, 00:21–00:51).*
1.  Auf das grüne Plus-Symbol `"+"` unten in der Mitte der Karte tippen (00:21). *(1 Tipp)*
2.  Die Option `"Einrichtung erstellen"` (Pin-Symbol) wählen (00:23). *(1 Tipp)*
3.  Unter dem Reiter `"Standard"` auf die gewünschte Kategorie (im Video: `"Ansitz"`) tippen (00:28). *(1 Tipp)*
4.  Auf der Karte erscheint ein blaues Banner: „Bitte berühre jetzt die Karte an der Position, an der du deine Einrichtung setzen möchtest.“ Die Karte an der gewünschten Stelle berühren (00:32–00:35). *(1 Tipp)*
5.  Die Position prüfen (blauer Pin mit Leitersymbol erscheint) und unten rechts im Banner auf `"Weiter"` tippen (00:38). *(1 Tipp)*
6.  Auf das Feld `"Namen eingeben..."` tippen (00:41). In der sich öffnenden Vollbild-Maske `"Einrichtung benennen"` den Namen eintragen (im Video: „Dein Ansitz“) und oben rechts mit `"Ok"` bestätigen (00:43). *(2 Tipps + Tastatureingabe von ca. 10 Zeichen)*
7.  In der Kartendetail-Vorschau unten rechts auf den grünen Button `"Weiter"` tippen, um das Speichern endgültig abzuschließen (00:51). *(1 Tipp)*

#### Variante B: PRO-Einrichtung / Jagdhütte mit Zusatzmodulen (Mobile App)
*Gesamtzahl der Tipps/Klicks: ca. 13 (Quelle: Video 3, 00:20–01:30).*
1.  Auf das gelbe `"+"`-Symbol unten rechts tippen (00:21). *(1 Tipp)*
2.  Die Kachel `"Abschuss, Sichtung oder Einrichtung hinzufügen"` auswählen (00:25). *(1 Tipp)*
3.  Die Karte verschieben, bis der Pin an der gewünschten Stelle liegt, und auf `"Setzen"` tippen (00:31). *(1 Tipp)*
4.  Im Menü „Pin“ auf den Reiter `"PRO-Einrichtungen"` tippen (00:41). *(1 Tipp)*
5.  Eine benutzerdefinierte Farbe (z. B. Orange) aus der Farbpalette wählen (00:45) und das Symbol (z. B. `"Jagdhütte"`) antippen (00:53). *(2 Tipps)*
6.  Optionale Zusatzmodule aktivieren: `"Aufgaben zuweisen"` und/oder `"Reservierung / Schnellbuchung"` per Schalter einschalten (00:58–01:12). *(2 Tipps)*
7.  Auf `"Weiter"` tippen (01:13). *(1 Tipp)*
8.  Den Standardnamen („Jagdhütte“) anpassen, im Notiz-Editor eine Notiz verfassen (mit `"OK"` bestätigen) und optional ein Bild hinzufügen (01:16–01:27). *(ca. 3 Tipps + Tastatur)*
9.  Auf `"Speichern"` tippen (01:30). *(1 Tipp)*

---

### 3. Ablauf: „Abschuss/Strecke eintragen“

#### Variante A: Digitale Abschussmeldung (OÖ Jagd App / Jagdplaner)
*Gesamtzahl der Tipps/Klicks: ca. 5 (Quelle: Video 13, 01:13–01:31).*
1.  Auf der Startseite des Jagdplaners unten rechts auf den grünen, runden `"+"`-Button tippen (01:13). *(1 Tipp)*
2.  Im Formular „Abschuss eintragen“ den Typ bestimmen (standardmäßig aktiv: Reiter `"SCHALENWILD"` und Option `"Abschuss"`; optional Gastjäger-Haken) (01:21). *(0 Tipps)*
3.  Auf das Dropdown-Menü `"Wildart (erforderlich)"` tippen (01:23). *(1 Tipp)*
4.  In der Liste nach unten scrollen und die gewünschte Wildart (z. B. `"Rehbock Kl. I"`) auswählen (01:28). *(1 Tipp / Schiebebewegung)*
5.  Die Felder für `"Alter (erforderlich)"`, `"Bedenken (erforderlich)"` (Hegebedenken) sowie optional `"Gewicht"` und `"Verwendung"` ausfüllen und auf `"Speichern"` tippen. *(ca. 2 Tipps)*

#### Variante B: Detail-Erfassung mit Orts- und Hochsitzverknüpfung (MyHunt)
*Gesamtzahl der Tipps/Klicks: ca. 21 (Quelle: Video 21, 00:14–02:12).*
1.  In der Menüleiste unten links auf `"Map"` (Karte) tippen und das Revier auswählen (00:14). *(1 Tipp)*
2.  Unten rechts auf den orangefarbenen Plus-Knopf `"+"` tippen (00:29). *(1 Tipp)*
3.  Die Kachel `"Add a harvest, sighting or point of interest"` auswählen (00:34). *(1 Tipp)*
4.  Die Karte so verschieben, dass das Fadenkreuz auf der exakten Erlegungsposition liegt, und unten auf `"Place"` tippen (00:41). *(1 Tipp)*
5.  Im unteren Schieberegler `"Harvest"` (Abschuss) auswählen und auf `"Continue"` tippen (00:47). *(2 Tipps)*
6.  Die Kacheln für Wildart (z. B. `"Roe deer"` / Rehwild), Unterkategorie (z. B. `"Doe"` / Ricke) und Anzahl (z. B. `"1"`) antippen, danach auf `"Continue"` tippen (00:51–00:59). *(4 Tipps)*
7.  Im Feld `"Note"` eine Notiz eingeben (z. B. Krankheitsmerkmale) und mit `"Ok"` bestätigen (01:00). *(1 Tipp + Tastatur)*
8.  Auf `"Cause of death"` (Todesursache) tippen (01:10), das Stiftsymbol anwählen und die zutreffende Option (z. B. Kombination aus `"Harvested"` / Erlegt und `"Road Accident"` / Wildunfall) anhaken (01:18–01:20). *(3 Tipps)*
9.  Auf `"Weight, Age"` tippen, Gewicht (z. B. `"28"` kg) eingeben und mit `"Ok"` bestätigen; Alter (z. B. `"6"` Jahre) eingeben und mit `"Ok"` bestätigen (01:24–01:38). *(4 Tipps)*
10. *(Optional: Felder für Krankheiten ["Diseases"] und Anschussposition ["Shot position"] befüllen).*
11. Nach unten scrollen zu „Shooting position & stand“, auf `"Select location"` tippen (02:01), auf der Karte den Hochsitz auswählen, von dem aus geschossen wurde (z. B. `"High Stand"`), und mit `"Place"` bestätigen (02:05). *(3 Tipps)*
12. Ganz unten auf den orangefarbenen Knopf `"Save"` (Speichern) tippen (02:12). *(1 Tipp)*

---

### 4. Ablauf: „Sichtung eintragen“ (MyHunt)
*Gesamtzahl der Tipps/Klicks: ca. 18 (Quelle: Video 22, 00:13–01:52; Kurzvariante Video 26, 00:12–00:16).*
1.  Die Kartenansicht öffnen und unten rechts auf den orangefarbenen `"+"`-Button tippen (00:32). *(1 Tipp)*
2.  Die Option `"Add a harvest, sighting or point of interest"` auswählen (00:37). *(1 Tipp)*
3.  Das blaue Fadenkreuz auf der Karte am Sichtungsort positionieren und unten auf `"Place"` tippen (00:42). *(1 Tipp)*
4.  Am unteren Rand `"Sighting"` (Auge-Symbol) auswählen und auf `"Continue"` tippen (00:48). *(2 Tipps)*
5.  Wildart (Kachel `"Roe deer"`), Kategorie (Kachel `"Doe"`) und Anzahl (z. B. `"1"`) auswählen und auf `"Continue"` tippen (00:53–01:01). *(4 Tipps)*
6.  Auf `"Add a note"` tippen, Notiztext (z. B. „Sieht verletzt aus!“) eingeben und mit `"OK"` bestätigen (01:03–01:11). *(1 Tipp + Tastatur)*
7.  Auf `"Date & Time"` tippen, die Uhrzeit über das Drehrad-Design anpassen und mit `"OK"` bestätigen (01:14–01:21). *(2 Tipps)*
8.  Auf `"Weight, Age"` tippen, das geschätzte Gewicht (z. B. `"25 kg"`) und Alter (z. B. `"5 years"`) eingeben und jeweils mit `"OK"` bestätigen (01:24–01:37). *(4 Tipps)*
9.  Den Schalter für die Sichtbarkeit nach Bedarf einstellen (z. B. deaktivieren, um die Sichtung privat zu halten: `"visible only to you"`) (01:39–01:45). *(1 Tipp)*
10. Unten auf `"Save"` (Speichern) tippen (01:52). *(1 Tipp)*

---

## ## Weitere Bildschirme

### 1. Mitglied einladen, verwalten und Revier beitreten

#### Mitglied einladen & verwalten (Web-App)
*   **Code-Generierung (Video 8, 00:46):** Der Administrator klickt in der Web-App unter „Wähle ein Revier“ auf das gewünschte Revier, öffnet das `"Reviermenü"` und klickt im Bereich „Einladungscode“ auf das Kopier-Icon. Es wird ein 5-stelliger, numerischer Code (z. B. `"78534"`) erzeugt, der manuell per SMS oder WhatsApp geteilt werden kann.
*   **Mitgliederverwaltung (Video 8, 01:10):** Tritt ein Mitglied dem Revier bei, erscheint es im Reiter `"Mitglieder"`. Über den Button `"Optionen"` (Drei-Punkte-Icon) kann der Admin das Mitglied mit einem Klick `"Als Admin befördern"`, `"Als Gast herabstufen"` oder `"Aus Revier entfernen"`. Ein Info-Popup `"Was ist die Gast Rolle?"` klärt transparent über die jeweiligen Leserechte auf (Video 8, 01:24).

#### Revier beitreten über Einladungscode (Web-App)
*   **Ablauf (Video 9, 00:11–00:40):** Der neue Nutzer klickt in der Karte oben links auf das Feld `"Wähle ein Revier"` und wählt die gelb hervorgehobene Schaltfläche `"REVIER BEITRETEN"`. Im Pop-up-Feld `"Zugangscode eingeben"` wird der 5-stellige Code eingetippt und mit `"BEITRETEN"` bestätigt. Die Karte zoomt automatisch auf das beigetretene Revier und hebt dessen Grenze grün hervor. Ein Onboarding-Fenster (`"Was ist das JGP-Modell?"`) startet direkt im Anschluss.

#### Einladung per E-Mail (OÖ Jagd App / Jagdplaner)
*   **Ablauf (Video 13, 01:32–02:05):** In den `"JAGD EINSTELLUNGEN"` klickt der Revierleiter auf `"JÄGER EINLADEN"`, gibt die E-Mail-Adresse des Mitjägers ein und bestätigt. Die Einstellungen zeigen die Liste der Jäger getrennt nach „Aktive Jäger“ (mit Löschen-Symbol) und „Eingeladene Jäger“.

### 2. Kartenebenen (Map Layers)

#### Standard-Ebenen (MyHunt, Revierwelt, QGIS)
*   **MyHunt (Video 17, 18, 27):** Bietet standardmäßig Google Maps-Schnittstellen (Straßenkarte, Satellitenbild und Hybrid) an (Video 27, 10:20).
*   **Revierwelt (Video 11, 00:23):** Umschaltbar zwischen Standard-„Karte“, „Satellit“ und „Open Street Map“.
*   **QGIS (Desktop, Video 12, 09:23):** Lädt Tile-Server wie Google Satellit und OpenStreetMap als Hintergrundlayer. Ermöglicht das Zeichnen beliebig vieler eigener Vektorebenen (Eigenschaften wie Linienstärke und Farben frei anpassbar), z. B. separate Layer für Reviereinrichtungen, Pirschsteige, Wildäcker, Treiben.

#### Profi-Layer (onX Hunt)
Bietet eine sehr tiefe, professionelle Layer-Struktur (Video 4, 03:40; Video 14, 14:20–32:40):
*   **Katastergrenzen:** Parzellen-Ebenen für Privat- und Staatsbesitz (z. B. `"AZ Private Lands"`, `"AZ Gov Lands"`).
*   **Wildverteilung:** Zoologische Layer zur Ausbreitung einzelner Wildarten (z. B. Elche, Schwarzbären).
*   **Aktuelle Umweltbedingungen:** Live-Ebenen für aktive Waldbrände (`"Active Wildfire"`), Dürredaten (`"Drought Data"`), Luftqualität und Niederschlagsradar.
*   **Vegetation & Forstung:** Detailkarten zur Verteilung von Baumarten (Nadelbäume unterteilt in Kiefern, Tannen/Fichten; Laubbäume unterteilt in Eichen, Ahorn/Buchen etc.) sowie landwirtschaftlichen Nutzflächen (`"US Crop Distribution"`) für 19 verschiedene Feldfrucht-Arten (z. B. Mais, Sojabohnen, Weizen) zur präzisen Wildschaden- und Habitatanalyse.
*   **Topografie:** Hangneigung (`"Slope Angle"`) mit einer farbcodierten Skala von 0° (grün) bis 40°+ (rot/violett) inklusive eines stufenlosen Transparenz-Schiebereglers (Video 14, 41:18).

### 3. Offline-Karten
*   **MyHunt / MyFieldsports (Video 20, 00:07; Video 27, 02:57):** Ermöglicht das Offline-Speichern des Jagdreviers mitsamt allen persönlichen Einträgen (Hotspots, Hochsitze, Grenzen) für den Betrieb im Funkloch.
*   **onX Hunt (Video 4, 01:12; Video 14, 59:58):** Bietet ein dediziertes Offline-Menü mit einer Liste gespeicherter Karten. Es zeigt Flächeninhalt in Acres, Erstellungsdatum und eine Notizfunktion. Hangneigungs-Layer funktionieren nachweislich auch offline. Es gilt der technische Richtwert: Kleiner geschnittene Offline-Ausschnitte verfügen über eine deutlich bessere Detailauflösung als großflächige Ausschnitte (Video 4, 02:30).
*   **Huntstand (Video 27, 09:40):** GPS-Verortung und Navigation funktionieren auch ohne Netzempfang auf den vorab heruntergeladenen Kartenkacheln.

### 4. Wetter/Wind und Windkalender

#### Integrierte Wetter-Dashboards
*   **MyHunt / Jagdgefährte (Video 20, 00:06; Video 26, 00:30):** Bietet ein hochziehbares Wetter-Widget auf der Karte mit stündlichen Vorhersagen, Temperatur, exakter Windgeschwindigkeit, rotierendem Windpfeil, Luftfeuchtigkeit, Luftdruck, Sonnen- und Mondphasen sowie solunaren Jagdfenstern (Prognosen zur Hauptaktivität des Wildes).
*   **Huntstand (Video 27, 07:31):** Integriert die Funktion `"ScentZone"` (Winddrift-Analyse), die die voraussichtliche Duftausbreitung des Jägers basierend auf Live-Winddaten grafisch auf der Karte darstellt.

#### Wegpunkt-Wind-Tools (onX Hunt)
onX bietet hochspezialisierte Witterungs-Features direkt an den gesetzten Reviereinrichtungen (Video 14, 04:54–14:00):
*   **Optimaler Wind am Pin:** Der Jäger wählt für jeden Hochsitz-Wegpunkt aus einem 8-teiligen Himmelsrichtungs-Kreis die für diesen Sitz optimalen Windrichtungen aus. Die App vergleicht dies live mit den Wetterdaten und färbt das Icon auf der Karte farbcodiert ein: **Grün** (optimaler Wind), **Gelb** (grenzwertig), **Rot** (ungünstiger Wind/Witterung ungeeignet).
*   **Windkalender:** Eine 7-Tage-Vorschau schlüsselt die Eignung des Sitzes für drei Tageszeiten auf: „Sunrise“ (Sonnenaufgang), „Midday“ (Mittag) und „Sunset“ (Sonnenuntergang) (Video 14, 06:48).
*   **Wegpunkt-Radius:** Ermöglicht das Zeichnen von Radien um den Pin (z. B. 40 Yards Schussdistanz für Bogenschützen oder 150 Yards Sicherheitsabstand zu Straßen/Häusern) (Video 14, 10:12).

### 5. Jagdzeiten
*   **OÖ Jagd App (Video 13, 00:41):** Zeigt aktuelle Schusszeiten direkt im Hauptmenü (`"SCHUSSZEITEN IN OBERÖSTERREICH"`) und als Vorschau-Widget auf der Startseite an (z. B. ob Rehwild oder Rehböcke aktuell offen sind).
*   **onX Hunt (Video 5, 00:45):** Zeigt im Info-Panel eines ausgewählten Flurstücks die offizielle Jagdzone an (z. B. `"TX White-tailed Deer Hunt Zone"`).

---

## ## Einstieg und Bezahlseite

Die Analyse der Monetarisierung zeigt differenzierte Preisstufen und deutliche Diskrepanzen zwischen den Videoquellen.

### Widersprüche bei Preisangaben & Abo-Modellen (Abwägung)
*Widerspruch bei Jagdgefährte/MyHunt-Preisen:*
*   **Video 27 (UK-Fassung, 2021):** Nennt einen Pro-Abonnementpreis von **£60 / Jahr** (ca. 60 Pfund pro Jahr).
*   **Video 7 (Web-Tutorial, neuere Fassung):** Zeigt in der Profilansicht exakt einen PRO-Plan für **38,99 €**.
*   **Video 19 (Web-Tutorial, neuere Fassung):** Zeigt auf derselben Profilseite eine `"Goldmitgliedschaft"` mit dem Preis **„ab 24,99 €“** (Abrechnungszeitraum nicht erkennbar).
*   **Abwägung:** Es gelten die neueren, im Web-Interface sichtbaren Preise (Video 7 & 19). Für den europäischen Raum ist der Richtwert von **38,99 € für die PRO-Subskription** maßgeblich.

### Übersicht der Zahlungspläne laut Videos

| App | Zeitpunkt der Schranke | Stufen / Pläne | Preise (mit Währung) | Testzeit | Gratis-Grenze | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Jagdgefährte / MyHunt** | Profilseite (Web/Mobil) oder beim Tippen auf gesperrte Premium-Reiter an Hochsitzen (`"Unlock More Features"`). | PRO-Mitgliedschaft, Gold-Mitgliedschaft. | **38,99 €** (PRO-Jahr) bzw. **ab 24,99 €** (Gold). In UK: £60/Jahr. | Keine konkrete Angabe für die Haupt-App. | 80 % der Kernfunktionen (Reviererstellung, Live-Jagd, Standard-Pins, Tagebuch) sind dauerhaft kostenlos. PRO schaltet Team-Features, Aufgaben, Buchungen, Schusswinkel und unbegrenzte eigene Einrichtungen frei. | Video 7 (00:19), Video 18 (01:07), Video 19 (00:11), Video 23 (02:14), Video 27 (13:52) |
| **OÖ Jagd App (Jagdplaner)** | In den Jagd-Einstellungen bei Aktivierung des erweiterten Planers. | Jagdplaner | Nicht im Video genannt. | **30 Tage** kostenlos („Kostenloses Probemonat“). | Basis-Informations-App des Landesjagdverbands ist gratis. | Video 13 (01:38) |
| **onX Hunt** | Beim Klick auf ELITE-Tools („Upgrade your membership“). | Premium, Elite. | Keine konkreten Preise im Video genannt. | Nicht im Video genannt. | Premium schaltet ein US-Bundesland frei; Elite alle US-Staaten und Kanada. | Video 14 (53:40) |
| **Huntstand** | Direkt auf dem Dashboard (Pro-Version) oder im App Store. | Pro-Version (werbefrei, erweiterte Exporte). | **$29.99 / Jahr** (Pro-Jahr) oder ca. **£4 / Monat**. | **1 Woche** (7 Tage) kostenlose Testphase. | Die Basisversion ist voll funktionsfähig, aber werbe- und sponsorenfinanziert. | Video 27 (01:53, 13:29–13:58) |
| **Google Maps / QGIS** | Keine Paywalls. | Kostenlose Freeware / Open-Source. | **0,00 €** (QGIS bittet auf der Website um freiwillige Spenden). | Unbegrenzt. | Komplett kostenlos und uneingeschränkt nutzbar. | Video 6 (00:29), Video 12 (04:16) |

---

## ## Stärken und Beschwerden laut Videos

### Stärken
*   **Präzise und verdeckungsfreie Verortung:** Das Verschieben der Karte unter einem fixierten Fadenkreuz (Video 21, 22, 23) verhindert, dass der eigene Finger die Sicht auf die genaue Position auf dem Display versperrt.
*   **Automatisches Witterungs-Logging:** Bei der POI-Erstellung werden historische Wetterdaten (Temperatur, Windrichtung, Windstärke) des Standorts vollautomatisch im Hintergrund mitgespeichert (Video 23).
*   **Kollaboration & Sicherheit im Team:**
    *   Sperr-Option für beschädigte Hochsitze verhindert Unfälle innerhalb der Jagdgemeinschaft (Video 18).
    *   Visuelle Einzeichnung sicherer Schusssektoren („Shooting angle“) direkt am Hochsitz-Pin (Video 3, 23).
    *   Echtzeit-Ortung aller Jäger und Treiber auf der Karte während einer Gesellschaftsjagd zur drastischen Unfallvermeidung (Video 27).
*   **Smarter Datenimport:** Der KML- und GPX-Import in der Web-App spart das mühsame Nachzeichnen von Reviergrenzen (Video 19).
*   **Windgesteuerte Jagdplanung:** onX's optische Witterungsampel (Grün/Gelb/Rot) an Hochsitzen und der 3-geteilte Windkalender (Morgen, Mittag, Abend) ermöglichen eine hocheffiziente Stand-Auswahl im Voraus (Video 14).
*   **Gamification:** Die Vergabe von digitalen Abzeichen (Badges) direkt nach dem Speichern von Einträgen erhöht die Motivation zur Datenerfassung (Video 22).

### Beschwerden & Schwachstellen
*   **Workflow-Unterbrechungen (Medienbrüche):**
    *   *Namensvergabe:* Nach dem Platzieren einer Einrichtung auf der Karte schiebt sich zwar ein Bottom-Sheet ein, das Antippen des Textfeldes reißt den Nutzer jedoch aus der Karte und öffnet eine komplett separate, fast leere weiße Vollbildseite (Video 18).
    *   *Verschachtelte Dateneingabe:* Bei der Erfassung von Gewicht und Alter wird der Jäger durch mehrere aufeinanderfolgende Pop-up-Masken (erst Gewicht eingeben und mit „OK“ bestätigen, dann öffnet sich das nächste Pop-up für das Alter) geschleust, statt die Werte inline auf einer Seite erfassen zu können (Video 21, 22).
*   **Hoher Klick-Aufwand (Klick-Marathon):** Die manuelle Erstellung von Revieren und PRO-Einrichtungen erfordert teils 13 bis 22 Einzelschritte über zahlreiche Bestätigungs-Dialoge hinweg (Video 1, 2, 3).
*   **Inkonsistente Lokalisierung:**
    *   Englische Text-Snippets („Choose to drag and drop...“) im ansonsten deutschsprachigen Import-Dialog der Web-App (Video 19).
    *   Fehler bei Demovideos des Herstellers: Mitten im spanischsprachigen Tutorial wechselt das gezeigte Telefon-Mockup plötzlich die App-Sprache auf Französisch (Video 25, 00:55).
*   **Mangelnder Fokus auf Europa:** US-Marktführer (Huntstand) ignorieren europäische Wildarten (z. B. Rotwild/Stag) in ihren Standard-Dropdowns komplett (Video 27).
*   **Web-Performance:** Sichtbare Verzögerungen des Cursors („Lag“) beim manuellen Freihand-Zeichnen von Revierflächen im Desktop-Browser (Video 4).

---

## ## Empfehlungen für unsere App (9 Punkte)

1.  **Verdeckungsfreies Fadenkreuz mit Inline-Eingabe:** Wir übernehmen das präzise Fadenkreuz-Platzierungsprinzip (Verschieben der Karte unter einem fixierten Visier). Um die kritisierten Medienbrüche zu vermeiden, erfolgt die gesamte Dateneingabe (Name, Notiz, Typ) direkt in einem kompakten, von unten einschiebbaren Sheet, ohne den Jäger visuell aus der Kartenansicht zu reißen.
2.  **Einheitliche Jagd-Konditions-Ampel (Witterung & Sicherheit):** Wir kombinieren die Stärken von onX und MyHunt. Jeder Hochsitz-Pin auf unserer Karte erhält einen dynamischen Farbkranz: **Grün/Gelb/Rot** signalisiert die Witterungs-Eignung (aktueller Wind vs. voreingestellter Optimal-Wind des Sitzes). Ein rotes **Warn-X** überlagert das Symbol sofort, wenn der Sitz im Team als „beschädigt“ markiert wurde.
3.  **ALKIS-Kataster-Schnittstelle für Deutschland:** Um den komplexen Erstellungsprozess von Reviergrenzen (der bei QGIS 55+ Klicks und bei MyHunt 22 Klicks erfordert) zu revolutionieren, integrieren wir eine direkte Schnittstelle zu den deutschen Katasterämtern (ALKIS). Der Jäger tippt im Einrichtungs-Assistenten einfach seine Flurstücksnummern an – die App zieht die Grenzen vollautomatisch und exakt entlang der realen Parzellen.
4.  **Flaches Formular-Design statt Pop-up-Kaskaden:** Bei der Eingabe von Abschüssen und Sichtungen verzichten wir konsequent auf aufeinanderfolgende Bestätigungs-Pop-ups für einzelne Werte wie Alter und Gewicht. Alle Datenfelder werden auf einer einzigen, übersichtlichen Formularseite mit großen, handschuhfreundlichen Plus-Minus-Tasten und nativen Scroll-Rädern dargestellt.
5.  **Präziser Vor-Ort-Erfassungs-Button:** Da das manuelle Platzieren von Pins im dichten Wald am Schreibtisch zu massiven Ungenauigkeiten (Abweichungen von 50 m) führt, integrieren wir einen prominenten „Hier-stehe-ich“-Button. Dieser nutzt das Smartphone-GPS vor Ort für eine hochpräzise Erfassung der Einrichtung und verknüpft dies direkt mit einer Sicherheits- und Zustandskontrolle.
6.  **Automatisches Aktivitätsprotokoll im Gruppen-Chat:** Jede Aktion im Revier (z. B. Hochsitz reserviert, Salzlecke gefüllt, Wildkamera aktiv, Abschuss eingetragen) generiert automatisch einen Eintrag im gemeinsamen Revier-Chat. Ein Klick auf diesen Chat-Eintrag öffnet direkt den betroffenen Kartenpunkt für alle Reviermitglieder.
7.  **Sicherheits-Schusssektoren mit 3D-Warnung:** Jäger können für jeden Stand sichere Schusswinkel (z. B. 90-Grad-Korridor Richtung Waldkante) direkt auf der Karte farbig einzeichnen. Nähert sich ein Mitjäger im Live-Tracking (Gesellschaftsjagd) diesem Sektor oder liegt ein Nachbarsitz im Schussfeld, warnt die App optisch und per Vibration.
8.  **Automatisierter 1-Klick-Kartenexport:** Jäger müssen Karten unkompliziert an Gäste weitergeben. Wir entwickeln eine Funktion, die aus den aktiven Kartenebenen (z. B. nur Stände und Grenzen) mit einem Klick eine saubere PDF-Revierkarte inklusive automatisch generierter Legende, Nordpfeil und Maßstab exportiert.
9.  **Absolut konsistente Lokalisierung und Datenhoheit:** Wir garantieren eine lückenlose deutsche Übersetzung aller Menüs und Erklärungen. Da Jäger hochgradig sensibel auf die Offenlegung ihrer Hotspots reagieren, implementieren wir eine klare Datenschutz-Schranke: Alle Positionsdaten von Sichtungen und Abschüssen sind standardmäßig lokal/privat und werden erst nach expliziter Freigabe mit der Gruppe synchronisiert.

---

## ## Lücken (was kein Video zeigt)

*   **Rechte & Ansichten für reine Gastjäger:** Kein Video demonstriert die App-Oberfläche und den genauen Erfassungsablauf aus der Perspektive eines eingeladenen Jagdgastes (es werden ausschließlich die administrativen Menüs der Revierinhaber gezeigt).
*   **Offline-Konfliktlösung bei Synchronisation:** Kein Video zeigt, wie das System reagiert und Datenkonflikte löst, wenn zwei Jäger im selben Revier offline unterschiedliche Buchungen oder Einträge am selben Hochsitz vornehmen und sich anschließend wieder zeitversetzt mit dem Mobilfunknetz verbinden.
*   **Aktive Hardware-Schnittstellen im Live-Betrieb:** Die tatsächliche technische Integration von externer Hardware (wie das Empfangen und automatische Verorten von Bildern einer LTE-Wildkamera oder das Echtzeit-Tracking eines Hundeortungs-Halsbandes direkt auf der Revierkarte) wird in keinem der Tutorials praktisch vorgeführt.
*   **Dynamische Schonzeit-Validierung:** Es wird nicht gezeigt, ob die Apps bei der Eingabe eines Abschusses im Revier eine dynamische Validierung gegen die gesetzlichen Schon- und Jagdzeiten der jeweiligen Region durchführen (z. B. Warnhinweis bei der versehentlichen Falscheingabe eines Bockabschusses in der Schonzeit).

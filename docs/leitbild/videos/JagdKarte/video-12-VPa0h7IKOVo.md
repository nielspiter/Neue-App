# JagdKarte · Video 12: Revierkarte Tutorial: So erstellen Jäger einfach eine Übersichtskarte für ihr Revier

Link: https://www.youtube.com/watch?v=VPa0h7IKOVo · Zweck: Revierkarte erstellen · ausgewertet 2026-12-14 17:02 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 217180 ein / 3663 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Here is the detailed evaluation of Video No. 12 according to your requirements.

---

## Steckbrief

- **Länge**: 39:38 Minuten
- **Sprache**: Deutsch
- **Art**: Tutorial / Software-Demonstration (Schritt-für-Schritt-Anleitung für Desktop-GIS)
- **Sichtbares Datum / App-Fassung**: Im Video sichtbares Systemdatum auf dem Windows-Desktop: 26.07.2020 (02:29). Gezeigte Software: QGIS Version 3.10.8 „A Coruña“ (Long Term Release) (08:21).
- **Gerät**: Windows PC / Laptop (Desktop-Betriebssystem Windows 10, 64-Bit)
- **Gezeigte App(s)**: QGIS (Open-Source-Geoinformationssystem für Desktop), Microsoft Windows 10, Google Chrome Browser. *(Hinweis: Es wird keine mobile Jagd-App gezeigt).*

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video:
1. **00:00** – Schwarzer Bildschirm mit der Einblendung des goldenen Logos „PIRSCH RESPECT VOR DEM WILDEN“.
2. **00:05** – QGIS-Benutzeroberfläche auf einem Windows-PC mit einer fertig gestalteten Revierkarte und Frank Zabel als Videobild oben rechts mit der Texteinblendung „Frank Zabel / PIRSCH Autor“.
3. **02:20** – Windows-Desktop mit Hintergrundbild (Zelt unter der Milchstraße) und geöffnetem Windows-Explorer-Ordner.

---

## Befunde

### Menüleiste (Zahl, Namen, Reihenfolge der Reiter)
In der gezeigten Desktop-Software QGIS 3.10 (00:05 / 08:30) befindet sich ganz oben eine Hauptmenüleiste mit **13 Reitern** in folgender Reihenfolge:
1. „Projekt“ *(Projekt)*
2. „Bearbeiten“ *(Bearbeiten)*
3. „Ansicht“ *(Ansicht)*
4. „Layer“ *(Ebenen)*
5. „Einstellungen“ *(Einstellungen)*
6. „Plugins“ *(Erweiterungen)*
7. „Vektor“ *(Vektordaten)*
8. „Raster“ *(Rasterdaten)*
9. „Datenbank“ *(Datenbank)*
10. „Web“ *(Internet/Webdienste)*
11. „Mesh“ *(Gitter/Netz)*
12. „Verarbeitung“ *(Datenverarbeitung)*
13. „Hilfe“ *(Hilfe)*

### Startbildschirm / Startseite von oben nach unten
Beim Starten der Anwendung QGIS 3.10 (08:30) baut sich die Startseite wie folgt auf:
- **Obere Leiste**: Hauptmenü und Symbol-Werkzeugleisten.
- **Linke Spalte (oben)**: Bereich „Browser“ (Dateiverzeichnis, SpatialLite, PostGIS, XYZ Tiles etc.).
- **Linke Spalte (unten)**: Bereich „Layer“ (Ebenen-Übersicht).
- **Zentraler Hauptbereich**:
  - Bereich „Aktuelle Projekte“ *(Übersicht der zuletzt geöffneten Kartenprojekte als Kacheln)*.
  - Rechts daneben Bereich „Nachrichten“ *(Neuigkeiten aus dem QGIS-Projekt)*.
  - Darunter Bereich „Projektvorlagen“ *(mit der Kachel „Neues leeres Projekt“)*.

### Einstieg / Fragebogen Seite für Seite
- **nicht im Video** *(Da es sich um eine Open-Source-Desktop-Software handelt, gibt es keinen Registrierungs- oder Einrichtungs-Fragebogen)*.

### Ablauf „Revier anlegen → Grenze zeichnen → Speichern“
*(Hauptaufgabe Schritt für Schritt im Video von 08:55 bis 16:40)*

- **Schritt 1** (08:55): Klick auf das weiße Blatt-Icon „Neues Projekt“ *(Neues leeres Projekt)* im Menü.
- **Schritt 2** (09:20): Im linken Fenster „Browser“ den Ordner „XYZ Tiles“ ausklappen und auf „Google Sat“ doppelklicken, um die Satellitenkarte zu laden.
- **Schritt 3** (09:47): Das Transformations-Bestätigungsfenster mit „OK“ bestätigen. Die globale Satellitenkarte erscheint.
- **Schritt 4** (10:20): Mit dem Hand-Werkzeug und dem Mausrad in die gewünschte Zielregion in Deutschland hineinzoomen.
- **Schritt 5** (10:59): In der Werkzeugleiste auf das Icon „Neuer Shapefile-Layer...“ klicken.
- **Schritt 6** (11:15): Auf die drei Punkte neben „Dateiname“ klicken, den Zielordner wählen, den Dateinamen „Reviergrenze.shp“ eingeben und auf „Speichern“ klicken.
- **Schritt 7** (11:44): Im Feld „Geometrietyp“ den Eintrag „Polygon“ auswählen und mit „OK“ bestätigen. Der Layer „Reviergrenze“ erscheint im Layer-Fenster.
- **Schritt 8** (12:53): Den Layer „Reviergrenze“ anklicken und auf das Stift-Symbol „Bearbeitungsumschaltung umschalten“ klicken.
- **Schritt 9** (13:08): Auf das neu erschienene Icon „Polygonobjekt hinzufügen“ klicken.
- **Schritt 10** (13:25): Nacheinander mit Linksklicks die Grenzpunkte des Reviers entlang von Feldkanten und Wegen in die Karte setzen. Bei Erreichen des Bildschimrands die Pfeiltasten der Tastatur nutzen, um den Kartenausschnitt zu verschieben.
- **Schritt 11** (15:26): Am Ausgangspunkt den letzten Punkt setzen und mit einem Rechtsklick das Zeichnen beenden.
- **Schritt 12** (15:28): Im Aufpop-Fenster „Reviergrenze – Objektattribute“ im Feld „id“ eine „1“ eingeben und mit „OK“ bestätigen. Die Revierfläche wird gelb ausgefüllt dargestellt.
- **Schritt 13** (15:48): Erneut auf das Stift-Symbol klicken und im Bestätigungsfenster auf „Speichern“ klicken.
- **Schritt 14** (16:03): Rechtsklick auf den Layer „Reviergrenze“ → „Eigenschaften“ → Reiter „Symbolisierung“ wählen.
- **Schritt 15** (16:22): Die Vorlage „Outline Red“ wählen, die Linienfarbe auf Gelb ändern und mit „OK“ bestätigen. Die gelbe Füllung verschwindet, sodass nur die gelbe Grenzlinie auf dem Satellitenbild verbleibt.

*Zahl der Tipps/Klicks*: ca. 55 Klicks/Tastatureingaben im gezeigten Ablauf.

### Einrichtung/Hochsitz setzen (Arten, Felder, Witterung/Wind)
- **Arten**:
  - Im Video Schritt für Schritt angelegt: „Hochsitze“ (17:40) und „Drückjagdböcke“ (21:05).
  - Im Einleitungsbeispiel (00:55–01:25) zusätzlich genannt/gezeigt: „Ansetzwagen“, „Leitern“, „Ansetzböcke“, „Fallen“, „Kirrungen“, „Salzlecksteine“, „Wildkameras“, „Kunstbaue“, „Naturbaue“.
- **Ablauf Hochsitz setzen (17:28–20:45)**:
  1. Klick auf „Neuer Shapefile-Layer...“ (17:30).
  2. Dateiname „Hochsitze.shp“ festlegen, Geometrietyp „Punkt“ wählen (17:41).
  3. Feldname „Nummer“ (Typ: Text) eingeben → Klick auf „Zur Feldliste hinzufügen“ (17:53).
  4. Feldname „Zustand“ (Typ: Text) eingeben → Klick auf „Zur Feldliste hinzufügen“ (18:00) → mit „OK“ speichern.
  5. Layer „Hochsitze“ markieren, Stift-Icon anklicken, dann Klick auf „Punktobjekt hinzufügen“ (18:22).
  6. Auf die Position in der Karte klicken. Im Attributfenster Daten eingeben:
     - Hochsitz 1 (18:35): Nummer: `1`, Zustand: `Gut`.
     - Hochsitz 2 (18:44): Nummer: `2`, Zustand: `Sehr gut`.
     - Hochsitz 3 (18:55): Nummer: `3`, Zustand: `Schlecht`.
  7. Bearbeitung per Stift-Icon beenden und speichern (19:14).
  8. Layer-Eigenschaften öffnen -> Symbolisierung -> Gelbes Dreieck-Symbol wählen (19:28).
  9. Reiter „Beschriftungen“ (ABC) -> „Einzelne Beschriftungen“ wählen, Feld „Nummer“ auswählen, Textgröße auf 14 erhöhen (20:18), unter „Puffer“ das Häkchen bei „Textpuffer zeichnen“ setzen und mit „OK“ bestätigen (20:34).
  - *Zahl der Tipps/Klicks*: ca. 35 Klicks.
- **Witterung/Wind**: **nicht im Video**.

### Abschuss/Strecke eintragen (Felder)
- **nicht im Video**.

### Sichtung eintragen
- **nicht im Video**.

### Kartenebenen
Im Video werden folgende Ebenen gezeigt und angelegt (09:23–31:30):
- **Hintergrundkarten (Base Layer)**: „Google Sat“ (Google Satellitenbild). In der Liste sichtbar: „OpenStreetMap“.
- **Vektorebenen (Shapefiles)**:
  - „Reviergrenze“ (Polygon / Linienumrandung)
  - „Hochsitze“ (Punkt-Layer mit Attributen Nummer/Zustand)
  - „Drückjagdböcke“ (Punkt-Layer mit orangefarbenem Punkt-Symbol)
  - „Wildecker“ (Polygon-Layer mit schraffierter Füllung, 24:02)
  - „Pirschsteige“ (Linien-Layer mit weißer gestrichelter Linie, 26:20)
  - „Treiben“ (Linien-Layer mit orangefarbenen Richtungspfeilen, 28:30)

### Offline-Karten
- **nicht im Video** *(Es werden Online-Tile-Server für Satellitenbilder sowie lokal gespeicherte Shapefile-Vektordateien auf dem PC genutzt)*.

### Wetter/Wind
- **nicht im Video**.

### Jagdzeiten
- **nicht im Video**.

### Ergebnis / Fortschritt / Verlauf
- **Layer-Verwaltung** (31:25): Über das Häkchen neben jedem Layer in der Layer-Liste links können einzelne Kartenebenen je nach Bedarf ein- oder ausgeblendet werden (z. B. Karte nur für Treiben oder nur für Ansitz).
- **Erstellung einer fertigen Übersichtskarte** (33:08–38:55):
  1. Klick auf Menü Projekt → „Neues Drucklayout...“, Name „Rehewildwochenende 1 2020“ eingeben (33:14).
  2. Klick auf Icon „Karte zum Layout hinzufügen“ (33:45) und mit gedrückter Maustaste ein Rechteck über das weiße Blatt ziehen.
  3. Klick auf Icon „Legende hinzufügen“ (34:40) und in der Karte platzieren. Häkchen bei „Automatisch aktualisieren“ entfernen, nicht benötigte Einträge löschen, Schriftfarbe auf Weiß ändern (36:34).
  4. Klick auf Icon „Nordpfeil hinzufügen“ (37:05) und in die Karte einfügen.
  5. Klick auf Icon „Maßstab hinzufügen“ (37:15) und auf der Karte platzieren.
  6. Klick auf Icon „Als PDF exportieren“ (38:40), um die druckfähige Revierkarte als PDF-Datei abzuspeichern.

### Einstellungen / Profil
- Einstellungen innerhalb von QGIS für Symbolisierung, Beschriftungsgrößen und Textpuffer.
- Windows-Systemeinstellungen (03:40): Windows-Menü -> Einstellungen -> System -> Info (Überprüfung auf 64-Bit-Betriebssystem).
- Ein eigenes App-Nutzerprofil: **nicht im Video**.

### Bezahlseite (wann, Pläne/Stufen, Preise, Probezeit/Testzeit, Gratis-Grenze)
- **nicht im Video** *(Es gibt keine Bezahlseite und kein kostenpflichtiges Abo. Der Moderator weist bei 04:16 explizit darauf hin, dass QGIS eine Open-Source-Freeware ist und vollkommen kostenlos genutzt werden kann. Bei 04:21 und 05:25 ist auf der Website der Button „QGIS unterstützen / Jetzt spenden“ sichtbar, eine Spende ist jedoch freiwillig)*.

### Konto / Anmeldung
- **nicht im Video** *(Kein Benutzerkonto und keine Anmeldung erforderlich)*.

### Stärken und Beschwerden
- **Stärken**:
  - Vollkommen kostenlose Profi-GIS-Software ohne Abogebühren oder Einschränkungen.
  - Maximale Flexibilität: Beliebig viele eigene Punkte, Linien und Flächen anlegbar.
  - Gezieltes Ein- und Ausblenden von Ebenen ermöglicht maßgeschneiderte Karten für verschiedene Jagdanlässe (z. B. Drückjagd vs. Einzeljagd).
  - Professioneller Export als PDF für den Druck oder den digitalen Versand per WhatsApp/E-Mail.
- **Beschwerden / Nachteile**:
  - Sehr hohe Einarbeitungszeit und technische Hürden (Download, Bit-Version prüfen, Shapefiles manuell anlegen, Attributfelder definieren).
  - Rein auf dem PC/Laptop nutzbar, keine mobile App für das Smartphone im Revier gezeigt.
  - Keine automatisierten Jagdfunktionen (kein integriertes Streckenbuch, keine Windanzeige, keine Jagdzeiten).

---

## Was für unsere App wichtig ist

1. **Ebenen-Steuerung (Layer-Management)**: Das Prinzip, Reviereinrichtungen, Treiben, Pirschsteige und Grenzen in getrennten Ebenen abzuspeichern und per Häkchen ein-/auszublenden, verhindert unübersichtliche Karten. Dieses Muster sollte in der eigenen App einfach bedienbar sein.
2. **Drei elementare Geometrie-Typen**:
   - *Punkte*: Reviereinrichtungen (Hochsitze, Drückjagdböcke, Kirrungen).
   - *Linien*: Pirschsteige, Treiben-Richtung, Wechsel.
   - *Polygone*: Reviergrenze, Wildäcker, Ruhezonen.
3. **Lesbarkeit durch Textpuffer**: Zahlen und Namen auf Satellitenbildern benötigen zwingend eine Kontur/Textpuffer (z. B. weißer Schattierungskranz um schwarze Schrift), um auf wechselnden Untergründen (Wald/Wiese) lesbar zu bleiben.
4. **Komplexität reduzieren**: QGIS ist für viele Jäger zu kompliziert. Eine eigene App muss das Zeichnen von Grenzen und Setzen von Hochsitzen ohne Manuelle Tabellendefinition in wenigen Fingertipps auf dem Smartphone ermöglichen.
5. **Einfacher Karten-Export**: Das Erstellen einer übersichtlichen PDF-Revierkarte mit Legende, Nordpfeil und Maßstab zum Teilen mit Mitjägern ist ein großer Mehrwert, der in einer mobilen App möglichst automatisiert per 1-Klick funktionieren sollte.

# Wohnidee · Video 18: This AI App Just Did My Entire Interior Design Project

Link: https://www.youtube.com/watch?v=9EGarPgN7hA · Zweck: Ergebnis-Ansicht · ausgewertet 2026-12-14 18:38 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 33321 ein / 7217 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Ablage: `docs/leitbild/videos/Wohnidee/`

## Steckbrief

* **Länge**: 05:59 (05:59)
* **Sprache**: Englisch (00:01)
* **Art**: Vorstellung/Rundgang einer selbstentwickelten Web-App (00:15)
* **Sichtbares Datum / App-Fassung**: Dateidatum "2023-12-11" im Datei-Explorer sichtbar (00:57). Keine Versionsnummer sichtbar, da es sich um ein in "Google AI Studio" gebautes Entwicklerprojekt handelt (00:54).
* **Gerät**: Web/Desktop-Ansicht (Chrome-Browser) (00:54)
* **Gezeigte App(s)**: „Floor Plan Wizard“ (Grundriss-Assistent), eine eigene Web-App basierend auf Gemini und Google AI Studio (00:15, 00:54). Zusätzlich wird kurz ChatGPT für die Prompt-Generierung genutzt (03:11).

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video:
1. **00:01**: Das orangefarbene Logo „architutors“ auf schwarzem Hintergrund.
2. **00:04**: Ein schwarzes Textfeld mit der Aufschrift „ARCHITECTS, MEET YOUR REPLACEMENT“ (Architekten, lernt euren Ersatz kennen).
3. **00:07**: Eine 3D-Grafik eines weißen humanoiden Roboters mit der Aufschrift „AI“, der an einem Tisch Baupläne zeichnet.

---

## Befunde

### Menüleiste (Zahl, Namen, Reihenfolge der Reiter)
Die App besitzt eine am oberen Bildschirmrand platzierte, lineare Prozess-Schritt-Leiste mit **5 Schritten** (00:15, 00:54):
1. „1 Upload“ (Hochladen)
2. „2 Rendering“ (Rendering)
3. „3 Generation“ (Generierung)
4. „4 Edit Scenes“ (Szenen bearbeiten)
5. „5 Presentation“ (Präsentation)

Darüber befindet sich im Google AI Studio Rahmen eine schlichte Menüleiste mit den Reitern (00:54):
* „Preview“ (Vorschau)
* „Code“ (Code)
* „Full screen“ (Vollbild)
* „Device“ (Gerät)

### Startseite von oben nach unten
Die Startseite (Schritt 1 „Upload“) ist wie folgt aufgebaut (00:54):
1. **Header**: Schriftzug „Floor Plan Wizard“ mit der Unterüberschrift „Transform Floor Plans into Photorealistic Renders and Professional Presentations“ (Verwandle Grundrisse in fotorealistische Renderings und professionelle Präsentationen).
2. **Prozess-Leiste**: Die oben beschriebenen 5 Schritte.
3. **Schritt-Titel**: „Step 1: Upload Your Floor Plan“ (Schritt 1: Lade deinen Grundriss hoch).
4. **Anleitungstext**: „Upload a clear image of your floor plan. The AI will analyze the layout to begin the design process.“ (Lade ein klares Bild deines Grundrisses hoch. Die KI wird das Layout analysieren, um den Designprozess zu starten).
5. **Upload-Kachel**: Ein großer, grau umrandeter Bereich mit einer Wolke und einem Pfeil nach oben sowie der blauen Schaltfläche „Select Floor Plan“ (Grundriss auswählen).
6. **Seitennavigation (unten)**: Ein grauer Button „Previous Step“ (Vorheriger Schritt) links und ein blauer Button „Next Step“ (Nächster Schritt) rechts.
7. **Seitenleiste links**: Verschiedene System-Prompts/Funktions-Kacheln wie „Add AI Scene Generation“, „Add Style Suggestions“, „Implement Scene Editing“, „Add Presentation Generation“ und „Improve Rendering Options“.

*Hinweis: Klassische Werkzeug-Kacheln (wie Innen, Außen, Garten) gibt es auf der Startseite nicht, da die App als geführter Assistent für Grundrisse konzipiert ist (00:54).*

### Einstieg/Fragebogen Seite für Seite
Nicht im Video. Das Tool startet direkt im ersten Schritt des Design-Assistenten (00:54).

### Hauptaufgabe Schritt für Schritt mit Zahl der Tipps
Der gesamte Ablauf von der Bild-Eingabe bis zur fertigen Präsentation umfasst ca. **10 Tipps** (Hilfetexte im Interface):

1. **Grundriss hochladen**: Der Nutzer klickt auf „Select Floor Plan“ (00:55), wählt eine 2D-Grundriss-Datei aus dem lokalen Ordner (00:57) und lädt sie hoch. Die App scannt die Wände, Möbel und Zonen (01:05).
2. **Draufsicht-Rendering (Rendering)**: Über den Button „Next Step“ gelangt der Nutzer zu Schritt 2 (01:12). Er wählt die Anzahl der zu generierenden Varianten aus (Optionen: „1 Image“, „2 Images“, „3 Images“, „4 Images“ – im Video werden „4 Images“ gewählt) (01:23) und klickt auf „Start AI Rendering“ (01:27).
3. **Korrekturen im 3D-Grundriss**: Nach der Generierung wählt der Nutzer eines der vier Top-Down-Renderings aus („Select This Image“) (01:40) und bestätigt mit „Yes, I want this image“ (01:51). Zur Materialkorrektur zeichnet er mit einem roten Pinsel direkt auf den Tischen im Bild (02:05) und gibt den Prompt „make table countertop marble“ (Tischplatte aus Marmor machen) in die Box „Make Corrections“ ein (02:12). Er klickt auf „Submit Correction“ (02:16) und übernimmt das korrigierte Bild (02:34).
4. **Kamera-Perspektiven festlegen (Generation)**: In Schritt 3 klickt der Nutzer direkt auf Punkte im 2D-Grundriss, um Kamerapositionen („Viewpoints“) für die Innenansicht festzulegen (bis zu 8 Stück, im Video werden 8 rote Pins platziert) (02:43).
5. **Stil definieren**: Der Nutzer gibt im Feld „Enter a style“ einen Text-Prompt ein (02:51). Im Video wird ein detaillierter, von ChatGPT aus einem Referenzbild extrahierter Prompt hineinkopiert (03:30). Er klickt auf „Generate Scenes“ (03:39).
6. **Innenansichten prüfen**: Die App generiert ein Raster mit 8 fotorealistischen 3D-Perspektiven (03:41). Durch Klicken können diese im Großformat geöffnet werden (03:44).
7. **Szenen feintunen (Edit Scenes)**: In Schritt 4 (04:08) wählt der Nutzer eine Szene aus, maskiert den Deckenbereich und tippt „add a ceiling light here“ (hier eine Deckenlampe hinzufügen) (04:16). Über die Buttons „Day“ (Tag) und „Night“ (Nacht) sowie einen Farbtemperatur-Regler (04:13) passt er das Licht an.
8. **Präsentation erstellen (Presentation)**: In Schritt 5 (04:44) wählt er ein Farbthema unter „1. Customize Theme“ (z. B. „Minimalist Gray“) (04:56). Die App generiert automatisch ein fertiges Folienset („2. Edit Content“) mit den Renderings und Textbeschreibungen (04:49), das direkt über „Download Presentation (.zip)“ (05:22) heruntergeladen werden kann.

### Ergebnis/Fortschritt/Verlauf
* **Vorher/Nachher**: In Schritt 2 werden der ursprüngliche 2D-Plan („Original Plan Reference“) und das generierte 3D-Top-Down-Rendering („AI Rendering Area“) direkt nebeneinandergestellt (01:13).
* **Ergebnis-Funktionen**:
  * **Speichern**: Über den Button „Download All (.zip)“ in den Schritten 3 und 4 (03:41, 04:08) oder „Download Presentation (.zip)“ in Schritt 5 (05:22).
  * **Teilen**: Nicht im Video.
  * **Neu erzeugen**: Über den Button „Start Over“ (Neu starten) unten rechts (01:39, 05:20) oder „Regenerate“ (Neu generieren).
* **Raumerkennbarkeit**: Die KI hält die Wände, Fenster, Türen und Raumgrenzen extrem präzise ein. Die generierten Perspektiven passen exakt zu den im 2D-Plan markierten Sichtlinien (03:44, 05:24).
* **Verlauf/Galerie**: Es gibt kein globales Archiv. Die Zwischenschritte und generierten Renderings sind jedoch innerhalb des laufenden Prozesses in Rastern (z. B. 2x4-Layout) sichtbar (03:41, 04:05).

### Stil-Auswahl (Zahl, Darstellung)
* **Zahl der Presets**: **6 Stil-Schaltflächen** unter dem Prompt-Eingabefeld (02:55).
* **Namen**: „Mid-Century Modern“, „Scandinavian“, „Industrial“, „Coastal“, „Farmhouse“, „Townhouse“ (02:55).
* **Darstellung**: Kacheln mit kleinen, minimalistischen Symbol-Icons (02:55).
* **Zusatzfunktionen**: Freie Texteingabe („Enter a style“) und eine Schaltfläche „Suggest a Style“ (Stil vorschlagen) (02:51).

### Warte-Animation
Während der Berechnung erscheint ein schlichter, rotierender Ladekreis direkt im jeweiligen Rendering-Bereich mit der grauen Textanzeige „AI is generating...“ (KI generiert...) (01:28, 02:17).

### Einstellungen/Profil
Nicht im Video (Entwickler-Prototyp ohne Benutzerprofil-Menü).

### Bezahlseite (wann, Stufen, Preise, Testzeit, Gratis-Grenze)
Nicht im Video. Da es sich um ein internes Google AI Studio Entwickler-Projekt handelt, gibt es keine Paywall, keine Preise und keine Abostufen (00:54).

### Konto/Anmeldung
Nicht im Video.

### Stärken und Beschwerden
* **Stärken**:
  * Extrem präzise Transformation von 2D-Grundrissen in räumlich stimmige 3D-Renderings (01:05, 03:41).
  * Einfaches Einzeichnen direkt auf dem Rendering („Inpainting“), um gezielte Korrekturen (z. B. Materialwechsel auf Tischplatten) vorzunehmen (02:05).
  * Die Möglichkeit, Kamerapositionen interaktiv auf dem Grundriss festzulegen, um exakt gesteuerte Innenansichten zu erzeugen (02:43).
  * Automatische Erstellung einer fertigen Design-Präsentation inklusive Textbeschreibungen und Farbthemen (04:44).
* **Beschwerden / Einschränkungen**:
  * Der Sprecher erwähnt: „Sure, it's not perfect every time. AI is still learning the language of design.“ (Sicher, es ist nicht jedes Mal perfekt. Die KI lernt noch die Design-Sprache) (04:25). Manchmal werden Objekte fehlerhaft generiert, weshalb ein „Restore Original“ (Original wiederherstellen) Button integriert wurde (04:33).

---

## Was für unsere App wichtig ist

1. **Interaktive Kameraplatzierung auf dem Grundriss**: Die Funktion, Pins auf einem 2D-Plan zu setzen, um gezielte 3D-Perspektiven der Innenräume zu generieren, ist intuitiv und löst das Problem des „Herumratens“ bei der Prompt-Erstellung.
2. **Kombination aus Zeichnen und Text-Korrektur (Inpainting)**: Das direkte Markieren von Objekten im Bild mit einem simplen Pinsel, gefolgt von einer präzisen Textanweisung (z. B. „Tischplatte aus Marmor“), macht den Feinschliff enorm nutzerfreundlich.
3. **Automatisierte Präsentations-Generierung**: Für eine professionelle Recherche- oder Wohnideen-App ist der Export von Renderings in ein fertig designtes Folienset (mit Farbthemen) ein massiver Mehrwert gegenüber einem reinen Bilder-Download.
4. **Tag-/Nacht-Modus als Standard-Umschalter**: Ein einfacher Schieberegler oder Toggle für Tageslicht vs. Abendbeleuchtung vermeidet komplizierte Prompt-Eingaben für die Lichtstimmung.
5. **„Restore Original“-Sicherung**: Da KI-Modifikationen oft unerwünschte Artefakte erzeugen, ist ein Ein-Klick-Button zum Zurücksetzen auf das Ausgangs-Rendering für die Usability essenziell.

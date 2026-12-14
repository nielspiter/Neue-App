# Hausakte · Video 25: CamScanner Review: Scan On The Go!

Link: https://www.youtube.com/watch?v=2JcuC7x_VNw · Zweck: Test · ausgewertet 2026-12-14 18:52 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 9949 ein / 4106 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

**Ablage:** `docs/leitbild/videos/Hausakte/`

---

## Steckbrief

*   **Länge:** 01:42 (00:00 bis 01:42)
*   **Sprache:** Englisch
*   **Art:** Test / Erfahrungsbericht (Video-Review auf Capterra)
*   **Sichtbares Datum oder App-Fassung:** Nicht im Video (keine Einblendung oder Erwähnung eines Datums / einer Version im Video)
*   **Gerät:** Nicht im Video (die App-Oberfläche selbst wird im gesamten Video nicht gezeigt; es ist ein reines Interview-Video)
*   **Welche App(s) gezeigt werden:** CamScanner (nur als Logo-Einblendung „CamScanner“ mit einer 5-Sterne-Bewertung ab 00:00)

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video:
1.  **00:00** – Das Gesicht der Sprecherin Kelli D. vor einer Ziegelwand mit dem Logo „Capterra“ oben rechts und dem Overlay „Kelli D., CCO, Entertainment“ links unten sowie dem „CamScanner“-Logo mit 5 Sternen unten rechts.
2.  **00:09** – Ein blauer Bildschirm mit der weißen Textüberschrift „What business problem are you solving with your software?“ (*„Welches geschäftliche Problem lösen Sie mit Ihrer Software?“*).
3.  **00:12** – Erneute Ansicht der Sprecherin Kelli D. im rot-schwarz karierten Hemd vor der Ziegelwand.

---

## Befunde

### Menüleiste (Zahl, Namen, Reihenfolge der Reiter)
*   Nicht im Video.

### Startseite von oben nach unten (Liste, Werkzeugreihe, Suche)
*   Nicht im Video.

### Einstieg / Fragebogen Seite für Seite
*   Nicht im Video.

### Scan-Ablauf mit Zahl der Tipps bis zur PDF (Hauptaufgabe Schritt für Schritt)
Der eigentliche Scan-Ablauf wird nicht visuell in der App gezeigt, sondern von der Testerin nur mündlich beschrieben:
1.  **Schritt 1 (Dokumentenerfassung):** Ein Foto des Dokuments wird aufgenommen. Auch wenn man das Foto leicht schräg aufnimmt („a little bit off of the document“, 00:48), korrigiert die App dies (schätzungsweise 1 Tipp zur Aufnahme).
2.  **Schritt 2 (Automatische Korrektur):** Die Software führt automatisch eine Winkelanpassung durch („automatic right angles“, 00:45) und analysiert die Zeichen, um sicherzustellen, dass nichts abgeschnitten wird („looks into the characters and makes sure it's not cutting things off“, 00:59) (0 Tipps, da vollautomatisch).
3.  **Schritt 3 (Speichern):** Die Testerin warnt eindringlich, dass man bei mehrseitigen Dokumenten direkt zu Beginn auf Speichern klicken muss („always when you start scanning... go ahead and click save“, 01:31), da sonst bei schlechter Verbindung Daten verloren gehen können (1 Tipp).
*   *Gesamtzahl der Tipps bis zur fertigen Datei:* Schätzungsweise 2 Tipps (Aufnahme + manuelles Speichern zu Beginn), basierend auf der mündlichen Schilderung.

### Dokument-Ansicht (OCR, Unterschrift)
*   Nicht im Video (OCR wird nur indirekt als Zeichenerkennung zur Randerkennung bei 00:59 erwähnt; eine konkrete Ansicht oder Unterschriftenfunktion ist nicht im Video).

### Ordner / Sortierung
*   Nicht im Video.

### Ausweis-Scan
*   Nicht im Video.

### Bezahlseite (Wann, Stufen, Preise, Probezeit, Wasserzeichen)
*   Nicht im Video.

### Konto / Anmeldung
*   Nicht im Video.

### Ergebnis / Fortschritt / Verlauf
*   Nicht im Video.

### Einstellungen / Profil
*   Nicht im Video.

### Stärken und Beschwerden
*   **Stärken:**
    *   Erzeugt Scans, die im geschäftlichen Umfeld (selbst bei anspruchsvollen Kunden) voll akzeptiert werden, im Gegensatz zu normalen Smartphone-Fotos, die oft als unprofessionell zurückgewiesen werden (00:20).
    *   Hervorragende automatische Perspektiven- und Winkelkennung („automatic right angles“, 00:45).
    *   Sehr schnelles Arbeiten der Erkennungs-Algorithmen (00:52).
    *   Intelligentes Zuschneiden, das Textelemente analysiert, damit keine Inhalte abgeschnitten werden (00:59).
*   **Beschwerden / Risiken:**
    *   **Schwerer Datenverlust bei mehrseitigen Dokumenten:** Die Testerin berichtet, dass sie ein 45-seitiges Dokument gescannt hat und alle Daten verlor, weil die Internetverbindung (Wi-Fi / Mobilfunk) schlecht war und sie den Scan nicht direkt zu Beginn gesichert hatte (01:24).
    *   Sie bemängelt indirekt, dass die App den Nutzer nicht standardmäßig zwingt oder im Hintergrund absichert, sondern man aktiv direkt beim Starten des Scanvorgangs auf „Save“ (*Speichern*) drücken muss (01:31).

---

## Was für unsere App wichtig ist

Aus den Praxiserfahrungen dieser echten Nutzerin lassen sich folgende Kern-Anforderungen für die Entwicklung unserer eigenen App „Hausakte“ ableiten:

1.  **Lokales Auto-Save für mehrseitige Dokumente (höchste Priorität):** 
    Um den von der Testerin beschriebenen Frust (Verlust von 45 Seiten bei schlechter Verbindung, siehe 01:24) absolut auszuschließen, muss unsere App jede gescannte Seite *sofort lokal auf dem Gerät zwischenspeichern* (im Cache oder einer lokalen Datenbank). Ein Datenverlust durch abgebrochene Internetverbindungen oder App-Abstürze darf nicht vorkommen.
2.  **Automatische Perspektivenkorrektur und Beschnitt:**
    Die Nutzerin lobt die „automatische Winkelanpassung“ (00:45) als das beste Feature. Unsere App benötigt ebenfalls einen robusten Algorithmus, der Dokumentenränder selbst bei schräger Kamera-Haltung erkennt und das Bild automatisch entzerrt.
3.  **Inhaltsschutz beim Zuschneiden (Inhaltserkennung):**
    Die Randerkennung sollte so intelligent sein, dass sie nicht starr schneidet, sondern prüft, ob Textzeichen abgeschnitten werden würden (00:59). Ein Sicherheitsabstand um erkannten Text herum verhindert fehlerhafte Zuschnitte.
4.  **Visuelle Unterscheidung „Foto vs. Scan“:**
    Kunden und Behörden lehnen einfache Fotos oft ab (00:20). Unsere App muss durch entsprechende Kontrast- und Farbfilter (z. B. Dokumenten-Optimierung: Text schärfen, Hintergrund weiß rechnen) sicherstellen, dass das Endergebnis wie ein echter Flachbett-Scan aussieht.

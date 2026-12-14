# Mitschrift · Video 33: Otter AI Powered Free Voice to Text App - Demo & Features

Link: https://www.youtube.com/watch?v=Al_j-a1Jnmo · Zweck: Funktionsdemo · ausgewertet 2026-12-14 19:08 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 36504 ein / 8897 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die detaillierte Auswertung des YouTube-Videos für das Projekt „Mitschrift“ basierend auf Ihren Vorgaben.

---

# Spezifikation: Otter AI Powered Free Voice to Text App - Demo & Features

**Ablagepfad:** `docs/leitbild/videos/Mitschrift/` (Zweig `claude/mitschrift-leitbild`)

---

## Steckbrief

*   **Länge:** 06:46 (06:46)
*   **Sprache:** Englisch (00:01)
*   **Art:** Funktionsdemo / Test durch einen Anwender (00:01)
*   **Sichtbares Datum oder App-Fassung:** Erstellungsdatum einer Notiz im Video ist der "Wed, 2/13, 11:04 AM" (Mittwoch, 13. Februar, 11:04 Uhr) (00:00). Eine Versionsnummer der App ist nicht direkt zu sehen.
*   **Gerät:** Web-App (aufgerufen im Google Chrome Browser unter macOS) (00:00)
*   **Gezeigte App(s):** Otter.ai (Web-Version) (00:11)

---

## Prüfung

Die ersten drei sichtbaren Elemente im Video zur Verifizierung:
1.  **00:00:** Ein geöffneter Chrome-Browser mit der URL `https://otter.ai/recording?r=...` und dem Seitentitel "Note - Otter Voice Notes" (Notiz - Otter Sprachnotizen).
2.  **00:00:** Der Titel des Dokuments "Note" (Notiz) mit dem Zeitstempel "Wed, 2/13, 11:04 AM" (Mittwoch, 13. Februar, 11:04 Uhr) sowie einer Dauer von "0:03" Minuten.
3.  **00:00:** Am unteren Bildschirmrand befinden sich drei Steuerungselemente: Ein Pause-Symbol, ein blaues Icon mit einer Person und ein blaues Icon mit einer Videokamera.

---

## Befunde

### Menüleiste (Namen der Reiter)
*   In der linken Haupt-Seitenleiste befinden sich zwei Reiter unter dem Logo-Schriftzug „Olli“:
    1.  "Conversations" (Gespräche) (03:12)
    2.  "Groups" (Gruppen) (03:12)
*   Oben rechts im Dokumenten-Bildschirm befindet sich ein einzelner blauer Button namens "Share" (Teilen) (00:00).

### Startseite (von oben nach unten)
*   Die Startseite (Übersicht unter "Conversations") zeigt folgende Struktur (03:12):
    1.  **Status-Banner:** Ein blaues Banner ganz oben meldet "Recording saved in Conversations" (Aufnahme in Gespräche gespeichert) (03:12).
    2.  **Aktionsbereich (rechts):** Ein blauer Button "Start recording" (Aufnahme starten) und darunter ein Link "Import audio/video" (Audio/Video importieren) (03:12).
    3.  **Sektion "This Week" (Diese Woche):** Listet die aktuelle Aufnahme "Note" (Notiz) mit Erstellungsdatum, Uhrzeit und dem Status "In Processing" (Wird verarbeitet) (03:12).
    4.  **Sektion "Last Week" (Letzte Woche):** Zeigt eine Liste älterer Aufnahmen (z.B. "Evan Tardy Calls..."). Jede Zeile enthält das Datum, die Uhrzeit, die Gesamtlänge der Aufnahme sowie eine Zeile mit grauen Schlagwörtern (Summary Keywords). Am rechten Rand jeder Zeile befinden sich Optionen zum Löschen (Mülleimer-Icon) und Teilen (03:12).

### Ablauf „Aufnahme starten → Live-Abschrift → Pause → Stopp → Abschrift/Zusammenfassung“
1.  **Aufnahme fortsetzen/starten:** Der Nutzer startet bzw. entpausiert die Aufnahme durch Klick auf das blaue "Record"-Symbol (Mikrofon) in der unteren Mitte des Bildschirms (00:30, **1 Tipp**).
2.  **Live-Abschrift:** Der gesprochene Text wird mit ca. 2 Sekunden Verzögerung live in das Dokument geschrieben (00:32). Eine blaue Wellenform am unteren Bildschirmrand visualisiert die Audio-Aktivität (00:32). Das System erzeugt bei längeren Sprechpausen automatisch neue Absätze ("line breaks") (00:55).
3.  **Pause:** Der Nutzer klickt auf das Pause-Symbol (zwei vertikale Striche) unten links (03:10, **1 Tipp**). Die Wellenform stoppt.
4.  **Stopp & Speichern:** Der Nutzer klickt auf den Zurück-Pfeil oben links (03:11, **1 Tipp**). Die Aufnahme wird unter "Conversations" gespeichert (03:12) und automatisch im Hintergrund verarbeitet ("In Processing") (03:12).
5.  **Abschrift/Zusammenfassung öffnen:** Der Nutzer klickt in der Liste auf den verarbeiteten Eintrag (03:14, **1 Tipp**). Das Dokument öffnet sich und zeigt nach Abschluss der Verarbeitung automatisch die Sektion "SUMMARY KEYWORDS" (Zusammenfassungs-Schlüsselwörter) am oberen Rand des Textes an (03:23).
*   **Gesamtzahl der Tipps für den Ablauf:** Ca. 4 Tipps/Klicks.

### Abschrift-Bildschirm (Sprecher, Zeitmarken, Wort-Markierung, Markieren, Bearbeiten)
*   **Sprecher:** Standardmäßig ist kein Sprechername zugewiesen. Der Nutzer kann im Drei-Punkte-Menü rechts oben "Rematch Speaker" (Sprecher neu abgleichen) wählen (05:29). Wenn man einen Sprecher einmal benennt, sucht das System alle anderen Vorkommen dieser Stimme im Dokument und weist den Namen automatisch überall zu (05:56).
*   **Zeitmarken:** Links neben jedem Textblock wird die genaue Startzeit im Format "m:ss" (z.B. "0:05", "0:19") in hellgrauer Schrift angezeigt (03:30).
*   **Wort-Markierung beim Abspielen:** Wenn das Audio abgespielt wird (04:06), wird das aktuell gesprochene Wort hellblau hervorgehoben. Der aktive Textblock erhält am linken Rand einen vertikalen blauen Balken.
*   **Markieren:** Wenn Text mit der Maus markiert wird (05:10), erscheint ein kleines Pop-up-Menü mit Optionen wie "Highlight" (Hervorheben - Text gelb hinterlegen) oder "Copy" (Kopieren) (05:12).
*   **Bearbeiten:** Fährt man über einen Textblock, erscheint oben rechts das Symbol eines Stifts (04:44). Ein Klick darauf öffnet den Editor-Modus für diesen Block. Am unteren Bildschirmrand erscheint die Anzeige "All changes saved" (Alle Änderungen gespeichert) sowie ein "Done"-Button (Fertig) (04:44). Textteile können gelöscht, überschrieben oder korrigiert werden (05:01).

### Liste / Ordner / Suche
*   **Suche:** Oben rechts im geöffneten Dokument befindet sich eine Suchleiste (03:48). Gibt man einen Suchbegriff ein (z. B. "conversation" oder "idea"), werden alle Treffer im Dokument gelb markiert (03:48, 04:20). Über Pfeiltasten ("nach oben" / "nach unten") kann man schrittweise durch die Treffer springen (z. B. "1 of 3") (03:48).
*   **Ordner / Gruppen:** In der linken Navigationsleiste gibt es den Punkt "Groups" (Gruppen) (05:27), um Unterhaltungen für bestimmte Teams freizugeben. Klassische Ordnerstrukturen werden im Video nicht gezeigt.

### Teilen / Export (Formate)
*   **Teilen-Fenster:** Klickt man auf "Share" (Teilen) oben rechts (01:57), öffnet sich ein Overlay (05:17). Dort kann man Namen, E-Mail-Adressen oder Gruppen eingeben ("To: Names, emails, or groups") oder mittels "Create a link" (Link erstellen) einen Web-Link generieren ("Anyone with the link can view") (05:18).
*   **Export-Optionen:** Über das Drei-Punkte-Menü oben rechts (05:29) sind folgende Export-Optionen verfügbar:
    *   "Export Text" (Text exportieren) (05:29)
    *   "Export Audio" (Audio exportieren) (05:29)

### Einstellungen / Profil
*   *Nicht im Video.*

### Bezahlseite (Pläne, Probezeit, Grenzen)
*   Die Bezahlseite selbst wird nicht aufgerufen, aber der Sprecher erklärt die Preise und Limits mündlich:
    *   **Gratis-Grenze (Basic):** 600 Minuten ("600 minutes") pro Monat kostenlos (00:21).
    *   **Premium-Stufe:** Kostet "only like 10 bucks" (nur ca. 10 Dollar, unsicher ob pro Monat) für 6.000 Minuten ("6000 minutes") (00:27).
    *   *Probezeit:* Nicht im Video erwähnt.

### Einstieg / Fragebogen
*   *Nicht im Video.* (Die Demo startet direkt in einem geöffneten Bearbeitungsdokument im Web-Browser).

### Hinweise zur Einwilligung der Gesprächspartner
*   Der Sprecher weist bei der Demonstration einer Aufnahme explizit darauf hin: "making sure, of course, that you let your client or prospect or whoever you're chatting with know that you're recording" (stellen Sie natürlich sicher, dass Sie Ihren Kunden, potenziellen Kunden oder Gesprächspartner wissen lassen, dass Sie aufnehmen) (02:30).

---

## Was für unsere App wichtig ist

Folgende Erkenntnisse und Muster aus der Otter-AI-Web-Demo sind für die Entwicklung unserer eigenen App von Bedeutung:

1.  **Zusammenfassung durch Keywords ("Summary Keywords"):** Die automatische Platzierung von Schlagwörtern über dem Text (03:23) ist ein hervorragender visueller Einstieg, um den Inhalt eines Dokuments auf einen Blick zu erfassen, ohne das gesamte Transkript lesen zu müssen.
2.  **Sprecherzuweisung mit Autovervollständigung ("Rematch Speaker"):** Das Konzept, einen Sprecher einmalig zu benennen und dieses Label automatisch rückwirkend auf die gesamte Audio-Stimme im Dokument anzuwenden (05:56), reduziert die Nachbearbeitungszeit drastisch.
3.  **Such-Navigation im Text:** Die Kombination aus Suchfeld, Hervorhebung der Treffer im Text (gelb) und der Möglichkeit, direkt zu dieser Stelle zu springen und das Audio dort abzuspielen (03:48, 04:06), ist ein zentrales Komfortmerkmal für lange Aufnahmen.
4.  **Problem unstrukturierter Monologe ("Long Rant"):** Wenn ein Sprecher sehr lange ohne Pause redet, erzeugt Otter einen massiven, ununterbrochenen Textblock (06:23). Für unsere App sollten wir überlegen, auch bei durchgehendem Sprechen nach einer bestimmten Wortanzahl oder Zeitspanne (z. B. alle 30–60 Sekunden) einen automatischen Absatz einzufügen.
5.  **Lokaler Editiermodus pro Absatz:** Statt das gesamte Dokument in einen globalen "Bearbeitungsmodus" zu versetzen, wechselt Otter per Klick auf ein Stiftsymbol (04:44) nur den jeweiligen Absatz in den Schreibmodus. Das verhindert versehentliches Löschen in anderen Textbereichen.

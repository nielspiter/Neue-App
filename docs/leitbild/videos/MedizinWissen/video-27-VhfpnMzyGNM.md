# MedizinWissen · Video 27: 2025-04-25 AI Mode

Link: https://www.youtube.com/watch?v=VhfpnMzyGNM · Zweck: KI-Modus neue Oberfläche · ausgewertet 2026-12-14 18:58 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 36624 ein / 8399 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die systematische Auswertung des Videos gemäß Ihren Vorgaben für das Projekt `MedizinWissen` (Zweig `claude/medizinwissen-leitbild`).

Ablage-Pfad: `docs/leitbild/videos/MedizinWissen/`

---

## Steckbrief

*   **Länge:** 06:33 (00:00 bis 06:33)
*   **Sprache:** Englisch (00:03)
*   **Art:** Interner Produkt-Rundgang / Entwickler-Demo (Show and Tell) [00:10]
*   **Sichtbares Datum / App-Fassung:** Kein explizites Versionsdatum im UI sichtbar, aber im Video-Chat wird das Feature als "hinter einem Feature-Flag" im Playground und lokal laufend beschrieben [00:21, 00:27].
*   **Gerät:** Web-App (Desktop-Ansicht im Google Chrome Browser) [00:27]
*   **Gezeigte App(s):** `"omni"` (Datenanalyse- und Business-Intelligence-Plattform mit integriertem KI-Chat) [00:25]

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video zur Identifikation:
1.  **00:00** – Raster-Ansicht einer Videokonferenz auf der Plattform `"Omnia"` mit den Videobildern der Teilnehmer und einem Chat-Fenster auf der rechten Seite.
2.  **00:06** – Das Teilen des Bildschirms durch den Nutzer "Bobby" startet; ein grauer Übergangsschirm erscheint.
3.  **00:08** – Das Browserfenster mit der Web-App `"omni"` und der geöffneten Oberfläche `"AI Chat"` wird vollständig sichtbar.

---

## Befunde

### Menüleiste (Zahl, Namen, Reihenfolge der Reiter)
*   **Standard-Startseite (00:27):**
    Es gibt eine linke, vertikale Seitenleiste mit dem Logo `"omni"` ganz oben und folgenden Elementen (Reihenfolge von oben nach unten):
    1.  `"Search"` (Suche) [00:27]
    2.  `"Home"` (Startseite) [00:27]
    3.  `"Documents"` (Dokumente) – ausgeklappt mit den vier Unterreitern:
        *   `"My documents"` (Meine Dokumente)
        *   `"All files"` (Alle Dateien)
        *   `"My activity"` (Meine Aktivitäten)
        *   `"Trash"` (Papierkorb) [00:27]
    4.  Ein rundes Benutzerprofil-Icon ganz unten links [00:27]
*   **Im KI-Modus / AI-Chat (00:34):**
    Die Seitenleiste ändert sich zu einer Chat-spezifischen Navigation:
    1.  Logo `"omni"` ganz oben [00:34]
    2.  `"New Chat"` (Neuer Chat) – Button mit Plus-Symbol [00:34]
    3.  `"Recent Chats"` (Letzte Chats) – Bereichsüberschrift mit darunter aufgelisteten früheren Chats (z. B. `"Who had the highest margin last week?"`) [00:34]

### Startseite (Suchfeld, zuletzt gelesen, Empfehlungen)
*   **Aufbau der Startseite (00:28):**
    *   **Oben:** Header-Zeile mit dem App-Namen `"omni"` und einem Button `"+ New Analysis"` (Neue Analyse) auf der rechten Seite.
    *   **Mitte:** Die Überschrift `"Home"` (Startseite), direkt darunter die Sektion `"For you"` (Für dich) [00:28].
    *   **Unten (00:28):** Eine tabellarische Liste der zuletzt genutzten oder empfohlenen Dokumente. Sichtbare Spalten: Name des Dokuments (z. B. `"Brand Lookup (original)"`), Typ des Dokuments (z. B. `"Workbook"`, `"Home Page"`), Besitzer, Aufrufzahlen und das Datum der letzten Änderung.
    *   *Suchfeld / Zuletzt gelesen:* Ein dediziertes globales Suchfeld ist auf der Startseite nicht direkt im Hauptbereich platziert, sondern als Reiter `"Search"` in der Seitenleiste [00:27]. Ein "Zuletzt gelesen"-Bereich entspricht der gezeigten Tabelle unter `"For you"`.

### Einstieg / Fragebogen Seite für Seite
*   **nicht im Video** (Es gibt keinen Onboarding-Fragebogen; der Zugang zum Chat erfolgt direkt über die Eingabe von `"/chat"` in der URL-Zeile [00:30]).

### Artikelansicht (High-Yield, Begriffs-Erklärung)
*   **nicht im Video** (Es handelt sich um eine BI-Analyse-App, nicht um eine medizinische Artikel-Lern-App).

### Hauptaufgabe: Qbank-Ablauf / Datenabfrage Schritt für Schritt (KI-Modus)
Da es sich um eine Datenanalyse-App handelt, wird hier die Hauptaufgabe **„Datenabfrage und Visualisierung im KI-Chat“** Schritt für Schritt beschrieben.

*   **Zahl der interaktiven Tipps (Tooltips / UI-Hilfen):** 
    *   **1 Tipp** (Beim Bewegen des Mauszeigers über das generierte Liniendiagramm erscheint ein interaktiver Tooltip mit den genauen Werten des jeweiligen Datenpunkts [02:37]).

*   **Schritt-für-Schritt-Ablauf:**
    1.  **Aufruf des KI-Modus (00:31):** Der Nutzer navigiert im Browser zur URL und fügt `"/chat"` hinzu. Die Seite `"AI Chat"` lädt.
    2.  **Verbindung & Modell wählen (00:39):** Am unteren Bildschirmrand über der Chat-Eingabe wählt der Nutzer über Dropdown-Menüs die Datenverbindung (z. B. `"BigQuery Demo"`), das Datenmodell (z. B. `"BigQuery Demo 2"`) und das Thema (z. B. `"nba"`) aus.
    3.  **Abfrage eingeben (00:50):** Der Nutzer tippt die Frage `"show me the players with the highest salaries"` (Zeig mir die Spieler mit den höchsten Gehältern) ein und schickt sie ab.
    4.  **Inline-Visualisierung erhalten (01:00):** Die KI `"Bobby AI"` antwortet mit `"I have a query for you"` (Ich habe eine Abfrage für Sie) und gibt direkt darunter eine scrollbare Tabelle mit den echten Datenbankergebnissen aus (Spielername und Gehalt, z. B. Kobe Bryant: $25.000.000) [01:03].
    5.  **Themenwechsel & Fehlertoleranz (01:21):** Der Nutzer wechselt das Thema im Dropdown auf `"Bikeshare"`. Er fragt die KI: `"what should I ask next"` (Was soll ich als Nächstes fragen?) [01:29].
    6.  **Smarte Vorschläge nutzen (01:37):** Da das System erkennt, dass die vorherigen Gehaltsfragen nicht zum Fahrrad-Sharing passen, entschuldigt es sich und schlägt stattdessen passende Fragen als anklickbare Buttons vor (z. B. `"How many bike trips were taken?"`) [01:51].
    7.  **Auto-Visualisierung (Auto-Viz) (01:58):** Der Nutzer klickt auf den Vorschlag. Das System generiert automatisch eine Großzahl-KPI-Kachel (`"2,271,152"`), da dies für eine Gesamtsumme die beste Darstellungsform ist.
    8.  **Komplexere Folgefrage (02:10):** Der Nutzer schreibt `"break this out by week"` (Brich dies nach Wochen auf). Die KI generiert automatisch ein interaktives Liniendiagramm [02:20]. Das Diagramm lässt sich per Mausbewegung an den Rändern in der Größe anpassen [02:43].
    9.  **Fehlerbehandlung (Retry-Logik) in Aktion (03:05):** Auf einer lokalen Entwicklungs-Instanz gibt der Nutzer eine komplexe mathematische Abfrage ein: `"How many events per week for the past year and divide the number of events by 17"` [03:07].
    10. **Automatischer Wiederholungsversuch (03:38):** Der erste Abfrageversuch schlägt fehl. Das System gibt die transparente Meldung aus: `"The first thing I tried didn't quite work. Please wait a little while I try again..."` (Das Erste, was ich versucht habe, hat nicht geklappt. Bitte warten Sie, während ich es erneut versuche...) und startet im Hintergrund eine Retry-Logik [03:45].
    11. **Umschalten zwischen Rohdaten und Chart (04:12):** Nach erfolgreicher Generierung kann der Nutzer über einen Button `"Toggle Results"` (Ergebnisse umschalten) [04:12] direkt zwischen der Grafik-Ansicht (`"Chart"`) und der tabellarischen Ansicht (`"Results"`) wechseln [04:14], um die zugrundeliegenden Berechnungen der KI manuell zu prüfen [04:22].

### Analyse / Fortschritt
*   **nicht im Video** (Keine Benutzerstatistiken oder Lernfortschritte vorhanden).

### Lernplan
*   **nicht im Video** (Kein medizinscher oder zeitlicher Lernplan vorhanden).

### Anki-Zusatz
*   **nicht im Video** (Keine Verbindung zu Karteikarten-Systemen).

### Bezahlseite (wann, Stufen, Preise, Testzeit, Gratis-Grenze)
*   **nicht im Video** (Es handelt sich um ein internes Präsentationstool ohne Bezahlschranken oder Preisstufen).

### Konto / Anmeldung / Abgleich
*   **nicht im Video** (Der Nutzer ist bereits im System eingeloggt; es wird kein Anmeldevorgang oder Synchronisations-Setup gezeigt).

### Stärken und Beschwerden (Feedback aus der Entwicklerrunde)
*   **Stärken:**
    *   **Auto-Viz (Automatische Visualisierung):** Das System entscheidet selbstständig, ob eine Tabelle, ein einzelner KPI-Wert oder ein Liniendiagramm für die Antwort am besten geeignet ist [02:01].
    *   **Geringe Frustration durch Retry-Logik:** Scheitert ein SQL-Generierungsversuch, fängt die App den Fehler ab, informiert den Nutzer freundlich und versucht es automatisch mit einem anderen Ansatz [03:38].
    *   **Transparenz ("Toggle-Ansicht"):** Der Wechsel zwischen berechneter Tabelle und Diagramm direkt im Chat-Fenster stärkt das Vertrauen in die KI-Antworten [04:14].
*   **Beschwerden / Schwächen (aus der Q&A-Runde der Entwickler):**
    *   **Keine API-Externalisierung:** Die Visualisierungs-APIs sind noch nicht für externe Anwendungen freigegeben; die Integration ist komplex und wird noch dauern [05:18].
    *   **Kein direkter Export:** Es gibt noch keine Möglichkeit, eine im Chat generierte Ansicht direkt in ein Arbeitsblatt (`"Workbook"`) zu exportieren oder abzuspeichern, um sie später anzupassen [05:40].
    *   **Fehlerbehandlung nur im Frontend:** Die smarte Retry-Logik läuft aktuell primär im Frontend; die API hinkt hier noch hinterher, weshalb die Fehlerbehandlung bei API-Nutzung schlechter ist [06:14].

---

## Was für unsere App wichtig ist

Für die Entwicklung von **MedizinWissen** lassen sich aus diesem KI-Modus folgende Kernpunkte für die Benutzeroberfläche und Funktionalität ableiten:

1.  **Smarte Fehlertoleranz bei Freitexteingaben:** Wenn ein Medizinstudent im KI-Suchfeld eine unklare oder fehlerhafte Frage eingibt (z. B. Tippfehler bei Fachbegriffen), sollte die App nicht einfach "Keine Ergebnisse" anzeigen. Eine transparente Retry-Logik, die dem Nutzer signalisiert: *"Ich habe deine Frage nicht ganz verstanden, suche jetzt nach ähnlichen Begriffen..."*, verhindert Frustration.
2.  **Proaktive Antwort-Vorschläge (Follow-up-Buttons):** Passt eine Suchanfrage nicht zum aktuellen Lernbereich, sollte das System (wie bei 01:40 gezeigt) direkt alternative, klickbare Fragen vorschlagen. Für uns bedeutet das: Sucht der Nutzer im falschen Fachgebiet, schlägt die KI passende, verwandte Themengebiete oder Leitlinien-Fragen vor.
3.  **Auto-Visualisierung für Laborwerte und Leitlinien:** Das Prinzip von Auto-Viz lässt sich hervorragend auf die Befund- und Artikelansicht übertragen. Gibt ein Nutzer eine Frage zu Laborparametern ein, sollte die App automatisch entscheiden, ob sie eine Normwert-Tabelle, ein Diagramm (z. B. Krankheitsverlauf über die Zeit) oder eine einfache Definition anzeigt.
4.  **Umschaltbare Datentiefe ("Toggle-Ansicht"):** Mediziner benötigen oft sowohl die schnelle visuelle Übersicht als auch die harten, detaillierten Fakten. Ein schneller Umschalter (wie `"Toggle Results"` bei 04:12) zwischen einer anschaulichen Infografik und einer detaillierten textbasierten Studienschlussfolgerung bzw. Leitlinien-Tabelle erhöht den Nutzwert enorm.
5.  **Direkte Speicheroption einplanen (Vermeidung der gezeigten Schwäche):** Die Entwickler im Video bemängeln das Fehlen einer Exportfunktion in Arbeitsbereiche [05:40]. Wir sollten im KI-Suchmodus von MedizinWissen direkt einen Button anbieten, mit dem generierte Antworten, Tabellen oder Erklärungen sofort mit einem Klick im eigenen "Lernplan", den "Favoriten" oder als "Anki-Karteikarte" abgelegt werden können.

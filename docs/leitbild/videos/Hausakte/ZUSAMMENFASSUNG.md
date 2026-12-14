# Leitbild aus Videos: Hausakte

Grundlage: 33 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:15 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: Scanner & PDF

**Ablagepfad:** `docs/leitbild/videos/Hausakte/`  
**Analysierte Quellmedien:** Videos 1, 2, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 35, 36, 37.

---

## Kurzurteil
Die detaillierten Video-Analysen von CamScanner und vergleichbaren Scan-Anwendungen zeigen technisch ausgereifte Lösungen für mobiles Scannen, die vor allem durch automatisierte Kantenerkennung, Kontrastoptimierung und vielseitige Exportoptionen überzeugen. Gleichzeitig verdeutlichen die Berichte erhebliche Defizite bei der Benutzerführung, wie etwa aggressive Paywalls direkt nach dem App-Start, restriktive Einschränkungen im Funktionsumfang und drohende Datenverluste bei instabilen Internetverbindungen. Für die Entwicklung unserer eigenen Anwendung liefert dieses konsolidierte Leitbild wesentliche Erkenntnisse, um einen schnellen, offline-sicheren und nutzerfreundlichen Workflow ohne Registrierungszwang zu gestalten.

---

## Menüleiste

Die Menüführung der App wurde über die Jahre hinweg stark verändert. Für unser Leitbild gilt die modernere Fassung (ab 2024/2025) als Referenz.

### Widersprüche und Evolution der Menüleiste
*   **Seitenmenü vs. Tab-Bar:** In älteren Android-Versionen (z. B. Video 9 [00:33], Video 18 [00:24] aus dem Jahr 2020) gibt es keine untere Menüleiste. Die Steuerung erfolgt dort ausschließlich über ein seitliches Hamburger-Ausklappmenü (9 bis 10 Punkte). Neuere Versionen (ab 2024, z. B. Videos 1, 8, 10, 17, 19, 27, 36) nutzen standardmäßig eine feste untere Menüleiste mit 4 bis 5 Elementen und einem zentralen, schwebenden Auslöser-Button. Die neuere Fassung gilt.
*   **Reiter-Anzahl:** Video 8 (2024), Video 10 (2025), Video 17 (2025) und Video 36 (2022) zeigen eine Struktur mit 4 Reitern und einem zentralen, schwebenden Kamera-Button. Video 1 (2025) weist dem zentralen Kamera-Button eine feste Position als dritter von 5 Reitern zu. Da in der Praxis die visuelle Trennung des Auslösers dominiert, wird dieser folgend separat aufgeführt.
*   **Abweichende Tablet-Schnittstelle:** Auf Tablets im Querformat (Video 12 [00:05], Video 30 [00:56]) weicht das Design zu einer vertikalen, dunkelblauen Menüleiste am linken Bildschirmrand mit 8 Icons ab.

| Position (Modernes Layout) | Name original | Name deutsch (Funktion) | Inhalt / Beschreibung | Quelle |
| :--- | :--- | :--- | :--- | :--- |
| Reiter 1 (ganz links) | `Home` | Startseite | Standard-Einstiegspunkt; enthält Dokumenten-Verlauf, Suche und Schnellzugriff-Werkzeuge. | Videos 1, 8, 10, 17, 19, 27, 36 |
| Reiter 2 (links-mittig) | `Files` / `Docs` | Dateien / Dokumente | Übersicht der lokal und in der Cloud gespeicherten Verzeichnisse und Dateien. | Videos 1, 8, 10, 17, 19, 27, 36 |
| Center-Button (schwebend) | Kamera-Symbol | Scan-Auslöser | Auffälliger, meist grüner runder Button (Floating Action Button) zum direkten Starten des Kamerasuchers. | Videos 1, 8, 10, 17, 19, 27, 36 |
| Reiter 3 (rechts-mittig) | `Tools` | Werkzeuge | Zugriff auf alle Zusatzfunktionen (Konverter, PDF-Werkzeuge, OCR-Optionen). | Videos 1, 8, 10, 17, 19, 27, 36 |
| Reiter 4 (ganz rechts) | `Me` | Ich / Profil | Benutzerprofil, Synchronisationseinstellungen, Kundenservice und Kontoverwaltung. | Videos 1, 8, 10, 17, 19, 27, 36 |

---

## Startseite

Die Startseite (Reiter `Home`) modernerer Produktversionen ist vertikal wie folgt strukturiert:

1.  **Kopfzeile:**
    *   **Links:** Profil-/Synchronisations-Symbol (oder Hamburger-Menü-Icon bei älteren Versionen).
    *   **Mitte:** Breite Suchleiste mit Lupe und Platzhaltertext `Search` (Videos 1, 8, 10, 17, 19, 27, 33, 36).
    *   **Rechts:** Goldenes Kronen-Symbol (Premium-Bereich), Cloud-Upload-Symbol (Synchronisationsstatus) und ein Drei-Punkte-Menü für erweiterte Startseiten-Aktionen.
2.  **Werkzeug-Grid / Schnellzugriff-Icons:**
    *   Direkt unter der Suche befindet sich ein zweizeiliges Raster mit meist 8 quadratischen Schnellzugriff-Schaltflächen (Videos 1, 8, 10, 17, 19, 27, 33, 36).
    *   *Obere Reihe:* `Smart Scan` (Intelligenter Scan), `PDF Tools` (PDF-Werkzeuge), `Import Images` / `Gallery Import` (Bilder importieren), `Import Files` (Dateien importieren).
    *   *Untere Reihe:* `ID Cards` (Ausweise), `Extract Text` / `Excel (OCR)` (Text extrahieren), `Solver AI` / `Solver` (KI-Löser für Rechenaufgaben), `All` / `See All` (Alle Werkzeuge).
3.  **Inhaltsbereich / Dokumentenliste (Verlauf):**
    *   Überschrieben mit `Recents` oder `Recent Docs` (Zuletzt verwendet) inklusive einer Schaltfläche `View All >` auf der rechten Seite (Videos 1, 8, 10, 17, 19, 23, 27, 33, 36).
    *   *Empty State (Leere Liste):* Ist noch kein Dokument vorhanden, zeigt die App ein graues Hintergrundbild mit fliegenden Dokumenten-Symbolen und der Handlungsaufforderung „Tippen Sie auf [Kamera-Button], um das Scannen zu starten“ (Videos 12, 14, 22, 28, 32, 35).
    *   *Gefüllter Zustand:* Eine chronologische, vertikal scrollbare Liste der gescannten Dokumente. Jeder Eintrag enthält ein quadratisches Thumbnail (Vorschaubild), den Dateinamen (z. B. automatisch generiert als `CamScanner_06-28-2025 10:10`), das Erstellungsdatum, die Uhrzeit, die Dateigröße, die Seitenanzahl und Schnellzugriff-Knöpfe (`Share`, `To Word`, `View`/`More`).
    *   *Banner-Einblendungen:* Temporäre Banner wie „Import documents from other apps“ mit Dropbox-Logo (Video 1, 27) oder Werbebanner in Gratis-Versionen (Video 21, 29).
4.  **Fußbereich:**
    *   Ein schmaler Sicherheitshinweis: „CamScanner keeps your files secured“ mit grünem Vorhängeschloss-Symbol (Video 27).
    *   Die oben beschriebene Menüleiste mit dem zentral platzierten, schwebenden Kamera-Auslöser-Button.

---

## Kernabläufe

### 1. Standard-Scan & PDF-Erstellung (Einzel-Scan)
Dieser Ablauf beschreibt den direkten Weg von der Startseite bis zur geteilten PDF-Datei in einer modernen Android-Umgebung.
*   **Schritt 1 (Tipp 1):** Tippen auf das grüne Kamera-Icon auf der Startseite (Kamerasucher öffnet sich; Modus `Scan`/`Single` ist standardmäßig aktiv). *Quellen: Video 10 [00:42], Video 17 [00:20], Video 19 [00:19].*
*   **Schritt 2 (Tipp 2):** Dokument im Sucher ausrichten und den runden Auslöser-Knopf (`Snap`) antippen. *Quellen: Video 17 [00:29], Video 19 [00:28].*
*   **Schritt 3 (Tipp 3):** Automatisch erzeugten Kantenrahmen prüfen (die App legt ein blau-grünes Rahmengitter mit 8 runden Greifpunkten an) und zur Bestätigung auf den grünen Pfeil-Button `Next` (Weiter) unten rechts tippen. *Quellen: Video 10 [01:12], Video 19 [00:30], Video 22 [02:17].*
*   **Schritt 4 (Tipp 4):** Filter aus der unteren Leiste auswählen ( standardmäßig wird der optimierende Filter `Magic Color` angewendet) und auf das grüne Häkchen-Symbol (Speichern) unten rechts tippen. *Quellen: Video 17 [00:39 / 00:54], Video 19 [00:38 / 00:54].*
*   **Schritt 5 (Tipp 5):** In der Dokumentansicht oben auf den automatisch generierten Namen tippen, im Pop-up-Dialog `Title` einen Wunschnamen eingeben und mit `OK` bestätigen. *Quellen: Video 17 [00:42], Video 19 [00:42].*
*   **Schritt 6 (Tipp 6):** In der Dokumentenansicht unten auf `Share` (Teilen) tippen. *Quellen: Video 10 [01:37], Video 17 [01:05].*
*   **Schritt 7 (Tipp 7):** Im Freigabemenü die Option `Share as PDF` wählen. *Quellen: Video 10 [01:38], Video 32 [05:43].*
*   **Schritt 8 (Tipp 8):** In der PDF-Vorschau oben rechts auf den grünen Button `Share` klicken und die Ziel-App des Betriebssystems (z. B. WhatsApp oder Gmail) wählen. *Quellen: Video 5 [04:01], Video 10 [01:42], Video 27 [08:04].*
*   **Gesamtzahl der Tipps:** ca. 8 Tipps (ohne Tastatureingabe).

### 2. Mehrseiten-Scan (Stapel-Scan / Batch-Scan)
Dieser Ablauf beschreibt das systematische Erfassen eines mehrseitigen Dokuments.
*   **Schritt 1 (Tipp 1):** Tippen auf den schwebenden grünen Kamera-Knopf auf der Startseite. *Quelle: Video 27 [05:18].*
*   **Schritt 2 (Tipp 2):** In der Leiste über dem Auslöser vom Modus `Single` auf den Modus `Batch` wechseln. *Quelle: Video 27 [05:21].*
*   **Schritt 3 (Tipp 3 bis 12):** Jede einzelne Seite nacheinander ausrichten und den Auslöser betätigen (die Vorschau-Zahl unten rechts erhöht sich kontinuierlich, z. B. bis „10“). *Quelle: Video 27 [05:24–07:16].*
*   **Schritt 4 (Tipp 13):** Auf das Vorschaubild/Zähler-Symbol unten rechts (`Complete`/Fertigstellen) tippen, um den Batch-Erfassungsprozess zu beenden. *Quelle: Video 27 [07:21].*
*   **Schritt 5 (Tipp 14):** In der Grid-Vorschau aller erfassten Seiten oben auf den automatisch generierten Titel tippen, neuen Namen eingeben und mit `OK` bestätigen (Tipp 15). *Quelle: Video 27 [07:41–07:48].*
*   **Schritt 6 (Tipp 16):** In der Fußzeile auf `Share` tippen, im Pop-up `Share as PDF` wählen (Tipp 17) und in der PDF-Vorschau mit `Share` (Tipp 18) an das System übergeben. *Quelle: Video 27 [07:54–08:04].*
*   **Gesamtzahl der Tipps:** ca. 18 Tipps bei einem 10-seitigen Dokument.

### 3. Alternative Abläufe (Genius Scan & Apple Notes)
*   **Genius Scan (Video 14):** Extrem schlanker Prozess mit **nur 2 manuellen Tipps** bis zur fertigen PDF-Ansicht. 1. Tipp auf den orangefarbenen Plus-Button auf der Startseite [00:10]. Die Kanten werden vollautomatisch erkannt, und die App löst selbsttätig aus [00:29]. 2. Tipp auf den Haken-Button `Done` unten rechts [00:54].
*   **Apple Notizen (Video 32):** Systemintegrierter Ablauf mit **4 Tipps**. 1. Langen Druck auf das Notizen-Icon ausführen [05:46]. 2. Im Kontextmenü `Dokument scannen` wählen [05:49]. Die Kamera löst bei korrekter Ausrichtung automatisch aus. 3. Unten rechts auf `Speichern` tippen [06:04].

---

## Weitere Bildschirme

### Ausweis-Scan (ID Cards)
Der Modus ist speziell auf die Erfassung von Personalausweisen, Führerscheinen und Reisepässen ausgelegt (Videos 1, 9, 21, 22, 27).
*   **Benutzerführung:** Nach Auswahl von `ID Cards` öffnet sich ein Kamera-Layout mit einer schematischen Hilfslinie (`A4 paper example`) und einem Beispielbild eines Ausweises (Video 27 [03:04]).
*   **Funktion:** Die Vorder- und Rückseite des Ausweises werden nacheinander abfotografiert. Die App fügt beide Aufnahmen automatisch auf einer einzigen DIN-A4-Seite im Maßstab 1:1 druckfertig zusammen (Video 9 [01:14], Video 27 [03:10]).
*   **Spezial-Modi:** `ID Photo Maker` zum Erstellen standardisierter Passfotos (z. B. U.S. Passport) (Video 9 [01:00]).

### Dokument-Ansicht & Bearbeitungs-Editor
*   **Layout:** Das geöffnete Dokument wird als Seite oder in einer Kachelübersicht dargestellt. Am oberen Rand lässt sich komfortabel per Reiter zwischen der Bildansicht (`Image`) und der erkannten Textansicht (`Word`/`Text`) umschalten (Videos 8 [01:30], 9 [02:47], 32 [04:19]).
*   **Untere Werkzeugleiste:** Enthält Aktionen wie `Add` (Seite hinzufügen), `Edit`/`Re-crop` (Zuschneiden), `Share` (Teilen), `To Word` (In Word umwandeln), `Sign` (Unterschreiben) und `More` (Videos 8, 10, 17, 32).
*   **OCR-Texterkennung & Editor:** 
    *   *Ablauf:* Nach Klick auf `Extract Text`/`Text Recognition` läuft der Erkennungsprozess. Das Ergebnis wird in einer editierbaren Texteditor-Ansicht präsentiert (Video 33 [01:09]).
    *   *Korrekturhilfen:* Ungewöhnliche oder falsch geschriebene Wörter werden im Editor rot unterstrichen (Video 33 [01:20]). Im zweigeteilten Korrektur-Bildschirm (`Proofread`) ist oben das Originaldokument mit der markierten Zeile sichtbar, während unten im Textfeld direkt editiert werden kann (Video 15 [02:24]).
    *   *Export:* Gefundener Text kann kopiert, übersetzt oder direkt als `.txt` oder `.docx` exportiert werden (Video 12 [03:08], Video 33 [01:40], Video 35 [03:33]).
*   **Unterschrift (Signature):** 
    *   Über die Funktion `CS Sign` -> `Add Signature` lässt sich eine Unterschrift per Kamera einscannen oder aus dem Fotoalbum importieren (Video 8 [01:21], Video 32 [03:56]).
*   **Zusätzliche Bearbeitungswerkzeuge:**
    *   *Anonymisierung (`Smudge`):* Ermöglicht das gezielte Schwärzen oder Verwischen sensibler Textbereiche mit einstellbarer Pinselgröße vor dem Export (Video 32 [03:46]).
    *   *Radierer (`Cleanup` bei Adobe Scan):* Ermöglicht das Wegradieren von Schmutzflecken oder Knicken. Der gelöschte Bereich wird automatisch mit der Umgebungsfarbe aufgefüllt (Video 37 [00:51]).
    *   *KI-Assistent (`Ask AI`):* Ermöglicht das Stellen freier Fragen zum Dokumenteninhalt sowie die automatische Generierung von Zusammenfassungen (Video 8 [03:35], Video 16 [01:08], Video 17 [00:58], Video 19 [00:55]).

### Ordner & Sortierung
*   **Verzeichnisse:** Im Reiter `Files` werden alle Dokumente und Ordner verwaltet (Video 8 [02:50], Video 28 [04:21]). Über den Button `New Folder` lassen sich neue Ordner anlegen.
*   **Seitensortierung:** Innerhalb eines geöffneten Dokuments lässt sich die Seitenreihenfolge in einer Listenansicht flexibel per Drag-and-Drop verändern, indem man ein Symbol mit drei horizontalen Linien greift und verschiebt (Video 30 [01:41]).
*   **Stapelverarbeitung (Massen-Modus):** Auf der Startseite können über ein Stift-Symbol mehrere Dokumente markiert werden. Die untere Menüleiste wechselt dann zu Aktionen wie Löschen, Dokumente zusammenführen (`Merge`), E-Mail, Upload und Tag-Zuweisung (Video 26 [05:13–05:15]).

---

## Einstieg und Bezahlseite

### Onboarding-Einstieg
Beim ersten Start der Anwendung werden 4 Informationsseiten durchlaufen, die Kernfunktionen wie bequemes Scannen, PDF-Tools, Ausweisscans und Bildqualität anpreisen (Videos 2 [00:28], 5 [00:44], 9 [00:02], 22 [00:44], 32 [02:49]).
*   **Überspringen-Option:** Die Registrierungs- und Loginaufforderung kann über einen unscheinbaren Textlink `Use Now` (Jetzt nutzen) komplett übersprungen werden, um direkt auf die werbefinanzierte Startseite zu gelangen (Videos 5 [01:17], 9 [00:22], 22 [01:07], 32 [02:56]).

### Zeitpunkt der Paywall-Einblendung
Die Bezahlseite wird extrem früh und wiederholt eingeblendet:
1.  Direkt im Onboarding nach der vierten Informationsseite (Videos 2 [00:38], 5 [00:50], 9 [00:18], 22 [00:51]).
2.  Als Pop-up auf der Startseite unmittelbar nach dem Erteilen der Systemberechtigungen (Video 22 [01:14]).
3.  Kontextsensitiv beim Aufruf geschützter Premium-Funktionen wie OCR-Export, PDF-Signatur, unbegrenzter Ordnererstellung oder beim Versuch, das Wasserzeichen beim Exportieren zu entfernen (Videos 8 [01:09], 18 [03:10], 22 [03:25], 27 [03:42 / 07:55]).

### Stufen, Preise und Währungen
Die Preisgestaltung variiert je nach Video und Plattform stark:
*   **Indien (Video 2, Nachahmer-App „Cam Scan“, 2025):** ₹ 99.00 pro Woche.
*   **Australien (Video 5):** A$ 97.99 pro Jahr.
*   **Großbritannien (Video 22, 2020):** £ 45.00 pro Jahr (nach 3 Tagen Testzeit) oder monatlich £ 4.49 (wöchentliche Abrechnung nach der Testphase beträgt £ 3.99 pro Woche im Kleingedruckten).
*   **USA/Standard (Videos 6, 8, 9, 15, 18):**
    *   3 Tage kostenlose Probezeit, danach $ 49.99 bis $ 56.00 pro Jahr.
    *   Monats-Abo: $ 4.99 bis $ 5.99 pro Monat.
    *   *Abo-Falle:* Kleingedruckter Text in Video 18 [00:16] und Video 22 [01:14] zeigt, dass nach der Testphase eine wöchentliche Abrechnung von $ 3.99 / £ 3.99 erfolgt, wenn nicht rechtzeitig gekündigt wird.
*   **Adobe Scan Premium (Video 15):** $ 9.99 pro Monat oder $ 69.99 pro Jahr.

### Gratis-Grenzen
*   **Speicherplatz:** 200 MB kostenloser Cloud-Speicher (Video 8 [03:31]) bzw. 1 GB in der Basisversion im Vergleich zu 10 GB bei Premium (Video 6 [03:19]).
*   **Ordneranzahl:** Maximal 9 Ordner in der Gratis-Version (Video 6 [03:19]). Older-Light-Versionen begrenzen das Archiv auf maximal 50 Dokumente mit je höchstens 10 Seiten (Video 26 [00:30]).
*   **Papierkorb:** Gelöschte Dokumente verbleiben gratis nur 7 Tage (Premium: 30 Tage) im Papierkorb (Video 6 [03:19]).
*   **OCR-Limit:** Nur 4 bis 5 Gratis-Credits für Texterkennungen (Video 6 [03:19], Video 22 [00:51]).

### Wasserzeichen
*   In der kostenlosen Version wird beim Export von PDF-Dateien oder langen Bildern automatisch ein nicht entfernbares Wasserzeichen (`Scanned with CamScanner` / `created with CamScanner` / `Mit CamScanner gescannt`) am unteren Rand jeder Seite eingefügt (Videos 2, 5, 6, 8, 18, 21, 22, 27, 28).
*   **Widerspruch JPEG-Export:** Video 8 [02:38] besagt explizit, dass der Export im JPEG-Format (`Share JPG`) im Gegensatz zum PDF-Format *kein* Wasserzeichen enthält. Dem widerspricht der Hinweistext im älteren Video 21 [01:17], welcher warnt, dass „alle Ausgabeversionen“ (also auch JPG) das Wasserzeichen enthalten. Da Video 8 (2024) neuer ist als Video 21 (2020), gilt die wasserzeichenfreie JPG-Export-Regelung als neuere App-Fassung.

---

## Stärken und Beschwerden laut Videos

### Stärken
*   **Hervorragende Bildoptimierung:** Der Kontrastfilter (insb. `Magic Color` / `Aufbereiten`) liefert extrem scharfe, flachgerechnete und kontrastreiche Textdokumente, selbst bei schlechten Lichtverhältnissen, Falten oder unruhigem Untergrund (Videos 5, 18, 19, 27).
*   **Präzise Kantenjustierung mit Lupe:** Beim manuellen Verschieben der 8 Eck- und Kantenpunkte wird eine Lupen-Vorschau (`Magnified View`) über dem Finger eingeblendet. Dadurch wird das Ziel nicht durch die eigene Kuppe verdeckt (Videos 5, 9, 12, 22, 26, 30).
*   **Anmeldungsfreie Nutzung:** Die App lässt sich über den `Use Now`-Button ohne Registrierungszwang direkt nach der Installation lokal nutzen (Videos 5, 9, 22, 32).
*   **Schnelle Spezial-Scans:** Vorlagen für zweiseitige Ausweis-Kopien auf einer DIN-A4-Seite (Video 27 [03:04]) sowie automatische Finger- und Buchseitenkrümmungs-Korrekturen (Video 16 [01:23]).
*   **OCR-Korrekturmodus:** Split-Screen-Ansichten (`Proofread`) erleichtern den Abgleich zwischen erkanntem Text und Originalbild (Video 15 [02:24]).

### Beschwerden & Schwächen
*   **Aggressives Paywall-Spamming:** Vollflächige, störende Werbung und extrem aufdringliche Upgrade-Aufforderungen direkt beim App-Start behindern den Workflow (Videos 9, 18, 22, 27).
*   **Intransparente Abo-Konditionen:** Versteckte, teure wöchentliche Abrechnungen ($ 3.99/Woche) nach Ablauf der 3-tägigen Testphase (Videos 18, 22).
*   **Schwerwiegender Datenverlust bei Verbindungsabbruch:** Da die App mehrseitige Dokumente im Batch-Modus standardmäßig nicht im Hintergrund lokal sichert, berichtete eine Testerin in Video 25 [01:24] vom vollständigen Verlust eines 45-seitigen Scans aufgrund einer instabilen Internetverbindung.
*   **Verlust von Formatierungen bei OCR:** Die standardmäßige Texterkennung verwirft Tabellenstrukturen, Fettungen und Zentrierungen und gibt nur unformatierten, linksbündigen Fließtext aus (Video 35 [02:40]).
*   **Offline-Schwäche:** Die OCR-Schrifterkennung benötigt zwingend eine aktive Internetverbindung und bricht offline mit einer Fehlermeldung ab (Video 32 [04:23]).
*   **Wackelempfindlichkeit:** Bei minimaler Bewegung des Smartphones während des Auslösens wird das Bild sofort unscharf, was ein mühsames Verwerfen und Wiederholen erfordert (Video 18 [02:20]).

---

## Empfehlungen für unsere App

1.  **Garantierte Offline-Datensicherheit (Auto-Save):** Jede fotografierte Seite muss sofort lokal auf dem Gerät (im Cache oder einer lokalen Datenbank) zwischengespeichert werden. Ein Datenverlust durch abgebrochene Internetverbindungen (wie in Video 25 beschrieben) muss technisch ausgeschlossen sein.
2.  **Lupen-Projektion bei manueller Kantenkorrektur:** Zur Kantenanpassung ist ein 8-Punkt-Vektorgitter (4 Ecken, 4 Kantenmitten) zu implementieren. Beim Verschieben eines Punktes muss sich eine kreisrunde Lupe leicht versetzt über dem Finger öffnen, um die exakte Platzierung zu ermöglichen.
3.  **Hürdenfreier Gast-Modus:** Die lokale Kernfunktion des Scannens und Speicherns muss ohne vorherige Registrierung, Anmeldung oder Cloud-Zwang sofort nach dem App-Download zur Verfügung stehen.
4.  **Ehrliche Preisstruktur ohne Abo-Fallen:** Keine irreführenden wöchentlichen Abrechnungen oder versteckten Kosten nach kurzen Testzeiträumen. Es empfiehlt sich ein transparentes Modell (z. B. Einmalkauf oder klar deklariertes Jahres-Abonnement).
5.  **Wasserzeichenfreie PDF-Exporte im Standard:** Für eine hohe Akzeptanz im geschäftlichen und behördlichen Umfeld (z. B. Einreichen von Rechnungen bei Versicherungen) müssen alle PDF-Exporte auch in der Gratis-Stufe frei von Eigenwerbung sein.
6.  **Schwärzungs-Werkzeug (Anonymisierung):** Integration eines nativen Pinsels (`Smudge`/Schwärzen), mit dem sensible, private Daten (z. B. Steuernummern oder Gehaltsdaten auf Dokumenten der Hausakte) vor dem Teilen unkenntlich gemacht werden können.
7.  **Zweispaltige OCR-Korrektur (Split-Screen):** Bei der Texterkennung sollte eine zweigeteilte Ansicht realisiert werden (oben das Originalbild mit Zeilenfokus, unten das editierbare Textfeld inklusive eingeblendeter Tastatur), um Tippfehler fehlerfrei korrigieren zu können.
8.  **Automatisches Auslösen bei Dokumentenruhe:** Analog zu SwiftScan (Video 16) sollte die Kamera automatisch auslösen, sobald das Dokument vollständig im Fokus liegt und das Gyroskop des Smartphones absolute Ruhe signalisiert, um Verwacklungen zu reduzieren.
9.  **Integration von Cloud-Schnittstellen im Share-Sheet:** Direkte Übergabe der PDF-Dateien an das systemeigene Teilen-Menü (z. B. „In Dateien sichern“ auf iOS), um dem Nutzer die freie Speicherwahl (lokal oder eigene iCloud/Google Drive) zu überlassen.

---

## Lücken

Die analysierten Videos weisen folgende Informationslücken auf, da die entsprechenden Funktionen in keinem der Rundgänge aktiv vorgeführt oder im Detail erklärt werden:

*   **Lokale Texterkennung (Offline-OCR):** Obwohl in Video 35 eine Auswahlmöglichkeit für „Local fast recognition“ (Lokale schnelle Erkennung) im Menü sichtbar ist, wird dieser Ablauf in keinem Video demonstriert. Es bleibt unklar, wie hoch die Erkennungsrate im Vergleich zur internetabhängigen Cloud-OCR ausfällt und ob diese vollständig offline arbeitet.
*   **Cloud-Synchronisation im Live-Betrieb:** Es wird zwar oft die Registrierung und der Status des Cloud-Speichers erwähnt, jedoch zeigt kein Video den tatsächlichen, automatischen Synchronisationsprozess einer geänderten Datei zwischen zwei Geräten (z. B. Smartphone und Web-Dashboard) in Echtzeit.
*   **Komplexe Ordnerhierarchien:** Die Erstellung eines Ordners wird kurz gezeigt, jedoch fehlt jegliche Demonstration von verschachtelten Unterordnern, dem Verschieben ganzer Ordnerstrukturen oder komplexen Filter- und Suchabfragen innerhalb großer Verzeichnisbäume.
*   **Dokumentensignatur in Aktion:** Die Menüpunkte `Sign` / `CS Sign` / `PDF Signature` sind auf zahlreichen Bildschirmen präsent. Kein Video führt jedoch den vollständigen, praktischen Vorgang des Platzierens, Skalierens und Abspeicherns einer eingelesenen Unterschrift auf einem Dokument live vor.
*   **Batch-Zuschnitt im Editor:** Es wird zwar das Scannen mehrerer Seiten hintereinander (Stapelverarbeitung) gezeigt, aber kein Video demonstriert, wie der manuelle Kanten-Zuschnitt für alle 10 Seiten im Editor nacheinander in einem flüssigen Arbeitsgang durchgeführt wird.

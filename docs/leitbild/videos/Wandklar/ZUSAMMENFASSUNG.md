# Leitbild aus Videos: Wandklar

Grundlage: 16 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:20 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

This master document synthesizes the analytical findings of the 16 video evaluations for the "Wandklar" mold app project.

---

## Kurzurteil (3 Sätze)
Die analysierten Videos zeigen eine technologische Entwicklung von simplen, formularbasierten Kontakt-Apps hin zu interaktiven Anwendungen, die entweder auf Live-Videoanrufe mit Gutachtern oder auf die Bluetooth-Kopplung präziser Raumklimasensoren setzen. Während herkömmliche Schnelltests und Laboranalysen langwierige physikalische Wartezeiten und manuelle Dokumentationen erfordern, ermöglichen moderne Softwarelösungen die Echtzeit-Visualisierung thermodynamischer Risiken direkt im Kamerabild. Für das Leitbild der App „Wandklar“ bedeutet dies, dass eine erfolgreiche Anwendung automatisierte physikalische Risikoberechnungen (wie die Wand-Oberflächenfeuchte) mit einer einfachen Benutzeroberfläche und optionalen Experten-Schnittstellen kombinieren sollte.

---

## Menüleiste

Die folgende Tabelle führt die in den Videos gezeigten Menüstrukturen auf. 

*Widerspruch & Abwägung:* **Video 5** (Fassung von 2013) zeigt eine Menüleiste mit den Reitern „PROBLEM INFO“ und „ADD“ im oberen Bereich sowie eine Aktionsleiste unten. Die neueren Fassungen von Mold Busters (**Video 1, 2 und 3**, 2022/2023) verzichten vollständig auf diese Struktur und nutzen stattdessen ein reduziertes Burger-Menü („MENU“). Gemäß den Vorgaben gilt die neuere Fassung; die Menüstruktur aus Video 5 ist somit veraltet.

| Position | Name original | Deutsch | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **Oben links** (Hauptansicht) | `MENU` (bzw. Burger-Symbol) | Menü | Öffnet die Anwendungsauswahl bzw. Navigation | Video 1 (00:21), Video 2 (00:20), Video 6 (00:55), Video 7 (00:51) |
| **Oben rechts** (Standardansicht) | Ordner-Symbol / `MENU` | Ordner / Menü | Bericht- und Galerie-Dokumente bzw. Menüoptionen | Video 3 (00:17), Video 7 (00:51) |
| **Oben** (Standardansicht, Testo) | `List` / `Graphic` / `Table` | Liste / Verlauf / Tabelle | Umschalten der Messwertdarstellung | Video 6 (00:51), Video 7 (00:51) |
| **Unten** (Schimmelindikation, Testo) | Zahnrad-Icon / Kamera-Icon / Ordner-Icon | Einstellungen / Foto / Galerie | Emissionsgrad-Optionen, Live-Fotoaufnahme, gespeicherte Bilder | Video 6 (00:58), Video 7 (00:58) |
| **Vertikal Links** (Home Assistant) | Symbole: Map, Energy, Logbook, History, Calendar, Media, Settings | Karte, Energie, Logbuch, Verlauf, Kalender, Medien, Einstellungen | Systemübergreifendes Smart-Home-Navigationsmenü | Video 15 (04:58) |

---

## Startseite (von oben nach unten)

Je nach App-Typ und Reifegrad der gezeigten Software lassen sich drei Startseiten-Layouts rekonstruieren:

### 1. Einstieg zur virtuellen Inspektion (Neuere Version; Video 1, 2, 3)
*   **Logo-Bereich:** Mittiges orange-weißes Firmenlogo „MOLD BUSTERS“.
*   **Aktionskarte „GO TO MEETING“:**
    *   Überschrift mit Emoji: `👋 GO TO MEETING` („Zum Meeting gehen“).
    *   **Eingabefeld 1:** `YOUR PHONE*` („Ihre Telefonnummer*“) mit Platzhalter „Enter your phone number“.
    *   **Eingabefeld 2:** `YOUR NAME*` („Ihr Name*“) mit Platzhalter „Enter your display name“.
    *   **Primärer Button:** Orangefarbener Knopf `Go To Meeting ➔` („Zum Meeting gehen“).
*   **Trennlinie:** `OR` („ODER“).
*   **Sekundärer Button:** Orange umrandeter Knopf `Book Inspection` („Inspektion buchen“).

### 2. Sensor-Standardansicht (Testo Smart Probes; Video 6, 7)
*   **Kopfzeile:** Burger-Menü-Button (links), Anwendungstitel „Basic View“ / „Standardansicht“ (Mitte), gelbes Testo-Icon oder Ordner-Icon (rechts).
*   **Geräte-Statusleiste (Blau hinterlegt):** Anzeige der aktiv gekoppelten externen Bluetooth-Fühler (z. B. `testo 605i`, `testo 805i`).
*   **Reiter-Navigation:** `Liste` | `Verlauf` | `Tabelle`.
*   **Messwert-Kacheln (Weiß auf grauem Grund):** Vertikale Auflistung der aktuellen Live-Werte:
    *   Raumtemperatur (z. B. `19,8 °C`)
    *   Relative Luftfeuchtigkeit (z. B. `54,1 %rF`)
    *   Taupunkttemperatur (z. B. `10,3 °C td`)
    *   Oberflächentemperatur (z. B. `14,1 °C surf`)

### 3. Veraltete Kontakt-Startseite (Ältere Version; Video 5)
*   **Hintergrund:** Durchgehend Orange.
*   **Schriftzug:** „MOLD INSPECTION by MOLD BUSTERS“.
*   **Zentraler Button:** Grauer Aktionsknopf „GET A FREE QUOTE NOW!“ (*Jetzt ein kostenloses Angebot anfordern!*).

---

## Kernabläufe

### Ablauf 1: Buchung eines virtuellen Vor-Ort-Termins (Video 1, 3)
1.  Tippen auf den Button `Book Inspection` auf der Startseite (1 Tipp).
2.  Auswahl des Monats und eines freien Kalendertages in der Kalenderansicht `Select a Day` (1 Tipp).
3.  Prüfung der Zeitzone und Auswahl eines verfügbaren Zeitfensters unter `Select a Time` (1 Tipp).
4.  Bestätigung der Buchungsdaten über den Button `Confirm` (1 Tipp).
*   **Gesamtzahl der Tipps:** 4 Tipps.

### Ablauf 2: Durchführung der Live-Video-Inspektion (Video 1, 2, 3)
1.  Eingabe von Name und Telefonnummer in der „Go To Meeting“-Maske (2 Tastatureingaben / Tipps).
2.  Tippen auf `Go To Meeting ➔` (1 Tipp).
3.  Bestätigung der iOS-Systemanfrage für den Mikrofonzugriff via `OK` (1 Tipp).
4.  Warten im virtuellen Warteraum, bis der Host die Konferenz startet (0 Tipps).
5.  Ausrichtung der Smartphone-Rückkamera auf die betroffenen Wandstellen im Live-Call mit dem Experten (0 Tipps).
6.  Beenden des Gesprächs über den roten Auflege-Knopf (1 Tipp).
*   **Gesamtzahl der Tipps:** ca. 5 Tipps.

### Ablauf 3: Schimmelrisiko-Analyse mit Bluetooth-Sensoren (Video 6, 7)
1.  Einschalten der physischen Messgeräte (Luftfeuchte- und Infrarot-Sonde) per Hardware-Knopf (0 App-Tipps).
2.  Starten der App (automatische Bluetooth-Kopplung im Hintergrund, 0 Tipps).
3.  Öffnen des Burger-Menüs oben links und Auswahl der Anwendung `Schimmelindikation` / `Mold Indication` (2 Tipps).
4.  Tippen auf das Zahnrad-Symbol (Optionen) unten links (1 Tipp).
5.  Auswahl von `Emissionsgrad einstellen` und Bestätigung des Baustoff-Presets (z. B. Gipskarton / Drywall = 0,95) via `OK` (2 Tipps).
6.  Ausrichten des Infrarot-Messflecks auf die Wand; Betrachtung der farblichen Risiko-Ampel im Live-Kamerabild (0 Tipps).
7.  Tippen auf das Kamera-Symbol zur Aufnahme des Auswertungsfotos mit eingebrannten Messdaten (1 Tipp).
8.  Tippen auf den Export-Button und Auswahl von `In Meiner Galerie speichern` im System-Share-Sheet (2 Tipps).
*   **Gesamtzahl der Tipps:** ca. 8 Tipps.

### Ablauf 4: Einrichtung des virtuellen Schimmelindikators (Video 15)
1.  Navigieren über `Einstellungen` -> `Geräte & Dienste` -> Reiter `Helfer` (3 Tipps).
2.  Blauen Button `+ HELFER ERSTELLEN` anklicken (1 Tipp).
3.  Option `Schimmelindikator` aus der Liste der virtuellen Sensoren auswählen (1 Tipp).
4.  Namen eingeben und den mathematisch gerundeten Kalibrierungsfaktor (z. B. `1.3`) im Eingabefeld hinterlegen (2 Tipps + Tastatureingabe).
5.  Verknüpfung der Sensor-Entitäten für Innentemperatur, Innen-Luftfeuchtigkeit und Außentemperatur über Dropdown-Menüs definieren (3 Tipps).
6.  Auf `Anlegen` klicken und mit `Fertig` bestätigen (2 Tipps).
*   **Gesamtzahl der Tipps:** ca. 12 Tipps.

---

## Weitere Bildschirme

### 1. Der digitale Inspektionsbericht (Videos 1, 2, 3, 9)
*   **Virtueller Bewertungsbericht (Mold Busters):**
    *   **Kopfleiste:** Aktionsknöpfe für `Request an Estimate` (Kostenvoranschlag anfordern), `Download` und `Print`.
    *   **Metadaten:** Name des Gutachters (z. B. „Eli Cohen, CMRC“), Ersteller und Prüfer („Reviewed by Stefan Velovic“), inklusive Erstellungsdatum.
    *   **Inhaltsverzeichnis:** „TABLE OF CONTENTS“.
    *   **Diagnoseergebnisse:** Strukturiert nach Raumzone (z. B. „LOCATION: Basement Area“) und allgemeinen Beobachtungen („GENERAL OBSERVATIONS“).
    *   **Fotografischer Nachweis:** Bildmaterial der Schadensstellen („PHOTOGRAPHIC EVIDENCE“) mit manuellen Markierungen.
*   **Laborbericht (IVARIO, Video 9):**
    *   **Identifikation:** Titel „SCHIMMELPILZANALYSE RAUMLUFT“ mit eindeutiger Auftragsnummer (z. B. „OH-389864-LDPWY“).
    *   **Visuelle Risikoskala:** Dreifarbiger Balken (Grün – Gelb – Rot). Ein roter Smiley mit traurigem Gesicht markiert eine hohe Belastung.
    *   **Einzelauswertung:** Detaillierte Textabschnitte zur biologischen Einschätzung direkt unter der Grafik.

### 2. Das E-Book / Handbuch (Video 3)
*   **Titel:** „Residential Mold Removal Guidelines“ (2nd Edition 2023).
*   **Inhalt:** Ein Ratgeber zur Schimmelpilzbeseitigung im Wohnbereich, der dem Nutzer als digitale PDF-Datei zur Verfügung gestellt wird.

### 3. Das analoge Auswertungsprotokoll (Video 8)
*   **Tabelle:** Gedrucktes Formular „Ihr Auswertungsprotokoll“ mit Spalten für Raumbezeichnung, Kolonie-Auszählung (nach 3 und 10 Tagen) sowie der finalen Kolonieanzahl.
*   **Haus-Grafik:** Eine schematische Haus-Schnittzeichnung, in der Sprechblasen die Belastungsklassen der einzelnen Räume visualisieren (z. B. „Büro: Niedrige Belastung“, „Wohnzimmer: Hohe Belastung“).

### 4. Schimmelindikations-Livebild (Video 6, 7)
*   **Echtzeit-Anzeige:** Übertragung des realen Kamerabilds mit farbigen Zonen (Rot für starkes Schimmelrisiko in Ecken, Gelb für mäßiges Risiko an trockeneren Wänden).
*   **Eingebettetes Foto-Protokoll:** Das exportierte Foto enthält unten links und rechts fest eingebrannte Messdaten-Overlays (Datum/Uhrzeit, Wandtemperatur, Umgebungstemperatur, relative Luftfeuchtigkeit und Taupunkt).

### 5. Verlaufschart (Video 15)
*   **Liniendiagramm:** Zeigt den berechneten Schimmelindikator-Wert in Prozent über den zeitlichen Verlauf eines Tages an, um die Effektivität von Lüftungsmaßnahmen zu überwachen.

---

## Einstieg und Bezahlseite

*   **Wann:** Ein klassischer In-App-Bezahlschritt oder ein direktes Abo-Modell wird in keinem der Videos gezeigt. Die Apps selbst (Mold Busters, Testo, Home Assistant) sind beim Download im App-Store kostenfrei („Free“).
*   **Gratis-Grenze:** Die Erstberatung, die App-Nutzung und die virtuelle Erstinspektion per Video-Call sind explizit als „Free Virtual Inspection“ bzw. „completely free“ deklariert (Video 1, 2, 3, 5). Kosten fallen erst bei physischen Folgeleistungen wie einer Schimmelsanierung an, für die ein Kostenvoranschlag („Estimate“) erstellt wird.
*   **Hardware- und Produktpreise (laut Video-Einblendungen):**
    *   *Messerfassung:* Infrarot-Thermometer kosten je nach Modell ca. 16,99 € (Video 15) bis ≈ 20,00 € (Video 13).
    *   *Raumklima:* Ein Thermo-Hygrometer zur Messung der Raumluft liegt bei ca. 10,00–15,00 € (Video 13).
    *   *Sanierungsgeräte:* Kompressor-Luftentfeuchter werden mit Preisen von > 100,00 € beziffert (Video 13).
*   **Konto/Anmeldung:** Für den schnellen Einstieg zum Video-Call ist keine Registrierung mit Passwort nötig; die Eingabe von Name und Telefonnummer genügt (Video 1, 2). Ein optionaler Link „Register for an Account“ existiert lediglich auf der Terminbestätigungsseite (Video 3).

---

## Stärken und Beschwerden laut Videos

### Stärken
*   **Direkter Experten-Draht:** Die Vermittlung zu echten, zertifizierten Gutachtern per Live-Videoschaltung senkt die Hemmschwelle und liefert schnelle, vertrauenswürdige Ergebnisse (Video 1, 3).
*   **Einfache Sensor-Kopplung:** Die automatische Erkennung und Verbindung von Bluetooth-Klimasensoren spart Konfigurationsaufwand (Video 6, 7).
*   **Intuitive Risikovisualisierung:** Farbcodierte Ampelsysteme im Live-Kamerabild (Rot/Gelb/Grün) übersetzen physikalische Daten für Laien (Video 6, 7, 9).
*   **Gerichts- und nachweissichere Fotos:** Das Einbrennen aller relevanten thermodynamischen Messdaten direkt in das JPG-Dokumentationsfoto schafft klare Belege für Vermieter oder Versicherungen (Video 6, 7).
*   **Präzise thermodynamische Berechnung:** Die Berücksichtigung der Wandtemperatur im Verhältnis zur Raumluft deckt das reale Risiko an der kältesten Stelle (Außenwand) auf (Video 13, 15, 16).

### Beschwerden / Hürden
*   **Fehlende Automatisierung im Alt-System:** Die alte App-Version bot keinerlei Sensor- oder Bildanalyse, sondern war lediglich ein digitales Kontaktformular (Video 5).
*   **Hoher manueller Rechenaufwand:** Bei Do-it-yourself-Integrationen (wie Home Assistant) müssen Nutzer physikalische Kalibrierungsfaktoren über mathematische Formeln mühsam selbst errechnen und runden (Video 15).
*   **Hardware-Abhängigkeit:** Für verlässliche Werte an der Wandoberfläche ist zwingend ein externes Infrarot-Thermometer erforderlich, da reine Raum-Hygrometer die Wandsituation nicht erfassen (Video 13, 15).
*   **Analoge Medienbrüche und Wartezeiten:** Physische Schnelltests zwingen den Nutzer zu 10 Tagen Wartezeit und erfordern das händische Auszählen und Protokollieren von Pilzkolonien auf Papier (Video 8).

---

## Empfehlungen für unsere App

1.  **Dynamische Risikoschwellen statt statischer Limits:** Die App darf keine starre 60%-Luftfeuchtigkeitsgrenze vorgeben. Analog zu den thermodynamischen Tabellen (aus Video 16) muss die Warnschwelle dynamisch anhand der Außentemperatur und des Gebäudetyps (z. B. ungedämmter Altbau vs. Neubau) berechnet werden.
2.  **Vollautomatisierter Kalibrierungs-Algorithmus:** Um die Hürde der manuellen Faktor-Berechnung (aus Video 15) zu eliminieren, muss die App die Formel `(Innentemperatur - Außentemperatur) / (Wandtemperatur - Außentemperatur)` unsichtbar im Hintergrund lösen, sobald der Nutzer diese drei Werte eingibt.
3.  **Bebilderter Sensor-Platzierungs-Assistent:** Um fehlerhafte Messungen (aus Video 16) zu vermeiden, sollte die App eine grafische Checkliste für die optimale Platzierung von Raumklimasensoren bieten (nicht über Heizkörpern, nicht an Außenwänden, nicht in Nischen).
4.  **In-Bild-Datenstempel für Fotobeweise:** Bei der Aufnahme von Schimmelstellen über die App-Kamera sollten wichtige Parameter wie Datum, Uhrzeit, lokale Luftfeuchtigkeit und Oberflächentemperatur als unlöschbares Overlay in das Foto integriert werden (bewährtes Muster aus Video 6 und 7).
5.  **Interaktiver Haus-Grundriss als Dashboard:** Die Auswertung der verschiedenen Räume sollte in einem grafischen Wohnungs-Grundriss zusammengefasst werden, der die Belastungsstufen farblich visualisiert (adaptiert aus der Infografik in Video 8).
6.  **Gezielte Abfrage von Versteck-Zonen und Gerüchen:** Im Onboarding-Fragebogen müssen problematische Zonen (z. B. hinter Fußleisten, Kleiderschränken) und Geruchswahrnehmungen („muffig/faulig“) verknüpft abgefragt werden, um verdeckten Schimmel oder Unterbodenfeuchtigkeit frühzeitig einzugrenzen (aus Video 10 und 14).
7.  **Gamification durch Visualisierung der täglichen Wassermengen:** Zur Motivationssteigerung beim Stoßlüften sollte die App die täglich im Haushalt verdampfende Wassermenge (ca. 10–15 Liter laut Video 16) bildlich in Form von „Wasserbecken“ oder „Gießkannen“ darstellen.
8.  **Zweistufige Ergebnisaufbereitung:** Die Diagnoseansicht sollte ein intuitives, stark vereinfachtes Ergebnis (z. B. Farbbalken mit Smiley aus Video 9) vorschalten und die detaillierte physikalische Einzelauswertung (fRsi-Wert, Taupunkt) erst im zweiten Schritt oder PDF-Export auflisten.
9.  **Integrierter Terminkalender mit Zeitzonen-Synchronisation:** Sobald die App-Analyse kritischen Schimmelbefall meldet (z. B. Flächen über 0,5 m² gemäß Video 13), sollte die App dem Nutzer eine direkte Buchungsschnittstelle zu zertifizierten Gutachtern inklusive Kalender-Export anbieten (aus Video 1, 3).

---

## Lücken

Keines der 16 untersuchten Videos zeigt die folgenden Aspekte, weshalb diese für unser App-Projekt eigenständig konzipiert werden müssen:
*   **Eine mobile, vollautomatische KI-Bilderkennung auf dem Smartphone:** Kein Video demonstriert eine App, die Schimmelpilzarten oder das Schimmelrisiko ausschließlich über ein normales Smartphone-Foto in Echtzeit (ohne Laboranalyse oder menschliche Experten-Zuschaltung) per lokaler KI klassifiziert. (Video 4 zeigt lediglich eine mikroskopbasierte Labor-Software auf dem Desktop; Video 6 und 7 nutzen Infrarotsensoren statt Bildanalyse).
*   **Nutzer-Account-Verwaltung:** Kein Video zeigt den Registrierungsprozess, die Profilverwaltung oder die Kontoeinstellungen innerhalb einer mobilen App.
*   **In-App-Paywall:** Es gibt keinerlei visuelle Darstellung von Bezahlvorgängen, Preisstufen für Premium-Features oder Abo-Modellen innerhalb der App-Oberflächen.
*   **Interaktive Do-it-yourself-Sanierungsanleitungen:** Kein Video zeigt eine App, die den Nutzer schrittweise interaktiv (z. B. per Chatbot oder Video-Anleitung) durch die physische Entfernung von Schimmel leitet.

# Baukasten-Kern · Video 1: Tutorial Bestellung und Bestelleingang in der Lexware Warenwirtschaft 2012

Link: https://www.youtube.com/watch?v=_cIkGgg3z2I · Zweck: Kern Lexware Warenwirtschaft (nicht Lexware Office): Bestellung anlegen und Wareneingang buchen · ausgewertet 2026-12-14 19:26 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 45729 ein / 8782 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die systematische Auswertung des YouTube-Videos zur Funktionsanalyse für das App-Projekt „Baukasten-Kern“.

---

## Steckbrief

*   **Länge:** 08:17
*   **Sprache:** Deutsch
*   **Art:** Tutorial / Software-Demonstration
*   **Sichtbares Datum oder App-Fassung:** Lexware premium (Warenwirtschaft) in der Version 2012 (00:00). Das fiktive Buchungsdatum in der gezeigten Datenbank ist der 21.05.2012 (01:17).
*   **Gerät:** Desktop-PC / Windows-Anwendung (00:00)
*   **Welche App(s) gezeigt werden:** Lexware premium (Warenwirtschaft) (nicht Lexware Office) (00:00).

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video:
1.  **00:00** – Die oberste Fenster-Titelleiste mit dem Text: `"Lexware premium - Sound and More - Supervisor - [Warenwirtschaft]"`
2.  **00:00** – Eine graue Menüleiste mit den Reitern `"Datei"`, `"Bearbeiten"`, `"Ansicht"`, `"Berichte"`, `"Verwaltung"`, `"Extras"`, `"Fenster"`, `Formatvorlagen` (unsicher, Text abgeschnitten), `"?"`.
3.  **00:00** – Die zentrale Benutzeroberfläche (Dashboard) mit acht großen, weiß-blauen quadratischen Schaltflächen (u. a. `"Angebot"`, `"Auftragsbestätigung"`, `"Bestellung"`).

---

## Befunde

### Menüleiste
*   **Zahl der Reiter:** 8 Hauptreiter in der Menüleiste (00:00).
*   **Namen und Reihenfolge (von links nach rechts):**
    1.  `"Datei"` (Datei)
    2.  `"Bearbeiten"` (Bearbeiten)
    3.  `"Ansicht"` (Ansicht)
    4.  `"Berichte"` (Berichte)
    5.  `"Verwaltung"` (Verwaltung)
    6.  `"Extras"` (Extras)
    7.  `"Fenster"` (Fenster)
    8.  `"?"` (Hilfe / Support)
*   **Zusätzliche Navigationszeile darunter (00:00):**
    `"Hauptnavigation [F12]"`, `"Startseite"`, `"Recherche"`, `"eCRM"`, `"Kundenmanager"`, `"Arbeitsseite"` (rechtsbündig), `"Service Center"` (rechtsbündig).

### Startseite von oben nach unten
1.  **Titelleiste (00:00):** Zeigt den Softwarenamen, den Firmennamen der Musterdatenbank („Sound and More“), den angemeldeten Benutzer („Supervisor“) und das aktive Modul („Warenwirtschaft“).
2.  **Menüleiste & Navigationszeile (00:00):** (Details siehe oben).
3.  **Zentraler Arbeitsbereich (00:00):**
    *   Überschrift links: `"Warenwirtschaft"`. Überschrift rechts: `"Info Center"`.
    *   Acht große, quadratische Buttons mit Symbolen, die den Belegfluss darstellen:
        *   Obere Reihe: `"Angebot"`, `"Auftragsbestätigung"`, `"Bestellung"`.
        *   Mittlere Reihe: `"Kunde"`, `"Lieferant"` (zentral als Bindeglied), `"Wareneingang"`.
        *   Untere Reihe: `"Rechnung"`, `"Lieferschein"`, `"Eingangsrechnung"`.
4.  **Untere Funktionsleiste (00:00):**
    Eine horizontale Reihe von Text-Links für Direktfunktionen: `"Artikel verwalten"`, `"Lohnleistungen"`, `"Projekte"`, `"Abo/Wartung"`, `"Mahnwesen starten"`, `"Zahlungsverkehr"`, `"Kataloge"`, `"Berichtsseite"`, `"Statistik"`, `"Stapelverarbeitung"`, `"Weitere Funktionen"`.
5.  **Statuszeile (00:00):**
    Ganz unten links befindet sich die Schaltfläche `"Probleme (0) & Hinweise (1)"`, ganz unten rechts die Schaltfläche `"Business Cockpit"`.

### Einstieg/Fragebogen Seite für Seite
*   **nicht im Video** (Das Video startet direkt auf der Arbeitsfläche einer bereits eingerichteten Datenbank).

### Hauptaufgabe Schritt für Schritt

Die Hauptaufgabe gliedert sich in zwei Teile: **Teil 1: Bestellung anlegen** und **Teil 2: Wareneingang buchen (inkl. Teillieferung)**.

#### Teil 1: Bestellung anlegen (Schritte 1–6)
*   **Schritt 1 (00:12):** Aufrufen des Bestell-Assistenten. Dies erfolgt entweder über den großen Button `"Bestellung"` auf dem Dashboard (00:13) oder über das obere Menü `"Extras"` -> `"Bestellwesen"` -> `"Bestellung"` (00:17).
    *   *Tipp 1:* Der Sprecher weist darauf hin, dass unter `"Bestellwesen"` auch `"Bestellanfragen"` an Lieferanten erstellt werden können (00:20).
*   **Schritt 2 (00:34):** Im Fenster `"Bestellung erzeugen Seite 1 von 2"` -> `"Auswahl"` wird der gewünschte Lieferant (hier: `"Musikgroßhandel Müller"`) aus der Liste markiert (00:37).
    *   *Tipp 2:* Über die Checkbox `"Artikel, deren Mindestbestand unterschritten ist"` (00:46) filtert das System automatisch nur die Lieferanten, bei denen dringender Bedarf besteht.
    *   *Tipp 3:* Über die Checkbox `"bereits bestellte Ware berücksichtigen"` (01:03) kann verhindert werden, dass Artikel, die bereits bestellt, aber noch nicht geliefert wurden, erneut vorgeschlagen werden.
    *   *Schritt-Abschluss:* Klick auf `"Weiter >"` (01:15).
*   **Schritt 3 (01:17):** Im Fenster `"Bestellung erzeugen Seite 2 von 2"` -> `"Bestellung"` werden die Artikeldaten erfasst.
    *   Der Artikel `"Carrie Underwood - Blown Away"` wird mit Bestand `0` und Mindestbestand `100` angezeigt (01:19).
    *   In der Spalte `"Bestellmenge"` wird manuell der Wert `500` eingetragen (01:29).
    *   In der Spalte `"Bestellen"` wird die Checkbox aktiviert (01:36).
    *   *Tipp 4:* Erst wenn die Checkbox `"Bestellen"` aktiv ist, wird die Schaltfläche `"Speichern"` unten rechts klickbar (nicht mehr ausgegraut) (01:40).
    *   *Schritt-Abschluss:* Klick auf `"Speichern"` (01:52).
*   **Schritt 4 (02:02):** Im Dialogfenster `"Bestellung Nr. 1: Musikgroßhandel Müller"` werden die Ausgabeoptionen festgelegt.
    *   Die Checkbox `"Soll der Auftrag ausgedruckt werden?"` ist standardmäßig aktiv (02:21).
    *   *Tipp 5:* Über die Schaltfläche `"Übergehen"` (02:26) kann die Belegausgabe komplett übersprungen werden.
    *   *Schritt-Abschluss:* Klick auf `"OK"` (02:30).
*   **Schritt 5 (02:35):** Im Fenster `"Einstellung: Wählen Sie das Zielgerät und die Formularvariante aus."` werden Druckoptionen definiert.
    *   Auswahl von `"Drucker"` (Adobe PDF) oder `"Export"` (Zielformate: PDF, MS Word, PDF-Datei, Datei) (02:39).
    *   Klick auf `"Vorschau"` (02:56) öffnet die Druckvorschau des Belegs `"Bestellung Nr. 1"` (03:02).
    *   *Tipp 6:* Ein Linksklick vergrößert das Dokument in der Vorschau (03:12).
    *   *Schritt-Abschluss:* Schließen der Vorschau über `"Seitenansicht beenden"` (03:32) und anschließender Klick auf `"Abbrechen"` im Einstellungsfenster (03:45), da kein physischer Druck notwendig ist.
*   **Schritt 6 (03:52):** Überprüfung der Bestellung im Einkaufsarchiv.
    *   Klick im oberen Menü auf `"Verwaltung"` -> `"Aufträge Einkauf"` (03:54).
    *   Im Auswahlfenster wird die Auftragsart `"Bestellung"` gefiltert (04:04) und mit `"OK"` bestätigt (04:10).
    *   Die Bestellung wird in der Zeilenliste angezeigt (04:17).
    *   *Tipp 7:* Über die rechte Seitenleiste `"Aktionsliste einkaufen"` (04:23) oder per Rechtsklick-Kontextmenü (04:39) stehen Direktoptionen wie `"Auftrag bearbeiten"`, `"duplizieren"`, `"löschen"` oder `"drucken"` zur Verfügung.

#### Teil 2: Wareneingang buchen (Schritte 7–11)
*   **Schritt 7 (05:01):** Buchen des Wareneingangs nach Lieferung.
    *   Klick im oberen Menü auf `"Extras"` -> `"Bestellwesen"` -> `"Bestelleingang"` (05:05).
*   **Schritt 8 (05:11):** Im Fenster `"Bestelleingang buchen - Seite 1 von 2"` -> `"Auswahl"` wird die offene Bestellung des Lieferanten ausgewählt (05:12).
    *   *Schritt-Abschluss:* Klick auf `"Weiter >"` (05:21).
*   **Schritt 9 (05:24):** Erfassung einer Teillieferung im Fenster `"Bestelleingang buchen - Seite 2 von 2"` -> `"Bestelleingang"`.
    *   Die ursprüngliche Bestellmenge beträgt `500` (05:27).
    *   In der Spalte `"Zugang"` wird der tatsächlich gelieferte Wert auf `400` abgeändert (05:48).
    *   *Tipp 8:* Durch die Reduzierung der Liefermenge deaktiviert das System automatisch die Checkbox `"Bestellung als erledigt kennzeichnen"` (05:52).
    *   *Schritt-Abschluss:* Klick auf `"Speichern"` (05:57). Der anschließende Druckbeleg `"Wareneingang Nr. 1"` wird über die Vorschau kontrolliert (06:21) und der Druckvorgang abgebrochen (06:38).
*   **Schritt 10 (06:40):** Einbuchen der Restlieferung.
    *   Erneuter Aufruf über `"Extras"` -> `"Bestellwesen"` -> `"Bestelleingang"` (06:42).
    *   Die Bestellung wird weiterhin als offen gelistet (06:48). Klick auf `"Weiter >"` (06:51).
    *   In der Spalte `"Zugang"` schlägt das System automatisch die verbliebene Restmenge von `100` vor (06:54).
    *   *Tipp 9:* Die Checkbox `"Bestellung als erledigt kennzeichnen"` ist nun wieder automatisch aktiv (07:01).
    *   *Schritt-Abschluss:* Klick auf `"Speichern"` (07:11) und Überspringen des Druckdialogs mittels `"Übergehen"` (07:14).
*   **Schritt 11 (07:21):** Endkontrolle im Lagerjournal.
    *   Unter `"Extras"` -> `"Bestellwesen"` -> `"Bestelleingang"` ist keine offene Bestellung mehr vorhanden (07:28).
    *   Klick auf den unteren Schnell-Link `"Artikel verwalten"` (07:35).
    *   Auswahl des Artikels (07:43) und Klick auf den unteren Reiter `"Lagerjournal"` (07:46).
    *   *Ergebnis:* Das Journal listet chronologisch die Bestellung über `500` Stück, den ersten Wareneingang über `400` Stück sowie den zweiten Wareneingang über `100` Stück mit dem neuen Gesamtbestand von `500` Stück auf (07:48).

*   **Zahl der Tipps:** Im Ablauf wurden **9 konkrete Tipps** bzw. Systemhinweise identifiziert.

### Ergebnis/Fortschritt/Verlauf
*   **Fortschrittskontrolle (07:46):**
    Das `"Lagerjournal"` dient als lückenloser Belegverlauf. Es dokumentiert tabellarisch:
    *   `"Datum/Uhrzeit"` (z. B. 21.05.2012 / 19:30)
    *   `"Vorgang"` (z. B. "Bestellung <BE>", "Wareneingang <WE1>")
    *   `"Beleg-Nr."` (z. B. "1")
    *   `"Menge"` (z. B. "400,000" / "100,000")
    *   `"Bestellt"` (Restliche offene Bestellmenge)
    *   `"Bestand"` (Tatsächlich physisch eingebuchter Lagerbestand)
    *   `"Bediener"` (Name des bearbeitenden Nutzers, hier: "Supervisor")

### Einstellungen/Profil
*   **nicht im Video**

### Bezahlseite (wann, Stufen, Preise, Testzeit, Gratis-Grenze)
*   **nicht im Video**

### Konto/Anmeldung
*   **nicht im Video** (Das Programm läuft als lokale Desktop-Installation; der Nutzer ist bereits als Administrator mit dem Namen `"Supervisor"` angemeldet, siehe Titelleiste bei 00:00).

### Stärken und Beschwerden
*   **Stärken:**
    *   **Automatisierte Teillieferungs-Logik (05:52):** Das System erkennt Abweichungen zwischen Soll- und Ist-Menge und steuert die Status-Checkbox („erledigt“) fehlerfrei an.
    *   **Lückenlose Rückverfolgbarkeit (07:46):** Das integrierte Lagerjournal schlüsselt jede Teilbuchung präzise nach Datum, Belegnummer und Benutzer auf.
    *   **Navigationredundanz (00:12):** Wichtige Funktionen sind sowohl visuell über Kacheln als auch strukturell über die Menüleiste erreichbar.
*   **Beschwerden/Schwächen (aus Nutzersicht):**
    *   **Überfrachteter Beleg-Ausgabeprozess (02:02, 02:35):** Nach jedem Speichervorgang wird der Nutzer durch mehrere, starre Popup-Fenster (Ausgabeart -> Druckereinstellung -> ggf. Vorschau) blockiert. Es gibt keine moderne One-Click-Hintergrundverarbeitung.
    *   **Störende Einblendungen (02:05):** Während der Bearbeitung ploppen ungefragt Informationsfenster (wie `"Lexware News"`) im Arbeitsbereich auf.
    *   **Veraltetes UI/UX-Design (00:00):** Die Oberfläche nutzt ein visuell unruhiges Design im Stil von Windows XP/7 mit extrem kleinen Tabellenschriften und unübersichtlichen Einstellungs-Häkchen.

---

## Was für unsere App wichtig ist

Beim Aufbau des eigenen, modernen **Baukasten-Kerns** sollten folgende UX-Muster und Erkenntnisse berücksichtigt werden:

1.  **Status-Automation bei Teillieferungen übernehmen:** Das Logik-Muster, bei dem ein „Erledigt“-Status automatisch entzogen wird, sobald eine Eingabemenge die Zielmenge unterschreitet (und bei Erreichen der Restmenge wieder aktiv wird), ist funktional genial. Dies sollte im Baukasten-Kern visuell ansprechend umgesetzt werden.
2.  **Asynchrone Belegverarbeitung statt Popup-Gewitter:** Der umständliche Druck- und Export-Workflow von Lexware (02:35) muss als negatives Muster dienen. In einer modernen App sollte die PDF-Generierung geräuschlos im Hintergrund laufen, während der Versand per Standard-E-Mail über ein unaufdringliches Sharing-Panel gelöst wird.
3.  **Journal/Verlauf als Pflichtkomponente:** Das Prinzip des „Lagerjournals“ (07:46) – eine chronologische, unveränderbare Historie, die jede Statusänderung eines Objektes (bestellt, teilgeliefert, abgeschlossen) protokolliert – ist für geschäftliche Kernanwendungen unverzichtbar und sollte standardmäßig in den Baukasten integriert werden.
4.  **Klare Fokussierung statt überladener Dashboards:** Die visuelle Reizüberflutung der Lexware-Startseite (00:00) mit redundanten Textlinks, Status-Hinweisen und Werbe-Popups muss vermieden werden. Ein modernes Dashboard sollte nur die primären Kernaktionen fokussieren.
5.  **Kontextmenüs mobil-optimiert übersetzen:** Die Schnellauswahlfunktionen via Rechtsklick (04:39) bzw. rechter Seitenleiste (04:23) müssen für eine moderne (Web- oder Mobile-)App in intuitive Swipe-Gesten oder Drei-Punkt-Kontextmenüs übersetzt werden.

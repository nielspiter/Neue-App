# Baukasten-Apotheke · Video 38: Herr Kay Klindwort spricht über die Vorteile mehrere IXOS KIM Adressen zu nutzen

Link: https://www.youtube.com/watch?v=H-5l6rrDORQ · Zweck: Nr. 2 IXOS: Anwender zu KIM-Nachrichten (sichere Post mit Praxen) · ausgewertet 2026-12-14 19:15 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 5769 ein / 4262 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Ablage: `docs/leitbild/videos/Baukasten-Apotheke/`

---

## Steckbrief
* **Länge:** 00:58 (00:58)
* **Sprache:** Deutsch
* **Art:** Werbe-Testimonial / Anwenderbericht
* **Sichtbares Datum oder App-Fassung:** Nicht im Video sichtbar (keine Versionsnummern oder Datumsangaben).
* **Gerät:** Kassenterminal mit Monitor und Spezialtastatur im Hintergrund (00:06). Die Benutzeroberfläche auf dem Bildschirm ist aufgrund der Entfernung und Unschärfe nicht ablesbar.
* **Welche App(s) gezeigt werden:** IXOS (Apotheken-Software von PHARMATECHNIK, rein schemenhaft im Hintergrund auf einem Monitor zu sehen, 00:06–00:50).

---

## Prüfung
Die ersten drei sichtbaren Dinge im Video zur Identifikation:
1. **00:01:** Drei blau-rosa animierte Kapseln fliegen von links ins Bild vor einem hellblau-rosa Hintergrund.
2. **00:05:** Das runde PHARMATECHNIK-Logo (ein weißes, geschwungenes „P“ auf blauem Kreis) mit dem weißen Schriftzug „PHARMATECHNIK“ darunter blendet sich ein.
3. **00:06:** Herr Kay Klindwort (Apotheker) steht in seiner Apotheke (Klindwort Apotheken Bad Schwartau) vor einem Beratungstresen mit einem PC-Monitor und einer bunten Kassentastatur.

---

## Befunde

### Menüleiste
* Nicht im Video (00:00–00:58). Im Hintergrund ist zwar ein Monitor mit der IXOS-Software zu sehen (00:06), die UI-Elemente wie Menüleisten, Reiter oder Zahlen sind jedoch unscharf und nicht lesbar.

### Startseite von oben nach unten
* Nicht im Video (00:00–00:58).

### Einstieg/Fragebogen Seite für Seite
* Nicht im Video (00:00–00:58).

### Hauptaufgabe Schritt für Schritt
Das Video zeigt keinen Klickpfad oder eine Live-Bedienung der Software, sondern beschreibt das logische Konzept der Nutzung mehrerer KIM-Adressen (KIM = „Kommunikation im Medizinwesen“; sichere Post mit Arztpraxen) im Apothekenalltag:

1. **Aufteilung der KIM-Adressen (00:13–00:27):** Die Apotheke nutzt mehrere KIM-Adressen, um Nachrichten und E-Rezepte direkt nach Arbeitsbereichen zu trennen:
   * Bereich „Offizin“ (Verkaufsraum / Publikumsbereich) (00:20)
   * Bereich „Pflegeheimversorgung“ (Belieferung von Heimen) (00:20)
   * Bereich „Rezeptur“ (Herstellung individueller Arzneimittel) (00:22)
   * Bereich „Sprechstundenbedarf“ (Versorgung von Arztpraxen, geplant für später, sofern verfügbar) (00:25)
2. **Automatischer Empfang im ERP (00:34–00:41):** E-Rezepte, die über diese Adressen eingehen, landen direkt im ERP-System (Warenwirtschaftssystem von IXOS) (00:39).
3. **Direkte Weiterverarbeitung (00:41–00:46):** Die Rezepte werden ohne „Medienbruch“ (00:44) (Übertragen aus externen Mailprogrammen) direkt im System weiterverarbeitet. Dadurch wird verhindert, dass Rezepte übersehen werden (00:42).

* **Zahl der Tipps:** 0 Tipps (da es sich um eine rein mündliche Erklärung ohne Software-Interaktion handelt).

### Ergebnis/Fortschritt/Verlauf
* Nicht im Video (00:00–00:58).

### Einstellungen/Profil
* Nicht im Video (00:00–00:58).

### Bezahlseite
* Nicht im Video (00:00–00:58). Es werden keine Preise, Testzeiten, Tarife oder Gratis-Grenzen genannt. Im Outro (00:52) wird lediglich dazu aufgerufen, die KIM-Adresse direkt in IXOS zu aktivieren: „JETZT KIM-ADRESSE DIREKT IN IXOS AKTIVIEREN!“ (Jetzt KIM-Adresse direkt in IXOS aktivieren!).

### Konto/Anmeldung
* Nicht im Video (00:00–00:58).

### Stärken und Beschwerden
* **Stärken (laut Sprecher):**
  * **Strukturierte Organisation (00:13):** Eingehende sichere Nachrichten können durch mehrere Adressen direkt den zuständigen Teams (Heimversorgung, Rezeptur, Offizin) zugewiesen werden.
  * **Prozesssicherheit (00:41):** Da alles direkt im ERP-System ankommt, kann kein E-Rezept mehr übersehen werden.
  * **Zeitersparnis (00:44):** Kein „Medienbruch“ (00:44) nötig; Daten müssen nicht manuell kopiert oder exportiert werden.
  * **Arbeitsfreude (00:49):** Der reibungslose Ablauf „macht wirklich Spaß“ (00:49).
* **Beschwerden:** Keine im Video genannt.

---

## Was für unsere App wichtig ist

Beim Nachbau oder der Konzeption der Kommunikations- und Nachrichtenverwaltung (z. B. KIM-Schnittstelle) einer Baukasten-Apotheke sollten folgende logische Muster berücksichtigt werden:

1. **Multi-Postfach-Logik für Teams:** Eine Apotheke arbeitet in spezialisierten Abteilungen (Rezeptur, Heim, Handverkauf). Die App sollte eingehende sichere Nachrichten oder E-Rezepte nicht in ein einziges Sammelpostfach werfen, sondern eine Zuordnung zu verschiedenen funktionalen Empfängeradressen (KIM-Adressen) ermöglichen.
2. **Direkte ERP-Integration (Kein Medienbruch):** Rezepte oder Anfragen aus der sicheren Kommunikation mit Praxen dürfen nicht in einem separaten „E-Mail-Modul“ gefangen sein. Sie müssen nahtlos in die aktive Auftrags- oder Rezeptverarbeitung übergehen.
3. **Sicherheit gegen Übersehen:** Das System muss visuell signalisieren (z. B. durch direkte Einbindung in die zentrale Arbeitsliste), wenn neue Rezepte über KIM eingegangen sind, um die pharmazeutische Lieferkette ohne Verzögerung zu starten.
4. **Zukunftssichere Kategorisierung:** Die Struktur sollte von Beginn an auf Kategorien wie „Sprechstundenbedarf“, „Heimversorgung“, „Rezeptur“ und „Offizin“ vorbereitet sein, um den typischen Workflow großer Apotheken abzubilden.

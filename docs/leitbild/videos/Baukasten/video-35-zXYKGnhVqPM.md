# Baukasten-Apotheke · Video 35: IXOS ist eGK ready!

Link: https://www.youtube.com/watch?v=zXYKGnhVqPM · Zweck: Nr. 2 IXOS: Gesundheitskarte einlesen für E-Rezept-Abruf · ausgewertet 2026-12-14 19:11 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 3696 ein / 3349 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Ablage: `docs/leitbild/videos/Baukasten-Apotheke/`

## Steckbrief

*   **Länge:** 00:34 (00:34)
*   **Sprache:** Deutsch (00:00)
*   **Art:** Werbe- und Informationsvideo (Teaser) (00:00)
*   **Sichtbares Datum oder App-Fassung:** Keine genaue App-Version sichtbar. Es wird der Starttermin "ab Juli" (00:09) (ohne Jahresangabe, unsicher: vermutlich 2023) genannt.
*   **Gerät:** Physisches Kartenterminal (00:19), im Hintergrund ist ein großer digitaler Rezepturschrank/Bildschirm zu sehen (00:00). Keine direkte App-Oberfläche auf einem Smartphone oder Tablet sichtbar.
*   **Welche App(s) gezeigt werden:** IXOS (wird nur mündlich genannt und das Logo von "PHARMATECHNIK" eingeblendet, die Software-Oberfläche selbst wird nicht gezeigt) (00:23).

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video:
1.  **00:00:** Alexander Arnold steht in einer Apotheken-Kulisse vor einem großen digitalen Bildschirm, der Medikamentenregale zeigt.
2.  **00:00:** Einblendung des Namens und Titels: `"ALEXANDER ARNOLD Teamleiter Produktmanagement Apotheke PHARMATECHNIK"` (Alexander Arnold, Teamleiter Produktmanagement Apotheke Pharmatechnik).
3.  **00:00:** Das Logo oben rechts auf dem Bildschirm: `"PHARMATECHNIK Das Beste für Ihre Apotheke"` (Pharmatechnik – Das Beste für Ihre Apotheke).

---

## Befunde

### Menüleiste
*   **nicht im Video** (Die Software-Benutzeroberfläche von IXOS wird im gesamten Video nicht eingeblendet).

### Startseite von oben nach unten
*   **nicht im Video** (Es wird keine Startseite der Software gezeigt).

### Einstieg/Fragebogen Seite für Seite
*   **nicht im Video**.

### Hauptaufgabe Schritt für Schritt mit Zahl der Tipps
Die Hauptaufgabe beschreibt den Abruf des E-Rezepts über die elektronische Gesundheitskarte (eGK) an der Kasse (00:18).

*   **Schritt 1 (00:19):** Das Kartenterminal steht am Point of Sale bereit.
*   **Schritt 2 (00:21):** Die elektronische Gesundheitskarte (eGK) des Kunden wird in das Terminal gesteckt.
*   **Schritt 3 (00:23):** Die Software IXOS ruft das E-Rezept im Hintergrund automatisch ab (keine manuelle Interaktion in der App gezeigt).
*   **Schritt 4 (00:26):** Der Apotheker händigt die entsprechenden Medikamente an den Kunden aus.

**Zahl der Tipps (geschätzt):** 1 physischer Tipp/Schritt (Stecken der Karte) (00:21). In der Software selbst sind im Video keine Klicks zu sehen.

### Ergebnis/Fortschritt/Verlauf
*   **nicht im Video** (Es wird lediglich mündlich erklärt, dass das Rezept abgerufen wird und die Medikamente abgegeben werden können; 00:25).

### Einstellungen/Profil
*   **nicht im Video**.

### Bezahlseite
*   **nicht im Video**.

### Konto/Anmeldung
*   **nicht im Video**.

### Stärken und Beschwerden
*   **Stärken (laut Sprecher):**
    *   Sehr einfacher, reduzierter Ablauf: `"Terminal. Karte. Stecken."` (00:19).
    *   Der restliche Prozess läuft vollautomatisch im Hintergrund ab: `"und den Rest macht IXOS."` (00:23).
*   **Beschwerden:** **nicht im Video**.

---

## Was für unsere App wichtig ist

*   **Physische Trigger nutzen (Muster):** Der gesamte Software-Prozess startet im Idealfall ohne manuelles Suchen im Menü. Das Einstecken einer Karte (oder alternativ das Scannen eines QR-Codes) sollte die App sofort in den richtigen Zustand (Rezept-Abruf) versetzen.
*   **Null-Klick-Szenario anstreben (Stärke):** Der Slogan „Den Rest macht IXOS“ zeigt, dass Nutzer eine automatische Hintergrundverarbeitung schätzen. Für unsere App bedeutet dies: Nach der Identifikation des Kunden sollten Daten direkt geladen werden, ohne dass der Nutzer erst auf „Laden“ oder „Bestätigen“ klicken muss.
*   **Einfache Hardware-Kopplung (Muster):** Wenn die eigene App mit externen Geräten (wie Scannern oder Lesegeräten) kommuniziert, muss diese Verbindung im Hintergrund absolut stabil und fehlerfrei laufen, um den gezeigten "Stecken-und-Fertig"-Ablauf zu gewährleisten.
*   **Klare Call-to-Action am Point of Sale:** Auch wenn die UI hier fehlt, verdeutlicht das Video, dass der Fokus am Tresen auf Schnelligkeit liegt. Komplexe Menüstrukturen müssen für den Standardprozess komplett ausgeblendet werden.

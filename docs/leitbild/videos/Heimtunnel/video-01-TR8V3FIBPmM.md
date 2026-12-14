# VPN · Video 1: WireGuard FritzBox VPN mit iOS

Link: https://www.youtube.com/watch?v=TR8V3FIBPmM · Zweck: deutsch, WireGuard iPhone · ausgewertet 2026-12-14 16:44 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 46544 ein / 2141 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die systematische Auswertung des Videos gemäß den vorgegebenen Prüf- und Dokumentationsregeln.

---

## Steckbrief
* **Länge:** 08:21 (8 Minuten, 21 Sekunden)
* **Sprache:** Deutsch
* **Art:** Einrichtungsanleitung / Tutorial (Rundgang)
* **Sichtbares Datum / App-Fassung:** FRITZ!OS: `07.39-97398 BETA` (02:02); WireGuard für iOS Version `1.0.15 (26)` (07:07).
* **Gerät:** PC / Web-Browser (Windows-VM) und Apple iPhone (iOS).
* **Gezeigte App(s):** FRITZ!Box Web-Oberfläche (FRITZ!OS), iOS WireGuard App, iOS Einstellungen, iOS Safari Browser.

---

## Prüfung
* **00:01** Moderation des Sprechers im Pac-Man-T-Shirt vor Studio-Hintergrund.
* **00:29** Grafischer Titel-Schirm: „WIREGUARD FAST, MODERN, SECURE VPN TUNNEL + FRITZ! & iOS“.
* **01:43** Anmeldeschirm der FRITZ!Box 7530 im Browser („Willkommen bei Ihrer FRITZ!Box 7530“).

---

## Befunde

### Menüleiste
* **04:08** In der WireGuard-iOS-App gibt es keine klassische untere Reiter-Leiste. Die Navigation beschränkt sich auf eine obere Kopfzeile mit drei Elementen:
  1. „Einstellungen“ („Settings“, links)
  2. „WireGuard“ (Titel, Mitte)
  3. „+“ (Hinzufügen, rechts)

### Startseite
* **04:08** Die Startseite der WireGuard-App ist von oben nach unten wie folgt aufgebaut:
  1. Top-Bar mit „Einstellungen“, Titel „WireGuard“ und „+“-Symbol.
  2. Leere Mitte mit dem zentralen Knopf „Tunnel hinzufügen“ („Add tunnel“).
  3. **04:43** Nach dem Anlegen erscheint die Liste der eingerichteten VPN-Tunnel (z. B. „MyVPN“) mit einem Ein/Aus-Kippschalter auf der rechten Seite.

### Einstieg / Fragebogen / Vorbedingungen
* **01:05–01:37** Es gibt keinen In-App-Fragebogen. Der Moderator nennt im Intro fünf Voraussetzungen:
  1. FRITZ!Box Router (01:06)
  2. FRITZ!OS Version ab 7.39 (Beta/Laborversion) (01:11)
  3. Apple iPhone (01:24)
  4. WireGuard App aus dem App Store (01:29)
  5. Konfiguriertes MyFRITZ!-Konto (01:36)

### Hauptaufgabe Schritt für Schritt mit Zahl der Tipps
**Einrichtung der WireGuard-VPN-Verbindung (FRITZ!Box & iPhone):**

* **Schritt 1 (01:48):** Browser aufrufen, FRITZ!Box-Passwort eingeben und auf „Anmelden“ klicken (ca. 2 Tipps/Klicks).
* **Schritt 2 (02:17):** Im FRITZ!Box-Menü links auf „Internet“ und dann auf „MyFRITZ!-Konto“ klicken, um grünen Status zu prüfen (2 Klicks).
* **Schritt 3 (02:28):** Links auf „Freigaben“ klicken und oben den Reiter „VPN (WireGuard)“ auswählen (03:10) (2 Klicks).
* **Schritt 4 (03:12):** Auf Schaltfläche „Verbindung hinzufügen“ klicken (1 Klick).
* **Schritt 5 (03:15):** Option „Vereinfachte Einrichtung“ wählen (1 Klick).
* **Schritt 6 (03:17):** Feld „Name der WireGuard-Verbindung“ anklicken, Name eintippen (z. B. „MyVPN“) und auf „Fertigstellen“ klicken (ca. 3 Tipps/Eingaben).
* **Schritt 7 (03:28):** Warten bis FRITZ!Box den QR-Code generiert und am Bildschirm anzeigt (0 Klicks).
* **Schritt 8 (04:08):** WireGuard App auf dem iPhone öffnen und oben rechts auf „+“ tippen (1 Tipp).
* **Schritt 9 (04:14):** Im Untermenü „Aus QR-Code erstellen“ auswählen (1 Tipp).
* **Schritt 10 (04:18):** iPhone-Kamera auf den PC-Bildschirm richten, QR-Code wird automatisch gescannt (0 Tipps).
* **Schritt 11 (04:20):** Pop-up „Bitte den gescannten Tunnel benennen“ -> Namen „MyVPN“ eingeben und auf „Speichern“ tippen (ca. 2 Tipps/Eingaben).
* **Schritt 12 (04:30):** System-Abfrage „„WireGuard“ möchte VPN-Konfigurationen hinzufügen“ mit „Erlauben“ bestätigen (1 Tipp).
* **Schritt 13 (04:37):** Bildschirm „iPhone-Code eingeben“ zur Authentifizierung durchlaufen (4 Ziffern-Tipps).

*Gesamtzahl der Interaktionen / Tipps:* ca. 18–19 Schritte/Klicks.

### Ergebnis / Fortschritt / Verlauf
* **05:02:** VPN-Aktivierung über den Kippschalter neben „MyVPN“ (1 Tipp).
* **05:04:** In der iOS-Statusleiste oben erscheint das „VPN“-Icon als Bestätigung.
* **05:09:** Funktionstest: Aufrufen einer lokalen IP-Adresse (`192.168.11.123` / Synology NAS Anmeldeseite „nas01“) im Safari-Browser bei ausgeschaltetem WLAN über Mobilfunk (LTE).
* **07:09:** Einblick in das Verbindungsprotokoll („Log“) über die Einstellungen der WireGuard-App.

### Einstellungen / Profil
* **07:07** In-App-Einstellungen der WireGuard-iOS-App (über „Einstellungen“ erreichbar):
  * **Über:** Anzeige von „WireGuard für iOS“ (Version `1.0.15 (26)`) und „WireGuard Go Backend“ (`2ef39d47`).
  * **Konfigurationen exportieren:** Button „Zip-Archiv exportieren“.
  * **Log:** Button „Log anzeigen“ (07:09, öffnet eine fortlaufende Text-Logdatei der Netzwerk-Handshakes).

### Bezahlseite
* Nicht im Video. (Sowohl FRITZ!OS als auch die WireGuard-App werden ohne Bezahlschranken oder Aboseiten gezeigt).

### Konto / Anmeldung
* **01:43:** Web-Login an der FRITZ!Box mittels „FRITZ!Box-Passwort“.
* **02:19:** „MyFRITZ!-Konto“ in der FRITZ!Box-Oberfläche hinterlegt (grüner Status erforderlich).
* In der WireGuard-App selbst ist keine Konto-Anmeldung erforderlich.

### Stärken und Beschwerden / Stolpersteine
* **Stärken:**
  * Sehr einfache Kopplung zwischen Router und Smartphone über QR-Code-Scan (03:45, 04:18).
  * Integrierte Diagnose-Möglichkeit durch detaillierte Log-Ansicht in der iOS-App (07:09).
* **Stolpersteine / Warnungen:**
  * **02:07:** Software-Voraussetzung FRITZ!OS 7.39 war zum Videozeitpunkt eine ununterstützte Beta/Labor-Version („nicht supported“).
  * **05:47:** Sicherheitsrisiko QR-Code: Wer im Besitz des QR-Codes ist, erhält vollen Zugriff auf das Heimnetzwerk („Jeder, der den QR-Code besitzt, hat Zugriff auf euer Netzwerk“). Der QR-Code muss sicher verwahrt werden.

---

## Was für unsere App wichtig ist
1. **QR-Code-Kopplung als Idealstandard:** Die Einrichtung einer komplexen Tunnel-Konfiguration durch einfaches Scannen eines QR-Codes minimiert Fehleingaben und beschleunigt das Onboarding drastisch.
2. **Klares Status-Feedback:** Der Wechsel des Schalters auf Grün zusammen mit der Einblendung des iOS-System-VPN-Symbols gibt dem Nutzer unmittelbare Rückmeldung über den geschützten Zustand.
3. **Fokussierter Minimalismus:** Wenn noch keine Verbindung existiert, zeigt die WireGuard-App eine leere Liste mit nur einem zentralen Handlungsaufruf („Tunnel hinzufügen“). Das verhindert Überforderung.
4. **Einsehbarer Verbindung-Log:** Die Integration einer „Log anzeigen“-Funktion bietet fortgeschrittenen Nutzern bei Verbindungsproblemen eine direkte Fehlersuche, ohne den Support kontaktieren zu müssen.
5. **Sicherheitshinweise bei Konfigurations-Exports:** Sensible Zugangsdaten/QR-Codes sollten in der eigenen App mit expliziten Warnhinweisen versehen werden, damit Nutzer diese nicht versehentlich Dritter zugänglich machen.

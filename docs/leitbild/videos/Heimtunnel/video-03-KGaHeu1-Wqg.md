# VPN · Video 3: FritzBox VPN in 10 Minuten einrichten (kostenlos mit WireGuard)

Link: https://www.youtube.com/watch?v=KGaHeu1-Wqg · Zweck: deutsch, WireGuard · ausgewertet 2026-12-14 16:45 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 57118 ein / 3627 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die detaillierte Auswertung des Videos gemäß den vorgegebenen Richtlinien.

---

## Steckbrief

* **Länge:** 10:17 Minuten
* **Sprache:** Deutsch
* **Art:** Anleitung / Tutorial (Einrichtung von WireGuard VPN über die FRITZ!Box-Weboberfläche sowie Einrichtung im Windows-Client und der iOS-App)
* **Sichtbares Datum / App-Fassung:** 
  * Windows-Systemuhr unten rechts: `04.12.2024` (00:00)
  * FRITZ!OS Version: `7.57` auf einer „FRITZ!Box 6660 Cable“ (02:43)
  * WireGuard iOS-App Version: `1.0.16` (im App Store angezeigt als „3y ago“) (09:03)
* **Gerät:** Windows 11 PC (Webbrowser Google Chrome, WireGuard Windows-Client), iPhone (iOS App Store, WireGuard iOS-App)
* **Welche App(s) gezeigt werden:** FRITZ!Box Web-Interface (FRITZ!OS), WireGuard (Windows-Client), WireGuard (iOS-App)

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video:
1. **00:00** – Titelgrafik des Kanals mit der Aufschrift „WIREGUARD – VPN MIT DER FRITZ!BOX EINRICHTEN“ und dem Logo „NOAXEN COMPUTER-UNTERSTÜTZUNG“.
2. **00:13** – Ein eingeblendetes YouTube-Statistik-Fenster mit der Überschrift „Wiedergabezeit von Abonnenten – Letzte 28 Tage“.
3. **00:30** – Ein geöffneter Google Chrome-Browser auf dem Windows 11 Desktop mit der Google-Suchmaske.

---

## Befunde

### Menüleiste & Navigationsstrukturen

* **FRITZ!Box Web-Interface (02:43):**
  Hauptmenü auf der linken Seite (11 Menüpunkte von oben nach unten):
  1. „Übersicht“ (*Übersicht*)
  2. „Internet“ (*Internet*)
  3. „Telefonie“ (*Telefonie*)
  4. „Heimnetz“ (*Heimnetz*)
  5. „WLAN“ (*WLAN*)
  6. „Smart Home“ (*Smart Home*)
  7. „DVB-C“ (*DVB-C*)
  8. „Diagnose“ (*Diagnose*)
  9. „System“ (*System*)
  10. „Assistenten“ (*Assistenten*)
  11. „Hilfe und Info“ (*Hilfe und Info*)

* **Untermenü „Freigaben“ (03:35):**
  Obere Reiterleiste (5 Reiter von links nach rechts):
  1. „Portfreigaben“ (*Portfreigaben*)
  2. „FRITZ!Box-Dienste“ (*FRITZ!Box-Dienste*)
  3. „DynDNS“ (*DynDNS*)
  4. „VPN (IPSec)“ (*VPN IPSec*)
  5. „VPN (WireGuard)“ (*VPN WireGuard*)

* **WireGuard Windows-Client (01:15, 07:44):**
  * Reiter oben links (2 Reiter): „Tunnel“ (*Tunnels*), „Protokoll“ (*Log*).
  * Unterer Bereich: Schaltflächen „Tunnel hinzufügen“ (*Add Tunnel*) und Ausklapppfeil.

* **WireGuard iOS-App (09:15):**
  * Kopfzeile: Links „Settings“ (*Einstellungen*), Mitte „WireGuard“, Rechts „+“-Symbol (Tunnel hinzufügen).
  * Hauptbereich: Liste der angelegten Tunnel mit Ein-/Ausschalter (z. B. Eintrag „Zuhause“).

---

### Startseite & Erstansicht

* **FRITZ!Box Übersicht (02:43):**
  * Kopfzeile mit Modellbezeichnung „FRITZ!Box 6660 Cable“.
  * Drei Hauptkacheln: „Internet“ (*Empfangen/Senden Rate*), „FRITZ!Box 6660 Cable“ (*Aktueller Energieverbrauch*), „Heimnetz“ (*Aktive Geräte*).
  * Darunter: Abschnitte „Verbindungen und Anschlüsse“ sowie „Komfortfunktionen“.

* **WireGuard Windows-Client Erstansicht (01:15):**
  * Leere linke Spalte für Tunnelliste.
  * Rechter Bereich mit der zentralen Schaltfläche „Importiere Tunnel aus Datei“ (*Import tunnel from file*).

* **WireGuard iOS-App Erstansicht (09:15):**
  * Dunkles Design (Dark Mode).
  * Eintrag für einen bereits vorhandenen Tunnel („Zuhause“) mit einem inaktiven Schalter.

---

### Einstieg / Fragebogen / Konto & Anmeldung

* **Konto / Registrierung:** Nicht im Video (kein Account bei Drittanbietern erforderlich).
* **Router-Anmeldung (02:34):**
  * Eingabemaske der FRITZ!Box mit den Feldern „Benutzername“ (Vorausgefüllt: `fritz`) und „Kennwort“.
  * Schaltfläche „Anmelden“.

---

### Einrichtungsschritte & Zahl der Tipps/Klicks (Kernaufgabe)

#### 1. WireGuard-Software auf Windows PC herunterladen und installieren (00:30–01:15)
* **Schritt 1 (00:30):** Browser öffnen und in die Suchmaske `wireguard` eingeben (ca. 2 Klicks + Tippen).
* **Schritt 2 (00:36):** In den Suchergebnissen den Link `WireGuard: fast, modern, secure VPN tunnel` (wireguard.com) anklicken (1 Klick).
* **Schritt 3 (00:44):** Auf der Website im oberen Menü auf den Reiter „Installation“ (*Installation*) klicken (1 Klick).
* **Schritt 4 (00:47):** Unter der Kategorie „Windows“ auf die Schaltfläche „Download Windows Installer“ (*Windows-Installer herunterladen*) klicken (1 Klick).
* **Schritt 5 (01:07):** Heruntergeladene Datei `wireguard-installer.exe` ausführen und die Windows-Administratorabfrage mit „Ja“ bestätigen (1 Klick).
* *Gesamtzahl der Klicks:* ca. 6 Klicks.

#### 2. WireGuard-Verbindung in der FRITZ!Box anlegen (01:23–07:29)
* **Schritt 1 (01:31):** Im Browser in der Adresszeile `fritz.box` (oder IP `192.168.178.1`) eingeben und bestätigen (1 Klick + Tippen).
* **Schritt 2 (02:34):** FRITZ!Box-Passwort eingeben und auf „Anmelden“ klicken (2 Klicks + Tippen).
* **Schritt 3 (03:30):** Im linken Menü auf „Internet“ klicken (1 Klick).
* **Schritt 4 (03:34):** Im Untermenü auf „Freigaben“ klicken (1 Klick).
* **Schritt 5 (03:38):** Den Reiter „VPN (WireGuard)“ auswählen (1 Klick).
* **Schritt 6 (03:55):** Auf die Schaltfläche „WireGuard®-Verbindung hinzufügen“ klicken (1 Klick).
* **Schritt 7 (03:58):** Option „Einzelgerät verbinden“ auswählen und auf „Weiter“ klicken (2 Klicks).
* **Schritt 8 (04:58):** Einen Namen für die Verbindung eingeben (z. B. `VPN-YouTube`) und auf „Fertigstellen“ klicken (2 Klicks + Tippen).
* **Schritt 9 (05:02–05:55):** Zweite-Faktor-Bestätigung durchführen: Entweder am physischen Festnetztelefon den Code (z. B. `*18322`) wählen oder eine Taste an der FRITZ!Box drücken (kein PC-Klick, physische Aktion).
* **Schritt 10 (06:00):** Nach erfolgreicher Bestätigung im Pop-up „Ausführung bestätigt“ auf „OK“ klicken (1 Klick).
* **Schritt 11 (06:05):** Im angezeigten Dialog unter „Desktop oder Laptop“ auf „Einstellungen herunterladen“ klicken (1 Klick).
* **Schritt 12 (06:40):** Den Download-Sicherheitshinweis im Browser bestätigen („Behalten“) (1 Klick).
* **Schritt 13 (06:55):** Den Einrichtungsdialog in der FRITZ!Box mit „Beenden“ schließen (1 Klick).
* **Schritt 14 (07:09):** Den Hinweis „Zugangsdaten gesichert?“ mit „Schließen“ bestätigen (1 Klick).
* *Gesamtzahl der Klicks/Aktionen:* ca. 15 Klicks/Aktionen.

#### 3. Import & Verbindung im Windows-Client (07:33–08:44)
* **Schritt 1 (07:35):** WireGuard-Anwendung auf dem PC öffnen (1 Klick).
* **Schritt 2 (07:38):** Auf „Importiere Tunnel aus Datei“ klicken (1 Klick).
* **Schritt 3 (07:42):** Die heruntergeladene Datei `wg_config.conf` auswählen und auf „Öffnen“ klicken (2 Klicks).
* **Schritt 4 (07:51):** Auf die Schaltfläche „Aktivieren“ klicken (1 Klick).
* *Gesamtzahl der Klicks:* ca. 5 Klicks.

#### 4. Einrichtung auf dem Smartphone via QR-Code (09:03–09:48)
* **Schritt 1 (09:03):** WireGuard-App im Apple App Store aufrufen und öffnen (1–2 Taps).
* **Schritt 2 (09:20):** In der App oben rechts auf das „+“-Symbol tippen (1 Tap).
* **Schritt 3 (09:23):** Im Menü die Option „Create from QR code“ (*Erstelle aus QR-Code*) auswählen (1 Tap).
* **Schritt 4 (09:36):** Die Systemabfrage für den Kamerazugriff mit „Allow“ (*Erlauben*) bestätigen (1 Tap).
* **Schritt 5 (09:39):** Die Kamera auf den auf dem PC-Bildschirm angezeigten QR-Code richten (kein Tap).
* **Schritt 6 (09:42):** Im Feld „Please name the scanned tunnel“ (*Bitte benennen Sie den gescannten Tunnel*) einen Namen eingeben (z. B. `VPN-Test`) und auf „Save“ (*Speichern*) tippen (1 Tap + Tippen).
* *Gesamtzahl der Taps:* ca. 5–6 Taps.

---

### Ergebnis / Fortschritt / Verlauf

* Nach dem Klick auf „Aktivieren“ im Windows-Client wechselt der Status von „Inaktiv“ auf „Aktiviert“ (08:11).
* Die Detailansicht zeigt die zugewiesene IP-Adresse (z. B. `192.168.178.202/24`), den DNS-Server, den öffentlichen Schlüssel sowie gesendete und empfangene Datenmengen (08:11).

---

### Einstellungen / Profil

* Einstellungen innerhalb des WireGuard-Clients betreffen das Bearbeiten von Tunnel-Konfigurationen über die Schaltfläche „Bearbeiten“ (*Edit*) (08:11).

---

### Bezahlseite / Preise

* **Preise:** Nicht im Video. Die gezeigten Funktionen und Programme sind 100 % kostenlos / gratis (00:09, 09:49).

---

### Stolpersteine im Video

1. **FRITZ!Box nicht über Name erreichbar (01:46–02:30):** Wenn `fritz.box` im Browser nicht lädt, muss über die Windows-Eingabeaufforderung (`cmd` -> `ipconfig`) die IP-Adresse des Standardgateways (z. B. `192.168.178.1`) ermittelt und direkt im Browser aufgerufen werden.
2. **Zweiter Faktor / Sicherheitsbestätigung (05:02–05:45):** Das Anlegen einer VPN-Verbindung bricht ab, wenn der Nutzer die physische Bestätigung per Telefoncode (`*18...`) oder per Tastendruck direkt am Router nicht durchführt.
3. **Browser-Warnung bei `.conf`-Datei (06:40):** Der Browser blockiert den Download der Konfigurationsdatei zunächst als potenzielles Risiko; der Nutzer muss manuell auf „Behalten“ klicken.
4. **Einmaligkeit der Zugangsdaten (06:56–07:25):** Der QR-Code und die `.conf`-Datei werden aus Sicherheitsgründen in der FRITZ!Box **nur ein einziges Mal** beim Erstellen angezeigt. Wird das Fenster geschlossen, kann die Konfiguration nicht erneut heruntergeladen werden (Verbindung muss gelöscht und neu angelegt werden).
5. **Remote-Desktop-Trennungsgefahr (08:11–08:35):** Wird der VPN-Tunnel aktiviert, während man sich bereits im selben Heimnetzwerk befindet oder per RDP (Remote Desktop) auf einer virtuellen Maschine arbeitet, kann sich die Verbindung kurzzeitig trennen oder das Bildschirm-Layout verändern.

---

### Stärken und Beschwerden

* **Stärken:** 
  * Vollständig kostenlose Lösung ohne Drittanbieter-Abo (00:09).
  * Sehr unkomplizierte Smartphone-Einrichtung über das Scannen eines QR-Codes (06:18, 09:39).
  * Hohe Sicherheit durch integrierte Zwei-Faktor-Bestätigung der FRITZ!Box (05:02).
* **Beschwerden / Schwächen:**
  * Keine Möglichkeit, Schlüssel/QR-Codes später erneut aus der FRITZ!Box-Oberfläche zu exportieren (07:04).

---

## Was für unsere App wichtig ist

1. **Einmaliger Schlüssel-Export / Klare Warnung:** Bei der Generierung von Konfigurationsdateien oder QR-Codes sollte dem Nutzer explizit mitgeteilt werden, dass Zugangsdaten aus Sicherheitsgründen nach dem Verlassen des Bildschirms nicht erneut angezeigt werden.
2. **Nahtlose QR-Code-Kopplung:** Der Erstellungsprozess am Desktop/Web-Interface mit direkt eingeblendetem QR-Code für den mobilen Import (iOS/Android) bietet die beste Benutzererfahrung.
3. **Hilfe bei Erreichbarkeitsproblemen (Fallback-IP):** Die Integration einer kurzen Hilfestellung/Erkennung für Fälle, in denen Hostnamen (wie `fritz.box`) nicht aufgelöst werden können (Verweis auf IP-Adressen wie `192.168.178.1`).
4. **Klare Visualisierung des Tunnel-Status:** Der Verbindungsstatus muss auf der Startseite unmissverständlich mit Schalter (Toggle) sowie Details (IP-Adresse, Datenübertragungsrate) dargestellt werden.
5. **Absicherung sensitiver Aktionen:** Wichtige Konfigurationsänderungen (z. B. Tunnel-Erstellung) sollten durch Sicherheitsabfragen oder Multi-Faktor-Authentifizierung abgesichert sein.

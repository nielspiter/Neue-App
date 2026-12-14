# Bildschirm-Katalog aus Videos: Heimtunnel

Grundlage: 53 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:34 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Bildschirm-Katalog: VPN- und Heimtunnel-Anwendungen (iOS, Desktop & FRITZ!Box)

Dieser Bildschirm-Katalog dokumentiert die Benutzeroberflächen, Navigationsstrukturen und Benutzerwege von VPN- und Heimtunnel-Anwendungen. Die Auswertung basiert streng auf den vorliegenden maschinellen Videoanalysen (Stand 2017 bis 2026). Neuere Anwendungsversionen und Betriebssystem-Schnittstellen (z. B. iOS 15/16/17 und FRITZ!OS ab Version 7.39/7.57) haben Vorrang vor älteren Darstellungen.

---

## Übersicht

| Nr. | Bildschirm-Name | Zweck in einem Satz | Erreichbar über | Belege (Video-Nr. & Zeitmarke) |
|---|---|---|---|---|
| **B1** | FRITZ!Box - Weboberfläche (Übersicht) | Zentrale Status- und Übersichtsseite des Heim-Routers. | Browser-Aufruf (`fritz.box`) & Passwort-Login | V1 (01:43), V3 (02:43), V4 (00:34), V5 (00:15), V8 (01:17), V10 (00:41) |
| **B2** | FRITZ!Box - Internet > Freigaben > VPN | Übersicht und Tabelle aller eingerichteten IPSec- und WireGuard-Verbindungen. | Navigation über linkes Menü (Internet > Freigaben) | V1 (03:10), V3 (03:35), V4 (01:27), V5 (00:21), V6 (01:22), V7 (00:44), V8 (02:40), V10 (02:27) |
| **B3** | FRITZ!Box - VPN-Verbindung hinzufügen | Geführter Dialog zur Generierung neuer Profile inkl. QR-Code-Anzeige und Bestätigung. | Klick auf „Verbindung hinzufügen“ in B2 | V1 (03:12–03:28), V3 (03:55–07:09), V4 (01:44–02:57), V5 (01:24–02:37), V6 (01:25–02:00), V7 (01:05–03:19), V8 (03:03–04:21), V9 (01:46–02:32), V10 (02:27–03:04) |
| **B4** | iOS - System-Einstellungen (Startseite) | Systemeinstellungen des iPhones mit Schnellzugriff auf das installierte VPN-Profil. | Öffnen der iOS-System-App „Einstellungen“ | V2 (00:48), V8 (04:36), V9 (03:14), V11 (01:36) |
| **B5** | iOS - VPN-Konfiguration manuell hinzufügen | System-Eingabemaske für manuelle IPSec/IKEv2-Verbindungen zur FRITZ!Box. | Einstellungen > Allgemein > VPN > „VPN hinzufügen...“ | V2 (00:55–02:18), V8 (05:20–07:39), V9 (03:20–03:50), V10 (03:34–04:15), V11 (01:42–02:01), V59 (00:22–01:03) |
| **B6** | WireGuard App (iOS) - Startseite | Steuerung der aktiven WireGuard-Tunnel zur FRITZ!Box über eine einfache Liste. | Starten der WireGuard-App auf dem iPhone | V1 (04:08), V3 (09:15), V4 (03:09), V6 (02:10) |
| **B7** | WireGuard App (iOS) - Tunnel-Details & On-Demand | Konfiguration von On-Demand-Aktivierungsregeln für Mobilfunk und vertrauenswürdige WLANs. | Tippen auf einen Tunneleintrag in B6 und Klick auf „Bearbeiten“ | V1 (07:07), V6 (03:18–04:20) |
| **B8** | NordVPN App (iOS) - Onboarding & Datenschutz | Willkommens- und Datenschutzbildschirm vor dem ersten System-Login. | Erster App-Start nach der Installation | V17 (01:38), V19 (01:24), V21 (01:23), V22 (00:24), V33 (00:19), V36 (12:05) |
| **B9** | NordVPN App (iOS) - Startseite & Länderkarte | Visuelle Länderkarte und interaktives Bottom-Sheet für Schnellverbindungen. | Starten der NordVPN-App im eingeloggten Zustand | V17 (01:56), V19 (01:18), V20 (01:29), V21 (02:07), V22 (01:11), V24 (01:11), V26 (01:13), V27 (01:37), V33 (01:23), V34 (04:50), V36 (12:35) |
| **B10** | NordVPN App (iOS) - Verbindungspause-Menü | Zeitgesteuertes Pausierungs-Auswahlmenü zum temporären Abschalten des VPN-Schutzes. | Tippen auf „PAUSE“ auf der aktiven Startseite B9 | V21 (02:23) |
| **B11** | NordVPN App (iOS) - Einstellungen & Vertrauens-WLANs | Verwaltung von Autostart-Protokollen, Bedrohungsschutz und vertrauenswürdigen Netzwerken. | Profil > Zahnrad-Icon oben rechts | V18 (00:50), V20 (02:10), V36 (13:22) |
| **B12** | ExpressVPN App (iOS) - Onboarding & Datenschutz | Erstmaliger Setup-Fluss mit Datenschutzhinweisen und Lizenzvereinbarungen. | Erster App-Start nach der Installation | V37 (00:25–01:01) |
| **B13** | ExpressVPN App (iOS) - Startseite | Minimalistischer Hauptbildschirm mit einem großen Power-Button im Zentrum. | Starten der ExpressVPN-App im eingeloggten Zustand | V37 (01:07), V38 (01:15), V39 (01:59), V44 (01:08) |
| **B14** | ExpressVPN App (iOS) - Standorte (VPN Locations) | Such- und Filterliste zur Auswahl weltweiter Serverregionen und Favoriten. | Tippen auf die drei Punkte `...` neben dem Standort in B13 | V38 (02:22), V39 (02:38), V51 (00:00) |
| **B15** | ExpressVPN App (iOS) - Optionen & Einstellungen | Optionen zur Protokollauswahl (z. B. Lightway) und Profil-Reinstallation. | Hamburger-Menü oben links > Settings | V38 (02:59), V39 (03:03) |
| **B16** | Surfshark App (iOS) - Onboarding & Login | Einstiegsschirm zur Kontoerstellung, Login oder Registrierung der 7-Tage-Testphase. | Erster App-Start nach der Installation | V52 (00:33), V53 (00:18), V54 (00:45), V55 (00:29) |
| **B17** | Surfshark App (iOS) - Startseite & Ladeanimation | Hauptsteuerung mit kreisförmiger Prozent-Verbindungsanzeige und IP-Status. | Starten der Surfshark-App im eingeloggten Zustand | V52 (01:15), V53 (00:38), V54 (01:05), V55 (00:40) |
| **B18** | Surfshark App (iOS) - Standorte (Locations) | Dreigeteilte Serverliste für reguläre Standorte, statische IPs und MultiHop-Routen. | Tippen auf den Reiter „Locations“ in der Fußzeile | V52 (01:42), V53 (01:07), V54 (01:32), V55 (00:40), V58 (00:05) |
| **B19** | Surfshark App (iOS) - Einstellungen & Kill Switch | Menü zur Aktivierung von Sicherheitsfunktionen wie CleanWeb, Kill Switch und Rotating IP. | Tippen auf den Reiter „Settings“ in der Fußzeile | V52 (02:18), V53 (01:20), V54 (02:32), V56 (01:25), V58 (01:05) |

---

## Bildschirme

### B1: FRITZ!Box - Weboberfläche (Übersicht)
*   **Zweck**: Zentrale administrative Übersichtsseite des Routers zur Statusüberprüfung und Navigation.
*   **Inhalt von oben nach unten**:
    1.  **Kopfzeile (Blauer Balken):** FRITZ!-Logo links; Produktbezeichnung mittig (z. B. `"FRITZ!Box 7590"` oder `"FRITZ!Box 6660 Cable"`); administrative Links `"MyFRITZ!"` und `"FRITZ!NAS"`; Drei-Punkte-Menü ganz rechts (für die `"Erweiterte Ansicht"`); Angabe der Firmware-Version (z. B. `"FRITZ!OS: 7.57 - Version aktuell"`).
    2.  **Hauptmenü (Linke vertikale Spalte):**
        *   `"Übersicht"` (*Übersicht*)
        *   `"Internet"` (*Internet* - aufklappbar)
        *   `"Telefonie"` (*Telefonie*)
        *   `"Heimnetz"` (*Heimnetz*)
        *   `"WLAN"` (*WLAN*)
        *   `"Smart Home"` (*Smart Home*)
        *   `"NAS"` (*NAS*) (nur in bestimmten Boxen/Firmwares, z. B. V5)
        *   `"DVB-C"` (*DVB-C*) (nur bei Cable-Boxen, z. B. V3)
        *   `"Diagnose"` (*Diagnose*)
        *   `"System"` (*System*)
        *   `"Assistenten"` (*Assistenten*)
        *   `"Inhalt" / "Handbuch" / "Tipps & Tricks"` (Fußzeilen-Links)
    3.  **Zentraler Inhaltsbereich (Kacheln/Kästen):**
        *   *Kasten „Verbindungen und Anschlüsse“:* Zeigt den Internet-Status (grüner Statuspunkt, Down-/Upstream-Raten), Telefonie-Status, aktive WLAN-Bänder (2,4 GHz / 5 GHz), belegte USB-Buchsen.
        *   *Kasten „Anrufe“ / „Komfortfunktionen“:* Liste der letzten Telefonanrufe und Status des Anrufbeantworters.
        *   *Kasten „Heimnetz“:* Liste aktiver Netzwerkgeräte (z. B. `"Heimnetz aktiv: 24"`).
*   **Knöpfe und Gesten**: Klick auf linke Navigationspunkte öffnet die Untermenüs. Ein Klick auf die drei Punkte oben rechts öffnet ein Overlay mit der Option, die `"Erweiterte Ansicht"` per Schalter dauerhaft zu aktivieren.
*   **Weg dorthin**: 1 Klick (Aufruf von `fritz.box` oder `192.168.178.1` im Desktop-Webbrowser, Eingabe des Passworts im Login-Feld und Klick auf `"Anmelden"`).
*   **Belege**: Video 1 (01:43), Video 3 (02:43), Video 4 (00:34/01:23), Video 5 (00:15), Video 8 (01:17), Video 9 (01:30/04:11), Video 10 (00:41), Video 11 (00:34).

### B2: FRITZ!Box - Internet > Freigaben > VPN
*   **Zweck**: Zentrale Tabelle zur Überwachung und Verwaltung aller eingerichteten VPN-Tunnel (WireGuard und IPSec).
*   **Inhalt von oben nach unten**:
    1.  **Header:** Zeigt Modellbezeichnung und den aktuellen Navigationspfad: `"Internet > Freigaben"`.
    2.  **Tab-Reiterleiste (Horizontal, oben):**
        *   `"Portfreigaben"` (*Portfreigaben*)
        *   `"FRITZ!Box-Dienste"` (*FRITZ!Box-Dienste*)
        *   `"DynDNS"` (*DynDNS*)
        *   `"VPN (IPSec)"` (*VPN (IPSec)*) (oder nur `"VPN"` bei älteren FRITZ!OS-Versionen)
        *   `"VPN (WireGuard)"` (*VPN (WireGuard)*)
    3.  **Tabelle der VPN-Verbindungen:**
        *   *Aktiv-Spalte:* Grüne Status-LED zeigt an, ob der Tunnel aufgebaut ist (grün) oder inaktiv ist (grau).
        *   *Name-Spalte:* Vergebener Name der VPN-Verbindung (z. B. `"MyVPN"`, `"Luis"`, `"Flock"`, `"iPhone von Benedikt"`).
        *   *Adresse im Internet-Spalte:* Hostname/MyFRITZ!-Adresse des Gegenstellen-Clients.
        *   *Lokale/Remote-IP-Spalte:* Zugewiesenes internes Subnetz des Tunnels (z. B. `"192.168.178.202"`).
        *   *VPN-Einstellungen-Spalte:* Zahnrad- oder Stift-Symbol für tiefergehende Konfigurationsdetails.
        *   *Löschen-Spalte:* Rotes Kreuz-Symbol zum Entfernen des Tunnels.
    4.  **Aktions-Buttons (Unten rechts):**
        *   `"Verbindung hinzufügen"` / `"WireGuard®-Verbindung hinzufügen"` (Blauer Button).
        *   `"Übernehmen"`
        *   `"Aktualisieren"`
*   **Knöpfe und Gesten**: Klick auf den Button `"Verbindung hinzufügen"` startet den geführten Einrichtungs-Assistenten. Klick auf das Zahnrad-Symbol neben einer Verbindung öffnet die Profildetails zur erneuten Einsicht der Konfigurationsdaten.
*   **Weg dorthin**: 3 Klicks ab Startseite B1 (Klick auf "Internet" -> Klick auf "Freigaben" -> Klick auf den horizontalen Reiter "VPN (WireGuard)" oder "VPN (IPSec)").
*   **Belege**: Video 1 (03:10), Video 3 (03:35), Video 4 (01:27), Video 5 (00:21), Video 6 (01:22), Video 7 (00:44–00:59), Video 8 (02:40), Video 10 (02:27).

### B3: FRITZ!Box - VPN-Verbindung hinzufügen (Assistent & Bestätigung)
*   **Zweck**: Einrichtungsassistent zum Generieren neuer VPN-Profile mit physischem Sicherheits-Freigabeschritt und Anzeige der Zugangsdaten.
*   **Inhalt von oben nach unten**:
    *   **Bildschirm 1: Der Assistent (Auswahl-Radiobuttons):**
        1.  Überschrift: `"Willkommen im WireGuard-Assistenten"` oder `"VPN-Verbindung"`.
        2.  *Auswahloptionen für WireGuard:*
            *   Radiobutton: `"Einzelgerät verbinden"` (*Richten Sie eine WireGuard-Verbindung zu dieser FRITZ!Box für ein Smartphone, Tablet oder einen einzelnen Computer ein.*).
            *   Radiobutton: `"Netzwerke koppeln oder spezielle Verbindungen herstellen"`.
        3.  *Auswahloptionen für IPSec (älteres System):*
            *   Radiobutton: `"Fernzugang für einen Benutzer einrichten"`.
            *   Radiobutton: `"FRITZ!Box mit einem anderen FRITZ!Box-Netzwerk verbinden (LAN-LAN-Kopplung)"`.
        4.  Schaltflächen unten rechts: `"Weiter >"`, `"Abbrechen"`.
    *   **Bildschirm 2: Eingabe Name:**
        1.  Eingabefeld: `"Name der WireGuard-Verbindung"` (z. B. `"VPN-YouTube"`, `"Flock"`, `"Luis"`).
        2.  Schaltfläche: `"Fertigstellen"`.
    *   **Bildschirm 3: Zusätzliche Bestätigung (Zwei-Faktor-Sicherheit):**
        1.  Pop-up-Hinweis: `"Zusätzliche Bestätigung"` / `"Ausführung bestätigt"`.
        2.  Textaufforderung, eine beliebige Taste an der physischen FRITZ!Box zu drücken (z. B. `"Fon/DECT"`) oder ein Telefon zur Eingabe eines Tastencodes (z. B. `*18322` oder `*12836`) zu nutzen.
        3.  Bestätigungsschaltfläche: `"OK"`.
    *   **Bildschirm 4: Erfolgs- und Datenspeicher-Fenster:**
        1.  Text oben: `"Die Einstellungen für WireGuard wurden erfolgreich erstellt."`
        2.  **QR-Code (zentral):** Großflächiger Pixel-QR-Code zum mobilen Scannen für Smartphones.
        3.  **Desktop-Bereich:** Button `"Einstellungen herunterladen"` zum Speichern der `.conf`-Datei für Computer.
        4.  Hinweistext unten: `"Sichern Sie diese Zugangsdaten jetzt, da sie nach dem Schließen der Seite aus Sicherheitsgründen nie wieder angezeigt werden."`
        5.  Schaltflächen unten: `"Schließen"`, `"Weiter zur Übersicht"`.
*   **Knöpfe und Gesten**: Nach der Eingabe des Namens leitet der Klick auf "Fertigstellen" zur 2FA-Abfrage. Nach erfolgreicher Hardware-Bestätigung aktualisiert sich die Seite automatisch und präsentiert den QR-Code bzw. den Dateidownload.
*   **Weg dorthin**: 4 Klicks ab Startseite B1 (Klick auf Internet -> Freigaben -> VPN-Tab -> Klick auf "Verbindung hinzufügen").
*   **Belege**: Video 1 (03:12–03:28), Video 3 (03:55–07:09), Video 4 (01:44–02:57), Video 5 (01:24–02:37), Video 6 (01:25–02:00), Video 7 (01:05–03:19), Video 8 (03:03–04:21), Video 9 (01:46–02:32), Video 10 (02:27–03:04).

### B4: iOS - System-Einstellungen (Startseite & VPN-Bereich)
*   **Zweck**: Natives iOS-Betriebssystemmenü zur globalen Verwaltung und Aktivierung von IPSec- und Profil-VPN-Verbindungen.
*   **Inhalt von oben nach unten**:
    *   **Startseite Einstellungen:**
        1.  Überschrift: `"Einstellungen"` (*Settings*).
        2.  Suchfeld: `"Suchen"` / `"Q Suchen"`.
        3.  Profil-Kachel: Name des Apple-ID-Besitzers, iCloud-Status.
        4.  Menüliste: `"Flugmodus"` (*Airplane Mode*), `"WLAN"` (*Wi-Fi*), `"Bluetooth"`, `"Mobiles Netz"` (*Cellular*).
        5.  *(Nach erfolgreicher VPN-Profilinstallation, V2, 02:22):* Neuer Menüpunkt `"VPN"` mit Schieberegler (Kippschalter) direkt unter "Mobiles Netz".
        6.  Menüpunkt: `"Allgemein"` (*General*).
    *   **Untermenü Allgemein > VPN:**
        1.  Navigations-Pfad: `Allgemein > VPN und Geräteverwaltung` (oder `VPN` bei älteren iOS-Versionen).
        2.  Sektion `"VPN"`: Status-Info (z. B. `"Nicht verbunden"` / `"Verbunden"`).
        3.  Tabelle der eingerichteten VPN-Profile mit einem Info-Symbol `(i)` und einem Häkchen-Symbol für die aktive Standard-Verbindung.
        4.  Zeile: `"VPN hinzufügen..."` (*Add VPN Configuration...*).
*   **Knöpfe und Gesten**: Tippen auf den Umschalter "VPN" auf der Hauptseite aktiviert oder deaktiviert den Tunnel sofort. Tippen auf "VPN hinzufügen..." öffnet das native iOS-Formular B5.
*   **Weg dorthin**: 2 Tipps ab iPhone-Homescreen (Tippen auf App-Icon "Einstellungen" -> Tippen auf "Allgemein" -> Tippen auf "VPN & Geräteverwaltung").
*   **Belege**: Video 2 (00:48–00:52), Video 8 (04:35–05:17), Video 9 (03:14), Video 10 (03:21–03:27), Video 11 (01:35–01:40).

### B5: iOS - VPN-Konfiguration manuell hinzufügen
*   **Zweck**: System-Eingabemaske unter iOS zur manuellen Erstellung einer IPSec/IKEv2-VPN-Verbindung.
*   **Inhalt von oben nach unten**:
    1.  **Kopfzeile:** Links `"Abbrechen"`, Mitte `"Konfiguration hinzufügen"`, Rechts `"Fertig"` (*Done*).
    2.  **Einstellungs-Liste (Felder):**
        *   Zeile `"Typ"` (*Type*): standardmäßig auf `"IKEv2"`, muss für FRITZ!Box manuell auf `"IPsec"` umgestellt werden.
        *   Feld `"Beschreibung"` (*Description*): Freitextfeld (z. B. `"FritzBox"`, `"Fritz Home"`).
        *   Feld `"Server"` (*Server*): Textfeld zur Eingabe der MyFRITZ!-Adresse (z. B. `...myfritz.net`).
        *   Feld `"Account"` (*Account*): Textfeld zur Eingabe des FRITZ!Box-VPN-Benutzers.
        *   Feld `"Passwort"` (*Password*): Textfeld, standardmäßig steht `"Jedes Mal fragen"` als Platzhalter.
        *   Schalter `"Zertifikat verwenden"` (*Use Certificate*): standardmäßig deaktiviert ("Aus" / "Off").
        *   Feld `"Gruppenname"` (*Group Name*): Textfeld (muss bei FRITZ!Box-IPSec zwingend identisch zum Benutzernamen ausgefüllt werden).
        *   Feld `"Shared Secret"` (*Shared Secret* / `"Secret"`): Textfeld zur Eingabe des langen IPSec-Pre-Shared-Keys.
        *   Sektion `"PROXY"`: standardmäßig auf `"Aus"` eingestellt.
*   **Knöpfe und Gesten**: Tippen auf ein Feld öffnet die Tastatur. Ein Tipp auf "Typ" klappt die Protokolle auf. Tippen auf "Fertig" validiert die Felder, speichert die Verbindung und schließt das Formular.
*   **Weg dorthin**: 4 Tipps ab iOS-Homescreen (Einstellungen -> Allgemein -> VPN & Geräteverwaltung -> VPN -> "VPN hinzufügen...").
*   **Belege**: Video 2 (00:55–02:18), Video 8 (05:20–07:39), Video 9 (03:20–03:50), Video 10 (03:34–04:15), Video 11 (01:42–02:01), Video 59 (00:22–01:03).

### B6: WireGuard App (iOS) - Startseite
*   **Zweck**: Minimalistische Steuerungszentrale der WireGuard-App zur Aktivierung von FRITZ!Box-Tunneln und zum Import neuer Profile.
*   **Inhalt von oben nach unten**:
    1.  **Kopfzeile (Top Bar):** Links `"Einstellungen"` (*Settings*), Mitte App-Name `"WireGuard"`, Rechts ein `"+"`-Symbol (Profil importieren).
    2.  **Hauptbereich (Zustandabhängig):**
        *   *Zustand A (Kein Profil importiert):* Leerer, neutraler Bildschirmbereich; in der Mitte ein prominenter blauer Knopf: `"Tunnel hinzufügen"` (*Add tunnel*).
        *   *Zustand B (Profile importiert):* Vertikale Liste aller importierten FRITZ!Box-Schnittstellen (z. B. `"MyVPN"`, `"Zuhause"`). Rechts neben jedem Namen befindet sich ein Kippschalter (Toggle Switch).
    3.  **Status-Feedback:** Wenn der Schalter aktiviert ist, leuchtet er grün, und in der iOS-Statusleiste oben am Bildschirm erscheint dauerhaft das `"VPN"`-Symbol.
*   **Knöpfe und Gesten**: Ein Tipp auf den Kippschalter schaltet das VPN ein/aus. Ein Tipp auf `"+"` oder `"Tunnel hinzufügen"` öffnet ein Pop-up-Menü von unten mit den Optionen: `"Aus Datei oder Archiv"`, `"Aus QR-Code"` (öffnet die Kamera zum Scannen des FRITZ!Box-Codes) und `"Eingabe von Grund auf"`.
*   **Weg dorthin**: 0 Tipps (Startbildschirm nach App-Start).
*   **Belege**: Video 1 (04:08–04:43), Video 3 (09:15–09:23), Video 4 (03:09–03:21), Video 6 (02:10–02:25).

### B7: WireGuard App (iOS) - Tunnel-Details & On-Demand
*   **Zweck**: Konfigurationsbildschirm zur Einsicht technischer Schlüssel und zur Definition automatischer Aktivierungsregeln (SSID-Ausschluss).
*   **Inhalt von oben nach unten**:
    *   **Zustand A (Detailansicht):**
        1.  Status-Kippschalter: `"Status: Aktiv"` / `"Status: Inaktiv"`.
        2.  Sektion `"SCHNITTSTELLE"` (*Interface*): Zeigt `"Öffentlicher Schlüssel"`, `"Adresse"`, `"DNS-Server"`.
        3.  Sektion `"PEER"`: Zeigt `"Öffentlicher Schlüssel"`, `"Symmetrischer Schlüssel"` (Preshared Key), `"Endpunkt"`, `"Zulässige IPs"`, `"Dauerhafter Keepalive"`.
        4.  Sektion `"AKTIVIERUNG AUF WUNSCH"` (*On-Demand*): Zeigt Status (z. B. `"Aus"`).
        5.  Ganz unten: Roter Button `"Tunnel löschen"`.
        6.  Kopfzeile oben rechts: Button `"Bearbeiten"` (*Edit*).
    *   **Zustand B (Konfiguration bearbeiten - On-Demand-Bereich):**
        1.  Schalter `"Mobilfunk"` (*Cellular*): Aktiviert das VPN im Mobilfunknetz.
        2.  Schalter `"WLAN"` (*Wi-Fi*): Aktiviert das VPN in WLAN-Netzen.
        3.  Sub-Optionen unter WLAN (Radio-Buttons):
            *   `"Alle SSIDs"` (*Any SSID*)
            *   `"Nur diese SSIDs"` (*Only these SSIDs*)
            *   `"Ausgenommen dieser SSIDs"` (*Except these SSIDs*)
        4.  Sektion `"SSIDS HINZUFÜGEN"`: Schaltflächen `"Verbundene hinzufügen"` (liest das aktuelle Heim-WLAN aus) und `"Neue hinzufügen"`.
*   **Knöpfe und Gesten**: Ein Tipp auf "Bearbeiten" löst eine FaceID-Sicherheitsabfrage aus. Tippen auf "Sichern" oben rechts speichert die On-Demand-Filterung ab.
*   **Weg dorthin**: 2 Tipps ab App-Start (Tippen auf den Tunnel-Namen in der Startseite B6 -> Tippen auf "Bearbeiten" oben rechts).
*   **Belege**: Video 1 (07:07–07:09), Video 6 (03:18–04:20).

### B8: NordVPN App (iOS) - Onboarding & Datenschutz (Stand 2025/2026)
*   **Zweck**: Einstiegs- und Registrierungsseite zur Einholung der rechtlichen Datenschutz-Zustimmung und Bedarfsanalyse.
*   **Inhalt von oben nach unten**:
    *   **Splash-Screen (Willkommen):**
        1.  Illustratives Grafikelement, Überschrift: `"The fastest VPN on the planet"` / `"Schnellstes VPN weltweit"`.
        2.  Erklärtext: `"NordVPN hält deine Online-Aktivitäten privat und schirmt dein Gerät vor Schadsoftware ab..."`.
        3.  Zwei große Buttons: Links `"REGISTRIEREN"` / `"SIGN UP"`, rechts `"EINLOGGEN"` / `"LOG IN"`.
        4.  Link: `"Infos zum Abonnement und Datenschutz"`.
    *   **Datenschutz-Zustimmung:**
        1.  Überschrift: `"We care about your privacy"` / `"We value your privacy"`.
        2.  Auflistung der erfassten anonymen Daten zur App-Diagnose.
        3.  Blauer Button unten: `"AGREE & CONTINUE"` / `"Accept"`.
    *   **Fragebogen zur Personalisierung:**
        1.  Überschrift: `"What brings you to NordVPN?"` (*Was führt Sie zu NordVPN?*).
        2.  Auswahloptionen: `"Daily privacy and security"`, `"Safety on public networks"`, `"Content and services"`, `"Skip"` (oben rechts).
    *   **Benachrichtigungs-Einwilligung:**
        1.  Überschrift: `"Can we notify you?"` (*Dürfen wir Sie benachrichtigen?*).
        2.  Button: `"Turn on notifications"`.
*   **Knöpfe und Gesten**: Tippen auf "LOG IN" leitet den Nutzer über einen sicheren OAuth-Webview auf `nordaccount.com` weiter. Tippen auf "Skip" überspringt die Personalisierung.
*   **Weg dorthin**: 0 Tipps (Wird beim allerersten App-Start nach der Installation automatisch geladen).
*   **Belege**: Video 17 (01:38–01:43), Video 19 (01:24), Video 21 (01:23–01:45), Video 22 (00:24–00:44), Video 33 (00:19–00:20), Video 36 (12:05–12:27).

### B9: NordVPN App (iOS) - Startseite & Länderkarte (Stand 2025/2026)
*   **Zweck**: Visuelles Dashboard mit interaktiver Weltkarte zur schnellen Initiierung von Tunnel-Verbindungen.
*   **Inhalt von oben nach unten**:
    *   **Zustand A (Nicht verbunden / Ungeschützt):**
        1.  **Statusleiste (Ganz oben):** Signalstarker, dunkelroter Balken mit dem Text `"VPN nicht verbunden"` / `"VPN not connected"`, rechts daneben ein Glocken-Symbol.
        2.  **Suchzeile:** Eingabefeld `"Search connection"` mit Lupe links.
        3.  **Kartenbereich:** Hellblaue interaktive Weltkarte mit blauen Pins für verfügbare VPN-Länder.
        4.  **Bottom Sheet (Aktions-Karte von unten):**
            *   Rotes Warn-Symbol mit Text: `"Du bist ungeschützt"` / `"You're unprotected"`.
            *   Aufforderung: `"Für Online-Sicherheit mit dem VPN verbinden"` / `"Connect to VPN for online security"`.
            *   Großer, unübersehbarer blauer Button: `"SCHNELL VERBINDEN"` / `"QUICK CONNECT"`.
        5.  **Spezial-Verbindungslinks:** Zeilen für `"Geräte"` (*Devices*) und `"Spezialserver"` (*Specialty Servers*).
        6.  **Länderliste:** Überschrift `"LÄNDER DURCHSUCHEN"` / `"BROWSE COUNTRIES"`, rechts die Sortierfunktion `"Sortieren: A bis Z"`, darunter alphabetische Liste mit Länderflaggen (z. B. `"Albania"`, `"Andorra"`).
    *   **Zustand B (Verbunden / Geschützt):**
        1.  **Statusleiste (Ganz oben):** Hellgrüner Balken mit dem Text `"Verbunden mit Germany #1078"` / `"Connected to Austria #137"`. Links das Zahnrad-Symbol.
        2.  **Kartenbereich:** Ein grüner pulsierender Punkt markiert das verbundene Land auf der Karte.
        3.  **Bottom Sheet (Aktions-Karte):**
            *   Eintragszeile des verbundenen Servers (z. B. `"Germany #1078"`).
            *   Zugehörige Tunnel-IP: `"IP-Adresse: 5.180.61.186"`.
            *   Zwei Knöpfe nebeneinander: Weißer Button `"PAUSE"` und blauer Button `"TRENNEN"` / `"DISCONNECT"`.
            *   Feedback-Modul: `"Wie ist deine VPN Verbindung?"` mit Daumen-hoch/runter-Symbolen.
*   **Knöpfe und Gesten**: Tippen auf "QUICK CONNECT" startet die VPN-Einbindung (triggert bei Erstnutzung den iOS-Sicherheitsdialog und die Passcode-Abfrage). Eine Wischgeste (Swipe-Up) zieht das Bottom-Sheet nach oben, um die Länderliste zu maximieren. Zoom-Gesten (Pinch-to-Zoom) vergrößern die Weltkarte und spalten Länder-Pins in detaillierte Städte-Pins (z. B. Dallas, Atlanta) auf.
*   **Weg dorthin**: 1 Tipp ab App-Start (Nach erfolgreichem Login-Redirect im Onboarding-Prozess).
*   **Belege**: Video 17 (01:56–02:09), Video 19 (01:18–01:46), Video 20 (01:29), Video 21 (02:07–02:17), Video 22 (01:11), Video 24 (01:11), Video 26 (01:13), Video 27 (01:37), Video 33 (01:23–01:32), Video 34 (04:50), Video 36 (12:35).

### B10: NordVPN App (iOS) - Verbindungspause-Menü
*   **Zweck**: Komfortfunktion zur zeitlich limitierten Deaktivierung des Tunnels mit automatischem Wiederverbindungs-Schutz.
*   **Inhalt von oben nach unten**:
    1.  (Wird als modales Pop-up über die Startseite B9 geblendet).
    2.  **Auswahlliste der Pausendauer (Zeilen):**
        *   `"Pause for 5 minutes"` (*Pausieren für 5 Minuten*)
        *   `"Pause for 15 minutes"` (*Pausieren für 15 Minuten*)
        *   `"Pause for 30 minutes"` (*Pausieren für 30 Minuten*)
        *   `"Pause for 1 hour"` (*Pausieren für 1 Stunde*)
        *   `"Pause for 24 hours"` (*Pausieren für 24 Stunden*)
        *   `"Disconnect"` (*Verbindung trennen* - für dauerhaftes Ausschalten)
    3.  **Zustand "Aktiv Pausiert":**
        *   Das obere Statusbanner der App färbt sich blau mit dem Text `"VPN protection paused"` (*VPN-Schutz pausiert*).
        *   Großer blauer Button auf der Infokarte: `"Resume"` (*Fortsetzen*).
*   **Knöpfe und Gesten**: Ein Tipp auf ein Zeitintervall schaltet das VPN ab und startet einen unsichtbaren Hintergrund-Timer. Ein Tipp auf "Resume" beendet die Pause sofort vorzeitig und baut den Tunnel wieder auf.
*   **Weg dorthin**: 2 Tipps ab Startseite (Tippen auf "Connect" -> Tippen auf "PAUSE" im verbundenen Zustand).
*   **Belege**: Video 21 (02:23–02:25).

### B11: NordVPN App (iOS) - Einstellungen & Vertrauens-WLANs
*   **Zweck**: Technische Detail-Konfiguration der Protokolle und Anlage sicherer WLAN-Netzwerke.
*   **Inhalt von oben nach unten**:
    *   **Profil-Übersicht (Reiter "Profile" unten rechts):**
        1.  E-Mail-Adresse und Abonnement-Gültigkeit (z. B. `"Subscription active until Nov 27, 2025"`).
        2.  Sicherheits-Statuswert: `"Security score > 90%"` und `"Dark Web Monitor / No leaks"`.
        3.  Schnellzugriffe: `"Meshnet"`, `"Multi-factor authentication"`, `"Refer a Friend"`, `"Contact us"`.
        4.  Zahnrad-Symbol oben rechts.
    *   **Einstellungen (Zahnrad-Menü):**
        1.  Sektion `"VPN CONNECTION"`:
            *   `"Protocol"` (*Protokoll* - standardmäßig auf `"Use recommended"`).
            *   `"Post-quantum encryption"`.
            *   `"Auto-connect"` (*Automatisch verbinden*).
            *   `"Reset VPN profile"`.
            *   `"Local network discovery"`.
        2.  Sektion `"GENERAL"`:
            *   `"Appearance"` (*Aussehen* - Auswahl: System, Light, Dark).
            *   `"Notifications"` (*Mitteilungen* - Schalter aktiv).
            *   `"Siri shortcuts"`.
    *   **Untermenü "Auto-connect":**
        1.  Verbindungsmodus (Radio-Buttons): `"Off"`, `"On Wi-Fi networks"`, `"Always"` (Standard-Immer-Ein).
        2.  Sektion `"TRUSTED WI-FI NETWORKS"` (*Vertrauenswürdige WLANs*):
            *   Zeigt das aktuell verbundene WLAN mit einem blauen Plus-Symbol an (z. B. `"Add "Hemma""` oder `"Add "CloverleafAV"`").
*   **Knöpfe und Gesten**: Ein Tipp auf das Plus-Symbol fügt die aktive WLAN-SSID zur Trusted-Liste hinzu (in diesen Netzen pausiert das VPN automatisch). Tippen auf "Reset VPN profile" stößt die Bereinigung beschädigter iOS-Profile an.
*   **Weg dorthin**: 2 Tipps ab Startseite B9 (Tippen auf "Profile"-Reiter unten rechts -> Tippen auf das Zahnrad-Symbol oben rechts).
*   **Belege**: Video 18 (00:50–01:38), Video 20 (02:10–02:22), Video 36 (13:22–13:28).

### B12: ExpressVPN App (iOS) - Onboarding & Datenschutz
*   **Zweck**: Setup-Prozess für ExpressVPN mit Lizenzzustimmung, 7-Tage-Testphasen-Bewerbung und geführter VPN-Profilinstallation.
*   **Inhalt von oben nach unten**:
    *   **Splash-Screen:**
        1.  Zentrale Grafik, Überschrift: `"Take control of your privacy and protect your data online"`.
        2.  Großer grüner Button: `"Start 7-Day Free Trial"` (*Starte 7-Tage-Testversion*).
        3.  Weißer Button darunter: `"Sign In"` (*Anmelden*).
    *   **Datenschutz-Zustimmung:**
        1.  Überschrift: `"How ExpressVPN Protects Your Privacy"`.
        2.  Erklärung zur No-Logs-Richtlinie (*keeps no connection logs and no activity logs*).
        3.  Grüner Button unten: `"Agree and Continue"`.
    *   **Profil-Installation vorbereiten:**
        1.  Überschrift: `"Set Up Your VPN"`.
        2.  Erklärtext, dass iOS gleich nach der Erlaubnis für das VPN-Konfigurationsprofil fragen wird.
        3.  Grüner Button unten: `"Continue"`.
*   **Knöpfe und Gesten**: Ein Tipp auf "Sign In" leitet zum klassischen Login-Feld weiter. Tippen auf "Continue" löst das offizielle iOS-System-Pop-up aus ("„ExpressVPN“ möchte VPN-Konfigurationen hinzufügen"), das vom Nutzer mit "Zulassen" und Eingabe des Geräte-Passcodes autorisiert werden muss.
*   **Weg dorthin**: 0 Tipps (Erscheint automatisch nach App-Download und erstem Start).
*   **Belege**: Video 37 (00:25–01:01).

### B13: ExpressVPN App (iOS) - Startseite
*   **Zweck**: Hauptsteuerung mit radikal reduziertem Interface und unübersehbarem Ein-/Ausschalter.
*   **Inhalt von oben nach unten**:
    1.  **Kopfzeile:** Links Hamburger-Menü (Drei waagerechte Linien), Mitte Markenname `"ExpressVPN"`.
    2.  **Status-Zustand "Nicht verbunden" (Rot/Orange):**
        *   Der gesamte Hintergrund der App leuchtet rötlich-orange.
        *   Zentraler großer, kreisrunder Power-Button (Aus-Symbol).
        *   Roter Text direkt darunter: `"Not connected"` (*Nicht verbunden*).
    3.  **Status-Zustand "Verbunden" (Grün):**
        *   Der gesamte Hintergrund der App wechselt auf ein sattes Hellgrün.
        *   Der Power-Button leuchtet grün mit einem Häkchen-Symbol.
        *   Weißer Text direkt darunter: `"Connected"` / `"Connected! You can use other apps securely."`.
    4.  **Floating-Standortkarte:**
        *   Beschriftung: `"Current Location"` / `"Selected Location"`.
        *   Länderflagge und Server-Standort (z. B. `"USA - San Francisco"` oder `"USA - Chicago"`).
        *   Rechts drei Punkte `...` / `"CHOOSE LOCATION"` zum Serverwechsel.
    5.  **Unteres Infofeld:**
        *   Newsletter-Anmeldebox oder variable Datenschutz-Zitate (z. B. `"If you're serious about protecting data..."`).
*   **Knöpfe und Gesten**: Ein einfacher Tipp auf den großen Power-Button baut das VPN sofort auf bzw. trennt es wieder. Ein Tipp auf das Standort-Feld (oder die drei Punkte) öffnet die Server-Liste B14. Ein Tipp auf das Hamburger-Menü oben links öffnet die Optionen B15.
*   **Weg dorthin**: 1 Tipp ab App-Start (Nach vollzogenem Onboarding-Login).
*   **Belege**: Video 37 (01:07–01:08), Video 38 (01:15–02:17), Video 39 (01:59–02:31), Video 44 (01:08).

### B14: ExpressVPN App (iOS) - Standorte (VPN Locations)
*   **Zweck**: Auswahl und Filterung aller verfügbaren globalen Server-Standorte inklusive Favoriten-Sternung.
*   **Inhalt von oben nach unten**:
    1.  **Kopfzeile:** Titel `"VPN Locations"`.
    2.  **Suchleiste:** `"Search for city or country"` (*Suche nach Stadt oder Land*).
    3.  **Filter-Reiter (Tabs):**
        *   `"Recommended"` (*Empfohlen*): Listet latenzarme, geografisch nahe Server.
        *   `"Favorites"` (*Favoriten*): Listet manuell markierte Server.
        *   `"All"` (*Alle*): Zeigt Kontinental-Ordner (z. B. `"Americas"`, `"Europe"`, `"Asia Pacific"`), die sich aufklappen lassen.
    4.  **Serverliste:** Zeilen mit Länderflagge, Stadt/Region und einem Stern-Symbol auf der rechten Seite.
*   **Knöpfe und Gesten**: Ein Tipp auf einen Servernamen schließt das Fenster und verbindet das VPN sofort mit diesem Ziel. Ein Tipp auf den Stern neben einem Server speichert diesen permanent im Favoriten-Reiter ab.
*   **Weg dorthin**: 1 Tipp ab Startseite B13 (Tippen auf das Standort-Auswahlfeld / die drei Punkte).
*   **Belege**: Video 38 (02:22–02:50), Video 39 (02:38–02:45), Video 51 (00:00–07:05).

### B15: ExpressVPN App (iOS) - Optionen & Einstellungen
*   **Zweck**: Einstellungsmenü zur Aktivierung des Kill Switches, Protokolländerungen und zur Fehlerbehebung von Profilen.
*   **Inhalt von oben nach unten**:
    *   **Menü „Options“ (Hamburger-Menü, V38, 03:01):**
        1.  Zeile: `"Settings"` (*Einstellungen*).
        2.  Zeile: `"Account"` (*Konto*): Zeigt den Kontostatus, das Ablaufdatum (z. B. `"Expires: January 16, 2026"`) und den Empfehlungs-Link `"Get 30 Days Free"`.
        3.  Zeile: `"Help & Support"` (*Hilfe & Support*).
        4.  Zeile: `"Privacy & Security Tools"` (*Datenschutz-Tools*).
        5.  Zeile: `"Sign Out"` (*Abmelden*).
    *   **Untermenü Settings (V38, 03:08):**
        1.  Sektion **"VPN Settings"**:
            *   `"Auto-connect"` (*Automatisch verbinden*) mit Kippschalter `"When connection is interrupted"`.
            *   `"VPN Protocol"` (*VPN-Protokoll*): standardmäßig auf `"Automatic (recommended)"`, führt zur Auswahlliste (z. B. `"Lightway - UDP"`, `"Lightway - TCP"`, `"OpenVPN"`).
            *   `"Reinstall VPN Configuration"` (*VPN-Konfiguration neu installieren*): Button zur schnellen Reparatur beschädigter iOS-Profile.
        2.  Sektion **"Other Settings"**:
            *   `"Help Improve ExpressVPN"` (Aktiviert/Deaktiviert).
            *   `"Language"` (Spracheinstellung).
*   **Knöpfe und Gesten**: Tippen auf Toggles aktiviert die Optionen. Tippen auf "Reinstall VPN Configuration" wirft den Nutzer aus der App in das iOS-System-Sicherheits-Pop-up, um das VPN-Profil neu zu autorisieren.
*   **Weg dorthin**: 2 Tipps ab Startseite B13 (Tippen auf das Hamburger-Menü oben links -> Tippen auf "Settings").
*   **Belege**: Video 38 (02:59–03:14), Video 39 (03:03–03:14), Video 39 (04:27–04:37), Video 44 (02:06–02:09).

### B16: Surfshark App (iOS) - Onboarding & Login
*   **Zweck**: Einstiegsportal für Surfshark zur Einholung der Datenschutzvereinbarung, Registrierung für Neukunden und Login für Bestandskunden.
*   **Inhalt von oben nach unten**:
    *   **Datenschutzschranke:**
        1.  Überschrift: `"We respect your privacy"`.
        2.  Erklärungstexte zur Privatsphäre.
        3.  Blauer Button: `"Agree & Continue"` (*Zustimmen & Fortfahren*).
        4.  (Gleichzeitig erscheint die iOS-Systemabfrage zur Erlaubnis von Push-Mitteilungen).
    *   **Willkommensseite:**
        1.  Überschrift: `"Start your 7-day free trial."` (*Starten Sie Ihre 7-tägige kostenlose Testphase.*) oder `"Surf in private"`.
        2.  Untertext: `"See if you love our app. Cancel anytime."`.
        3.  Großer blauer Knopf: `"Create account"` (*Konto erstellen*).
        4.  Zweiter Knopf: `"Existing user? Log in"` (*Bestehender Benutzer? Einloggen*) oder `"Log in"`.
    *   **Login-Formular:**
        1.  Überschrift: `"Log in"`.
        2.  Feld `"Email"` (*E-Mail*): Eingabefeld, Text `"Enter the email you registered with."`.
        3.  Feld `"Password"` (*Passwort*): Passwort-Eingabefeld.
        4.  Blauer Button: `"Next"` / `"Log in"`.
        5.  Textlinks: `"Forgot password"`, `"Log in with another device"`.
        6.  Social-Logins: `"Continue with Google"`, `"Continue with Apple"`.
*   **Knöpfe und Gesten**: Tippen auf "Existing user? Log in" öffnet das Login-Formular. Die Eingabe valider Daten leitet den Nutzer zum "Privacy Policy"-Pop-up weiter, das mit "Accept" bestätigt werden muss.
*   **Weg dorthin**: 0 Tipps (Startet automatisch bei Erstöffnung der App).
*   **Belege**: Video 52 (00:33–01:03), Video 53 (00:18–00:30), Video 54 (00:45), Video 55 (00:29–00:30).

### B17: Surfshark App (iOS) - Startseite & Ladeanimation
*   **Zweck**: Zentrale Verbindungskonsole mit Echtzeit-Zentrier-Laderad, IP-Anzeige und Bandbreitendiagramm.
*   **Inhalt von oben nach unten**:
    *   **Zustand A (Nicht verbunden / Ungeschützt):**
        1.  **Statusbereich:** Text `"Not connected"` in weißer Schrift, darunter gelb: `"Your connection is not protected"` (oder grau `"NOT CONNECTED"`).
        2.  **IP-Status:** `"Your IP address:"` mit der aktuellen echten IPv6-Adresse.
        3.  **Verschlüsselungs-Kippschalter:** `"Kill Switch"`, standardmäßig aktiv (grün).
        4.  **Standort-Schnellwahl:** Kachel `"Fastest location"` mit dem voreingestellten Server (z. B. `"United States - New York"`). Rechts daneben der Button `"Change"`.
        5.  **Aktionsknopf:** Großer, breiter grüner Button `"Connect"` (*Verbinden*).
        6.  **Verlauf:** Sektion `"Recently used"` (*Zuletzt verwendet*) mit Flagge des letzten Servers.
    *   **Zustand B (Ladevorgang bei Verbindungsaufbau):**
        1.  Zentrales kreisförmiges Lade-UI, das sich grafisch füllt.
        2.  Numerischer Prozentwert in der Mitte (z. B. `"54%"`).
        3.  Statuszeile unter dem Prozentwert: `"CONNECTING"` / `"Attempt 1/8"` (*Versuch 1 von 8*).
        4.  Button ganz unten: `"Cancel"` (*Abbrechen*).
    *   **Zustand C (Erfolgreich verbunden / Geschützt):**
        1.  **Status-Balken:** Grüne Lasche mit weißem Häkchen und dem Text `"CONNECTED"` / `"Connected. Your connection is protected"`.
        2.  **IP-Status:** `"Your IP address:"` zeigt die neue, zugewiesene Tunnel-IP (z. B. `"212.102.46.50"`).
        3.  **Statistiken:** Live hochzählender Verbindungs-Timer (`"00:00:08"`) sowie das Dropdown `"Securely transferred data"` mit Up- und Download-KB-Raten.
        4.  **Aktionsknopf:** Großer, breiter schwarzer oder weißer Button `"Disconnect"` (*Verbindung trennen*).
        5.  **Menüleiste ganz unten:** 4 Reiter: `"Surfshark"`, `"Locations"`, `"Features"`, `"Settings"`.
*   **Knöpfe und Gesten**: Tippen auf "Connect" startet das Lade-UI. Vor dem iOS-Systemdialog fängt die App den Nutzer über eine eigene Erklär-Seite ("Set up your VPN" -> "Continue") ab. Eine Wischgeste nach oben auf der grünen Statuslasche zieht eine erweiterte technische Detail-Ansicht hoch.
*   **Weg dorthin**: 1 Tipp ab App-Start (Nach erfolgreicher Eingabe der Login-Daten in B16).
*   **Belege**: Video 52 (01:15–01:38), Video 53 (00:38–00:57), Video 54 (01:05–01:26), Video 55 (00:40–00:54).

### B18: Surfshark App (iOS) - Standorte (Locations)
*   **Zweck**: Server-Suchliste mit dedizierten Reitern für statische IPs und Multi-Hop-Verschlüsselungskaskaden.
*   **Inhalt von oben nach unten**:
    1.  **Kopfzeile:** Titel `"Locations"`, oben rechts Lupe-Symbol zur Suche (`"Search locations"`).
    2.  **Filter-Reiter (Oben, horizontal):**
        *   `"Recommended"` / `"Locations"` (*Empfohlen* / *Standorte*)
        *   `"Static IP"` (*Statische IP*): Server mit statischen IPs.
        *   `"MultiHop"` (*Mehrfach-Verbindung*): Kaskadierte Server-Verbindungen über zwei Länder (z. B. `"United Kingdom - Germany"`).
        *   `"Dedicated IP"` (*Dedizierte IP*).
    3.  **Verlauf:** Sektion `"Recently used"` mit Schnelllösch-Button `"Clear all"`.
    4.  **Schnellwahl:** Sektion `"Recommended for you"` mit den Kacheln `"Fastest location"` und `"Nearest country"`.
    5.  **Länderliste:** Alphabetisch sortierte Liste mit Ländern, Flaggen und Favoriten-Sternen. Länder mit mehreren Städten besitzen einen Dropdown-Pfeil (z. B. `"Canada"`), der bei Tippen die Städte (z. B. `"Toronto"`, `"Vancouver"`) direkt einklappbar unter dem Ländernamen öffnet.
*   **Knöpfe und Gesten**: Tippen auf ein Land/eine Stadt schließt das Fenster und verbindet das VPN dorthin. Tippen auf einen Dropdown-Pfeil klappt die Städte direkt in der Liste auf, ohne die Seite zu wechseln. Tippen auf den Stern fügt das Land zu den Favoriten hinzu.
*   **Weg dorthin**: 1 Tipp ab Startseite B17 (Tippen auf den Reiter "Locations" in der Fußzeile).
*   **Belege**: Video 52 (01:42–02:08), Video 53 (01:07–01:11), Video 54 (01:32–02:18), Video 55 (00:40–00:46), Video 58 (00:05–00:49).

### B19: Surfshark App (iOS) - Einstellungen & Kill Switch
*   **Zweck**: Administrative Einstellungskonsole zur Steuerung technischer Schutzfunktionen (Kill Switch, Adblocker, Protokolle).
*   **Inhalt von oben nach unten**:
    *   **Hauptseite Settings (3 obere Sub-Reiter):**
        1.  Sub-Reiter: `"Settings"` (*Einstellungen*).
        2.  Sub-Reiter: `"Account"` (*Konto*): Zeigt E-Mail, den aktiven Tarif (z. B. `"1 month plan"`), das Verlängerungsdatum und den Button `"Earn free months"`.
        3.  Sub-Reiter: `"Help"` (*Hilfe*): F.A.Q., Kontakt, Diagnosedaten senden.
    *   **VPN Settings (Untermenü):**
        1.  Sektion **"Connectivity"**:
            *   `"Quick-connect"`: Ziel für den Hauptknopf definieren.
            *   `"Auto-connect"`: Schalter zur Aktivierung bei unbekannten Netzen.
        2.  Sektion **"Advanced"**:
            *   `"Kill Switch"` (*Notausschalter*): Schalter zur Aktivierung inkl. erklärendem Untertext.
            *   `"CleanWeb"` (*Werbeblocker*): Schalter zur Aktivierung (blockiert Werbung, Malware, Cookie-Banner).
            *   `"Protocol"` (*Protokoll*): Zeigt aktives Protokoll, führt zur Auswahlliste (`"Automatic (WireGuard)"`, `"IKEv2"`, `"OpenVPN"`).
            *   `"Rotating IP"` (*Rotierende IP*): Schalter zur Aktivierung (IP-Wechsel im Hintergrund).
            *   `"NoBorders"`: Schalter zur Aktivierung bei staatlicher Zensur.
*   **Knöpfe und Gesten**: Tippen auf Toggles schaltet die Optionen ein/aus. Bei Aktivierung von "CleanWeb" im verbundenen Zustand erscheint ein Pop-up-Dialog ("VPN connection is active. To enable CleanWeb we have to reconnect you... Proceed / Cancel"). Bei Aktivierung von "Rotating IP" erscheint ein Erklär-Pop-up ("Rotating IP turned on" -> "Got it").
*   **Weg dorthin**: 2 Tipps ab Startseite B17 (Tippen auf den Reiter "Settings" in der Fußzeile -> Tippen auf den Menüpunkt "VPN settings").
*   **Belege**: Video 52 (02:18–03:00), Video 53 (01:20–01:43), Video 54 (02:32–02:38), Video 56 (01:25–02:45), Video 58 (01:05).

---

## Wege (Ablauf-Szenarien)

### Weg 1: FRITZ!Box IPSec-VPN am iPhone manuell einrichten
*Zweck: Aufbau einer nativen IPSec-Schnittstelle ohne Installation von Drittanbieter-Apps.*
*   **Schritt 1 (Webbrowser):** Aufruf der FRITZ!Box Übersicht (**B1**). Zugangsdaten eintragen, anmelden. *(2 Klicks)*
*   **Schritt 2 (Webbrowser):** Navigation zu Internet > Freigaben > VPN (**B2**). *(3 Klicks)*
*   **Schritt 3 (Webbrowser):** Klick auf „VPN-Verbindung hinzufügen“, Option „Fernzugang für einen Benutzer einrichten“ wählen, Benutzername/Kennwort eintragen, Haken bei „VPN“ setzen und „Übernehmen“ klicken. Die physische 2FA-Bestätigung am Router/Telefon durchführen, Pop-up mit „OK“ bestätigen. Es öffnet sich das Fenster mit den Zugangsdaten (**B3**). *(5 Klicks + 1 Hardware-Aktion)*
*   **Schritt 4 (iPhone):** Öffnen der iOS-Einstellungen (**B4**), Allgemein > VPN und Geräteverwaltung > VPN aufrufen und auf „VPN hinzufügen...“ tippen. *(3 Tipps)*
*   **Schritt 5 (iPhone):** Im Formular (**B5**) den Typ auf „IPsec“ ändern. Felder „Beschreibung“ (z. B. Fritz Home), „Server“ (MyFRITZ!-Adresse), „Account“ (FRITZ!Box-Benutzer), „Passwort“, „Gruppenname“ (zwingend identisch zu Account) und „Shared Secret“ (aus B3) eintragen. Oben rechts auf „Fertig“ tippen. *(ca. 15 Tipps/Eingaben)*
*   **Schritt 6 (iPhone):** In der VPN-Liste das Profil auswählen und den Schieberegler bei „Status“ auf Ein schieben. Der Regler wird grün, in der Statusleiste erscheint das „VPN“-Symbol. *(2 Tipps)*
*   *Gesamtzahl der Tipps/Aktionen:* **ca. 31 Interaktionen**.
*   *Belege:* Video 2 (00:48–02:38), Video 8 (01:24–09:41), Video 9 (01:24–03:54), Video 10 (00:41–04:18), Video 11 (00:37–02:11).

### Weg 2: FRITZ!Box WireGuard-VPN per QR-Code in der iOS-App einrichten
*Zweck: Schnelle, fehlerfreie Koppelung einer modernen WireGuard-Verbindung via QR-Code-Schnittstelle.*
*   **Schritt 1 (Webbrowser):** Aufruf der FRITZ!Box Übersicht (**B1**). Passwort eingeben, anmelden. *(2 Klicks)*
*   **Schritt 2 (Webbrowser):** Navigation zu Internet > Freigaben > VPN (WireGuard) (**B2**). *(3 Klicks)*
*   **Schritt 3 (Webbrowser):** Klick auf „WireGuard®-Verbindung hinzufügen“, Option „Einzelgerät verbinden“ wählen, Namen eintragen und auf „Weiter/Fertigstellen“ klicken. Die physische 2FA-Bestätigung am Router (Knopf drücken) durchführen, im Browser auf „OK“ klicken. Der QR-Code wird groß auf dem Bildschirm angezeigt (**B3**). *(4 Klicks + 1 physischer Tastendruck)*
*   **Schritt 4 (iPhone):** Die WireGuard-App auf dem iPhone öffnen (**B6**). Oben rechts auf das „+“-Symbol tippen und im Menü die Option „Aus QR-Code erstellen“ (*Create from QR code*) auswählen. *(2 Tipps)*
*   **Schritt 5 (iPhone):** Die iPhone-Kamera auf den QR-Code am Desktop-Bildschirm richten. Der Code wird automatisch gescannt. Im Pop-up einen Namen vergeben (z. B. Zuhause) und auf „Speichern“ tippen. *(2 Tipps)*
*   **Schritt 6 (iPhone):** Die iOS-Systemmeldung „„WireGuard“ möchte VPN-Konfigurationen hinzufügen“ mit „Erlauben“ bestätigen und die Freigabe per FaceID/Code autorisieren. Die Startseite mit dem aktiven Tunnel wird angezeigt. *(2 Tipps)*
*   *Gesamtzahl der Tipps/Aktionen:* **ca. 16 Interaktionen**.
*   *Belege:* Video 1 (01:48–04:37), Video 3 (02:34–09:48), Video 4 (00:38–03:37), Video 6 (01:17–02:23).

### Weg 3: NordVPN Ersteinrichtung & Schnellverbindung auf dem iPhone
*Zweck: Kauf eines Abonnements über Webbrowser, App-Download, Anmeldung und Start des VPN-Tunnels.*
*   **Schritt 1 (Safari-Browser):** Aufruf von `nordvpn.com`, Klick auf „Get NordVPN“, Tarif auswählen (z. B. Basic 2-Jahres-Abo), E-Mail eintragen, bezahlen, über Verifizierungscode aus der E-Mail das Konto-Passwort auf `nordaccount.com` anlegen und bestätigen. *(ca. 10 Klicks/Eingaben)*
*   **Schritt 2 (App Store):** App Store auf dem iPhone öffnen, nach „nordvpn“ suchen, auf das Cloud-Download-Symbol tippen und nach dem Herunterladen auf „OPEN“ tippen. *(4 Tipps)*
*   **Schritt 3 (iPhone App):** Auf dem Onboarding-Bildschirm (**B8**) Datenschutzvereinbarung mit „Accept“ akzeptieren, auf „LOG IN“ tippen, die automatische Browser-Anmeldung auf `nordaccount.com` per Google/E-Mail durchführen. Nach automatischem Rücksprung in die App Mitteilungen erlauben. *(5 Tipps)*
*   **Schritt 4 (iPhone App):** Auf der Startseite (**B9**) im roten ungeschützten Zustand auf den großen blauen Button „SCHNELL VERBINDEN“ (*QUICK CONNECT*) tippen. *(1 Tipp)*
*   **Schritt 5 (iPhone App):** Den In-App-Hinweis „Wir benötigen deine Erlaubnis...“ mit „VERSTANDEN“ bestätigen. Es öffnet sich die iOS-Systemmeldung „„NordVPN“ möchte VPN-Konfigurationen hinzufügen“ -> auf „Allow“ tippen und den 6-stelligen iPhone-Passcode eingeben. *(3 Tipps)*
*   **Schritt 6 (iPhone App):** Der Statusbalken oben in der App färbt sich grün und zeigt „Verbunden mit Germany #1078“. Das VPN ist aktiv. *(0 Tipps)*
*   *Gesamtzahl der Tipps/Aktionen:* **ca. 23 Interaktionen**.
*   *Belege:* Video 17 (00:06–02:24), Video 20 (00:20–02:00), Video 21 (00:10–02:10), Video 33 (00:06–01:43), Video 36 (10:58–13:04).

### Weg 4: ExpressVPN Onboarding & Erstverbindung
*Zweck: Start einer Testphase oder Anmeldung und Auslösung einer Schnellverbindung mit Standort-Einsicht.*
*   **Schritt 1 (iPhone App):** Nach Installation der App diese öffnen. Auf dem ersten Bildschirm (**B12**) auf „Sign In“ (*Anmelden*) tippen, E-Mail und Passwort eintragen und auf „Sign In“ tippen. *(4 Tipps)*
*   **Schritt 2 (iPhone App):** Die Datenschutzvereinbarung („How ExpressVPN Protects Privacy“) durch Klick auf „Agree and Continue“ bestätigen. *(1 Tipp)*
*   **Schritt 3 (iPhone App):** Auf dem Bildschirm „Set Up Your VPN“ auf „Continue“ tippen. Das iOS-System-Pop-up „“ExpressVPN” Would Like to Add VPN Configurations“ mit „Allow“ bestätigen und den iPhone-Code zur Verifizierung eingeben. *(3 Tipps)*
*   **Schritt 4 (iPhone App):** Auf dem Mitteilungs-Screen auf „OK“ tippen und im iOS-Systemdialog Mitteilungen erlauben. Auf dem Diagnose-Screen auf „No Thanks“ tippen. *(3 Tipps)*
*   **Schritt 5 (iPhone App):** Der unverbundene rote Hauptbildschirm (**B13**) wird geladen. Tippen auf den großen grauen Power-Button in der Mitte. *(1 Tipp)*
*   **Schritt 6 (iPhone App):** Die App färbt sich komplett grün, zeigt „Connected“ an und blendet die neue IP-Adresse sowie Browser-Shortcuts am unteren Rand ein. *(0 Tipps)*
*   *Gesamtzahl der Tipps/Aktionen:* **ca. 12 Interaktionen**.
*   *Belege:* Video 37 (00:25–01:11), Video 38 (00:50–02:13), Video 39 (01:14–02:13).

### Weg 5: Surfshark Ersteinrichtung, Auto-Connect & Kill-Switch unter iOS
*Zweck: Einrichtung der Surfshark-App mit direkter Aktivierung wichtiger Sicherheitsmechanismen für den Alltag.*
*   **Schritt 1 (iPhone App):** Nach Installation die App öffnen. Den Datenschutz-Bildschirm (**B16**) mit „Agree & Continue“ bestätigen. Im Willkommensscreen auf „Existing user? Log in“ tippen, E-Mail und Passwort eingeben und auf „Log in“ tippen. *(5 Tipps)*
*   **Schritt 2 (iPhone App):** Auf dem Screen „We need your permission...“ auf „Continue“ tippen. Den iOS-Systemdialog für VPN-Konfigurationen mit „Allow“ zulassen und den iPhone-Passcode eingeben. *(3 Tipps)*
*   **Schritt 3 (iPhone App):** Die lila-blaue Startseite (**B17**) wird geladen. Unten rechts in der Menüleiste auf das Zahnrad-Symbol „Settings“ tippen, danach im Menü auf „VPN settings“ tippen (**B19**). *(2 Tipps)*
*   **Schritt 4 (iPhone App):** In den VPN settings den Schalter bei „Kill switch“ antippen, um ihn zu aktivieren (wird grün). Ebenso den Schalter „CleanWeb“ aktivieren. *(2 Tipps)*
*   **Schritt 5 (iPhone App):** Den Menüpunkt „Auto-connect“ anklicken, den dortigen Schalter aktivieren und im Menü auf „Always“ (Immer) stellen. *(3 Tipps)*
*   **Schritt 6 (iPhone App):** Zurück zur Startseite: Unten links auf den Reiter „Surfshark“ tippen und auf den grünen Button „Connect“ tippen. Die App zeigt eine Prozent-Ladeanimation und wechselt nach erfolgreichen 100 % auf Grün mit dem Status „CONNECTED“. *(2 Tipps)*
*   *Gesamtzahl der Tipps/Aktionen:* **ca. 17 Interaktionen**.
*   *Belege:* Video 52 (00:33–02:54), Video 53 (00:18–01:43), Video 54 (00:43–02:38), Video 56 (00:28–02:45).

---

## Widersprüche in den Videos

Bei der Auswertung der Video-Transkripte wurden folgende programm- und designrelevante Widersprüche identifiziert:

1.  **NordVPN Menüleiste & Navigation (Design-Evolution):**
    *   *Älterer Zustand (Video 18, 00:50):* Die App besitzt keine untere Menüleiste (Tab-Bar). Die Navigation zu den Einstellungen erfolgt ausschließlich über ein kleines Zahnrad-Symbol oben rechts auf der Startseite.
    *   *Neuerer Zustand (Video 20, 02:10 / Video 33, 01:50):* Die App besitzt am unteren Bildschirmrand eine permanente **4-Reiter-Menüleiste** (VPN/Weltkugel, Shield/Threat Protection, Meshnet, Profile).
    *   *Bewertung:* Die neuere Fassung (Reiterleiste am unteren Rand) gilt vor der älteren. Eine eigene App-Entwicklung sollte dieser moderneren Struktur folgen.
2.  **Surfshark Anzahl der Menüreiter:**
    *   *Fassung A (Video 52, 01:18 / Video 54, 01:05):* Die Menüleiste am unteren Bildschirmrand hat **4 Reiter** (Surfshark/VPN, Locations, Features/One, Settings).
    *   *Fassung B (Video 55, 00:40):* Die Menüleiste besitzt **5 Reiter** (VPN, Alert, Antivirus, Alternative ID, Settings).
    *   *Bewertung:* Dies stellt eine funktionale Erweiterung dar. Je nach Lizenzmodell (reines VPN vs. All-in-One-Security-Suite) variiert die Menüleiste. Für ein reines VPN-Projekt ist die 4-Reiter-Variante (V52/V54) maßgeblich.
3.  **ExpressVPN Split-Tunneling unter macOS:**
    *   *Aussage 1 (Video 46, 08:08):* Der Sprecher erklärt, dass Split-Tunneling für macOS in der neuesten Software-Version wieder vollumfänglich verfügbar ist.
    *   *Aussage 2 (Video 46, 10:07):* Im Fazit desselben Videos äußert er kritisch: „And if you are on Mac OS and want split tunneling then you might feel a little bit left out“ (impliziert Einschränkungen oder Nicht-Unterstützung).
    *   *Bewertung:* Diese Aussage ist widersprüchlich. Für die eigene App-Entwicklung unter iOS/macOS bedeutet dies, dass Split-Tunneling auf Apple-Plattformen technisch instabil oder stark reglementiert ist und mit Vorsicht geplant werden muss.
4.  **ExpressVPN Preisgestaltung:**
    *   Die monatlichen Effektivpreise bei langlaufenden Tarifen weichen stark voneinander ab: In Video 44 (12:56) wird ein 2-Jahres-Plan für $4.99/Monat beworben, während Video 42 (00:26) denselben Tarif für $2.44/Monat ausweist. Dies ist auf wechselnde Aktions-Kampagnen (z. B. Black Friday) zurückzuführen.

---

## Lücken (Nicht gezeigte Bildschirme)

Folgende für die vollständige Programmierung und den Betrieb notwendige Bildschirme werden in keinem der ausgewerteten Videos gezeigt und müssen im Rahmen des UI-Designs eigenständig konzipiert werden:

1.  **Der Registrierungsprozess des MyFRITZ!-Kontos:** In den FRITZ!Box-Videos wird das MyFRITZ!-Konto stets als „bereits aktiv und mit grünem Statuspunkt versehen“ vorausgesetzt. Die tatsächliche Eingabemaske, E-Mail-Bestätigung und DDNS-Registrierung auf dem Router wird ausgespart.
2.  **Passwort-Zurücksetzen-Ablauf (Forgot Password):** Obwohl in den Login-Bildschirmen (z. B. Surfshark B16, NordVPN B8) immer der Link „Passwort vergessen“ zu sehen ist, wird der anschließende Flow (E-Mail-Anforderung, Code-Eingabe, Passwort-Neuvergabe) in keinem Video demonstriert.
3.  **Die Kreditkarten- / Bezahl-Eingabeformulare:** Auf den Bezahlseiten im Browser werden zwar die Preisstufen und Buttons für Zahlungsmethoden (PayPal, Kreditkarte, Krypto) gezeigt, die eigentliche sensible Dateneingabemaske wird jedoch aus Sicherheitsgründen in allen Testberichten übersprungen.
4.  **Fehlerszenarien bei abgewiesenen iOS-Sicherheitsrechten:** Kein Video zeigt, was passiert, wenn ein Nutzer im iOS-Systemdialog „VPN-Konfiguration hinzufügen“ auf „Don't Allow“ (Nicht zulassen) tippt. Der anschließende Fehlerbehebungs-Bildschirm der Apps (z. B. eine Aufforderung, es manuell in den iOS-Einstellungen zu aktivieren) wird nicht visualisiert.
5.  **Profil-Bearbeitung im Detail:** Die Bildschirme zur Änderung der eigenen Benutzerdaten (E-Mail-Adresse ändern, Rechnungsadresse anpassen, Zwei-Faktor-Authentisierung für das Nord- oder Express-Konto aktivieren) werden in den Videos komplett ausgespart.

# Leitbild aus Videos: Heimtunnel

Grundlage: 31 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:15 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die zusammenfassende, sachliche Leitbild-Beschreibung auf Basis der vorliegenden Video-Auswertungen für das App-Projekt **Heimtunnel** (Ablage unter `docs/leitbild/videos/Heimtunnel/`).

---

## Kurzurteil
Die Auswertungen zeigen eine deutliche Kluft zwischen der manuellen Einrichtung nativer VPN-Verbindungen und der Nutzung kommerzieller, hochgradig optimierter Client-Apps. Während die manuelle Konfiguration von IPSec oder der Apple-Profil-Dateien technisch unerfahrene Nutzer vor massive Hürden stellt, setzen moderne Clients auf intuitive Ein-Klick-Verbindungen, farbcodiertes Status-Feedback und automatisierte QR-Code-Kopplungen. Für ein erfolgreiches Leitbild der eigenen App müssen komplexe Hintergrundprozesse wie On-Demand-Regeln, Zertifikatsverwaltungen und Subnetz-Prüfungen vollständig automatisiert werden, um dem Anwender ein fehlerfreies und barrierefreies Nutzungserlebnis zu garantieren.

---

## Menüleiste

Die Navigationsstrukturen unterscheiden sich stark zwischen den technischen Protokoll-Clients, der Router-Administration und den kommerziellen VPN-Apps. Widersprüche zwischen den Versionen werden im Anschluss an die Tabelle aufgeführt.

| Position | Name original (Beispiel) | Name deutsch (Übersetzung) | Inhalt / Funktion | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **Obere Kopfzeile** | Settings / WireGuard / + | Einstellungen / WireGuard / Hinzufügen | App-Einstellungen, App-Name, Tunnel über QR-Code/Datei importieren | Video 1, 3, 4, 6 |
| **Vertikal links (Router)** | Übersicht / Internet / Freigaben | Übersicht / Internet / Freigaben | Administration der FRITZ!Box, Navigation zu den VPN-Schnittstellen | Video 3, 5, 8, 10 |
| **Horizontal oben (Router)** | Portfreigaben / DynDNS / VPN (WireGuard) | Portfreigaben / DynDNS / VPN (WireGuard) | Reiter innerhalb der Freigaben-Einstellungen der FRITZ!Box | Video 3, 5, 8 |
| **Horizontal unten (iOS)** | Weltkugel / Schild / Netzwerk / Person | Weltkugel / Bedrohungsschutz / Meshnet / Profil | Hauptnavigation des kommerziellen Clients (neuere Versionen) | Video 20, 33 |
| **Horizontal unten (iOS)** | Weltkugel / Meshnet / Profile | Weltkugel / Meshnet / Profil | Reduzierte Hauptnavigation (Alternative in neuerer Version) | Video 36 |
| **Vertikal links (Desktop)** | Map / Threat Protection Pro / Meshnet / Settings | Karte / Bedrohungsschutz / Meshnet / Einstellungen | Navigation des Desktop-Clients (Windows/macOS) | Video 23, 29, 31, 32 |
| **Obere Kopfzeile (iOS)** | Hamburger-Menü / Power-Button | Menü / Verbindungs-Knopf | ExpressVPN: Einzige Navigationselemente auf der Startseite | Video 37 |

### Widersprüche und Abweichungen der Menüleiste:
* **Fehlen der Menüleiste in älteren Versionen:** In Video 18 (Zeitmarke 00:50) wird die iOS-Version 4.4.1 gezeigt, die *keine* untere Navigationsleiste besitzt; die Navigation erfolgt hier rein über ein Zahnrad-Symbol oben rechts. Neuere Versionen (v9.43.0 in Video 20 bei 02:10 und Video 36 bei 13:20) nutzen standardmäßig die horizontale Tab-Bar unten mit 3 bzw. 4 Symbolen.
* **Abweichende Tab-Zahl bei gleicher App-Version:** Obwohl Video 20 und Video 36 beide die Version 9.43.0 behandeln, zeigt Video 20 (02:10) 4 Tabs (inkl. Bedrohungsschutz/Schild), während Video 36 (13:20) nur 3 Tabs aufweist.

---

## Startseite (von oben nach unten)

Die Benutzeroberflächen der VPN-Anwendungen weisen wiederkehrende Strukturen auf, die je nach Verbindungszustand variieren:

### 1. WireGuard iOS-Client (V1, V6)
* **Kopfzeile:** Buttons für „Einstellungen“ (links), Titel „WireGuard“ (mittig) und „+“ (rechts).
* **Zentralbereich (Leerraum):** Bei Erstnutzung ein leerer Schirm mit dem Button „Tunnel hinzufügen“.
* **Verbindungsliste:** Nach der Einrichtung eine kompakte Liste der angelegten Tunnel (z. B. „MyVPN“) mit einem Ein-/Aus-Kippschalter auf der rechten Seite.

### 2. Native iOS-Einstellungen (V2, V8, V9, V10, V11)
* **Pfad-Kopfzeile:** „Einstellungen“ -> „Allgemein“ -> „VPN und Geräteverwaltung“.
* **Status-Zeile:** Schieberegler mit Statusanzeige („Nicht verbunden“ / „Verbunden“).
* **Auswahlliste:** Liste der manuell eingetragenen VPN-Profile mit einem blauen Haken neben der aktiven Verbindung.

### 3. Kommerzielle Clients (Beispiel NordVPN) (V17, V19, V20, V21, V27, V33, V34, V36)
* **Status-Banner (ganz oben):** Ein querlaufendes, farbiges Signalbanner. Rot bei Trennung („VPN nicht verbunden“ / V33 bei 01:23) und Grün bei aktiver Verbindung („Verbunden mit...“ / V33 bei 01:32).
* **Such- und Benachrichtigungszeile:** Eingabefeld für Verbindungssuche („Search connection“) mit einem Glocken-Symbol für Systemwarnungen.
* **Interaktive Weltkarte:** Stilisierte 2D-Karte mit Pins für Serverstandorte und einer grünen Verbindungslinie bei aktivem Tunnel.
* **Informationsblatt (Bottom Sheet / Floating Card):** Ein von unten hochziehbares Element, das sich über das untere Drittel schiebt.
  * *Im unverbundenen Zustand:* Rotes Warnsymbol („Du bist ungeschützt“) und ein breiter, blauer Button „SCHNELL VERBINDEN“ (V33 bei 01:23).
  * *Im verbundenen Zustand:* Anzeige des Standorts, der zugewiesenen virtuellen IP-Adresse sowie direkt zugängliche Buttons für „PAUSE“ und „TRENNEN“ (V33 bei 01:32).
  * *Darunter:* Spezialserver-Kategorien und die alphabetisch sortierte Länderliste.

### 4. ExpressVPN iOS-Client (V37)
* **Obere Zeile:** Hamburger-Menü-Symbol oben links.
* **Zentralbereich:** Ein dominanter, kreisrunder Power-Button. Grau bei Inaktivität („Not connected“), leuchtend grün mit farbigem Hintergrund-Fading bei aktiver Verbindung („Connected“).
* **Standort-Selektor:** Ein abgerundetes Dropdown-Feld direkt unter dem Button mit Flaggen-Icon und Ländernamen.
* **Unterer Bereich:** Ein Informationsfeld für redaktionelle Datenschutzhinweise.

---

## Kernabläufe (Schritt für Schritt)

### Ablauf 1: WireGuard-VPN-Einrichtung über FRITZ!Box & Smartphone
Dieser Ablauf zeigt die Kopplung eines Routers mit der mobilen App (Quellen: Video 1, 3, 4, 5, 6).
1. **Router-Login:** PC-Browser öffnen, `fritz.box` (oder Gateway-IP) aufrufen, Passwort eingeben und anmelden. *(ca. 2 Tipps / Klicks)*
2. **Dynamic DNS prüfen:** Menü „Internet“ -> „MyFRITZ!-Konto“ aufrufen und grünen Status der Erreichbarkeit prüfen. *(2 Klicks)*
3. **VPN-Bereich anwählen:** Menü „Internet“ -> „Freigaben“ öffnen und den Reiter „VPN (WireGuard)“ auswählen. *(2 Klicks)*
4. **Verbindung generieren:** Auf „Verbindung hinzufügen“ klicken, Option „Vereinfachte Einrichtung“ oder „Einzelgerät verbinden“ wählen, Namen eingeben und auf „Fertigstellen“ klicken. *(4 Klicks)*
5. **Hardware-Zwei-Faktor-Bestätigung:** Den physischen Bestätigungsschritt am Router durchführen (Taste am Gerät drücken oder Code `*18...` an einem angeschlossenen Telefon wählen) und am PC-Bildschirm mit „OK“ bestätigen. *(1 physischer Druck + 1 Klick)*
6. **QR-Code anzeigen:** Die FRITZ!Box generiert den QR-Code und zeigt diesen auf dem PC-Monitor an. *(0 Klicks)*
7. **Mobil-Import:** WireGuard-App auf dem iPhone öffnen, oben rechts auf „+“ tippen und „Aus QR-Code erstellen“ wählen. *(2 Tipps)*
8. **Code scannen:** Die iPhone-Kamera auf den PC-Bildschirm richten; der QR-Code wird automatisch erfasst. *(0 Tipps)*
9. **Speichern & Autorisieren:** Tunnel benennen und speichern. Den iOS-Systemdialog („"WireGuard" möchte VPN-Konfigurationen hinzufügen“) mit „Erlauben“ bestätigen und den iPhone-Sperrcode eingeben. *(ca. 7 Tipps, inkl. Passcode)*
10. **Aktivierung:** Den Kippschalter neben dem importierten Tunnel auf der Startseite aktivieren. *(1 Tipp)*
* **Zahl der Tipps/Interaktionen:** ca. 18 bis 25 Schritte (je nach 2FA-Methode und Passcode-Eingabe).

---

### Ablauf 2: Natives IPSec-VPN auf dem iPhone einrichten
Dieser Ablauf beschreibt die manuelle Konfiguration ohne Drittanbieter-App (Quellen: Video 2, 8, 9, 10, 11).
1. **Einstellungsmenü öffnen:** Auf dem iPhone „Einstellungen“ -> „Allgemein“ -> „VPN und Geräteverwaltung“ -> „VPN“ aufrufen. *(3 Tipps)*
2. **Formular öffnen:** Auf „VPN hinzufügen...“ tippen. *(1 Tipp)*
3. **Protokoll umstellen:** Auf „Typ“ tippen, von „IKEv2“ auf „IPsec“ wechseln und zurück zur Konfiguration navigieren. *(3 Tipps)*
4. **Zugangsdaten eintragen:** Folgende Felder manuell ausfüllen:
   * *Beschreibung:* Beliebiger Name (z. B. „FritzBox“).
   * *Server:* Die vollständige DynDNS-/MyFRITZ!-Adresse des Routers.
   * *Account:* Der in der FRITZ!Box angelegte VPN-Benutzername.
   * *Passwort:* Das Benutzer-Kennwort.
   * *Gruppenname:* Exakt derselbe Benutzername wie im Feld „Account“ (zwingende FRITZ!Box-Vorgabe).
   * *Shared Secret:* Der lange, kryptische Pre-Shared Key aus den Router-Einstellungen. *(ca. 5 Tipps + erhebliche Tastatureingabe)*
5. **Speichern:** Oben rechts auf „Fertig“ tippen. *(1 Tipp)*
6. **Verbinden:** Den neu erstellten Schieberegler „Status“ nach rechts schieben. *(1 Tipp)*
* **Zahl der Tipps/Interaktionen:** ca. 13 bis 15 Tipps (erfordert fehlerfreies Kopieren/Abtippen langer Zeichenketten).

---

### Ablauf 3: VPN-on-Demand (Automatisches Verbinden) einrichten
Dieser Ablauf regelt die automatische Tunnelsteuerung je nach Netzwerkumgebung (Quellen: Video 6, 7).

#### Variante A: Über die WireGuard-App (V6)
1. In der App auf den Tunnel-Eintrag tippen, um die Details zu öffnen, und oben rechts auf „Bearbeiten“ klicken (erfordert Face-ID). *(2 Tipps)*
2. Nach unten scrollen zum Bereich „Aktivierung auf Wunsch“ („On-Demand“).
3. Die Schalter für „Mobilfunk“ und/oder „WLAN“ aktivieren. *(2 Tipps)*
4. Unter „SSIDs“ Filterregeln definieren (z. B. „Ausgenommen dieser SSIDs“ für das Heimnetzwerk) und SSIDs eintragen. *(3 Tipps + Eingabe)*
5. Oben rechts auf „Sichern“ tippen. *(1 Tipp)*
* **Zahl der Tipps/Interaktionen:** ca. 8 bis 10 Tipps.

#### Variante B: Über Apple Configurator 2 & XML-Profil für IPSec (V7)
1. **Profil erstellen:** Apple Configurator 2 auf macOS öffnen, „Neues Profil“ wählen, Name und Identifier im Reiter „Allgemein“ eintragen. *(ca. 4 Klicks)*
2. **VPN konfigurieren:** Reiter „VPN“ wählen, Verbindungstyp „IPSec“ einstellen, alle Server- und IPSec-Zugangsdaten der FRITZ!Box eintragen und das Profil als `.mobileconfig` speichern. *(ca. 8 Klicks)*
3. **XML editieren:** Die Datei in einem Texteditor öffnen und vor dem schließenden `</dict>`-Tag den On-Demand-Codeblock einfügen. SSIDs des Heim-WLANs für die Aktion `Disconnect` eintragen, fremde SSIDs auf `Connect` und das Interface `Cellular` auf `Disconnect` (zur Dateneinsparung) konfigurieren. *(Tastatureingabe)*
4. **Übertragung:** Datei per AirDrop an das iPhone senden. *(2 Klicks)*
5. **Installation:** In den iOS-Einstellungen auf „Profil geladen“ tippen und die Installation des Profils manuell bestätigen und autorisieren. *(3 Tipps)*
* **Zahl der Tipps/Interaktionen:** ca. 17 bis 20 Schritte (sehr hohe technische Hürde durch Code-Editierung).

---

### Ablauf 4: Meshnet-Dateitransfer (iPhone zu PC)
Dieser Ablauf ermöglicht den direkten Datenaustausch über einen verschlüsselten Tunnel (Quellen: Video 23, 36).
1. **Voraussetzung prüfen (Widerspruch siehe unten):** Die automatische Verbindung („Auto-connect“) muss auf beiden Geräten deaktiviert sein (V36 bei 14:31).
2. **Meshnet aktivieren:** Auf dem PC in der linken Menüleiste und auf dem iPhone im Profil-Reiter die Funktion „Meshnet“ aktivieren. Beide Geräte erhalten einen eindeutigen Namen (z. B. `...-himalayas.nord`). *(ca. 4 Tipps)*
3. **Transfer starten:** In der mobilen App auf „Share files“ -> „Photos“ oder „Files“ tippen, die gewünschte Datei auswählen und hinzufügen. *(3 Tipps)*
4. **Zielgerät wählen:** Das registrierte Zielgerät des PCs in der Liste auswählen und auf „Send“ tippen. *(2 Tipps)*
5. **Empfang bestätigen:** Auf dem PC das Pop-up-Fenster der eingehenden Übertragung öffnen, überprüfen und mit „Accept“ bestätigen. *(2 Klicks)*
* **Zahl der Tipps/Interaktionen:** ca. 11 bis 12 Schritte.

---

## Weitere Bildschirme

*   **Länderblatt / Serverauswahl auf der Karte (V20, V21, V22, V27):** Zeigt eine interaktive Landkarte. Durch Hineinzoomen lösen sich Server-Sammler in präzise Städte-Pins (z. B. Dallas, Atlanta) auf. Das Antippen eines Pins öffnet eine Detailkarte von unten („Bottom Sheet“), die den Städtenamen, die Serveranzahl und einen direkten Wechsel-Button („Zu Dallas wechseln“) anzeigt.
*   **Bedrohungs-Dashboard (Threat Protection) (V23, V25, V29, V30, V31):** Eine Sektion mit drei Schaltern („Anti-Malware“, „Erweiterter Browserschutz“, „Werbe- und Tracker-Blocker“). Nach der Aktivierung läuft die Funktion passiv im Hintergrund (auch ohne aktives VPN) und zeigt Statistiken über blockierte Gefahren und Tracker an.
*   **Log-Ansicht / Verbindungsprotokoll (V1, V3):** Ein technischer Bildschirm in den Einstellungen, der ein fortlaufendes Textprotokoll der Handshakes und Verbindungsversuche anzeigt. Dient der Diagnose bei Verbindungsproblemen.
*   **Profil-Statusseite (V20, V36):** Zeigt die E-Mail-Adresse des Nutzers, das genaue Ablaufdatum des Abonnements, einen prozentualen „Security Score“ (Sicherheits-Score) sowie Direktlinks für Freunde-Referrals, Support-Kontakte und Multifaktor-Authentifizierung.

---

## Einstieg und Bezahlseite

Die Integration von Kaufschranken und Tarifen ist bei kommerziellen Anbietern streng reglementiert, während Heimnetz-Lösungen vollständig kostenfrei arbeiten.

### 1. Zeitpunkt der Paywall-Anzeige
* **Web-First (Standard):** Der Kauf wird fast ausnahmslos vor dem Download der App auf einer mobilen Webseite abgewickelt, um die App-Store-Provisionen zu umgehen (V17, V19, V20, V33, V34, V36).
* **Harte In-App-Paywall:** Bei Konten ohne aktives Abonnement öffnet sich die Bezahlseite sofort, wenn der Nutzer versucht, den primären Verbindungs-Button („Sicherung meiner Verbindung“) auf der Startseite zu drücken (V22 bei 01:21).
* **Direkt-Einstieg:** ExpressVPN bietet die Paywall unmittelbar beim ersten App-Start auf dem Splash-Screen über den Button „Start 7-Day Free Trial“ an (V37 bei 00:25).

### 2. Tarife und Preise
Die Abrechnung erfolgt in verschiedenen Währungen, meistens basierend auf einem rabattierten 2-Jahres-Modell (alle Preise exklusive landesspezifischer Mehrwertsteuer; Hinweis „VAT may apply“ / „Ggf. fällt MwSt. an“ auf allen Bezahlseiten):

* **2-Jahres-Pläne (Zahlungsweise einmalig im Voraus):**
  * *Basic / Basis:* £2.31 bis £2.69 / Monat (V23, V25) bzw. 3,09 € / Monat (V19, V33, V34) oder $3.09 bis $3.39 / Monat (V31, V36). Gesamtpreis für ca. 24–27 Monate: ca. 64,56 £ / 83,43 € / 88,14 $.
  * *Plus (inkl. Passwortmanager):* £2.99 bis £3.49 / Monat (V23) bzw. 3,99 € / Monat (V19, V34) oder $3.99 bis $4.39 / Monat (V31, V36). Gesamtpreis: ca. 83,76 £ / 107,73 € / 114,14 $.
  * *Complete / Ultimativ (inkl. Cloud-Speicher):* £4.62 bis £5.39 / Monat (V23) bzw. 6,49 € / Monat (V34) oder $4.89 bis $5.39 / Monat (V31, V32, V36). Gesamtpreis: ca. 129,36 £ / 134,73 € / 140,14 $.
  * *Prime (inkl. Identitätsschutz):* $6.89 / Monat (Gesamt: $186.03) (V32).
* **1-Jahres-Pläne (V34):** Basis: 4,99 € / Monat | Plus: 5,99 € / Monat | Ultimativ: 8,49 € / Monat.
* **1-Monats-Pläne (V32, V34):** Basis: 12,99 € / $12.99 | Plus: 13,99 € / $13.99 | Complete: 16,49 € / $14.99.
* **Regionalspezifische Tarife (Indien, V22):** Jährlicher Basic-Plan für ₹4.200,00 (reduziert von ₹11.400,00), monatliche Option für ₹350,00.

### 3. Testzeiträume und Gratis-Grenzen
* **Kostenlose Testphase:** ExpressVPN bietet eine echte „7-Day Free Trial“ (7 Tage kostenlose Testversion) direkt in der iOS-App an (V37). NordVPN bietet in der App *keine* kostenlose Testphase und *keine* dauerhafte Gratis-Grenze (V19, V36).
* **Geld-zurück-Garantie:** Alle kommerziellen Tarife werben mit einer „30-day money-back guarantee“ (30-Tage-Geld-zurück-Garantie) (V17, V18, V23, V24, V30, V34, V36). Der Refund ist unkompliziert per Mausklick direkt im Web-Dashboard („Billing History“) oder über den Live-Support-Chat beantragbar (V23 bei 04:12, V34 bei 02:51).
* **Ausnahme Meshnet:** Das Meshnet-Feature zur Geräte-Kopplung ist dauerhaft für alle Nutzer komplett kostenlos nutzbar (V33 bei 01:34, V36).

---

## Stärken und Beschwerden laut Videos

Die Auswertung der Reviews und Tutorials offenbart klare qualitative Stärken, aber auch erhebliche technische Hürden und funktionale Widersprüche:

### 1. Technische Stärken
* **Automatisierung der iOS-Profileinrichtung:** Die automatische Übertragung der VPN-Konfiguration in die iOS-Systemeinstellungen per API-Trigger (V18 bei 02:22, V20, V37) erspart dem Nutzer manuelle Fehleingaben.
* **Echtzeit-Sicherheits-Status:** Der visuelle Farbwechsel des Statusbalkens auf der Startseite (Rot = ungeschützt, Grün = verbunden) bietet sofortige Klarheit (V17, V20, V33).
* **Schnittstellenfreie Dateiübertragung:** Meshnet überwindet die Betriebssystem-Grenzen zwischen Apple- und Windows-Geräten ohne räumliche Distanzlimits und ohne Bluetooth-Zwang (V23, V36).
* **Minimale Geschwindigkeitsverluste:** Moderne, auf WireGuard basierende Protokolle (wie „NordLynx“) weisen im Speedtest extrem geringe Einbußen von lediglich 2,9 % bis 15 % auf (V23 bei 01:56, V29, V34).

### 2. Technische Beschwerden & Stolpersteine
* **Die physische 2FA-Hürde:** Beim Anlegen von VPN-Tunneln auf Routern zwingt die FRITZ!Box den Nutzer, den digitalen Ablauf zu unterbrechen, um physisch eine Taste am Router zu drücken oder einen Telefoncode zu wählen (V3, V4, V5, V6, V7, V9, V11).
* **Einmalige Anzeige von Konfigurationsschlüsseln:** FRITZ!OS zeigt QR-Codes und `.conf`-Dateien aus Sicherheitsgründen nur ein einziges Mal beim Erstellen an. Verpasst der Nutzer den Download oder den Scan, muss die Verbindung gelöscht und neu angelegt werden (V3, V5 bei 03:24).
* **Der Subnetz-Konflikt:** Nutzen das Heimnetzwerk und das Gast-WLAN (z. B. im Hotel oder bei Freunden) dieselbe Standard-IP-Range (`192.168.178.x`), schlägt der VPN-Tunnelaufbau fehl. Der Nutzer muss vorab sein heimisches Subnetz umständlich auf z. B. `192.168.188.x` ändern (V10 bei 01:44).
* **Fehlende Übersetzung der Ortssuche:** Im deutschsprachigen NordVPN-Client müssen Ländernamen zwingend auf Englisch eingegeben werden (z. B. „Austria“ statt „Österreich“), da die Suche lokalisierte Begriffe nicht verarbeitet (V34 bei 05:09).
* **RDP-Verbindungsabbruch:** Wird ein VPN innerhalb einer Remote-Desktop-VM aktiviert, bricht die RDP-Verbindung aufgrund des IP-Wechsels sofort ab (V3 bei 08:11).

### 3. Funktionale Widersprüche in den Videos
* **Widerspruch: Funktionseinschränkung durch Auto-Connect:** 
  * *Video 36 (Zeitmarke 14:31):* Hier wird explizit gewarnt, dass Meshnet *nicht* aktiviert werden kann, solange die Funktion „Auto-connect“ eingeschaltet ist. Die App blockiert den Vorgang mit einer Fehlermeldung.
  * *Video 23 (09:03) & Video 30 (02:58):* Zeigen die Einrichtung von Meshnet als reibungslos und erwähnen diesen fatalen Konflikt mit der automatischen Verbindung mit keinem Wort.
* **Widerspruch: Empfehlung für „Vertrauenswürdige WLANs“:**
  * *Video 18 (01:49):* Der Sprecher rät ausdrücklich davon ab, das eigene Heim-WLAN auf die Ausnahmeliste („Trusted Wi-Fi“) zu setzen, da Daten im Heimnetz ebenfalls verschlüsselt sein sollten.
  * *Video 20 (02:19) & Video 36 (13:28):* Präsentieren das Feature als dringend empfohlene Komfort-Funktion, um Akku und Bandbreite zu sparen, wenn man sich ohnehin im geschützten Heimnetz befindet.
* **Widerspruch: Bedrohungsschutz als Antivirus-Ersatz:**
  * *Video 30 (02:47) & Video 31 (01:31):* Beschreiben den Bedrohungsschutz Pro als vollwertige Sicherheitsbarriere, die Dateien wie ein Virenscanner scannt.
  * *Video 23 (09:55):* Offenbart eine erhebliche Schwachstelle. Der Bedrohungsschutz übersah im realen Test eine schädliche `.exe`-Datei (`vtclocks.exe` bei 10:21) und ist laut Hersteller-FAQ kein vollwertiger Antivirus-Ersatz.

---

## Empfehlungen für unsere App

Für die Konzeption unserer eigenen VPN-App **Heimtunnel** sollten folgende Gestaltungsrichtlinien definiert werden:

1. **Geführtes „Permission Priming“ für iOS-Systemberechtigungen:** Da die Installation von VPN-Profilen unter iOS zwingend eine Systemfreigabe und die Eingabe des Geräte-Passcodes erfordert, schalten wir einen eigenen, visuell ansprechenden Erklär-Screen vor. Dieser bereitet den Nutzer verständlich auf den kommenden System-Dialog vor, um die Abbruchquote zu minimieren.
2. **Automatisierte Subnetz-Konflikt-Diagnose:** Unsere App liest das lokale Subnetz des aktuellen WLANs aus. Stellt sie fest, dass das Heimnetzwerk auf der Standard-IP `192.168.178.1` läuft und somit anfällig für Überschneidungen im Hotel-WLAN ist, warnt sie den Nutzer proaktiv und liefert eine verständliche Anleitung zur präventiven IP-Adressänderung im Router.
3. **Lokalisierte, fehlertolerante Suchfunktion:** Wir implementieren eine intelligente Suche für Server und Standorte, die sowohl deutsche als auch englische Ländernamen, gängige Tippfehler und Länder-Kürzel (z. B. „Österreich“, „Austria“, „AT“, „USA“, „US“) gleichermaßen verarbeitet.
4. **Schutz vor dem „Einmal-Anzeige-Verlust“:** Da Router-Zertifikate und QR-Codes nach dem Schließen des Erstellungsfensters gelöscht werden, speichert unsere App importierte Profile sofort sicher im iOS-Schlüsselbund (Keychain) ab und warnt den Nutzer vor dem Löschen explizit vor dem unwiderruflichen Verlust der Zugangsdaten.
5. **Zeitgesteuertes Pausieren statt hartem Disconnect:** Um zu verhindern, dass Nutzer das VPN dauerhaft ausschalten und danach vergessen, den Schutz wieder zu aktivieren, führen wir eine Pausenfunktion (z. B. für 5 Minuten, 30 Minuten, 1 Stunde) ein. Nach Ablauf der Zeit reaktiviert sich der Tunnel automatisch im Hintergrund.
6. **Automatisierte On-Demand-WLAN-Erkennung:** Wir verzichten auf die komplexe manuelle Erstellung von XML-Profilen. Der Nutzer kann das aktuell verbundene WLAN-Netzwerk mit einem einzigen Tippen auf einer „Whitelist“ als vertrauenswürdig markieren, woraufhin sich der VPN-Tunnel zu Hause schlafen legt und in öffentlichen Netzen automatisch aufweckt.
7. **Konfliktfreie Feature-Kopplung (Self-Healing-UI):** Sollten sich zwei aktivierte Funktionen in unserer App gegenseitig ausschließen (wie im Konkurrenzbeispiel Auto-Connect und Meshnet), blockieren wir den Nutzer nicht mit einer Fehlermeldung. Die App deaktiviert die kollidierende Funktion automatisch im Hintergrund oder bietet einen direkten „Jetzt beheben“-Aktionsknopf im selben Screen an.

---

## Lücken

Die analysierten Video-Transkripte lassen trotz ihrer Detailtiefe einige wesentliche Fragen offen, die für die App-Entwicklung von Relevanz sind:

* **Sichere lokale Schlüsselaufbewahrung:** Kein Video zeigt oder erklärt, wie die sensiblen privaten Schlüssel (Private Keys) der WireGuard-Konfigurationen oder die IPSec-Shared-Secrets verschlüsselt im Speicher des Smartphones (z. B. via iOS Keychain) abgelegt werden.
* **Alternative Router-Hersteller:** Die Anleitungen zur Heimnetzwerk-Kopplung beziehen sich ausnahmslos auf AVM FRITZ!Box-Modelle. Es fehlen jegliche Daten zur Einrichtung und Kompatibilität mit Routern anderer großer Hersteller (z. B. ASUS, Netgear, TP-Link).
* **Verhalten unter IPv6 und Dual-Stack-Lite:** Es wird in keinem der Tutorials demonstriert, wie sich die Tunnelverbindungen verhalten, wenn der heimische Router über einen reinen IPv6-Anschluss oder DS-Lite (ohne eigene öffentliche IPv4-Adresse) angebunden ist.
* **In-App-Abrechnungsprozess:** Die technische Einbindung des Bezahlvorgangs direkt über Apples In-App-Käufe (App-Store-Billing) wird ausgespart. Die Videos zeigen entweder die Registrierung über externe Webseiten im Browser oder überspringen den Bezahlvorgang durch die Verwendung von bereits aktiven Test-Accounts.

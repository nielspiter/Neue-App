# Leitbild aus Videos: Heimtunnel

Grundlage: 53 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:31 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

This is a generated system response.

---

# Leitbild-Beschreibung: VPN & Heimtunnel-App

## Kurzurteil
Die Auswertungen der VPN-Rundgänge zeigen eine deutliche technologische Weiterentwicklung von komplexen, fehleranfälligen IPSec-Konfigurationen hin zu modernen, nutzerfreundlichen WireGuard-Verbindungen mittels QR-Code-Kopplung. Etablierte kommerzielle Anbieter setzen auf eine radikal vereinfachte Ein-Klick-Bedienung mit direktem farblichen Status-Feedback (Rot für ungeschützt, Grün für geschützt) und integrieren zunehmend automatisierte On-Demand-Regeln für Mobilfunk und vertrauenswürdige WLAN-Netze. Für ein zeitgemäßes App-Design erweisen sich vorschaltbare Erklär-Screens vor Systemfreigaben, eine zeitgesteuerte Pause-Funktion sowie ein integrierter Kill Switch als wesentliche Qualitätskriterien.

---

## Menüleiste

Die Navigationsstrukturen unterscheiden sich stark zwischen rein funktionellen Open-Source-Clients, nativen OS-Einstellungen und kommerziellen VPN-Suiten. Aufgrund von Versionsaktualisierungen weichen die Menüleisten innerhalb der Apps voneinander ab (neuere Fassungen gelten als maßgeblich).

| Position | Name original | deutsch | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **Kopfzeile (WireGuard iOS)** | Settings (links)<br>WireGuard (Mitte)<br>+ (rechts) | Einstellungen<br>WireGuard (Titel)<br>Hinzufügen | Navigations-Kopfzeile; enthält App-Einstellungen, den Titel und die Option, neue Tunnel (z. B. via QR-Code) hinzuzufügen. | Video 1 (04:08), Video 6 (02:10) |
| **Kopfzeile (Fritz!Box Web-GUI)** | Übersicht, Internet, Telefonie, Heimnetz, WLAN, Smart Home, System, Diagnose, Assistenten | Übersicht, Internet, Telefonie, Heimnetz, WLAN, Smart Home, System, Diagnose, Assistenten | Vertikales Hauptmenü am linken Rand des Web-Interfaces zur Administration des Routers. | Video 3 (02:43), Video 5 (00:15), Video 8 (01:17) |
| **Reiter (Fritz!Box Internet > Freigaben)** | Portfreigaben, FRITZ!Box-Dienste, DynDNS, VPN (IPSec), VPN (WireGuard) | Portfreigaben, FRITZ!Box-Dienste, DynDNS, VPN (IPSec), VPN (WireGuard) | Horizontale Reiter-Navigation zur Verwaltung von Freigaben und VPN-Tunneln. *Hinweis: In älteren Fritz!OS-Versionen existiert nur der Reiter „VPN“.* | Video 3 (03:35), Video 5 (00:21), Video 8 (02:40) |
| **Fußzeile (NordVPN iOS - Ältere Fassung)** | *Keine Reiter* | *Keine Reiter* | Ältere App-Versionen verzichten auf eine Tab-Bar; Einstellungen werden über ein Zahnrad-Symbol oben rechts gesteuert. | Video 18 (00:50), Video 19 (01:18) |
| **Fußzeile (NordVPN iOS - Neuere Fassung)** | Globe/Map (1), Shield (2), Meshnet/Chart (3), Profile (4) | Karte (1), Schutz (2), Meshnet/Statistik (3), Profil (4) | Horizontale Symbol-Leiste am unteren Bildschirmrand zur Steuerung der Kernbereiche der App (v9.43.0). | Video 17 (01:56), Video 20 (02:10), Video 33 (01:50), Video 36 (13:20) |
| **Seitenleiste (NordVPN Desktop)** | VPN, Threat Protection Pro, Meshnet, Dark Web Monitor, Settings | VPN, Bedrohungsschutz Pro, Meshnet, Dark Web Monitor, Einstellungen | Vertikale Symbolleiste am linken Rand des Desktop-Clients für den schnellen Funktionswechsel. | Video 29 (02:43), Video 31 (03:36), Video 34 (10:13) |
| **Fußzeile (ExpressVPN iOS)** | *Keine Reiter* | *Keine Reiter* | Mobil-App verzichtet vollständig auf untere Tabs; Steuerung erfolgt über ein Hamburger-Menü oben links. | Video 37 (01:07), Video 38 (03:04) |
| **Reiter (ExpressVPN Desktop Settings)** | General, Account, Advanced Protection, Protocol, Shortcuts, Browsers, Other | Allgemein, Konto, Erweiterter Schutz, Protokoll, Verknüpfungen, Browser, Andere | Horizontale Registerkarten im detaillierten Einstellungsmenü des Clients. | Video 44 (02:06), Video 51 (02:02) |
| **Fußzeile (Surfshark iOS - Ältere Fassung v2.7.0)** | Surfshark, Locations, Features, Settings | Surfshark, Standorte, Funktionen, Einstellungen | Vier Reiter am unteren Rand zur Navigation zwischen Status, Servern, Blockern und App-Optionen. | Video 52 (01:18), Video 54 (01:05) |
| **Fußzeile (Surfshark iOS - Neuere Fassung v3.1.0)** | VPN, Alternative ID, Products/One, Settings | VPN, Alternative ID, Produkte/One, Einstellungen | Konsolidierte Tab-Struktur zur Integration erweiterter Schutzdienste (v3.1.0). | Video 55 (00:40), Video 56 (01:25), Video 58 (01:05) |
| **Reiter (Surfshark Serverliste)** | Locations, Static IP, MultiHop, Dedicated IP | Standorte, Statische IP, MultiHop, Dedizierte IP | Horizontale Reiter über der Länderliste zur Auswahl spezifischer Routing- und Server-Typen. | Video 57 (01:58), Video 58 (00:07), Video 63 (00:00) |

---

## Startseite (von oben nach unten)

### 1. Offene WireGuard iOS-App (Video 1, Video 6)
*   **Kopfzeile:** Top-Bar mit „Einstellungen“ (Zahnrad/Text links), App-Titel „WireGuard“ (mittig) und „+“-Symbol (rechts) zum Hinzufügen von Tunneln.
*   **Mittelbereich (Onboarding-Zustand):** Leere Fläche mit einem zentralen, blauen Interaktionsknopf „Tunnel hinzufügen“ („Add tunnel“).
*   **Mittelbereich (Eingerichteter Zustand):** Liste aller installierten VPN-Tunnel-Konfigurationen (z. B. „MyVPN“) mit einem Ein-/Aus-Kippschalter auf der rechten Seite.

### 2. NordVPN iOS-App – Neuere Fassung (Video 20, Video 33, Video 36)
*   **Statusbalken (ganz oben):** Großflächiges, farbiges Banner. Im getrennten Zustand dunkelrot mit dem Text „VPN nicht verbunden“ („VPN not connected“). Im verbundenen Zustand hellgrün mit dem Text „Verbunden mit [Ländervorwahl/Server-ID]“ (z. B. „Connected to Austria #137“).
*   **Suchzeile:** Eingabefeld „Verbindung suchen“ („Search connection“) mit Lupensymbol links und Glockensymbol (Benachrichtigungen) rechts.
*   **Kartenbereich:** Interaktive, zoombare Weltkarte im flachen 2D-Design mit blauen Pins für Serverstandorte und einem grünen Punkt für den aktiven Server.
*   **Bottom Sheet (schwebende, hochziehbare Statuskarte):**
    *   *Unverbunden:* Rotes Warnsymbol mit dem Text „Du bist ungeschützt“ („You're unprotected“) und ein breiter, blauer Button „SCHNELL VERBINDEN“ („QUICK CONNECT“).
    *   *Verbunden:* Länderflagge mit Serverbezeichnung, vergebener IP-Adresse (z. B. „IP address: 212.183.41.55“) sowie den Schaltflächen „PAUSE“ und „TRENNEN“ („DISCONNECT“). Darunter eine Daumen-Feedback-Skala.
*   **Schnittstellen-Liste:** Direktzugriffe auf „Geräte“ und „Spezialserver“.
*   **Länderliste:** Überschrift „LÄNDER DURCHSUCHEN“ („BROWSE COUNTRIES“) mit Sortierfunktion „A-Z“ und alphabetischer Auflistung inklusive Nationalflaggen.

### 3. ExpressVPN iOS-App (Video 37, Video 38)
*   **Kopfzeile:** Hamburger-Menü-Symbol (links) und Markenname „ExpressVPN“ (mittig).
*   **Zentraler Bereich:** Sehr großer, kreisrunder Ein-/Ausschaltknopf (Power-Button) mit Standby-Symbol. Der Hintergrund der App ist rot/orange im inaktiven Zustand (Statustext „Not connected“) und wechselt zu einem leuchtenden Grün-Verlauf bei aktiver Verbindung (Statustext „Connected“).
*   **Standortfeld:** Weißes, abgerundetes Feld mit Landesflagge, Servernamen (z. B. „USA - San Francisco“) und drei Punkten auf der rechten Seite für den Standort-Picker.
*   **Schnellauswahl:** Darunter zwei kleinere Felder nebeneinander: Links „Smart Location“ (Vorschlag) und rechts „Recent Location“ (zuletzt genutzt).
*   **Infokarte (ganz unten):** Ein gelb-grauer Kasten für Newsletter-Anmeldungen, Tipps oder Datenschutz-Anekdoten.

### 4. Surfshark iOS-App – Neuere Fassung (Video 53, Video 56, Video 58)
*   **Kopfzeile:** Surfshark-Logo (weißes S-Symbol) umschlossen von einer kreisförmigen Status-Ladegrafik (oder Glockensymbol rechts für Alerts).
*   **Statusleiste:** Text „Not connected“ (gelb unterlegt: „Your connection is not protected“) bzw. grüner Haken „Connected“ mit live hochzählendem Verbindungs-Timer.
*   **Standort-Auswahlkachel:** Großes Feld mit Landesflagge und Serverbezeichnung (z. B. „Germany - Frankfurt“).
*   **Aktionsknopf:** Großer, breiter grüner Button „Connect“ (im getrennten Zustand) bzw. schwarzer/weißer Button „Disconnect“ (im verbundenen Zustand).
*   **Zuletzt verwendet:** Sektion „Recently used“ mit den letzten Servern.

---

## Kernabläufe

### Ablauf 1: WireGuard-VPN-Einrichtung (Fritz!Box & iPhone)
*Quellen: Video 1, Video 3, Video 4, Video 5, Video 6*

1.  **Fritz!Box-Anmeldung:** Am PC-Browser die Adresse `fritz.box` (oder die IP-Adresse des Standardgateways, z. B. `192.168.178.1`) aufrufen, das Router-Kennwort eingeben und auf „Anmelden“ klicken. *(3–4 Aktionen)*
2.  **Erreichbarkeit prüfen:** Im linken Menü auf `Internet` -> `MyFRITZ!-Konto` klicken und prüfen, ob der Status grün ist, um die dynamische IP-Adressänderung auszugleichen. *(2 Klicks)*
3.  **Schnittstelle öffnen:** Auf `Internet` -> `Freigaben` klicken und oben den Reiter `VPN (WireGuard)` auswählen. *(2 Klicks)*
4.  **Assistenten starten:** Auf die Schaltfläche „Verbindung hinzufügen“ (bzw. „WireGuard®-Verbindung hinzufügen“) klicken. *(1 Klick)*
5.  **Profiltyp wählen:** Die Option „Einzelgerät verbinden“ (vereinfachte Einrichtung) wählen und auf „Weiter“ klicken. *(2 Klicks)*
6.  **Profil benennen:** Ein Textfeld für den Namen ausfüllen (z. B. „Handy-Tunnel“) und auf „Fertigstellen“ klicken. *(2 Aktionen)*
7.  **Zwei-Faktor-Bestätigung (Sicherheits-Hürde):** Die Fritz!Box verlangt eine physische Bestätigung. Entweder an der Router-Hardware eine beliebige Taste drücken oder an einem angeschlossenen Festnetztelefon den angezeigten Code (z. B. `*18322`) wählen. *(1 physische Aktion)*
8.  **QR-Code generieren:** Am PC-Bildschirm im Bestätigungs-Pop-up auf „OK“ klicken, woraufhin die Fritz!Box den QR-Code generiert und anzeigt. *(1 Klick)*
9.  **WireGuard-App öffnen:** Die installierte WireGuard-App auf dem iPhone starten und oben rechts auf das „+“-Symbol tippen. *(2 Taps)*
10. **QR-Code scannen:** Im Menü „Aus QR-Code erstellen“ („Create from QR code“) wählen, die Kamera-Berechtigung erteilen und die iPhone-Kamera auf den PC-Bildschirm richten. Der Code wird automatisch erfasst. *(2 Taps)*
11. **Konfiguration speichern:** Den gescannten Tunnel benennen (z. B. „Heimnetz“) und auf „Speichern“ („Save“) tippen. *(2 Aktionen)*
12. **Systemrechte erteilen:** Die iOS-Systemabfrage „„WireGuard“ möchte VPN-Konfigurationen hinzufügen“ mit „Erlauben“ bestätigen. *(1 Tap)*
13. **Passcode-Eingabe:** Den vier- oder sechsstelligen iPhone-Entsperrcode eingeben, um das VPN-Profil im iOS-System zu autorisieren. *(1 Aktion)*
14. **Verbindung aktivieren:** Den Kippschalter neben dem neuen Profil auf der Startseite aktivieren. In der iOS-Statusleiste erscheint das „VPN“-Symbol. *(1 Tap)*

*Gesamtzahl der Tipps/Interaktionen:* **ca. 25 Schritte/Klicks** (inklusive Fritz!Box-Verwaltung).

---

### Ablauf 2: Legates IPSec-VPN manuell einrichten (iOS-Systemebene)
*Quellen: Video 2, Video 8, Video 9, Video 10, Video 11*

1.  **Fritz!Box-Benutzer vorbereiten:** In der Fritz!Box unter `System` -> `FRITZ!Box-Benutzer` einen Benutzer anlegen oder bearbeiten. Das Kontrollkästchen „VPN“ („VPN-Verbindungen zur FRITZ!Box können hergestellt werden“) zwingend aktivieren, die Aktion per Hardware-Taste/Telefon bestätigen und die angezeigten VPN-Einstellungen (Server/MyFRITZ!-Adresse, Shared Secret, Gruppenname, Account-Name, Passwort) sichern. *(ca. 12 Aktionen)*
2.  **iOS-Einstellungen öffnen:** Auf dem iPhone die App `Einstellungen` öffnen und zu `Allgemein` -> `VPN (und Geräteverwaltung)` -> `VPN` navigieren. *(3 Taps)*
3.  **Konfiguration hinzufügen:** Auf „VPN hinzufügen...“ tippen. *(1 Tap)*
4.  **Typ anpassen (Kritischer Stolperstein):** Auf das Feld „Typ“ tippen (Standard steht auf „IKEv2“) und zwingend „IPsec“ aus der Liste auswählen. Zurück zur Konfigurationsmaske wechseln. *(2 Taps)*
5.  **Formular ausfüllen:**
    *   *Beschreibung:* Beliebiger Name (z. B. „Fritz Home“).
    *   *Server:* Die kryptische DynDNS- oder MyFRITZ!-Adresse eintragen (z. B. `...myfritz.net`).
    *   *Account:* Den Fritz!Box-VPN-Benutzernamen eingeben.
    *   *Passwort:* Das zugehörige Benutzerpasswort eintragen.
    *   *Gruppenname (Stolperstein):* Hier exakt nochmals denselben Benutzernamen wie im Feld „Account“ eintragen.
    *   *Shared Secret:* Den langen, kryptischen Pre-Shared Key aus der Fritz!Box kopieren oder fehlerfrei abtippen. *(6 Aktionen)*
6.  **Sichern und aktivieren:** Oben rechts auf „Fertig“ tippen. In der VPN-Liste die Verbindung auswählen und den Schieberegler bei „Status“ nach rechts schieben. Der Regler wird grün, in der Statusleiste erscheint das „VPN“-Symbol. *(2 Taps)*

*Gesamtzahl der Tipps/Interaktionen:* **14 Taps unter iOS** (Gesamtprozess inkl. Router-Vorbereitung ca. 31 Klicks/Taps).

---

### Ablauf 3: Kommerzielles VPN – Schnellverbindung und Serverwahl (NordVPN/Surfshark)
*Quellen: Video 20, Video 21, Video 33, Video 36, Video 52, V53, V54, V56*

1.  **App starten & Datenschutz:** App öffnen, Datenschutzbestimmungen („We care about your privacy“) mit „Akzeptieren“ („Accept“) oder „Zustimmen & Fortfahren“ bestätigen. *(2 Taps)*
2.  **Konto-Anmeldung (Web-Redirect):** Auf „LOG IN“ tippen. Die App leitet automatisch in den Standard-Webbrowser auf eine gesicherte Domain (z. B. `nordaccount.com` oder `auth.nordauth.com`) weiter. E-Mail-Adresse und Passwort eingeben (oder Google-/Apple-OAuth nutzen). Nach erfolgreicher Anmeldung erfolgt die automatische Rückleitung in die App. *(ca. 4 Aktionen)*
3.  **Berechtigungen freigeben:** iOS-Mitteilungsabfrage („Dürfen wir Sie benachrichtigen?“) mit „Erlauben“ oder „Nicht erlauben“ beantworten. *(1 Tap)*
4.  **Schnellverbindung starten:** Auf den großen, unübersehbaren blauen/grünen Button „QUICK CONNECT“ (oder „Connect“) tippen. *(1 Tap)*
5.  **VPN-Berechtigung (Vorschaltseite):** Den App-eigenen Erklär-Screen („Wir benötigen Ihre Erlaubnis...“) mit „Fortfahren“/„Got it“ bestätigen. *(1 Tap)*
6.  **iOS-Systemdialog zulassen:** Im nativen iOS-Popup „[App] möchte VPN-Konfigurationen hinzufügen“ auf „Zulassen“ („Allow“) tippen. *(1 Tap)*
7.  **Passcode verifizieren:** Den iPhone-Passcode eingeben, um die Konfiguration systemseitig zu verschlüsseln. *(1 Aktion)*
8.  **Erfolg kontrollieren:** Die Statusleiste der App wird sofort grün („Connected“/„Geschützt“) und zeigt die neue IP-Adresse an. *(0 Taps)*

*Gesamtzahl der Tipps/Interaktionen:* **ca. 11-12 Schritte/Taps.**

---

## Weitere Bildschirme

### Auto-Verbinden / Vertraute WLANs (On-Demand)
Sowohl die nativen Protokolle als auch die kommerziellen Apps bieten automatisierte On-Demand-Funktionen.
*   **WireGuard-Konfiguration (V6):** In den Einstellungen der App lässt sich unter „Aktivierung auf Wunsch“ („On-Demand“) die Automatik getrennt für *Mobilfunk* und *WLAN* aktivieren. Unter „SSIDs“ kann definiert werden, ob das VPN in „Allen SSIDs“, „Nur diesen SSIDs“ oder „Ausgenommen dieser SSIDs“ (Ausschluss-Whitelisting für das Heimnetz) starten soll.
*   **IPSec-on-Demand (V7):** Über den Apple Configurator 2 auf dem Mac wird eine `.mobileconfig`-Profil-Datei erstellt. Im XML-Code werden On-Demand-Regeln editiert: Für das Heim-WLAN wird die Aktion auf `Disconnect` gesetzt, für fremde WLANs auf `Connect` und für Mobilfunk optional auf `Disconnect` (zur Dateneinsparung). Die Datei wird per AirDrop an das iPhone übertragen und muss dort unter `Einstellungen -> Allgemein -> VPN und Geräteverwaltung` manuell installiert werden.
*   **Kommerzielle Apps (V20, V36, V52, V53, V56):** In den Einstellungen unter „Auto-connect“ lässt sich der Modus auf „In WLAN-Netzwerken“ oder „Immer“ („Always“) stellen. Unter „TRUSTED WI-FI NETWORKS“ kann das aktuell verbundene WLAN per Plus-Symbol als vertrauenswürdig hinzugefügt werden, sodass das VPN dort inaktiv bleibt.

### Länderblatt / Serverauswahl auf der Karte (V20, V27, V36, V56, V58, V63)
*   **Akkordeon-Länderliste:** In der flachen Länderliste haben Länder mit mehreren Standorten (z. B. Kanada, USA) Dropdown-Pfeile. Beim Antippen klappen die spezifischen Städte (z. B. Vancouver, Toronto, Montreal) direkt in der Liste auf (Akkordeon-Muster), anstatt eine neue Seite zu öffnen.
*   **Karten-Interaktivität:** Auf der Weltkarte kann stufenlos eingezoomt werden. Ab einer bestimmten Zoomstufe lösen sich die groben Länder-Pins in genaue Stadt-Pins auf.
*   **Detailblatt (Bottom Sheet):** Tippt man einen Pin oder ein Land an, schiebt sich von unten ein weißes Informationsblatt hoch. Es zeigt den Stadtnamen, die Flagge, die Anzahl der Server, die Auslastung sowie einen blauen Aktions-Button „Switch to [Stadt]“ (Zu [Stadt] wechseln) oder „Quick Connect“. Ein Wisch nach oben offenbart weitere Server.

### Einstellungen / Profil
*   **Profil-Sektion (V20, V36, V54):** Zeigt die registrierte E-Mail-Adresse, das aktive Abonnement-Ablaufdatum, einen prozentualen „Security score“ und Verknüpfungen für Support, Meshnet oder 2FA.
*   **VPN-Optionen (V20, V31, V36, V44, V51, V56, V63, V65):**
    *   *Protokoll:* Auswahl des VPN-Protokolls. Einstellbar auf „Automatisch (empfohlen)“, „WireGuard / NordLynx“ oder „OpenVPN (TCP/UDP)“.
    *   *Kill Switch (Notausschalter):* Ein- und Ausschalter. Bei Desktop-Clients wird zwischen dem globalen „Internet Kill Switch“ und dem „App Kill Switch“ (schließt bei Verbindungsabbruch nur definierte Programme wie den Browser) unterschieden.
    *   *Split Tunneling (Bypasser):* Ermöglicht das Hinzufügen von Apps über eine Checkliste. Man kann wählen, ob diese Apps gezielt *durch* das VPN geleitet werden sollen („Route via VPN“) oder am VPN vorbei direkt auf das Internet zugreifen („Bypass VPN“).
    *   *Werbe- und Malwareblocker (CyberSec/CleanWeb/Threat Manager):* Schieberegler blockiert Werbung, Tracker, Schadsoftware und Cookie-Zustimmungsbanner direkt auf DNS-Ebene im Tunnel.
    *   *Rotating IP:* Schalter zum automatischen Wechsel der IP-Adresse alle 5–10 Minuten bei gleichbleibendem Serverstandort.

---

## Einstieg und Bezahlseite

Die Abrechnungsmodelle und Zugangsbarrieren unterscheiden sich fundamental zwischen den Fritz!Box-Bordmitteln (kostenlos) und kommerziellen Diensten.

### 1. Fritz!Box / WireGuard / IPSec (V3, V5, V6, V7, V8, V10, V11)
*   **Wann:** Keine Bezahlseite. Die Funktion ist dauerhaft kostenloser Bestandteil von FRITZ!OS.
*   **Konto:** Es ist kein Drittanbieter-Konto erforderlich; es wird lediglich ein lokaler Benutzer direkt auf dem eigenen Router angelegt.

### 2. NordVPN (V19, V23, V25, V31, V32, V33, V34, V36)
*   **Wann:** Die Bezahlseite wird vor dem App-Download im Webbrowser aufgerufen, um den Registrierungsprozess abzuschließen. Die App selbst hat eine harte Paywall (Verbindung schlägt ohne aktives Abo fehl und leitet auf die Tarifseite um).
*   **Stufen & Preise (Zweijahrespläne, exkl. MwSt.):**
    *   *Basic (nur VPN):* ca. 2,31 £ – 2,69 £ / 3,09 € ($3.09) pro Monat. Gesamtpreis für 24–27 Monate: ca. 64,56 £ / 83,43 € (inkl. Steuern bis zu 100,12 €).
    *   *Plus (inkl. Passwort-Manager & Bedrohungsschutz):* ca. 2,99 £ – 3,49 £ / 3,99 € ($3.99) pro Monat.
    *   *Ultimate/Complete (inkl. Cloud-Speicher & Versicherung):* ca. 4,62 £ – 5,39 £ / 4,99 € – 6,49 € ($4.99–$6.99) pro Monat.
*   **Testzeit / Gratis-Grenze:** Keine kostenlose Testphase, keine Gratis-Grenze (VPN erfordert zwingend ein Abonnement; das Meshnet-Feature ist jedoch kostenlos). Es gilt eine 30-tägige Geld-zurück-Garantie.

### 3. ExpressVPN (V42, V44, V46, V50, V51)
*   **Wann:** Registrierung und Kauf erfolgen vor dem Download auf der Website. In-App-Käufe bieten teilweise den Einstieg in Testphasen.
*   **Stufen & Preise (regulär):**
    *   *Monatstarif:* 12,95 $ / Monat.
    *   *6-Monatstarif:* 9,99 $ / Monat (monatliche Abrechnung).
    *   *12-Monatstarif (+ 3 Freimonate):* 6,67 $ / Monat (Abrechnung: 99,95 $ für 15 Monate).
    *   *2-Jahres-Tarif (+ 4 Freimonate):* 4,99 $ / Monat (Abrechnung: 139,72 $ für 28 Monate).
    *   *Affiliate-Sonderkonditionen:* Bis zu 2,44 $ / Monat für den 2-Jahres-Plan.
*   **Testzeit / Gratis-Grenze:** Keine Gratis-Grenze. Teilweise wird unter iOS eine 7-tägige kostenlose Testphase („7-Day Free Trial“) angeboten. Es gilt eine 30-tägige Geld-zurück-Garantie.

### 4. Surfshark (V52, V57, V62, V63, V64)
*   **Wann:** Wird unmittelbar nach der Installation und der Datenschutzabfrage in der App eingeblendet, falls kein Account eingeloggt ist.
*   **Stufen & Preise (Zweijahrespläne, exkl. MwSt.):**
    *   *Starter (VPN, Alternative ID, CleanWeb):* ca. 1,88 $ – 1,99 $ / 1,49 £ pro Monat.
    *   *One (zusätzlich Antivirus, Alert, Search):* ca. 2,28 $ – 2,69 $ / 1,89 £ pro Monat.
    *   *One+ (zusätzlich Incogni-Datenlöschung):* ca. 3,99 $ – 4,18 $ / 2,99 £ pro Monat.
*   **Testzeit / Gratis-Grenze:** Keine dauerhaft kostenlose Version. Es wird direkt in der App eine 7-tägige kostenlose Testphase („Start your 7-day free trial“) beworben. Es gilt eine 30-tägige Geld-zurück-Garantie.

---

## Stärken und Beschwerden laut Videos

### Stärken
*   **Automatisierte Kopplung (V1, V3, V4, V5, V6):** Die Verbindung von Fritz!Box und iOS-WireGuard-App via QR-Code-Scan läuft in Sekunden ab, ist fehlerfrei und spart jegliches manuelle Abtippen langer Schlüssel.
*   **On-Demand-Komfort (V6, V7, V20, V36, V53, V56):** Das automatische Einschalten des VPNs in fremden Netzen und das Pausieren im vertrauten Heim-WLAN bietet eine exzellente Balance aus Schutz und Akkuschonung.
*   **Unbegrenzte Geräte (V56, V57, V60, V61, V63, V64, V65):** Surfsharks Verzicht auf ein Limit gleichzeitiger Geräteverbindungen erhöht die Kundenzufriedenheit massiv.
*   **Integrierte Zusatzwerkzeuge (V18, V23, V31, V36, V44, V46, V51, V52, V56, V57, V63, V65):** Zusatzfunktionen auf DNS-Ebene wie Werbeblocker (CleanWeb/CyberSec), Passwort-Manager und integrierte IP-/DNS-Lecktests werten das Produkt auf.
*   **Klare Visualisierungen (V17, V20, V36, V42, V44, V46, V52, V53, V54, V55, V56, V57):** Farbliche Statussignale (Grün für geschützt, Rot für ungeschützt) und Live-Prozentanzeigen beim Verbindungsaufbau geben dem Nutzer sofortige Sicherheit.

### Beschwerden / Stolpersteine
*   **Physische Bestätigungs-Hürde (V3, V4, V5, V7, V8, V9, V10, V11):** Die Fritz!Box zwingt den Nutzer beim Anlegen von VPN-Profilen zu einem physischen Tastendruck am Router oder zur Eingabe eines Telefoncodes. Dies bricht den rein digitalen Workflow ab.
*   **Einmalige Schlüsselanzeige (V3, V5):** Aus Sicherheitsgründen zeigen Fritz!Boxen den QR-Code und die `.conf`-Datei nach dem Erstellen nur ein einziges Mal an. Wird das Fenster geschlossen, muss der Tunnel bei Verlust komplett gelöscht und neu angelegt werden.
*   **Mangelnde Lokalisierung bei der Suche (V34):** Beim deutschen NordVPN-Client müssen Ländernamen zwingend auf Englisch eingegeben werden (z. B. „Austria“ statt „Österreich“), da deutsche Begriffe nicht erkannt werden.
*   **Manuelle IPSec-Hürden (V2, V8, V9, V10, V11):** Die Legacy-IPSec-Einrichtung erfordert das mühsame, fehleranfällige Abtippen extrem langer Shared Secrets und kryptischer DynDNS-Servernamen auf der kleinen Handy-Tastatur. Unter iOS muss zudem der Typ manuell von „IKEv2“ auf „IPsec“ gezwungen werden.
*   **Kollidierende Funktionen (V36):** Bei NordVPN schließen sich das „Meshnet“ und die „Auto-connect“-Funktion gegenseitig aus, was zu unverständlichen Fehlermeldungen führt, die manuell in den Tiefen der Einstellungen gelöst werden müssen.
*   **Subnetz-Konflikte (V10):** Nutzen das Heimnetzwerk und das fremde WLAN dieselbe Standard-IP-Range (z. B. beide `192.168.178.x`), schlägt die VPN-Verbindung fehl.
*   **Plattform-Einschränkungen (V45, V74, V78):** Beliebte Funktionen wie das Split-Tunneling (Bypasser) sind auf Apple-Plattformen (macOS und iOS) systembedingt nicht oder nur sehr eingeschränkt verfügbar.

---

## Empfehlungen für unsere App

1.  **Ausschließlich QR-Code- und Profil-Kopplung verwenden:** Zur Vermeidung der mühsamen manuellen IPSec-Tipparbeit sollte der Fokus auf einer automatisierten WireGuard-Ersteinrichtung liegen. Die App muss Konfigurationsdateien per QR-Code-Scan einlesen oder ein vorgefertigtes iOS-VPN-Profil direkt installieren.
2.  **Transparente Lokalisierung der Ortssuche:** Die Server- und Ländersuche muss fehlertolerant programmiert sein. Länder und Städte müssen sowohl unter deutschen als auch englischen Namen (z. B. „Österreich“, „Austria“, „AT“, „Wien“, „Vienna“) sofort gefunden werden.
3.  **Vorschalt-Erklärung für iOS-Berechtigungen (Permission Priming):** Da iOS beim Hinzufügen von VPN-Profilen zwingend ein System-Popup und die Eingabe des Geräte-Sperrcodes verlangt, muss die App unmittelbar davor eine leicht verständliche, grafisch ansprechende Erklärkarte vorschalten, um die Abbruchrate zu minimieren.
4.  **SSID-Whitelisting für das Heimnetz:** Es muss ein einfacher Button („Dieses WLAN als vertrauenswürdig markieren“) integriert werden. Erkennt die App die Heim-SSID des Nutzers, pausiert sie den Tunnel automatisch, um Akku und Bandbreite im lokalen Netz zu sparen.
5.  **Einfache Pausen-Logik statt hartem Disconnect:** Neben der dauerhaften Trennung sollte ein „Pause“-Button mit vordefinierten Zeiten (z. B. 15 Min, 1 Std) prominent platziert werden. Nach Ablauf der Zeit reaktiviert sich der Fritz!Box-Tunnel von selbst.
6.  **Subnetz-Konflikt-Erkennung:** Vor dem Aufbau des Tunnels sollte die App das lokale Subnetz prüfen. Nutzt der Hotspot dieselbe IP-Range wie die Fritz!Box zu Hause (z. B. `192.168.178.1`), soll dem Nutzer eine verständliche Warnmeldung samt Lösungshinweis (Subnetz-Wechsel am Router) angezeigt werden.
7.  **Zwei-Zustands-UI mit klaren Signalfarben:** Die Startseite muss das Sicherheitsgefühl visuell transportieren. Ein unverbundener Tunnel leuchtet rot („Ungeschützt – Verbindung herstellen“), ein aktiver Heimtunnel leuchtet flächig grün („Geschützt – Verbunden mit Fritz!Box“), inklusive Anzeige der Verbindungszeit und der übertragenen KB.
8.  **Automatisches Auflösen von Konflikten:** Sollten sich Funktionen gegenseitig ausschließen (z. B. On-Demand und manuelle Profile), darf die App keine starren Fehlermeldungen ausgeben. Ein direkter „Problem beheben“-Aktionsknopf im Fehlerfenster muss die inkompatible Einstellung im Hintergrund für den Nutzer korrigieren.

---

## Lücken

*   **Zwei-Faktor-Freigabe auf demselben Gerät:** Kein Video zeigt, wie man die physische Fritz!Box-Zwei-Faktor-Bestätigung (Hardware-Taste / Festnetztelefon) digital umgehen oder direkt auf demselben iPhone (z. B. über eine Push-Bestätigung oder Software-Schnittstelle) während der VPN-Erstellung freigeben kann.
*   **In-App DynDNS-Registrierung:** Es wird in keinem Rundgang demonstriert, wie ein MyFRITZ!-Konto oder eine DynDNS-Adresse vollautomatisch direkt aus einer Drittanbieter-VPN-App heraus erzeugt werden kann, ohne die Fritz!Box-Weboberfläche im Browser manuell zu konfigurieren.
*   **Multi-Client-Verhalten am Heimnetz-Upload:** Kein Video thematisiert die Bandbreitengrenzen und Geschwindigkeitsverluste, wenn sich mehrere mobile Endgeräte gleichzeitig über den limitierten Upload-Kanal einer standardmäßigen Heim-Fritz!Box einwählen und Daten streamen.
*   **Verschlüsselung der Konfigurationsdaten auf dem Client:** Es wird in den Anleitungen nicht gezeigt, wie die importierten sensiblen Verbindungsdaten (private Schlüssel, Passwörter, MyFRITZ!-Adressen) innerhalb des iOS-App-Sandboxing verschlüsselt hinterlegt werden, um sie vor Auslese-Angriffen bei Geräteverlust zu schützen.

# VPN · Video 32: NordVPN In-Depth Review: Is it Massively Overhyped?

Link: https://www.youtube.com/watch?v=oXX1fw2p8NE · Zweck: Ausführlicher Test · ausgewertet 2026-12-14 19:04 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 52382 ein / 7424 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

**Ablagepfad:** `docs/leitbild/videos/Heimtunnel/`

---

## Steckbrief

* **Länge:** 09:27
* **Sprache:** Englisch
* **Art:** Ausführlicher Test / Review (In-Depth Review)
* **Sichtbares Datum / App-Fassung:** Blog-Beitrag im Video datiert auf „Feb 11, 2025“ (04:21); die Windows-App zeigt in den Einstellungen die Version „NordVPN 7.35.0“ (07:32).
* **Gerät:** Desktop (Windows und macOS Desktop-Clients)
* **Gezeigte App(s):** NordVPN Desktop-Anwendung

---

## Prüfung

1. **00:00** – Ein rotierendes, dreidimensionales Logo von „Cyber Insider“ in Silber und Türkis auf schwarzem Hintergrund.
2. **00:03** – Ein männlicher Moderator im hellblauen Hemd sitzt an einem hölzernen Schreibtisch vor einer dunkelblauen Wand. Links von ihm steht eine eingeschaltete Schreibtischlampe, rechts ein geschlossenes MacBook mit leuchtendem Apple-Logo.
3. **00:04** – Das blaue Marken-Logo von „NordVPN“ (Bergsilhouette im Kreis) wird rechts neben dem Kopf des Moderators eingeblendet.

---

## Befunde

### Menüleiste (Zahl, Namen, Reihenfolge der Reiter)
* **Windows-Client (07:32):** Es gibt eine vertikale Menüleiste am linken Rand mit 5 sichtbaren Haupt-Icons:
  1. „Schild-Symbol mit Haken“ – Bedrohungsschutz („Threat Protection“)
  2. „Meshnet-Symbol“ (zwei verbundene Punkte) – Meshnet-Netzwerk
  3. „Zahnrad-Symbol“ – Einstellungen („Settings“)
  4. Am unteren Rand der Leiste befinden sich ein Profil-Icon (Konto) und ein Hilfe-Icon (Fragezeichen).
* **macOS-Client (07:05):** Zeigt eine vertikale Menüleiste links mit 6 Symbolen:
  1. „Kompass/Karte“ – Kartenansicht
  2. „Schild mit Haken“ – Bedrohungsschutz
  3. „Meshnet-Symbol“ – Meshnet-Verbindung
  4. „Ablage/Cloud-Symbol“ – Dateifreigabe (unsicher)
  5. „Zahnrad-Symbol“ – Einstellungen
  6. Ein Benutzer-Icon am unteren Rand für das Profil.

### Startseite von oben nach unten
* **macOS-Startseite (07:05):**
  * **Ganz oben links:** Ein grüner Status-Balken mit dem Text „CONNECTED“ (Verbunden) und dem konkreten Servernamen „United States #8280“.
  * **Ganz oben rechts:** Ein grauer Button mit der Aufschrift „Disconnect“ (Verbindung trennen).
  * **Linke Spalte:**
    * Suchfeld mit der Aufschrift „Search“ (Suche).
    * Darunter eine scrollbare Liste mit Ländernamen und den entsprechenden Nationalflaggen (z. B. „Taiwan“, „Thailand“, „Turkey“, „Ukraine“, etc.).
    * Am Ende der Liste die Rubrik „Specialty Servers“ (Spezialserver) mit den Einträgen „Double VPN“ (Doppeltes VPN), „Onion Over VPN“ (Tor-Netzwerk über VPN) und „P2P“ (Peer-to-Peer).
  * **Rechte Spalte (Hauptbereich):** Eine interaktive, dunkelblaue Weltkarte mit hellblauen Standort-Pins, auf der man navigieren kann.

### Einstieg / Fragebogen Seite für Seite
* *Nicht im Video.* Der Installationsprozess oder ein initialer Onboarding-Fragebogen wird nicht gezeigt.

### Hauptaufgabe Schritt für Schritt (Verbindung aufbauen)
* **Schritt 1 (Schnellverbindung) (07:24):** Der Nutzer klickt auf den prominenten Button „Quick Connect“ (Schnell verbinden). Die App wählt automatisch den schnellsten Server aus. (Zahl der Tipps: 1)
* **Schritt 2 (Manuelle Länderauswahl) (07:05):** Der Nutzer scrollt durch die alphabetische Länderliste am linken Rand oder gibt ein Land im Feld „Search“ (Suche) ein und klickt auf die Flagge. (Zahl der Tipps: 1)
* **Schritt 3 (Kartennavigation) (07:05):** Der Nutzer klickt direkt auf der Weltkarte auf einen der blauen Punkte, um sich mit diesem Standort zu verbinden. (Zahl der Tipps: 1)
* **Schritt 4 (Spezialverbindung) (07:05):** Für erhöhte Sicherheit klickt der Nutzer unter „Specialty Servers“ auf „Double VPN“ oder „Onion Over VPN“. (Zahl der Tipps: 1)

### Ergebnis / Fortschritt / Verlauf
* **07:05:** Bei erfolgreicher Verbindung springt der Statusbalken auf grün und zeigt „CONNECTED“ (Verbunden) an.
* **01:04 – 01:21:** Während der Verbindung wird im Speedtest-Overlay die aktuelle Übertragungsrate (z. B. „903.83 Mbps Download“ / „56.82 Mbps Upload“) sowie die temporär zugewiesene IP-Adresse („New IP: 94.140.8.105“) visualisiert.

### Einstellungen / Profil
* **Verbindungseinstellungen (07:29):** Unter „Settings > Connection“ (Einstellungen > Verbindung) finden sich folgende Optionen von oben nach unten:
  * „VPN protocol“ (VPN-Protokoll) – Dropdown-Menü, eingestellt auf „NordLynx“.
  * „Auto-connect“ (Automatisches Verbinden) – eingestellt auf „Never“ (Nie).
  * „Trusted Wi-Fi network“ (Vertrauenswürdiges WLAN).
  * „Quick Connect on the app launch“ (Schnellverbindung bei App-Start) – Schieberegler auf „Off“ (Aus).
  * „Use custom DNS“ (Benutzerdefiniertes DNS) – Schieberegler auf „Off“.
  * „Stay invisible on LAN“ (Im LAN unsichtbar bleiben) – Schieberegler auf „Off“.
  * „Allow remote access while connected to VPN“ (Fernzugriff während aktiver VPN-Verbindung erlauben) – Schieberegler auf „Off“.
* **Menüstruktur der Einstellungen (07:32):**
  * „General“ (Allgemein)
  * „Connection“ (Verbindung)
  * „Kill Switch“ (Notaus-Schalter)
  * „Split tunneling“ (Geteilte Tunnelung)
  * „Profile“ (Profil)
* **Dark Web Monitor (07:33):** Ein Sicherheits-Tab, der Alarm schlägt („New leaks detected“ / Neue Lecks entdeckt), wenn persönliche Daten (z. B. E-Mail-Adressen) im Darknet auftauchen (gezeigt am Beispiel von Datenlecks bei „Lineage.com“).

### Bezahlseite (Stufen, Preise, Testzeit, Gratis-Grenze)
* **Monatliche Tarife (08:06):**
  * „Basic“: $12.99 / Monat (reiner VPN-Dienst).
  * „Plus“: $13.99 / Monat (VPN, Malware-Schutz, Werbeblocker, Passwort-Manager „NordPass“).
  * „Complete“: $14.99 / Monat (zusätzlich 1 TB verschlüsselter Cloud-Speicher „NordLocker“).
  * „Prime“ (08:21): $17.99 / Monat (inklusive Identitätsdiebstahl-Schutz „NordProtect“ für US-Bürger).
* **Zweijahres-Pakete mit 77% Rabatt (08:33):**
  * „Basic“: $2.99 / Monat (Abrechnung erfolgt einmalig für 2 Jahre mit $80.73).
  * „Plus“: $3.89 / Monat (Abrechnung: $105.03 für 2 Jahre).
  * „Complete“: $4.89 / Monat (Abrechnung: $132.03 für 2 Jahre).
  * „Prime“: $6.89 / Monat (Abrechnung: $186.03 für 2 Jahre).
* **Testzeit / Gratis-Grenze:** Es gibt keine dauerhafte Gratis-Grenze. Gezeigt wird eine „30-day money-back guarantee“ (30-Tage-Geld-zurück-Garantie) (08:06, 09:15).

### Konto / Anmeldung
* *Nicht im Video.* Der Registrierungs- oder Login-Prozess wird nicht gezeigt.

### Stärken und Beschwerden
* **Stärken:**
  * Extrem hohe Geschwindigkeiten über das eigene Protokoll „NordLynx“ (nahezu verlustfrei bei 1000-Mbps-Leitung) (01:04).
  * Zuverlässiges Umgehen von Geo-Sperren bei Streaming-Diensten wie Netflix, Hulu, Prime Video, Disney+ und BBC iPlayer (05:09 – 05:30).
  * Auditierte „No-Logs-Policy“ (04:14) und sichere Gerichtsbarkeit in Panama (03:58).
  * Physische Sicherheit durch RAM-only Server (04:33).
  * Bis zu 10 gleichzeitig geschützte Geräte pro Lizenz (07:43).
* **Beschwerden / Schwächen:**
  * Sehr hohe Preise bei monatlicher Zahlungsweise (08:28).
  * Die Weltkarte in älteren Desktop-Versionen wurde als klobig („clunky“) empfunden, was durch die neue Dashboard-Integration behoben wurde (07:18).
  * Keine native, eigene App für Router vorhanden (manuelle Einrichtung erforderlich) (07:51).

---

## Was für unsere App wichtig ist

1. **Farbcodiertes Echtzeit-Feedback:** Der Status der VPN-Verbindung muss für den Nutzer sofort erkennbar sein. NordVPN nutzt hierfür ein klares, grünes Label („CONNECTED“) ganz oben links auf dem Dashboard (07:05).
2. **Schnellverbindung priorisieren:** Ein großer, unübersehbarer „Quick Connect“-Button erleichtert den Einstieg für technisch weniger versierte Nutzer drastisch (07:24).
3. **Aufgeräumtes Seitenleisten-Layout:** Die Aufteilung in Standard-Server nach Ländern und eine separate Sektion für Spezial-Server („Specialty Servers“) verhindert eine Überfrachtung des Hauptmenüs (07:05).
4. **WireGuard als Entwicklungsbasis:** Da das extrem schnelle „NordLynx“-Protokoll auf WireGuard basiert (00:58), sollte unsere App für den Heimtunnel ebenfalls auf WireGuard setzen, um maximale Performance zu erzielen.
5. **Transparenter Kill-Switch:** Ein automatischer Notaus-Schalter (Kill Switch) ist essenziell und sollte leicht auffindbar in den Verbindungseinstellungen platziert werden, um Datenlecks bei Verbindungsabbrüchen zu verhindern (07:32).

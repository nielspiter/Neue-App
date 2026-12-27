# Homevia: Prüfnotiz für Apple (App Review Notes) – Entwurf, Stand 15.12.2026

Grundlage: Astra `frage-store-vpn-1`, Abschnitt 3.7 (auf `cznay1` unter `docs/qualitaet/gegenlesen/`), ergänzt um WireGuard
(eigene Packet-Tunnel-Erweiterung). **Nichts davon ist eingereicht.** Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11)
und mit dem Ja des Inhabers. Eckige Klammern `[…]` vor dem Einreichen durch geprüfte Angaben ersetzen.

## Vorschlag Review Notes (Englisch, für App Store Connect)

```text
HOMEVIA – VPN CLIENT FOR USER-OWNED ROUTERS

Homevia is a VPN client that connects an iPhone to a router or server
owned or controlled by the user (for example a FRITZ!Box at home).

Homevia does not operate any VPN servers, does not provide VPN exit
locations and offers no country selection. The VPN tunnel always ends
at the user's own router or server, using the user's own credentials
or keys. No traffic passes through any server of the developer.

The developer receives no data from the app: no account, no analytics,
no advertising SDKs, no crash-reporting service, no developer backend.

VPN IMPLEMENTATION

- IPsec (FRITZ!Box) and IKEv2: configured with NEVPNManager
  (personal VPN configuration).
- WireGuard: configured with NETunnelProviderManager and the app's own
  Packet Tunnel Provider extension (bundle ID
  com.nielspiter.heimtunnel.tunnel). The WireGuard configuration is
  imported by scanning the QR code shown by the user's router or by
  choosing the router's .conf file. The camera image and the file stay
  on the device. Keys are stored in the iOS keychain.
- Auto-protect (Plus) uses on-demand rules: connect on Wi-Fi networks
  not on the user's trusted list. Disconnect protection (Plus) sets
  includeAllNetworks; local network devices stay reachable
  (excludeLocalNetworks).
- After the user has added a home and allowed the VPN configuration,
  the app connects once so that a typing error shows up right away. The
  setup screen says so before the user taps the button. The user can
  disconnect at any time.

Tested configurations:
[Router models, firmware versions and VPN types actually tested.]

PRIVACY – GUIDELINE 5.4

[Before submission: describe the in-app privacy disclosure shown
before VPN setup or purchase, and its exact navigation path.]

All data stays on the device: home list, settings, connection history
(max. 500 entries, exportable by the user), passwords and keys in the
keychain. For the Wi-Fi check the app loads Apple's captive-portal test
page and resolves the address of the user's own router.
Homevia does not collect browsing history or VPN traffic contents and
does not sell, use or share any user data.

Privacy policy: [public privacy policy URL]

BUSINESS MODEL

Free: one home, manual VPN connection, Wi-Fi check.
Homevia Plus is a non-consumable, one-time in-app purchase
(no subscription): auto-protect, disconnect protection, multiple homes,
local connection history.
Product ID: com.nielspiter.heimtunnel.plus
"Restore purchases": [exact path]

REVIEW INSTRUCTIONS

No Homevia account is required.
To test a working tunnel, please use this review setup:
[Working review router or server, isolated and used only for review,
with credentials or a WireGuard QR code / .conf file.]

1. Launch Homevia.
2. [Read the VPN privacy disclosure.]
3. Open the "Homes" tab and tap "Add home".
4. Choose FRITZ!Box (IPsec), your own server (IKEv2) or WireGuard and
   enter the review details (or scan the review QR code).
5. Tap "Done – add VPN" and allow the iOS VPN configuration.
6. Tap "Tunnel home".
7. The status shows the tunnel as connected.

Demo video: [optional URL]
Contact: [name, e-mail, phone]

REGULATORY INFORMATION

[Territorial VPN licensing information where required.]
```

## Vor dem Einreichen prüfen (aus Astra 3.3, 3.5, 3.6)

- [ ] **Entwicklerkonto als Organisation** (Apple 5.4 verlangt das für VPN-Apps; ein Einzelkonto ist ein hohes Ablehnungsrisiko). Inhaber entscheidet.
- [ ] **Eigener Aufklärungsbildschirm in der App** vor der ersten VPN-Einrichtung und vor dem Kauf (was verarbeitet wird, wo es liegt, wofür), in allen 8 Sprachen. Gibt es bisher nicht als eigenen Bildschirm (nur Hinweise in „Ich“ und beim Einrichten). Astras Entwurf: Abschnitt 3.4.
- [ ] **Datenschutzerklärung** mit VPN-eigenen Zusagen (kein Verkauf, keine Weitergabe, keine Nutzung der Daten), öffentlich erreichbar, Link in App und Store.
- [ ] **Datenfluss nachprüfen:** keine eigenen Server; WLAN-Prüfung nur Apples Prüfseite und Namensauflösung der eigenen Router-Adresse; keine Analyse-, Werbe- oder Absturz-SDKs; keine automatisch verschickten Protokolle; Tagebuch und Einstellungen nicht in iCloud gesichert oder synchronisiert (sonst „nur auf deinem Gerät“ ändern); Kennwörter und Schlüssel nur im Schlüsselbund (Zugriffsklasse, keine Kopien in Dateien). Danach Datenblatt „Keine Daten erhoben“ ausfüllen.
- [ ] **Prüfumgebung für Apple:** eigener, abgeschotteter Test-Router oder Test-Server nur für die Prüfung, mit Zugangsdaten bzw. WireGuard-QR-Code; keine privaten Zugangsdaten. Kurzes Vorführvideo als Ergänzung. Ansprechpartner erreichbar.
- [ ] **Kompatibilitätsliste:** tatsächlich getestete Router-Modelle, Firmware-Stände und Verfahren (IPsec, IKEv2, WireGuard) festhalten; nur das im Store andeuten.
- [ ] **Notbremse** auf dem Gerät testen: Verhalten beim Verbindungsaufbau, beim Abriss und beim Netzwechsel; bekannte Ausnahmen (z. B. Apple-Dienste, lokales Netz) benennen. Erst dann über „Kill Switch“ nachdenken.
- [ ] **Auto-Schutz** auf dem Gerät testen: bekannte/fremde WLANs, Netzwechsel, gesperrtes Gerät, Neustart, App geschlossen.
- [ ] **Eigene öffentliche IP:** prüfen, ob IPv4, IPv6 und DNS wirklich über den Tunnel laufen (je Verfahren).
- [ ] **WLAN-Prüfung:** „unbekannt“ darf nie als „sicher“ erscheinen.
- [ ] **Marken:** aktuellen Markeninhaber von FRITZ!Box (Firmierung „AVM GmbH“) und von WireGuard zum Einreichungszeitpunkt prüfen; Markenhinweis steht in jeder Beschreibung.
- [ ] **Länder:** in Ländern mit VPN-Lizenzpflicht nicht anbieten oder Lizenzangaben beilegen.
- [ ] **Einmalkauf:** Plus als nicht verbrauchbarer In-App-Kauf in App Store Connect anlegen; „Käufe wiederherstellen“ prüfen.

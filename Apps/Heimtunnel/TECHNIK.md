# Heimtunnel – Technik (Abschnitt „Technik“ der Übergabe), Stand 14.12.2026

## Aufbau
- Eigenständige App **ohne Foto-Kern** (`Packages/PhotoCore` wird nicht eingebunden): keine KI, keine Kamera, kein Proxy.
  Nur Apple-Bausteine: SwiftUI, NetworkExtension (iOS-eigenes VPN, keine Erweiterung), Network, Security (Schlüsselbund), StoreKit 2.
- iOS 17, Swift 5, XcodeGen (`project.yml`), Bundle `com.nielspiter.heimtunnel`, Anzeigename „Heimtunnel“.
- Berechtigungen: `Config/Heimtunnel.entitlements` (Personal VPN `allow-vpn`, WLAN-Infos), gesetzt über `CODE_SIGN_ENTITLEMENTS`.
- ATS-Ausnahme nur für `captive.apple.com` (Apples Prüfseite gibt es nur über http).
- Daten: JSON in „Application Support/Heimtunnel“ (`daten.json`, `tagebuch.json`), Geheimnisse nur im Schlüsselbund.
  Datenblatt: keine Daten erhoben (`Resources/PrivacyInfo.xcprivacy`, nur Grund CA92.1 für UserDefaults).
- Logik getrennt vom Aussehen; alle Farben/Schriften/Abstände nur in `Sources/Ansichten/HTStyle.swift` (Platzhalter für den Design-Strang).

## Dateien
| Datei | Inhalt |
|---|---|
| `Sources/HeimtunnelApp.swift` | Einstieg, Sprache sofort umschalten (`.id(sprache)`) |
| `Sources/L10n.swift` | `T()`, Sprachauswahl (Wie das iPhone + 8), Datums-/Dauer-Format |
| `Sources/Modell/HomeTunnel.swift` | `HomeTunnel`, `TunnelArt`, `KeychainRef`, Adress-Prüfung, `EinrichtungsEingabe` |
| `Sources/Modell/Einstellungen.swift` | `AutoSchutzEinstellungen` (vertraute WLANs, Mobilfunk) |
| `Sources/Modell/Ablage.swift` | JSON-Dateien lesen/schreiben |
| `Sources/Modell/AppDaten.swift` | gemeinsamer Zustand, Beispieldaten (`-seedDemo YES`) |
| `Sources/Logik/AutoSchutzRegeln.swift` | `SchutzRegel` (rein) → `NEOnDemandRule` |
| `Sources/Logik/WLANBewertung.swift` | reine Bewertung: Befund → Ampel + drei Sätze + Empfehlung |
| `Sources/Logik/Tagebuch.swift` | Einträge, Obergrenze 500, neueste zuerst |
| `Sources/Logik/Freischaltung.swift` | Gratis/Plus-Grenzen |
| `Sources/Logik/Fehlertexte.swift` | iOS-Fehlercodes → einfache Sätze |
| `Sources/Dienste/KeychainStore.swift` | Schlüsselbund, persistente Verweise für das VPN |
| `Sources/Dienste/TunnelController.swift` | `NEVPNManager`: einrichten (IPSec/XAuth bzw. IKEv2), verbinden, trennen, Zustand; `KonfigName` |
| `Sources/Dienste/WLANPruefung.swift` | Messen: `NEHotspotNetwork.fetchCurrent`, Prüfseite, DNS + TCP 443 |
| `Sources/Dienste/PlusStore.swift` | Einmalkauf `com.nielspiter.heimtunnel.plus` (StoreKit 2) |
| `Sources/Ansichten/*` | Start (Strecke + Zeugnis + Hauptknopf), WLAN-Prüfung, Meine Zuhause, Einrichten (5 Schritte), Tagebuch, Profil, Bezahlseite |
| `Tests/HeimtunnelTests.swift` | Auto-Schutz-Regeln, WLAN-Bewertung, Tagebuch-Grenze, Kodierung/Ablage, Eingabe-Prüfung, Fehlertexte, Gratis/Plus |
| `Config/Heimtunnel.storekit` | Einmalkauf zum Ausprobieren im Simulator (nur Schema „Run“) |
| `texte/gen_strings.py` + `texte_a/b/c.py` | Quelle aller Texte (8 Sprachen) → `Resources/<sprache>.lproj` |
| `screenshots.txt`, `icon_motif.py` | Bildschirmfotos, App-Symbol (Strecke) |

Startargumente: `-seedDemo YES`, `-plus YES`, `-startTab check|homes|diary|profile`, `-showPaywall YES`, `-showSetup YES`.

## In der CI noch zu prüfen (kein Mac in der Arbeitsumgebung, Swift nie kompiliert)
1. Kompiliert alles mit dem Xcode der CI (Swift 5-Modus)? Besonders: `withCheckedThrowingContinuation` um die Rückruf-Fassungen von
   `NEVPNManager`, `fetchLastDisconnectError` (iOS 16), `NEHotspotNetwork.fetchCurrent`, `getaddrinfo`, `NWConnection`.
2. Laufen die 30 Tests grün (Test-Ziel läuft in der App; die App prüft beim Start das WLAN – im Simulator ohne WLAN-Namen, harmlos)?
3. Erzeugt XcodeGen das Schema mit `storeKitConfiguration` ohne Fehler?
4. Wird die App überhaupt gebaut? `scripts/aktive_apps.txt` lässt zurzeit nur GainPlate und Wiederwert bauen (siehe unten).

## Bekannte Risiken
- **Apple 5.4:** VPN-Apps nur von Organisationen; Inhaber ist als Einzelperson angemeldet (SOLL „Hürden“). Vor Einreichung klären.
- **Berechtigungen beim Signieren:** Die App-ID braucht in App Store Connect „Personal VPN“ und „Access WiFi Information“.
  `scripts/asc_faehigkeiten.json` kennt Heimtunnel noch nicht (Eintrag `com.nielspiter.heimtunnel: [PERSONAL_VPN, ACCESS_WIFI_INFORMATION]`
  fehlt) – sonst scheitert TestFlight beim Signieren. Die CI baut ohne Signatur und merkt das nicht.
- **WLAN-Name:** iOS gibt Name/Verschlüsselung nur heraus, wenn die App ein VPN eingerichtet hat (oder Standort hätte – fragen wir nicht).
  Vor dem ersten Einrichten zeigt das Zeugnis „unbekannt“ (gelb), ehrlich erklärt.
- **Trennen von Hand bei Auto-Schutz:** iOS würde sofort neu verbinden; die App schaltet „bei Bedarf“ daher aus (Pause bis zum nächsten Verbinden).
- **Vertraute WLANs = Trennen-Regel:** Wer im vertrauten WLAN von Hand verbindet, wird bei eingeschaltetem Auto-Schutz von iOS getrennt.
- **FRITZ!Box-IPSec:** Gruppenname als `localIdentifier`, `remoteIdentifier` leer – entspricht der AVM-Anleitung „Cisco IPSec“; am echten Gerät testen.
  Fehlercodes `NEVPNConnectionError` sind als Zahlen zugeordnet (Apple-Doku), nicht am Gerät geprüft.
- **Zuhause erreichbar:** Nur DNS + TCP 443; der eigentliche Tunnel (UDP 500/4500) lässt sich vorab nicht prüfen – „Adresse gefunden“ ist deshalb grün mit Hinweis.
- **Tagebuch-Datenmenge** (SOLL Punkt 5) fehlt: iOS meldet für das eingebaute VPN keine Byte-Zahlen ohne Erweiterung. Widget (SOLL Plus) fehlt noch.
- WireGuard (QR) ist als „kommt bald“ gekennzeichnet (Phase 2, Packet-Tunnel-Erweiterung, eigener Schritt).
- Simulator: `NEVPNManager` speichert ohne Signatur nicht; Fehlertext erscheint dann im Start. Nur am Gerät (TestFlight) echt prüfbar.

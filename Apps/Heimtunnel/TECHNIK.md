# Heimtunnel – Technik (Abschnitt „Technik“ der Übergabe), Stand 14.12.2026

## Aufbau
- Eigenständige App **ohne Foto-Kern** (`Packages/PhotoCore` wird nicht eingebunden): keine KI, keine Kamera, kein Proxy.
  Nur Apple-Bausteine: SwiftUI, NetworkExtension (iOS-eigenes VPN, keine Erweiterung), Network, Security (Schlüsselbund), StoreKit 2.
- iOS 17, Swift 5, XcodeGen (`project.yml`), Bundle `com.nielspiter.heimtunnel`, Anzeigename „Heimtunnel“.
- Berechtigungen: `Config/Heimtunnel.entitlements` (Personal VPN `allow-vpn`, WLAN-Infos), gesetzt über `CODE_SIGN_ENTITLEMENTS`.
- ATS-Ausnahme nur für `captive.apple.com` (Apples Prüfseite gibt es nur über http).
- Daten: JSON in „Application Support/Heimtunnel“ (`daten.json`, `tagebuch.json`), Geheimnisse nur im Schlüsselbund.
  Datenblatt: keine Daten erhoben (`Resources/PrivacyInfo.xcprivacy`, nur Grund CA92.1 für UserDefaults).
- Logik getrennt vom Aussehen; alle Farben/Schriften/Abstände nur in `Sources/Ansichten/HTStyle.swift` (siehe Abschnitt „Stil“).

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
| `Sources/Logik/WLANBewertung.swift` | reine Bewertung: Befund → Ampel + drei Sätze + Empfehlung; Herkunft (von iOS / gemessen / vermutet / nicht prüfbar) |
| `Sources/Logik/Tagebuch.swift` | Einträge, Obergrenze 500, neueste zuerst; Tagesbänder, Zählwerk (7 Tage), Besuche je WLAN, Tabelle (CSV) |
| `Sources/Logik/Freischaltung.swift` | Gratis/Plus-Grenzen |
| `Sources/Logik/Fehlertexte.swift` | iOS-Fehlercodes → einfache Sätze |
| `Sources/Logik/AutoSchutzRegeln.swift` (`TunnelVerkehr`) | Notbremse (Plus): `includeAllNetworks` + `excludeLocalNetworks`, aus `AutoSchutzEinstellungen.notbremse` |
| `Sources/Logik/WireGuardKonfig.swift` | WireGuard Phase 2 Schritt 1: wg-quick-Text (FRITZ!Box-Datei/QR) lesen, prüfen, zurückschreiben |
| `Sources/Dienste/KeychainStore.swift` | Schlüsselbund, persistente Verweise für das VPN |
| `Sources/Dienste/TunnelController.swift` | `NEVPNManager`: einrichten (IPSec/XAuth bzw. IKEv2), verbinden, trennen, Zustand; `KonfigName` |
| `Sources/Dienste/WLANPruefung.swift` | Messen: `NEHotspotNetwork.fetchCurrent`, Prüfseite, DNS + TCP 443 |
| `Sources/Dienste/PlusStore.swift` | Einmalkauf `com.nielspiter.heimtunnel.plus` (StoreKit 2) |
| `Sources/Ansichten/HTStyle.swift` | Grundstile (`HTStilSatz`), Farben Hell/Dunkel, Schriften, Maße, Knopf-/Schalter-Stile |
| `Sources/Ansichten/Bausteine.swift` | Leuchte, Herkunfts-Etikett, Prüf-Leuchten-Zeile, Abschnitt, Umbruch-Layout |
| `Sources/Ansichten/Bedienung.swift` | Wippschalter, `TunnelWippe`, Verbinden/Prüfen (`TunnelBedienung`), Menüleiste mit eigenen Linien-Symbolen |
| `Sources/Ansichten/*Ansicht.swift` | Unterwegs (Strecke + Prüf-Leuchten + Wippschalter), WLAN-Prüfung (Prüfprotokoll, öffnet aus Unterwegs), Meine Zuhause (Netzplan), Einrichten (Leuchtenreihe, 5 Schritte), Tagebuch (Zählwerk + Tagesbänder), Ich, Bezahlseite (Fahrkarte) |
| `Resources/Fonts/` | Bai Jamjuree, Geologica, Sometype Mono (statische .ttf) + OFL-Lizenztexte |
| `Tests/HeimtunnelTests.swift` | Auto-Schutz-Regeln, WLAN-Bewertung, Tagebuch-Grenze, Kodierung/Ablage, Eingabe-Prüfung, Fehlertexte, Gratis/Plus |
| `Config/Heimtunnel.storekit` | Einmalkauf zum Ausprobieren im Simulator (nur Schema „Run“) |
| `texte/gen_strings.py` + `texte_a/b/c/d.py` | Quelle aller Texte (8 Sprachen) → `Resources/<sprache>.lproj` |
| `screenshots.txt`, `icon_motif.py` | Bildschirmfotos, App-Symbol (Strecke) |

Startargumente: `-seedDemo YES`, `-plus YES`, `-startTab check|homes|diary|profile` (`check` öffnet die WLAN-Prüfung in „Unterwegs“), `-showPaywall YES`, `-showSetup YES`.

## Bildschirme nach Abstimmung Runde 2 (15.12.2026, `entwuerfe/abstimmung.md`)
Grundstil bleibt **Stillgrau** (`HTStyle.aktiv = .stillgrau`). Variante je Bildschirm:

| Bildschirm | Datei | Variante |
|---|---|---|
| Start (Unterwegs) | `StartAnsicht.swift` | Astra 1-a: Titel „Nicht verbunden/Verbunden“ + Satz, Strecke, „Dein Ziel … Ändern ›“, WLAN mit drei Prüfaussagen + Herkunft (aus Start-2), Hauptknopf mit Ziel |
| WLAN-Prüfung | `WLANAnsicht.swift` | Claude WLAN-2 + Zustand „Zuerst anmelden / Erneut prüfen“ (2-a) bei vermuteter Anmeldeseite |
| Meine Zuhause | `ZuhauseAnsicht.swift` | Claude Zuhause-2 + Satz „Zugangsdaten bleiben auf diesem iPhone. Es gibt kein Homevia-Konto.“ (3-b) |
| Einrichten | `EinrichtenAnsicht.swift` | Astra 4-a (drei nummerierte Schritte) + Menüfinder aus 4-b als Schritt 2 (IPSec-Weg System › FRITZ!Box-Benutzer › VPN); danach Adresse/Zugang/Name an der Schritt-Linie. WireGuard nur über `WireGuardFreigabe.sichtbar` |
| Tagebuch | `TagebuchAnsicht.swift` | Astra 5-a: Tagesgruppen (`Tagebuch.nachTagen`), große Tunnel-Zeit des neuesten Tags, Einträge mit Zeitspanne, Ort, Zuhause, Von Hand/Automatisch. Keine MB, keine Quote „x von y“ |
| Ich (Einstellungen) | `ProfilAnsicht.swift` | Astra 6-a: Auto-Schutz-Schalter oben mit „greift / greift nicht“, Zeilen Vertraute WLANs, Mobilfunk, Meine Zuhause, Notbremse, Sprache, Tagebuch & Speicher, Datenschutz & Hilfe, Plus |
| Bezahlen | `BezahlAnsicht.swift` | Astra 7-b + Gegenüberstellung „Bleibt gratis / Plus gibt dazu“ (7-a); „Familienfreigabe“ nur bei `Product.isFamilyShareable` |

Texte dazu: `texte/texte_f.py`. Tagebuch-Einträge kennen jetzt `zuhauseName` und `automatisch` (beides optional, ältere Dateien laden weiter).

## Stil (Platz 1 „Statuslampen“, 14.12.2026)
- Vorlage: `entwuerfe/platz1-fuer-bau.md`, Bilder `entwuerfe/bilder/<Bildschirm>-2.jpg`, HTML Variante 2 in `entwuerfe/quellen/bildschirme.json`.
- **Nur `HTStyle.swift`** enthält Farben, Schriften und Maße. Grundstile als Wertesätze `HTStilSatz`: `statuslampen` (aktiv), `schaltplan`,
  `zimmerkarte`, `abfahrtstafel`, `patchfeld` (Werte aus `entwuerfe/quellen/stile.json`). Wechsel = eine Zeile: `HTStyle.aktiv`.
  Die vier anderen haben nur Hell-Werte und keine eingebundenen Schriften (dann Systemschrift).
- Farben je Rolle mit Hell- und Dunkel-Wert (`UIColor(dynamicProvider:)`); Farbe nur als Leuchte (grün bereit, bernstein vermutet/läuft, rot ungeschützt).
- Schriften (OFL, `Resources/Fonts`, in `project.yml` unter `UIAppFonts`), PostScript-Namen: `BaiJamjuree-SemiBold`, `BaiJamjuree-Bold`,
  `Geologica-Regular`, `Geologica-Medium`, `Geologica-Bold`, `SometypeMono-Regular`, `SometypeMono-SemiBold`. Geologica und Sometype Mono
  sind statische Schnitte, mit fontTools (`varLib.instancer`) aus den variablen Google-Fonts-Dateien erzeugt (Geologica: CRSV 0, SHRP 0, slnt 0).
  Fehlt eine Schrift, nimmt `HTStyle.Schrift` die Systemschrift. Alle Schriften wachsen mit Dynamic Type (`relativeTo`).
- Formen: Ecken 4 pt, Rahmen 2 pt, Leuchte 12 pt, Strecke 4 pt (ungeschützt gestrichelt 3/9), Wippschalter 72 pt, Taste mit 6-pt-Unterkante,
  Schiebeschalter 58 × 30 pt, Mindest-Tippfläche 44 pt. Keine Schatten, Verläufe, Karten-Stapel, SF-Symbole im Kreis.
- Menüleiste: eigene Leiste (kein `TabView`) Unterwegs · Zuhause · Tagebuch · Ich mit Linien-Symbolen (`MenueSymbol`, SwiftUI-Pfade).
  Die WLAN-Prüfung ist kein eigener Reiter mehr, sondern öffnet aus „Unterwegs“ (Prüf-Leuchten antippen).
- Ehrlich weggelassen, weil die App es nicht kann: QR-Sucher im Einrichten (WireGuard kommt später), 2,4/5 GHz, „Im Heimnetz: …“,
  Widget auf der Fahrkarte, Kaufdatum (StoreKit-Abfrage fehlt; Zeile zeigt „gekauft“). Kein Zuhause → Taste „Zuhause einrichten“ statt Wippschalter.
- Neu in der Logik (getestet): `WLANBewertung.herkunft/kurzKey/titelKey`, `Tagebuch.abschnitte/zaehlwerk/besuche/tabelle`, `AppDaten.letztePruefung`.

## In der CI noch zu prüfen (kein Mac in der Arbeitsumgebung, Swift nie kompiliert)
1. Kompiliert alles mit dem Xcode der CI (Swift 5-Modus)? Besonders: `withCheckedThrowingContinuation` um die Rückruf-Fassungen von
   `NEVPNManager`, `fetchLastDisconnectError` (iOS 16), `NEHotspotNetwork.fetchCurrent`, `getaddrinfo`, `NWConnection`.
2. Laufen die 34 Tests grün (Test-Ziel läuft in der App; die App prüft beim Start das WLAN – im Simulator ohne WLAN-Namen, harmlos)?
3. Erzeugt XcodeGen das Schema mit `storeKitConfiguration` ohne Fehler?
4. Wird die App überhaupt gebaut? `scripts/aktive_apps.txt` lässt zurzeit nur GainPlate und Wiederwert bauen (siehe unten).

5. Stil: werden die Schriften geladen (PostScript-Namen oben)? Bricht nichts bei großer Schrift (Dynamic Type)? Dunkelmodus prüfen.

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

## WireGuard (Phase 2, Plan)
1. Erledigt: `WireGuardKonfig` liest die FRITZ!Box-Datei bzw. den QR-Inhalt (Schlüssel 32 Byte Base64, Adressen/Netze, Endpunkt mit Port, DNS, MTU, Keepalive) – getestet.
2. Packet-Tunnel-Erweiterung `HeimtunnelTunnel` (App-Erweiterung, `NEPacketTunnelProvider`) mit WireGuardKit (MIT, SPM `https://git.zx2c4.com/wireguard-apple`);
   wireguard-go wird über das `External Build System`-Ziel mit Go gebaut (macOS-Läufer von GitHub haben Go). Braucht App-ID-Fähigkeit „Network Extensions“
   (packet-tunnel-provider) für App und Erweiterung + App Group für die gemeinsame Ablage → in `scripts/asc_faehigkeiten.json` ergänzen, Hürde bleibt beim Inhaber.
3. Oberfläche: Einrichten-Schritt 1 „Art“ bekommt „WireGuard (QR-Code der FRITZ!Box)“; QR-Sucher mit `DataScannerViewController` (VisionKit, nur Kamera am Gerät,
   nichts verlässt das Handy) oder Datei-Import; privater Schlüssel in den Schlüsselbund. Kamera-Begründung in 8 Sprachen.
4. Tagebuch und Auto-Schutz gelten gleich (On-Demand-Regeln auf `NETunnelProviderManager`).
- Stand 15.12. (Teil 4): Nr. 3 Oberfläche gebaut – `Ansichten/WireGuardImport.swift`: `WireGuardImportAnsicht` (QR-Code scannen oder Datei wählen, Prüfung mit
  `WireGuardKonfig`, Zusammenfassung Router/Adresse/„geht über Zuhause“) und `WireGuardQRSucher` (DataScannerViewController, nur QR, auf dem Gerät).
  Kamera-Begründung in 8 Sprachen (InfoPlist.strings über texte/gen_strings.py), 21 neue Texte (wg.*). Bis die Erweiterung (Nr. 2) gebaut ist, bleibt der Weg
  ausgeblendet (`WireGuardFreigabe.sichtbar = false`), damit die App nichts verspricht, was sie noch nicht kann. Offen: Nr. 2 Erweiterung + Go-Bau, Schlüssel in den Schlüsselbund.

## WireGuard: wann „Verbunden“ stimmt (23.12.2026)
WireGuard kennt kein „verbunden“, es schweigt, wenn niemand antwortet. Deshalb entscheidet `Sources/Logik/HandschlagWaechter.swift` (Tests: `Tests/Runde5Tests.swift`):
- Aufbau: iOS erfährt „verbunden“ erst nach einem belegten Handschlag. Kommt in 15 s keiner, endet der Versuch mit „Zuhause antwortet nicht“. Fehlt in der Konfiguration ein Keepalive, gilt 25 s, damit das Anklopfen ohne Verkehr beginnt.
- Betrieb: alle 5 s ein Blick. Das Alter des Handschlags allein zählt nie (ruhende Leitung). Abgerissen heißt: über 750 Byte gesendet und 25 s nichts empfangen, oder kein Netz, oder WireGuard neu gestartet und noch ohne Handschlag. Dann `reasserting`: iOS und App zeigen „Unterbrochen“, nicht „Verbunden“.
- Aufgeben (24.12.2026, `HandschlagWaechter.sollAufgeben`, `Versuchspause.swift`, Tests `Tests/Runde6Tests.swift`): 60 s abgerissen mit Netz, dann beendet die Erweiterung den Tunnel und das Internet ist frei. Ohne Netz und nach Schlaf beginnt die Minute neu.
- Danach startet iOS den Tunnel „bei Bedarf“ sofort wieder, das lässt sich aus der Erweiterung nicht abstellen. Sie lehnt Starts in der Pause aber sofort ab: Abstände 0, 15, 30, 60, höchstens 120 s je Netz, ein Versuch dauert bis 15 s (im Dauerzustand rund 11 % der Zeit). Keine Pause nach einem Tipp in der App, in einem anderen Netz, beim Öffnen der App und mit Notbremse. Ohne Auto-Schutz (`providerConfiguration["auto"]`) gibt es keine Pause. Grenzen: Ist der Auto-Schutz an, sieht ein Start über den Schalter in den iOS-Einstellungen wie einer von ihm aus und kann bis zu 2 Minuten abgelehnt werden; zwei WLANs mit derselben Router-Adresse gelten als eines; wie iOS den Verkehr während eines Versuchs behandelt, ist am Gerät zu prüfen; bei IPSec/IKEv2 bestimmt iOS selbst.
- Mitteilung „Tunnel beendet“ (24.12.2026, `Ausfallmeldung.swift`): Die Erweiterung zeigt sie auf dem iPhone, wenn sie aufgibt, einmal je Ausfall, nie nach Trennen von Hand oder mit Notbremse; der nächste Handschlag zieht sie zurück. Gefragt wird einmal nach dem ersten gelungenen Verbinden, ändern lässt es sich unter „Ich“. Nur WireGuard: Beim iOS-eigenen VPN erfährt keine App vom Abbruch. Am Gerät ungeprüft.
- „Anmeldeseite öffnen“ (`TunnelController.anmeldeWeg`): öffnet Apples unverschlüsselte Prüfseite captive.apple.com in Safari, damit das WLAN seine Seite dazwischenschieben kann. WireGuard mit Auto-Schutz lehnt Starts so lange 2 Minuten ab und kommt dann von selbst; beim iOS-eigenen VPN und mit Notbremse schreibt die App eine Ausnahme (25.12.2026, `AnmeldeAusnahme.swift`): Nur dieses eine WLAN ruht (`NEOnDemandRuleIgnore` mit `ssidMatch`), alle anderen Regeln bleiben. Davor steht für dasselbe WLAN eine Verbinden-Regel mit `probeURL` (https, Apples Prüfseite): Antwortet sie, verbindet iOS beim nächsten Netzwechsel auch ohne die App, ein gleichnamiges anderes WLAN bleibt also nicht ausgenommen. Nennt iOS keinen WLAN-Namen, gelten beide Regeln für jedes nicht vertraute WLAN. Die Notbremse kennt bei iOS kein einzelnes WLAN, sie ruht so lange überall. Ende: nach jeder fertigen Prüfung, die freies Internet, ein anderes oder kein WLAN findet, spätestens nach 15 Minuten bei offener App oder beim nächsten Öffnen; im Hintergrund prüft die App noch etwa 20 Sekunden. Bleibt sie zu, erinnert eine Mitteilung (einmal angeboten). Name und Ende der Ausnahme liegen bis dahin in den Einstellungen der App auf dem iPhone. Am Gerät ungeprüft.
- Netz (25.12.2026, `NetzArt.swift`): WLAN, Mobilfunk, Kabel oder keines, gemessen über `NWPath`; nennt iOS keinen Anschluss (mögliche Folge der Notbremse), zählen die Netzgeräte mit Adresse. Daraus entstehen alle Sätze auf „Unterwegs“ in `StartLage.swift`; `KombinationenTests` prüft jede Kombination.
- Tagebuch: Verbindungen über Mitternacht teilt `TagebuchEintrag.jeTag` erst beim Anzeigen, gespeichert und geteilt wird die ganze.
- „Geschützt“ sagt die App nur mit Beleg: WireGuard mit IPv4 und IPv6 (Wege und eigene Adressen) oder Notbremse bei iOS an (`StartAnsicht.istBelegt`). Sonst „Tunnel steht“. Die Schutz-Zeile bei Störungen kommt aus `Schutzlage.swift`.
- IKEv2 fragt jede Minute, ob das Zuhause noch da ist (`deadPeerDetectionRate = .high`; Apples Vorgabe sind 10 Minuten).
- Erkannt wird ein ausgeschalteter Router mit Verkehr nach rund 30 s, bei ruhender Leitung rund 20 s nach dem fälligen Handschlag (gerechnet, nicht am Gerät gemessen).

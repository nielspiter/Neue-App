# Übergabe Heimtunnel / „Homevia“ (Projekt vpn) – Stand 18.12.2026 ca. 10:40 Wien (Teil 7, Konto 1, besitzer)

## Teil 7 (18.12.2026, Konto 1, ohne Wecker – auftraege.md 18.12. 09:00)
- Apple-App-IDs angelegt (Lauf „App-IDs und Fähigkeiten“ 50254768412 auf claude/vpn-leitbild): com.nielspiter.heimtunnel (Personal VPN, WLAN-Info,
  Network Extensions) und com.nielspiter.heimtunnel.tunnel (Network Extensions). App-Eintrag in App Store Connect fehlt weiter (Liste „TestFlight-Stand anzeigen“
  Lauf 50253655474) → einziger Blocker für TestFlight. Frage koordination/projektseite/fragen/vpn-appstore-eintrag.json (cznay1).
- Bildschirmfotos verbessert (Commit da5dcccc, Prüflauf CI 50254395142): Beispieldaten bei jedem Demo-Start neu (Tagebuch war leer), Demo-Preis 9,99 € auf der
  Bezahlseite nur mit -seedDemo, Strecken-Beschriftung ohne Überstand am Rand. Nach grüner CI: Lauf „Bildschirmfotos“ für Heimtunnel neu starten.
- BEGRUENDUNG.md (je Bildschirm mit Alternativen) und VORSTELLUNG.md geschrieben. cznay1: vpn.json, entscheidungen/vpn.md (neueste oben), HUERDEN, FUER_NIELS_AM_ENDE.
- Sobald der App-Eintrag existiert: `gh api -X POST repos/nielspiter/Neue-App/actions/workflows/testflight.yml/dispatches -f ref=claude/vpn-leitbild -f inputs[app]=Heimtunnel`,
  danach Ergebnis in vpn.json + VORSTELLUNG.md („Testversion auf TestFlight“).

- 14:18: **Testversion auf TestFlight** (Lauf 50309035453). Erster Versuch 50296487951 scheiterte an „missing entitlement …networkextension“ →
  neuer Schritt in .github/workflows/testflight.yml (nur dieser Zweig): signiert die in Config/archiv_berechtigungen.txt genannten Bundles vorläufig mit
  ihren Berechtigungen, dann exportiert Xcode normal. Beim Einmischen in hebc7k mitnehmen (Meldung an die Steuerung ist raus).
- CI 50277737589 (Commit a479b226) grün, 62 Tests. Bildschirmfotos 7-/9c- (Bezahlseite) nach dem letzten Umbau neu angestoßen.

- 15:00: Interne Testgruppe „Niels“ per Schnittstelle angelegt (scripts/asc_faehigkeiten.py, Schlüssel `interne_testgruppen`), Build 263 = IN_BETA_TESTING.
- Bildschirmfotos vollständig (Lauf 50314078406): Start, Tagebuch mit Beispielen, Bezahlseite DE/EN mit Preis und „Einmalkauf · kein Abo“.
- **Ziel erreicht (ENTSCHEIDUNGSWEG Nr. 11):** bevorzugte Fassung, BEGRUENDUNG.md, TestFlight, VORSTELLUNG.md. Offen nur bei Niels: Apple 5.4, Markenprüfung,
  Datenschutzseite, Einreichen. Nächste Runde: Rückmeldungen aus TestFlight einarbeiten (projektseite/antworten/, Kommentare).

## Früher (Teil 5/6)
Übergabe Heimtunnel / „Homevia“ (Projekt vpn) – Stand 15.12.2026 ca. 03:15 Wien (Teil 5, session_017o49zEavNyRo44MjDZQn4N)
Nachfolger: „1 App-Programmierung › VPN (Teil 6)“ = session_017o49zErx2y9ZtBNYkrThvx. Wecker NEU trig_01QSXGcx71rxDS3WZU1KUGzP (stündlich :50, weckt Teil 6). Alter Wecker trig_01CW7zjcep5VoU94adVJcvKe pausiert (Löschen vom Auto-Modus blockiert) – keinen weiteren anlegen.


Teil 5 = session_017o49zEavNyRo44MjDZQn4N (gestartet 15.12. ca. 01:30 Wien), Wecker trig_01CW7zjcep5VoU94adVJcvKe weckt Teil 5 (alter trig_01JzVU46… gelöscht).

Chat: „1 App-Programmierung › VPN (Teil 3)“ session_017o49zAdvr1tLyhSRizxfLW (Konto 2). Zweig: claude/vpn-leitbild (von hebc7k). Wecker „Wecker › VPN (stündlich)“ = trig_01CW7zjcep5VoU94adVJcvKe (weckt Teil 4, session_017o49zB2KUwiErttTzaPxq7) – keinen neuen anlegen. Alte Wecker trig_01RSjxZtpZnDfdurFJDeoZgt (Teil 1) und trig_01866guz9NthajWw4hSee66L (Teil 2) sind pausiert (Löschen vom Auto-Modus blockiert).
Koordination (cznay1): koordination/entscheidungen/vpn.md, HUERDEN.md (5 vpn-Zeilen), projektseite/projekte/vpn.json, fragen/vpn-entwuerfe.json, STILREGISTER (5 Heimtunnel-Zeilen).
cznay1 pushen: Arbeitsbaum `git worktree add <scratch>/cz origin/claude/project-thread-cznay1`; Anhänge-Konflikte (meldungen, auftraege, anfrage.txt, STILREGISTER) beide Seiten behalten.

## Erledigt
- Leitbild NordVPN (LEITBILD.md), Soll mit eigener Nische (Tunnel zum eigenen Router, kein Server-Abo), Kein KI-Look, Markenzeichen, Abschnitt „Marke und Gestaltung“.
- Entwürfe F2 (entwuerfe/): 5 Grundstile, 7 Bildschirme × 5 Varianten; Platz 1 = Stil „Statuslampen“ + überall Variante 2 (Mittel Claude + blinder Zweitbewerter 4,15–4,47).
  „Liniennetz“ fiel bei der KI-Look-Prüfung durch. Vorab freigegeben (18:15 A).
- App Phase 1 gebaut (TECHNIK.md): NEVPNManager IPSec(FRITZ!Box XAuth)/IKEv2, Auto-Schutz-Regeln (On-Demand), WLAN-Prüfung mit Herkunft gemessen/vermutet/nicht prüfbar,
  Tagebuch, Einmalkauf Plus 9,99 € (StoreKit 2), 8 Sprachen + Sprachwahl, 34 Tests, Platz-1-Stil zentral in HTStyle (5 Stile umschaltbar). check_strings grün.
- scripts/aktive_apps.txt (+Heimtunnel) und scripts/asc_faehigkeiten.json (PERSONAL_VPN, ACCESS_WIFI_INFORMATION) NUR auf diesem Zweig ergänzt (Steuerung gebeten, beim Einmischen zu übernehmen).
- Marke (marke/): 11 Namen, vorläufig **Homevia**, Logo homevia-2; Ordner/Bundle bleiben vorerst Heimtunnel.
- Astra-Zeilen in anfrage.txt (cznay1): frage-design-vpn-entwurf-1, frage-design-vpn-1, frage-name-vpn-1, frage-logo-vpn-1. Ergebnisse kommen als docs/qualitaet/gegenlesen/<name>.md auf cznay1.

## Ergebnisse seit 23:15
- CI-Prüflauf 49339433403 (Commit ae80205f): **grün** – Bau + alle Tests (34) für Heimtunnel bestanden.
- TestFlight-Lauf 49345781176: **gescheitert** mit „exportArchive Error Downloading App Information“ = es gibt noch keinen App-Eintrag in App Store Connect
  für com.nielspiter.heimtunnel (Hürde „App-Store-Einträge je App anlegen – Inhaber“). Nach dem Anlegen (Name: vorläufig Homevia) erneut:
  `gh api -X POST repos/nielspiter/Neue-App/actions/workflows/testflight.yml/dispatches -f ref=claude/vpn-leitbild -f inputs[app]=Heimtunnel`.
- Astra-Ergebnisse für vpn (frage-design-vpn-entwurf-1, frage-design-vpn-1, frage-name-vpn-1, frage-logo-vpn-1) lagen um 21:45 UTC noch NICHT vor (Warteschlange).

## Teil 2 (ab 14.12. ca. 21:45 Wien) – erledigt
- Video-Auftrag Variante C auf cznay1 (docs/leitbild/videos/auftraege.md, Abschnitt VPN, Nachtrag 21:55): Stand 53 (11 FRITZ!/WG, 18 NordVPN, 9 ExpressVPN, 15 Surfshark),
  nachbestellt +27 NordVPN, +15 Proton VPN, +15 WireGuard/Router (Tailscale, UniFi, FRITZ!OS 8). Katalog liegt: docs/leitbild/videos/Heimtunnel/BILDSCHIRME.md.
- Nachbesserung mit 53 Videos (entwuerfe/abstimmung.md, Tabelle): **Notbremse** (Kill Switch, `TunnelVerkehr`, Plus, Profil), **Pause mit Zeitwahl** 15 Min./1 Std./24 Std.
  + Mitteilung (`AutoPause`, Startseite), **WireGuard Schritt 1** (`WireGuardKonfig` liest FRITZ!Box-Datei/QR), Rest bestätigt. 11 neue Tests (gesamt 45).
- **Store-Texte 8 Sprachen**: STORE.md (Quelle texte/store_texte.py, Längen geprüft). Anrede du wie in der App.
- Astra-Zeilen neu: frage-store-vpn-1, frage-uebersetzung-vpn-1 (anfrage.txt Ende). Warteschlange ca. 90 Zeilen, 8 je Lauf → Ergebnisse erst in vielen Stunden.
- Projektseite vpn.json (Aufgaben 36–39 neu, Stand, Ergebnis Store-Texte) und Meldung an die Steuerung geschrieben.
- Prüflauf: CI 49390973259 (Commit 41e09263) – Ergebnis prüfen (Bau + 45 Tests). Alter Lauf 49389997321 abgebrochen (ersetzt).

## Neue Regeln seit Start (bitte lesen: SOLL.md Nachträge 19:40, 19:50, 20:20, 23:40; auftraege.md 19:50 „Vollgas“, 23:40)
- Variante C: 45 Videos NordVPN + 15 + 15 (Nr. 2 Proton VPN, Nr. 3 Surfshark oder WireGuard-App) über den Video-Chat (docs/leitbild/videos/auftraege.md ergänzen),
  Bildschirm-Katalog, ≥ 6 Designvorlagen (3 Claude + 3 Astra), Nachbesserung bei 30/45/75 Videos. Freigabe-Sperre bis dahin (Bauen/TestFlight laufen weiter).
- Bei Guthaben-Fehlern: Zeile „GUTHABEN“ in meldungen + Frage auf der Projektseite.

## Astra-Ergebnisse (Runde 1) – eingetragen
- Name: Einigung **Homevia** (marke/name.md, Abschnitt Ergebnis). Logo: Einigung **homevia-2 = G „Router unter Dach“** (marke/logo/LOGO.md; Astra-Verbesserungen: Abstand Dach/Gerät, Leuchten-Abstände).
- Design (frage-design-vpn-entwurf-1, frage-design-vpn-1), Store (frage-store-vpn-1), Übersetzung (frage-uebersetzung-vpn-1): noch in der Warteschlange.

## Teil 3 (ab 14.12. ca. 23:00 Wien) – erledigt
- Auftrag 23:05 (Stufe Claude): 3 leichte Grundstile **Klarlicht** (#FFFFFF, #0E9F6E, SUSE), **Lagune**, **Stillgrau**; 7 Bildschirme × 4 neue Varianten
  (entwuerfe/quellen/s_*.py, Werkzeuge basis.py/bauen.py/render.js/vorschau.js); alte Entwürfe in entwuerfe/alt/. Frage fragen/vpn-entwuerfe-v2.json (cznay1).
- Klarlicht vorläufig in HTStyle eingebaut (aktiv = .klarlicht; leichte Haupt-/Schiebe-/Wippschalter; alte Stile bleiben umschaltbar), Schriften SUSE + Azeret Mono,
  Test GrundstilTests. Prüflauf CI 49402690215 (Commit e686035b) – Ergebnis prüfen.
- Name **Homevia** in der App (CFBundleDisplayName, Texte 8 Sprachen, KonfigName „Homevia · …“ erkennt alte „Heimtunnel · …“). Logo leicht: marke/logo/homevia-2-leicht-a/b/c (Empfehlung a).
- Astra eingereiht (cznay1 anfrage.txt): frage-prio-design-vpn-entwurf-2 (Astra entwirft 3 leichte Stile + 14 Varianten), frage-design-vpn-v2-1 (blinde Bewertung,
  Tafeln eingabe/design-vpn/vpn2-*.jpg). Blinder Claude-Zweitprüfer gestartet → Ergebnis in entwuerfe/abstimmung.md eintragen.

- Runde 1 Abstimmung (entwuerfe/abstimmung.md): Claude + blinder Zweitprüfer einig bei Start 2, WLAN 2, Zuhause 2, Einrichten 3, Bezahlen 2; Tagebuch 2 vs 4 Gleichstand,
  Profil 2 knapp vorn; Stil Claude Klarlicht vs Zweitprüfer Stillgrau (Lagune fällt aus).
- Die 5 einigen Bildschirme sind in SwiftUI umgebaut (Commit c838e1b2, Prüflauf läuft – NICHT lokal kompiliert!). Unsichere Stellen laut Bau-Agent:
  BezahlAnsicht `Decimal(0).formatted(p.priceFormatStyle)` (import StoreKit ergänzt), StartAnsicht TimelineView(.everyMinute), Bausteine.swift SchrittHalt
  (generisch, Etikett `stand:` vs Methode `stand(s)`), Bausteine.swift ~183 lineWidth Int/CGFloat, EinrichtenAnsicht Text in ToolbarItem, StreckeAnsicht enum Halt.
  Nicht umgesetzt: Antwortzeit-Zahl (keine Messung), QR-Sucher (WireGuard Schritt 2), grüne Text-Wörter nur ~3:1 Kontrast → dunkleres Text-Grün in HTStyle ergänzen.
  26 neue Text-Schlüssel (texte_d.py); unbenutzt: pay.headline, pay.once.word, pay.once.detail, homes.count, homes.standard, homes.thisphone.

## Teil 4 (ab 15.12. ca. 00:10 Wien, session_017o49zB2KUwiErttTzaPxq7) – erledigt
- NEU bindend: koordination/DESIGN_STANDARD.md (auftraege.md 23:25) – Grün als Markenfarbe verboten → **Grundstil Stillgrau** eingebaut (HTStyle.aktiv = .stillgrau:
  Weiß, Flächen #F6F7F9, Grafit #17181B, Limette #A6D93A nur Punkt, SF Pro über Schriftnamen „System-…“, Azeret Mono klein). Klarlicht bleibt umschaltbar.
  Test `testMarkenfarbeErlaubt`, Schrift-Test erlaubt „System-…“. Strecke „Tunnel an“ jetzt Grafit, Schiebeschalter an = Grafit.
- **Tagebuch F2** (Variante 2 + „Nach Orten“ aus 4; Logik `ausreisser`, `nachOrten`, `OrtZusammenfassung` + Test) und **Profil F2** (Kopf „Ich“ + Plus-Stand, Untertitel,
  Pillen, Datenschutz-Satz) eingebaut; Texte texte/texte_e.py (gen_strings liest a–e).
- **App-Symbol** = marke/logo/homevia-2-stillgrau.svg (Grafit, Limetten-Leuchte) → AppIcon/icon.png.
- **WireGuard Schritt 2, Oberfläche**: Ansichten/WireGuardImport.swift (QR-Sucher VisionKit + Datei-Import + Prüfung), ausgeblendet (`WireGuardFreigabe.sichtbar = false`),
  NSCameraUsageDescription + InfoPlist.strings 8 Sprachen, wg.*-Texte. Offen: Packet-Tunnel-Erweiterung + Go-Bau, Schlüssel in den Schlüsselbund, Einbau in Einrichten.
- cznay1: Stilregister (Homevia Stillgrau, Akzent Schwarz/Monochrom reserviert; Klarlicht „ersetzt“), entscheidungen/vpn.md, meldungen, vpn.json; Astra-Aufträge
  design-vpn-entwurf-auftrag.md / design-vpn-v2-auftrag.md um den Standard ergänzt. Astra-Ergebnisse Design/Store/Übersetzung lagen 00:50 noch NICHT vor.
- Prüfläufe: c838e1b2 und 73534911 wurden ersetzt (nie gestartet, Warteschlange ~26 Läufe). **Aktueller Lauf 49406660681 (Commit a641d287) = alles zusammen
  (c838 + Stillgrau + Tagebuch/Profil + WireGuard-Oberfläche)** = **GRÜN** (Bau + 49 Tests, 15.12. ca. 01:30).

## Teil 5 (ab 15.12. ca. 01:45 Wien, session_017o49zEavNyRo44MjDZQn4N) – Stand
- Astra frage-prio-design-vpn-entwurf-2 abgeholt (3 Stile + 14 Entwürfe). HTML → entwuerfe/astra/ (rendern.py, render_astra.js, vergleich.js; Bilder astra/bilder/).
  Astras Stile alle im Stilregister vergeben → **Stillgrau bleibt**. Abstimmung Runde 2 (entwuerfe/abstimmung.md): Platz 1 neu = Astra 1-a Start, 4-a(+4-b) Einrichten,
  5-a Tagebuch, 6-a Profil, 7-b Bezahlen; Claude bleibt bei WLAN-2 und Zuhause-2. Umbau in SwiftUI durch Unter-Agent (texte/texte_f.py).
- WireGuard Schritt 2 Nr. 2: Ziel `HeimtunnelTunnel` (Tunnel/: PacketTunnelProvider mit WireGuardKit 1.0.16-27, WireGuardUebersetzung, TunnelSchluesselbund),
  Ziel `WireGuardGoBridge` (External Build, Tunnel/wg_go_bauen.sh: Go-Suche, Simulator GOOS ios, Patch darf scheitern), App: Dienste/WireGuardVerwaltung.swift
  (NETunnelProviderManager, Schlüsselbund, Laufzeitwerte) + Tests/WireGuardSchritt2Tests.swift. Berechtigungen: packet-tunnel-provider + keychain-access-groups
  (App + Erweiterung), scripts/asc_faehigkeiten.json (NETWORK_EXTENSIONS, Zusatz-ID com.nielspiter.heimtunnel.tunnel). Go-Patch lokal mit Go 1.24 geprüft (passt),
  wireguard-go-Pakete kompilieren für ios/arm64. Noch offen: TunnelArt `.wireGuard` + Einrichten-Weg + TunnelController-Weiche, dann `WireGuardFreigabe.sichtbar = true`.
- Merge-Commits immer mit `-m "… [skip ci]"` (ein Merge ohne skip ci hat 49410425580 ausgelöst → abgebrochen).

- Runde 3 (Astra blind frage-design-vpn-v2-1): Stillgrau Rang 1, „keine weitere Stilrunde“ → Design ABGESCHLOSSEN (abstimmung.md Abschnitt Runde 3).
  Umbau durch Unter-Agent fertig: Start 1-a, Einrichten 4-a + Menüfinder (IPSec-Weg System › FRITZ!Box-Benutzer › VPN), Tagebuch 5-a (Einträge mit zuhauseName/automatisch,
  `nachTagen()`, Tests/TagebuchTageTests.swift), Profil 6-a (+ Unterseiten), Bezahlen 7-b (+ Gratis/Plus-Vergleich, Familienfreigabe nur wenn `isFamilyShareable`),
  WLAN „Zuerst anmelden“, Zuhause „kein Konto“. Texte texte/texte_f.py (68 Schlüssel). Sicherheits-Sätze nach Astra 4.4 entschärft (check.enc.*, profile.privacy.lead, route.unprotected).
  Unsichere Kompilierstellen laut Agent: ProfilAnsicht 96/175/182 NavigationLink, RootView 53 MainActor-Zugriff, EinrichtenAnsicht ~120 ebene()/fixedSize,
  NummerSchritt @ViewBuilder var zusatz, BezahlAnsicht 180 isFamilyShareable, TagebuchAnsicht 77 let im ViewBuilder.
- Prüflauf 49441304359 scheiterte an der Paket-Auflösung (WireGuardKit Package.swift 5.3: „v12 is unavailable“) → WireGuardKit als Kopie in Vendor/WireGuardKit (tools 5.9). **NEUER Prüflauf zum Commit „Vendor WireGuardKit“ (Teil 5, ca. 03:00) auswerten – NICHT 49441304359.** Alt: – Ergebnis prüfen; bei Fehlern: `gh api repos/nielspiter/Neue-App/actions/jobs/<id>/logs | grep -E "error:|wg_go|warning: Go" | head -60`.
  Größtes Risiko: Ziel WireGuardGoBridge (Go auf dem CI-Mac, SourcePackages-Pfad, Simulator). Notfall-Ausweg: in project.yml die Abhängigkeit `- target: HeimtunnelTunnel`
  der App auskommentieren (Erweiterung baut dann nicht mit) und getrennt reparieren.
- Entwurfs-Frage projektseite/fragen/vpn-entwuerfe-v2.json (cznay1) neu: Stillgrau-Bilder (entwuerfe/bilder neu gerendert, stile.json Stillgrau = empfehlung), Astra-Varianten.

## Teil 6 (ab 15.12. ca. 03:00 Wien, session_017o49zErx2y9ZtBNYkrThvx) – Stand
- Prüflauf 49441304359 rot: Xcode 26 lehnt WireGuardKit-Paketbeschreibung (tools 5.3) ab. Teil 5 hatte schon repariert (67dda23f: Vendor/WireGuardKit,
  tools 5.9, Go-Brücke liest aus Vendor) → **Prüflauf 49441752805** (Commit 67dda23f) – Ergebnis prüfen.
- **WireGuard Nr. 3 gebaut** (Commit nach 67dda23f, [skip ci], NICHT kompiliert): `TunnelArt.wireGuard` (+ `textKey`), `HomeTunnel.wireGuard(name:ersatzName:konfig:)`,
  `AppDaten.anlegenWireGuard` (wg-quick-Text in den Schlüsselbund unter `<id>.wireguard`, Verweis in `passwortRef`), TunnelController: `manager` ist jetzt
  `var NEVPNManager` (iOS-VPN oder NETunnelProviderManager), `laden()` nimmt eingeschaltete WireGuard-Konfiguration, `uebernehmen` verzweigt auf
  `WireGuardVerwaltung.einrichten(home, autoSchutz:)`, `wireGuardAufraeumen(id)` beim Löschen. Einrichten: Hinweis + Knopf „Mit WireGuard einrichten“ →
  Blatt WireGuardImportAnsicht (QR/Datei, Name, „Diese Einstellungen nehmen“) → anlegen + iOS-Abfrage. `WireGuardFreigabe.sichtbar = true`.
  Texte texte/texte_g.py (4 neu), kind.wireguard = „WireGuard“. Tests/WireGuardSchritt3Tests.swift (6). Nächster Prüflauf erst nach 49441752805.
- Prüfläufe: 49441752805 rot (WireGuardKitC.h ohne <sys/types.h> → ergänzt, HERKUNFT.md), 49443143995 rot (doppeltes `fehlerText` in EinrichtenAnsicht → entfernt),
  **49444379661 (Commit 369deb43) GRÜN: Bau inkl. Tunnel-Erweiterung + Go-Brücke, 62 Tests.** WireGuard ist damit gebaut, getestet (ohne Gerät) und sichtbar.
- STORE.md (texte/store_texte.py): WireGuard-Punkt + „(IPSec, IKEv2 oder WireGuard)“ + Markenhinweis in 8 Sprachen; WireGuard bewusst kein Stichwort (gleichnamige App).
- Astra frage-store-vpn-1 + frage-uebersetzung-vpn-1 eingearbeitet (Unter-Agent, 04:30): Store-Texte neu in 8 Sprachen (mit WireGuard), 178 App-Texte korrigiert,
  Umbenennungen Notbremse (EN „Disconnect protection“ usw., DE bleibt), Tagebuch (EN „History“, ES/IT/PT), Übersicht entwuerfe/astra_runde_store_uebersetzung.md,
  PRUEFNOTIZ.md (Review Notes EN + Prüfliste: Apple 5.4 Organisation, Datenschutz-Bildschirm vor erster VPN-Einrichtung fehlt noch → nächste Aufgabe).
- Aufklärungs-Bildschirm „Deine VPN-Verbindung und deine Daten“ (Ansichten/VPNDatenHinweis.swift, Texte vpninfo.* in texte_g.py): einmal vor dem ersten
  Einrichten (Overlay in EinrichtenAnsicht, @AppStorage vpnDatenHinweisGesehen) und dauerhaft im Profil › Datenschutz. Prüflauf 49447807887 GRÜN (62 Tests, Stand Commit 2e3f66a3). Entwurf Datenschutz-/Hilfeseite: docs/homevia/privacy.html + support.html (cznay1), Inhaber trägt Name/Anschrift/E-Mail ein; danach Link in App (Profil › Datenschutz) + App Store Connect.
- Erledigt (war offen): Astra-Ergebnisse, Test auf echtem Gerät (TestFlight, wartet auf App-Eintrag + Zusatz-ID .tunnel).

- 07:55: Bildschirmfotos (screenshots.txt: + 4-aufklaerung, 4b-einrichten, 9-en-*) – Lauf 49482847509; Ergebnis in docs/screenshots/ ansehen, Fehler in der Darstellung beheben.

## Nächste Schritte für Teil 6
1. Prüflauf 49441304359 auswerten, Fehler beheben (ein Lauf zur Zeit).
2. WireGuard Nr. 3: `TunnelArt.wireGuard` (Achtung: Bedienung.swift:~188 switch, ZuhauseAnsicht Art-Text, AppDaten, EinrichtenAnsicht), HomeTunnel ohne Konto/Kennwort,
   TunnelController-Weiche auf `WireGuardVerwaltung` (NETunnelProviderManager; Status über `connection`), Einrichten: WireGuardImportAnsicht → Zuhause anlegen
   (konfigText in den Schlüsselbund), dann `WireGuardFreigabe.sichtbar = true`, Tests, Prüflauf. Danach WireGuard in STORE.md.
3. Astra Store (frage-store-vpn-1) / Übersetzung (frage-uebersetzung-vpn-1) abholen, sobald da. TestFlight nach App-Eintrag (Inhaber; neu auch Zusatz-ID .tunnel).

## Nächste Schritte für Teil 5 (erledigt bis auf WireGuard Nr. 3) (Reihenfolge)
1. Astra-Ergebnisse frage-prio-design-vpn-entwurf-2 / frage-design-vpn-v2-1 (docs/qualitaet/gegenlesen/ auf cznay1) abholen, Astras HTML nach entwuerfe/astra/
   rendern (basis.py/render.js), Abstimmung Runde 2/3 in entwuerfe/abstimmung.md; bleibt Stillgrau vorn → nichts ändern, sonst HTStyle.aktiv tauschen.
   Store (frage-store-vpn-1) und Übersetzung (frage-uebersetzung-vpn-1) einarbeiten.
2. WireGuard Schritt 2 Nr. 2: Packet-Tunnel-Erweiterung (project.yml Ziel app-extension, WireGuardKit SPM, Go-Bau), Schlüssel in den Schlüsselbund, Einrichten-Weg
   mit WireGuardImportAnsicht, dann `WireGuardFreigabe.sichtbar = true`. Eigener Prüflauf (Risiko: Go/External Build auf dem CI-Mac).
3. Neue Entwurfs-Frage fragen/vpn-entwuerfe-v2.json nach Standard 23:25 nachziehen (Bilder Stillgrau), Bildschirmfotos je Sprache, TestFlight sobald App-Eintrag da.

## Läuft / Nächste Schritte (Teil 4, älter)
0. Abstimmung Fassung 2 (Runde 2 mit Astra; Tagebuch/Profil/Stil offen, danach Tagebuch + Profil in SwiftUI; ggf. Stil auf Stillgrau): Zweitprüfer + Astra (frage-design-vpn-v2-1, frage-prio-design-vpn-entwurf-2 → Astra-HTML nach entwuerfe/astra/ rendern) → bis 3 Runden →
   Platz 1 je Bildschirm in die Ansichten (StartAnsicht, WLAN, Zuhause, Einrichten, Tagebuch, Profil, Bezahlen) einbauen; Grundstil in HTStyle.aktiv. Logo leicht a als App-Symbol.
1. CI-Lauf zu Commit c838e1b2 (Branch claude/vpn-leitbild) prüfen (`gh api "repos/nielspiter/Neue-App/actions/runs?branch=claude/vpn-leitbild&per_page=3"`); bei Fehlern Log, beheben, ein Lauf.
2. (erledigt bis auf App-Symbol) CFBundleDisplayName „Homevia“ (project.yml + texte/gen_strings.py InfoPlist), App-Name in Texten (Heimtunnel Plus → Homevia Plus, KonfigName-Präfix
   nur mit Migration!), App-Symbol aus marke/logo homevia-2 (nach Leichtigkeits-Prüfung). Ordner/Bundle bleiben Heimtunnel.
3. Weitere Astra-Ergebnisse abholen (Design, Store, Übersetzung) → einarbeiten. Nie parallel Läufe starten.
4. WireGuard Schritt 2 (TECHNIK.md „WireGuard (Phase 2, Plan)“). Danach WireGuard in STORE.md.
5. Videos bei 75 → zweite Nachbesserung. 6. TestFlight erneut, sobald der App-Eintrag existiert. Bildschirmfotos je Sprache.

## Hürden
Apple 5.4 (VPN nur Organisation; Inhaber Einzelperson) · Personal-VPN-Berechtigung · Werbeaussagen/FRITZ!Box · Name Homevia Markenprüfung · Anbieter-Server nur Option.

## Meilensteine (Schätzung)
Entwürfe + Astra 16.12. · Testversion 1 21.12. · WireGuard 28.12. · Sprachen geprüft 30.12. · Freigabe-Prüfung 08.01.2027 · App Store 15.01.2027 (nach Ja + Klärung 5.4).

## 21.12.2026: Funktionsprüfung und Design umgesetzt
- Tagebuch: Beginn/Ende von WireGuard schreibt die Erweiterung in den gemeinsamen Schlüsselbund (`Logik/VerbindungsProtokoll.swift`, keine App-Gruppe nötig). IPsec/IKEv2: Dauer nur, wenn die App das Ende gesehen hat, sonst „Dauer unbekannt“ (`Logik/VerbindungsUhr.swift`).
- WLAN-Name wird beim Verbindungsbeginn gemerkt; bei Netzwechsel und Rückkehr prüft Homevia neu (`Dienste/NetzWaechter.swift`).
- „Nur Heimnetz“ (AllowedIPs ohne 0.0.0.0/0) hat eigenen Satz und schmale Röhre. Zielwechsel nimmt den Auto-Schutz mit oder sagt, wohin er noch führt. Nach einer anderen VPN-App wählt sich Homevia selbst wieder.
- Zuhause lässt sich bearbeiten (auch WireGuard); Löschen steckt im Bearbeiten-Blatt.
- Design: Röhre statt dünner Linie, Start gekürzt, Schrift ab 13 pt, Datenhinweis in drei Aussagen. `-demoVerbunden YES` zeigt den verbundenen Zustand für Bildschirmfotos.
- Offen: P1 Tunnel am echten Router (Inhaber), Gerätetest zu P2 (Eintrag bei beendeter App) und P6.

## 28.12.2026: Funktion FM1 bis FM3
- FM1: Neues Zuhause (FRITZ!Box-IPsec, IKEv2) ohne Namensseite; Name aus dem Vorschlag, nie doppelt („FRITZ!Box 2“), änderbar unter „Bearbeiten“. „Fertig“ auf der Tastatur schließt nur die Tastatur, angelegt wird mit dem Knopf.
- FM2: Steht ein WireGuard-Tunnel, zeigt „Unterwegs“ Datenmenge und letzten Handschlag (`TunnelController.messwerteLesen`, alle 10 s, nichts wird gespeichert). IPsec/IKEv2: keine Zeile, iOS nennt dort nichts.
- FM3: Kurzbefehle „Nach Hause tunneln“ und „Tunnel trennen“ (`Sources/Kurzbefehle.swift`), ohne die App zu öffnen, nur am entsperrten iPhone. Kontrollzentrum (ab iOS 18) und Widget über die Kurzbefehle-App; ein eigenes Widget-Ziel gibt es nicht.
- Am Gerät ungeprüft: Antwort der Erweiterung auf „get“, Kurzbefehle bei beendeter App, Siri-Sätze.

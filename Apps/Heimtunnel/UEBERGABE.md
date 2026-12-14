# Übergabe Heimtunnel / vorläufig „Homevia“ (Projekt vpn) – Stand 14.12.2026 ca. 22:25 Wien (Teil 2 arbeitet)

Chat: „1 App-Programmierung › VPN“ (Konto 2). Zweig: claude/vpn-leitbild (von hebc7k). Wecker „Wecker › VPN (stündlich)“ = trig_01866guz9NthajWw4hSee66L (weckt Teil 2, session_017o49zCWWujjF5sm5K1s5Cz) – keinen neuen anlegen. Alter Wecker trig_01RSjxZtpZnDfdurFJDeoZgt (Teil 1) ist pausiert; Löschen wurde vom Auto-Modus blockiert, darf so bleiben.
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

## Läuft / Nächste Schritte
1. CI 49390973259 prüfen; bei Fehlern Log (`gh api repos/nielspiter/Neue-App/actions/jobs/<id>/logs | grep "error:"`), beheben, ein neuer Lauf.
2. Astra-Ergebnisse abholen (docs/qualitaet/gegenlesen/frage-{design-vpn-entwurf,design-vpn,name-vpn,logo-vpn,store-vpn,uebersetzung-vpn}-1.md auf cznay1):
   Astras HTML nach entwuerfe/astra/ rendern (Playwright), Runde 2/3 als neue Zeilen (…-2), Ergebnis einbauen; Kosten in docs/qualitaet/kosten.md.
   Nie parallel: Lauf nur starten, wenn kein „Konzept-Gegenlesen“ läuft.
3. Nach Namens-Einigung: CFBundleDisplayName (project.yml + gen_strings.py InfoPlist), App-Symbol aus marke/logo, App-Name in Texten, STORE.md.
4. WireGuard Schritt 2 (TECHNIK.md „WireGuard (Phase 2, Plan)“): Packet-Tunnel-Erweiterung + WireGuardKit (Go in CI), QR-Sucher, App Group;
   Fähigkeiten in scripts/asc_faehigkeiten.json. Danach WireGuard in STORE.md aufnehmen.
5. Videos bei 75 → zweite Nachbesserung (Katalog neu lesen, abstimmung.md).
6. TestFlight erneut, sobald der App-Eintrag existiert (Befehl oben). Bildschirmfotos je Sprache (screenshots.txt).

## Hürden
Apple 5.4 (VPN nur Organisation; Inhaber Einzelperson) · Personal-VPN-Berechtigung · Werbeaussagen/FRITZ!Box · Name Homevia Markenprüfung · Anbieter-Server nur Option.

## Meilensteine (Schätzung)
Entwürfe + Astra 16.12. · Testversion 1 21.12. · WireGuard 28.12. · Sprachen geprüft 30.12. · Freigabe-Prüfung 08.01.2027 · App Store 15.01.2027 (nach Ja + Klärung 5.4).

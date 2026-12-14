# Übergabe Heimtunnel / vorläufig „Homevia“ (Projekt vpn) – Stand 14.12.2026 ca. 23:15 Wien

Chat: „1 App-Programmierung › VPN“ (Konto 2). Zweig: claude/vpn-leitbild (von hebc7k). Wecker „Wecker › VPN (stündlich)“ existiert (trig_01RSjxZtpZnDfdurFJDeoZgt) – keinen neuen anlegen.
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

## Läuft / Nächste Schritte
1. CI-Prüflauf für Commit ae80205f (macOS-Warteschlange lang). Bei Fehlern: Log lesen (gh api …/actions/jobs/<id>/logs | grep "error:"), beheben, ein neuer Lauf.
2. Astra-Ergebnisse abholen (Design-Entwurf, Abstimmung R1, Name, Logo) → Astras HTML nach entwuerfe/astra/ rendern, Runde 2/3, Ergebnis einbauen; Kosten in docs/qualitaet/kosten.md.
   Läuft kein „Konzept-Gegenlesen“ und sind Zeilen offen: `gh api -X POST repos/nielspiter/Neue-App/actions/workflows/gegenlesen.yml/dispatches -f ref=claude/project-thread-cznay1`.
3. Nach Namens-Einigung: Anzeigename/Store-Name umstellen (CFBundleDisplayName), App-Symbol aus marke/logo in Assets.
4. TestFlight (testflight.yml) nach grünem Lauf; Hürde: Personal-VPN-Fähigkeit muss für die App-ID angelegt werden (asc_faehigkeiten).
5. Phase 2 WireGuard (QR) über Packet-Tunnel-Erweiterung; Übersetzungen gegenlesen lassen; Store-Texte 8 Sprachen.

## Hürden
Apple 5.4 (VPN nur Organisation; Inhaber Einzelperson) · Personal-VPN-Berechtigung · Werbeaussagen/FRITZ!Box · Name Homevia Markenprüfung · Anbieter-Server nur Option.

## Meilensteine (Schätzung)
Entwürfe + Astra 16.12. · Testversion 1 21.12. · WireGuard 28.12. · Sprachen geprüft 30.12. · Freigabe-Prüfung 08.01.2027 · App Store 15.01.2027 (nach Ja + Klärung 5.4).

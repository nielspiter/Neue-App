# Homevia (Ordner Heimtunnel, Projekt `vpn`): Begründung je Bildschirm, mit Alternativen

Stand 18.12.2026 · Konto 1 · Zweig `claude/vpn-leitbild` · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 8–11 (Zweig `claude/project-thread-cznay1`).
Bilder der gewählten Fassung: `docs/screenshots/Heimtunnel-*.jpg` (dieser Zweig). Alternativen als Bilder:
`Apps/Heimtunnel/entwuerfe/bilder/<Bildschirm>-<1…5>.jpg` (Claude-Varianten, 1 = Nachzeichnung NordVPN, nie gebaut) und
`entwuerfe/astra/bilder/<n>-a|b-stillgrau.jpg` (Astras Varianten in unseren Farben), zum Durchklicken `entwuerfe/auswahl.html`.
Abstimmung mit Punktzahlen: `entwuerfe/abstimmung.md`. Entscheidungsweg: `koordination/entscheidungen/vpn.md` (cznay1).

## Ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Zweck / Nische | **Sicherer Tunnel nach Hause** (zur eigenen FRITZ!Box oder zum eigenen Router), Auto-Schutz in fremden WLANs, WLAN-Prüfung, Tagebuch | Marktführer NordVPN verkauft Server-Abos (`LEITBILD.md`); eigene Server kosten Geld und Verträge (Startauftrag). Ein Tunnel zum eigenen Router braucht keinen Server, ist echter eigener Nutzen (Apple 4.3): Einrichtung mit Menüfinder, Auto-Schutz in fremden WLANs und ehrliche WLAN-Prüfung in einer App (`SOLL.md`) | Klassischer Server-VPN mit Länderwahl (besser für Streaming im Ausland, braucht Anbieter-Vertrag → `FUER_NIELS_AM_ENDE.md`) | Anbieter-Server als spätere Zusatzart vorgesehen (`TunnelArt` ist erweiterbar) |
| Name | **Homevia** | Claude und Astra unabhängig Platz 1 von 19 Namen (`marke/name.md`), in 8 Sprachen aussprechbar, sagt „Weg nach Hause“ | CasaPing (Platz 2, verspielter), Tunelo (Platz 3), Heimtunnel (nur deutsch verständlich) | Umstellen = Texte + `CFBundleDisplayName`; Bundle-ID bleibt `com.nielspiter.heimtunnel` |
| Logo | **homevia-2 Stillgrau** – Router unter Dach, Grafit, eine Limetten-Leuchte | Einigung Claude + Astra Runde 1 (`marke/logo/LOGO.md`), passt zum Grundstil | homevia-2-leicht-a/b/c (weiß, feine Linien), homevia-1/-3, Domovia, Lumidom (`marke/logo/*.svg`) | alle SVGs liegen bereit, `icon_motif.py` erzeugt das App-Symbol |
| Grundstil | **Stillgrau**: Weiß, Flächen #F6F7F9, Markenfarbe Grafit #17181B, Limette #A6D93A nur als Punkt „geschützt“, iOS-Systemschrift | Projektstandard Design (Cal-AI-Richtung); Grün als Markenfarbe verboten; blind von Zweitprüfer (Runde 1) und Astra (Runde 3, „keine weitere Stilrunde“) auf Platz 1 | Klarlicht (Weiß + Leuchtgrün, fiel am Standard), Lagune (Türkis, „Baukasten-Look“), Astra „Luftlinie“ (Petrol, im Stilregister schon vergeben), alte Statuslampen (zu schwer) | `Sources/Ansichten/HTStyle.swift`: 7 Stilsätze, Wechsel = eine Zeile `HTStyle.aktiv` |
| Bezahlmodell | **Einmalkauf „Homevia Plus“ 9,99 €**, kein Abo. Gratis: 1 Zuhause, Verbinden von Hand, WLAN-Prüfung. Plus: Auto-Schutz, mehrere Zuhause, Tagebuch, Notbremse | Häufigste Klage bei NordVPN/Surfshark: Abo-Verlängerung zum hohen Preis, Rabatt-Druck (`LEITBILD.md` Bewertungen). Ohne Server-Kosten ist ein Abo nicht zu rechtfertigen; ehrliche Bezahlseite (Projektregel) | Kleines Jahresabo (nur, falls später Anbieter-Server dazukommen), „Zahle, was du willst“ | Preis kommt aus StoreKit, änderbar in App Store Connect ohne Code |
| Datenweg | **Nichts verlässt das iPhone in Richtung Homevia.** Kein Konto, kein Server, kein KI-Dienst. Verkehr geht nur zwischen iPhone und eigenem Router; Zugangsdaten im Schlüsselbund; WLAN-Prüfung ruft nur Apples Prüfseite auf | Apple 5.4 verlangt Klarheit bei VPN-Apps; Projektregel „Daten bleiben auf dem Gerät“ | Anonyme Absturzberichte (bewusst weggelassen) | Datenblatt „keine Daten erhoben“, Aufklärung vor dem ersten Einrichten |
| VPN-Arten | IPSec (FRITZ!Box), IKEv2 (eigener Server), **WireGuard** (FRITZ!OS 7.50+, per QR/Datei) | FRITZ!Box-Videos und Hilfe-Seiten: WireGuard ist der empfohlene Weg ab FRITZ!OS 7.50, IPSec für ältere Boxen | Nur WireGuard (einfacher, schließt ältere Boxen aus) | WireGuard eigene Tunnel-Erweiterung (`Tunnel/`), Weiche in `TunnelController` |
| Sprachen | 8 Sprachen + Sprachwahl im Profil, von Astra gegengelesen (178 Texte verbessert) | Inhaber 14.12. | – | `Resources/*.lproj`, Quelle `texte/texte_*.py` |
| Menüleiste | Vier Reiter mit Symbol + Wort: Unterwegs, Zuhause, Tagebuch, Ich | Robuster bei großer Schrift und langen Wörtern in 8 Sprachen als Astras drei Wörter ohne Symbol | Drei Reiter ohne Symbol (Astra), ein Bildschirm mit Blättern | in `RootView.swift` |

## Start „Unterwegs“ – `docs/screenshots/Heimtunnel-1-start.jpg` (dunkel: `-8-start-dunkel.jpg`, englisch: `-9-en-start.jpg`)
- **Ziel:** auf einen Blick sehen, ob der Tunnel steht, wie sicher das aktuelle WLAN ist, und mit einem Tipp nach Hause tunneln.
- **Warum so:** Astra-Entwurf 1-a („Startseite nicht übererklären“, Zweitprüfer 4,55 vor Claude-Start-2 4,15), ergänzt um die **Strecke iPhone → WLAN → Zuhause**
  (eigenes Markenzeichen, unterscheidet sich klar vom runden „Schnell verbinden“-Knopf und der Weltkarte bei NordVPN) und um die **Herkunft jeder Aussage**
  („von iOS“, „gemessen“, „Adresse ok“) aus Start-2. Ein einziger schwarzer Hauptknopf mit dem Ziel darin. Sätze nach Astras Tabelle 4.4: „Dein Tunnel nach … ist aus“
  statt Angst-Wort „ungeschützt“ (NordVPN-Bewertungen klagen über Panikmache). Pause mit Zeitwahl und Notbremse aus den Video-Auswertungen (53 Videos).
- **Annahmen:** Nutzer öffnen die App meist im fremden WLAN; die WLAN-Prüfung läuft dabei automatisch.
- **Alternativen:** Start-2 „Ort, Strecke und Zeugnis in Sätzen“ (`entwuerfe/bilder/Start-2.jpg`; besser, wenn Nutzer mehr Erklärung wollen),
  Start-3 „Geschützt seit 14:32“ (`Start-3.jpg`; besser für Dauernutzer, die nur den Zustand sehen wollen), Start-5 „Pause als große Zahl“ (`Start-5.jpg`),
  Astra 1-b (`entwuerfe/astra/bilder/1-b-stillgrau.jpg`), Marktführer zum Vergleich (`Start-1.jpg`).
- **Vorbereitet:** Zustände „geschützt“ und „Pause“ sind im selben Bildschirm gebaut (Start-3/Start-5 als Zustände übernommen).

## WLAN prüfen – `docs/screenshots/Heimtunnel-2-wlan-pruefung.jpg`
- **Ziel:** ehrlich wissen, ob man diesem WLAN trauen kann, und was als Nächstes zu tun ist.
- **Warum so:** Claude WLAN-2 „Zeugnis mit Herkunft je Aussage“ (von Astra blind bestätigt, Zweitprüfer 4,30 vs. Astra-Entwürfe 3,90/4,35): Urteil oben in einem Satz,
  darunter je Prüfpunkt **Quelle** (von iOS / gemessen / vermutet / nicht prüfbar). Eigenständig gegenüber NordVPNs „Bedrohungsschutz“-Kacheln, die Dinge versprechen,
  die eine App nicht messen kann (Astra-Einwand H1). „Ob jemand mitliest“ steht ausdrücklich als *nicht prüfbar* da.
  Zustand „Zuerst anmelden / Erneut prüfen“ aus Astra 2-a für Hotel-Anmeldeseiten.
- **Annahme:** iOS liefert Sicherheitsart des WLANs (NEHotspotNetwork); Anmeldeseite wird über Apples Prüfseite erkannt.
- **Alternativen:** WLAN-3 „Nach Gewissheit geordnet“ (`WLAN-3.jpg`; besser bei vielen Prüfpunkten), WLAN-4 „Hotel mit Anmeldeseite: drei Schritte“ (`WLAN-4.jpg`; als Zustand übernommen),
  Astra 2-a/2-b (`astra/bilder/2-a-stillgrau.jpg`, `2-b-stillgrau.jpg`), Marktführer (`WLAN-1.jpg`).

## Zuhause – `docs/screenshots/Heimtunnel-3-zuhause.jpg`
- **Ziel:** das Standard-Ziel sehen und prüfen, weitere Zuhause (Ferienwohnung, Eltern) verwalten.
- **Warum so:** Claude Zuhause-2 „Standard-Ziel groß, weitere leise“ (Zweitprüfer 4,40, Astra blind bestätigt), ergänzt um Astras Satz
  „Deine Zugangsdaten bleiben auf diesem iPhone. Es gibt kein Homevia-Konto.“ Statt NordVPNs Länderliste mit Suche: wenige eigene Ziele, groß und klar.
  „Verbinden“ bleibt leise, solange das Ziel nicht erreichbar ist.
- **Alternativen:** Zuhause-3 „24-Stunden-Linie je Zuhause“ (`Zuhause-3.jpg`; besser mit Verlaufsmessung, braucht Hintergrundprüfung), Zuhause-4 „Antwortzeit als große Zahl“
  (`Zuhause-4.jpg`; erst sinnvoll, wenn eine echte Messung eingebaut ist – heute nicht, deshalb nicht gewählt), Astra 3-a/3-b (`astra/bilder/3-*-stillgrau.jpg`), Marktführer (`Zuhause-1.jpg`).

## Aufklärung vor dem ersten Einrichten – `docs/screenshots/Heimtunnel-4-aufklaerung.jpg`
- **Ziel:** vor der iOS-Abfrage „VPN-Konfiguration hinzufügen“ in Ruhe erklären, was mit den Daten passiert.
- **Warum so:** Apple-Richtlinie 5.4 (VPN-Apps müssen vor der Einrichtung offenlegen, welche Daten sie sehen) und Astras Prüfnotiz (`PRUEFNOTIZ.md`).
  Einmal vor dem ersten Einrichten, danach dauerhaft unter Ich › Datenschutz & Hilfe.
- **Alternative:** nur ein Satz im Einrichten (knapper, aber für Apples Prüfung zu dünn).

## Einrichten – `docs/screenshots/Heimtunnel-4b-einrichten.jpg` (englisch `-9b-en-einrichten.jpg`)
- **Ziel:** in etwa 3 Minuten von „Ich habe eine FRITZ!Box“ zu einem fertigen Tunnel, ohne Fachwissen.
- **Warum so:** Astra 4-a (Zweitprüfer 4,20; Claudes Einrichten-3 fiel mit 2,85 wegen Überlappung) plus **Menüfinder** aus Astra 4-b: der Weg im FRITZ!Box-Menü
  (System › FRITZ!Box-Benutzer › VPN) als kleines Abbild. Grund: In den FRITZ!Box-Videos scheitern Nutzer meist daran, die Stelle im Menü zu finden.
  Kein Konto-Anlegen wie bei NordVPN. WireGuard als eigener Knopf „Mit WireGuard einrichten“ (QR-Code oder Datei), IKEv2 für eigene Server unten.
- **Annahmen:** Die meisten Nutzer haben eine FRITZ!Box (Marktanteil DE/AT); andere Router über IKEv2 oder WireGuard.
- **Alternativen:** Einrichten-2 „Ein Schritt je Bildschirm“ (`Einrichten-2.jpg`; besser für sehr unsichere Nutzer, mehr Tippen), Einrichten-4 „Zwei Wege nebeneinander“ (`Einrichten-4.jpg`),
  Einrichten-5 „Sucher zuerst“ (`Einrichten-5.jpg`; besser, wenn WireGuard Standard wird – dann als Erstes der QR-Sucher), Astra 4-b (`astra/bilder/4-b-stillgrau.jpg`), Marktführer (`Einrichten-1.jpg`).
- **Vorbereitet:** QR-Sucher und Datei-Import fertig (`WireGuardImport.swift`); „Sucher zuerst“ ist nur eine Umstellung der Reihenfolge.

## Tagebuch – `docs/screenshots/Heimtunnel-5-tagebuch.jpg`
- **Ziel:** nachsehen, wann und wo der Tunnel lief – und wo nicht.
- **Warum so:** Astra 5-a (Zweitprüfer 4,20): Tage mit Zeitleiste, je Eintrag WLAN, Dauer, Zuhause, „automatisch“ oder „von Hand“. Claude-Tagebuch-2 fiel durch, weil
  „11 von 12 geschützt“ mehr verspricht, als die App messen kann. **Keine Datenmengen** (iOS liefert sie für das eingebaute VPN nicht) – ehrlich statt Glanz.
  Satz „Zeigt nur aufgezeichnete Verbindungen, nicht deine gesamte Internetnutzung“. Teilen als Tabelle, Löschen, höchstens 500 Einträge.
- **Alternativen:** Tagebuch-3 „Ein Tag als senkrechte Zeitachse“ (`Tagebuch-3.jpg`), Tagebuch-4 „Nach Orten“ (`Tagebuch-4.jpg`; besser für Vielreisende),
  Tagebuch-5 „Monat aus Punkten“ (`Tagebuch-5.jpg`), Astra 5-b (`astra/bilder/5-b-stillgrau.jpg`), Marktführer (`Tagebuch-1.jpg`).
- **Vorbereitet:** Gruppierung nach Orten liegt in der Logik (`Tagebuch.nachOrten()`, getestet) – Umschalter wäre eine kleine Änderung.

## Ich (Profil) – `docs/screenshots/Heimtunnel-6-profil.jpg`
- **Ziel:** Auto-Schutz, vertraute WLANs, Mobilfunk, Notbremse, Sprache, Datenschutz – direkt schaltbar.
- **Warum so:** Astra 6-a (Zweitprüfer 4,65): direkte Schalter mit Unterzeile, **wann der Auto-Schutz nicht greift** (vertraute WLANs, Pause, Mobilfunk) – ehrlicher als
  NordVPNs Einstellungsliste. Notbremse ausdrücklich ohne Garantie formuliert (Astra H3).
- **Alternativen:** Profil-2 „Regeln als ganze Sätze“ (`Profil-2.jpg`), Profil-4 „Datenschutz zuerst“ (`Profil-4.jpg`), Profil-5 „Verzeichnis mit sichtbaren Werten“
  (`Profil-5.jpg`; Astras blinde Wahl unter den Claude-Varianten), Astra 6-b (`astra/bilder/6-b-stillgrau.jpg`), Marktführer (`Profil-1.jpg`).

## Bezahlseite – `docs/screenshots/Heimtunnel-7-bezahlseite.jpg` (englisch `-9c-en-bezahlseite.jpg`)
- **Ziel:** in Ruhe verstehen, was Plus bringt und was gratis bleibt; einmal zahlen.
- **Warum so:** Astra 7-b (Mittel 4,60): Nutzen am Beispiel („Im nächsten Café geht es von selbst“), Gegenüberstellung **„Bleibt gratis / Plus gibt dazu“**,
  „Einmalkauf · kein Abo“, gut sichtbar „Gratis bleiben“ und „Kauf wiederherstellen“. Gegenstück zu NordVPNs Abo-Paketen mit Rabatt-Druck.
  Preis nur aus StoreKit; „Familienfreigabe“ erscheint nur, wenn das Produkt dafür freigegeben ist.
- **Alternativen:** Bezahlen-2 „Zahlungsplan: heute 9,99 €, danach nichts“ (`Bezahlen-2.jpg`; fiel wegen einer falschen Datenschutz-Aussage, Aufbau wäre gut),
  Bezahlen-4 „zwei Zustände“ (`Bezahlen-4.jpg`; Astras blinde Wahl unter den Claude-Varianten), Astra 7-a (`astra/bilder/7-a-stillgrau.jpg`), Marktführer (`Bezahlen-1.jpg`).

## Prüfungen
- CI (Bau mit Tunnel-Erweiterung und WireGuard-Brücke, 62 Tests) grün; Prüfläufe in `UEBERGABE.md`.
- Blindprüfung „menschliches Design-Studio oder KI-Standard?“: Zweitprüfer und Astra „eher Design-Studio“ (`entwuerfe/abstimmung.md`).
- Abstand zum Marktführer: Graustufen-Gegenprobe `entwuerfe/bilder/graustufen-platz1-vs-marktfuehrer.jpg`.

## Offen / bei Niels (`koordination/FUER_NIELS_AM_ENDE.md`)
App-Eintrag in App Store Connect (blockiert TestFlight), Apple 5.4 (VPN-Apps nur von Organisationen), Markenprüfung „Homevia“, Datenschutzseite im Netz (Entwurf liegt),
Werbeaussagen zu FRITZ!Box, Anbieter-Server nur als spätere Option.

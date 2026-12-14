# SOLL – Heimtunnel (Projekt `vpn`), Fassung 1 vom 14.12.2026

## Eigener Nutzen (Apple 4.3) – warum nicht „noch ein VPN“
Der VPN-Markt ist voll mit Server-Abos. Heimtunnel verkauft **keine Server**, sondern macht den Router, den der Nutzer schon besitzt, zum VPN:
1. **Zuhause verbinden in 1 Tipp** – QR-Code der FRITZ!Box (WireGuard) scannen oder IPSec-Daten eintragen; geführte Einrichtung mit Bildern je Router-Menü.
2. **Automatischer Schutz in fremden WLANs** (Café, Hotel, Zug): eigene WLAN-Liste „vertraut“, sonst Tunnel an (iOS-Regeln „bei Bedarf“).
3. **WLAN-Prüfung vor dem Verbinden**: offen/unverschlüsselt? Anmeldeseite (Hotel)? Zuhause erreichbar? – klare Ampel in Worten, nicht in Fachsprache.
4. **Heimnetz unterwegs**: NAS, Drucker, Kameras, Smart-Home zu Hause erreichen; deutscher Fernseh-/Streaming-Zugang im Urlaub über die eigene Leitung
   (rechtlich sauber, weil eigener Anschluss).
5. **Tagebuch auf dem Gerät**: wann/wo geschützt, Datenmenge – nur lokal.
Abgrenzung zur WireGuard-App: Einrichtungshilfe für Laien, WLAN-Prüfung, Automatik in Worten, Tagebuch, Sprache DE + 7.
Abgrenzung zu NordVPN & Co.: keine Länderwahl, kein Abo für Server, keine Kontopflicht, kein Dritter sieht den Verkehr.

## Kernfunktionen (Reihenfolge wie beim Leitbild, Ablauf unverändert)
| Leitbild (NordVPN) | Heimtunnel |
|---|---|
| Start: Zustand + „Schnell verbinden“ | Start: Zustand + „Nach Hause tunneln“ (1 Tipp) |
| Länderliste im Blatt | Liste „Meine Zuhause“ (FRITZ!Box Wien, Ferienwohnung, eigener Server) |
| Auto-Verbinden in fremden WLANs | gleich, plus WLAN-Prüfung mit Begründung |
| Bedrohungsschutz (DNS-Sperre) | später (Phase 2): Werbe-Sperre über die FRITZ!Box/Pi-hole des Nutzers |
| Konto + Abo | kein Konto; Einmalkauf |

## Technik
- Phase 1: iOS-eigenes **IPSec (IKEv1 XAuth, FRITZ!Box) und IKEv2** über `NEVPNManager` – keine Erweiterung, keine Fremdbibliothek, baut in der CI.
- Phase 2: **WireGuard** (QR) über Packet-Tunnel-Erweiterung mit WireGuardKit (MIT-Lizenz, braucht Go in der CI) – eigener Schritt.
- Auto-Schutz: `NEOnDemandRuleConnect` (fremde WLANs, Mobilfunk wählbar), `NEOnDemandRuleDisconnect` (vertraute WLAN-Namen).
- WLAN-Prüfung: `NEHotspotNetwork.fetchCurrent` (Name, Sicherheitsart iOS 15+), Erreichbarkeit des Heim-Namens (MyFRITZ!/DynDNS) per DNS + TCP.
- Kennwörter/Schlüssel nur in der Schlüsselbund (Keychain) des Geräts. Kein Server von uns, kein Proxy, keine KI (Foto-Kern wird nicht benutzt; App nutzt nur
  gemeinsame Bausteine ohne Kernänderung).
- Datenblatt: „Keine Daten erhoben“ (Verkehr geht nur zum eigenen Router des Nutzers).

## Bezahlung (ehrlich)
Gratis: 1 Zuhause, Verbinden von Hand, WLAN-Prüfung. **Heimtunnel Plus – Einmalkauf 9,99 €** (Annahme): Auto-Schutz, mehrere Zuhause, Tagebuch, Widget.
Kein Abo, keine Probe-Falle. (Annahme, entscheidungen/vpn.md.) Spätere Option Anbieter-Server = Frage an den Inhaber.

## Sprachen
DE, EN, FR, ES, IT, PT, NL, PL; Sprachauswahl im Profil (Wie das iPhone + 8), sofort wirksam (Nachtrag 04:40).

## Kein KI-Look (Nachtrag 18:15 B, feste Anforderung)
Keine runden Schatten-Karten, kein 2×2-Kachelraster, kein Fortschrittsring/Glüh-Schild als Hauptelement, keine Lila/Blau-Verläufe, kein Glas, keine Emoji,
keine „Guten Morgen“-Köpfe, keine Symbol-in-Kreis-Zeilen. Stattdessen: eigenes Hauptelement (Tunnel-Strecke Handy → WLAN → Zuhause als Linie mit Stationen),
eigene Schrift-Rangordnung, Symbole im App-Stil, echte Beispielinhalte („Café Hawelka – offenes WLAN“), Tonfall: ruhig, handwerklich, wie ein guter Hausmeister.

## Grundstil leicht und modern (Nachträge 22:55 und 23:00, feste Anforderung)
- Vorbild Cal AI (nicht kopieren): hell, luftig, viel Weißraum, moderne Grotesk, große leichte Zahlen, Haarlinien oder dezente Schatten statt Rahmen,
  sanft gerundet, wenige Akzente. Verboten: dicke Rahmen/Balken, schwarze Flächen, harte Kanten als Motiv, Retro/Stempel/Etiketten, klobige Knöpfe,
  Folien-Optik; kein Beige/Creme/Papyrus, keine Buch-Serifen (Prüfung `pruefe_hintergrund` in entwuerfe/quellen/stile.py und Test `GrundstilTests`).
- Fassung 1 „Statuslampen“ (Gehäusegrau, Schwarz, Wippschalter) ist zu schwer → ersetzt. Fassung 2: drei leichte Claude-Grundstile (Klarlicht, Lagune,
  Stillgrau) + drei von Astra; vorläufiger Platz 1 **Klarlicht** (Weiß #FFFFFF, Leuchtgrün #0E9F6E, SUSE) ist in HTStyle.swift eingebaut, bis die
  Abstimmung (bis 3 Runden) entscheidet. Alte Entwürfe: entwuerfe/alt/.

## Markenzeichen (≥ 2, Startbildschirm)
1. **Strecke** statt Knopf-Kreis: Handy · WLAN · Zuhause als feine Linie (2 pt, Punkte statt Ringe); geschützte Abschnitte werden durchgezogen.
2. **WLAN-Zeugnis**: drei Sätze in Worten (verschlüsselt? Anmeldeseite? Zuhause erreichbar?) mit Haarlinien über dem Hauptknopf; Status als feiner Punkt, immer mit Wort.

## Hürden (koordination/HUERDEN.md)
Apple 5.4 (VPN-Apps nur von Organisationen; Inhaber ist als Einzelperson angemeldet) · Personal-VPN-Berechtigung im Apple-Konto · Anbieter-Server = Geld/Vertrag (nur Option) ·
Werbeaussage „Streaming im Ausland“ vorsichtig (eigener Anschluss) · Markenname FRITZ!Box nur beschreibend.

## Meilensteine (Schätzung)
Leitbild + Soll 14.12. · Entwürfe + Astra 16.12. · Bau Phase 1 (IPSec/IKEv2) 19.12. · Testversion 1 (TestFlight) 21.12. · WireGuard 28.12. · 8 Sprachen fertig 30.12. ·
Freigabe-Prüfung 08.01.2027 · App-Store-Einreichung nach Ja des Inhabers und Klärung 5.4: 15.01.2027.

## Marke und Gestaltung (SOLL.md Nachträge 14.12.2026 19:40 und 19:50, bindend)

1. **Internationaler Name.** „Heimtunnel“ ist deutsch und fällt durch (in FR/ES/IT/PT/PL weder verständlich noch leicht zu sprechen); er bleibt nur Arbeitsname.
   Neuer Name nach 19:40: Claude hat 11 Namen geprüft (`marke/name.md`), Astra schlägt unabhängig ≥ 8 vor und bewertet blind alle
   (`docs/qualitaet/gegenlesen/eingabe/name-vpn-auftrag.md` auf cznay1). **Vorläufige Wahl: Homevia** („über Zuhause“: Ihr Verkehr läuft über Ihr eigenes
   Zuhause), Platz 2 Lumidom, Platz 3 Domovia. Ein Name für alle Länder; der App-Store-Untertitel wird je Sprache übersetzt
   (z. B. DE „Sicher unterwegs über Ihr Zuhause“, EN „Safe on any Wi-Fi via your home“). Offen und vor Veröffentlichung zu prüfen (koordination/HUERDEN.md):
   DPMA/EUIPO/USPTO-Marke (Kl. 9/38/42; US-Anmeldung HOMEVIA in Kl. 26 bekannt), App-Store-Name weltweit (in App Store Connect reservieren),
   Domains homevia.app/.com (DNS hier nicht prüfbar), Muttersprachler-Gegenlesen je Sprache.
2. **Mehrsprachig von Anfang an.** DE EN FR ES IT PT NL PL; Sprachumschalter im Profil („Wie das iPhone“ + 8, sofort wirksam); App-Store-Texte und
   Bildschirmfotos je Sprache (SOLL.md 04:30/04:40). „FRITZ!Box“ nur beschreibend, in allen Sprachen gleich.
3. **Reihenfolge und Zusammenhang.** (a) Name Homevia → (b) Markenidee: „Ihr Verkehr nimmt den Weg über Ihr eigenes Zuhause – eine schwarze Leitung vom iPhone
   zur eigenen Box, an deren Ende eine grüne Leuchte sagt: angekommen.“ (`marke/markenidee.md`) → (c) App-Symbol aus Name und Idee: vorläufig
   **homevia-2** (Router-Gehäuse mit Dach, zwei Leuchten aus, eine grün an; `marke/logo/`) → (d) Grundstil „Statuslampen“ bleibt (Gehäusegrau, Gehäuseschwarz,
   Leuchten nur als Punkte; Bai Jamjuree / Geologica / Sometype Mono), weil er dieselbe Bildwelt (Gerät, Leuchte, Leitung) trägt; Tonfall „über Zuhause“
   wird wiederkehrende Formulierung → (e) Bildschirm-Varianten unverändert (Platz 1 = Variante 2, `entwuerfe/platz1-fuer-bau.md`). Name, Symbol und
   Design gehören sichtbar zusammen: die Leitung mit grüner Leuchte steht im Symbol, auf dem Startbildschirm (Strecke) und im Wippschalter.
4. **Abstimmung.** In jeder Stufe schlagen Claude und Astra unabhängig vor und bewerten blind gemeinsam, bis zu 3 Runden, dann wird übernommen (ohne Rückfrage).
   Zusatzkriterium in jeder Stufe: „passt zu Name und Markenidee“ (in E Eigenständigkeit/Marke eingerechnet). Aufträge: `name-vpn-auftrag.md`,
   `logo-vpn-auftrag.md` + Bilder `logo-vpn/` (cznay1). Bis dahin gilt der eigene Platz 1 (Homevia + homevia-2) als Arbeitsstand.
5. **Ablage.** Ergebnis und alle verworfenen Vorschläge bleiben in `Apps/Heimtunnel/marke/` (name.md, markenidee.md, logo/ mit SVG hell/dunkel, PNG 1024/60,
   Startbildschirm-Proben, render.js). Funktionen und Abläufe ändern sich durch den neuen Namen nicht; nach der Einigung werden Anzeigename (`project.yml`,
   `CFBundleDisplayName`), App-Symbol (`Assets.xcassets`), Texte mit dem App-Namen in 8 Sprachen und die App-Store-Texte umgestellt.

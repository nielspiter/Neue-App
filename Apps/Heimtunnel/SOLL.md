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

## Markenzeichen (≥ 2, Startbildschirm)
1. **Strecke** statt Knopf-Kreis: Handy · WLAN · Zuhause als waagrechte Linie; geschützte Abschnitte werden durchgezogen.
2. **WLAN-Zeugnis**: drei Zeilen in Worten (verschlüsselt? Anmeldeseite? Zuhause erreichbar?) über dem Hauptknopf.

## Hürden (koordination/HUERDEN.md)
Apple 5.4 (VPN-Apps nur von Organisationen; Inhaber ist als Einzelperson angemeldet) · Personal-VPN-Berechtigung im Apple-Konto · Anbieter-Server = Geld/Vertrag (nur Option) ·
Werbeaussage „Streaming im Ausland“ vorsichtig (eigener Anschluss) · Markenname FRITZ!Box nur beschreibend.

## Meilensteine (Schätzung)
Leitbild + Soll 14.12. · Entwürfe + Astra 16.12. · Bau Phase 1 (IPSec/IKEv2) 19.12. · Testversion 1 (TestFlight) 21.12. · WireGuard 28.12. · 8 Sprachen fertig 30.12. ·
Freigabe-Prüfung 08.01.2027 · App-Store-Einreichung nach Ja des Inhabers und Klärung 5.4: 15.01.2027.

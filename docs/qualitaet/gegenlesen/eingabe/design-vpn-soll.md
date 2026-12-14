# Soll-Konzept Heimtunnel (Projekt vpn) – Auszug für Astra, Stand 14.12.2026

Quelle: Apps/Heimtunnel/SOLL.md und LEITBILD.md (Zweig claude/vpn-leitbild). Marktführer: NordVPN.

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

## Aufbau des Marktführers (NordVPN, iOS)
- **Menüleiste unten:** Startseite (Verbinden), Meshnet/„Geräte“, Bedrohungsschutz, Profil/Einstellungen.
- **Startseite:** oben Zustand („Nicht geschützt“ / „Geschützt“ mit Land und Server), großer Knopf **„Schnell verbinden“** (verbindet mit schnellstem/nahem Server).
  Früher Weltkarte mit Stecknadeln, seit Neugestaltung eher Schnellzugriffe (TechRadar). Darunter hochziehbares Blatt mit **Länderliste**, Suche, Stadtauswahl
  über Pfeil, Reiter für Spezialserver (Dedizierte IP, Double VPN, Onion, P2P).
- **Kernablauf „Schützen“:** App öffnen → Schnell verbinden (1 Tipp) → beim ersten Mal iOS-Abfrage „VPN-Konfiguration hinzufügen“ (Code/Face ID) → „Geschützt“, Nadel grün.
  Land wählen: Blatt hochziehen → Land tippen (2–3 Tipps).
- **Einstellungen:** Auto-Verbinden (immer / in fremden WLANs / nie), vertrauenswürdige WLANs, Protokoll (NordLynx = WireGuard-Abwandlung, IKEv2, OpenVPN),
  Bedrohungsschutz Lite (DNS-Werbe-/Tracker-Sperre), Kill-Switch fehlt auf iOS bzw. eingeschränkt; **kein Split-Tunneling auf iOS** (Antwort des Anbieters).
- **Bezahlseite:** vor der ersten Nutzung, Konto Pflicht; Pakete Basis/Plus/Ultimate, 1- oder 2-Jahres-Abo, große Rabatte, 30-Tage-Geld-zurück.
- **Bewertungen (Lob/Klage):** gelobt: Tempo, ein Tipp, viele Länder. Beklagt: Verbindungsabbrüche alle paar Sekunden/Minuten, aggressive Verlängerungspreise,
  Kontopflicht, Werbung für Zusatzprodukte, „Geschützt“ obwohl getrennt. Gewünscht: Split-Tunneling, ehrliche Preise, einfacher Zugriff aufs eigene Heimnetz.


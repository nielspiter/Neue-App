# Leitbild VPN (Arbeitsname „Heimtunnel“) – Stand 14.12.2026

Projekt-id `vpn`. Herkunft: Branchenreport 4.12., Reserve („VPN, Passwörter & Sicherheit“, US-Markt ca. 367 Mio. $, DE 138.433 Bewertungen, Schnitt 4,56;
koordination/projektordner/branchenreport/rangliste-ohne-kapital.json). Eigene Worte, keine Texte/Bilder des Leitbilds übernommen.

## 1. Branchenführer
| | Wert | Quelle (abgerufen 14.12.2026) |
|---|---|---|
| Branchenführer | **NordVPN** (Nord Security), App „NordVPN: VPN Fast & Secure“, id905953485 | apps.apple.com/app/id905953485 |
| Umsatz | Marktführer nach Umsatz in DE/US unter den Marken-VPNs; Appfigures: an einem Tag (TikTok-Sperre Feb. 2025) > 800 000 $ Netto; Schätzung Dritter ca. 7 Mio. $/Monat (unbelegt) | appfigures.com This Week in Apps 14.02.2025; screensdesign.com |
| Markt gesamt | VPN-Apps 5,9 Mrd. $ (2024, +15,6 %); stärkste Marken Nord, Surfshark, Express | businessofapps.com/data/vpn-app-market |
| Bewertungen DE | Top-3 der Kategorie in DE: 1Password, NordVPN, „VPN – Super Unlimited Proxy“ (Branchenreport) | rangliste-ohne-kapital.json |
| US-Spitze nach Bewertungen | „VPN – Super Unlimited Proxy“ (Gratis-VPN mit Werbung) – nicht Leitbild, weil wenig Umsatz je Nutzer und unklare Datenpraxis | Branchenreport |
| Weitere | Proton VPN (Gratisstufe, Schweiz), Surfshark, ExpressVPN; offizielle WireGuard-App (gratis, sehr technisch) | Appfigures 08.08.2025 |

leitbild_info: Anmeldung mit Apple-ID: **nein** (eigenes Nord-Konto, E-Mail + Code). iCloud-Abgleich: **nein** (Konto beim Anbieter). Webversion: **nein** für das
VPN selbst (nur Konto-Seite im Netz); Apps für Mac/Windows/Android/Fernseher/Browser-Erweiterung.

## 2. Aufbau des Branchenführers (iOS, aus Store-Text, Hilfe-Seiten, Testberichten)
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

## 3. Was wir NICHT nachbauen können (ohne Geld)
Eigene Server in 60 Ländern kosten Geld und Verträge (Hürde, Frage an den Inhaber). Deshalb **eigene Nische** (Apple 4.3), siehe SOLL.md:
„Ihr eigenes Zuhause als VPN“ – Tunnel zur **eigenen FRITZ!Box / zum eigenen Router** (WireGuard ab FRITZ!OS 7.50 per QR-Code, alternativ IPSec), automatisch an
in fremden WLANs, mit WLAN-Prüfung. Daten laufen nur zwischen Handy und eigenem Router – kein Anbieter, keine Server-Kosten, keine Protokolle bei Dritten.
FRITZ!Box: Marktanteil Router DE sehr hoch; AVM empfiehlt selbst die (technische) WireGuard-App (fritz.com Wissensdatenbank „WireGuard-VPN zur FRITZ!Box“).

## 4. Videos
Auftrag an „2 Apps · Videos · Gemini“ (docs/leitbild/videos/auftraege.md): NordVPN iOS-Rundgang + „FRITZ!Box WireGuard iPhone einrichten“. Bis zum Ergebnis gelten
die obigen Text-Quellen.

## Quellen
apps.apple.com/app/id905953485 · support.nordvpn.com/1047409582 · techradar.com/news/nordvpn-updates-ios-and-macos-apps-with-new-design-focused-on-usability ·
engadget.com (NordVPN review) · appfigures.com/resources/this-week-in-apps/20250214 und /20250808 · businessofapps.com/data/vpn-app-market ·
en.fritz.com/service/vpn/setting-up-a-wireguard-vpn-to-the-fritzbox-on-a-smartphone-or-tablet · fritz.com/service/vpn/ipsec-vpn-zur-fritzbox-am-iphone-oder-ipad-einrichten ·
developer.apple.com/forums (Richtlinie 5.4, Threads 762770, 838967, 834624)

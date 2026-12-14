# Ergänzende Recherche (Konto 1, 14.12.2026) – zur Übernahme durch Konto 2

Konto 1 hat parallel recherchiert, bevor der Konto-2-Commit sichtbar war; danach still beendet (Lastverteilung 18:05). Nur als Ergänzung zu LEITBILD.md.
Einschränkung: apps.apple.com und appfigures.com waren gesperrt; Angaben aus Suchergebnissen, abgerufen 14.12.2026.

## Marktführer
- „TV Remote - Universal Control“, EVOLLY.APP, id1539090879 (DE: „Smart Fernbedienung Universal“). Weltweit ca. 4,4 ★ bei ~546.000 Bewertungen (https://apppricinglab.com/app/apple/1539090879).
- Umsatzschätzungen: ~600.000 $/Monat, >700.000 Downloads/Monat (https://adapty.io/paywall-library/tv-remote-universal-control/, 13.10.2026); trendapps ~2 Mio $/Monat (https://trendapps.dev/app/ios/1539090879/).
- Preise (Adapty): Woche 4,99/6,99 $, Monat 8,99 $, Jahr 19,99/39,99 $, einmalig 44,99 $. Werbung + Bezahlsperre („Upgrade to Premium to remove ads and unlock all features“).
- Verfolger: iMote id6477382010 (DE 4,7 ★/1.142), „Universal Fernbedienung・“ id6443877058 (DE 4,6 ★/3.318, Paket „Universal Fernbedienung +“), Codematics id1492122256 (Monat 9,99, Jahr 69,99, werbefrei 99,99 $).
- Markt (Appfigures 13.6.2025, https://appfigures.com/resources/insights/20250613): 1.705 Apps, 11 Mio $/Monat, 21 Apps > 1 Mio $/Jahr, fast alle austauschbar (Name, Symbol).

## Bewertungen (Beschwerden)
„almost every button requires a subscription“, „$10 A WEEK … ($520 a year)“, „Before you even know if this app works you have to pay!“, „$40 '3 day' free trail SCAM“ (justuseapp, apps.apple.com gb/id6504182653). Lob: „ersetzt die verlorene Fernbedienung“.

## Nischen gegen 4.3
Schon besetzt: Sperrbildschirm/Live-Aktivität/Watch (Adam Foot „TV Remote“, MacStories), Einmalkauf mit Widgets, nur-LG mit Live-Aktivität.
Nicht klar besetzt: große Tasten für Senioren, ehrliche Testzeit mit allen Tasten, mehrere Räume mit festen Lieblingstasten, „keine Werbung, keine Daten, kein Konto“ als Hauptversprechen.
Apple-Kontrollzentrum: nur Apple TV/AirPlay-Fernseher, keine TV-Lautstärke (https://support.apple.com/108778).

## Technik (lokal, ohne Server)
Roku ECP Port 8060 (offiziell, ohne Kopplung) · Samsung WebSocket 8001/8002 (Bestätigung am TV, inoffiziell) · LG webOS SSAP 3000/3001 (Bestätigung, Firmware 2026 teils strenger) · Android/Google TV Remote v2 Port 6467/6466 (PIN, iOS-Baustein AndroidTVRemoteControl) · Sony IRCC-IP mit PSK · Fire TV Port 8080 (inoffiziell, PIN).
Hürde: SSDP-Suche braucht Apple-Sondererlaubnis com.apple.developer.networking.multicast (teils abgelehnt, https://developer.apple.com/forums/thread/838025) → Ausweich: Bonjour, IP von Hand, Abfrage bekannter Ports.

## Videos (echte Suchergebnisse, nicht der Marktführer selbst)
egH39Zbon3g, B3YhieinZ1Q, gQg8S_mE9KQ, kGPd-ccbzpI, aSjHW33MUjU, WRQIQM_h-KY, imyVFLzM8VI (https://www.youtube.com/watch?v=<id>).

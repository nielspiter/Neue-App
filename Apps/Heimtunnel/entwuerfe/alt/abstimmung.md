# Design-Abstimmung Heimtunnel (SOLL.md Nachträge 17:45 / 18:15 / 18:35)

| Runde | Wer | Stand | Ergebnis |
|---|---|---|---|
| 0 | App-Chat (Claude) | 14.12. abends | Fassung 1: Platz 1 überall Variante 2; Grundstil Liniennetz |
| 0b | Unter-Agent ohne Vorwissen, blind (`bewertung-zweiter.md`) | 14.12. abends | Platz 1: Start-2, WLAN-3, Zuhause-2, Einrichten-4, Tagebuch-5, Profil-2, Bezahlen-2; Stile 2 > 5 > 4 > 3 > 1 (Liniennetz und Zimmerkarte = KI-Standard); Graustufen: klar andere App; Einwände hoch: Menüleiste, Markierbalken, ehrliches Zeugnis, KI-Gerüst |
| 0c | Mittel beider + Überarbeitung (Fassung 2) | 14.12. abends | nach Mittelwert überall Variante 2 (Start 4,47 · WLAN 4,38 · Zuhause 4,20 · Einrichten 4,17 · Tagebuch 4,15 · Profil 4,45 · Bezahlen 4,45); Grundstil **Statuslampen**; Liniennetz ersetzt (Schaltplan), Zimmerkarte nachgebessert; alle hohen Einwände eingearbeitet (siehe bewertung.md) |
| 1a | Astra entwirft selbst (`frage-design-vpn-entwurf-1`, 1 Grundstil + 2 Varianten je Bildschirm, nur Marktführer-Nachzeichnungen m-1…m-7) | angemeldet, sobald die Zeile in anfrage.txt auf cznay1 steht | ausstehend → docs/qualitaet/gegenlesen/frage-design-vpn-entwurf-1.md; HTML rendern nach `astra/` mit Marke „Entwurf Astra“ |
| 1b | Astra blind (`frage-design-vpn-1`, 10 Bilder, Fassung 2) | wie 1a | ausstehend → docs/qualitaet/gegenlesen/frage-design-vpn-1.md |
| 2–3 | Erwiderung / gemeinsame Wahl über alle Entwürfe (eigene + Astras) | – | höchstens 3 Runden; ohne Einigung höchste Durchschnitts-Summe |

Bis zur Einigung wird mit Runde 0c (Fassung 2, Statuslampen) gebaut (niemand wartet). Das Ergebnis gilt nach der Abstimmung als vom Inhaber vorab freigegeben (18:15 A) und wird
ohne Rückfrage gebaut (18:35 Nr. 4). Alle anderen Varianten und Stile bleiben in `quellen/` und `bilder/` erhalten.

## Nachbesserung mit 53 Videos (SOLL.md 23:40 Nr. 2) – 14.12.2026 ca. 22:00 Wien, Konto 2 (Teil 2)

Grundlage: `docs/leitbild/videos/Heimtunnel/BILDSCHIRME.md` (B1–B19, Wege 1–5) und ZUSAMMENFASSUNG.md (53 Videos: 11 FRITZ!Box/WireGuard, 18 NordVPN, 9 ExpressVPN, 15 Surfshark).
Variante C noch nicht voll (Ziel 75: +27 NordVPN, +15 Proton VPN, +15 WireGuard/Router; nachbestellt in docs/leitbild/videos/auftraege.md). Nächste Prüfung bei 75.

| Punkt aus dem Katalog | Heimtunnel bisher | Ergebnis |
|---|---|---|
| Kill Switch (B15, B19, Weg 5; in allen drei Marktführern) | fehlte | **eingebaut**: „Notbremse: nichts am Tunnel vorbei“ (Plus, Profil › Auto-Schutz), iOS `includeAllNetworks` + Drucker/Fernseher im WLAN frei (`excludeLocalNetworks`); ehrlicher Hinweis zu Hotel-Anmeldeseiten; 3 Tests |
| WireGuard per QR (B6/B7, Weg 2; 25 Schritte, davon 5 in der App) | Phase 2 geplant | **Schritt 1 gebaut**: FRITZ!Box-Datei/QR-Inhalt lesen und prüfen (`WireGuardKonfig`, 5 Tests). Schritt 2: Packet-Tunnel-Erweiterung + QR-Sucher |
| Vertraute WLANs (B7 SSID-Regeln, B11) | vorhanden (Auto-Schutz + Liste) | bestätigt mit 53 Videos; unser Plus: aktuelles WLAN mit 1 Tipp übernehmen (wie NordVPN „+“) |
| Erklärseite vor der iOS-Abfrage (Weg 3 Schritt 5) | Einrichten-Schritt 5 erklärt die Abfrage | bestätigt |
| „Nicht zulassen“ im iOS-Dialog (Katalog-Lücke 4) | Fehlertext `error.config.denied` + erneute Abfrage beim nächsten Verbinden | bestätigt (wir zeigen den Fall, die Marktführer nicht) |
| Pause mit Zeitwahl 5 min–24 h (B10) | Trennen von Hand pausiert den Auto-Schutz bis „Nach Hause tunneln“ | **eingebaut**: nach „Trennen“ Wahl 15 Min. · 1 Std. · 24 Std.; Mitteilung „Pause vorbei“, beim Öffnen schaltet die App den Auto-Schutz wieder ein (iOS weckt Apps nicht von selbst – ehrlich im Text); Pause übersteht Neustart; 3 Tests |
| Startseite: Zustand oben farbig + großer Knopf (B9, B13, B17) | Strecke + Wippschalter (eigener Aufbau, 17:30) | bestätigt; Aufbau bleibt bewusst anders (Mindestabstand) |
| Menüleiste 4 Reiter (Widerspruch 1/2: neuere Fassungen mit Reitern) | 4 Reiter (Unterwegs, Zuhause, Tagebuch, Ich) | bestätigt |
| Länderkarte, Server, Split-Tunneling je App, Werbeblocker | – | nicht übernommen: keine Server (eigene Nische); Split-Tunneling je App kann iOS-eigenes VPN nicht; Werbe-Sperre über die FRITZ!Box/Pi-hole bleibt Phase 2 |
| Name, Logo, Grundstil | Homevia, homevia-2, Statuslampen | unverändert bis Astra (Zeilen in anfrage.txt, Lauf läuft) |

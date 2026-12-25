# Heimtunnel (Homevia) – Ergebnis Runde 7
- Zweig `claude/vpn-leitbild`, App-Stand `27dce64e5` (Fotosatz danach: `d28d52367`), Kern unverändert
- Bau und Tests des letzten Stands: Lauf 51660402600 grün, 153 Tests, 0 Fehler (Prüfstand `a53c79c5c`, macos-26-intel)
- Davor: 51635694177 grün, 153 Tests, 0 Fehler (`111916b99`, Prüfstand `aa59ba321`)
- Fotos: volle Serie 51635854081 (Prüfstand `aa59ba321`, 78 Bilder, alle angesehen, 4 Mängel behoben), danach volle Serie 51660543556 (Prüfstand `a53c79c5c`, 78 Bilder, alle angesehen, kein Mangel mehr; das ist der abgelegte Satz)
- Entwürfe: `scratchpad/entwurf7/Heimtunnel/` (`tuer`, `tag`, `stueck`, je HTML und Bild)

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| H7 Schutz endet still | umgesetzt | `Logik/Ausfallmeldung.swift`, `PacketTunnelProvider.aufgeben`: einmal je Ausfall, nie bei Trennen von Hand oder mit Notbremse, zurückgezogen beim nächsten Handschlag. Frage erst nach dem ersten gelungenen Verbinden (Bild 1i), „Nein“ gilt, änderbar unter „Ich“. „Greift nicht“ und Kaufseite angepasst. „Tagebuch leeren“ räumt Mitteilung und Merker weg. 6 Tests | Nur WireGuard: Beim iOS-eigenen VPN erfährt keine App vom Abbruch. Ob iOS die Mitteilung aus der Erweiterung zeigt, ist nur am Gerät zu sehen |
| H8 Start über iOS-Einstellungen | umgesetzt | Merker in `providerConfiguration`, `Versuchspause.ablehnen(automatisch:)`; Test | Mit eingeschaltetem Auto-Schutz weiter bis 2 Minuten |
| H9 Notbremse im Hotel | umgesetzt | „Im Hotel? Notbremse kurz ausschalten und anmelden.“ mit Knopf „Zur Notbremse“; Bild 1j, Test | – |
| H10 Netz-Kennung | umgesetzt | Höchste Pause 2 Minuten | Dafür rund 11 statt 5 % der Zeit ein Versuch, solange das Zuhause fehlt |
| H11 Notbremse ohne Regel | umgesetzt | `Schutzlage.haelt`; Test | – |
| D1 Tür und Knopf | umgesetzt | Bilder 1h, 8e, 10g, k1h; `TunnelController.anmeldeWeg`, 3 Tests | Echtes Hotel-WLAN ungeprüft |
| D2 Tag als Tunnel | umgesetzt | Bilder 5, 8c, 10d; Tipp auf ein Stück springt zum Eintrag, Test | Abweichung: undichte Stücke mindestens 40 statt 16 breit, sonst war der Riss nicht zu erkennen |
| D3 Größte Schrift | umgesetzt | 10f, k10f: Rot direkt unter der Überschrift, Röhre 84, Pfeil da | Auf k10f ragt die Zeile „WLAN-Prüfung“ unten in den weichen Rand, dort wird gerollt |
| D4 Anleitung | umgesetzt | k4b, k9b: alle drei Schritte ganz über dem Knopf | – |

**So führt „Anmeldeseite öffnen“ zur Seite:** Safari öffnet Apples unverschlüsselte Prüfseite captive.apple.com, das WLAN schiebt seine Seite davor. Damit nichts sie festhält:
- WireGuard mit Auto-Schutz: Die Erweiterung lehnt Starts in diesem Netz 2 Minuten ab, danach kommt der Tunnel von selbst. Text: „Danach startet der Tunnel.“
- iOS-eigenes VPN oder Notbremse: Die Regeln ruhen, bis man zurück in der App ist. Text: „Komm danach hierher zurück.“ Wer nicht zurückkommt, bleibt ohne Auto-Schutz; eine Erinnerung nach 15 Minuten gibt es nur, wenn Mitteilungen schon erlaubt sind.
- Ohne Auto-Schutz: „Danach auf ‚Ich bin angemeldet‘ tippen.“

**Selbst gefunden und behoben (kleines iPhone):** Hinweis nach einem Fehlversuch lag unsichtbar hinter dem Knopf (k1d, k1j), „Mit WireGuard einrichten“ halb verdeckt (k4b), das rote Tagesstück sah wie eine Krone aus.

**Geänderte Tests (nur wegen Entscheidungen dieser Runde):** Pausen 300 → 120 s (H10), Röhre bei größter Schrift 112/176 → 84 (D3). Keiner gelöscht. 138 → 153 Tests.

**Nicht geprüft:** echtes iPhone, Router, Hotel-WLAN, Mitteilung; VoiceOver und „Bewegung reduzieren“ nur im Quelltext; fr, es, it, pt, nl nicht im Bild; Übersetzungen nicht von Muttersprachlern gelesen.

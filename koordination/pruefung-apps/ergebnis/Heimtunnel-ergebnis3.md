# Heimtunnel (Homevia) – Ergebnis Lauf 3
- Zweig `claude/vpn-leitbild`, Commit `0c4f4fe79` (Kern unverändert)
- Bau und Tests: Lauf 51236233119 grün, 88 Tests, 0 Fehler, auf Stand `f40c784c0`
- Fotos: Lauf 51245340277 grün (volle Serie, 3-mal ohne Mac neu angestoßen), Zweig `claude/pruef-heimtunnel`, `docs/screenshots/Heimtunnel-*.jpg`
- **Nicht gebaut und nicht fotografiert:** die letzten zwei Commits nach den Fotos (5 Dateien; Uhrzeiten genau unter dem Tagesstrahl, Zielzeile bei größter Schrift untereinander, Abstand auf der Bezahlseite, doppelter Hinweis beim Namen weg, Beispielzustand für Fotos). Nur ein Lauf je App war erlaubt.
- Kein Router, kein Gerät geprüft.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| M1 Auto-Schutz ausschalten | umgesetzt | `TunnelBedienung.regelnSchreiben` schreibt immer das eingerichtete Zuhause; „aus“ nur, wenn iOS keine Regeln mehr hat, sonst „in iOS noch an – tippen“. Tests `testAusschaltenTrifftDasEingerichteteZuhause`, `testAutoSchutzSagtNurAnWennIOSIhnHat` | Am Gerät: iOS-Schalter „Bei Bedarf verbinden“ muss ausgehen. Der Test prüft die Zielwahl und die leeren Regeln, nicht iOS selbst |
| D1 Titel und Auto-Schutz | umgesetzt | Bilder 1, 1d, 9, 11: „Ungeschütztes WLAN“, „Café Hawelka · kein Kennwort“; oben steht „an“ nur bei stehendem Tunnel. Test `testOhneTunnelNieAn` | Fotos zeigen „Auto-Schutz bereit“; mit echtem offenen WLAN „startet gleich“ |
| D2 Röhre als Raum | umgesetzt | Bilder 1b, 1c, 8b, 7: Wände, runde Öffnungen, vier Punkte, setzt an Handy und Haus an | Bewegung auf Fotos nicht zu sehen |
| D3 Beschriftung, größte Schrift | umgesetzt | Bilder 1 bis 1e: Wörter 12 pt unter dem Bild; 10, 10e: Röhre sichtbar | freier Raum liegt jetzt, wie verlangt, unter der Trennlinie: auf 1-start etwa 170 pt über dem Knopf, mehr als die 48 pt aus dem Auftrag |
| D4 Nichts Rotes bei Schutz | umgesetzt | Bilder 1b, 8b: grün, „WLAN offen, du bist geschützt“; bei „nur Heimnetz“ bewusst nicht. Test `testPruefzeile` | – |
| D5 Eine Zählung | umgesetzt | Bilder 4c, 4d, 4e: Kreise 1–4, drei Felder, „Mehr“; Test `testGruppennameNurVerstecktWennErPasst` | auf 4e schneidet der Knopf die iOS-Vorschau unten an (scrollbar; nach den Fotos eine Textzeile gekürzt) |
| D6 Tagesstrahl | umgesetzt | Bilder 5, 8c, 10d: 0 bis 24 Uhr, echte Uhrzeit; Test `testTagesstrahl` (gleiche Dauer = gleiche Länge) | Verbindungen unter etwa 25 Minuten werden als Punkt gezeigt, damit sie sichtbar bleiben |

Zusätzlich: Regeländerungen während einer Pause schalten den Auto-Schutz nicht mehr ungewollt ein.
Geänderter Test: `testAutoSchutzSagtNurAnWennIOSIhnHat` erwartete bisher „aus“, obwohl iOS die Regeln noch hatte. Das war genau der Fehler aus M1.
Offen beim Inhaber: P1 echter Router, P6 andere VPN-App.

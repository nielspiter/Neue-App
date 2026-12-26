# Homevia (Heimtunnel): Runde 9, Funktion J1–J5 und Design (26.12.2026)
**Stand:** `claude/vpn-leitbild` = `daa6bfa0d` (Fotos, 157 Bilder), Programm `6a429ab71` und `4002b2b41`. Ausgang `98ddd8c5a`. Kern, Proxy, Skripte unverändert. Pfade ab `Apps/Heimtunnel/`.

| Punkt | Stand | Beleg |
|---|---|---|
| J1 Notbremse verspricht zu viel | umgesetzt | „Unterwegs“, WLAN-Prüfung, „Ich“ und „Wann greift er nicht?“ bekommen ihre Sätze aus einem Wert (`TunnelBedienung.lage` → `Logik/StartLage.swift`). Ohne Auto-Schutz gesperrt, „Hält das Internet nur mit Auto-Schutz an“; eigene Sätze für Pause, Anmeldung, nur Heimnetz, „hält gerade an“, bei iOS nicht angekommen. Bilder 6, 6a, 6c, 6d |
| J2 Zu viel versprochene Rückkehr | umgesetzt | „Nach 15 Minuten genügt es, Homevia zu öffnen“, Pause „Bis du nach Ablauf Homevia öffnest“, Hotel mit Notbremse eigener Satz; auch der Hilfetext nennt die Grenzen. 8 Sprachen |
| J3 Bescheid neben der Notbremse | umgesetzt | Zeile: „Nur, wo die Notbremse das Internet nicht anhält“. Die Erweiterung misst beim Aufgeben das Netz und schweigt nur, wo iOS wirklich weiter anhält (`Ausfallmeldung.haeltAn`) |
| J4 Altes WLAN bis zur neuen Prüfung | umgesetzt, eine Grenze | Anderer Router = anderer Ort: Name, Sicherheit und „vertraut“ sofort unbekannt (`NetzKennung.andererOrt`). Haben beide WLANs dieselbe Router-Adresse, merkt es erst die neue Prüfung |
| J5 „läuft über …“ zu früh | umgesetzt | Belegt erst, wenn der Tunnel nach dem Einschalten begann (`TunnelController.bremseGilt`), bis dahin „Der Tunnel zu … steht“ |
| Tests dazu | umgesetzt | `KombinationenTests.testIchSagtDasselbeWieUnterwegs`: alle Kombinationen, auch Notbremse-Zeile, Hotel, Pause, Bescheid; dazu `testNotbremseOhneAutoSchutz`, `Runde10Tests` |
| Loch unter dem Tunnel (3 Prüfer) | umgesetzt | Röhre 264 statt 192 pt hoch (SE 180, Pro Max 316), mittig; gerechnet 72 pt darüber, 79 darunter. Test für 7 Gerätehöhen: höchstens 95 pt |
| Namen zu klein (3) | umgesetzt | 15 pt halbfett statt 13, iPhone leiser; bei 320 Breite 13 pt halbfett, damit nichts umbricht |
| Größte Schrift ohne Netznamen | umgesetzt | „Café Hawelka → FRITZ!Box Wien“ in 20 pt in jedem Zustand, Tipp führt weiter zu „Zuhause“; Röhre mittig. Bilder 10 bis 10p |
| Warten oder tippen? | umgesetzt | Satz kräftig in Tinte, Knopf nur mit Rand „Tunnel sofort starten“; schwarz nur, wenn man tippen muss |
| Tagebuch-Marken | umgesetzt | Alles im Rohr, mindestens 6 pt, „ohne Tunnel“ als roter Punkt 8 pt |
| Ankommen zeigen (3) | umgesetzt | Licht fällt aus dem Fenster in die rechte Öffnung, nur bei stehendem Tunnel. Wachsen, Punkte und Tastimpuls gab es schon |
| Zuhause: halbe Seite leer (3) | umgesetzt | Knopf unten wie auf dem Start, Haus 104 statt 52 pt, Hinweis über der Liste |
| FRITZ!Box vorbereiten (2) | umgesetzt | Schritte und drei Angaben zum Abhaken, Erledigtes einzeilig; Gruppenname entfällt hier. Haken in Tinte statt Grün, weil Grün „geschützt“ heißt |

Nebenbei behoben: Pause zeigte „24 Std., 0 M…“, jetzt „24 Std.“.

## Bewusst anders oder weggelassen
- Ohne Auto-Schutz bleibt die Notbremse bei iOS gesetzt, wenn man von Hand verbindet: Sie verhindert weiter, dass etwas am stehenden Tunnel vorbeiläuft. Der Satz sagt nur etwas über das Anhalten.
- Nur je ein Prüfer: Netzname in der Röhre, „Ja, gern“ als schwarzer Knopf, gleich große Zuhause-Zeilen, Adresse verstecken.
- Je größer die Schrift, desto kleiner die Röhre (138 statt 291 pt): der Text geht vor.

## Läufe (Zweig `claude/pruef-heimtunnel10`)
1. `9d75587ce`, CI 51858314442: rot, ein mehrdeutiger Typname in der Erweiterung. Danach schob ein Fehler in meinem Skript kurz einen unveränderten Stand hoch; diesen eigenen Lauf (51861344551) habe ich abgebrochen.
2. `aaa162cfc`: CI 51861377525 grün (200 Tests), Fotos 51861653605. Daraus letzte Korrekturen: größte Schrift mittig, 320 Breite, Pause.
3. `39e06c591`: CI 51890444845 grün (**201 Tests, 0 Fehler**), Fotos 51890682901, 217 Bilder, alle angesehen. Beide je einmal neu angestellt, weil GitHub die Verbindung zum Mac verlor. App-Ordner gleich dem App-Zweig bis auf Fotoliste und Foto-Hilfe.

Geänderte Erwartungen: Röhrengrößen, Punkt statt Strich im Tagebuch, Breite des Netznamens (Vorgabe Design); `beendet(notbremse:)` heißt `angehalten:`. Kein Test entfernt.

## Nicht geprüft
- Kein echtes iPhone: Notbremse, Mitteilung der Erweiterung, Netzwechsel, Prüfseiten-Regel, VoiceOver, Bewegungen.
- Im vertrauten WLAN kommt mit Notbremse keine Mitteilung: Die Erweiterung kennt den Namen nicht; dort trennt iOS laut Regel selbst.
- iPhone mini und Pro Max nur gerechnet; 320 Breite ist ein verkleinertes Fenster, größte Schrift dort nicht fotografiert. Dort ist die dritte Angabe beim Vorbereiten erst nach kurzem Rollen ganz zu sehen. es, it, pt nur als Text geprüft.

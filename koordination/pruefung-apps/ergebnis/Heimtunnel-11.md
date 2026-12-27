# Homevia (Heimtunnel): Lauf 11, L1–L4 und offene Design-Aufgaben (27.12.2026)
**Stand:** `claude/vpn-leitbild` = `e68969061`, geprüft als `2deee08ed` auf `claude/pruef-heimtunnel12`. Ausgang `7399e911a`. Kern, Proxy, Skripte unverändert. Pfade ab `Apps/Heimtunnel/`. Die Nachprüfung dieses Stands hat M1–M6 gefunden; sie sind in Lauf 12 bearbeitet (`Heimtunnel-12.md`).

**Bau und Tests:** CI 52124559237 grün, 225 Tests, 0 Fehler. **Fotos:** Lauf 52125029056 fertig, 219 Bilder (103 normal, 116 klein, davon 13 mit 320 Breite) auf einem Mac in 84 Minuten; die Grenze liegt bei 150.

| Punkt | Stand | Beleg |
|---|---|---|
| L1 Titel bei offener Tastatur abgeschnitten | umgesetzt, auf den Fotos behoben | `RollWaechter` in `Grundformen.swift` hält die Seite oben, solange alles hinpasst. Fotos mit echter Tastatur `4d3`, `k4d3`, `x4d3`: Titel, „Konto“, alle Felder und „Weiter“ ganz zu sehen; ebenso `k4e2`, `x4e2`, `4g2` |
| L2 Pause geht verloren | umgesetzt | `TunnelController.uebernehmenPauseBleibt`, `testSchalterGleichNachTrennenBeendetDiePauseNicht` |
| L3 Rat nennt falschen Knopf | umgesetzt | `WLANAnsicht.rat`, `testRatNenntNurDenKnopfDerDaIst` in allen Lagen und 8 Sprachen |
| L4 Sichtbares Kennwort verändert Zeichen | umgesetzt, am Gerät ungeprüft | `OhneErsetzung`, `testSichtbaresKennwortOhneErsetzung`. Echte Tasten tippt der Test nicht |
| L4, App verlassen und weiterschreiben | umgesetzt, Ablauf ungeprüft | Nur die Regel ist getestet (`testKlartextNachDemZurueckkommen`) |
| 1-D5 Tür offen und rot | gebaut, angesehen | `1h`, `1h2`, `1k`, `8r`, `k1k`, `x1k`: Kante, Knauf und Punkt rot, Tür steht offen |
| 1-D6 Tunnel unter „Zuhause“ | gebaut, angesehen | `3` gestrichelt ohne Licht, `3b`, `k3b`, `x3b`, `8n`, `10u` grün mit Licht. Fehler auf `x3b`: Das weitere Zuhause lag ganz unter dem Knopf, in Lauf 12 geändert |
| 2-D2 / 3-D6 „Licht an“ | gebaut, angesehen | `4i`, `k4i`, `x4i`, `8p`, `10v` grün mit Licht; `4i2` und `4i3` schwarz ohne Licht |
| 3-D1 „Zu Hause daran erinnern“ | gebaut, am Gerät ungeprüft | Knopf auf `4a`; Mitteilung heute oder morgen um 19 Uhr |
| 2-D3 Pause unter „Ich“ | gebaut, angesehen | `6d`, `8q`, `k6d`, `x6d`: kurzer Satz, „Pause beenden“ darunter, Schalter grau |

Texte in 8 Sprachen, `check_strings.py` ohne Fehler.

## Scheitert der Test zu L1 ohne die Änderung?
- Einen Lauf gegen den alten Code gibt es nicht. Der alte Code rollte nur zurück, wenn ein Feld aktiv war; der Test hat keines, müsste dort also scheitern.
- Gegenprobe `testOhneWaechterBliebeSieWeggerollt`: Eine rollende Ansicht ohne Wächter bleibt um 70 pt weggerollt, mit ihm kehrt sie auf 0 zurück. Dasselbe in SwiftUI ohne Wächter: Das Protokoll sagt „weggerollt um 70.0“ (nur gedruckt, nicht verlangt).
- Der Test rollt von Hand. Die echte Tastatur zeigen nur die Fotos.

## Die erste Verbindung nach dem Einrichten
- **Vorher zu sehen:** auf der Namensseite und der Seite „Passt das so?“: „Gleich fragt das iPhone nach einer VPN-Konfiguration. Tippe auf **Erlauben**. Danach verbindet sich Homevia gleich einmal mit deinem Zuhause.“ Der zweite Satz fehlte bis `c1f6b0986` und ist neu.
- **Fragt iOS?** Ja, beim ersten Zuhause, nach „Fertig – VPN anlegen“. Bei „Nicht erlauben“ gibt es keinen Versuch, das Zuhause bleibt gespeichert.
- **Bleibt sie im Heim-WLAN bestehen?** Ja, bis jemand trennt. Die Abschluss-Seite sagt, wo das geht. Nur mit Plus, Auto-Schutz und eingetragenem Heim-WLAN trennt die Regel von iOS sie dort wieder; das ist am Gerät ungeprüft. Trennen von Hand pausiert danach wie bisher den Auto-Schutz.
- **Passen die Texte?** Die Datenschutz-Seiten versprechen nichts anderes und blieben gleich. `PRUEFNOTIZ.md` für Apple nennt die Verbindung jetzt auch.

## Entscheidungen
- **„Licht an“:** 2-D2 und 3-D6 widersprechen sich. Gewählt: „Dein Zuhause ist verbunden.“ statt „Bei dir brennt Licht.“, weil es ohne Kenntnis des Bilds verständlich ist.
- **Punkt bei der Pause gelb statt rot:** Die Pause ist selbst gewählt, Rot nur bei belegtem Problem.
- Röhre im Abschluss höchstens 180 pt, auf kleinen Geräten und bei größter Schrift niedriger.

## Läufe (Zweig `claude/pruef-heimtunnel12`)
1. `ad153ad4d`, CI 52115639805: rot, `testSeiteDiePasstBleibtOben`. Der Wächter misst seither selbst.
2. `7d2a4f2c1`, CI 52119392786: rot, derselbe Test. Ursache im Testaufbau: Der leere Fuß nahm die ganze Höhe ein.
3. `2deee08ed`, CI 52124559237: grün. Erwartung unverändert, zusätzlich wird der Aufbau selbst geprüft.

Die Fotoläufe 52115848501 und 52119603719 habe ich abgebrochen, ihre Bilder sind verloren. Kein Test entfernt oder abgeschwächt.

## Nicht geprüft
Kein echtes iPhone: erste Verbindung, Mitteilung um 19 Uhr, Tastimpuls, Bewegungen, VoiceOver, Notbremse. Die 219 Bilder dieses Laufs liegen nur auf dem Prüfzweig; angesehen habe ich davon die oben genannten, nicht alle.
